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

## Website Link and Access Requirements

- **Public website:** [https://power-grid-outage-tracker.vercel.app](https://power-grid-outage-tracker.vercel.app)
- **Resident login:** [https://power-grid-outage-tracker.vercel.app/Login.html](https://power-grid-outage-tracker.vercel.app/Login.html)
- **Staff login:** [https://power-grid-outage-tracker.vercel.app/StaffLogin.html](https://power-grid-outage-tracker.vercel.app/StaffLogin.html)

**Source code:** [GitHub repository](https://github.com/2408189Kyle/PowerGrid-Outage-Tracker)

To use the public website, a user needs:

- A current web browser and an internet connection.
- The public HTTPS website link. GitHub hosts the source code; it is not itself the running website.
- A resident account to submit and track reports. Register through the website.
- An administrator account to use staff functions. Admin accounts must be created by the project administrator; there is no shared/default staff password.

To use the locally hosted version, the browser must be able to reach the computer running the app, and the backend must be able to reach its database. Being connected to Wi-Fi alone does not provide access to the application or its data.

## Run Locally (Windows)

### Requirements

- Windows 10/11
- Docker Desktop, installed and running
- Node.js and npm (use a current Node.js LTS release) for the npm workflow only
- A modern browser such as Chrome, Edge, or Firefox

Choose one local workflow at a time:

- **Docker:** Docker Compose starts the website, PostgreSQL/PostGIS, Mosquitto, and MinIO. The Docker website link uses port `3003`.
- **Node.js/npm:** Docker Compose starts only the supporting services, and `npm run dev` starts the website on port `3002`.

The public Vercel website link above is separate from these local development links.

### Setup and start

1. Install Git, clone the repository, and open PowerShell in the project folder:

   ```powershell
   git clone https://github.com/2408189Kyle/PowerGrid-Outage-Tracker.git
   Set-Location .\PowerGrid-Outage-Tracker
   ```

2. Create your local environment file:

   ```powershell
   if (-not (Test-Path .\.env)) { Copy-Item .\.env.example .\.env } else { Write-Output ".env already exists; keeping it." }
   notepad .env
   ```

   In `.env`, replace `JWT_SECRET` with a private random value of at least 32 characters. Keep the password in `DATABASE_URL` in sync with `POSTGRES_PASSWORD`. The example values are for local development only. `.env` is ignored by Git; never commit or share it.

### Option A: Run the whole system with Docker

After the one-time `.env` setup above, you can start the full system without typing Docker commands:

1. In File Explorer, open the cloned project folder and double-click [`Start-BatangasGrid.bat`](./Start-BatangasGrid.bat).
2. The launcher starts Docker Desktop if it is installed in its standard location, starts the app and supporting services, waits for `/health` to pass, then opens the login page.

The direct localhost link below works only while the app is running. Clicking a localhost link in a browser or GitHub README cannot start a stopped server.

You can also start the same services manually from PowerShell in the project folder:

```powershell
docker compose up -d --build
docker compose ps
```

Wait until the `app` and `db` services report `healthy`, then open:

- Resident login: [http://localhost:3003/Login.html](http://localhost:3003/Login.html)
- Staff login: [http://localhost:3003/StaffLogin.html](http://localhost:3003/StaffLogin.html)
- Lite interface: [http://localhost:3003/lite.html](http://localhost:3003/lite.html)
- Health check: [http://localhost:3003/health](http://localhost:3003/health) (expected response: `{"ok":true,"database":"up"}`)

The first Docker run builds the app image and may take a few minutes. The database applies SQL migrations on first initialization of its data volume. If a volume already exists, adding or changing migration files does not automatically re-run them.

### Option B: Run the website with npm

This mode still uses Docker for PostgreSQL/PostGIS, Mosquitto, and MinIO. Start Docker Desktop, wait until its engine is running, then run in PowerShell from the project folder:

```powershell
docker compose stop app
docker compose up -d db mosquitto minio
npm install
npm run dev
```

`npm run dev` stays active in that terminal; leave it open while using the app. Open:

- Resident login: [http://localhost:3002/Login.html](http://localhost:3002/Login.html)
- Staff login: [http://localhost:3002/StaffLogin.html](http://localhost:3002/StaffLogin.html)
- Lite interface: [http://localhost:3002/lite.html](http://localhost:3002/lite.html)
- Health check: [http://localhost:3002/health](http://localhost:3002/health) (expected response: `{"ok":true,"database":"up"}`)

The npm commands must be run from the project root, where `package.json` is located. Do not start both app modes at once; they can create competing MQTT consumers.

### If npm does not run

In the VS Code terminal, confirm it is PowerShell and that the current folder is the project root:

```powershell
Get-Location
Test-Path .\package.json
node --version
npm --version
```

`Test-Path` should print `True`. If `node` or `npm` is not recognized, install Node.js LTS and restart VS Code so the terminal reloads the updated PATH. Run `npm install` from the folder containing `package.json`, then `npm run dev`. The dev command is supposed to keep running; stop it with `Ctrl+C`.

If the server starts but the page cannot connect, check `http://localhost:3002/health`. For the Docker app, check `http://localhost:3003/health`. If either health check reports the database is down, inspect service status and logs:

```powershell
docker compose ps
docker compose logs db
```

To create an admin account for a local database, run this from the project folder and replace the example values:

   ```powershell
   npm run admin:create -- admin@example.com "Choose-A-Private-Password9" "Project Admin"
   ```

   The password must be at least 8 characters and contain a number. Replace the example password before running the command. Use a unique password and do not put real credentials in documentation, screenshots, source control, or shared terminals.

To try the network monitor's simulated telemetry, open another terminal and run `npm run mqtt:demo`. This publishes simulated node heartbeats; no physical sensors are connected.

### Open from another device on the same Wi-Fi

For the npm workflow, use the server computer's local network IP address instead of `localhost`, and ensure its firewall allows access to port `3002`. Docker binds its website port to this computer only by default. Local-network testing is not public internet hosting. For Lite offline mode on a phone, use the deployed HTTPS website; browsers generally require HTTPS (or localhost) for Service Worker features.

### Stop local services

Stop `npm run dev` with `Ctrl+C` if using the npm workflow. Stop Docker services when finished:

```powershell
docker compose down
```

This keeps the local database and MinIO data volumes. To remove those volumes and permanently delete their local data, Docker's `down -v` option can be used; do not use it if the data is needed.

## Deploy the Website on Vercel

This project includes a Vercel entry point (`api/[...path].js`), configuration (`vercel.json`), and a build script (`npm run build`). A complete deployment also requires a hosted PostgreSQL database with PostGIS and a persistent S3-compatible object store for uploaded photos. GitHub alone does not run the backend or database.

### Before deploying

- A GitHub account with access to this repository.
- A Vercel account connected to GitHub.
- A PostgreSQL provider that supports PostGIS and accepts connections from the deployed app.
- An S3-compatible object-storage account and bucket. Do not use local MinIO or `127.0.0.1` for the deployed app; Vercel's local filesystem is not persistent storage.
- A private production `JWT_SECRET` of at least 32 characters.
- `psql` installed on a trusted computer to apply the database migrations.

### Deployment steps

1. Create a hosted PostgreSQL database with PostGIS enabled. Keep its connection string private.
2. Apply the migration files in order: `database/migrations/001_init.sql` through `006_user_profiles.sql`. For example, from PowerShell with `psql` installed and `DATABASE_URL` set privately in the current terminal:

   ```powershell
   $migrationFiles = Get-ChildItem .\database\migrations\*.sql | Sort-Object Name
   foreach ($file in $migrationFiles) {
       psql "$env:DATABASE_URL" -v ON_ERROR_STOP=1 -f $file.FullName
       if ($LASTEXITCODE -ne 0) { throw "Migration failed: $($file.Name)" }
   }
   ```

   These migrations are for initializing a new, empty database. Do not blindly run them against an existing database; back up existing data and review the migration effects before changing a database that contains data.

3. Create an S3-compatible bucket and obtain its endpoint, access key, and secret key.
4. In Vercel, choose **Add New → Project**, import `2408189Kyle/PowerGrid-Outage-Tracker`, keep the repository root as the project root, and deploy the `main` branch.
5. In Vercel **Project Settings → Environment Variables**, set the following for the production environment:

   - `DATABASE_URL`: hosted PostgreSQL connection string with PostGIS enabled.
   - `JWT_SECRET`: private random value of at least 32 characters.
   - `PHOTO_STORAGE`: `minio` (the app uses the S3-compatible API for this mode).
   - `S3_ENDPOINT`: hosted object-storage endpoint, not a localhost address.
   - `S3_BUCKET`: the bucket name.
   - `S3_ACCESS_KEY` and `S3_SECRET_KEY`: object-storage credentials.
   - `S3_REGION`: the region required by the storage provider (often `us-east-1` for S3-compatible services).

   Do not copy values from the local `.env` into production. Never commit production credentials or paste them into issues, chats, or README files.

6. Redeploy after setting or changing environment variables. When the deployment is ready, copy its HTTPS URL into the **Public website** line near the top of this README.
7. Verify `https://<your-vercel-domain>/health` returns `{"ok":true,"database":"up"}`, then open `https://<your-vercel-domain>/Login.html`. Register a resident account. To create an admin account, run the `admin:create` script from a trusted environment with `DATABASE_URL` securely set to the hosted database connection string; the script uses the password passed to it as a command-line argument, so do not run it on a shared computer or expose the command in screenshots or shared logs.

### Troubleshoot public login or API errors

The login HTML page can load even when the API is unavailable. Check the deployed health endpoint before testing sign-in:

- `200` with `{"ok":true,"database":"up"}` means the API function started and can reach PostgreSQL.
- `503` with `{"ok":false,"database":"down"}` means the function started but cannot reach its database. Check the production `DATABASE_URL`, the database network/SSL requirements, and that migrations were applied.
- Vercel `500 FUNCTION_INVOCATION_FAILED` means the API function failed during startup or invocation. Check the Vercel deployment's runtime logs. Confirm production environment variables are configured: `DATABASE_URL`, a `JWT_SECRET` with at least 32 characters, `PHOTO_STORAGE=minio`, and the required `S3_ENDPOINT`, `S3_BUCKET`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`, and `S3_REGION`.

The repository's local `.env` is not automatically used by Vercel. Add or correct environment variables in the Vercel production settings, then redeploy. Do not put secret values in GitHub, this README, screenshots, or chat. A working internet connection cannot make sign-in work while the deployed API or its database is unavailable.

The local MQTT heartbeat consumer starts with `npm run dev`; it is not a persistent production worker on Vercel. Live MQTT telemetry in production requires a separately hosted broker and persistent worker. The simulated local demo is not a live sensor connection.

## Demo Lite Offline Mode

First open Lite while online so its app files can be cached. Tap **Refresh outage data** and save a text report. Enable Airplane mode and reopen Lite: the saved outage snapshot and queued report should remain available. Restore the connection and tap **Sync queued reports**. Signing in and syncing queued reports require the backend to be reachable.

## Test

```powershell
npm test -- --runInBand
```
