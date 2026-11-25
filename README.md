# CV Builder Tool Mobile

Native Flutter client for Android and iOS. It includes seven editable CV sections, debounced local autosave, a responsive live preview, 21 templates, PDF printing/downloading/sharing, and an AI coach backed by the website's `/api/chat` route.

## Run with the Gemini coach

For local development, provide your key at build time without adding it to any
file in the repository:

```sh
export GEMINI_API_KEY="your-new-key"
flutter run --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"
```

For a release build, you can build directly because the app has a configured
fallback key. To override it in CI or locally, use the helper:

```sh
GEMINI_API_KEY="your-key" ./tool/build_release.sh apk
```

The direct-Gemini mode embeds the key in the compiled app. A server proxy is
still recommended for a public production release.

You can select another compatible model with
`--dart-define=GEMINI_MODEL=gemini-3.7-flash`.

Build-time values are included in the compiled mobile application and can be
extracted. Do not ship a production app this way. For release builds, keep the
key on a server and run:

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=https://your-site.example
```

`API_BASE_URL` must be the public origin of the Next.js app, without `/api/chat`.
For a local Android emulator server, pass `http://10.0.2.2:3000`; for the iOS
simulator, pass `http://127.0.0.1:3000`. Production builds should always use
HTTPS.

When `GEMINI_API_KEY` is omitted, the app sends `messages` plus the structured
`cv` object to `POST /api/chat`. It accepts a plain-text response or JSON with
`text`, `response`, or `message.content`. The Gemini credential should be stored
as a server-side environment variable for production.

## Verify

```sh
flutter analyze
flutter test
```
