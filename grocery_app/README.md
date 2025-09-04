# Grocery App (Flutter + Firebase Firestore)

App to manage products and out-of-stock list with real-time updates. No login.

## Features
- View all products with status: موجود / نفذ / قارب على النفاذ
- Auto out-of-stock list using Firestore query
- Quick buttons to change status
- Add new product

## Setup
1) Create Firebase project and enable Firestore
2) Add Android/iOS app to Firebase
3) Download config files:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
4) Install packages
```bash
flutter pub get
```
5) Run
```bash
flutter run
```

## Firestore Structure
- Collection: `products`
- Document example:
```json
{ "name": "سكر", "status": "موجود" }
```
- Out-of-stock list uses: `where('status', isEqualTo: 'نفذ')`

## Dev Rules (temporary)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /products/{document} {
      allow read, write: if true;
    }
  }
}
```

## Notes
- Ensure `Firebase.initializeApp()` works by adding the config files above
- RTL is enabled in the UI