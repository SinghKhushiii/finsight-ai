# FinSight AI Deployment

The deployed app needs two live parts:

1. A public FastAPI backend.
2. A Flutter web build compiled with that backend URL.

Do not deploy Flutter with `http://localhost:8000`. In a browser, localhost is
the visitor's own machine.

## Backend On Render

1. Push this project to GitHub.
2. In Render, choose **New > Blueprint**.
3. Select the repository.
4. Render reads `render.yaml` and creates `finsight-ai-backend`.
5. Set this environment variable in Render:

```text
FINSIGHT_ALLOWED_ORIGINS=https://your-flutter-site-url
```

The backend uses a persistent disk at `/var/data/finsight` through:

```text
FINSIGHT_STORAGE_ROOT=/var/data/finsight
```

After deploy, test:

```text
https://your-backend-url/health
```

Expected response:

```json
{"status":"ok","service":"FinSight AI Backend"}
```

## Backend With Docker

From `backend/`:

```powershell
docker build -t finsight-ai-backend .
docker run -p 8000:8000 -e PORT=8000 -e FINSIGHT_ALLOWED_ORIGINS=http://localhost:5000 finsight-ai-backend
```

## Flutter Web Build

After the backend is deployed, build Flutter with the public backend URL:

```powershell
flutter build web --release --dart-define=FINSIGHT_API_BASE_URL=https://your-backend-url
```

Deploy the generated folder:

```text
build/web
```

to Netlify, Vercel, Firebase Hosting, GitHub Pages, or any static web host.

## Final Checklist

- Backend `/health` opens in the browser.
- Backend environment contains `FINSIGHT_ALLOWED_ORIGINS`.
- Flutter was built with `--dart-define=FINSIGHT_API_BASE_URL=...`.
- The deployed Flutter site origin exactly matches the backend CORS origin.
- Upload a small CSV/XLSX first, then try the large workbook.
