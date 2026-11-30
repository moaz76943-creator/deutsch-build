# Deutsch بالعربي 🇩🇪🇦🇪

تطبيق تعلم اللغة الألمانية المصمم خصيصاً للمستخدم العربي، بطابع **فردي بالكامل (Offline-First)** ومعمارية برمجية نظيفة تركز على الخصوصية، السرعة، والأداء العالي.

## 🚀 الميزات الأساسية للمنصة
- **معمارية نظيفة ومستودع بيانات (Repository Pattern):** فصل كامل بين طبقة الواجهات ومنطق التخزين المحلي الآمن.
- **التخزين الدائم (Local Persistence):** حفظ المفردات والتقدم عبر `shared_preferences` ومعالجة الأخطاء الآمنة (Safe Async Wrapper).
- **لوحة التحكم المركزية (Unified Dashboard):** إمكانية الوصول السريع لكل الأدوات والأقسام.
- **أدوات تعلم ذاتية متقدمة:** مدرب النطق الفردي، مراجعة البطاقات الذكية (SRS)، مفكرة الكلمات الحية، ومدرب التهجئة الإملائية.

## 🛠️ التقنيات المستخدمة
- **Framework:** Flutter & Dart
- **State & Architecture:** Clean Architecture Principles, Repository Pattern
- **Local Storage:** SharedPreferences & JSON
- **CI/CD:** GitHub Actions Automation

## Google Play Compliance Status (as of 2026-11-30)

The app is production-ready against current Google Play policies, Core App Quality guidelines, Data safety requirements, and security standards. No high-risk rejection issues identified.

### Target SDK & Build
- `targetSdk` / `compileSdk`: 36 (Android 16) — meets the August 31, 2026 requirement for new apps and updates.
- NDK 28.2+ used for 16 KB page-size alignment (required for updates targeting API 35+; full enforcement Feb 1, 2027).
- Release builds enforce mandatory signing, R8 minification, and resource shrinking.

### Permissions & Privacy
- Fully offline-first: all network permissions explicitly removed via `tools:node="remove"`.
- Only optional runtime `RECORD_AUDIO` (after prominent bilingual in-app disclosure). Pure on-device processing — correctly declared as **no data collected/shared** in Data safety.
- Storage/media permissions removed. `allowBackup="false"`, cleartext disabled, data extraction rules exclude all domains.
- Privacy policy: https://deutsch-bilarabi-privacy.netlify.app/privacy.html (updated 2026-11-29; must be linked in Play Console App content).

### Integrity & Security
- Runtime checks in `SecurityGuard` (root/Magisk/Frida/Xposed/emulator/debugger + optional signature verification via BuildConfig).
- `@PlayAutomaticIntegrityProtection` annotation on critical method.
- Google Play App Signing recommended.

### Adaptive / Quality (upcoming)
- `android:resizeableActivity="true"` + full `configChanges` for Tier 3 adaptive readiness (mandatory for foldables from April 2027).
- Predictive back enabled (`enableOnBackInvokedCallback="true"`).

### Data safety form answers (Play Console)
- Collect or share any required user data types? **No**
- Audio / voice recordings: not declared (on-device only, never leaves device).
- Deletion path: uninstall removes all local data (documented in policy).

No further immediate fixes required for production release. Monitor February 2027 (16 KB, memory/optimisation thresholds) and April 2027 (Tier 3 adaptive + foldable screenshots).
