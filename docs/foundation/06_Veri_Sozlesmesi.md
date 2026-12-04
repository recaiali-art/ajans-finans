# Veri sözleşmesi V1.0 taslağı
| Varlık | Alanlar |
|---|---|
| Instrument | id, symbol, exchange, asset_type, currency, timezone |
| Quote | instrument_id, price_decimal, change_pct, observed_at, received_at, source_id, delay_seconds, status |
| News | id, canonical_url, title, publisher, published_at, fetched_at, language, summary, content_hash |
| Event | id, country, scheduled_at, actual, forecast, previous, unit, source_id |
| Briefing | id, date_local, generated_at, sections, citations, coverage_status, version |
| Source | id, name, url, license_status, last_success_at, health |
| Watchlist | id, name, instrument_ids |
Status: fresh, delayed, stale, unavailable, market_closed, unknown. Null eksik demektir. Aynı enstrüman, kaynak ve observed_at benzersiz; düzeltmeler sürümlenir. Kaynak zaman damgası bilinmiyorsa null. Haber canonical URL ve hash ile dedup; farklı yayıncılar korunur. AI iddiası citation IDs ve uncertainty içerir. JSON export schema_version içerir. Bu belge henüz yürütülebilir JSON Schema değildir.
