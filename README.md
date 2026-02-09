# Thailand 2D/3D Lottery Results (SET-based)

This repository contains a lightweight Flask backend for scraping SET Index data and a Flutter mobile client that displays 2D/3D results in real time.

## File Structure

```
backend/
  app.py
  requirements.txt
  config/
    banners.json
  data/
  Dockerfile
flutter_app/
  pubspec.yaml
  lib/
    main.dart
    models/
      banner_item.dart
      result.dart
    screens/
      history_screen.dart
      home_screen.dart
    services/
      api_service.dart
docker-compose.yml
```

## Backend (Flask + BeautifulSoup)

### Setup

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

### Endpoints

- `GET /api/results` – Scrapes SET, computes 2D/3D, stores history, and returns latest JSON.
- `GET /api/history` – Returns stored history.
- `GET /api/banners` – Returns banner configuration for the app.

### Notes on the 2D/3D calculation

- 2D uses the last 2 digits of `SET Index * 100`.
- 3D uses the last 3 digits of `SET Value`.

Adjust the formula as your official rules require.

## Docker (Backend Only)

If you want a consistent backend environment without local Python setup:

```bash
docker compose up --build
```

The API will be available at `http://localhost:8000`, with `backend/config` and `backend/data` mounted for live updates.

## Flutter App

### Setup

```bash
cd flutter_app
flutter pub get
flutter run
```

### Features

- Home screen shows 2D/3D results and SET snapshot.
- History tab displays past snapshots.
- Auto-refreshes results every 1 second.
- Dynamic ad banners (top/bottom) are loaded from the backend.

## Emulator/Device Notes

### Android (recommended)

```bash
flutter emulators
flutter emulators --launch <emulator_id>
flutter devices
flutter run
```

- If using a physical device, enable **Developer Options** and **USB debugging**.
- Keep the backend running at `http://10.0.2.2:8000` for Android emulators. Update `baseUrl` in `flutter_app/lib/main.dart` if needed.

### iOS

> Requires macOS + Xcode

```bash
open -a Simulator
flutter devices
flutter run
```

- Use `http://localhost:8000` for iOS simulator access to the backend.

## Custom Ads (Dynamic Banner Config)

Update `backend/config/banners.json` with new `imageUrl` and `redirectUrl`. The app reads this data at runtime so ads can change without app updates. The ad logic is abstracted behind a generic “banner slot” component instead of an ad SDK to reduce store policy risks.

## Push Notifications (High-Level)

Use Firebase Cloud Messaging (FCM):

1. Register a Firebase project and add the Android/iOS apps.
2. Add `firebase_messaging` to the Flutter app.
3. Add a backend job that triggers FCM when new results are captured.
4. Use a queue worker (Celery/Redis) or managed pub/sub to schedule notifications at 12:00 PM and 4:30 PM.

## High-Traffic Deployment Guidance

- **App servers**: Run multiple Flask/Gunicorn instances behind a load balancer (AWS ALB, GCP Load Balancer, or NGINX). Configure auto-scaling based on CPU/RPS.
- **Caching**: Store the latest snapshot in Redis with a short TTL (1–5 seconds) to absorb bursts while still serving near real-time data.
- **Scraper isolation**: Run the scrape job on a separate worker with a retry queue and use circuit breakers to avoid overloading SET.
- **Observability**: Enable request tracing, structured logs, and alerting (Datadog, CloudWatch, or Grafana + Loki).
- **CDN**: Cache banner images with a CDN so the mobile app loads ads fast.

## Security & Compliance Notes

- Respect SET website terms of service and robots guidelines.
- Add rate limits, retries, and error alerts to handle live result spikes.
- Separate configuration for partner banners to avoid app updates during review.
