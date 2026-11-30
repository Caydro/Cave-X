-- MySQL dump 10.13  Distrib 8.4.3, for Win64 (x86_64)
--
-- Host: localhost    Database: cavex_db
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `cavex_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `cavex_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `cavex_db`;

--
-- Table structure for table `addresses`
--

DROP TABLE IF EXISTS `addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `addresses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `recipient_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(25) COLLATE utf8mb4_unicode_ci NOT NULL,
  `street_address` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `building_no` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `floor_no` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `apartment_no` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_governorate` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postal_code` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `addresses_uuid_unique` (`uuid`),
  KEY `addresses_user_id_index` (`user_id`),
  KEY `addresses_user_id_is_default_index` (`user_id`,`is_default`),
  CONSTRAINT `addresses_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `addresses`
--

LOCK TABLES `addresses` WRITE;
/*!40000 ALTER TABLE `addresses` DISABLE KEYS */;
INSERT INTO `addresses` VALUES (1,'77688b91-77a0-44b4-a4a7-d7827cb0987f',3,'Omar Hassan','+201012345678','90th North Street, Building 14B','14B','3','302','New Cairo','Cairo','11835',1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(2,'bc2a5093-8618-43ee-9462-54a274d39144',3,'Omar Hassan (Work)','+201012345678','Smart Village, Building B12','B12','1','10','6th of October / Sheikh Zayed','Giza','12577',0,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `brands`
--

DROP TABLE IF EXISTS `brands`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `brands` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `logo_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `website` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `brands_uuid_unique` (`uuid`),
  UNIQUE KEY `brands_slug_unique` (`slug`),
  KEY `brands_is_active_name_index` (`is_active`,`name`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `brands`
--

LOCK TABLES `brands` WRITE;
/*!40000 ALTER TABLE `brands` DISABLE KEYS */;
INSERT INTO `brands` VALUES (1,'79a73f55-4c83-4577-a491-b20fc6220c37','asus','ASUS ROG',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(2,'6c34e996-f581-4cc5-9cbf-c00c19ec6d15','amd','AMD',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(3,'d71a201b-2930-4c1d-8657-fc06e3b75601','corsair','Corsair',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(4,'7749960f-b6db-4ef8-a57c-969625980254','cave-x-originals','Cave X Originals',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(5,'b03c337e-85ad-4a6b-bb4c-4ffabffd79e3','intel','Intel',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(6,'9b50a7fe-f6a3-4b20-bb8c-8b4172d4bb8f','msi','MSI',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(7,'aacf064f-1c7b-4ece-90ee-bf5536bd4c12','samsung','Samsung',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(8,'8630dbe6-70f3-4d7f-8085-4234550d17f0','nzxt','NZXT',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(9,'b85feae8-dae7-4962-b435-71cc6509a045','deepcool','DeepCool',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(10,'15d47ebc-4bd9-468d-b7e0-ac2579038750','lian-li','Lian Li',NULL,NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL);
/*!40000 ALTER TABLE `brands` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cart_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `variant_id` bigint unsigned DEFAULT NULL,
  `quantity` int unsigned NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cart_items_unique_item` (`cart_id`,`product_id`,`variant_id`),
  KEY `cart_items_product_id_foreign` (`product_id`),
  KEY `cart_items_variant_id_foreign` (`variant_id`),
  CONSTRAINT `cart_items_cart_id_foreign` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_items_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
INSERT INTO `cart_items` VALUES (1,1,2,NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `carts`
--

DROP TABLE IF EXISTS `carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `guest_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `carts_uuid_unique` (`uuid`),
  KEY `carts_user_id_index` (`user_id`),
  KEY `carts_guest_id_index` (`guest_id`),
  CONSTRAINT `carts_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carts`
--

LOCK TABLES `carts` WRITE;
/*!40000 ALTER TABLE `carts` DISABLE KEYS */;
INSERT INTO `carts` VALUES (1,'2e6c101d-fbd1-4f40-b13b-6aeb036edf9e',3,NULL,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `carts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `parent_id` bigint unsigned DEFAULT NULL,
  `slug` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_en` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ar` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description_en` text COLLATE utf8mb4_unicode_ci,
  `description_ar` text COLLATE utf8mb4_unicode_ci,
  `icon_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banner_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `categories_uuid_unique` (`uuid`),
  UNIQUE KEY `categories_slug_unique` (`slug`),
  KEY `categories_parent_id_foreign` (`parent_id`),
  KEY `categories_is_active_sort_order_index` (`is_active`,`sort_order`),
  CONSTRAINT `categories_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'eecb06cb-3c24-480e-923e-d44140a6f9f1',NULL,'pc-components','PC Components','قطع الحواسيب',NULL,NULL,NULL,NULL,1,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(2,'5963d1e9-f134-454d-b42d-55b4c7859085',1,'processors-cpu','Processors (CPU)','المعالجات المركزية',NULL,NULL,NULL,NULL,1,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(3,'964c490a-6585-48c3-94c9-a06cb2f9ff66',1,'graphics-cards-gpu','Graphics Cards (GPU)','كروت الشاشة',NULL,NULL,NULL,NULL,2,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(4,'1ba1bf2e-3905-4d95-aada-283da3dac1f4',1,'motherboards','Motherboards','اللوحات الأم',NULL,NULL,NULL,NULL,3,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(5,'3feb7558-2540-47ae-86fc-c93e34a9c77e',1,'memory-ram','Memory (RAM)','ذاكرة الرام',NULL,NULL,NULL,NULL,4,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(6,'7b093d13-a02e-4709-a4f9-d0107f17c195',1,'cases','PC Cases','صناديق الحواسيب',NULL,NULL,NULL,NULL,5,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(7,'5ff55c5f-c15a-4d1e-9fc0-d43358433582',NULL,'cave-x-gear','Cave X Originals Gear','منتجات كيف إكس الأصلية',NULL,NULL,NULL,NULL,6,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(8,'583e5e02-d29f-456b-82ff-bb13764e0146',1,'storage','Storage (SSD & HDD)','وحدات التخزين',NULL,NULL,NULL,NULL,6,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(9,'27b6df49-35da-4361-b97f-3f8c18205e16',1,'power-supply-units','Power Supply Units (PSU)','مزودات الطاقة',NULL,NULL,NULL,NULL,7,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(10,'8a21f7ef-6517-4402-9adb-b3737038f771',1,'cpu-coolers','CPU Coolers','مبردات المعالج',NULL,NULL,NULL,NULL,8,1,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL);
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `compare_items`
--

DROP TABLE IF EXISTS `compare_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `compare_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned DEFAULT NULL,
  `guest_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `product_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `compare_items_product_id_foreign` (`product_id`),
  KEY `compare_items_user_id_product_id_index` (`user_id`,`product_id`),
  KEY `compare_items_guest_id_product_id_index` (`guest_id`,`product_id`),
  KEY `compare_items_guest_id_index` (`guest_id`),
  CONSTRAINT `compare_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `compare_items_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `compare_items`
--

LOCK TABLES `compare_items` WRITE;
/*!40000 ALTER TABLE `compare_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `compare_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventories`
--

DROP TABLE IF EXISTS `inventories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `variant_id` bigint unsigned DEFAULT NULL,
  `quantity_on_hand` int NOT NULL DEFAULT '0',
  `quantity_reserved` int NOT NULL DEFAULT '0',
  `safety_stock_threshold` int NOT NULL DEFAULT '5',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `inventories_product_id_variant_id_unique` (`product_id`,`variant_id`),
  KEY `inventories_variant_id_foreign` (`variant_id`),
  CONSTRAINT `inventories_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `inventories_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventories`
--

LOCK TABLES `inventories` WRITE;
/*!40000 ALTER TABLE `inventories` DISABLE KEYS */;
INSERT INTO `inventories` VALUES (1,1,NULL,15,1,3,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(2,2,NULL,40,0,5,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(3,3,NULL,25,0,4,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(4,4,NULL,20,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(5,5,NULL,18,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(6,6,NULL,35,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(7,7,NULL,45,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(8,8,NULL,30,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(9,9,NULL,22,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(10,10,NULL,12,0,5,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `inventories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job_batches`
--

LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'0001_01_01_000000_create_users_table',1),(2,'0001_01_01_000001_create_cache_table',1),(3,'0001_01_01_000002_create_jobs_table',1),(4,'2026_11_30_150909_create_personal_access_tokens_table',1),(5,'2026_11_30_150940_create_permission_tables',1),(6,'2026_11_30_150952_add_phone_and_status_to_users_table',1),(7,'2026_11_30_152612_create_otps_table',1),(8,'2026_11_30_153615_create_categories_table',1),(9,'2026_11_30_153616_create_brands_table',1),(10,'2026_11_30_153617_create_products_table',1),(11,'2026_11_30_153618_create_product_variants_table',1),(12,'2026_11_30_153619_create_product_attributes_table',1),(13,'2026_11_30_153620_create_product_images_table',1),(14,'2026_11_30_153621_create_inventories_table',1),(15,'2026_11_30_155250_create_carts_table',1),(16,'2026_11_30_155251_create_cart_items_table',1),(17,'2026_11_30_155252_create_wishlists_table',1),(18,'2026_11_30_155253_create_compare_items_table',1),(19,'2026_11_30_161500_create_addresses_table',1),(20,'2026_11_30_161501_create_orders_table',1),(21,'2026_11_30_161502_create_order_items_table',1),(22,'2026_11_30_161503_create_order_status_history_table',1),(23,'2026_11_30_161504_create_payments_table',1),(24,'2026_11_30_163420_create_notifications_table',1),(25,'2026_11_30_164757_create_pc_builder_tables',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `model_has_permissions`
--

DROP TABLE IF EXISTS `model_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_permissions` (
  `permission_id` bigint unsigned NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`),
  CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `model_has_permissions`
--

LOCK TABLES `model_has_permissions` WRITE;
/*!40000 ALTER TABLE `model_has_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `model_has_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `model_has_roles`
--

DROP TABLE IF EXISTS `model_has_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_roles` (
  `role_id` bigint unsigned NOT NULL,
  `model_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`),
  CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `model_has_roles`
--

LOCK TABLES `model_has_roles` WRITE;
/*!40000 ALTER TABLE `model_has_roles` DISABLE KEYS */;
INSERT INTO `model_has_roles` VALUES (3,'App\\Models\\User',1),(5,'App\\Models\\User',2),(1,'App\\Models\\User',3);
/*!40000 ALTER TABLE `model_has_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_id` bigint unsigned NOT NULL,
  `data` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES ('522ea178-58fc-4b2a-b221-117291d3a682','App\\Notifications\\OrderStatusUpdatedNotification','App\\Models\\User',3,'{\"type\":\"order_status\",\"title\":\"Rig Assembled & Testing\",\"body\":\"Your custom build CVX-20261130-1001 passed 100% thermal benchmarks.\",\"icon\":\"precision_manufacturing\",\"action_url\":\"\\/orders\\/CVX-20261130-1001\"}',NULL,'2026-11-30 14:12:33','2026-11-30 15:12:33'),('5c75e499-8d3b-4b64-b685-e6eb2ef4d866','App\\Notifications\\OrderStatusUpdatedNotification','App\\Models\\User',3,'{\"type\":\"order_status\",\"title\":\"Order Confirmed\",\"body\":\"Your order CVX-20261130-1001 is confirmed and awaiting technician testing.\",\"icon\":\"check_circle\",\"action_url\":\"\\/orders\\/CVX-20261130-1001\"}',NULL,'2026-11-30 13:12:33','2026-11-30 15:12:33'),('9de10d79-2455-420d-919d-7fb465679b03','App\\Notifications\\OrderStatusUpdatedNotification','App\\Models\\User',3,'{\"type\":\"promo\",\"title\":\"New GPU Drop Alert\",\"body\":\"ASUS ROG Strix RTX 4080 Super now available in flash clearance.\",\"icon\":\"bolt\",\"action_url\":\"\\/catalog\"}','2026-11-30 14:42:33','2026-11-30 10:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `variant_id` bigint unsigned DEFAULT NULL,
  `snapshot_product_name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `snapshot_sku` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `snapshot_image_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `unit_price_piastres` bigint unsigned NOT NULL,
  `tax_rate_percent` decimal(5,2) NOT NULL DEFAULT '14.00',
  `quantity` int unsigned NOT NULL DEFAULT '1',
  `total_piastres` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `order_items_product_id_foreign` (`product_id`),
  KEY `order_items_variant_id_foreign` (`variant_id`),
  KEY `order_items_order_id_index` (`order_id`),
  CONSTRAINT `order_items_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `order_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `order_items_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,2,NULL,'AMD Ryzen 7 7800X3D Gaming Processor','CPU-AMD-7800X3D','https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=800&q=80',2099900,14.00,1,2099900,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(2,1,1,NULL,'ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC','GPU-ASUS-4080S-16G','https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',4999900,14.00,1,4999900,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_status_history`
--

DROP TABLE IF EXISTS `order_status_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_status_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `previous_status` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `new_status` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `changed_by_user_id` bigint unsigned DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `order_status_history_changed_by_user_id_foreign` (`changed_by_user_id`),
  KEY `order_status_history_order_id_index` (`order_id`),
  CONSTRAINT `order_status_history_changed_by_user_id_foreign` FOREIGN KEY (`changed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `order_status_history_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_status_history`
--

LOCK TABLES `order_status_history` WRITE;
/*!40000 ALTER TABLE `order_status_history` DISABLE KEYS */;
INSERT INTO `order_status_history` VALUES (1,1,NULL,'pending',NULL,'Order initiated by customer.','2026-11-30 15:12:33','2026-11-30 15:12:33'),(2,1,'pending','confirmed',NULL,'Payment verified via Paymob card capture.','2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `order_status_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_number` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `address_id` bigint unsigned NOT NULL,
  `status` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending_payment',
  `payment_status` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'unpaid',
  `delivery_method` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'standard',
  `subtotal_piastres` bigint unsigned NOT NULL,
  `tax_piastres` bigint unsigned NOT NULL,
  `shipping_fee_piastres` bigint unsigned NOT NULL DEFAULT '0',
  `discount_piastres` bigint unsigned NOT NULL DEFAULT '0',
  `total_piastres` bigint unsigned NOT NULL,
  `currency` char(3) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EGP',
  `idempotency_key` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `paid_at` timestamp NULL DEFAULT NULL,
  `packed_at` timestamp NULL DEFAULT NULL,
  `shipped_at` timestamp NULL DEFAULT NULL,
  `delivered_at` timestamp NULL DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `orders_uuid_unique` (`uuid`),
  UNIQUE KEY `orders_order_number_unique` (`order_number`),
  UNIQUE KEY `orders_idempotency_key_unique` (`idempotency_key`),
  KEY `orders_address_id_foreign` (`address_id`),
  KEY `orders_user_id_status_index` (`user_id`,`status`),
  KEY `orders_created_at_index` (`created_at`),
  CONSTRAINT `orders_address_id_foreign` FOREIGN KEY (`address_id`) REFERENCES `addresses` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orders_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,'a2cac167-bf43-4ae1-86de-74dc7fb9648f','CVX-20261130-1001',3,1,'confirmed','paid','express',7099800,993972,0,0,8093772,'EGP',NULL,'Please call recipient upon arrival at Gate 4.',NULL,NULL,NULL,NULL,NULL,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL);
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `otps`
--

DROP TABLE IF EXISTS `otps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `otps` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `identifier` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `purpose` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'verification',
  `expires_at` timestamp NOT NULL,
  `used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `otps_identifier_purpose_expires_at_index` (`identifier`,`purpose`,`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `otps`
--

LOCK TABLES `otps` WRITE;
/*!40000 ALTER TABLE `otps` DISABLE KEYS */;
/*!40000 ALTER TABLE `otps` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_id` bigint unsigned NOT NULL,
  `gateway` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `transaction_id` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_method` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount_piastres` bigint unsigned NOT NULL,
  `currency` char(3) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EGP',
  `status` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'initiated',
  `raw_payload` json DEFAULT NULL,
  `error_message` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `payments_uuid_unique` (`uuid`),
  KEY `payments_order_id_index` (`order_id`),
  KEY `payments_transaction_id_index` (`transaction_id`),
  CONSTRAINT `payments_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES (1,'ee43663d-f5e8-4ac9-833b-5064c6e7322e',1,'paymob','PMOB_TXN_9981245','card',8093772,'EGP','completed','{\"brand\": \"Visa\", \"card_last4\": \"4242\"}',NULL,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_attributes`
--

DROP TABLE IF EXISTS `product_attributes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_attributes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `attribute_key` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attribute_value` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attribute_unit` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_filterable` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `product_attributes_product_id_attribute_key_index` (`product_id`,`attribute_key`),
  KEY `attr_key_val_filterable_idx` (`attribute_key`,`attribute_value`,`is_filterable`),
  CONSTRAINT `product_attributes_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_attributes`
--

LOCK TABLES `product_attributes` WRITE;
/*!40000 ALTER TABLE `product_attributes` DISABLE KEYS */;
INSERT INTO `product_attributes` VALUES (1,1,'chipset','RTX 4080 SUPER',NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(2,1,'vram_gb','16','GB',1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(3,1,'length_mm','357','mm',1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(4,2,'socket','AM5',NULL,1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(5,2,'tdp_watts','120','W',1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(6,3,'max_gpu_length_mm','420','mm',1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(7,4,'socket','AM5',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(8,4,'ram_type','DDR5',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(9,4,'form_factor','ATX',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(10,5,'socket','LGA1700',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(11,5,'ram_type','DDR5',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(12,5,'form_factor','ATX',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(13,6,'ram_type','DDR5',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(14,6,'capacity_gb','32',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(15,6,'speed_mhz','6000',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(16,7,'form_factor','M.2 2280',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(17,7,'interface','PCIe 4.0 x4',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(18,8,'wattage','850','W',1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(19,8,'efficiency_rating','80+ Gold',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(20,9,'supported_sockets','AM5, AM4, LGA1700, LGA1200',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(21,9,'radiator_size_mm','360','mm',1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(22,10,'chipset','RTX 4070 Ti SUPER',NULL,1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(23,10,'vram_gb','16','GB',1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(24,10,'length_mm','305','mm',1,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(25,10,'tdp_watts','285','W',1,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `product_attributes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_images` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `variant_id` bigint unsigned DEFAULT NULL,
  `image_url` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `thumbnail_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alt_text` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `product_images_variant_id_foreign` (`variant_id`),
  KEY `product_images_product_id_is_primary_sort_order_index` (`product_id`,`is_primary`,`sort_order`),
  CONSTRAINT `product_images_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `product_images_variant_id_foreign` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` VALUES (1,1,NULL,'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(2,2,NULL,'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(3,3,NULL,'https://images.unsplash.com/photo-1587202372616-b43abea06c2a?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,1,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(4,4,NULL,'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:32','2026-11-30 15:12:32'),(5,5,NULL,'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(6,6,NULL,'https://images.unsplash.com/photo-1562976540-1502c2145186?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(7,7,NULL,'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(8,8,NULL,'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(9,9,NULL,'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(10,10,NULL,'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80',NULL,NULL,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_variants`
--

DROP TABLE IF EXISTS `product_variants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_variants` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `sku` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `barcode` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name_en` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ar` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `additional_price_piastres` bigint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `product_variants_uuid_unique` (`uuid`),
  UNIQUE KEY `product_variants_sku_unique` (`sku`),
  KEY `product_variants_product_id_foreign` (`product_id`),
  CONSTRAINT `product_variants_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_variants`
--

LOCK TABLES `product_variants` WRITE;
/*!40000 ALTER TABLE `product_variants` DISABLE KEYS */;
/*!40000 ALTER TABLE `product_variants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint unsigned NOT NULL,
  `brand_id` bigint unsigned NOT NULL,
  `slug` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sku` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `barcode` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name_en` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_ar` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description_en` longtext COLLATE utf8mb4_unicode_ci,
  `description_ar` longtext COLLATE utf8mb4_unicode_ci,
  `base_price_piastres` bigint unsigned NOT NULL,
  `sale_price_piastres` bigint unsigned DEFAULT NULL,
  `cost_price_piastres` bigint unsigned DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `is_cave_original` tinyint(1) NOT NULL DEFAULT '0',
  `warranty_months` int unsigned NOT NULL DEFAULT '12',
  `returnable` tinyint(1) NOT NULL DEFAULT '1',
  `view_count` bigint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `products_uuid_unique` (`uuid`),
  UNIQUE KEY `products_slug_unique` (`slug`),
  UNIQUE KEY `products_sku_unique` (`sku`),
  KEY `products_cat_active_price_idx` (`category_id`,`is_active`,`base_price_piastres`),
  KEY `products_brand_id_is_active_index` (`brand_id`,`is_active`),
  KEY `products_is_featured_is_active_index` (`is_featured`,`is_active`),
  KEY `products_is_cave_original_is_active_index` (`is_cave_original`,`is_active`),
  KEY `products_barcode_index` (`barcode`),
  FULLTEXT KEY `ft_products_search` (`name_en`,`name_ar`,`sku`),
  CONSTRAINT `products_brand_id_foreign` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `products_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'9e838a9e-8dd3-441d-a42a-13a4afab18f0',3,1,'asus-rog-strix-geforce-rtx-4080-super-16gb','GPU-ASUS-4080S-16G','471138743128','ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC','كارت شاشة أسوس روج ستريكس آر تي إكس 4080 سوبر 16 جيجا','Extreme cooling, axial-tech triple fans, dual BIOS, and Ada Lovelace architecture.','معمارية آدا لوفليس المتطورة مع نظام تبريد محوري ثلاثي فائق الهدوء وبايوس مزدوج.',5600000,4999900,NULL,1,1,0,12,1,0,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(2,'c7d08e2a-dd79-4448-ae04-75a72aa20bb6',2,2,'amd-ryzen-7-7800x3d-processor','CPU-AMD-7800X3D','730143314930','AMD Ryzen 7 7800X3D Gaming Processor','معالج أيه إم دي رايزن 7 7800X3D للألعاب','8 Cores, 16 Threads with AMD 3D V-Cache Technology, AM5 Socket.','معالج الألعاب الأقوى بتقنية 3D V-Cache، 8 أنوية و16 مسار لسوكيت AM5.',2250000,2099900,NULL,1,1,0,12,1,0,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(3,'21b76983-382b-4c7d-b3d0-65afcd025329',6,4,'cave-x-sentinel-v2-mid-tower-chassis','CASE-CVX-SENTINEL','622123456789','Cave X Sentinel V2 Cyber-Chassis Mid-Tower','كيسة حاسوب كيف إكس سنتينل V2 سايبر ميد تاور','Ultra-airflow front mesh with integrated ARGB matrix, supports up to 420mm GPUs.','واجهة شبكية فائقة التهوية مع شاشة ماتريكس ودعم كامل لكروت الشاشة حتى 420 مم.',520000,460000,NULL,1,1,1,12,1,0,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(4,'0c27cfad-4ac4-486f-a8b4-15e38dc61d07',4,1,'asus-rog-strix-b650e-e-gaming-wifi','MB-ASUS-B650E-E','471108191234','ASUS ROG Strix B650E-E Gaming WiFi','لوحة أم أسوس روج ستريكس B650E-E واي فاي','PCIe 5.0, 16+2 power stages, DDR5 memory support, dual PCIe 5.0 M.2 slots.','دعم معمارية PCIe 5.0 ومراحل طاقة 16+2 وذواكر DDR5 ومنفذي M.2 فائقي السرعة.',1550000,1420000,NULL,1,1,0,12,1,0,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(5,'9b568715-289d-4605-b082-185773f38c4c',4,6,'msi-mag-z790-tomahawk-wifi','MB-MSI-Z790-TOMAHAWK','471907299123','MSI MAG Z790 Tomahawk WiFi','لوحة أم إم إس آي ماج Z790 توماهوك واي فاي','Intel Z790 Chipset, LGA1700 Socket, DDR5 support, Lightning Gen 5 PCIe.','شريحة إنتل Z790، سوكيت LGA1700، دعم ذواكر DDR5 وفتحة PCIe الجيل الخامس.',1480000,1350000,NULL,1,0,0,12,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL),(6,'47d25c9c-6ba6-41c3-8645-7dfd459fa4b6',5,3,'corsair-vengeance-rgb-32gb-ddr5-6000','RAM-CORSAIR-DDR5-32G','840006691234','Corsair Vengeance RGB 32GB (2x16GB) DDR5-6000 CL30','رامات كورسير فينجينس آر جي بي 32 جيجا DDR5-6000','Optimized for AMD EXPO and Intel XMP with panoramic RGB light bar.','متوافقة مع AMD EXPO وIntel XMP مع إضاءة بانورامية ساحرة.',620000,580000,NULL,1,0,0,12,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL),(7,'6795346f-4235-4eee-9a4a-710f4f685daa',8,7,'samsung-990-pro-2tb-pcie-4-nvme-ssd','SSD-SAMSUNG-990PRO-2TB','887276701234','Samsung 990 PRO 2TB PCIe 4.0 NVMe M.2 SSD','سامسونج 990 برو 2 تيرا بايت M.2 NVMe الجيل الرابع','Sequential read speeds up to 7,450 MB/s with smart thermal control.','سرعة قراءة تصل إلى 7450 ميجابايت/ثانية مع نظام تحكم حراري ذكي.',1050000,980000,NULL,1,0,0,12,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL),(8,'5a1b32e7-660b-42a1-b0a6-b93df37c92ac',9,3,'corsair-rm850x-850w-gold-fully-modular-psu','PSU-CORSAIR-RM850X','840006631234','Corsair RM850x 850W 80+ Gold Fully Modular PSU','مزود طاقة كورسير RM850x قدرة 850 واط ذهبي بالكامل','Zero RPM fan mode, 100% Japanese 105C capacitors, 80 PLUS Gold efficiency.','مكثفات يابانية 100%، كفاءة طاقة 80 PLUS Gold وهدوء مطلق في الأحمال المنخفضة.',820000,760000,NULL,1,0,0,12,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL),(9,'61c64aec-1d83-40dd-9e44-d836670e0e93',10,8,'nzxt-kraken-elite-360-rgb-liquid-cooler','CLR-NZXT-KRAKEN-360','815671011234','NZXT Kraken Elite 360 RGB AIO Liquid Cooler','مبرد مائي إن زد إكس تي كراكن إيليت 360 آر جي بي','2.36 inch wide-angle LCD display with 60Hz refresh, high-performance Asetek pump.','شاشة LCD عريضة لعرض درجات الحرارة وصور GIF ومضخة أستيك فائقة الأداء.',1350000,1250000,NULL,1,0,0,12,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL),(10,'72d5e58b-aa64-4942-b29e-9631a23d1050',3,6,'msi-geforce-rtx-4070-ti-super-16g-gaming-x-slim','GPU-MSI-4070TIS-16G','471907299555','MSI GeForce RTX 4070 Ti SUPER 16G Gaming X Slim','كارت شاشة إم إس آي آر تي إكس 4070 تي آي سوبر 16 جيجا','Tri Frozr 3 thermal design with TORX Fan 5.0 and copper baseplate.','تبريد تراي فروزر 3 المتطور بتصميم نحيف يناسب مختلف الصناديق.',4800000,4500000,NULL,1,0,0,12,1,0,'2026-11-30 15:12:33','2026-11-30 15:12:33',NULL);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_has_permissions`
--

DROP TABLE IF EXISTS `role_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_has_permissions` (
  `permission_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`role_id`),
  KEY `role_has_permissions_role_id_foreign` (`role_id`),
  CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_has_permissions`
--

LOCK TABLES `role_has_permissions` WRITE;
/*!40000 ALTER TABLE `role_has_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `role_has_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'customer','web','2026-11-30 15:12:32','2026-11-30 15:12:32'),(2,'customer','api','2026-11-30 15:12:32','2026-11-30 15:12:32'),(3,'admin','web','2026-11-30 15:12:32','2026-11-30 15:12:32'),(4,'admin','api','2026-11-30 15:12:32','2026-11-30 15:12:32'),(5,'staff','web','2026-11-30 15:12:32','2026-11-30 15:12:32'),(6,'staff','api','2026-11-30 15:12:32','2026-11-30 15:12:32'),(7,'content_manager','web','2026-11-30 15:12:32','2026-11-30 15:12:32'),(8,'content_manager','api','2026-11-30 15:12:32','2026-11-30 15:12:32');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `saved_build_items`
--

DROP TABLE IF EXISTS `saved_build_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `saved_build_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `saved_build_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `slot_key` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` int unsigned NOT NULL DEFAULT '1',
  `unit_price_piastres` bigint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `saved_build_items_product_id_foreign` (`product_id`),
  KEY `saved_build_items_saved_build_id_slot_key_index` (`saved_build_id`,`slot_key`),
  CONSTRAINT `saved_build_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `saved_build_items_saved_build_id_foreign` FOREIGN KEY (`saved_build_id`) REFERENCES `saved_builds` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `saved_build_items`
--

LOCK TABLES `saved_build_items` WRITE;
/*!40000 ALTER TABLE `saved_build_items` DISABLE KEYS */;
INSERT INTO `saved_build_items` VALUES (1,1,2,'cpu',1,2099900,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(2,1,4,'motherboard',1,1420000,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(3,1,6,'ram',1,580000,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(4,1,1,'gpu',1,4999900,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(5,1,3,'case',1,460000,'2026-11-30 15:12:33','2026-11-30 15:12:33'),(6,1,8,'psu',1,760000,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `saved_build_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `saved_builds`
--

DROP TABLE IF EXISTS `saved_builds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `saved_builds` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `share_code` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Custom Gaming Rig',
  `description` text COLLATE utf8mb4_unicode_ci,
  `total_price_piastres` bigint unsigned NOT NULL DEFAULT '0',
  `total_tdp_watts` int unsigned NOT NULL DEFAULT '0',
  `recommended_psu_watts` int unsigned NOT NULL DEFAULT '0',
  `is_compatible` tinyint(1) NOT NULL DEFAULT '1',
  `compatibility_notes` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `saved_builds_uuid_unique` (`uuid`),
  UNIQUE KEY `saved_builds_share_code_unique` (`share_code`),
  KEY `saved_builds_user_id_created_at_index` (`user_id`,`created_at`),
  CONSTRAINT `saved_builds_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `saved_builds`
--

LOCK TABLES `saved_builds` WRITE;
/*!40000 ALTER TABLE `saved_builds` DISABLE KEYS */;
INSERT INTO `saved_builds` VALUES (1,'d774e4b3-5184-4232-9766-8f54b7cf5cf3',3,'CVX-RIG-ALPHA1','God Tier 4K Cyber Battlestation','Ryzen 7 7800X3D + RTX 4080 Super with Corsair 850W Gold headroom.',14359800,510,750,1,'[{\"key\": \"socket\", \"title\": \"Socket Match: AM5\", \"status\": \"pass\", \"description\": \"Ryzen 7 7800X3D pinout natively supported by ROG B650E-E.\"}, {\"key\": \"ram\", \"title\": \"Memory Generation: DDR5\", \"status\": \"pass\", \"description\": \"Corsair DDR5 matches B650E DDR5 DIMM architecture.\"}, {\"key\": \"gpu_clearance\", \"title\": \"GPU Clearance & Space Verified\", \"status\": \"pass\", \"description\": \"357mm card length fits within 420mm chassis clearance.\"}, {\"key\": \"power\", \"title\": \"Power Supply Reserve Cleared\", \"status\": \"pass\", \"description\": \"850W Gold PSU leaves healthy +340W headroom above 510W TDP.\"}]','2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `saved_builds` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `phone_verified_at` timestamp NULL DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_phone_unique` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Cave X Super Admin','admin@cavex.store','+201000000001','active','2026-11-30 15:12:32','2026-11-30 15:12:32','$2y$12$Sba7CJGtRrRMdArBBtveCeOrB7dvkoy.o7r.67kXtJfW3CLs9472m',NULL,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(2,'Ahmed Cave Staff','staff@cavex.store','+201000000002','active','2026-11-30 15:12:32','2026-11-30 15:12:32','$2y$12$NfRvLVgkeLHDm9DobaY8wuXYD87NduQCTHiyNKx6nfFS19Ii3Ysc.',NULL,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL),(3,'Omar Hassan Customer','customer@cavex.store','+201012345678','active','2026-11-30 15:12:32','2026-11-30 15:12:32','$2y$12$fpYDf.M38ln.eJm1Hmye5.7MQzqTpzqocEvvFrqyzkiZUDOWmG7UG',NULL,'2026-11-30 15:12:32','2026-11-30 15:12:32',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `wishlists`
--

DROP TABLE IF EXISTS `wishlists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `wishlists` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `wishlists_user_id_product_id_unique` (`user_id`,`product_id`),
  KEY `wishlists_product_id_foreign` (`product_id`),
  CONSTRAINT `wishlists_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `wishlists_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `wishlists`
--

LOCK TABLES `wishlists` WRITE;
/*!40000 ALTER TABLE `wishlists` DISABLE KEYS */;
INSERT INTO `wishlists` VALUES (1,3,1,'2026-11-30 15:12:33','2026-11-30 15:12:33');
/*!40000 ALTER TABLE `wishlists` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'cavex_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-30 19:12:45
