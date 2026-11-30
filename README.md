# Cave-X — Cyber-Industrial Gaming E-Commerce & PC Builder

<div align="center">

![Cave X Logo](mobile/assets/images/logo.png)

**Next-Gen Gaming Hardware E-Commerce & Interactive PC Builder Platform**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Laravel](https://img.shields.io/badge/Laravel-11.x-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)](https://laravel.com)
[![PHP](https://img.shields.io/badge/PHP-8.3-777BB4?style=for-the-badge&logo=php&logoColor=white)](https://php.net)
[![MySQL](https://img.shields.io/badge/MySQL-8.4-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://mysql.com)
[![Tests](https://img.shields.io/badge/Tests-100%25_Passing-00FF9D?style=for-the-badge&logo=checkmarx&logoColor=black)](https://github.com/Caydro/Cave-X)

</div>

---

## ⚡ Overview

**Cave-X** is a full-stack, enterprise-grade e-commerce application tailored for PC gaming enthusiasts and custom computer builders. Combining an Impeller-optimized **Flutter mobile application** with a high-throughput **Laravel 11 REST backend**, Cave-X delivers a tactile, cyberpunk-inspired shopping experience and real-time hardware compatibility engine.

### Highlights
- 🖥️ **Interactive PC Builder:** Real-time hardware compatibility matrix (CPU socket verification, DDR generation matching, form-factor constraints, and PSU wattage headroom calculation).
- 🎨 **Cyber-Industrial Design System:** Custom glassmorphism aesthetic built on Deep Navy (`#0B0F19`), Electric Cyan (`#00E5FF`), Neon Mint (`#00FF9D`), and Dark Slate (`#151D2A`).
- 🚀 **Animated Boot Splash:** Multi-phase holographic startup animation with dual neon rotating rings, pulsing central emblem, live diagnostics ticker, and gradient progress indicator.
- 📱 **Multi-Density Adaptive Launcher Icons:** Cyberpunk emblem rendered across all standard Android densities (`mdpi` through `xxxhdpi`) plus adaptive icon support (`anydpi-v26`).
- 💰 **Piastre Integer Financial Precision:** All monetary amounts are stored and calculated as 64-bit integers (`1 EGP = 100 Piastres`) to eliminate IEEE-754 floating-point rounding errors.
- 🛡️ **Sanctum Multi-Role Security:** Granular access controls separating Admin, Staff, and Customer privileges.
- 🧪 **100% Test Coverage:** All 49 Flutter unit/widget tests and 52 Laravel Pest feature/unit tests are completely green.

---

## 🏗️ Architecture

```mermaid
graph TD
    subgraph Client ["Flutter Mobile Client (Dart 3 / BLoC)"]
        UI["Presentation Layer (Cyber-Industrial UI / Glassmorphism)"]
        BLOC["State Management (BLoC / Cubit Pattern)"]
        DOMAIN["Domain Layer (Entities / Use Cases)"]
        DATA["Data Layer (Repositories / Retrofit / Dio)"]
        UI --> BLOC
        BLOC --> DOMAIN
        DOMAIN --> DATA
    end

    subgraph Backend ["Laravel 11 REST API (PHP 8.3)"]
        SANCTUM["Sanctum Auth Middleware & Rate Limiter"]
        CTRL["API Controllers (V1)"]
        ENGINE["PC Compatibility & Wattage Engine"]
        FILAMENT["Filament Admin Panel"]
        SANCTUM --> CTRL
        CTRL --> ENGINE
    end

    subgraph Database ["MySQL 8.4 Enterprise Database"]
        DB[(cavex_db)]
    end

    DATA <==>|"REST / JSON (HTTPS)"| SANCTUM
    CTRL <==>|"Eloquent ORM"| DB
    FILAMENT <==>|"Admin Management"| DB
```

---

## 📂 Repository Structure

```
Cave-X/
├── mobile/                     # Flutter Mobile Application
│   ├── android/                # Android native wrapper & launcher assets
│   ├── assets/                 # App icons, vectors, and cyberpunk brand artwork
│   ├── lib/
│   │   ├── core/               # Theme, network client, errors, dependency injection
│   │   ├── features/           # Feature slices (Auth, Catalog, Cart, PC Builder, Profile)
│   │   └── main.dart           # App entrypoint & bootstrap
│   └── test/                   # Unit & Widget test suites (49 passing tests)
│
├── backend/                    # Laravel 11 REST API
│   ├── app/
│   │   ├── Filament/           # Filament Admin Resource dashboards
│   │   ├── Http/Controllers/   # API V1 Endpoints (Auth, Products, Cart, Orders, PC Builder)
│   │   ├── Models/             # Eloquent Models & relationships
│   │   └── Services/           # Compatibility validation & Wattage calculator services
│   ├── config/                 # Framework & Sanctum configuration
│   ├── database/               # Migrations, factories, and seeders
│   ├── routes/api.php          # Versioned RESTful API routes
│   └── tests/                  # Pest PHP test suites (52 passing tests, 358 assertions)
│
├── database/                   # Ready-to-import MySQL Database
│   ├── cavex_db.sql            # Complete database dump (schema + sample data + seeders)
│   └── README.md               # Database setup and import instructions
│
├── .gitignore                  # Root Git ignore rules
└── README.md                   # Full-Stack Monorepo Documentation
```

---

## 🚀 Quick Start Guide

### 1. Database Setup

1. Make sure MySQL (v8.4+) or MariaDB is running (e.g., via **Laragon** or **Docker**).
2. Create and import the database:

```bash
# Using MySQL CLI
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS cavex_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -p cavex_db < database/cavex_db.sql
```

*See [database/README.md](database/README.md) for full instructions and HeidiSQL/phpMyAdmin steps.*

---

### 2. Backend Setup (Laravel 11)

```bash
cd backend

# Install PHP dependencies
composer install

# Create environment configuration
copy .env.example .env

# Generate application encryption key
php artisan key:generate

# Verify database connection in .env:
# DB_CONNECTION=mysql
# DB_HOST=127.0.0.1
# DB_PORT=3306
# DB_DATABASE=cavex_db
# DB_USERNAME=root
# DB_PASSWORD=

# Start local API development server
php artisan serve
```

The API will be available at: `http://127.0.0.1:8000/api/v1`
Filament Admin Panel: `http://127.0.0.1:8000/admin`

---

### 3. Mobile Setup (Flutter)

```bash
cd mobile

# Install Flutter dependencies
flutter pub get

# Run all unit and widget tests
flutter test

# Run the app on connected emulator or physical device
flutter run
```

---

## 🔑 Pre-Configured Test Credentials

All pre-seeded test accounts use the password: `password123`

| Role | Email | Password | Access Level |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@cavex.local` | `password123` | Full access to Filament Admin dashboard & all API routes |
| **Staff** | `staff@cavex.local` | `password123` | Product catalog editing, stock updates, order fulfillment |
| **Customer** | `customer@cavex.local` | `password123` | Storefront, cart, checkout, PC custom build creation |

---

## 🛠️ Technology Stack

### Mobile Frontend
- **Framework:** [Flutter](https://flutter.dev) (Dart 3, null safety)
- **Architecture:** Clean Architecture + Feature-Driven Folder Structure
- **State Management:** `flutter_bloc` / Cubit
- **Routing:** `go_router`
- **Networking:** `dio` with automated token refresh & auth interceptors
- **Styling:** Custom Cyber-Industrial Theme with Glassmorphic cards, gradient borders, and glowing accents
- **Graphics Engine:** Android Impeller (Vulkan / OpenGLES)

### Backend API
- **Framework:** [Laravel 11](https://laravel.com)
- **Language:** PHP 8.3+
- **Authentication:** Laravel Sanctum (Bearer Token)
- **Admin Panel:** [Filament 3](https://filamentphp.com)
- **Testing:** Pest PHP Testing Framework (v3)
- **Database:** MySQL 8.4+

---

## 🧪 Testing

### Running Mobile Tests
```bash
cd mobile
flutter test
```
*Output: 49/49 tests passed (100% green).*

### Running Backend Tests
```bash
cd backend
php artisan test
```
*Output: 52/52 tests passed, 358 assertions (100% green).*

---

## 📦 Production Release APKs

The mobile project includes production release builds optimized for ARM64, ARMv7, and x86_64 devices:

| Architecture | APK File | Size |
| :--- | :--- | :--- |
| **ARM64 (Modern Devices)** | `app-arm64-v8a-release.apk` | ~19.8 MB |
| **ARMv7 (Legacy Devices)** | `app-armeabi-v7a-release.apk` | ~17.7 MB |
| **x86_64 (Emulators/Tablets)** | `app-x86_64-release.apk` | ~21.0 MB |
| **Universal Release** | `app-release.apk` | ~21.3 MB |

---

## 📄 License

This project is licensed under the MIT License — see the LICENSE file for details.
