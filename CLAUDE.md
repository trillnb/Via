# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Via** — iOS social network for travelers (18–30 y.o.). Users start a trip, track their GPS route, add waypoints with photos, and receive a generated postcard at the end. Routes are published on a shared map.

## Tech Stack

- **Language:** Swift 5.9+, iOS 16+ minimum
- **UI:** SwiftUI
- **Architecture:** MVVM (strict)
- **Backend:** Supabase (Auth, PostgreSQL + PostGIS, Storage, Realtime)
- **Maps:** MapKit + Core Location (background tracking)
- **Offline:** SwiftData for local route_points storage; sync on reconnect
- **Dependencies:** Swift Package Manager

## Project Structure

```
App
├── Core
│   ├── Models          # Trip, Waypoint, User, Post (Codable structs)
│   ├── Services        # LocationService, SupabaseService, ImageService
│   └── Extensions
├── Features
│   ├── Auth
│   ├── Map
│   ├── Tracking
│   ├── Waypoint
│   ├── Postcard
│   ├── Profile
│   └── Feed
└── UI
    ├── Components      # Reusable SwiftUI views
    └── Theme           # Colors, fonts, styles
```

## Architecture Rules

- ViewModels are `@MainActor final class` conforming to `ObservableObject`
- Views use `@StateObject` for owned ViewModels, `@ObservedObject` for injected ones
- All Supabase calls go through `Core/Services/SupabaseService.swift` — never call Supabase directly from a View or ViewModel
- Heavy operations (location, image compression, Supabase) live in `Core/Services`, not in ViewModels
- Navigation: 5-tab TabBar — Map / Feed / Track (center) / Explore / Profile

## Database Schema (Supabase / PostgreSQL + PostGIS)

Key tables and their purpose:
- `users` — profile data
- `trips` — a travel session; `route` is a PostGIS `LINESTRING` built from `route_points` on completion
- `route_points` — raw GPS coordinates during live tracking (also persisted via SwiftData offline)
- `waypoints` — points of interest added during a trip; `location` is PostGIS `POINT`
- `posts` — published trips; `likes_count` / `views_count` updated by Supabase triggers/Edge Functions — **never update these manually**
- `follows`, `likes`, `comments` — social layer

## Key Behaviors

**GPS Tracking:**
- Use `kCLLocationAccuracyBest` when app is active, drop to `kCLLocationAccuracyHundredMeters` in background
- Write coordinates to SwiftData locally; sync to `route_points` table when network available
- On trip completion, build `trips.route` (LINESTRING) from all route_points; conflict resolution: server wins by `recorded_at`

**Postcard Generation:**
- Map snapshot via `MKMapSnapshotter`
- Route + photo collage drawn with `UIGraphicsImageRenderer`
- Final `UIImage` uploaded to Supabase Storage; URL saved to `trips.postcard_url`

**Photos:**
- Compress to max 1MB before upload to Supabase Storage

## MVP Scope

The current build targets MVP only. Not yet implemented (Phase 2+): likes, comments, follows/feed, map filters, messaging, notifications.

## Custom Skills

- `/new-screen` — scaffold a new SwiftUI screen (View + ViewModel) following project conventions
- `/supabase-query` — generate Swift async/await Supabase query for Via's schema
- `/commit` — create a git commit with the project's conventional commit format (`feat(scope): ...`)
