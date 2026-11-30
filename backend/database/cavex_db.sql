-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Nov 30, 2026 at 07:59 PM
-- Server version: 8.4.3
-- PHP Version: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `cavex_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `addresses`
--

CREATE TABLE `addresses` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `recipient_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(25) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `street_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `building_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `floor_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `apartment_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_governorate` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `postal_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `addresses`
--

INSERT INTO `addresses` (`id`, `uuid`, `user_id`, `recipient_name`, `phone`, `street_address`, `building_no`, `floor_no`, `apartment_no`, `city`, `state_governorate`, `postal_code`, `is_default`, `created_at`, `updated_at`) VALUES
(1, '77688b91-77a0-44b4-a4a7-d7827cb0987f', 3, 'Omar Hassan', '+201012345678', '90th North Street, Building 14B', '14B', '3', '302', 'New Cairo', 'Cairo', '11835', 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(2, 'bc2a5093-8618-43ee-9462-54a274d39144', 3, 'Omar Hassan (Work)', '+201012345678', 'Smart Village, Building B12', 'B12', '1', '10', '6th of October / Sheikh Zayed', 'Giza', '12577', 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `brands`
--

CREATE TABLE `brands` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `logo_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `website` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `brands`
--

INSERT INTO `brands` (`id`, `uuid`, `slug`, `name`, `logo_url`, `website`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, '79a73f55-4c83-4577-a491-b20fc6220c37', 'asus', 'ASUS ROG', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(2, '6c34e996-f581-4cc5-9cbf-c00c19ec6d15', 'amd', 'AMD', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(3, 'd71a201b-2930-4c1d-8657-fc06e3b75601', 'corsair', 'Corsair', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(4, '7749960f-b6db-4ef8-a57c-969625980254', 'cave-x-originals', 'Cave X Originals', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(5, 'b03c337e-85ad-4a6b-bb4c-4ffabffd79e3', 'intel', 'Intel', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(6, '9b50a7fe-f6a3-4b20-bb8c-8b4172d4bb8f', 'msi', 'MSI', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(7, 'aacf064f-1c7b-4ece-90ee-bf5536bd4c12', 'samsung', 'Samsung', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(8, '8630dbe6-70f3-4d7f-8085-4234550d17f0', 'nzxt', 'NZXT', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(9, 'b85feae8-dae7-4962-b435-71cc6509a045', 'deepcool', 'DeepCool', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(10, '15d47ebc-4bd9-468d-b7e0-ac2579038750', 'lian-li', 'Lian Li', NULL, NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-health_ping', 'b:1;', 1796068365);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `carts`
--

CREATE TABLE `carts` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `guest_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `carts`
--

INSERT INTO `carts` (`id`, `uuid`, `user_id`, `guest_id`, `created_at`, `updated_at`) VALUES
(1, '2e6c101d-fbd1-4f40-b13b-6aeb036edf9e', 3, NULL, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `cart_items`
--

CREATE TABLE `cart_items` (
  `id` bigint UNSIGNED NOT NULL,
  `cart_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `variant_id` bigint UNSIGNED DEFAULT NULL,
  `quantity` int UNSIGNED NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cart_items`
--

INSERT INTO `cart_items` (`id`, `cart_id`, `product_id`, `variant_id`, `quantity`, `created_at`, `updated_at`) VALUES
(1, 1, 2, NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `parent_id` bigint UNSIGNED DEFAULT NULL,
  `slug` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_en` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ar` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description_en` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `description_ar` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `icon_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banner_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `uuid`, `parent_id`, `slug`, `name_en`, `name_ar`, `description_en`, `description_ar`, `icon_url`, `banner_url`, `sort_order`, `is_active`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'eecb06cb-3c24-480e-923e-d44140a6f9f1', NULL, 'pc-components', 'PC Components', 'قطع الحواسيب', NULL, NULL, NULL, NULL, 1, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(2, '5963d1e9-f134-454d-b42d-55b4c7859085', 1, 'processors-cpu', 'Processors (CPU)', 'المعالجات المركزية', NULL, NULL, NULL, NULL, 1, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(3, '964c490a-6585-48c3-94c9-a06cb2f9ff66', 1, 'graphics-cards-gpu', 'Graphics Cards (GPU)', 'كروت الشاشة', NULL, NULL, NULL, NULL, 2, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(4, '1ba1bf2e-3905-4d95-aada-283da3dac1f4', 1, 'motherboards', 'Motherboards', 'اللوحات الأم', NULL, NULL, NULL, NULL, 3, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(5, '3feb7558-2540-47ae-86fc-c93e34a9c77e', 1, 'memory-ram', 'Memory (RAM)', 'ذاكرة الرام', NULL, NULL, NULL, NULL, 4, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(6, '7b093d13-a02e-4709-a4f9-d0107f17c195', 1, 'cases', 'PC Cases', 'صناديق الحواسيب', NULL, NULL, NULL, NULL, 5, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(7, '5ff55c5f-c15a-4d1e-9fc0-d43358433582', NULL, 'cave-x-gear', 'Cave X Originals Gear', 'منتجات كيف إكس الأصلية', NULL, NULL, NULL, NULL, 6, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(8, '583e5e02-d29f-456b-82ff-bb13764e0146', 1, 'storage', 'Storage (SSD & HDD)', 'وحدات التخزين', NULL, NULL, NULL, NULL, 6, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(9, '27b6df49-35da-4361-b97f-3f8c18205e16', 1, 'power-supply-units', 'Power Supply Units (PSU)', 'مزودات الطاقة', NULL, NULL, NULL, NULL, 7, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(10, '8a21f7ef-6517-4402-9adb-b3737038f771', 1, 'cpu-coolers', 'CPU Coolers', 'مبردات المعالج', NULL, NULL, NULL, NULL, 8, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `compare_items`
--

CREATE TABLE `compare_items` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `guest_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `inventories`
--

CREATE TABLE `inventories` (
  `id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `variant_id` bigint UNSIGNED DEFAULT NULL,
  `quantity_on_hand` int NOT NULL DEFAULT '0',
  `quantity_reserved` int NOT NULL DEFAULT '0',
  `safety_stock_threshold` int NOT NULL DEFAULT '5',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `inventories`
--

INSERT INTO `inventories` (`id`, `product_id`, `variant_id`, `quantity_on_hand`, `quantity_reserved`, `safety_stock_threshold`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 15, 1, 3, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(2, 2, NULL, 40, 0, 5, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(3, 3, NULL, 25, 0, 4, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(4, 4, NULL, 20, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(5, 5, NULL, 18, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(6, 6, NULL, 35, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(7, 7, NULL, 45, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(8, 8, NULL, 30, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(9, 9, NULL, 22, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(10, 10, NULL, 12, 0, 5, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `queue` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_11_30_150909_create_personal_access_tokens_table', 1),
(5, '2026_11_30_150940_create_permission_tables', 1),
(6, '2026_11_30_150952_add_phone_and_status_to_users_table', 1),
(7, '2026_11_30_152612_create_otps_table', 1),
(8, '2026_11_30_153615_create_categories_table', 1),
(9, '2026_11_30_153616_create_brands_table', 1),
(10, '2026_11_30_153617_create_products_table', 1),
(11, '2026_11_30_153618_create_product_variants_table', 1),
(12, '2026_11_30_153619_create_product_attributes_table', 1),
(13, '2026_11_30_153620_create_product_images_table', 1),
(14, '2026_11_30_153621_create_inventories_table', 1),
(15, '2026_11_30_155250_create_carts_table', 1),
(16, '2026_11_30_155251_create_cart_items_table', 1),
(17, '2026_11_30_155252_create_wishlists_table', 1),
(18, '2026_11_30_155253_create_compare_items_table', 1),
(19, '2026_11_30_161500_create_addresses_table', 1),
(20, '2026_11_30_161501_create_orders_table', 1),
(21, '2026_11_30_161502_create_order_items_table', 1),
(22, '2026_11_30_161503_create_order_status_history_table', 1),
(23, '2026_11_30_161504_create_payments_table', 1),
(24, '2026_11_30_163420_create_notifications_table', 1),
(25, '2026_11_30_164757_create_pc_builder_tables', 1);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_permissions`
--

CREATE TABLE `model_has_permissions` (
  `permission_id` bigint UNSIGNED NOT NULL,
  `model_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `model_has_roles`
--

CREATE TABLE `model_has_roles` (
  `role_id` bigint UNSIGNED NOT NULL,
  `model_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_roles`
--

INSERT INTO `model_has_roles` (`role_id`, `model_type`, `model_id`) VALUES
(3, 'App\\Models\\User', 1),
(5, 'App\\Models\\User', 2),
(1, 'App\\Models\\User', 3);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_id` bigint UNSIGNED NOT NULL,
  `data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `type`, `notifiable_type`, `notifiable_id`, `data`, `read_at`, `created_at`, `updated_at`) VALUES
('522ea178-58fc-4b2a-b221-117291d3a682', 'App\\Notifications\\OrderStatusUpdatedNotification', 'App\\Models\\User', 3, '{\"type\":\"order_status\",\"title\":\"Rig Assembled & Testing\",\"body\":\"Your custom build CVX-20261130-1001 passed 100% thermal benchmarks.\",\"icon\":\"precision_manufacturing\",\"action_url\":\"\\/orders\\/CVX-20261130-1001\"}', NULL, '2026-11-30 14:12:33', '2026-11-30 15:12:33'),
('5c75e499-8d3b-4b64-b685-e6eb2ef4d866', 'App\\Notifications\\OrderStatusUpdatedNotification', 'App\\Models\\User', 3, '{\"type\":\"order_status\",\"title\":\"Order Confirmed\",\"body\":\"Your order CVX-20261130-1001 is confirmed and awaiting technician testing.\",\"icon\":\"check_circle\",\"action_url\":\"\\/orders\\/CVX-20261130-1001\"}', NULL, '2026-11-30 13:12:33', '2026-11-30 15:12:33'),
('9de10d79-2455-420d-919d-7fb465679b03', 'App\\Notifications\\OrderStatusUpdatedNotification', 'App\\Models\\User', 3, '{\"type\":\"promo\",\"title\":\"New GPU Drop Alert\",\"body\":\"ASUS ROG Strix RTX 4080 Super now available in flash clearance.\",\"icon\":\"bolt\",\"action_url\":\"\\/catalog\"}', '2026-11-30 14:42:33', '2026-11-30 10:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_number` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `address_id` bigint UNSIGNED NOT NULL,
  `status` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending_payment',
  `payment_status` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'unpaid',
  `delivery_method` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'standard',
  `subtotal_piastres` bigint UNSIGNED NOT NULL,
  `tax_piastres` bigint UNSIGNED NOT NULL,
  `shipping_fee_piastres` bigint UNSIGNED NOT NULL DEFAULT '0',
  `discount_piastres` bigint UNSIGNED NOT NULL DEFAULT '0',
  `total_piastres` bigint UNSIGNED NOT NULL,
  `currency` char(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EGP',
  `idempotency_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `paid_at` timestamp NULL DEFAULT NULL,
  `packed_at` timestamp NULL DEFAULT NULL,
  `shipped_at` timestamp NULL DEFAULT NULL,
  `delivered_at` timestamp NULL DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `uuid`, `order_number`, `user_id`, `address_id`, `status`, `payment_status`, `delivery_method`, `subtotal_piastres`, `tax_piastres`, `shipping_fee_piastres`, `discount_piastres`, `total_piastres`, `currency`, `idempotency_key`, `notes`, `paid_at`, `packed_at`, `shipped_at`, `delivered_at`, `cancelled_at`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'a2cac167-bf43-4ae1-86de-74dc7fb9648f', 'CVX-20261130-1001', 3, 1, 'confirmed', 'paid', 'express', 7099800, 993972, 0, 0, 8093772, 'EGP', NULL, 'Please call recipient upon arrival at Gate 4.', NULL, NULL, NULL, NULL, NULL, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` bigint UNSIGNED NOT NULL,
  `order_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `variant_id` bigint UNSIGNED DEFAULT NULL,
  `snapshot_product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `snapshot_sku` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `snapshot_image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `unit_price_piastres` bigint UNSIGNED NOT NULL,
  `tax_rate_percent` decimal(5,2) NOT NULL DEFAULT '14.00',
  `quantity` int UNSIGNED NOT NULL DEFAULT '1',
  `total_piastres` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `variant_id`, `snapshot_product_name`, `snapshot_sku`, `snapshot_image_url`, `unit_price_piastres`, `tax_rate_percent`, `quantity`, `total_piastres`, `created_at`, `updated_at`) VALUES
(1, 1, 2, NULL, 'AMD Ryzen 7 7800X3D Gaming Processor', 'CPU-AMD-7800X3D', 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=800&q=80', 2099900, 14.00, 1, 2099900, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(2, 1, 1, NULL, 'ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC', 'GPU-ASUS-4080S-16G', 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80', 4999900, 14.00, 1, 4999900, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `order_status_history`
--

CREATE TABLE `order_status_history` (
  `id` bigint UNSIGNED NOT NULL,
  `order_id` bigint UNSIGNED NOT NULL,
  `previous_status` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `new_status` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `changed_by_user_id` bigint UNSIGNED DEFAULT NULL,
  `note` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `order_status_history`
--

INSERT INTO `order_status_history` (`id`, `order_id`, `previous_status`, `new_status`, `changed_by_user_id`, `note`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 'pending', NULL, 'Order initiated by customer.', '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(2, 1, 'pending', 'confirmed', NULL, 'Payment verified via Paymob card capture.', '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `otps`
--

CREATE TABLE `otps` (
  `id` bigint UNSIGNED NOT NULL,
  `identifier` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `code_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `purpose` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'verification',
  `expires_at` timestamp NOT NULL,
  `used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_id` bigint UNSIGNED NOT NULL,
  `gateway` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `transaction_id` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_method` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount_piastres` bigint UNSIGNED NOT NULL,
  `currency` char(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EGP',
  `status` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'initiated',
  `raw_payload` json DEFAULT NULL,
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `uuid`, `order_id`, `gateway`, `transaction_id`, `payment_method`, `amount_piastres`, `currency`, `status`, `raw_payload`, `error_message`, `created_at`, `updated_at`) VALUES
(1, 'ee43663d-f5e8-4ac9-833b-5064c6e7322e', 1, 'paymob', 'PMOB_TXN_9981245', 'card', 8093772, 'EGP', 'completed', '{\"brand\": \"Visa\", \"card_last4\": \"4242\"}', NULL, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE `permissions` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint UNSIGNED NOT NULL,
  `name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint UNSIGNED NOT NULL,
  `brand_id` bigint UNSIGNED NOT NULL,
  `slug` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `sku` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `barcode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name_en` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ar` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description_en` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `description_ar` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `base_price_piastres` bigint UNSIGNED NOT NULL,
  `sale_price_piastres` bigint UNSIGNED DEFAULT NULL,
  `cost_price_piastres` bigint UNSIGNED DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `is_cave_original` tinyint(1) NOT NULL DEFAULT '0',
  `warranty_months` int UNSIGNED NOT NULL DEFAULT '12',
  `returnable` tinyint(1) NOT NULL DEFAULT '1',
  `view_count` bigint UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `uuid`, `category_id`, `brand_id`, `slug`, `sku`, `barcode`, `name_en`, `name_ar`, `description_en`, `description_ar`, `base_price_piastres`, `sale_price_piastres`, `cost_price_piastres`, `is_active`, `is_featured`, `is_cave_original`, `warranty_months`, `returnable`, `view_count`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, '9e838a9e-8dd3-441d-a42a-13a4afab18f0', 3, 1, 'asus-rog-strix-geforce-rtx-4080-super-16gb', 'GPU-ASUS-4080S-16G', '471138743128', 'ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC', 'كارت شاشة أسوس روج ستريكس آر تي إكس 4080 سوبر 16 جيجا', 'Extreme cooling, axial-tech triple fans, dual BIOS, and Ada Lovelace architecture.', 'معمارية آدا لوفليس المتطورة مع نظام تبريد محوري ثلاثي فائق الهدوء وبايوس مزدوج.', 5600000, 4999900, NULL, 1, 1, 0, 12, 1, 0, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(2, 'c7d08e2a-dd79-4448-ae04-75a72aa20bb6', 2, 2, 'amd-ryzen-7-7800x3d-processor', 'CPU-AMD-7800X3D', '730143314930', 'AMD Ryzen 7 7800X3D Gaming Processor', 'معالج أيه إم دي رايزن 7 7800X3D للألعاب', '8 Cores, 16 Threads with AMD 3D V-Cache Technology, AM5 Socket.', 'معالج الألعاب الأقوى بتقنية 3D V-Cache، 8 أنوية و16 مسار لسوكيت AM5.', 2250000, 2099900, NULL, 1, 1, 0, 12, 1, 0, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(3, '21b76983-382b-4c7d-b3d0-65afcd025329', 6, 4, 'cave-x-sentinel-v2-mid-tower-chassis', 'CASE-CVX-SENTINEL', '622123456789', 'Cave X Sentinel V2 Cyber-Chassis Mid-Tower', 'كيسة حاسوب كيف إكس سنتينل V2 سايبر ميد تاور', 'Ultra-airflow front mesh with integrated ARGB matrix, supports up to 420mm GPUs.', 'واجهة شبكية فائقة التهوية مع شاشة ماتريكس ودعم كامل لكروت الشاشة حتى 420 مم.', 520000, 460000, NULL, 1, 1, 1, 12, 1, 0, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(4, '0c27cfad-4ac4-486f-a8b4-15e38dc61d07', 4, 1, 'asus-rog-strix-b650e-e-gaming-wifi', 'MB-ASUS-B650E-E', '471108191234', 'ASUS ROG Strix B650E-E Gaming WiFi', 'لوحة أم أسوس روج ستريكس B650E-E واي فاي', 'PCIe 5.0, 16+2 power stages, DDR5 memory support, dual PCIe 5.0 M.2 slots.', 'دعم معمارية PCIe 5.0 ومراحل طاقة 16+2 وذواكر DDR5 ومنفذي M.2 فائقي السرعة.', 1550000, 1420000, NULL, 1, 1, 0, 12, 1, 0, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(5, '9b568715-289d-4605-b082-185773f38c4c', 4, 6, 'msi-mag-z790-tomahawk-wifi', 'MB-MSI-Z790-TOMAHAWK', '471907299123', 'MSI MAG Z790 Tomahawk WiFi', 'لوحة أم إم إس آي ماج Z790 توماهوك واي فاي', 'Intel Z790 Chipset, LGA1700 Socket, DDR5 support, Lightning Gen 5 PCIe.', 'شريحة إنتل Z790، سوكيت LGA1700، دعم ذواكر DDR5 وفتحة PCIe الجيل الخامس.', 1480000, 1350000, NULL, 1, 0, 0, 12, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL),
(6, '47d25c9c-6ba6-41c3-8645-7dfd459fa4b6', 5, 3, 'corsair-vengeance-rgb-32gb-ddr5-6000', 'RAM-CORSAIR-DDR5-32G', '840006691234', 'Corsair Vengeance RGB 32GB (2x16GB) DDR5-6000 CL30', 'رامات كورسير فينجينس آر جي بي 32 جيجا DDR5-6000', 'Optimized for AMD EXPO and Intel XMP with panoramic RGB light bar.', 'متوافقة مع AMD EXPO وIntel XMP مع إضاءة بانورامية ساحرة.', 620000, 580000, NULL, 1, 0, 0, 12, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL),
(7, '6795346f-4235-4eee-9a4a-710f4f685daa', 8, 7, 'samsung-990-pro-2tb-pcie-4-nvme-ssd', 'SSD-SAMSUNG-990PRO-2TB', '887276701234', 'Samsung 990 PRO 2TB PCIe 4.0 NVMe M.2 SSD', 'سامسونج 990 برو 2 تيرا بايت M.2 NVMe الجيل الرابع', 'Sequential read speeds up to 7,450 MB/s with smart thermal control.', 'سرعة قراءة تصل إلى 7450 ميجابايت/ثانية مع نظام تحكم حراري ذكي.', 1050000, 980000, NULL, 1, 0, 0, 12, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL),
(8, '5a1b32e7-660b-42a1-b0a6-b93df37c92ac', 9, 3, 'corsair-rm850x-850w-gold-fully-modular-psu', 'PSU-CORSAIR-RM850X', '840006631234', 'Corsair RM850x 850W 80+ Gold Fully Modular PSU', 'مزود طاقة كورسير RM850x قدرة 850 واط ذهبي بالكامل', 'Zero RPM fan mode, 100% Japanese 105C capacitors, 80 PLUS Gold efficiency.', 'مكثفات يابانية 100%، كفاءة طاقة 80 PLUS Gold وهدوء مطلق في الأحمال المنخفضة.', 820000, 760000, NULL, 1, 0, 0, 12, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL),
(9, '61c64aec-1d83-40dd-9e44-d836670e0e93', 10, 8, 'nzxt-kraken-elite-360-rgb-liquid-cooler', 'CLR-NZXT-KRAKEN-360', '815671011234', 'NZXT Kraken Elite 360 RGB AIO Liquid Cooler', 'مبرد مائي إن زد إكس تي كراكن إيليت 360 آر جي بي', '2.36 inch wide-angle LCD display with 60Hz refresh, high-performance Asetek pump.', 'شاشة LCD عريضة لعرض درجات الحرارة وصور GIF ومضخة أستيك فائقة الأداء.', 1350000, 1250000, NULL, 1, 0, 0, 12, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL),
(10, '72d5e58b-aa64-4942-b29e-9631a23d1050', 3, 6, 'msi-geforce-rtx-4070-ti-super-16g-gaming-x-slim', 'GPU-MSI-4070TIS-16G', '471907299555', 'MSI GeForce RTX 4070 Ti SUPER 16G Gaming X Slim', 'كارت شاشة إم إس آي آر تي إكس 4070 تي آي سوبر 16 جيجا', 'Tri Frozr 3 thermal design with TORX Fan 5.0 and copper baseplate.', 'تبريد تراي فروزر 3 المتطور بتصميم نحيف يناسب مختلف الصناديق.', 4800000, 4500000, NULL, 1, 0, 0, 12, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `product_attributes`
--

CREATE TABLE `product_attributes` (
  `id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `attribute_key` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `attribute_value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `attribute_unit` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_filterable` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `product_attributes`
--

INSERT INTO `product_attributes` (`id`, `product_id`, `attribute_key`, `attribute_value`, `attribute_unit`, `is_filterable`, `created_at`, `updated_at`) VALUES
(1, 1, 'chipset', 'RTX 4080 SUPER', NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(2, 1, 'vram_gb', '16', 'GB', 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(3, 1, 'length_mm', '357', 'mm', 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(4, 2, 'socket', 'AM5', NULL, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(5, 2, 'tdp_watts', '120', 'W', 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(6, 3, 'max_gpu_length_mm', '420', 'mm', 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(7, 4, 'socket', 'AM5', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(8, 4, 'ram_type', 'DDR5', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(9, 4, 'form_factor', 'ATX', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(10, 5, 'socket', 'LGA1700', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(11, 5, 'ram_type', 'DDR5', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(12, 5, 'form_factor', 'ATX', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(13, 6, 'ram_type', 'DDR5', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(14, 6, 'capacity_gb', '32', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(15, 6, 'speed_mhz', '6000', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(16, 7, 'form_factor', 'M.2 2280', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(17, 7, 'interface', 'PCIe 4.0 x4', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(18, 8, 'wattage', '850', 'W', 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(19, 8, 'efficiency_rating', '80+ Gold', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(20, 9, 'supported_sockets', 'AM5, AM4, LGA1700, LGA1200', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(21, 9, 'radiator_size_mm', '360', 'mm', 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(22, 10, 'chipset', 'RTX 4070 Ti SUPER', NULL, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(23, 10, 'vram_gb', '16', 'GB', 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(24, 10, 'length_mm', '305', 'mm', 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(25, 10, 'tdp_watts', '285', 'W', 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `product_images`
--

CREATE TABLE `product_images` (
  `id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `variant_id` bigint UNSIGNED DEFAULT NULL,
  `image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `thumbnail_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alt_text` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `product_images`
--

INSERT INTO `product_images` (`id`, `product_id`, `variant_id`, `image_url`, `thumbnail_url`, `alt_text`, `is_primary`, `sort_order`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(2, 2, NULL, 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(3, 3, NULL, 'https://images.unsplash.com/photo-1587202372616-b43abea06c2a?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 1, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(4, 4, NULL, 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(5, 5, NULL, 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(6, 6, NULL, 'https://images.unsplash.com/photo-1562976540-1502c2145186?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(7, 7, NULL, 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(8, 8, NULL, 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(9, 9, NULL, 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(10, 10, NULL, 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80', NULL, NULL, 1, 0, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `product_variants`
--

CREATE TABLE `product_variants` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `sku` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `barcode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name_en` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ar` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `additional_price_piastres` bigint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'customer', 'web', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(2, 'customer', 'api', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(3, 'admin', 'web', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(4, 'admin', 'api', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(5, 'staff', 'web', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(6, 'staff', 'api', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(7, 'content_manager', 'web', '2026-11-30 15:12:32', '2026-11-30 15:12:32'),
(8, 'content_manager', 'api', '2026-11-30 15:12:32', '2026-11-30 15:12:32');

-- --------------------------------------------------------

--
-- Table structure for table `role_has_permissions`
--

CREATE TABLE `role_has_permissions` (
  `permission_id` bigint UNSIGNED NOT NULL,
  `role_id` bigint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `saved_builds`
--

CREATE TABLE `saved_builds` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `share_code` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Custom Gaming Rig',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `total_price_piastres` bigint UNSIGNED NOT NULL DEFAULT '0',
  `total_tdp_watts` int UNSIGNED NOT NULL DEFAULT '0',
  `recommended_psu_watts` int UNSIGNED NOT NULL DEFAULT '0',
  `is_compatible` tinyint(1) NOT NULL DEFAULT '1',
  `compatibility_notes` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `saved_builds`
--

INSERT INTO `saved_builds` (`id`, `uuid`, `user_id`, `share_code`, `title`, `description`, `total_price_piastres`, `total_tdp_watts`, `recommended_psu_watts`, `is_compatible`, `compatibility_notes`, `created_at`, `updated_at`) VALUES
(1, 'd774e4b3-5184-4232-9766-8f54b7cf5cf3', 3, 'CVX-RIG-ALPHA1', 'God Tier 4K Cyber Battlestation', 'Ryzen 7 7800X3D + RTX 4080 Super with Corsair 850W Gold headroom.', 14359800, 510, 750, 1, '[{\"key\": \"socket\", \"title\": \"Socket Match: AM5\", \"status\": \"pass\", \"description\": \"Ryzen 7 7800X3D pinout natively supported by ROG B650E-E.\"}, {\"key\": \"ram\", \"title\": \"Memory Generation: DDR5\", \"status\": \"pass\", \"description\": \"Corsair DDR5 matches B650E DDR5 DIMM architecture.\"}, {\"key\": \"gpu_clearance\", \"title\": \"GPU Clearance & Space Verified\", \"status\": \"pass\", \"description\": \"357mm card length fits within 420mm chassis clearance.\"}, {\"key\": \"power\", \"title\": \"Power Supply Reserve Cleared\", \"status\": \"pass\", \"description\": \"850W Gold PSU leaves healthy +340W headroom above 510W TDP.\"}]', '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `saved_build_items`
--

CREATE TABLE `saved_build_items` (
  `id` bigint UNSIGNED NOT NULL,
  `saved_build_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `slot_key` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` int UNSIGNED NOT NULL DEFAULT '1',
  `unit_price_piastres` bigint UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `saved_build_items`
--

INSERT INTO `saved_build_items` (`id`, `saved_build_id`, `product_id`, `slot_key`, `quantity`, `unit_price_piastres`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 'cpu', 1, 2099900, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(2, 1, 4, 'motherboard', 1, 1420000, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(3, 1, 6, 'ram', 1, 580000, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(4, 1, 1, 'gpu', 1, 4999900, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(5, 1, 3, 'case', 1, 460000, '2026-11-30 15:12:33', '2026-11-30 15:12:33'),
(6, 1, 8, 'psu', 1, 760000, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `phone_verified_at` timestamp NULL DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `phone`, `status`, `phone_verified_at`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Cave X Super Admin', 'admin@cavex.store', '+201000000001', 'active', '2026-11-30 15:12:32', '2026-11-30 15:12:32', '$2y$12$Sba7CJGtRrRMdArBBtveCeOrB7dvkoy.o7r.67kXtJfW3CLs9472m', NULL, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(2, 'Ahmed Cave Staff', 'staff@cavex.store', '+201000000002', 'active', '2026-11-30 15:12:32', '2026-11-30 15:12:32', '$2y$12$NfRvLVgkeLHDm9DobaY8wuXYD87NduQCTHiyNKx6nfFS19Ii3Ysc.', NULL, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL),
(3, 'Omar Hassan Customer', 'customer@cavex.store', '+201012345678', 'active', '2026-11-30 15:12:32', '2026-11-30 15:12:32', '$2y$12$fpYDf.M38ln.eJm1Hmye5.7MQzqTpzqocEvvFrqyzkiZUDOWmG7UG', NULL, '2026-11-30 15:12:32', '2026-11-30 15:12:32', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `wishlists`
--

CREATE TABLE `wishlists` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `product_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wishlists`
--

INSERT INTO `wishlists` (`id`, `user_id`, `product_id`, `created_at`, `updated_at`) VALUES
(1, 3, 1, '2026-11-30 15:12:33', '2026-11-30 15:12:33');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `addresses`
--
ALTER TABLE `addresses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `addresses_uuid_unique` (`uuid`),
  ADD KEY `addresses_user_id_index` (`user_id`),
  ADD KEY `addresses_user_id_is_default_index` (`user_id`,`is_default`);

--
-- Indexes for table `brands`
--
ALTER TABLE `brands`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `brands_uuid_unique` (`uuid`),
  ADD UNIQUE KEY `brands_slug_unique` (`slug`),
  ADD KEY `brands_is_active_name_index` (`is_active`,`name`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `carts`
--
ALTER TABLE `carts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `carts_uuid_unique` (`uuid`),
  ADD KEY `carts_user_id_index` (`user_id`),
  ADD KEY `carts_guest_id_index` (`guest_id`);

--
-- Indexes for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `cart_items_unique_item` (`cart_id`,`product_id`,`variant_id`),
  ADD KEY `cart_items_product_id_foreign` (`product_id`),
  ADD KEY `cart_items_variant_id_foreign` (`variant_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `categories_uuid_unique` (`uuid`),
  ADD UNIQUE KEY `categories_slug_unique` (`slug`),
  ADD KEY `categories_parent_id_foreign` (`parent_id`),
  ADD KEY `categories_is_active_sort_order_index` (`is_active`,`sort_order`);

--
-- Indexes for table `compare_items`
--
ALTER TABLE `compare_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `compare_items_product_id_foreign` (`product_id`),
  ADD KEY `compare_items_user_id_product_id_index` (`user_id`,`product_id`),
  ADD KEY `compare_items_guest_id_product_id_index` (`guest_id`,`product_id`),
  ADD KEY `compare_items_guest_id_index` (`guest_id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  ADD KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`);

--
-- Indexes for table `inventories`
--
ALTER TABLE `inventories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `inventories_product_id_variant_id_unique` (`product_id`,`variant_id`),
  ADD KEY `inventories_variant_id_foreign` (`variant_id`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  ADD KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  ADD KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `orders_uuid_unique` (`uuid`),
  ADD UNIQUE KEY `orders_order_number_unique` (`order_number`),
  ADD UNIQUE KEY `orders_idempotency_key_unique` (`idempotency_key`),
  ADD KEY `orders_address_id_foreign` (`address_id`),
  ADD KEY `orders_user_id_status_index` (`user_id`,`status`),
  ADD KEY `orders_created_at_index` (`created_at`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_items_product_id_foreign` (`product_id`),
  ADD KEY `order_items_variant_id_foreign` (`variant_id`),
  ADD KEY `order_items_order_id_index` (`order_id`);

--
-- Indexes for table `order_status_history`
--
ALTER TABLE `order_status_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_status_history_changed_by_user_id_foreign` (`changed_by_user_id`),
  ADD KEY `order_status_history_order_id_index` (`order_id`);

--
-- Indexes for table `otps`
--
ALTER TABLE `otps`
  ADD PRIMARY KEY (`id`),
  ADD KEY `otps_identifier_purpose_expires_at_index` (`identifier`,`purpose`,`expires_at`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `payments_uuid_unique` (`uuid`),
  ADD KEY `payments_order_id_index` (`order_id`),
  ADD KEY `payments_transaction_id_index` (`transaction_id`);

--
-- Indexes for table `permissions`
--
ALTER TABLE `permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `products_uuid_unique` (`uuid`),
  ADD UNIQUE KEY `products_slug_unique` (`slug`),
  ADD UNIQUE KEY `products_sku_unique` (`sku`),
  ADD KEY `products_cat_active_price_idx` (`category_id`,`is_active`,`base_price_piastres`),
  ADD KEY `products_brand_id_is_active_index` (`brand_id`,`is_active`),
  ADD KEY `products_is_featured_is_active_index` (`is_featured`,`is_active`),
  ADD KEY `products_is_cave_original_is_active_index` (`is_cave_original`,`is_active`),
  ADD KEY `products_barcode_index` (`barcode`);
ALTER TABLE `products` ADD FULLTEXT KEY `ft_products_search` (`name_en`,`name_ar`,`sku`);

--
-- Indexes for table `product_attributes`
--
ALTER TABLE `product_attributes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_attributes_product_id_attribute_key_index` (`product_id`,`attribute_key`),
  ADD KEY `attr_key_val_filterable_idx` (`attribute_key`,`attribute_value`,`is_filterable`);

--
-- Indexes for table `product_images`
--
ALTER TABLE `product_images`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_images_variant_id_foreign` (`variant_id`),
  ADD KEY `product_images_product_id_is_primary_sort_order_index` (`product_id`,`is_primary`,`sort_order`);

--
-- Indexes for table `product_variants`
--
ALTER TABLE `product_variants`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `product_variants_uuid_unique` (`uuid`),
  ADD UNIQUE KEY `product_variants_sku_unique` (`sku`),
  ADD KEY `product_variants_product_id_foreign` (`product_id`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`role_id`),
  ADD KEY `role_has_permissions_role_id_foreign` (`role_id`);

--
-- Indexes for table `saved_builds`
--
ALTER TABLE `saved_builds`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `saved_builds_uuid_unique` (`uuid`),
  ADD UNIQUE KEY `saved_builds_share_code_unique` (`share_code`),
  ADD KEY `saved_builds_user_id_created_at_index` (`user_id`,`created_at`);

--
-- Indexes for table `saved_build_items`
--
ALTER TABLE `saved_build_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `saved_build_items_product_id_foreign` (`product_id`),
  ADD KEY `saved_build_items_saved_build_id_slot_key_index` (`saved_build_id`,`slot_key`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD UNIQUE KEY `users_phone_unique` (`phone`);

--
-- Indexes for table `wishlists`
--
ALTER TABLE `wishlists`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `wishlists_user_id_product_id_unique` (`user_id`,`product_id`),
  ADD KEY `wishlists_product_id_foreign` (`product_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `addresses`
--
ALTER TABLE `addresses`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `brands`
--
ALTER TABLE `brands`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `carts`
--
ALTER TABLE `carts`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `compare_items`
--
ALTER TABLE `compare_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `inventories`
--
ALTER TABLE `inventories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `order_status_history`
--
ALTER TABLE `order_status_history`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `otps`
--
ALTER TABLE `otps`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `permissions`
--
ALTER TABLE `permissions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `product_attributes`
--
ALTER TABLE `product_attributes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `product_images`
--
ALTER TABLE `product_images`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `product_variants`
--
ALTER TABLE `product_variants`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `saved_builds`
--
ALTER TABLE `saved_builds`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `saved_build_items`
--
ALTER TABLE `saved_build_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `wishlists`
--
ALTER TABLE `wishlists`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `addresses`
--
ALTER TABLE `addresses`
  ADD CONSTRAINT `addresses_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `carts`
--
ALTER TABLE `carts`
  ADD CONSTRAINT `carts_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `cart_items_cart_id_foreign` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cart_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cart_items_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `categories_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `compare_items`
--
ALTER TABLE `compare_items`
  ADD CONSTRAINT `compare_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `compare_items_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `inventories`
--
ALTER TABLE `inventories`
  ADD CONSTRAINT `inventories_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `inventories_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_address_id_foreign` FOREIGN KEY (`address_id`) REFERENCES `addresses` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `orders_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `order_items_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE RESTRICT;

--
-- Constraints for table `order_status_history`
--
ALTER TABLE `order_status_history`
  ADD CONSTRAINT `order_status_history_changed_by_user_id_foreign` FOREIGN KEY (`changed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `order_status_history_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_brand_id_foreign` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `products_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT;

--
-- Constraints for table `product_attributes`
--
ALTER TABLE `product_attributes`
  ADD CONSTRAINT `product_attributes_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `product_images`
--
ALTER TABLE `product_images`
  ADD CONSTRAINT `product_images_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `product_images_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `product_variants`
--
ALTER TABLE `product_variants`
  ADD CONSTRAINT `product_variants_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `saved_builds`
--
ALTER TABLE `saved_builds`
  ADD CONSTRAINT `saved_builds_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `saved_build_items`
--
ALTER TABLE `saved_build_items`
  ADD CONSTRAINT `saved_build_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `saved_build_items_saved_build_id_foreign` FOREIGN KEY (`saved_build_id`) REFERENCES `saved_builds` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `wishlists`
--
ALTER TABLE `wishlists`
  ADD CONSTRAINT `wishlists_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `wishlists_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
