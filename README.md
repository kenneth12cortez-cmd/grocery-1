# 🛒 Freshly

**Freshly** is a cross-platform mobile grocery price-comparison and shrinkflation-tracking application built with **Flutter**, **Dart**, and **Supabase**. Designed for budget-conscious shoppers in the Philippines, it normalizes package sizes and pack counts into standardized unit prices so you can compare costs across stores, monitor historical price changes, and spot hidden package downsizing at a glance.

---

## ✨ Features

* **📊 Interactive Unit-Price Calculator:** Convert shelf price, pack size, pack count, and measurement units (`g`, `kg`, `ml`, `L`, `oz`) into standardized unit costs (`per 100g`, `per 100ml`) directly while shopping.
* **🏪 Cross-Store Price Comparison:** Track products across supermarkets, *palengkes* (public markets), convenience stores, and *sari-sari* stores, with the lowest-cost option and potential savings highlighted automatically.
* **📉 Price History & Shrinkflation Detection:** Maintain a chronological log of observed prices and package sizes for every item, automatically flagging potential shrinkflation when net weight or volume drops while the price stays the same or increases.
* **🎨 Customizable Emoji Icons & Material 3 UI:** Personalize products and stores with custom emoji icons inside a bright, borderless Material 3 interface featuring quick search, filtering, and docked bottom navigation.
* **🔐 Authentication & Profile Management:** Powered by Supabase Auth and PostgreSQL with email/password registration, password visibility toggles, in-app password recovery, session persistence, and username/activity tracking.

---

## 🛠️ Tech Stack

* **Frontend:** Flutter & Dart (Material 3)
* **Backend & Auth:** Supabase (PostgreSQL, Row-Level Security, Supabase Auth)
* **State & Architecture:** Repository/Service pattern with client-side unit normalization

---

## 🗄️ Database Schema Overview

Freshly uses five core tables in Supabase (`public` schema) linked to `auth.users` and protected by Row-Level Security (RLS):

* **`profiles`:** Stores user profile details (`id`, `display_name`, `created_at`).
* **`categories`:** Stores product category classifications (`category_id`, `category_name`).
* **`products`:** Stores tracked grocery items (`product_id`, `product_name`, `brand`, `category_id`, `emoji`, `owner_id`, `created_at`).
* **`stores`:** Stores retail locations (`id`, `name`, `emoji`, `owner_id`, `created_at`).
* **`price_records`:** Stores observed shelf prices and normalized unit costs (`id`, `owner_id`, `product_id`, `store_id`, `price`, `item_count`, `size_per_item`, `measurement`, `total_size`, `unit_price`, `notes`, `recorded_at`, `created_at`).

---

## 🚀 Getting Started

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or later)
* Dart SDK
* A [Supabase](https://supabase.com/) project with Auth and PostgreSQL tables configured
* Android Studio / VS Code with an Android device or emulator

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/kenneth12cortez-cmd/grocery-1.git
   cd grocery-1
   
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   
   ```
   
3. **Configure Supabase credentials:**
Add your Supabase Project URL and Anon Key to your environment configuration (e.g., `.env` or `lib/core/constants/supabase_constants.dart`, depending on your local setup—never commit private service keys).

5. **Run the app:**
   ```bash
   flutter run
   ```
   
### Building an Installable Android APK

```bash
flutter clean
flutter pub get
flutter build apk --release

```

The generated APK will be located at `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🧪 Running Tests

```bash
flutter analyze
flutter test

```

---

## 📄 License

This project was developed for academic and personal use.
