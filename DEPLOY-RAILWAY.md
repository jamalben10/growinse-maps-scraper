# Deploy the Google Maps Scraper on Railway

This fork adds one deployment-only change: `SCRAPER_ALLOWED_HOSTS` lets the engine accept a public
Railway host while still requiring `X-API-Key`. `SCRAPER_ALLOWED_HOSTS=*` is rejected unless
`SCRAPER_API_KEY` is set.

## 1. Create the Railway service

1. Open https://railway.app/new
2. Choose **Deploy from GitHub repo**.
3. Select `jamalben10/growinse-maps-scraper`.
4. Railway detects the `Dockerfile` and starts building.

## 2. Add variables

In the service, open **Variables** and add:

```env
SCRAPER_API_KEY=<generate a long random value>
SCRAPER_ALLOWED_HOSTS=*
```

Keep the API key; Growinse must send the same value.

## 3. Generate a public domain

Open **Settings -> Networking -> Generate Domain**. Copy the `https://...up.railway.app` URL.

## 4. Connect Growinse

In AWS Amplify, add:

```env
GOOGLE_MAPS_SCRAPER_URL=https://<your-service>.up.railway.app
GOOGLE_MAPS_SCRAPER_API_KEY=<same key>
```

Redeploy the Amplify app.

## 5. Verify

```bash
curl https://<your-service>.up.railway.app/api/v1/jobs \
  -H "X-API-Key: <same key>"
```

A JSON list (usually `[]`) means the engine is reachable.

Then open Growinse -> Leads -> **Run scraper** and start a search.

## Notes

- The engine runs Chromium; the first build is large and may take several minutes.
- Railway's free/trial credit may not be enough for continuous scraping. Watch usage.
- This project is based on the AGPL-3.0 Google Maps Scraper Kit; keep `LICENSE` and the source public
  when you distribute it.
