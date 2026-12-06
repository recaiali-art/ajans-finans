"""Ajans Finans — Data Validation Lab V1.1 (F0.7.3).

Yalnız Python standart kütüphanesi. Yerel (127.0.0.1) tek kullanıcılı test sunucusu.
Ham sağlayıcı içeriği hiçbir yere kaydedilmez; yalnız temizlenmiş metadata saklanır.

Madde eşlemesi için README.md dosyasına bakın.
"""
import datetime as dt
import http.client
import json
import os
import random
import secrets
import socket
import ssl
import statistics
import time
import urllib.error as e
import urllib.parse
import urllib.request as u
import xml.etree.ElementTree as ET
from email.utils import parsedate_to_datetime
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

LAB_VERSION = "1.1.0"
REPORT_SCHEMA = "ajans-finans/lab-report@1.1"

PORT = int(os.getenv("LAB_PORT", "8765"))
ALLOWED_HOSTS = {f"127.0.0.1:{PORT}", f"localhost:{PORT}"}
DATA_DIR = Path(os.getenv("LAB_DATA_DIR", Path(__file__).with_name("lab-data")))
HISTORY_FILE = "history.jsonl"
HISTORY_MAX_LINES = 5000

TIMEOUT_SECONDS = 12
MAX_BODY_BYTES = 2_000_000
MAX_REQUEST_BYTES = 2048

# Kontrollü yeniden deneme (FUNC-002)
RETRY_MAX_ATTEMPTS = 3            # ilk deneme + en fazla 2 tekrar
RETRY_BACKOFF_SECONDS = (1.0, 2.0)
RETRY_AFTER_LIMIT_SECONDS = 10    # 429'da bundan uzun bekleme istenirse tekrar edilmez
RETRYABLE_HTTP = {429, 500, 502, 503, 504}
RETRYABLE_CLASSES = {"AĞ_ZAMAN_AŞIMI", "AĞ_BAĞLANTI", "DNS"}

TOKEN = secrets.token_urlsafe(32)

# id: (ad, url, tür, ortam-değişkeni-anahtarı)
SOURCES = {
    "TR05": ("TCMB XML", "https://www.tcmb.gov.tr/kurlar/today.xml", "xml", ""),
    "G01": ("Dünya Bankası", "https://api.worldbank.org/v2/country/TUR/indicator/FP.CPI.TOTL.ZG?format=json&per_page=2", "wb", ""),
    "N12": ("FED RSS", "https://www.federalreserve.gov/feeds/press_all.xml", "rss", ""),
    "N13": ("ECB RSS", "https://www.ecb.europa.eu/rss/press.html", "rss", ""),
    "G13": ("CoinGecko Demo", "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=usd&include_last_updated_at=true", "cg", "COINGECKO_DEMO_API_KEY"),
    "TR04": ("EVDS3 — uç nokta teyidi bekliyor", "", "json", "EVDS_API_KEY"),
    "N14": ("SEC Atom — izin ve uç nokta teyidi bekliyor", "", "atom", ""),
}

# Hata sınıfları (BUG-003). Kullanıcıya yalnız sınıf + kısa açıklama gider; istisna metni gitmez.
ERROR_CLASSES = {
    "DNS": "Alan adı çözümlenemedi (DNS)",
    "SSL": "TLS/SSL sertifika veya el sıkışma hatası",
    "AĞ_ZAMAN_AŞIMI": "Ağ zaman aşımı",
    "AĞ_BAĞLANTI": "Bağlantı reddedildi veya kesildi",
    "YÖNLENDİRME": "Yönlendirme engellendi (güvenlik)",
    "HTTP": "HTTP hatası",
    "BOYUT": "Yanıt 2 MB sınırını aştı",
    "XML_DTD": "XML DTD/ENTITY reddedildi (güvenlik)",
    "ŞEMA": "Şema / ayrıştırma hatası",
}


class NoRedirect(u.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


OPENER = u.build_opener(u.ProxyHandler({}), NoRedirect())


def now():
    return dt.datetime.now(dt.timezone.utc)


def classify(code):
    """HTTP durum kodunu okunur sınıfa çevirir (V1.0 ile uyumlu)."""
    return {401: "Kimlik doğrulama", 403: "Yetki", 404: "Bulunamadı", 429: "Kota",
            500: "Sunucu", 502: "Ağ geçidi", 503: "Hizmet geçici kapalı", 504: "Ağ geçidi zaman aşımı"}.get(code, "HTTP hatası")


def classify_exception(ex):
    """İstisnayı sırdan arındırılmış hata sınıfına çevirir (BUG-003)."""
    if isinstance(ex, e.HTTPError):
        return "YÖNLENDİRME" if 300 <= ex.code < 400 else "HTTP"
    reason = ex.reason if isinstance(ex, e.URLError) else ex
    if isinstance(reason, socket.gaierror):
        return "DNS"
    if isinstance(reason, ssl.SSLError) or isinstance(reason, ssl.CertificateError):
        return "SSL"
    if isinstance(reason, (TimeoutError, socket.timeout)):
        return "AĞ_ZAMAN_AŞIMI"
    if isinstance(reason, (ConnectionError, OSError)):
        return "AĞ_BAĞLANTI"
    return "AĞ_BAĞLANTI"


# ---------------------------------------------------------------- şema ve tarih

def _reject_dtd(body):
    upper = body.upper()
    if b"<!DOCTYPE" in upper or b"<!ENTITY" in upper:
        raise ValueError("XML DTD")


def _parse_dates(values, parser):
    parsed, errors = [], 0
    for v in values:
        try:
            x = parser(v)
            if x is None or x.tzinfo is None:
                errors += 1
            else:
                parsed.append(x.astimezone(dt.timezone.utc))
        except (ValueError, TypeError, AttributeError, OverflowError):
            errors += 1
    return parsed, errors


def schema(body, kind):
    """Gövdeyi doğrular ve metadata döndürür. Ham içerik döndürülmez.

    BUG-004: üç zaman kavramı ayrılır:
      reference_period — verinin ait olduğu dönem (ör. TÜFE yılı, kur bülten günü)
      published_at     — kaynağın yayın/güncelleme zamanı
      age_seconds      — yalnız published_at'ten hesaplanır; dönem yılı yaş sayılmaz
    """
    reference_period = None
    published = []
    date_errors = 0
    tr_tz = dt.timezone(dt.timedelta(hours=3))

    if kind in ("xml", "rss", "atom"):
        _reject_dtd(body)
        root = ET.fromstring(body)
        if kind == "xml":
            if root.tag != "Tarih_Date":
                raise ValueError("root")
            rows = root.findall("Currency")
            ids = [r.get("CurrencyCode") for r in rows]
            missing = sum(not r.get("CurrencyCode") or not r.findtext("Unit") for r in rows)
            raw = root.get("Tarih", "")
            # TCMB bülten günü: hem referans günü hem yayın günü; saat bilgisi yok.
            published, date_errors = _parse_dates(
                [raw], lambda d: dt.datetime.strptime(d, "%d.%m.%Y").replace(tzinfo=tr_tz))
            reference_period = published[0].astimezone(tr_tz).date().isoformat() if published else None
        elif kind == "rss":
            if root.tag != "rss":
                raise ValueError("root")
            rows = root.findall("channel/item")
            ids = [r.findtext("guid") or r.findtext("link") for r in rows]
            missing = sum(not r.findtext("title") or not r.findtext("link") or not r.findtext("pubDate") for r in rows)
            published, date_errors = _parse_dates([r.findtext("pubDate") for r in rows], parsedate_to_datetime)
        else:
            ns = "{http://www.w3.org/2005/Atom}"
            if root.tag != ns + "feed":
                raise ValueError("root")
            rows = root.findall(ns + "entry")
            ids = [r.findtext(ns + "id") for r in rows]
            dates = [r.findtext(ns + "updated") for r in rows]
            missing = sum(not a or not b for a, b in zip(ids, dates))
            published, date_errors = _parse_dates(dates, lambda d: dt.datetime.fromisoformat(d.replace("Z", "+00:00")))
    else:
        obj = json.loads(body)
        if kind == "wb":
            if not isinstance(obj, list) or len(obj) != 2 or not isinstance(obj[1], list):
                raise ValueError("shape")
            rows = obj[1]
            years = [r.get("date") for r in rows]
            ids = years
            missing = sum(r.get("value") is None or r.get("countryiso3code") != "TUR"
                          or r.get("indicator", {}).get("id") != "FP.CPI.TOTL.ZG" for r in rows)
            bad_years = [y for y in years if not (isinstance(y, str) and y.isdigit() and len(y) == 4)]
            date_errors = len(bad_years)
            good = sorted(y for y in years if y not in bad_years)
            reference_period = good[-1] if good else None
            meta = obj[0] if isinstance(obj[0], dict) else {}
            if meta.get("lastupdated"):
                published, errs = _parse_dates(
                    [meta["lastupdated"]], lambda d: dt.datetime.strptime(d, "%Y-%m-%d").replace(tzinfo=dt.timezone.utc))
                date_errors += errs
        elif kind == "cg":
            r = obj["bitcoin"]
            rows, ids = [r], ["bitcoin"]
            missing = int(not isinstance(r.get("usd"), (int, float)) or not isinstance(r.get("last_updated_at"), (int, float)))
            published, date_errors = _parse_dates(
                [r.get("last_updated_at")], lambda d: dt.datetime.fromtimestamp(d, dt.timezone.utc))
        else:
            raise ValueError("unsupported")

    latest = max(published) if published else None
    age = round((now() - latest).total_seconds()) if latest else None
    duplicates = len(ids) - len(set(ids))
    return {
        "count": len(rows),
        "missing": missing,
        "duplicates": duplicates,
        "date_errors": date_errors,
        "reference_period": reference_period,
        "published_at": latest.isoformat() if latest else None,
        "age_seconds": age,
        "age_basis": "published_at" if latest else None,
        "date_in_future": bool(age is not None and age < -300),
        "schema_ok": bool(rows) and missing == 0 and duplicates == 0 and date_errors == 0,
    }


# ---------------------------------------------------------------- tek deneme ve yeniden deneme

def _attempt(url, headers, kind):
    """Tek bir ağ denemesi. (sonuç-alanları, hata-sınıfı, retry_after) döndürür."""
    out = {}
    try:
        with OPENER.open(u.Request(url, headers=headers), timeout=TIMEOUT_SECONDS) as res:
            out["http"] = res.status
            out["content_type"] = res.headers.get_content_type()
            out["quota"] = {k: int(v) for k in ("X-RateLimit-Remaining", "X-RateLimit-Limit", "Retry-After")
                            if (v := res.headers.get(k, "")).isdigit() and len(v) < 12}
            body = res.read(MAX_BODY_BYTES + 1)
        if len(body) > MAX_BODY_BYTES:
            return out, "BOYUT", None
        try:
            out.update(schema(body, kind))
        except ValueError as ex:
            return out, ("XML_DTD" if str(ex) == "XML DTD" else "ŞEMA"), None
        except (KeyError, TypeError, ET.ParseError):
            return out, "ŞEMA", None
        return out, None, None
    except e.HTTPError as ex:
        out["http"] = ex.code
        ra = ex.headers.get("Retry-After", "") if ex.headers else ""
        retry_after = int(ra) if ra.isdigit() and len(ra) < 12 else None
        return out, classify_exception(ex), retry_after
    except (e.URLError, TimeoutError, socket.timeout, ssl.SSLError, ConnectionError) as ex:
        return out, classify_exception(ex), None
    except http.client.HTTPException:
        return out, "AĞ_BAĞLANTI", None


def _should_retry(error_class, http_code, retry_after):
    if error_class in RETRYABLE_CLASSES:
        return True
    if error_class == "HTTP" and http_code in RETRYABLE_HTTP:
        if http_code == 429:
            return retry_after is not None and retry_after <= RETRY_AFTER_LIMIT_SECONDS
        return True
    return False  # 401/403/404, şema, boyut, DTD, yönlendirme asla tekrar edilmez


def run(sid, allowed, retry=False, sleep=time.sleep):
    name, url, kind, key = SOURCES[sid]
    r = {"id": sid, "name": name, "at": now().isoformat(), "status": "BLOKE",
         "reason": "İzin veya uç nokta eksik", "accuracy": "Bağımsız doğrulama bekliyor",
         "market_delay": "Ölçülmedi", "lab_version": LAB_VERSION}
    if not url:
        r["blocked_reason"] = "Uç nokta teyit edilmedi"
        return r
    if not allowed:
        r["blocked_reason"] = "Kullanıcı izni işaretlenmedi"
        return r
    if key and not os.getenv(key):
        r["reason"] = r["blocked_reason"] = "Yerel anahtar eksik"
        return r

    headers = {"User-Agent": f"AjansFinansValidationLab/{LAB_VERSION}",
               "Accept": "application/json, application/xml, text/xml, application/rss+xml"}
    if key:
        headers["x-cg-demo-api-key"] = os.environ[key]

    attempts = []
    max_attempts = RETRY_MAX_ATTEMPTS if retry else 1
    start = time.monotonic()
    for n in range(1, max_attempts + 1):
        t0 = time.monotonic()
        out, err, retry_after = _attempt(url, headers, kind)
        attempt = {"n": n, "elapsed_ms": round((time.monotonic() - t0) * 1000),
                   "http": out.get("http"), "error_class": err}
        attempts.append(attempt)
        if err is None or n == max_attempts or not _should_retry(err, out.get("http"), retry_after):
            break
        wait = retry_after if retry_after is not None else RETRY_BACKOFF_SECONDS[min(n - 1, len(RETRY_BACKOFF_SECONDS) - 1)]
        wait += random.uniform(0, 0.25)
        attempt["waited_s"] = round(wait, 2)
        sleep(wait)

    r.update(out)
    r["attempts"] = attempts
    r["retry_enabled"] = retry
    r["elapsed_ms"] = round((time.monotonic() - start) * 1000)
    if err is None:
        r["status"] = "KISMİ" if r.get("schema_ok") else "BAŞARISIZ"
        r["reason"] = "Şema kontrolü; doğruluk ve haklar ayrıca teyit" if r.get("schema_ok") else "Şema eksik/tutarsız"
        r["error_class"] = None
    else:
        r["status"] = "BAŞARISIZ"
        r["error_class"] = err
        r["reason"] = f"{ERROR_CLASSES[err]}: {out['http']} {classify(out['http'])}" if err == "HTTP" else ERROR_CLASSES[err]
        if retry_after is not None:
            r["retry_after_seconds"] = retry_after
    return r


# ---------------------------------------------------------------- kalıcı geçmiş (FUNC-001)

SAFE_KEYS = {"id", "name", "at", "status", "reason", "blocked_reason", "accuracy", "market_delay", "lab_version",
             "http", "content_type", "quota", "count", "missing", "duplicates", "date_errors", "reference_period",
             "published_at", "age_seconds", "age_basis", "date_in_future", "schema_ok", "attempts", "retry_enabled",
             "elapsed_ms", "error_class", "retry_after_seconds"}


def sanitize(result):
    """Yalnız izinli metadata alanlarını tutar; beklenmeyen alanlar (olası ham içerik) atılır."""
    return {k: v for k, v in result.items() if k in SAFE_KEYS}


def history_path():
    return Path(DATA_DIR) / HISTORY_FILE


def append_history(result):
    p = history_path()
    p.parent.mkdir(parents=True, exist_ok=True)
    with p.open("a", encoding="utf-8") as f:
        f.write(json.dumps(sanitize(result), ensure_ascii=False) + "\n")
    lines = p.read_text(encoding="utf-8").splitlines()
    if len(lines) > HISTORY_MAX_LINES:
        p.write_text("\n".join(lines[-HISTORY_MAX_LINES:]) + "\n", encoding="utf-8")


def load_history():
    p = history_path()
    if not p.exists():
        return []
    out = []
    for line in p.read_text(encoding="utf-8").splitlines():
        try:
            out.append(json.loads(line))
        except json.JSONDecodeError:
            continue  # bozuk satır atlanır, dosya silinmez
    return out


# ---------------------------------------------------------------- istatistik (FUNC-003)

def _percentile(values, q):
    if not values:
        return None
    s = sorted(values)
    return s[min(len(s) - 1, round(q * (len(s) - 1)))]


def stats(history):
    by = {}
    for r in history:
        if r.get("status") == "BLOKE":
            continue  # bloke kayıtlar ağ performansına sayılmaz
        by.setdefault(r.get("id"), []).append(r)
    out = {}
    for sid, rows in by.items():
        ok = [r for r in rows if r.get("status") == "KISMİ"]
        times = [r["elapsed_ms"] for r in rows if isinstance(r.get("elapsed_ms"), int)]
        counts = [r["count"] for r in ok if isinstance(r.get("count"), int)]
        fails = {}
        for r in rows:
            if r.get("error_class"):
                fails[r["error_class"]] = fails.get(r["error_class"], 0) + 1
        out[sid] = {
            "samples": len(rows),
            "success": len(ok),
            "success_rate": round(len(ok) / len(rows), 3) if rows else None,
            "median_ms": round(statistics.median(times)) if times else None,
            "p95_ms": _percentile(times, 0.95),
            "avg_records": round(statistics.mean(counts), 1) if counts else None,
            "failures_by_class": fails,
            "last_success_at": max((r["at"] for r in ok), default=None),
            "low_sample": len(rows) < 5,
        }
    return out


# ---------------------------------------------------------------- raporlar (FUNC-004)

def build_report(history):
    return {
        "report_schema": REPORT_SCHEMA,
        "lab_version": LAB_VERSION,
        "generated_at": now().isoformat(),
        "notes": ["Şema başarısı doğruluk veya kullanım hakkı kanıtı değildir.",
                  "Güncellik yaşı piyasa gecikmesi değildir.",
                  "Kota başlığı yoksa kota bilinmiyor."],
        "stats": stats(history),
        "results": [sanitize(r) for r in history],
    }


def _md(v):
    return "—" if v is None or v == "" else str(v).replace("|", "\\|")


def report_markdown(report):
    lines = [f"# Ajans Finans — Veri laboratuvarı raporu", "",
             f"- Rapor şeması: `{report['report_schema']}`",
             f"- Laboratuvar sürümü: {report['lab_version']}",
             f"- Oluşturma: {report['generated_at']}", ""]
    lines += [f"> {n}" for n in report["notes"]] + [""]
    lines += ["## Kaynak istatistikleri", "",
              "| Kaynak | Örnek | Başarılı | Oran | Medyan ms | p95 ms | Ort. kayıt | Hata sınıfları | Not |",
              "|---|---:|---:|---:|---:|---:|---:|---|---|"]
    for sid, s in sorted(report["stats"].items()):
        fails = ", ".join(f"{k}×{v}" for k, v in s["failures_by_class"].items()) or "—"
        rate = f"%{round(s['success_rate'] * 100)}" if s["success_rate"] is not None else "—"
        note = "Yetersiz örnek (<5)" if s["low_sample"] else ""
        lines.append(f"| {sid} | {s['samples']} | {s['success']} | {rate} | {_md(s['median_ms'])} | {_md(s['p95_ms'])} "
                     f"| {_md(s['avg_records'])} | {fails} | {note} |")
    lines += ["", "## Test kayıtları", "",
              "| Zaman (UTC) | Kaynak | Durum | HTTP | Hata sınıfı | Deneme | ms | Kayıt | Referans dönemi | Yayın zamanı | Neden |",
              "|---|---|---|---:|---|---:|---:|---:|---|---|---|"]
    for r in report["results"]:
        lines.append(f"| {_md(r.get('at'))} | {_md(r.get('id'))} | {_md(r.get('status'))} | {_md(r.get('http'))} "
                     f"| {_md(r.get('error_class'))} | {len(r.get('attempts') or [])} | {_md(r.get('elapsed_ms'))} "
                     f"| {_md(r.get('count'))} | {_md(r.get('reference_period'))} | {_md(r.get('published_at'))} "
                     f"| {_md(r.get('reason'))} |")
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------- HTTP sunucusu

def source_list():
    return [{"id": sid, "name": name, "kind": kind, "needs_key": bool(key),
             "available": bool(url), "blocked_reason": None if url else "Uç nokta teyit edilmedi"}
            for sid, (name, url, kind, key) in SOURCES.items()]


class Handler(BaseHTTPRequestHandler):
    server_version = "AjansFinansLab"
    sys_version = ""

    def log_message(self, *args):
        pass

    def send(self, body, kind, status=200, extra=None):
        self.send_response(status)
        self.send_header("Content-Type", kind)
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("Content-Security-Policy",
                         "default-src 'self'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; "
                         "connect-src 'self'; img-src 'self' data:; frame-ancestors 'none'")
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(body)

    def send_json(self, obj, status=200, extra=None):
        self.send(json.dumps(obj, ensure_ascii=False).encode(), "application/json; charset=utf-8", status, extra)

    def route(self):
        """BUG-001: yolu sorgu dizesinden ayırır (ör. /?utm_source=x → /)."""
        return urllib.parse.urlsplit(self.path).path

    def host_ok(self):
        return self.headers.get("Host") in ALLOWED_HOSTS

    def api_ok(self):
        return self.host_ok() and secrets.compare_digest(self.headers.get("X-Lab-Token", ""), TOKEN)

    def do_GET(self):
        if not self.host_ok():
            self.send(b"", "text/plain", 403)
            return
        path = self.route()
        if path == "/":
            html = Path(__file__).with_name("index.html").read_text(encoding="utf-8").replace("__TOKEN__", TOKEN)
            self.send(html.encode(), "text/html; charset=utf-8")
            return
        api = {"/api/sources", "/api/history", "/api/stats", "/api/report.json", "/api/report.md"}
        if path not in api:
            self.send(b"", "text/plain", 404)
            return
        if not self.api_ok():
            self.send_json({}, 403)
            return
        if path == "/api/sources":
            self.send_json(source_list())
        elif path == "/api/history":
            self.send_json([sanitize(r) for r in load_history()])
        elif path == "/api/stats":
            self.send_json(stats(load_history()))
        elif path == "/api/report.json":
            stamp = now().strftime("%Y%m%d-%H%M%S")
            self.send_json(build_report(load_history()),
                           extra={"Content-Disposition": f'attachment; filename="lab-report-{stamp}.json"'})
        else:
            stamp = now().strftime("%Y%m%d-%H%M%S")
            self.send(report_markdown(build_report(load_history())).encode(), "text/markdown; charset=utf-8",
                      extra={"Content-Disposition": f'attachment; filename="lab-report-{stamp}.md"'})

    def do_POST(self):
        origin_ok = self.headers.get("Origin") == f"http://{self.headers.get('Host')}"
        if self.route() != "/api/test" or not self.api_ok() or not origin_ok:
            self.send_json({}, 403)
            return
        try:
            n = int(self.headers.get("Content-Length", "0"))
            if not 0 < n <= MAX_REQUEST_BYTES:
                raise ValueError()
            data = json.loads(self.rfile.read(n))
            sid = data["id"]
            if sid not in SOURCES:
                raise ValueError()
            result = run(sid, data.get("allowed") is True, retry=data.get("retry") is True)
        except (ValueError, KeyError, TypeError):
            self.send_json({}, 400)
            return
        append_history(result)
        self.send_json(sanitize(result))


def make_server(port=None):
    return HTTPServer(("127.0.0.1", port or PORT), Handler)


if __name__ == "__main__":
    print(f"Ajans Finans Veri Laboratuvarı {LAB_VERSION} → http://127.0.0.1:{PORT}")
    print(f"Geçmiş dosyası: {history_path()}")
    make_server().serve_forever()
