# Local development

The frontend and API run on your machine. Choose local or hosted Supabase for Auth and Postgres. Groq generates lessons, roadmaps, and quizzes. Piston runs submitted code for coding questions.

## 1. Set up Supabase

### Local Supabase with Docker

Start Docker Desktop with its Linux engine running. From the repository root in PowerShell, create a signing key on the first run and start the stack. Supabase Auth uses this key to sign sessions that FastAPI can verify via JWKS. Keep the generated key file in your local checkout.

```powershell
if (-not (Test-Path supabase/signing_keys.json)) {
    '[]' | Set-Content -Encoding ascii supabase/signing_keys.json
    npx.cmd --yes supabase@3.5.0 gen signing-key --algorithm ES256 --append
}
npx.cmd --yes supabase@3.5.0 config validate
npx.cmd --yes supabase@3.5.0 start
```

The stack applies the [initial migration](../supabase/migrations/20261202000000_initial_codemaxxer_schema.sql) to a fresh database. Copy the **Project URL**, **Publishable key**, and **Secret key** from the startup output or `npx.cmd --yes supabase@3.5.0 status`. You can create a local email/password account from the app. Email confirmation is disabled in the local configuration. If Docker Desktop reports that Windows Virtual Machine Platform is disabled, use the hosted option below or enable it as part of the Docker Desktop setup.

### Hosted Supabase with local app servers

For a fresh Supabase project, open its SQL Editor and run the [initial migration](../supabase/migrations/20261202000000_initial_codemaxxer_schema.sql) once. If the project already has CodeMaxxer's tables, start with its existing schema. Under Auth, enable email/password sign-in, set the site URL to `http://127.0.0.1:5173`, and allow `http://127.0.0.1:5173/login/callback` as a redirect. The API expects Auth sessions signed with an active **ES256** or **RS256** key published in the project's JWKS. After switching from a legacy signing key, sign out and back in to obtain a fresh token. Copy the project's API URL, publishable key, and secret key.

If your project requires email confirmation, confirm the account before signing in. Google and Discord sign-in require their respective providers to be configured in Supabase.

## 2. Configure the app

Copy the environment templates from the repository root. If you already have `.env` files, edit those in place with the settings for the Supabase project you chose.

```powershell
if (-not (Test-Path backend/.env)) { Copy-Item backend/.env.example backend/.env }
if (-not (Test-Path frontend/CodeMaxxer/.env)) { Copy-Item frontend/CodeMaxxer/.env.example frontend/CodeMaxxer/.env }
```

| File | Variable | Value |
| --- | --- | --- |
| `backend/.env` | `SUPABASE_URL` | Supabase Project URL, usually `http://127.0.0.1:54321` for the CLI stack |
| `backend/.env` | `SUPABASE_KEY` | Supabase secret key or legacy `service_role` key. Server only. |
| `backend/.env` | `GROQ_API_KEY` | Groq API key |
| `backend/.env` | `GROQ_MODEL` | Optional model override. Default is `qwen/qwen3.8-27b`. |
| `backend/.env` | `PISTON_API_KEY` | Piston API key, required for coding-answer checks |
| `frontend/CodeMaxxer/.env` | `VITE_SUPABASE_URL` | Same Supabase Project URL |
| `frontend/CodeMaxxer/.env` | `VITE_SUPABASE_PUB_KEY` | Supabase publishable key or legacy `anon` key |
| `frontend/CodeMaxxer/.env` | `VITE_API_URL` | Local backend root, `http://127.0.0.1:8000`. This is also the default. |

## 3. Start and check the app

Use the [startup commands in the README](../README.md#run-locally). On macOS or Linux, use `python3.14` in place of `py -3.14`, `.venv/bin/python` in place of `.\.venv\Scripts\python.exe`, and `npm` in place of `npm.cmd`.

1. Open the [API root](http://127.0.0.1:8000/) and look for `FastAPI Backend is running`.
2. Open the [frontend](http://127.0.0.1:5173). Sign up or sign in with email and password.
3. Open **Plan**, enter `Python programming`, and select **Create Skill Tree**. Pick an individual topic and open **Learn**. Open it again to load the cached lesson.
4. Select **Start Quiz**, check and submit answers, then return to the dashboard to see quiz and XP activity.

Keep the frontend on port `5173` while following this guide. If you change its origin, update the backend CORS list in [`backend/src/main.py`](../backend/src/main.py) and the Supabase redirect allowlist together. Restart the app server for the `.env` you change.

If Groq rate-limits a generation request, wait for the provider's rate window to reset and retry. A plan, lesson, and quiz generated in quick succession can exceed a starter account's token quota.
