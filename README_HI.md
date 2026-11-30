# KHOJ AI STUDIO — Android MVP 0.1.0

यह Flutter source project है। इसमें अभी ये features वास्तव में काम करते हैं:

- Home dashboard और bottom navigation
- नया documentary project बनाना
- Duration और script language चुनना
- Project को फोन पर locally save करना
- Saved projects देखना और delete करना
- Project detail और planned production workflow

## अभी क्या काम नहीं करता

यह पहला foundation/MVP है, पूरा AI video maker नहीं है। Gemini/AI research, script generation, image/video generation, voiceover sync, timeline editor, MP4 export, login/cloud sync, subscriptions, payments और AdMob अभी integrate नहीं हैं। इन्हें अगले चरणों में सुरक्षित backend और API credentials के साथ जोड़ना होगा।

## Build करने के लिए

1. Computer पर Flutter SDK और Android Studio install करें.
2. इस folder को खोलें.
3. Terminal में चलाएं:

```bash
flutter pub get
flutter run
```

Release APK:

```bash
flutter build apk --release
```

APK path:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## ₹0 से APK build

इस project में GitHub Actions workflow भी है: `.github/workflows/build-android.yml`.

1. GitHub पर नया **public repository** बनाएं.
2. इस ZIP की files repository में upload करें.
3. `Actions` tab खोलें.
4. `Build Android APK` workflow चुनकर `Run workflow` दबाएं.
5. Build पूरा होने पर workflow run के `Artifacts` section से APK artifact download करें.

GitHub की free usage limits लागू हो सकती हैं। Public repository में API keys कभी commit न करें.

## अगला development milestone

- Secure backend (API keys app में hard-code नहीं होंगी)
- Gemini script/research API integration
- Scene planner और prompt export
- Voiceover upload
- FFmpeg-based rendering pipeline / rendering service
- User login, cloud projects, quotas
- Billing, AdMob, privacy policy और Play Store release checks
