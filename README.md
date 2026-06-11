# FinSight AI

FinSight AI is a Flutter and FastAPI finance data cleaning, reconciliation, audit,
and insights platform for legacy April 2026 expense migrations. The backend
processes uploaded CSV, Excel, or simple table-based PDF files and writes
job-scoped artifacts under `backend/app/storage/outputs/{job_id}/`.

## Folder Layout

`finsight_ai` is now the Flutter project root. Open this one folder in VS Code,
Android Studio, or a terminal and run Flutter commands from it.

```text
finsight_ai/
  lib/          Flutter source
  web/          Flutter web runner
  windows/      Flutter desktop runner
  backend/      FastAPI upload and processing API
  sample_data/  Upload-ready sample finance CSV
```

## Run Backend

Start the API in a terminal from the same project folder:

```powershell
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

The health check is `http://localhost:8000/health`. Keep this terminal running
while uploading files from Flutter.

## Run Flutter

From the `finsight_ai` folder in another terminal:

```powershell
flutter pub get
flutter run -d chrome
```

The default API base URL is `http://localhost:8000`. It can also be changed from
the Flutter Settings screen.

For a deployed web build, do not leave the API URL as localhost. Build Flutter
with your public FastAPI URL:

```powershell
flutter build web --release --dart-define=FINSIGHT_API_BASE_URL=https://your-finsight-backend.onrender.com
```

## Deploy So It Works Anytime

You need to deploy two things:

1. The FastAPI backend, because uploaded files and processing cannot run from a
   static Flutter web host.
2. The Flutter web build, configured to call that public backend URL.

Backend example for Render, Railway, Fly.io, or a VPS:

```text
Root directory: backend
Build command: pip install -r requirements.txt
Start command: uvicorn main:app --host 0.0.0.0 --port $PORT
```

Set this environment variable on the backend host so browser requests from your
deployed Flutter site are allowed:

```text
FINSIGHT_ALLOWED_ORIGINS=https://your-flutter-site.netlify.app
```

Then build Flutter with the backend URL:

```powershell
flutter build web --release --dart-define=FINSIGHT_API_BASE_URL=https://your-finsight-backend.onrender.com
```

Deploy the generated `build/web` folder to Netlify, Vercel, Firebase Hosting,
GitHub Pages, or any static host.

Important: if you deploy only Flutter and not FastAPI, uploads will still fail.
In a deployed browser app, `localhost` points to the user's own computer, not to
your development machine.

The included `render.yaml` uses Render's free plan and avoids persistent disk
configuration so it should not require payment just for the demo backend. Free
services can sleep or restart; use a paid always-on service with persistent
storage for production.

See `DEPLOYMENT.md` for the ready-to-use Render/Docker deployment files added
to this project.

## Input Schema

The uploaded source needs these columns:

```text
txn_id, submission_date, txn_date, amount_raw, currency_raw, vendor_raw,
description, department, cost_center, submitted_by, receipt_attached, notes
```

Column names are normalized to lower snake case before validation. CSV and XLSX
files are the main working input path. PDFs are accepted and basic extracted
tables are attempted; non-tabular PDFs return the OCR integration message
instead of crashing.

## Artifacts And APIs

After `POST /upload` and `POST /process/{job_id}`, the backend saves:

- `cleaned_expenses.csv`
- `quality_report.json`
- `ai_classification_output.csv`
- `audit_summary.json`
- `insights.json`

The Flutter dashboard, transaction explorer, audit center, vendor intelligence,
budget utilization, AI insights, and reports screen all read those job outputs
through the FastAPI APIs. Before an upload they render empty states only.

Use `sample_data/dirty_april_2026_expenses.csv` for a quick migration review
smoke test.
