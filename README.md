# PowerGrid Outage Tracker

A responsive web system for reporting and monitoring power outages in Batangas City. It includes a main system for residents and staff, a low-network Lite interface, REST APIs, PostgreSQL/PostGIS storage, MQTT node telemetry, and local object storage.

## System Components

### Frontend

| Location | Purpose |
|---|---|
| `frontend/index.html` | Main staff dashboard and network monitor |
| `frontend/Login.html` | Resident login and registration |
| `frontend/StaffLogin.html` | Staff login |
| `frontend/script.js` | Main dashboard behavior and API calls |
| `frontend/Auth.js` | Authentication and authorized API requests |
| `frontend/style.css` | Main system responsive design |
| `frontend/lite.html` | Lite system interface |
| `frontend/lite.js` | Lite system data, offline queue, and synchronization |

The main frontend is served by Express. It does not require a separate frontend server.

### Backend

| Location | Purpose |
|---|---|
| `backend/app.js` | Express application and API routes |
| `backend/server.js` | Server startup and MQTT consumer startup |
| `backend/routes/` | Authentication, users, incidents, barangays, feedback, announcements, and network APIs |
| `backend/services/mqtt-heartbeat.js` | MQTT heartbeat validation and PostgreSQL updates |
| `backend/config/db.js` | PostgreSQL/PostGIS connection |
| `database/migrations/` | Database schema and demo data |

The backend runs on Node.js and Express at `http://localhost:3002`.

### Supporting services

- PostgreSQL with PostGIS: stores users, incidents, reports, barangays, feeders, nodes, and heartbeats.
- Mosquitto: receives MQTT node heartbeat messages.
- MinIO: stores uploaded report photos in local development.
- Docker Compose: starts the database, Mosquitto, and MinIO services.

## Requirements

- Node.js and npm
- Docker Desktop
- PostgreSQL, Mosquitto, and MinIO are provided through Docker Compose

## Run the Main System

1. Open a terminal in the project folder.

2. Install dependencies:

   ```powershell
   npm install
   ```

3. Start the supporting services:

   ```powershell
   docker compose up -d
   ```

4. Start the backend and frontend server:

   ```powershell
   npm run dev
   ```

5. Open the following pages:

   | Page | URL |
   |---|---|
   | Resident login | `http://localhost:3002/Login.html` |
   | Staff login | `http://localhost:3002/StaffLogin.html` |
   | Main system | `http://localhost:3002/index.html` |

The resident page allows public registration. The staff account from the local demo is:

```text
Email: staff@powergrid.ph
Password: PowerGrid123
```

Use the staff account only on the staff login page.

## Run the Lite System

The Lite system is the low-network version of the application.

1. Start Docker services:

   ```powershell
   docker compose up -d
   ```

2. Start the application:

   ```powershell
   npm run dev
   ```

3. Open:

   ```text
   http://localhost:3002/lite.html
   ```

Lite can cache outage information and queue text-only reports in IndexedDB. It requires the first visit to be online. Use **Refresh outage data** to retrieve the latest outages and **Sync queued reports** after an internet connection returns.

Lite is intended for limited or unstable connections. It does not upload photos or refresh automatically in the background.

## Run the MQTT Demo

MQTT is included to demonstrate network node telemetry. Physical sensors are not required.

1. Start the services and application:

   ```powershell
   docker compose up -d
   npm run dev
   ```

2. In another terminal, start the software telemetry publisher:

   ```powershell
   npm run mqtt:demo
   ```

The publisher sends heartbeats every three seconds for the six registered demo nodes using:

```text
powergrid/nodes/<node-name>/heartbeat
```

Example payload:

```json
{
  "seq": 42,
  "latency_ms": 18,
  "packet_loss_pct": 0
}
```

The Express MQTT subscriber validates the payload, stores telemetry in PostgreSQL, and marks registered nodes as up or down based on heartbeat activity. The node telemetry appears in the staff Network Monitor.

The feeder cut and restore controls remain software simulations.

## Check the System

## Deploy and Open on a Phone

The `localhost` URL only works on the computer running the server. GitHub does not directly run this Express, PostgreSQL, and MQTT application.

Deploy the project to Vercel with HTTPS, configure the required environment variables, and use the deployed domain on the phone. The deployed URL will have this format:

```text
https://<project-name>.vercel.app
```

Open these paths on a phone or share them from GitHub after the project is deployed:

```text
https://<project-name>.vercel.app/Login.html
https://<project-name>.vercel.app/StaffLogin.html
https://<project-name>.vercel.app/lite.html
```

Do not add `localhost`, a Windows LAN IP, or port `3002` to a public GitHub link.

Run backend tests:

```powershell
npm test -- --runInBand
```

Prepare the Vercel deployment build:

```powershell
npm run build
```
