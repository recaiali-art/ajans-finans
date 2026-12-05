# 66 veri kaynağı

5 Aralık 2026 · Kaynak kontrol noktası: `23f9d685f7abefe3dea287116d4bdd358fcc57b4`

66/66 benzersiz kayıt üç matriste eşleşti. TR=17, G=22, N=27. Aşağıdaki katalog tarihsel kaynak metnidir; kaynak başına canlı doğrulama değildir. Tarihsel canlı başarı kanıtı bulunanlar TR05, G01, N12, N13; G13 anahtar/izin koşullu, TR04 ve N14 uç nokta/izin eksikliğiyle bloke.

# Birleşik kaynak kaydı V1.0 — 2026-12-04
66 katalog kaydı; aynı kurumun farklı endpoint ve ürünleri ayrı kalır. Ortak sağlayıcı eşlemesi izin matrisinde. F0.3–5 orijinal kayıtları değiştirilmedi; aşağıda kaynak satırları kendi şemalarıyla korunur.

## F0.3_TR_Data_Catalog_V1.0.md
# Türkiye veri kataloğu V1.0 — 2026-12-04
Doküman araştırması; API çağrısı, abonelik ve lisans onayı yapılmadı. P1 resmi, P2 ticari, P3 alternatif. Ücretler USD/TL olarak kaynakta görüldüğü biçimde; vergi ve ek lisans hariç olabilir.
| ID | Kaynak / URL | Veri | Erişim / güncellik | Maliyet ve hak | Karar |
|---|---|---|---|---|---|
| TR01 | BIST https://www.borsaistanbul.com/veriler | Endeks, pay, VIOP, bülten | Web; gösterge 15 dk gecikmeli | Görüntüleme ücretsiz; dağıtım ve gösterimsiz kullanım lisanslı | Referans, otomasyon izin bekler |
| TR02 | BIST https://datastore.borsaistanbul.com | Tarihsel veri | Portal; paket bazlı | Ücret/izin teklif | İhtiyaç halinde |
| TR03 | MKK https://apiportal.mkk.com.tr/ | KAP bildirim, şirket, fon, hak kullanımı | Hesap onayı, API key, test; üretim IP yetkisi | Portal ücretsiz; üretim sözleşmesi ve ücret teyidi | Öncelikli resmi pilot |
| TR04 | TCMB https://evds3.tcmb.gov.tr/ | Faiz, rezerv, para, kredi, makro, kur | REST JSON/CSV/XML; seri bazlı günlük/haftalık/aylık | Kaynak göstererek kullanım/yayın; anahtar ve kota teyidi | P1 |
| TR05 | TCMB https://www.tcmb.gov.tr/kurlar/today.xml | Gösterge alış/satış | XML; iş günü 15:30 belirleme, fiili yayın kontrolü | Açık erişim; TCMB şartları | P1, canlı kur değil |
| TR06 | TÜİK https://data.tuik.gov.tr/ | TÜFE, ÜFE, GSYH, işgücü | Web/indirme; yayın takvimi | Açık görüntüleme; otomasyon ve yeniden yayın koşulları teyit | P1 |
| TR07 | TÜİK https://tuik.gov.tr/Kurumsal/Veri_Takvimi | Ulusal veri takvimi | Web; kurum/tarih/saat | Açık görüntüleme; API ve hak teyit | P1, manuel başlangıç |
| TR08 | Takasbank https://www.tefas.gov.tr/ | Yatırım fonu fiyat/getiri | Web; değerleme günü, canlı değil | API sözleşmesi ve kota bilinmiyor | P1 referans, otomasyon bekler |
| TR09 | EGM https://www.egm.org.tr/fonlar/bireysel-emeklilik-fon-alim-satim-platformu-befas/befas-bilgilendirme-platformu/ | BES fon getirisi, risk, rating | Web; dönemsel | Açık görüntüleme; API/hak teyit | P1 referans |
| TR10 | BIST https://www.borsaistanbul.com/veriler/kiymetli-madenler-ve-kiymetli-taslar-piyasasi/referans-fiyatlar | Altın, gümüş, platin, paladyum | XML bağlantısı; seans referansı TRY/kg | Görüntüleme açık; otomasyon/yayın hak teyit | P1 referans |
| TR11 | Matriks https://www.matriksdata.com/website/urunlerimiz/kurumsal-hizmet-ve-servisler/veri-ve-icerik-saglayici-servisler/xml-feeder | BIST/VIOP, FX, haber | XML/IP; gecikmeli/kapanış; FX pakete bağlı | Teklif + olası BIST lisansı; yeniden dağıtım yok | P2 |
| TR12 | istfin https://api.istfin.com/docs | BIST fiyat, OHLC, temel veri | REST bearer; temel 15 dk, canlı plan fiyat/endeks canlı, hacim 15 dk | Fiyat ve yetkili dağıtıcı durumu teyit | P2 aday |
| TR13 | Finnet https://www.finnet.com.tr/FinnetStore/Tr/Urun/FinnetMetastockDownloaderStandart | Tarihsel BIST, FX, makro | Dosya aktarımı; API değil | Ticari; fiyat/hak teyit | P2 tarihsel alternatif |
| TR14 | Trading Economics https://tradingeconomics.com/api/pricing.aspx | Takvim, beklenti, makro, FX/emtia | REST/key; plan bazlı | Standard $199/ay, 500 REST istek/ay; $49 deneme haftası; dağıtım ayrı | P2 ertelenebilir |
| TR15 | borsapy https://github.com/saidsurucu/borsapy | BIST, fon, KAP, EVDS | Python; upstream bağımlı | Kod Apache-2.0; veri hakkı ayrı | P3 koşullu |
| TR16 | Tefas-API https://github.com/eneshikmetkayim/Tefas-API | Fon verisi | Topluluk HTTP istemcisi | Lisans ve resmi otomasyon izni doğrulanmadı | P3 beklet; WAF atlatma yok |
| TR17 | Foreks/Forinvest | Piyasa verisi | Ticari API ayrıntısı doğrulanmadı | Teklif ve hak teyit | P2 araştırılacak |


## F0.4_Global_Data_Catalog_V1.0.md
# F0.4 — Küresel veri kataloğu V1.0
2026-12-04. Doküman araştırması; canlı API ve SLA ölçümü yok. A: birincil belge incelendi; B: ikincil kanıt; C: aday, şartlar doğrulanmadı. Fiyat USD, vergi ve borsa ek ücretleri hariç; satın alma yok.
| ID | Kaynak | Kapsam | Erişim, kota, gecikme | Hak ve karar | Kanıt |
|---|---|---|---|---|---|
| G01 | [World Bank](https://datahelpdesk.worldbank.org/knowledgebase/articles/889392) | Küresel makro | V2, anahtarsız, dönemsel, kota teyit | Ücretsiz, atıf, üçüncü taraf istisnası; pilot | A |
| G02 | [IMF](https://www.imf.org/en/About/copyright-and-terms) | WEO, ödemeler dengesi, emtia | İstatistik veri setleri; API sürüm/kota teyit | İstatistik verisi atıf ve doğruluk koşullu; ticari izin teyit | A |
| G03 | [FRED](https://fred.stlouisfed.org/docs/api/fred/) | ABD makro, tahvil, emtia | V1/V2, anahtar; kota teyit | [Şartlar](https://fred.stlouisfed.org/legal/) arşiv/cache ve AI kısıtları; entegrasyon beklet | A |
| G04 | [ECB](https://data.ecb.europa.eu/) | Euro kuru, faiz, tahvil | SDMX aday; seri sıklığı | Atıf ve seri hakları teyit | C |
| G05 | [Eurostat](https://ec.europa.eu/eurostat/) | AB makro | API aday, dönemsel | Lisans/kota teyit | C |
| G06 | [BLS](https://www.bls.gov/developers/) | ABD TÜFE, istihdam | API aday, yayın takvimi | Kota ve hak teyit | C |
| G07 | [BEA](https://www.bea.gov/resources/for-developers) | ABD GSYH/PCE | API aday | Kota ve hak teyit | C |
| G08 | [SEC EDGAR](https://www.sec.gov/search-filings/edgar-application-programming-interfaces) | ABD şirket bildirim/XBRL | JSON, anahtarsız, gün içi | Fair access ve belge hakları teyit | A |
| G09 | [EIA](https://www.eia.gov/opendata/) | Brent/WTI spot, enerji | API aday, seri bazlı | Anahtar/kota/hak teyit | C |
| G10 | [Alpha Vantage](https://www.alphavantage.co/support/) | Hisse, FX, emtia | 25 istek/gün ücretsiz; ABD canlı ve 15 dk premium | Ücretli fiyat ve gösterim/arsiv hakları teyit | A |
| G11 | [Twelve Data](https://twelvedata.com/pricing) | Hisse, FX, kripto, emtia | Basic 8 kredi/dk, 800/gün; Grow 55 kredi/dk $29/ay, Pro 610 $99/ay | Basic non-display; Grow internal display, global EOD; Pro EU canlı; borsa ekleri ve endeks teyit | A |
| G12 | [Finnhub](https://api.finnhub.io/) | ABD hisse, FX, kripto, haber | 60/dk ücretsiz ikincil kanıt; uluslararası EOD/LSE 15 dk plan bazlı | Kişisel kullanım şartı ve kota birincil teyit | B |
| G13 | [CoinGecko](https://www.coingecko.com/en/api/pricing) | BTC/ETH, piyasa değeri | Demo 10k/ay, 100/dk, 60 sn+; Basic $35/ay, 100k, 300/dk, 10 sn+ | Demo atıf; yeniden dağıtım ayrı; pilot | A |
| G14 | [Yahoo/yfinance](https://github.com/ranaroussi/yfinance) | Küresel fiyat | Resmi garantili API değil; kota bilinmiyor | Veri hakları ve otomasyon teyit; zorunlu kaynak değil | C |
| G15 | [OpenBQ](https://github.com/openbq-org/OpenBB) | Adaptör katmanı | Sağlayıcıya bağlı | F0.2 açık denetim; veri lisansı sağlamaz | C |
| G16 | [Kraken](https://docs.kraken.com/api/) | Borsaya özgü kripto | REST/WS aday | Kota, kullanım hakları teyit | C |
| G17 | [Coinbase](https://docs.cdp.coinbase.com/) | Borsaya özgü kripto | REST/WS aday | Kota, kullanım hakları teyit | C |
| G18 | [Trading Economics](https://tradingeconomics.com/api/pricing.aspx) | Takvim, konsensüs | F0.3 kaydı $199/ay, 500 istek/ay; yeniden teyit | Ticari hak ayrı | C |
| G19 | [JPX](https://www.jpx.co.jp/english/) | Japonya | Resmi borsa referansı | API/dağıtım ve endeks hakları teyit | C |
| G20 | [Euronext](https://www.euronext.com/) | Avrupa | Resmi borsa referansı | Paket ve gecikme teyit | C |
| G21 | [Nasdaq](https://www.nasdaq.com/) | ABD | Resmi borsa referansı | Paket ve endeks hakları teyit | C |
| G22 | [BIS](https://data.bis.org/) | Küresel kredi, kur, bankacılık | SDMX aday | Seri hakları/kota teyit | C |


## F0.5_News_Source_Catalog_V1.0.md
# F0.5 Haber kaynakları kataloğu — 2026-12-04
A: birincil belge görüldü; B: ikincil kaynak; C: araştırılacak aday. Hiçbir feed canlı olarak test edilmedi. RSS erişimi telif izni değildir. Her satır için F0.6 hak ve F0.7 erişim kapısı geçerli.
| ID | Kaynak | Erişim / kapsam | Kanıt | Karar |
|---|---|---|---|---|
| N01 | TCMB https://www.tcmb.gov.tr/ | Basın duyuruları, RSS aday | B | Resmi pilot |
| N02 | KAP https://www.kap.org.tr/ | MKK API, F0.3 sözleşme | C | Yetki sonrası |
| N03 | TÜİK https://data.tuik.gov.tr/ | Bülten/takvim | C | Resmi pilot |
| N04 | SPK https://spk.gov.tr/ | Haftalık bülten | C | Resmi pilot |
| N05 | BDDK https://www.bddk.org.tr/ | Duyurular | C | Resmi pilot |
| N06 | Hazine https://www.hmb.gov.tr/ | Borçlanma ve açıklama | C | Resmi pilot |
| N07 | AA https://www.aa.com.tr/tr/ekonomi | Ekonomi RSS aday; teyithattı ayrı | B | Hak teyidi |
| N08 | Bloomberg HT https://www.bloomberght.com/rss/tum-haberler.xml | RSS | B | Hak teyidi |
| N09 | Dünya https://www.dunya.com/ | RSS aday | B | Hak teyidi |
| N10 | Ekonomim https://www.ekonomim.com/ | RSS aday | B | Hak teyidi |
| N11 | Enerji Günlüğü https://www.enerjigunlugu.net/ | RSS aday | B | Hak teyidi |
| N12 | Fed https://www.federalreserve.gov/feeds/feeds.htm | RSS para politikası, konuşma, istatistik | A | Resmi pilot |
| N13 | ECB https://www.ecb.europa.eu/home/html/rss.en.html | RSS açıklama, konuşma, istatistik | A | Resmi pilot |
| N14 | SEC https://www.sec.gov/ | EDGAR Atom aday | B | Fair access |
| N15 | IMF https://www.imf.org/ | Duyuru | C | Hak teyidi |
| N16 | World Bank https://www.worldbank.org/ | Duyuru | C | Hak teyidi |
| N17 | Reuters https://www.reuters.com/ | Lisanslı haber / bağlantı | C | Otomasyon beklet |
| N18 | Bloomberg https://www.bloomberg.com/feeds/markets/news.rss | RSS | B | Hak teyidi |
| N19 | FT https://www.ft.com/markets?format=rss | RSS | B | Paywall korunur |
| N20 | CNBC https://www.cnbc.com/ | RSS aday | C | Hak teyidi |
| N21 | GDELT Project https://www.gdeltproject.org/ | DOC 2.0, GKG, Events | B | Keşif pilotu |
| N22 | GDELT Cloud https://gdeltcloud.com/acceptable-use | Ayrı ticari servis | A | Free değerlendirme; üretim yok |
| N23 | NewsAPI https://newsapi.org/pricing | 100/gün, 24s gecikme, dev only; $449/ay Business | A | Test dışında kapalı |
| N24 | GNews https://gnews.io/pricing | 100/gün, 12s gecikme, 10 sonuç; €49.99/ay Essential | A | Kişisel/noncommercial pilot, şart teyidi |
| N25 | Marketaux https://www.marketaux.com/ | Finans haber/entity API | C | Kota/fiyat/hak teyidi |
| N26 | Finnhub https://finnhub.io/ | Şirket haberleri | C | F0.4 hak/kota açık |
| N27 | Google News RSS | Keşif, garantisiz | C | Resmi API değil; hak teyidi |
Kanıt: https://bulten.tespam.org/index.php?lang=en&p=methodology ; https://feeder.co/tr/discover/46aaf35968/bloomberght-com ; https://feeder.co/knowledge-base/rss-content/bloomberg-rss-feeds/ ; https://feeder.co/tr/knowledge-base/rss-content/finance-news-rss-feeds/ ; https://gdeltcloud.com/gdelt-api ; https://newsapi.org/terms ; https://gnews.io/faq . AA teyithattı RSS ekonomi genel akışının kanıtı değildir.


# 66 kaynak kayıtlı erişim matrisi
F0.6 hak matrisi baz alınmıştır. 5 kaynakta erişim denemesi başarısız (ortam), 61 kaynak bloke/denenmedi; 0 veri yanıtı. Başarısızlık sağlayıcıya atfedilmez. Şema, doğruluk, güncellik, gecikme, kota, HTTP hata yönetimi tüm satırlarda ölçülmedi. Katalog kimlikleri korunur.
| ID | Kaynak | Sonuç | Neden |
|---|---|---|---|
| TR01 | BIST | BLOKE / denenmedi | BIST lisansı |
| TR02 | BIST | BLOKE / denenmedi | BIST lisansı |
| TR03 | MKK/KAP | BLOKE / denenmedi | MKK test hesabı ve sözleşme |
| TR04 | TCMB | BLOKE / denenmedi | EVDS anahtarı ve kota |
| TR05 | TCMB | ERİŞİM DENEMESİ BAŞARISIZ (ortam) | DNS exit 6; web erişilemedi |
| TR06 | TÜİK | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR07 | TÜİK | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR08 | Takasbank https://www.tefas.gov.tr/ | BLOKE / denenmedi | TEFAS resmi otomasyon izni |
| TR09 | EGM https://www.egm.org.tr/fonlar/bireysel-emeklilik-fon-alim-satim-platformu-befas/befas-bilgilendirme-platformu/ | BLOKE / denenmedi | BEFAS resmi otomasyon izni |
| TR10 | BIST | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR11 | Matriks https://www.matriksdata.com/website/urunlerimiz/kurumsal-hizmet-ve-servisler/veri-ve-icerik-saglayici-servisler/xml-feeder | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR12 | istfin https://api.istfin.com/docs | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR13 | Finnet https://www.finnet.com.tr/FinnetStore/Tr/Urun/FinnetMetastockDownloaderStandart | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR14 | Trading Economics | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| TR15 | borsapy https://github.com/saidsurucu/borsapy | BLOKE / denenmedi | Upstream hakları ve runtime |
| TR16 | Tefas-API https://github.com/eneshikmetkayim/Tefas-API | BLOKE / denenmedi | Upstream hakları ve runtime |
| TR17 | Foreks/Forinvest | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G01 | World Bank | ERİŞİM DENEMESİ BAŞARISIZ (ortam) | DNS exit 6; web erişilemedi |
| G02 | IMF | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G03 | [FRED](https://fred.stlouisfed.org/docs/api/fred/) | BLOKE / denenmedi | FRED anahtar ve API özel şartı |
| G04 | ECB | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G05 | [Eurostat](https://ec.europa.eu/eurostat/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G06 | [BLS](https://www.bls.gov/developers/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G07 | [BEA](https://www.bea.gov/resources/for-developers) | BLOKE / denenmedi | Anahtar ve hak |
| G08 | SEC | ERİŞİM DENEMESİ BAŞARISIZ (ortam) | Web erişilemedi; doğrudan HTTP denenmedi |
| G09 | [EIA](https://www.eia.gov/opendata/) | BLOKE / denenmedi | Anahtar ve hak |
| G10 | [Alpha Vantage](https://www.alphavantage.co/support/) | BLOKE / denenmedi | Anahtar ve hak |
| G11 | [Twelve Data](https://twelvedata.com/pricing) | BLOKE / denenmedi | Anahtar; Basic gösterim yasak |
| G12 | Finnhub | BLOKE / denenmedi | Anahtar ve hak |
| G13 | [CoinGecko](https://www.coingecko.com/en/api/pricing) | BLOKE / denenmedi | Demo anahtar ve plan |
| G14 | [Yahoo/yfinance](https://github.com/ranaroussi/yfinance) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G15 | [OpenBQ](https://github.com/openbq-org/OpenBB) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G16 | [Kraken](https://docs.kraken.com/api/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G17 | [Coinbase](https://docs.cdp.coinbase.com/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G18 | Trading Economics | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G19 | [JPX](https://www.jpx.co.jp/english/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G20 | [Euronext](https://www.euronext.com/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G21 | [Nasdaq](https://www.nasdaq.com/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| G22 | [BIS](https://data.bis.org/) | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N01 | TCMB | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N02 | MKK/KAP | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N03 | TÜİK | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N04 | SPK https://spk.gov.tr/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N05 | BDDK https://www.bddk.org.tr/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N06 | Hazine https://www.hmb.gov.tr/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N07 | AA https://www.aa.com.tr/tr/ekonomi | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N08 | Bloomberg HT https://www.bloomberght.com/rss/tum-haberler.xml | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N09 | Dünya https://www.dunya.com/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N10 | Ekonomim https://www.ekonomim.com/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N11 | Enerji Günlüğü https://www.enerjigunlugu.net/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N12 | Fed https://www.federalreserve.gov/feeds/feeds.htm | ERİŞİM DENEMESİ BAŞARISIZ (ortam) | DNS exit 6; web erişilemedi |
| N13 | ECB | ERİŞİM DENEMESİ BAŞARISIZ (ortam) | DNS exit 6; web erişilemedi |
| N14 | SEC | BLOKE / denenmedi | Atom URL ve fair access |
| N15 | IMF | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N16 | World Bank | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N17 | Reuters https://www.reuters.com/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N18 | Bloomberg https://www.bloomberg.com/feeds/markets/news.rss | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N19 | FT https://www.ft.com/markets?format=rss | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N20 | CNBC https://www.cnbc.com/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N21 | GDELT Project https://www.gdeltproject.org/ | BLOKE / denenmedi | GDELT upstream hakları |
| N22 | GDELT Cloud https://gdeltcloud.com/acceptable-use | BLOKE / denenmedi | Değerlendirme şartları |
| N23 | NewsAPI https://newsapi.org/pricing | BLOKE / denenmedi | Anahtar; yalnız geliştirme |
| N24 | GNews https://gnews.io/pricing | BLOKE / denenmedi | Anahtar ve plan |
| N25 | Marketaux https://www.marketaux.com/ | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
| N26 | Finnhub | BLOKE / denenmedi | Anahtar ve hak |
| N27 | Google News RSS | BLOKE / denenmedi | Kaynak/endpoint ve hak teyidi gerekli |
