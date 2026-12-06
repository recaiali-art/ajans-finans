import unittest, socket, ssl, urllib.error as e
from unittest.mock import patch
from email.message import Message
from lab import schema,run,classify,local_route,network_error,run_attempts
class Tests(unittest.TestCase):
 def test_local_routes(self):
  self.assertEqual(local_route("/"), "/")
  self.assertEqual(local_route("/?utm_source=local&ref=test"), "/")
  self.assertEqual(local_route("/test"), "/test")
  self.assertEqual(local_route("/test?x=1"), "/test")
  for invalid in ("http://example.com/", "//example.com/", "/other", "/\\\\other", "/#fragment"):
   self.assertNotEqual(local_route(invalid), "/")
 def test_network_classes(self):
  for ex,expected in [(socket.gaierror(-2,"private"),"DNS"),(ssl.SSLError("private"),"TLS"),(TimeoutError("private"),"TIMEOUT"),(ConnectionResetError("private"),"CONNECTION"),(OSError("private"),"NETWORK")]:
   with self.subTest(expected=expected):
    self.assertEqual(network_error(ex)[0],expected)
    with patch("lab.OPENER.open",side_effect=e.URLError(ex)):
     result=run("N13",True)
    self.assertEqual(result["error_class"],expected)
    self.assertEqual(result["status"],"BAŞARISIZ")
    self.assertNotIn("private",str(result))
 def test_http_failure(self):
  headers=Message()
  headers["Retry-After"]="12"
  with patch("lab.OPENER.open",side_effect=e.HTTPError("https://example.org",429,"private",headers,None)):
   result=run("N13",True)
  self.assertEqual(result["error_class"],"HTTP")
  self.assertEqual(result["http"],429)
  self.assertEqual(result["retry_after_seconds"],12)
  self.assertNotIn("private",str(result))
 def test_reference_period_is_not_publication(self):
  result=schema(b'[{},[{"date":"2024","value":1,"countryiso3code":"TUR","indicator":{"id":"FP.CPI.TOTL.ZG"}}]]',"wb")
  self.assertEqual(result["reference_date"],"2024")
  self.assertIsNone(result["published_at"])
  self.assertIsNone(result["age_seconds"])
 def test_tcmb_reference_date(self):
  result=schema(b'<Tarih_Date Tarih="04.12.2026"><Currency CurrencyCode="USD"><Unit>1</Unit></Currency></Tarih_Date>',"xml")
  self.assertEqual(result["reference_date"],"2026-12-04")
  self.assertIsNone(result["age_seconds"])
 def test_rss_publication_basis(self):
  result=schema(b'<rss><channel><item><title>x</title><link>https://example.org</link><pubDate>Fri, 04 Dec 2026 00:00:00 GMT</pubDate></item></channel></rss>',"rss")
  self.assertEqual(result["age_basis"],"publication")
  self.assertIsNone(result["reference_date"])
  self.assertIsNotNone(result["age_seconds"])
 def test_retry_opt_in(self):
  failure={"status":"BAŞARISIZ","error_class":"TIMEOUT"}
  success={"status":"KISMİ"}
  with patch("lab.run",side_effect=[failure,success]) as mocked, patch("lab.time.sleep") as wait:
   self.assertEqual(run_attempts("N13",True,True),[failure,success])
   self.assertEqual(mocked.call_count,2)
   wait.assert_called_once_with(2)
 def test_retry_stops(self):
  for failure in [{"status":"BAŞARISIZ","http":401},{"status":"BAŞARISIZ","http":403},{"status":"BAŞARISIZ","http":429},{"status":"BAŞARISIZ","http":503,"retry_after_seconds":30},{"status":"BAŞARISIZ","error_class":"TLS"},{"status":"BLOKE"}]:
   with patch("lab.run",return_value=failure) as mocked,patch("lab.time.sleep") as wait:
    self.assertEqual(len(run_attempts("N13",True,True)),1)
    mocked.assert_called_once()
    wait.assert_not_called()
 def test_no_retry_default(self):
  with patch("lab.run",return_value={"status":"BAŞARISIZ","error_class":"TIMEOUT"}) as mocked:
   self.assertEqual(len(run_attempts("N13",True)),1)
   mocked.assert_called_once()
 def test_strict_permission(self):
  with patch("lab.OPENER.open") as opener:
   self.assertEqual(run("TR05","true")["status"],"BLOKE")
   self.assertEqual(run("N14",True)["status"],"BLOKE")
   opener.assert_not_called()
 def test_gate(self): self.assertEqual(run("TR05",False)["status"],"BLOKE")
 def test_evds(self): self.assertEqual(run("TR04",True)["status"],"BLOKE")
 def test_xml(self): self.assertTrue(schema(b'<Tarih_Date Tarih="04.12.2026"><Currency CurrencyCode="USD"><Unit>1</Unit></Currency></Tarih_Date>',"xml")["schema_ok"])
 def test_dtd(self):
  with self.assertRaises(ValueError): schema(b'<!DOCTYPE x><x/>',"xml")
 def test_atom(self): self.assertTrue(schema(b'<feed xmlns="http://www.w3.org/2005/Atom"><entry><id>1</id><updated>2026-12-04T00:00:00Z</updated></entry></feed>',"atom")["schema_ok"])
 def test_rss(self): self.assertTrue(schema(b'<rss><channel><item><title>x</title><link>https://example.org</link><pubDate>Fri, 04 Dec 2026 00:00:00 GMT</pubDate></item></channel></rss>',"rss")["schema_ok"])
 def test_wb(self): self.assertTrue(schema(b'[{},[{"date":"2024","value":1,"countryiso3code":"TUR","indicator":{"id":"FP.CPI.TOTL.ZG"}}]]',"wb")["schema_ok"])
 def test_errors(self):
  for code in (401,403,429,500): self.assertNotEqual(classify(code),"HTTP hatası")
 def test_malformed(self):
  with self.assertRaises(ValueError): schema(b'not json',"cg")

class HTTPTests(unittest.TestCase):
 def setUp(self):
  import threading
  from http.server import HTTPServer
  from lab import Handler
  self.server=HTTPServer(("127.0.0.1",0),Handler)
  self.thread=threading.Thread(target=self.server.serve_forever,daemon=True)
  self.thread.start()
  self.addCleanup(self.server.server_close)
  self.addCleanup(self.thread.join,2)
  self.addCleanup(self.server.shutdown)
 def request(self,method,path,body=None,headers=None):
  from http.client import HTTPConnection
  conn=HTTPConnection("127.0.0.1",self.server.server_port,timeout=3)
  try:
   conn.request(method,path,body=body,headers=headers if headers is not None else {"Host":"127.0.0.1:8765"})
   res=conn.getresponse()
   return res.status,res.read(),dict(res.getheaders())
  finally: conn.close()
 def test_get_root_and_query(self):
  for path in ("/","/?utm_source=chatgpt.com"):
   status,body,headers=self.request("GET",path)
   self.assertEqual(status,200)
   self.assertIn(b"V1.1.1",body)
   self.assertEqual(headers["Cache-Control"],"no-store")
   self.assertEqual(headers["X-Content-Type-Options"],"nosniff")
 def test_get_rejects_other_route_and_host(self):
  self.assertEqual(self.request("GET","/other")[0],403)
  self.assertEqual(self.request("GET","/",headers={"Host":"example.invalid"})[0],403)
 def test_post_gate(self):
  from lab import TOKEN
  good={"Host":"127.0.0.1:8765","Origin":"http://127.0.0.1:8765","X-Lab-Token":TOKEN,"Content-Type":"application/json"}
  body=b'{"id":"TR05","allowed":false}'
  with patch("lab.OPENER.open") as opener:
   for key in ("Host","Origin","X-Lab-Token"):
    bad=dict(good);bad[key]="invalid"
    self.assertEqual(self.request("POST","/test",body,bad)[0],403)
   self.assertEqual(self.request("POST","/test?x=1",body,good)[0],403)
   opener.assert_not_called()
 def test_post_blocked_and_invalid(self):
  import json
  from lab import TOKEN
  headers={"Host":"127.0.0.1:8765","Origin":"http://127.0.0.1:8765","X-Lab-Token":TOKEN,"Content-Type":"application/json"}
  with patch("lab.OPENER.open") as opener:
   for body in (b'{"id":"TR05","allowed":false}',b'{"id":"TR04","allowed":true}',b'{"id":"N14","allowed":true}'):
    status,raw,_=self.request("POST","/test",body,headers)
    self.assertEqual(status,200)
    self.assertEqual(json.loads(raw)["status"],"BLOKE")
   for body in (b'not json',b'{"id":"unknown"}',b'x'*2049):
    self.assertEqual(self.request("POST","/test",body,headers)[0],400)
   opener.assert_not_called()

if __name__=="__main__": unittest.main()
