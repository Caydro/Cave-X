# Cave-X Database Schema

This directory contains the production-ready, fully migrated and seeded MySQL database dump for the Cave-X E-Commerce & Custom PC Builder platform.

## File Information

- **Dump File**: `cavex_db.sql`
- **Target Database Name**: `cavex_db`
- **Engine**: MySQL 8.4+ / MariaDB 10.11+
- **Default Charset**: `utf8mb4`
- **Collation**: `utf8mb4_unicode_ci`
- **Default Port**: `3306`
- **Currency Storage**: Minor units (Piastres / cents) as integers (`1 EGP = 100 Piastres`) to prevent floating-point rounding errors.

---

## Quick Import Instructions

### Option 1: MySQL CLI (Recommended)
```bash
# 1. Create the database
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS cavex_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 2. Import the SQL dump
mysql -u root -p cavex_db < cavex_db.sql
```

### Option 2: Laragon / phpMyAdmin
1. Start Laragon (MySQL service).
2. Open **phpMyAdmin** (`http://localhost/phpmyadmin`) or **HeidiSQL**.
3. Create a new database named `cavex_db` with collation `utf8mb4_unicode_ci`.
4. Click **Import** -> Choose `database/cavex_db.sql` -> Click **Execute / Go**.

---

## Pre-Configured Test Accounts

All accounts use the standard password: `password123`

| Role | Email | Password | Permissions |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@cavex.local` | `password123` | Full access to Filament Admin panel & all APIs |
| **Staff / Manager** | `staff@cavex.local` | `password123` | Order processing, product & inventory management |
| **Customer** | `customer@cavex.local` | `password123` | Storefront browsing, cart, checkout, PC builder |

---

## Key Tables Overview

- `users` — Authentication, roles (`customer`, `staff`, `admin`), profile details.
- `products` — Hardware components, gaming peripherals, laptops, and accessories.
- `categories` — Component categories (`cpu`, `gpu`, `motherboard`, `ram`, `storage`, `psu`, `case`, `cooling`).
- `brands` — Top gaming brands (ASUS ROG, MSI, Corsair, AMD, Intel, NVIDIA, etc.).
- `product_specs` — Hardware attributes for PC compatibility (socket type, form factor, TDP, max GPU length, etc.).
- `pc_builds` — Custom user PC configurations with total wattage calculation and compatibility status.
- `pc_build_items` — Junction table mapping components to specific build slots.
- `orders` & `order_items` — Transaction records with status tracking, payment methods, and shipping addresses.
- `carts` & `cart_items` — Active shopping cart sessions.
- `addresses` — Customer delivery addresses.
- `reviews` — Verified customer product ratings and reviews.
- `wishlists` — Saved items for registered users.
