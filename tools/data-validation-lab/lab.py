import os, json, time, secrets, datetime as dt, urllib.request as u, urllib.error as e, xml.etree.ElementTree as ET
import socket, ssl
from http.client import HTTPException
from http.server import HTTPServer, BaseHTTPRequestHandler
from pathlib import Path
from urllib.parse import urlsplit
from email.utils import parsedate_to_datetime
TOKEN=secrets.token_urlsafe(32)
SOURCES={
"TR05":("TCMB XML","https://www.tcmb.gov.tr/kurlar/today.xml","xml",""),
"G01":("Dünya Bankası","https://api.worldbank.org/v2/country/TUR/indicator/FP.CPI.TOTL.ZG?format=json&per_page=2","wb",""),
"N12":("FED RSS","https://www.federalreserve.gov/feeds/press_all.xml","rss",""),
"N13":("ECB RSS","https://www.ecb.europa.eu/rss/press.html","rss",""),
"G13":("CoinGecko Demo","https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=usd&include_last_updated_at=true","cg","COINGECKO_DEMO_API_KEY"),
"TR04":("EVDS3 — uç nokta teyidi bekliyor","","json","EVDS_API_KEY"),
"N14":("SEC Atom — izin ve uç nokta teyidi bekliyor","","atom","")}
class NoRedirect(u.HTTPRedirectHandler):
 def redirect_request(self,*args,**kwargs): return None
OPENER=u.build_opener(u.ProxyHandler({}),NoRedirect())
def now(): return dt.datetime.now(dt.timezone.utc)
def schema(body,kind):
 dates=[]; ids=[]; missing=0
 if kind in ("xml","rss","atom"):
  if b"<!DOCTYPE" in body.upper() or b"<!ENTITY" in body.upper(): raise ValueError("XML DTD")
  root=ET.fromstring(body)
  if kind=="xml":
   if root.tag!="Tarih_Date": raise ValueError("root")
   rows=root.findall("Currency"); dates=[root.get("Tarih","")]; ids=[r.get("CurrencyCode") for r in rows]
   missing=sum(not r.get("CurrencyCode") or not r.findtext("Unit") for r in rows)
  elif kind=="rss":
   if root.tag!="rss": raise ValueError("root")
   rows=root.findall("channel/item"); ids=[r.findtext("guid") or r.findtext("link") for r in rows]; dates=[r.findtext("pubDate") for r in rows]
   missing=sum(not r.findtext("title") or not r.findtext("link") or not r.findtext("pubDate") for r in rows)
  else:
   ns="{http://www.w3.org/2005/Atom}"
   if root.tag!=ns+"feed": raise ValueError("root")
   rows=root.findall(ns+"entry"); ids=[r.findtext(ns+"id") for r in rows]; dates=[r.findtext(ns+"updated") for r in rows]; missing=sum(not a or not b for a,b in zip(ids,dates))
 else:
  obj=json.loads(body)
  if kind=="wb":
   if not isinstance(obj,list) or len(obj)!=2 or not isinstance(obj[1],list): raise ValueError("shape")
   rows=obj[1]; ids=[r.get("date") for r in rows]; dates=ids
   missing=sum(r.get("value") is None or r.get("countryiso3code")!="TUR" or r.get("indicator",{}).get("id")!="FP.CPI.TOTL.ZG" for r in rows)
  elif kind=="cg":
   r=obj["bitcoin"]; rows=[r]; ids=["bitcoin"]; missing=int(not isinstance(r.get("usd"),(int,float)) or not isinstance(r.get("last_updated_at"),(int,float))); dates=[r.get("last_updated_at")]
  else: raise ValueError("unsupported")
 parsed=[]
 for d in dates:
  try:
   if isinstance(d,(int,float)): x=dt.datetime.fromtimestamp(d,dt.timezone.utc)
   elif kind=="wb": x=dt.datetime(int(d),1,1,tzinfo=dt.timezone.utc)
   elif kind=="xml": x=dt.datetime.strptime(d,"%d.%m.%Y").replace(tzinfo=dt.timezone(dt.timedelta(hours=3)))
   elif kind=="rss": x=parsedate_to_datetime(d)
   else: x=dt.datetime.fromisoformat(d.replace("Z","+00:00"))
   if x.tzinfo is not None: parsed.append(x.astimezone(dt.timezone.utc))
  except (ValueError,TypeError,AttributeError,OverflowError): pass
 latest=max(parsed) if parsed else None
 reference_date=(str(latest.year) if kind=="wb" else latest.astimezone(dt.timezone(dt.timedelta(hours=3))).date().isoformat()) if latest and kind in ("wb","xml") else None
 published_at=latest.isoformat() if latest and kind=="rss" else None
 provider_updated_at=latest.isoformat() if latest and kind in ("cg","atom") else None
 return {"reference_date":reference_date,"published_at":published_at,"provider_updated_at":provider_updated_at,"age_basis":"publication" if published_at else "provider_update" if provider_updated_at else None,"count":len(rows),"missing":missing,"duplicates":len(ids)-len(set(ids)),"date_errors":len(dates)-len(parsed),"source_date":published_at or provider_updated_at or reference_date,"age_seconds":round((now()-latest).total_seconds()) if published_at or provider_updated_at else None,"schema_ok":bool(rows) and missing==0 and len(ids)==len(set(ids)) and len(parsed)==len(dates)}
def classify(code): return {401:"Kimlik doğrulama",403:"Yetki",429:"Kota"}.get(code,"Sunucu" if 500<=code<=599 else "HTTP hatası")
def network_error(ex):
 cause=ex.reason if isinstance(ex,e.URLError) else ex
 if isinstance(cause,socket.gaierror): return "DNS", "DNS çözümleme hatası"
 if isinstance(cause,ssl.SSLError): return "TLS", "TLS/SSL bağlantı veya sertifika hatası"
 if isinstance(cause,TimeoutError): return "TIMEOUT", "Bağlantı veya okuma zaman aşımı"
 if isinstance(cause,ConnectionError): return "CONNECTION", "Bağlantı hatası"
 return "NETWORK", "Sınıflandırılamayan ağ hatası"

def run(sid,allowed):
 name,url,kind,key=SOURCES[sid]; r={"id":sid,"at":now().isoformat(),"status":"BLOKE","reason":"İzin veya uç nokta eksik","accuracy":"Bağımsız doğrulama bekliyor","market_delay":"Ölçülmedi"}
 if allowed is not True or not url: return r
 if key and not os.getenv(key): r["reason"]="Yerel anahtar eksik"; return r
 headers={"User-Agent":"AjansFinansValidationLab/1.0","Accept":"application/json, application/xml, text/xml, application/rss+xml"}
 if key: headers["x-cg-demo-api-key"]=os.environ[key]
 start=time.monotonic()
 try:
  with OPENER.open(u.Request(url,headers=headers),timeout=12) as res:
   r["http"]=res.status; r["content_type"]=res.headers.get_content_type()
   r["quota"]={k:int(v) for k in ("X-RateLimit-Remaining","X-RateLimit-Limit","Retry-After") if (v:=res.headers.get(k,"")).isdigit() and len(v)<12}
   body=res.read(2_000_001)
   if len(body)>2_000_000: raise ValueError("size")
   r["retrieved_at"]=now().isoformat(); r.update(schema(body,kind)); r["status"]="KISMİ" if r["schema_ok"] else "BAŞARISIZ"; r["error_class"]=None if r["schema_ok"] else "SCHEMA"; r["reason"]="Şema kontrolü; doğruluk ve haklar ayrıca teyit"
 except e.HTTPError as ex:
  r.update(status="BAŞARISIZ",http=ex.code,error_class="HTTP",reason=classify(ex.code))
  v=ex.headers.get("Retry-After","")
  if v.isdigit() and len(v)<12:r["retry_after_seconds"]=int(v)
 except (OSError,e.URLError,HTTPException) as ex:
  category,reason=network_error(ex)
  r.update(status="BAŞARISIZ",error_class=category,reason=reason)
 except (ValueError,KeyError,TypeError,AttributeError,ET.ParseError): r.update(status="BAŞARISIZ",error_class="SCHEMA",reason="Şema / boyut hatası")
 r["elapsed_ms"]=round((time.monotonic()-start)*1000)
 return r
def local_route(target):
 if not target.startswith("/") or target.startswith("//") or "\\" in target or "#" in target:
  return None
 return urlsplit(target).path

def run_attempts(sid,allowed,retry=False):
 attempts=[run(sid,allowed)]
 first=attempts[0]
 # No automatic retry on quota, authorization, TLS or ambiguous errors.
 if retry is True and first.get("status")=="BAŞARISIZ" and not first.get("retry_after_seconds") and (first.get("error_class") in ("TIMEOUT","CONNECTION") or first.get("http") in (502,503,504)):
  time.sleep(2)
  attempts.append(run(sid,allowed))
 return attempts

class Handler(BaseHTTPRequestHandler):
 def log_message(self,*args): pass
 def send(self,body,kind,status=200):
  self.send_response(status); self.send_header("Content-Type",kind); self.send_header("Cache-Control","no-store"); self.send_header("X-Content-Type-Options","nosniff"); self.send_header("Content-Security-Policy","default-src 'self'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'"); self.end_headers(); self.wfile.write(body)
 def do_GET(self):
  if self.headers.get("Host")!="127.0.0.1:8765" or local_route(self.path)!="/": self.send(b"", "text/plain",403);return
  self.send(Path(__file__).with_name("index.html").read_text(encoding="utf-8").replace("__TOKEN__",TOKEN).encode(),"text/html; charset=utf-8")
 def do_POST(self):
  if self.path!="/test" or self.headers.get("Host")!="127.0.0.1:8765" or self.headers.get("Origin")!="http://127.0.0.1:8765" or self.headers.get("X-Lab-Token")!=TOKEN: self.send(b"{}", "application/json",403);return
  try:
   n=int(self.headers.get("Content-Length","0"))
   if not 0<n<=2048: raise ValueError()
   data=json.loads(self.rfile.read(n)); sid=data["id"]
   if sid not in SOURCES: raise ValueError()
   attempts=run_attempts(sid,data.get("allowed") is True,data.get("retry") is True)
   result=dict(attempts[-1], attempts=attempts)
   self.send(json.dumps(result,ensure_ascii=False).encode(),"application/json")
  except (ValueError,KeyError,TypeError): self.send(b"{}", "application/json",400)
if __name__=="__main__":
 print("http://127.0.0.1:8765"); HTTPServer(("127.0.0.1",8765),Handler).serve_forever()
