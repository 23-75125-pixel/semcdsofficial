# SEMCDS

Smart Exam Management & Cheating Detection System prototype built with Flask.

## Run

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python main.py
```

To run it with the Flask CLI instead, use:

```powershell
flask --app wsgi run --debug
```

## Docker

1. Keep your real values in `.env`.
2. Build and start the container:

```powershell
docker compose up --build
```

3. Open `http://localhost:5000`.

Useful commands:

```powershell
docker compose down
docker compose logs -f web
```

Notes:

- `docker-compose.yml` mounts `./database` into the container so your SQLite file persists.
- The container runs a single `gunicorn` worker with `eventlet`, matching the app's Socket.IO setup.
- `.env` is excluded from the image by `.dockerignore`; it is injected only at runtime through `env_file`.
- Quiz schedules use `APP_TIMEZONE`/`TZ`; Docker defaults both to `Asia/Manila` so local schedule times match the app clock.

## Live Camera Feeds Across Different Networks

The instructor live view uses WebRTC. A public STUN server is enough only for easy network paths. If the instructor and student are on different networks, behind CGNAT, symmetric NAT, strict firewalls, or blocked UDP, the camera feed can fail unless a TURN relay is configured.

If the Flask app is deployed on Render, host coturn on a separate public VM or TURN provider. Render web services expose a single public HTTP port, which is not enough for a public TURN service.

Supported environment variables:

- `WEBRTC_ICE_SERVERS_JSON`: full JSON array of WebRTC ICE server objects.
- `WEBRTC_STUN_URLS`: comma-separated STUN URLs.
- `WEBRTC_TURN_URLS`: comma-separated TURN or TURNS URLs.
- `WEBRTC_TURN_USERNAME`: TURN username.
- `WEBRTC_TURN_CREDENTIAL`: TURN password or credential.
- `WEBRTC_FORCE_RELAY=1`: optional, forces relay-only connections when TURN is configured.

Example:

```json
[{"urls":["stun:stun.l.google.com:19302"]},{"urls":["turn:your-turn-host:3478?transport=udp","turn:your-turn-host:3478?transport=tcp"],"username":"your_turn_username","credential":"your_turn_password"}]
```

Quickstart:

- Follow [docs/turn-server-setup.md](docs/turn-server-setup.md) for a small-VM coturn setup.
- Ready-to-edit coturn files are in `deploy/coturn/`.

## Database Backend

- Default local storage uses `DATABASE_BACKEND=sqlite` and `DB_PATH=database/semcds.db`.
- To use Supabase instead, set `DATABASE_BACKEND=supabase`, create a Supabase project, run [database/supabase_schema.sql](database/supabase_schema.sql), then set `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`.
- Restart the Flask app after changing the backend.

## Render Deploy

1. Push the repo to GitHub.
2. In Render, create a new Blueprint service from this repo.
3. Render will pick up [render.yaml](render.yaml) and create a Python web service.
4. In Render, fill in the missing environment variables:
   - `DATABASE_BACKEND`
   - `DB_PATH`
   - `WEBRTC_STUN_URLS`
   - `WEBRTC_TURN_URLS`
   - `WEBRTC_TURN_USERNAME`
   - `WEBRTC_TURN_CREDENTIAL`
   - `WEBRTC_FORCE_RELAY`
   - `GOOGLE_CLIENT_ID`
   - `GOOGLE_CLIENT_SECRET`
   - `GOOGLE_REDIRECT_URI`
   - `SMTP_HOST`
   - `SMTP_USER`
   - `SMTP_PASSWORD`
   - `SMTP_FROM`
   - `EMAIL_DELIVERY_PROVIDER`
   - `OPENAI_API_KEY` and/or `GEMINI_API_KEY` if you use AI quiz generation
5. Restart the service after saving the environment variables.

The Render blueprint is configured for a single instance with `eventlet` because live quiz monitoring uses Socket.IO and in-memory room state.
The default email transport is SMTP with `EMAIL_DELIVERY_PROVIDER=smtp`.

## Login

- Instructor: `/login?role=admin`
- Student: `/login?role=user`

## Notes

- The app uses a Flask application factory in `src/app.py`.
- The app uses the backend selected by `DATABASE_BACKEND`.
- New databases no longer seed default users. Create your first instructor account manually.
- Base44 login remains a placeholder; the AI question generation and quiz workflow are wired into the Flask routes.

# create user
.\.venv311\Scripts\python.exe -c "from src.data import init_database, create_user; init_database(); create_user('admin@example.com','Admin User','admin','Admin12345!')"
