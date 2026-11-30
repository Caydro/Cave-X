# Cave X Enterprise Database Architecture & Relational Schema Dictionary

## 1. Executive Summary & Senior SQL Standards
- **Database Engine:** MySQL 8.0+ / InnoDB with strict referential integrity.
- **Character Set & Collation:** `utf8mb4` with `utf8mb4_unicode_ci` (full Arabic and emoji support).
- **Monetary Rule (Zero IEEE-754 Floats):** All prices, discounts, sub-totals, taxes, and shipping rates are stored strictly as `BIGINT UNSIGNED` in minor units (**Piastres**, where 1 EGP = 100 Piastres).
- **Pessimistic Concurrency:** Stock reservations are held in the `inventories` table (`quantity_on_hand` vs `quantity_reserved`) and updated inside atomic `DB::transaction` blocks with `SELECT ... FOR UPDATE`.
- **Order Snapshots:** Line items snapshot the product name, SKU, price, and image at order time to ensure historical integrity against price changes or product deletions.
- **UUID Security Layer:** All client-facing endpoints use 36-character UUIDs (`uuid`) to prevent ID enumeration attacks, while maintaining high-performance internal auto-increment `BIGINT` primary keys for joins and foreign keys.

---

## 2. Relational Architecture Diagram

```mermaid
erDiagram
    USERS ||--o{ ADDRESSES : "1:N"
    USERS ||--o{ ORDERS : "1:N"
    USERS ||--o{ REVIEWS : "1:N"
    USERS ||--o{ SAVED_BUILDS : "1:N"
    CATEGORIES ||--o{ CATEGORIES : "1:N (Nested)"
    CATEGORIES ||--o{ PRODUCTS : "1:N"
    BRANDS ||--o{ PRODUCTS : "1:N"
    PRODUCTS ||--o{ PRODUCT_VARIANTS : "1:N"
    PRODUCTS ||--o{ PRODUCT_ATTRIBUTES : "1:N"
    PRODUCTS ||--o{ PRODUCT_IMAGES : "1:N"
    PRODUCTS ||--|| INVENTORIES : "1:1"
    CARTS ||--o{ CART_ITEMS : "1:N"
    ORDERS ||--o{ ORDER_ITEMS : "1:N"
    ORDERS ||--o{ ORDER_STATUS_HISTORY : "1:N"
    ORDERS ||--o{ PAYMENTS : "1:N"
    ORDERS ||--o{ REFUNDS : "1:N"
    SAVED_BUILDS ||--o{ SAVED_BUILD_ITEMS : "1:N"
    COUPONS ||--o{ COUPON_REDEMPTIONS : "1:N"
```

---

## 3. Core Tables & Constraint Matrix

| Table Name | Primary Key | Foreign Keys | Cascading Strategy | Critical Indexes |
|---|---|---|---|---|
| `users` | `id` (BIGINT) | None | N/A | `email` (UNIQUE), `phone` (UNIQUE) |
| `addresses` | `id` (BIGINT) | `user_id` -> `users.id` | `ON DELETE CASCADE` | `user_id`, `state_governorate` |
| `categories` | `id` (BIGINT) | `parent_id` -> `categories.id` | `ON DELETE SET NULL` | `slug` (UNIQUE), `(is_active, sort_order)` |
| `brands` | `id` (BIGINT) | None | N/A | `slug` (UNIQUE), `(is_active, name)` |
| `products` | `id` (BIGINT) | `category_id`, `brand_id` | `ON DELETE RESTRICT` | `sku` (UNIQUE), `slug` (UNIQUE), FULLTEXT(`name_en, name_ar, sku`) |
| `product_variants`| `id` (BIGINT) | `product_id` -> `products.id` | `ON DELETE CASCADE` | `sku` (UNIQUE), `product_id` |
| `product_attributes`| `id` (BIGINT) | `product_id` -> `products.id` | `ON DELETE CASCADE` | `(attribute_key, attribute_value, is_filterable)` |
| `inventories` | `id` (BIGINT) | `product_id`, `variant_id` | `ON DELETE CASCADE` | `(product_id, variant_id)` (UNIQUE) |
| `carts` | `id` (BIGINT) | `user_id` -> `users.id` | `ON DELETE CASCADE` | `uuid` (UNIQUE), `guest_id` |
| `cart_items` | `id` (BIGINT) | `cart_id`, `product_id`, `variant_id` | `ON DELETE CASCADE` | `(cart_id, product_id, variant_id)` (UNIQUE) |
| `orders` | `id` (BIGINT) | `user_id`, `address_id` | `ON DELETE RESTRICT` | `order_number` (UNIQUE), `idempotency_key` (UNIQUE), `(user_id, status)` |
| `order_items` | `id` (BIGINT) | `order_id`, `product_id`, `variant_id` | `ON DELETE RESTRICT` | `order_id` |
| `payments` | `id` (BIGINT) | `order_id` -> `orders.id` | `ON DELETE RESTRICT` | `uuid` (UNIQUE), `transaction_id`, `order_id` |
| `saved_builds` | `id` (BIGINT) | `user_id` -> `users.id` | `ON DELETE SET NULL` | `share_code` (UNIQUE), `(user_id, created_at)` |
| `saved_build_items` | `id` (BIGINT) | `saved_build_id`, `product_id` | `ON DELETE CASCADE` | `(saved_build_id, slot_key)` |
| `compatibility_rules` | `id` (BIGINT) | None | N/A | `(source_category, target_category, is_active)` |
| `notifications` | `id` (BIGINT) | `user_id` -> `users.id` | `ON DELETE CASCADE` | `(user_id, read_at)`, `created_at` |

---

## 4. Execution Instructions
To re-create or restore the clean database at any time:
```bash
mysql -u root -p cavex_db < database_schema/01_schema_ddl.sql
mysql -u root -p cavex_db < database_schema/02_dummy_seed_data.sql
```
