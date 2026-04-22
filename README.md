# ⚡ PayZap — Offline UPI Payment App

<div align="center">
  <img src="assets/images/logo.png" alt="PayZap Logo" width="100" height="100">

  **Send money without internet. Secure. Instant. RBI Compliant.**

  [![Flutter](https://img.shields.io/badge/Flutter-3.22.3-02569B?logo=flutter)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-3.4.0-0175C2?logo=dart)](https://dart.dev)
  [![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
  [![Build](https://github.com/yourorg/payzap/actions/workflows/build.yml/badge.svg)](https://github.com/yourorg/payzap/actions)
  [![codecov](https://codecov.io/gh/yourorg/payzap/coverage.svg)](https://codecov.io/gh/yourorg/payzap)
</div>

---

## 📱 Features

### Core Payment Features
| Feature | Online | Offline |
|---------|--------|---------|
| QR Code Scan (BharatQR/UPI) | ✅ | ✅ |
| Pay by UPI ID | ✅ | ✅ |
| USSD Fallback (*99#) | — | ✅ |
| SMS Payment Fallback | — | ✅ |
| NFC Tap-to-Pay | ✅ | ✅ |
| Bluetooth LE Payments | ✅ | ✅ |
| Auto-sync on reconnect | — | ✅ |

### Additional Features
- 📊 **Financial Analytics** — Spending by category, weekly/monthly/yearly
- 🔁 **Request Money** — Generate payment request links
- ✂️ **Split Bill** — Divide expenses among multiple people
- 👥 **Smart Contacts** — Favorites, merchants, recent contacts
- 📋 **Transaction History** — Full audit trail with offline proof
- 🛡️ **KYC Verified** — Full KYC with RBI-compliant limits
- 🤳 **Biometric Auth** — Fingerprint + Face ID
- 🔔 **Smart Notifications** — Payment & sync alerts

### Security
- 🔐 **AES-256-CBC** encryption for all stored data
- 🔑 **PBKDF2-SHA256** PIN hashing (100,000 iterations)
- 🖊️ **HMAC-SHA256** transaction signatures
- 📱 **Android Keystore / iOS Keychain** for key storage
- 🛡️ **Certificate pinning** for API calls
- 🔒 **ProGuard** obfuscation in release builds
- 🚫 **Root/Jailbreak** detection
- ⏱️ **Rate limiting** on PIN attempts (30-min lockout after 3 failures)

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/        # App constants, colors, text styles
│   ├── crypto/           # AES-256, PBKDF2, HMAC utilities
│   ├── network/          # Dio client, interceptors
│   └── storage/          # Hive + Secure Storage
├── data/
│   ├── models/           # Hive data models
│   ├── repositories/     # Repository implementations
│   └── datasources/      # Local & remote data sources
├── domain/
│   ├── entities/         # Pure business entities
│   ├── repositories/     # Repository contracts
│   └── usecases/         # Business logic use cases
├── presentation/
│   ├── screens/          # All app screens
│   │   ├── home/         # Home + tabs (Pay, History, Analytics, Profile)
│   │   ├── payment/      # QR Scan, Detail, PIN, Success
│   │   ├── history/      # Transaction detail
│   │   ├── onboarding/   # Splash
│   │   └── profile/      # Profile
│   ├── widgets/          # Reusable UI components
│   ├── providers/        # Riverpod state providers
│   └── theme/            # App theme & design tokens
└── services/             # Payment, QR, Biometric, Notification, Sync
```

**State Management:** Riverpod 2.x  
**Navigation:** GoRouter  
**Local DB:** Hive (encrypted)  
**Secure Storage:** FlutterSecureStorage (Android Keystore / iOS Keychain)  
**Background Sync:** WorkManager  

---

## 🚀 Quick Start

### Prerequisites
```bash
flutter --version  # >= 3.22.3
java --version     # >= 17
```

### 1. Clone & Install
```bash
git clone https://github.com/yourorg/payzap.git
cd payzap
flutter pub get
```

### 2. Generate Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Download Fonts
```bash
mkdir -p assets/fonts
# Download DM Sans & Space Mono from Google Fonts into assets/fonts/
```

### 4. Run
```bash
flutter run                    # Debug on connected device
flutter run --release          # Release mode
flutter run -d chrome          # Web (limited features)
```

---

## 🔨 Build APK

### Debug APK
```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (Split by ABI)
```bash
# 1. Create keystore (first time only)
keytool -genkey -v -keystore android/app/keystore.jks \
  -alias payzap -keyalg RSA -keysize 2048 -validity 10000

# 2. Create key.properties
cat > android/key.properties << EOF
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=payzap
storeFile=keystore.jks
EOF

# 3. Build
flutter build apk --release --split-per-abi \
  --obfuscate --split-debug-info=debug_info/

# Outputs:
# build/app/outputs/flutter-apk/app-arm64-v8a-release.apk  (~18MB)
# build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (~16MB)
# build/app/outputs/flutter-apk/app-x86_64-release.apk     (~18MB)
```

### Play Store AAB
```bash
flutter build appbundle --release \
  --obfuscate --split-debug-info=debug_info/
# Output: build/app/outputs/bundle/release/app-release.aab
```

---

## 🧪 Testing
```bash
flutter test                        # All tests
flutter test test/unit/             # Unit tests only
flutter test test/widget/           # Widget tests only
flutter test --coverage             # With coverage report
genhtml coverage/lcov.info -o coverage/html  # HTML report
```

---

## 🔐 Security Setup

### GitHub Secrets Required for CI/CD
```
KEYSTORE_BASE64     # base64 encoded keystore.jks
STORE_PASSWORD      # Keystore password
KEY_PASSWORD        # Key password
KEY_ALIAS           # Key alias (payzap)
SERVICE_ACCOUNT_JSON # Google Play service account JSON
```

### Encode keystore for CI
```bash
base64 -i android/app/keystore.jks | pbcopy  # macOS
base64 android/app/keystore.jks              # Linux
```

---

## 📡 Offline Architecture

```
User initiates payment
        │
        ├── isOnline? ──YES──► UPI API Call ──► SUCCESS
        │
        NO
        │
        ├── Amount ≤ ₹2,000? ──YES──► Generate USSD Code
        │                              Save to Sync Queue
        │                              Deduct local balance
        │                              Show USSD to dial
        │
        NO
        │
        └── Show offline limit error
        
When internet restores:
WorkManager triggers ──► POST /api/transactions/sync
                    ──► Mark PENDING_SYNC → SUCCESS
                    ──► Show notification
```

---

## 🏪 Play Store / App Store Readiness

### Android
- ✅ Target SDK 34 (Android 14)
- ✅ 64-bit support (arm64-v8a)
- ✅ ProGuard obfuscation
- ✅ AAB format for Play Store
- ✅ Network security config (no cleartext)
- ✅ Permissions declaration with rationale

### iOS
- ✅ Swift/Objective-C compatibility
- ✅ Privacy manifest (PrivacyInfo.xcprivacy)
- ✅ App Transport Security
- ✅ Keychain storage for secrets

---

## 📄 License
MIT License. See [LICENSE](LICENSE).

## 🤝 Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md).

---
*Demo PIN: `1234` · Built for the Indian market · RBI compliant*
