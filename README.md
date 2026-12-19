# Fizoo — Clothing Shopping App

Premium clothing shopping app for Pakistan (men + women, delivery all over
Pakistan). Flutter + Riverpod, clean feature-first architecture.

## Run
```bash
flutter pub get
flutter run
flutter test
flutter analyze
```

## Architecture
```
lib/
  core/            theme, constants, data (store, seed, repositories)
  features/
    auth/  home/  products/  cart/  checkout/
    orders/  wishlist/  profile/  admin/
    each with models / screens / widgets as needed
```
Screens never touch storage directly; all state flows through
`AppStore` (Riverpod) and repository interfaces in
`lib/core/data/repositories.dart`. Brand colors live in
`lib/core/theme/app_theme.dart` — change once, whole app updates.

## Current mode: LOCAL (demo data)
Firebase is **not live yet**. The app runs fully on-device with seeded
sample products and these accounts:

| Role | Email | Password |
|---|---|---|
| Admin | admin@fizoo.pk | admin123 |
| Customer | customer@fizoo.pk | customer123 |

Orders, cart, wishlist, products edited in admin, etc. are saved on the
phone. Different phones do NOT share data in this mode.

## Going online with Firebase (Muhammad's steps)
1. Go to https://console.firebase.google.com and create a new project
   named **Fizoo** (free Spark plan).
2. Add an Android app with package name `com.muhammad.fizoo`.
3. Download `google-services.json` and place it in `android/app/`.
4. In the Firebase console enable: Authentication (Email/Password),
   Firestore Database, Storage.
5. Set `AppConstants.useFirebase = true` in
   `lib/core/constants/app_constants.dart` and wire the Firebase
   repositories (`lib/core/data/firebase_repositories.dart`, already
   implemented) into the store providers.
6. Add the google-services Gradle plugin and rebuild.

## Merchant payments
Checkout supports Cash on Delivery, JazzCash manual (number +
reference/screenshot) and Bank manual. Online card/merchant payment is
structured in `MerchantPaymentService` but needs Muhammad's merchant
account keys before it can go live; the app shows it as "Coming soon".

## Admin settings to fill first
Admin Panel → Settings: real JazzCash number/title, bank details,
WhatsApp number, delivery charges, free-delivery threshold.
