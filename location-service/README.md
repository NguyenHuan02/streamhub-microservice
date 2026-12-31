# Location & Postal Code Microservice (`location-service`)

Standalone, **100% public (no authentication/authorization)** microservice providing standardized administrative divisions (**Province/City → Ward/Commune/Special Zone → Hamlet/Neighborhood**) and **National Postal Codes (Postcodes)**.

Pre-loaded with Vietnam's post-2025 2-tier administrative dataset (**34 Provinces/Cities**, **3,321 Wards/Communes**, **5-digit National Postcodes**, Decree `388/NQ-UBTVQH16`, `v5.2.0`) and international-ready via `country_code`.

## Standalone Database (`location_db`)
- `provinces` — Provinces / Centrally-run Cities + `postcode_prefix` & `default_postcode`
- `wards` — Wards / Communes / Special Zones + 5-digit `postcode`
- `hamlets` — Hamlets / Villages / Neighborhood Groups (auto-inherits ward `postcode`, extensible via API)
- `location_sync_logs` — Dataset sync & update audit trail

## Run Standalone (Docker)
```bash
docker compose up -d --build
```
- Swagger UI: `http://localhost:8087/api/v1/swagger-ui.html`
- Base API: `http://localhost:8087/api/v1/locations`

## Export Database for Handover
```bash
./export-db.sh location_db_backup.sql
```

## Public Endpoints (No Token Required)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/v1/locations/stats` | Dataset counts & decree version |
| `GET` | `/api/v1/locations/provinces?q=` | List/search provinces (accent-insensitive) |
| `GET` | `/api/v1/locations/provinces/{code}/wards?q=` | List/search wards in a province with postcodes |
| `GET` | `/api/v1/locations/wards/{wardCode}/hamlets?q=` | List/search hamlets/neighborhoods in a ward |
| `POST` | `/api/v1/locations/hamlets` | Create hamlet/neighborhood (auto-inherits postcode) |
| `POST` | `/api/v1/locations/hamlets/batch` | Batch import hamlets/neighborhoods |
| `GET` | `/api/v1/locations/postcode/{postcode}` | Reverse-lookup locations by postal code (2–5 digits) |
| `GET` | `/api/v1/locations/search?q=` | Unified accent-insensitive search across all levels |
| `POST` | `/api/v1/locations/format` | Format full address + postal code |
| `POST` | `/api/v1/locations/sync?source=GITHUB` | Sync latest official dataset online |
