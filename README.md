# 🏖️ شاليهاتي - Shalyehati

## 🎯 Palestinian Chalet Booking Platform

Production-grade Flutter app with Supabase backend. Arabic RTL, role-based access (Guest/Owner/Admin).

## 🚀 Quick Start

1. **Supabase Setup**
   ```
   1. Create project at supabase.com
   2. Copy URL + anon key to .env:
      SUPABASE_URL=https://your-project.supabase.co
      SUPABASE_ANON_KEY=your-anon-public-key
   3. Run schema.sql + rls_policies.sql in SQL Editor
   ```

2. **Flutter Setup**
   ```
   flutter pub get
   flutter run
   ```

## 📱 Features

**Guest:**
- Browse/filter chalets by city/price
- Image gallery, amenities, calendar booking
- My bookings, reviews
- Real-time notifications

**Owner:**
- Add/edit chalets (images, amenities, pricing)
- Manage bookings/requests
- Earnings dashboard

**Admin:**
- Approve chalets, manage users
- All bookings, reports

**Tech:**
- Flutter + Riverpod/Provider
- Supabase (Auth, PostgreSQL RLS, Storage, Realtime)
- Cairo font, Material3 RTL theme
- FormBuilder, TableCalendar, Stripe-ready

## 📂 Folder Structure

```
lib/
├── main.dart (Supabase init)
├── app.dart (Providers + AuthWrapper)
├── core/ (theme, constants, utils)
├── data/ (models, services)
├── presentation/ (providers, screens by role)
└── shared/widgets/ (ChaletCard, etc.)
```

## 🔧 Environment

`.env`:
```
SUPABASE_URL=your_url
SUPABASE_ANON_KEY=your_key
```

## 🧪 Testing

```
flutter test
flutter analyze
```

## 📸 Screenshots

[Splash] [Home Grid] [Chalet Details] [Booking Calendar] [Owner Dashboard]

## 🚀 Deployment

**Android APK:**
```
flutter build apk --release
```

**iOS:**
```
flutter build ios --release
```

## 🤝 Contributing

1. Fork repo
2. `flutter pub get`
3. Create feature branch
4. PR to main

## 📄 License

MIT
