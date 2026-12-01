# PowerGrid Outage Tracker

A responsive outage reporting and monitoring website for Batangas City, with a Lite interface for low or intermittent connectivity.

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

## Demo Lite Offline Mode

Lite must first be opened online so its app files can be cached. Tap **Refresh outage data** and save a text report. Then enable Airplane mode and reopen Lite: the saved outage snapshot and queued report should remain available. Restore the connection and tap **Sync queued reports**.

For a phone offline demo, use the website over **HTTPS**. A GitHub repository is source code, not a hosted website; `localhost` only refers to the device where it is opened, and a plain HTTP LAN address may not allow the phone to register the Service Worker needed for offline use.

## Test

```powershell
npm test -- --runInBand
```
