-- ==============================================================================
-- CAVE X E-COMMERCE & HARDWARE PLATFORM
-- Senior SQL Relational DDL Architecture (MySQL 8.0+ / InnoDB)
-- Currency Standard: All monetary amounts stored as BIGINT UNSIGNED (Piastres)
-- Charset: utf8mb4 / Collation: utf8mb4_unicode_ci
-- ==============================================================================

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `compatibility_rules`;
DROP TABLE IF EXISTS `saved_build_items`;
DROP TABLE IF EXISTS `saved_builds`;
DROP TABLE IF EXISTS `reviews`;
DROP TABLE IF EXISTS `coupon_redemptions`;
DROP TABLE IF EXISTS `coupons`;
DROP TABLE IF EXISTS `refunds`;
DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `order_status_history`;
DROP TABLE IF EXISTS `order_items`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `compare_items`;
DROP TABLE IF EXISTS `wishlists`;
DROP TABLE IF EXISTS `cart_items`;
DROP TABLE IF EXISTS `carts`;
DROP TABLE IF EXISTS `inventories`;
DROP TABLE IF EXISTS `product_images`;
DROP TABLE IF EXISTS `product_attributes`;
DROP TABLE IF EXISTS `product_variants`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `brands`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `addresses`;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------------------------
-- 1. ADDRESSES
-- ------------------------------------------------------------------------------
CREATE TABLE `addresses` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `recipient_name` VARCHAR(150) NOT NULL,
    `phone` VARCHAR(25) NOT NULL,
    `street_address` VARCHAR(255) NOT NULL,
    `building_no` VARCHAR(50) NULL,
    `floor_no` VARCHAR(20) NULL,
    `apartment_no` VARCHAR(20) NULL,
    `city` VARCHAR(100) NOT NULL,
    `state_governorate` VARCHAR(100) NOT NULL, -- e.g. Cairo, Giza, Alexandria
    `postal_code` VARCHAR(20) NULL,
    `is_default` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `addresses_uuid_unique` (`uuid`),
    KEY `addresses_user_id_idx` (`user_id`),
    CONSTRAINT `fk_addresses_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 2. CATEGORIES (Hierarchical Nested Categories)
-- ------------------------------------------------------------------------------
CREATE TABLE `categories` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `parent_id` BIGINT UNSIGNED NULL,
    `slug` VARCHAR(100) NOT NULL,
    `name_en` VARCHAR(150) NOT NULL,
    `name_ar` VARCHAR(150) NOT NULL,
    `description_en` TEXT NULL,
    `description_ar` TEXT NULL,
    `icon_url` VARCHAR(255) NULL,
    `banner_url` VARCHAR(255) NULL,
    `sort_order` INT NOT NULL DEFAULT 0,
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `categories_uuid_unique` (`uuid`),
    UNIQUE KEY `categories_slug_unique` (`slug`),
    KEY `categories_parent_id_idx` (`parent_id`),
    KEY `categories_active_order_idx` (`is_active`, `sort_order`),
    CONSTRAINT `fk_categories_parent_id` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 3. BRANDS
-- ------------------------------------------------------------------------------
CREATE TABLE `brands` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `slug` VARCHAR(100) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `logo_url` VARCHAR(255) NULL,
    `website` VARCHAR(255) NULL,
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `brands_uuid_unique` (`uuid`),
    UNIQUE KEY `brands_slug_unique` (`slug`),
    KEY `brands_active_name_idx` (`is_active`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 4. PRODUCTS
-- ------------------------------------------------------------------------------
CREATE TABLE `products` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `category_id` BIGINT UNSIGNED NOT NULL,
    `brand_id` BIGINT UNSIGNED NOT NULL,
    `slug` VARCHAR(150) NOT NULL,
    `sku` VARCHAR(60) NOT NULL,
    `barcode` VARCHAR(60) NULL,
    `name_en` VARCHAR(200) NOT NULL,
    `name_ar` VARCHAR(200) NOT NULL,
    `description_en` LONGTEXT NULL,
    `description_ar` LONGTEXT NULL,
    `base_price_piastres` BIGINT UNSIGNED NOT NULL, -- e.g. 100000 = 1000.00 EGP
    `sale_price_piastres` BIGINT UNSIGNED NULL,     -- active sale price if present
    `cost_price_piastres` BIGINT UNSIGNED NULL,     -- inventory cost tracking
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `is_featured` TINYINT(1) NOT NULL DEFAULT 0,
    `is_cave_original` TINYINT(1) NOT NULL DEFAULT 0,
    `warranty_months` INT UNSIGNED NOT NULL DEFAULT 12,
    `returnable` TINYINT(1) NOT NULL DEFAULT 1,
    `view_count` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `products_uuid_unique` (`uuid`),
    UNIQUE KEY `products_slug_unique` (`slug`),
    UNIQUE KEY `products_sku_unique` (`sku`),
    KEY `products_barcode_idx` (`barcode`),
    KEY `products_cat_active_price_idx` (`category_id`, `is_active`, `base_price_piastres`),
    KEY `products_brand_active_idx` (`brand_id`, `is_active`),
    KEY `products_featured_idx` (`is_featured`, `is_active`),
    KEY `products_cave_originals_idx` (`is_cave_original`, `is_active`),
    FULLTEXT KEY `ft_products_search` (`name_en`, `name_ar`, `sku`),
    CONSTRAINT `fk_products_category_id` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_products_brand_id` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 5. PRODUCT VARIANTS
-- ------------------------------------------------------------------------------
CREATE TABLE `product_variants` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `sku` VARCHAR(60) NOT NULL,
    `barcode` VARCHAR(60) NULL,
    `name_en` VARCHAR(150) NOT NULL,
    `name_ar` VARCHAR(150) NOT NULL,
    `additional_price_piastres` BIGINT NOT NULL DEFAULT 0,
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `variants_uuid_unique` (`uuid`),
    UNIQUE KEY `variants_sku_unique` (`sku`),
    KEY `variants_product_id_idx` (`product_id`),
    CONSTRAINT `fk_variants_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 6. PRODUCT ATTRIBUTES & TECHNICAL SPECIFICATIONS
-- ------------------------------------------------------------------------------
CREATE TABLE `product_attributes` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `attribute_key` VARCHAR(80) NOT NULL,   -- e.g. socket, tdp_watts, length_mm, ram_type
    `attribute_value` VARCHAR(255) NOT NULL,-- e.g. AM5, 170, 304, DDR5
    `attribute_unit` VARCHAR(30) NULL,      -- e.g. W, mm, GHz, GB
    `is_filterable` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `attributes_product_key_idx` (`product_id`, `attribute_key`),
    KEY `attributes_key_val_filterable_idx` (`attribute_key`, `attribute_value`, `is_filterable`),
    CONSTRAINT `fk_attributes_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 7. PRODUCT IMAGES
-- ------------------------------------------------------------------------------
CREATE TABLE `product_images` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `variant_id` BIGINT UNSIGNED NULL,
    `image_url` VARCHAR(255) NOT NULL,
    `thumbnail_url` VARCHAR(255) NULL,
    `alt_text` VARCHAR(150) NULL,
    `is_primary` TINYINT(1) NOT NULL DEFAULT 0,
    `sort_order` INT NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `product_images_product_idx` (`product_id`, `is_primary`, `sort_order`),
    CONSTRAINT `fk_product_images_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_product_images_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 8. INVENTORY (Pessimistic Concurrency Stock Control)
-- ------------------------------------------------------------------------------
CREATE TABLE `inventories` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `variant_id` BIGINT UNSIGNED NULL,
    `quantity_on_hand` INT NOT NULL DEFAULT 0,
    `quantity_reserved` INT NOT NULL DEFAULT 0, -- Stock temporarily locked in pending checkout
    `safety_stock_threshold` INT NOT NULL DEFAULT 5,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `inventory_prod_var_unique` (`product_id`, `variant_id`),
    CONSTRAINT `fk_inventory_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_inventory_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 9. CARTS & CART ITEMS (Server-side validation)
-- ------------------------------------------------------------------------------
CREATE TABLE `carts` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `user_id` BIGINT UNSIGNED NULL,
    `guest_id` VARCHAR(100) NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `carts_uuid_unique` (`uuid`),
    KEY `carts_user_id_idx` (`user_id`),
    KEY `carts_guest_id_idx` (`guest_id`),
    CONSTRAINT `fk_carts_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cart_items` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `cart_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `variant_id` BIGINT UNSIGNED NULL,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `cart_items_cart_prod_var_unique` (`cart_id`, `product_id`, `variant_id`),
    CONSTRAINT `fk_cart_items_cart_id` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_cart_items_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_cart_items_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 10. WISHLISTS & COMPARE ITEMS
-- ------------------------------------------------------------------------------
CREATE TABLE `wishlists` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `wishlists_user_prod_unique` (`user_id`, `product_id`),
    CONSTRAINT `fk_wishlists_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_wishlists_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `compare_items` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NULL,
    `guest_id` VARCHAR(100) NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `compare_user_prod_idx` (`user_id`, `product_id`),
    KEY `compare_guest_prod_idx` (`guest_id`, `product_id`),
    CONSTRAINT `fk_compare_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_compare_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 11. ORDERS & ORDER ITEMS
-- ------------------------------------------------------------------------------
CREATE TABLE `orders` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `order_number` VARCHAR(30) NOT NULL, -- e.g. CVX-20261130-9428
    `user_id` BIGINT UNSIGNED NOT NULL,
    `address_id` BIGINT UNSIGNED NOT NULL,
    `status` ENUM('pending_payment', 'confirmed', 'packed', 'shipped', 'out_for_delivery', 'delivered', 'cancelled', 'return_requested', 'returned', 'refunded') NOT NULL DEFAULT 'pending_payment',
    `payment_status` ENUM('unpaid', 'authorized', 'captured', 'failed', 'refunded', 'partially_refunded') NOT NULL DEFAULT 'unpaid',
    `delivery_method` ENUM('standard', 'express', 'store_pickup') NOT NULL DEFAULT 'standard',
    `subtotal_piastres` BIGINT UNSIGNED NOT NULL,
    `tax_piastres` BIGINT UNSIGNED NOT NULL,
    `shipping_fee_piastres` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `discount_piastres` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_piastres` BIGINT UNSIGNED NOT NULL,
    `currency` CHAR(3) NOT NULL DEFAULT 'EGP',
    `idempotency_key` VARCHAR(100) NULL,
    `notes` TEXT NULL,
    `paid_at` TIMESTAMP NULL DEFAULT NULL,
    `packed_at` TIMESTAMP NULL DEFAULT NULL,
    `shipped_at` TIMESTAMP NULL DEFAULT NULL,
    `delivered_at` TIMESTAMP NULL DEFAULT NULL,
    `cancelled_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `orders_uuid_unique` (`uuid`),
    UNIQUE KEY `orders_order_number_unique` (`order_number`),
    UNIQUE KEY `orders_idempotency_unique` (`idempotency_key`),
    KEY `orders_user_status_idx` (`user_id`, `status`),
    KEY `orders_created_at_idx` (`created_at`),
    CONSTRAINT `fk_orders_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_orders_address_id` FOREIGN KEY (`address_id`) REFERENCES `addresses` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `order_items` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `variant_id` BIGINT UNSIGNED NULL,
    `snapshot_product_name` VARCHAR(200) NOT NULL,
    `snapshot_sku` VARCHAR(60) NOT NULL,
    `snapshot_image_url` VARCHAR(255) NULL,
    `unit_price_piastres` BIGINT UNSIGNED NOT NULL,
    `tax_rate_percent` DECIMAL(5,2) NOT NULL DEFAULT 14.00,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 1,
    `total_piastres` BIGINT UNSIGNED NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `order_items_order_id_idx` (`order_id`),
    CONSTRAINT `fk_order_items_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_order_items_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_order_items_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `order_status_history` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT UNSIGNED NOT NULL,
    `previous_status` VARCHAR(40) NULL,
    `new_status` VARCHAR(40) NOT NULL,
    `changed_by_user_id` BIGINT UNSIGNED NULL,
    `note` TEXT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `status_history_order_id_idx` (`order_id`),
    CONSTRAINT `fk_status_history_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 12. PAYMENTS & REFUNDS
-- ------------------------------------------------------------------------------
CREATE TABLE `payments` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `order_id` BIGINT UNSIGNED NOT NULL,
    `gateway` VARCHAR(50) NOT NULL, -- e.g. paymob, fawry, cod
    `transaction_id` VARCHAR(150) NULL,
    `payment_method` VARCHAR(50) NOT NULL, -- card, wallet, cod, valu
    `amount_piastres` BIGINT UNSIGNED NOT NULL,
    `currency` CHAR(3) NOT NULL DEFAULT 'EGP',
    `status` ENUM('initiated', 'pending', 'successful', 'failed', 'refunded') NOT NULL DEFAULT 'initiated',
    `raw_payload` JSON NULL,
    `error_message` TEXT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `payments_uuid_unique` (`uuid`),
    KEY `payments_order_id_idx` (`order_id`),
    KEY `payments_tx_id_idx` (`transaction_id`),
    CONSTRAINT `fk_payments_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `refunds` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `order_id` BIGINT UNSIGNED NOT NULL,
    `payment_id` BIGINT UNSIGNED NOT NULL,
    `amount_piastres` BIGINT UNSIGNED NOT NULL,
    `reason` VARCHAR(255) NOT NULL,
    `status` ENUM('pending', 'approved', 'rejected', 'completed') NOT NULL DEFAULT 'pending',
    `processed_by_user_id` BIGINT UNSIGNED NULL,
    `gateway_refund_id` VARCHAR(150) NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `refunds_uuid_unique` (`uuid`),
    KEY `refunds_order_id_idx` (`order_id`),
    CONSTRAINT `fk_refunds_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_refunds_payment_id` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 13. COUPONS & REDEMPTIONS
-- ------------------------------------------------------------------------------
CREATE TABLE `coupons` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `code` VARCHAR(50) NOT NULL,
    `type` ENUM('percentage', 'fixed_amount') NOT NULL,
    `value_piastres_or_percent` BIGINT UNSIGNED NOT NULL,
    `min_order_piastres` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `max_discount_piastres` BIGINT UNSIGNED NULL,
    `usage_limit_total` INT UNSIGNED NULL,
    `usage_limit_per_user` INT UNSIGNED NOT NULL DEFAULT 1,
    `valid_from` TIMESTAMP NOT NULL,
    `valid_until` TIMESTAMP NOT NULL,
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `coupons_code_unique` (`code`),
    KEY `coupons_active_dates_idx` (`is_active`, `valid_from`, `valid_until`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `coupon_redemptions` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `coupon_id` BIGINT UNSIGNED NOT NULL,
    `order_id` BIGINT UNSIGNED NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `discount_amount_piastres` BIGINT UNSIGNED NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `redemptions_coupon_user_idx` (`coupon_id`, `user_id`),
    CONSTRAINT `fk_redemptions_coupon_id` FOREIGN KEY (`coupon_id`) REFERENCES `coupons` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_redemptions_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 14. REVIEWS & RATINGS
-- ------------------------------------------------------------------------------
CREATE TABLE `reviews` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `rating` TINYINT UNSIGNED NOT NULL, -- 1 to 5
    `title` VARCHAR(150) NULL,
    `comment` TEXT NULL,
    `is_verified_purchase` TINYINT(1) NOT NULL DEFAULT 0,
    `status` ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'approved',
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `reviews_product_rating_idx` (`product_id`, `status`, `rating`),
    CONSTRAINT `fk_reviews_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_reviews_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 15. PC BUILDER ENGINE & SAVED BUILDS
-- ------------------------------------------------------------------------------
CREATE TABLE `saved_builds` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` CHAR(36) NOT NULL,
    `user_id` BIGINT UNSIGNED NULL,
    `share_code` VARCHAR(24) NOT NULL,
    `title` VARCHAR(150) NOT NULL DEFAULT 'Custom Gaming Rig',
    `description` TEXT NULL,
    `total_price_piastres` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_tdp_watts` INT UNSIGNED NOT NULL DEFAULT 0,
    `recommended_psu_watts` INT UNSIGNED NOT NULL DEFAULT 0,
    `is_compatible` TINYINT(1) NOT NULL DEFAULT 1,
    `compatibility_notes` JSON NULL,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `builds_uuid_unique` (`uuid`),
    UNIQUE KEY `builds_share_code_unique` (`share_code`),
    KEY `builds_user_id_idx` (`user_id`, `created_at`),
    CONSTRAINT `fk_saved_builds_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `saved_build_items` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `saved_build_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `slot_key` VARCHAR(32) NOT NULL, -- cpu, motherboard, ram, gpu, storage, psu, case, cooler
    `quantity` INT UNSIGNED NOT NULL DEFAULT 1,
    `unit_price_piastres` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `build_items_slot_idx` (`saved_build_id`, `slot_key`),
    CONSTRAINT `fk_build_items_build_id` FOREIGN KEY (`saved_build_id`) REFERENCES `saved_builds` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_build_items_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `compatibility_rules` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `rule_name` VARCHAR(100) NOT NULL,
    `source_category` VARCHAR(50) NOT NULL,
    `target_category` VARCHAR(50) NOT NULL,
    `source_attribute` VARCHAR(80) NOT NULL,
    `target_attribute` VARCHAR(80) NOT NULL,
    `operator` ENUM('equals', 'lte', 'gte', 'in_set', 'wattage_headroom') NOT NULL,
    `error_severity` ENUM('error', 'warning', 'info') NOT NULL DEFAULT 'error',
    `message_en` VARCHAR(255) NOT NULL,
    `message_ar` VARCHAR(255) NOT NULL,
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `rules_source_target_idx` (`source_category`, `target_category`, `is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
