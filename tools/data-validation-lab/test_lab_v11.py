"""F0.7.3 / V1.1 testleri. V1.0'ın 9 testi test_lab.py içinde değişmeden korunur.

Ağ kullanılmaz: dış istekler sahte OPENER ile taklit edilir. Sunucu testleri rastgele bir yerel portta çalışır.
"""
import email.message
import io
import json
import os
import socket
import ssl
import tempfile
import threading
import unittest
import urllib.error as e
import urllib.request as u
from pathlib import Path
from unittest import mock

import lab


def headers(d=None):
    m = email.message.Message()
    for k, v in (d or {}).items():
        m[k] = v
    return m


class FakeResponse(io.BytesIO):
    def __init__(self, body, status=200, ctype="application/xml", hdrs=None):
        super().__init__(body)
        self.status = status
        self.headers = headers({"Content-Type": ctype, **(hdrs or {})})

    def __enter__(self):
        return self

    def __exit__(self, *a):
        self.close()


RSS_OK = (b'<rss><channel><item><title>x</title><link>https://example.org</link><guid>1</guid>'
          b'<pubDate>Fri, 04 Dec 2026 00:00:00 GMT</pubDate></item></channel></rss>')


def http_error(code, hdrs=None):
    return e.HTTPError("https://example.org", code, "x", headers(hdrs), io.BytesIO(b""))


class FakeOpener:
    """Sırayla verilen yanıtları/istisnaları döndürür; çağrı sayısını tutar."""

    def __init__(self, *outcomes):
        self.outcomes = list(outcomes)
        self.calls = 0

    def open(self, req, timeout=None):
        self.calls += 1
        o = self.outcomes.pop(0)
        if isinstance(o, BaseException):
            raise o
        return o


def run_with(sid, *outcomes, retry=False):
    fake = FakeOpener(*outcomes)
    sleeps = []
    with mock.patch.object(lab, "OPENER", fake):
        r = lab.run(sid, True, retry=retry, sleep=sleeps.append)
    return r, fake, sleeps


# ------------------------------------------------------------------ BUG-003 hata sınıfları
class ErrorClassTests(unittest.TestCase):
    def test_dns(self):
        r, *_ = run_with("N12", e.URLError(socket.gaierror(-2, "Name or service not known")))
        self.assertEqual(r["error_class"], "DNS")

    def test_ssl(self):
        r, *_ = run_with("N12", e.URLError(ssl.SSLCertVerificationError("bad cert")))
        self.assertEqual(r["error_class"], "SSL")

    def test_timeout(self):
        r, *_ = run_with("N12", e.URLError(TimeoutError()))
        self.assertEqual(r["error_class"], "AĞ_ZAMAN_AŞIMI")

    def test_read_timeout(self):
        r, *_ = run_with("N12", TimeoutError())
        self.assertEqual(r["error_class"], "AĞ_ZAMAN_AŞIMI")

    def test_refused(self):
        r, *_ = run_with("N12", e.URLError(ConnectionRefusedError()))
        self.assertEqual(r["error_class"], "AĞ_BAĞLANTI")

    def test_http_and_redirect(self):
        r, *_ = run_with("N12", http_error(404))
        self.assertEqual((r["error_class"], r["http"]), ("HTTP", 404))
        r, *_ = run_with("N12", http_error(302))
        self.assertEqual(r["error_class"], "YÖNLENDİRME")

    def test_reason_has_no_exception_text(self):
        r, *_ = run_with("N12", e.URLError(socket.gaierror(-2, "secret-host.internal")))
        self.assertNotIn("secret-host", json.dumps(r, ensure_ascii=False))

    def test_dtd_and_size(self):
        r, *_ = run_with("N12", FakeResponse(b"<!DOCTYPE x><rss/>"))
        self.assertEqual(r["error_class"], "XML_DTD")
        with mock.patch.object(lab, "MAX_BODY_BYTES", 10):
            r, *_ = run_with("N12", FakeResponse(RSS_OK))
        self.assertEqual(r["error_class"], "BOYUT")

    def test_success(self):
        r, *_ = run_with("N12", FakeResponse(RSS_OK))
        self.assertEqual((r["status"], r["error_class"], len(r["attempts"])), ("KISMİ", None, 1))


# ------------------------------------------------------------------ FUNC-002 kontrollü yeniden deneme
class RetryTests(unittest.TestCase):
    def test_off_by_default(self):
        r, fake, _ = run_with("N12", http_error(503), FakeResponse(RSS_OK))
        self.assertEqual((fake.calls, r["status"]), (1, "BAŞARISIZ"))

    def test_503_then_success(self):
        r, fake, sleeps = run_with("N12", http_error(503), FakeResponse(RSS_OK), retry=True)
        self.assertEqual((fake.calls, r["status"], len(sleeps)), (2, "KISMİ", 1))
        self.assertEqual(r["attempts"][0]["error_class"], "HTTP")

    def test_max_three_attempts(self):
        r, fake, sleeps = run_with("N12", *[e.URLError(TimeoutError())] * 5, retry=True)
        self.assertEqual((fake.calls, len(sleeps)), (3, 2))

    def test_403_and_401_never_retried(self):
        for code in (401, 403, 404):
            r, fake, _ = run_with("N12", http_error(code), FakeResponse(RSS_OK), retry=True)
            self.assertEqual(fake.calls, 1, code)

    def test_429_respects_retry_after(self):
        r, fake, sleeps = run_with("N12", http_error(429, {"Retry-After": "2"}), FakeResponse(RSS_OK), retry=True)
        self.assertEqual(fake.calls, 2)
        self.assertGreaterEqual(sleeps[0], 2)

    def test_429_long_wait_not_retried(self):
        r, fake, _ = run_with("N12", http_error(429, {"Retry-After": "600"}), FakeResponse(RSS_OK), retry=True)
        self.assertEqual((fake.calls, r["retry_after_seconds"]), (1, 600))

    def test_schema_error_not_retried(self):
        r, fake, _ = run_with("N12", FakeResponse(b"<html/>"), FakeResponse(RSS_OK), retry=True)
        self.assertEqual((fake.calls, r["error_class"]), (1, "ŞEMA"))


# ------------------------------------------------------------------ BUG-004 zaman kavramları
class DateTests(unittest.TestCase):
    def test_wb_reference_year_is_not_publication(self):
        body = json.dumps([{"lastupdated": "2026-07-01"},
                           [{"date": "2025", "value": 1, "countryiso3code": "TUR", "indicator": {"id": "FP.CPI.TOTL.ZG"}},
                            {"date": "2024", "value": 2, "countryiso3code": "TUR", "indicator": {"id": "FP.CPI.TOTL.ZG"}}]]).encode()
        s = lab.schema(body, "wb")
        self.assertEqual(s["reference_period"], "2025")
        self.assertTrue(s["published_at"].startswith("2026-07-01"))
        self.assertTrue(s["schema_ok"])

    def test_wb_without_lastupdated_has_no_age(self):
        body = b'[{},[{"date":"2024","value":1,"countryiso3code":"TUR","indicator":{"id":"FP.CPI.TOTL.ZG"}}]]'
        s = lab.schema(body, "wb")
        self.assertEqual((s["reference_period"], s["published_at"], s["age_seconds"]), ("2024", None, None))

    def test_tcmb_reference_day(self):
        s = lab.schema(b'<Tarih_Date Tarih="04.12.2026"><Currency CurrencyCode="USD"><Unit>1</Unit></Currency></Tarih_Date>', "xml")
        self.assertEqual(s["reference_period"], "2026-12-04")
        self.assertEqual(s["age_basis"], "published_at")

    def test_rss_publication(self):
        s = lab.schema(RSS_OK, "rss")
        self.assertIsNone(s["reference_period"])
        self.assertTrue(s["published_at"].startswith("2026-12-04"))

    def test_future_date_flag(self):
        s = lab.schema(b'<feed xmlns="http://www.w3.org/2005/Atom"><entry><id>1</id><updated>2099-01-01T00:00:00Z</updated></entry></feed>', "atom")
        self.assertTrue(s["date_in_future"])

    def test_bad_date_fails_schema(self):
        s = lab.schema(b'<rss><channel><item><title>x</title><link>l</link><pubDate>dun</pubDate></item></channel></rss>', "rss")
        self.assertEqual(s["date_errors"], 1)
        self.assertFalse(s["schema_ok"])


# ------------------------------------------------------------------ FUNC-001 / 003 / 004
class HistoryStatsReportTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.p = mock.patch.object(lab, "DATA_DIR", Path(self.tmp.name))
        self.p.start()

    def tearDown(self):
        self.p.stop()
        self.tmp.cleanup()

    def test_history_persists_only_safe_fields(self):
        lab.append_history({"id": "N12", "status": "KISMİ", "raw_body": "<rss>gizli</rss>", "elapsed_ms": 5})
        h = lab.load_history()
        self.assertEqual(len(h), 1)
        self.assertNotIn("raw_body", h[0])
        self.assertNotIn("gizli", lab.history_path().read_text(encoding="utf-8"))

    def test_history_survives_corrupt_line_and_trims(self):
        lab.history_path().parent.mkdir(parents=True, exist_ok=True)
        lab.history_path().write_text("{bozuk\n", encoding="utf-8")
        with mock.patch.object(lab, "HISTORY_MAX_LINES", 3):
            for i in range(5):
                lab.append_history({"id": "N12", "status": "KISMİ", "elapsed_ms": i})
        h = lab.load_history()
        self.assertEqual([r["elapsed_ms"] for r in h], [2, 3, 4])

    def test_no_secret_in_history(self):
        with mock.patch.dict(os.environ, {"COINGECKO_DEMO_API_KEY": "CG-SIR-123"}):
            r, *_ = run_with("G13", http_error(401))
        lab.append_history(r)
        self.assertNotIn("CG-SIR-123", lab.history_path().read_text(encoding="utf-8"))

    def test_stats(self):
        rows = [{"id": "N13", "status": "KISMİ", "elapsed_ms": 100, "count": 15, "at": "2026-12-05T00:00:00+00:00"},
                {"id": "N13", "status": "BAŞARISIZ", "elapsed_ms": 50, "error_class": "AĞ_BAĞLANTI", "at": "2026-12-05T01:00:00+00:00"},
                {"id": "N13", "status": "BLOKE", "at": "2026-12-05T02:00:00+00:00"}]
        s = lab.stats(rows)["N13"]
        self.assertEqual((s["samples"], s["success"], s["success_rate"]), (2, 1, 0.5))
        self.assertEqual(s["failures_by_class"], {"AĞ_BAĞLANTI": 1})
        self.assertTrue(s["low_sample"])
        self.assertEqual(s["median_ms"], 75)

    def test_report_is_versioned(self):
        lab.append_history({"id": "TR05", "status": "KISMİ", "elapsed_ms": 10, "at": "2026-12-05T00:00:00+00:00"})
        rep = lab.build_report(lab.load_history())
        self.assertEqual(rep["report_schema"], "ajans-finans/lab-report@1.1")
        md = lab.report_markdown(rep)
        self.assertIn("| TR05 |", md)
        self.assertIn("Yetersiz örnek", md)

    def test_markdown_escapes_pipes(self):
        rep = lab.build_report([{"id": "N12", "status": "BAŞARISIZ", "reason": "a|b", "at": "x"}])
        self.assertIn("a\\|b", lab.report_markdown(rep))


# ------------------------------------------------------------------ BUG-001 + SEC-001 sunucu
class ServerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.patches = [mock.patch.object(lab, "DATA_DIR", Path(cls.tmp.name))]
        for p in cls.patches:
            p.start()
        cls.srv = lab.make_server(port=0)
        cls.port = cls.srv.server_address[1]
        cls.hosts = mock.patch.object(lab, "ALLOWED_HOSTS", {f"127.0.0.1:{cls.port}", f"localhost:{cls.port}"})
        cls.hosts.start()
        threading.Thread(target=cls.srv.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.srv.shutdown()
        cls.srv.server_close()
        cls.hosts.stop()
        for p in cls.patches:
            p.stop()
        cls.tmp.cleanup()

    def req(self, path, method="GET", host=None, token=True, origin=True, body=None):
        host = host or f"127.0.0.1:{self.port}"
        r = u.Request(f"http://127.0.0.1:{self.port}{path}", method=method, data=body)
        r.add_header("Host", host)
        if token:
            r.add_header("X-Lab-Token", lab.TOKEN)
        if origin:
            r.add_header("Origin", f"http://{host}")
        if body is not None:
            r.add_header("Content-Type", "application/json")
        try:
            with u.build_opener(u.ProxyHandler({})).open(r, timeout=5) as res:
                return res.status, res.read()
        except e.HTTPError as ex:
            return ex.code, b""

    def test_index_with_tracking_params(self):  # BUG-001
        code, body = self.req("/?utm_source=x&fbclid=y")
        self.assertEqual(code, 200)
        self.assertIn(lab.TOKEN.encode(), body)

    def test_localhost_host_allowed(self):
        self.assertEqual(self.req("/", host=f"localhost:{self.port}")[0], 200)

    def test_foreign_host_rejected(self):  # SEC-001 (DNS rebinding)
        self.assertEqual(self.req("/", host="evil.example:80")[0], 403)

    def test_unknown_path_404(self):
        self.assertEqual(self.req("/../../etc/passwd")[0], 404)

    def test_api_requires_token(self):
        self.assertEqual(self.req("/api/history", token=False)[0], 403)
        self.assertEqual(self.req("/api/history")[0], 200)

    def test_post_requires_origin_and_token(self):
        body = json.dumps({"id": "TR04", "allowed": True}).encode()
        self.assertEqual(self.req("/api/test", "POST", body=body, origin=False)[0], 403)
        self.assertEqual(self.req("/api/test", "POST", body=body, token=False)[0], 403)
        code, out = self.req("/api/test", "POST", body=body)
        self.assertEqual((code, json.loads(out)["status"]), (200, "BLOKE"))

    def test_post_rejects_unknown_id_and_oversize(self):
        self.assertEqual(self.req("/api/test", "POST", body=b'{"id":"XX"}')[0], 400)
        self.assertEqual(self.req("/api/test", "POST", body=b'{"id":"' + b"a" * 3000 + b'"}')[0], 400)

    def test_sources_mark_passive(self):
        code, out = self.req("/api/sources")
        passive = {s["id"] for s in json.loads(out) if not s["available"]}
        self.assertEqual(passive, {"TR04", "N14"})

    def test_reports_download(self):
        self.assertEqual(self.req("/api/report.json")[0], 200)
        code, md = self.req("/api/report.md")
        self.assertEqual(code, 200)
        self.assertIn("Veri laboratuvarı raporu".encode(), md)


if __name__ == "__main__":
    unittest.main()
