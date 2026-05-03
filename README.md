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
