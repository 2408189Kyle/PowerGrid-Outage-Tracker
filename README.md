# PowerGrid Outage Tracker

A responsive outage reporting and monitoring website for Batangas City, with a Lite interface for low or intermittent connectivity.

## Purpose of the Web System

PowerGrid Outage Tracker gives Batangas City residents and staff a shared place to report, monitor, and manage power outages. Residents can submit outage reports, locate affected areas on a map, follow repair statuses, and read announcements. Staff can review reports, update incident statuses, manage barangay and user records, and monitor the network demo.

## Backend Purpose

The Node.js and Express backend is the application's service layer and source of live data. It serves the web pages and provides REST API endpoints used by the frontend to:

- Register and authenticate resident and staff accounts, and manage profiles.
- Save outage reports and photos, retrieve outage history, and let authorized staff update or remove incidents.
- Provide barangay and feeder information, announcements, and feedback.
- Provide staff-only network status and simulated MQTT telemetry.

PostgreSQL with PostGIS stores the application's accounts, outage and location data, and related records. JWT authentication identifies signed-in users, while server-side role checks restrict staff-only operations. The `/health` endpoint checks that the backend can reach the database.

**A Wi-Fi connection alone is not enough to log in.** The browser must also be able to reach the PowerGrid backend and its database. For local development, start Docker Desktop, run `docker compose up -d` for the database and supporting services, then run `npm run dev` and keep it running. Open the site at `http://localhost:3002`. A hosted site also needs a deployed backend and database; hosting only the frontend files will not provide login or live data.

The Lite interface supports saved outage snapshots and locally queued reports when offline. Signing in and syncing queued reports still require the backend to be reachable.

## Technologies and Project Credits

- **Frontend:** HTML, CSS, and JavaScript
- **Backend:** Node.js and Express.js REST APIs
- **Database:** PostgreSQL with PostGIS
- **Network demo:** Mosquitto MQTT broker and a software heartbeat publisher
- **Offline Lite:** Service Worker, Cache API, and IndexedDB
- **Map:** Leaflet
- **Local services:** Docker Compose and MinIO for photo storage

The main and Lite pages are in `frontend/`. Express APIs and MQTT handling are in `backend/`. Database schema and demo data are in `database/migrations/`.

## Run Locally

Requirements: Node.js, npm, and Docker Desktop.

### What Docker Desktop does

Docker Desktop runs the Docker Engine that `docker compose` needs. In this project, Docker Compose uses it to run PostgreSQL/PostGIS and the supporting Mosquitto and MinIO services in containers. Docker Desktop does not start the website or its login API: `npm run dev` starts the Node.js/Express backend. Start Docker Desktop and wait until its engine is running before running the commands below, and leave it running while you use the local app.

```powershell
npm install
```

Set up `.env` from `.env.example`, then set a private `JWT_SECRET` of at least 32 characters and matching database credentials. Start the supporting services and website:

```powershell
docker compose up -d
npm run dev
```

On the computer running the server, open:

```text
http://localhost:3002/Login.html
http://localhost:3002/StaffLogin.html
http://localhost:3002/lite.html
```

These are local development addresses, not public website links. On a phone using the same Wi-Fi, replace `localhost` with the computer's LAN IP address. To open the site from GitHub on any device, the app must first be deployed to a public HTTPS host; GitHub stores this project's code but does not run its Express backend or database. No public website URL is configured yet.

Demo staff account: `staff@powergrid.ph` / `PowerGrid123`.

To try the MQTT network monitor, open another terminal and run:

```powershell
npm run mqtt:demo
```

This publishes simulated node heartbeats; no physical sensors are connected.

## Deploy on Vercel

The root `index.js` exports the Express application for Vercel, `api/[...path].js` routes API requests to Express, and `npm run build` copies the frontend into `public/` for Vercel to serve as static assets. Connect this GitHub repository to a Vercel project and deploy the `main` branch. The deployed site uses a public Vercel HTTPS URL instead of `localhost`.

Before deploying, configure these values in the Vercel project's **Settings → Environment Variables**. Do not commit production secrets or use the local `.env` values:

- `DATABASE_URL`: connection string for a hosted PostgreSQL database with the PostGIS extension enabled. Run the SQL migrations in `database/migrations/` against this database in order.
- `JWT_SECRET`: a private random secret at least 32 characters long.
- `PHOTO_STORAGE`: set to `minio`.
- `S3_ENDPOINT`, `S3_BUCKET`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`, and `S3_REGION`: credentials and endpoint for a hosted S3-compatible object store. Do not use the local MinIO endpoint or `127.0.0.1` in Vercel settings.

After deploying, check `https://<your-vercel-domain>/health`; it should return `{"ok":true,"database":"up"}`. Then open `https://<your-vercel-domain>/Login.html`. If the health check fails, verify the hosted database is reachable and the Vercel environment variables are set for the deployment environment.

The login, reporting, and database-backed APIs run through the Express application. The MQTT heartbeat consumer is started by the local `npm run dev` server, not by the Vercel request handler; live MQTT telemetry therefore needs a separate persistent worker and broker if it is required in production.

## Demo Lite Offline Mode

Lite must first be opened online so its app files can be cached. Tap **Refresh outage data** and save a text report. Then enable Airplane mode and reopen Lite: the saved outage snapshot and queued report should remain available. Restore the connection and tap **Sync queued reports**.

For a phone offline demo, use the website over **HTTPS**. A GitHub repository is source code, not a hosted website; `localhost` only refers to the device where it is opened, and a plain HTTP LAN address may not allow the phone to register the Service Worker needed for offline use.

## Test

```powershell
npm test -- --runInBand
```
