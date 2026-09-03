# CV Builder Mobile

Native Flutter client for Android and iOS. It includes seven editable CV sections, debounced local autosave, a responsive live preview, 21 templates, PDF printing/downloading/sharing, and an AI coach backed by the website's `/api/chat` route.

## Run

```sh
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=https://your-site.example
```

`API_BASE_URL` must be the public origin of the Next.js app, without `/api/chat`. The default is `http://10.0.2.2:3000`, which reaches a locally running Next.js server from the Android emulator. For the iOS simulator, pass `http://127.0.0.1:3000`; production builds should always use HTTPS.

The mobile app sends `messages` plus the structured `cv` object to `POST /api/chat`. It accepts a plain-text response or JSON with `text`, `response`, or `message.content`. No Gemini credential is stored in this project.

## Verify

```sh
flutter analyze
flutter test
```
