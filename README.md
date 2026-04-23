# Via — iOS Social Network for Travelers

> "Твои путешествия — живые маршруты"

Via — мобильное iOS-приложение для путешественников 18–30 лет. Запускай GPS-трекинг, добавляй точки интереса с фото, получай красивую открытку-итог и делись маршрутом с другими.

---

## Screenshots

> Coming soon

---

## Features

- **GPS Tracking** — фоновый трекинг маршрута с офлайн-поддержкой (SwiftData)
- **Waypoints** — точки интереса с фото, названием и категорией
- **Postcard** — автогенерация открытки: снимок карты + коллаж фото (MKMapSnapshotter)
- **Map** — интерактивная карта с маршрутами других пользователей (полилайны)
- **Social** — лайки, комментарии, подписки, лента, поиск
- **Auth** — регистрация по email, восстановление пароля

---

## Tech Stack

| | |
|---|---|
| **Language** | Swift 5.9+ |
| **UI** | SwiftUI |
| **Architecture** | MVVM |
| **Backend** | Supabase (Auth, PostgreSQL + PostGIS, Storage) |
| **Maps** | MapKit + Core Location |
| **Offline** | SwiftData |
| **Dependencies** | Swift Package Manager |

---

## Project Structure

```
Via/
├── App/
│   ├── Core/
│   │   ├── Models/          # Trip, Waypoint, User, Post, RoutePoint
│   │   ├── Services/        # SupabaseService, LocationService, ImageService
│   │   └── Extensions/
│   ├── Features/
│   │   ├── Auth/            # Onboarding, Login, Register
│   │   ├── Map/             # Public routes map
│   │   ├── Tracking/        # Live GPS tracking + Trip complete
│   │   ├── Waypoint/        # Add waypoint with photo
│   │   ├── Postcard/        # Postcard generation + publishing
│   │   ├── Profile/         # User profile + edit
│   │   ├── Feed/            # Posts feed + post detail
│   │   └── Explore/         # Search routes & users
│   └── UI/
│       ├── Components/      # RouteMapView, StatBadge, AsyncImageView
│       └── Theme/           # Colors, button styles, text field styles
└── Via.xcodeproj
```

---

## Setup

### Requirements
- Xcode 15+
- iOS 17+
- Supabase account

### Installation

1. Clone the repo
```bash
git clone https://github.com/trillnb/Via.git
cd Via
```

2. Open in Xcode
```bash
open Via.xcodeproj
```

3. Add Supabase SDK via **File → Add Package Dependencies**
```
https://github.com/supabase/supabase-swift
```

4. Configure Supabase credentials in `App/Core/Services/SupabaseService.swift`
```swift
private let supabaseURL = URL(string: "https://YOUR_PROJECT.supabase.co")!
private let supabaseKey = "YOUR_ANON_KEY"
```

5. Run the SQL schema from `schema.sql` in your Supabase SQL Editor

6. Add required permissions to `Info.plist`:
   - `NSLocationAlwaysAndWhenInUseUsageDescription`
   - `NSLocationWhenInUseUsageDescription`
   - `NSCameraUsageDescription`
   - `NSPhotoLibraryUsageDescription`

7. Enable **Background Modes → Location updates** in Signing & Capabilities

8. Build and run (**⌘R**)

---

## Database Schema

Key tables: `users`, `trips`, `route_points`, `waypoints`, `posts`, `likes`, `comments`, `follows`

Full schema with RLS policies and triggers available in the Supabase dashboard setup.

---

## Roadmap

- [x] MVP — tracking, waypoints, postcard, map, auth
- [x] Social layer — likes, comments, follows, feed
- [ ] Push notifications
- [ ] Map filters
- [ ] GPX export
- [ ] Android version

---

## License

MIT
