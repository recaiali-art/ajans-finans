import unittest, socket, ssl, urllib.error as e
from unittest.mock import patch
from email.message import Message
from lab import schema,run,classify,local_route,network_error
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
if __name__=="__main__": unittest.main()
