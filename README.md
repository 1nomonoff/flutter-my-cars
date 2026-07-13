# Kartalarim

Flutter take-home: bank kartalarini qo‘shish, ko‘rish va o‘chirish moduli.

## Ishga tushirish

```bash
flutter pub get
dart run build_runner build
flutter run
```

## Testlar

```bash
flutter test
```

| Tur | Fayl | Nima tekshiradi |
|-----|------|-----------------|
| Unit | `test/core/card_utils_test.dart` | Luhn, BIN (Visa/MC/Humo/Uzcard), masklash |
| Widget | `test/widget_test.dart` | `CardsEmptyView` — bo‘sh holat matni va “Karta qo‘shish” tugmasi |

## Arxitektura

Loyiha **Feature-first** tuzilgan: `features/cards` o‘zining `domain`, `data` va `presentation` qatlamlariga ega. Bu yangi feature qo‘shishni osonlashtiradi va UI ni biznes-logikadan ajratadi.

**Repository pattern** orqali UI faqat `CardsRepository` interfeysiga bog‘langan. Implementatsiya mock API (sun’iy kechikish + ba’zan xato) va local saqlashni birlashtiradi — keyinchalik real backend ga almashtirish oson.

State management: **Riverpod** (hooks + code generation). `AsyncValue` orqali loading / data / error holatlari aniq boshqariladi.

Modellar **Freezed + json_serializable** bilan yozilgan. Validatsiya (Luhn, muddat, BIN, masklash) `core/utils` da — UI dan mustaqil.

## Saqlash va xavfsizlik

- Local storage: `flutter_secure_storage` (iOS Keychain / Android EncryptedSharedPreferences).
- Saqlanadi: `id`, to‘liq PAN (`cardNumber`), `last4`, brand, egasi, muddat, virtual flag, `createdAt`.
- **Nega to‘liq PAN:** kartani ochish (reveal) UX uchun — parol (`1234`) dan keyin to‘liq raqam ko‘rinadi. Raqam qurilmada encrypted storage da saqlanadi.
- **CVV saqlanmaydi** — faqat qo‘shish formasida.
- Ro‘yxatda default: `**** **** **** 1234`; to‘liq raqam faqat reveal dan keyin.

## UI

Stitch light asosida: Primary `#1A237E`, filter chip’lar (Hamma / Virtual / Humo·Uzcard), empty / loading / error, o‘chirish confirmation.

**Dark theme** (Stitch dark): AppBar toggle orqali light ↔ dark (`ThemeModeController`). To‘q navy fon, yorqin ko‘k primary.

## Skrinshotlar

| Empty | Qo‘shish | Ro‘yxat (light) |
|:---:|:---:|:---:|
| ![Empty](screenshots/01_empty.png) | ![Add](screenshots/02_add_card.png) | ![List light](screenshots/04_list_light.png) |

| Dark + reveal | O‘chirish | Xato / loading |
|:---:|:---:|:---:|
| ![Reveal](screenshots/06_reveal_password.png) | ![Delete](screenshots/07_delete_confirm.png) | ![Error](screenshots/08_error.png) |

Qo‘shimcha: `screenshots/03_add_card_filled.png`, `screenshots/05_list_dark.png`, `screenshots/09_loading.png`.

## APK yuklab olish

Release APK: [GitHub Releases](https://github.com/1nomonoff/flutter-my-cars/releases)

Yangi versiya chiqarish (GitHub Actions avtomatik APK build qilib Release ga yuklaydi):

```bash
git tag v1.0.0
git push origin v1.0.0
```

Lokal build:

```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

## Qilinmagan / soddalashtirilgan

- Dark theme tanlovi qurilmada saqlanmaydi — faqat session ichida.
- Bottom nav (Asosiy / O‘tkazmalar / Profil) — UI placeholder.
- Lokalizatsiya (uz/ru/en) — matnlar o‘zbekcha hardcode.
