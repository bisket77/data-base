-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: mydb2
-- ------------------------------------------------------
-- Server version	5.5.5-10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `account`
--

DROP TABLE IF EXISTS `account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `account` (
  `account_id` varchar(20) NOT NULL,
  `username` varchar(50) NOT NULL,
  `encoded_password` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `status` enum('active','suspended','deleted') NOT NULL DEFAULT 'active',
  PRIMARY KEY (`account_id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `account`
--

LOCK TABLES `account` WRITE;
/*!40000 ALTER TABLE `account` DISABLE KEYS */;
INSERT INTO `account` VALUES ('ACC001','somchai01','$2b$12$sampleHashedPassword001','2026-04-13 16:23:19','active'),('ACC002','nattaya02','$2b$12$sampleHashedPassword002','2026-04-13 16:23:19','active'),('ACC003','driver_manop','$2b$12$sampleHashedPassword003','2026-04-13 16:23:19','active'),('ACC004','driver_suda','$2b$12$sampleHashedPassword004','2026-04-13 16:23:19','active'),('ACC005','amin','bun','2026-04-13 16:24:30','active'),('ACC006','aminM','bun','2026-04-13 16:24:30','active'),('ACC007','aminK','bun','2026-04-13 16:24:30','active');
/*!40000 ALTER TABLE `account` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bank_account`
--

DROP TABLE IF EXISTS `bank_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bank_account` (
  `bank_account_id` varchar(20) NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `account_number` varchar(50) NOT NULL,
  `account_name` varchar(200) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`bank_account_id`),
  UNIQUE KEY `account_number` (`account_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bank_account`
--

LOCK TABLES `bank_account` WRITE;
/*!40000 ALTER TABLE `bank_account` DISABLE KEYS */;
INSERT INTO `bank_account` VALUES ('BA001','KBank','123-4-56789-0','มานพ รักงาน','2026-04-13 16:23:19'),('BA002','SCB','987-6-54321-0','สุดา วิ่งเร็ว','2026-04-13 16:23:19'),('BA003','KBank','1234567890','เอ็ม','2026-04-15 01:08:49'),('BA004','SCB','0987654321','คนิน','2026-04-15 01:08:49');
/*!40000 ALTER TABLE `bank_account` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `booking`
--

DROP TABLE IF EXISTS `booking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `booking` (
  `booking_id` varchar(20) NOT NULL,
  `customer_id` varchar(20) NOT NULL,
  `promotion_id` varchar(20) DEFAULT NULL,
  `pickup_location_id` varchar(20) NOT NULL,
  `dest_location_id` varchar(20) NOT NULL,
  `distance_km` decimal(8,2) DEFAULT NULL,
  `duration_min` decimal(6,2) DEFAULT NULL,
  `fare_estimate` decimal(10,2) NOT NULL DEFAULT 0.00,
  `final_fare` decimal(10,2) DEFAULT NULL,
  `booked_at` datetime NOT NULL DEFAULT current_timestamp(),
  `status` enum('pending','confirmed','in_progress','completed','cancelled') NOT NULL DEFAULT 'pending',
  `driver_id` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`booking_id`),
  KEY `fk_booking_promotion` (`promotion_id`),
  KEY `fk_booking_pickup` (`pickup_location_id`),
  KEY `fk_booking_dest` (`dest_location_id`),
  KEY `idx_booking_customer` (`customer_id`),
  KEY `idx_booking_status` (`status`),
  KEY `idx_booking_booked_at` (`booked_at`),
  KEY `fk_booking_driver` (`driver_id`),
  CONSTRAINT `fk_booking_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_booking_dest` FOREIGN KEY (`dest_location_id`) REFERENCES `location` (`location_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_booking_driver` FOREIGN KEY (`driver_id`) REFERENCES `driver` (`driver_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_booking_pickup` FOREIGN KEY (`pickup_location_id`) REFERENCES `location` (`location_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_booking_promotion` FOREIGN KEY (`promotion_id`) REFERENCES `promotion` (`promotion_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `booking`
--

LOCK TABLES `booking` WRITE;
/*!40000 ALTER TABLE `booking` DISABLE KEYS */;
INSERT INTO `booking` VALUES ('B001','C001','PROMO001','LOC001','LOC002',12.50,30.00,150.00,100.00,'2026-04-13 16:23:19','completed',NULL),('B002','C002',NULL,'LOC003','LOC004',3.20,15.00,85.00,85.00,'2026-04-13 16:23:19','completed',NULL),('B003','C003','PROMO002','LOC005','LOC005',0.33,1.00,25.00,23.00,'2026-04-15 03:15:20','pending','D005'),('B004','C003',NULL,'LOC005','LOC005',0.18,1.00,23.00,23.00,'2026-04-15 03:16:03','pending','D004'),('B005','C003',NULL,'LOC005','LOC005',2.82,6.00,55.00,55.00,'2026-04-15 03:17:55','pending','D004'),('B006','C003',NULL,'LOC005','LOC005',0.53,2.00,28.00,28.00,'2026-04-15 03:21:20','pending','D001'),('B007','C003',NULL,'LOC005','LOC005',0.18,1.00,23.00,23.00,'2026-04-15 03:24:48','pending','D001'),('B008','C003',NULL,'LOC005','LOC005',0.18,1.00,23.00,23.00,'2026-04-15 03:25:17','pending','D003'),('B009','C003',NULL,'LOC005','LOC005',22.14,42.00,281.00,281.00,'2026-04-15 03:26:38','pending','D002'),('B010','C003',NULL,'LOC005','LOC005',0.59,1.00,27.00,27.00,'2026-04-15 03:28:27','pending','D001'),('B011','C003',NULL,'LOC005','LOC005',0.18,1.00,23.00,23.00,'2026-04-15 04:43:53','pending','D005'),('B012','C003',NULL,'LOC005','LOC005',1.12,3.00,35.00,35.00,'2026-04-15 04:44:35','pending','D004'),('B013','C003',NULL,'LOC005','LOC005',0.44,1.00,26.00,26.00,'2026-04-15 04:46:56','pending','D002'),('B014','C003',NULL,'LOC005','LOC005',0.31,1.00,25.00,25.00,'2026-04-15 04:48:35','pending','D002'),('B015','C003',NULL,'LOC005','LOC005',0.38,1.00,25.00,25.00,'2026-04-15 05:31:22','pending','D005'),('B016','C003',NULL,'LOC005','LOC005',0.19,1.00,23.00,23.00,'2026-04-15 06:01:21','pending','D003'),('B017','C003',NULL,'LOC005','LOC005',0.21,1.00,24.00,24.00,'2026-04-15 06:10:48','pending','D005'),('B018','C003',NULL,'LOC005','LOC005',0.18,1.00,23.00,23.00,'2026-04-15 06:13:15','pending','D004'),('B019','C003',NULL,'LOC005','LOC005',0.36,1.00,25.00,25.00,'2026-04-15 06:19:53','pending','D003'),('B020','C003',NULL,'LOC005','LOC005',0.15,0.00,21.00,21.00,'2026-04-15 06:34:14','pending','D003'),('B021','C003',NULL,'LOC005','LOC005',0.14,0.00,21.00,21.00,'2026-04-15 06:50:17','pending','D005');
/*!40000 ALTER TABLE `booking` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer`
--

DROP TABLE IF EXISTS `customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer` (
  `customer_id` varchar(20) NOT NULL,
  `account_id` varchar(20) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(150) NOT NULL,
  `gender` enum('male','female','other','prefer_not_to_say') NOT NULL DEFAULT 'prefer_not_to_say',
  `birthday` date DEFAULT NULL,
  PRIMARY KEY (`customer_id`),
  UNIQUE KEY `account_id` (`account_id`),
  UNIQUE KEY `phone` (`phone`),
  UNIQUE KEY `email` (`email`),
  CONSTRAINT `fk_customer_account` FOREIGN KEY (`account_id`) REFERENCES `account` (`account_id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer`
--

LOCK TABLES `customer` WRITE;
/*!40000 ALTER TABLE `customer` DISABLE KEYS */;
INSERT INTO `customer` VALUES ('C001','ACC001','สมชาย','ใจดี','0812345678','somchai@email.com','male','1995-06-15'),('C002','ACC002','ณัฐยา','สุขใส','0898765432','nattaya@email.com','female','1998-11-30'),('C003','ACC005','อานนนท์','รวยไม่ไหวแล้ว','0889987854','arnon007@gmail.com','male','2569-04-13'),('C004','ACC004','สุจิน','อยากรวย','0901564854','sujin@gmail.com','female','2548-01-18'),('C005','ACC003','Akira','kamado','0864751135','akira007@gmail.com','male','2544-07-08');
/*!40000 ALTER TABLE `customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `driver`
--

DROP TABLE IF EXISTS `driver`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver` (
  `driver_id` varchar(20) NOT NULL,
  `account_id` varchar(20) NOT NULL,
  `bank_account_id` varchar(20) DEFAULT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `status` enum('active','inactive','suspended') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`driver_id`),
  UNIQUE KEY `account_id` (`account_id`),
  UNIQUE KEY `phone_number` (`phone_number`),
  KEY `fk_driver_bank` (`bank_account_id`),
  KEY `idx_driver_status` (`status`),
  CONSTRAINT `fk_driver_account` FOREIGN KEY (`account_id`) REFERENCES `account` (`account_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_driver_bank` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_account` (`bank_account_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `driver`
--

LOCK TABLES `driver` WRITE;
/*!40000 ALTER TABLE `driver` DISABLE KEYS */;
INSERT INTO `driver` VALUES ('D001','ACC003','BA001','บุญมา','รักงาน','0811111111','active','2026-04-13 16:23:19'),('D002','ACC004','BA002','บุญไป','วิ่งเร็ว','0822222222','active','2026-04-13 16:23:19'),('D003','ACC005','BA002','โรม','วิ่งยา','0889995544','active','2026-04-13 16:23:19'),('D004','ACC006','BA003','ช่างเอ็ม','รักดี','077899797','active','2026-04-13 16:23:19'),('D005','ACC007','BA004','ช่างคนิน','วินมอไซ์','044554545','active','2026-04-13 16:23:19');
/*!40000 ALTER TABLE `driver` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `driver_has_booking`
--

DROP TABLE IF EXISTS `driver_has_booking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_has_booking` (
  `driver_id` varchar(20) NOT NULL,
  `booking_id` varchar(20) NOT NULL,
  `assigned_at` datetime NOT NULL DEFAULT current_timestamp(),
  `status` enum('assigned','picked_up','completed','cancelled') NOT NULL DEFAULT 'assigned',
  PRIMARY KEY (`driver_id`,`booking_id`),
  KEY `idx_dhb_booking` (`booking_id`),
  CONSTRAINT `fk_dhb_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_dhb_driver` FOREIGN KEY (`driver_id`) REFERENCES `driver` (`driver_id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `driver_has_booking`
--

LOCK TABLES `driver_has_booking` WRITE;
/*!40000 ALTER TABLE `driver_has_booking` DISABLE KEYS */;
INSERT INTO `driver_has_booking` VALUES ('D001','B001','2026-04-13 16:23:19','completed'),('D002','B002','2026-04-13 16:23:19','completed');
/*!40000 ALTER TABLE `driver_has_booking` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `location`
--

DROP TABLE IF EXISTS `location`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `location` (
  `location_id` varchar(20) NOT NULL,
  `place_name` varchar(255) NOT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `district` varchar(100) DEFAULT NULL,
  `province` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`location_id`),
  UNIQUE KEY `uq_location_coords` (`latitude`,`longitude`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `location`
--

LOCK TABLES `location` WRITE;
/*!40000 ALTER TABLE `location` DISABLE KEYS */;
INSERT INTO `location` VALUES ('LOC001','เซ็นทรัล ลาดพร้าว',13.8179000,100.5620000,'ลาดพร้าว','กรุงเทพมหานคร'),('LOC002','สนามบินดอนเมือง',13.9132000,100.6070000,'ดอนเมือง','กรุงเทพมหานคร'),('LOC003','MBK Center',13.7440000,100.5296000,'ปทุมวัน','กรุงเทพมหานคร'),('LOC004','ลุมพินีพาร์ค',13.7305000,100.5418000,'ปทุมวัน','กรุงเทพมหานคร'),('LOC005','Mueang Mai Khok Kruat, Mueang Nakhon Ratchasima District, Nakhon Ratchasima Province, 30280, Thailand',0.0000000,0.0000000,NULL,NULL);
/*!40000 ALTER TABLE `location` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment` (
  `payment_id` varchar(20) NOT NULL,
  `booking_id` varchar(20) NOT NULL,
  `payment_method_id` varchar(20) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `paid_at` datetime DEFAULT NULL,
  `status` enum('pending','paid','failed','refunded') NOT NULL DEFAULT 'pending',
  `transaction_ref` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `booking_id` (`booking_id`),
  KEY `fk_payment_method` (`payment_method_id`),
  KEY `idx_payment_status` (`status`),
  CONSTRAINT `fk_payment_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_payment_method` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_method` (`payment_method_id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment`
--

LOCK TABLES `payment` WRITE;
/*!40000 ALTER TABLE `payment` DISABLE KEYS */;
INSERT INTO `payment` VALUES ('PAY001','B001','PM001',100.00,'2025-03-10 14:35:00','paid','TXN20250310001'),('PAY002','B002','PM003',85.00,'2025-03-11 09:20:00','paid','TXN20250311002');
/*!40000 ALTER TABLE `payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment_method`
--

DROP TABLE IF EXISTS `payment_method`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_method` (
  `payment_method_id` varchar(20) NOT NULL,
  `customer_id` varchar(20) NOT NULL,
  `method_type` enum('credit_card','debit_card','promptpay','wallet','cash') NOT NULL,
  `provider` varchar(100) DEFAULT NULL,
  `account_number` varchar(50) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`payment_method_id`),
  KEY `idx_pm_customer` (`customer_id`),
  CONSTRAINT `fk_pm_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_method`
--

LOCK TABLES `payment_method` WRITE;
/*!40000 ALTER TABLE `payment_method` DISABLE KEYS */;
INSERT INTO `payment_method` VALUES ('PM001','C001','promptpay','PromptPay','0812345678',1,'2026-04-13 16:23:19'),('PM002','C001','credit_card','Visa','**** 4242',0,'2026-04-13 16:23:19'),('PM003','C002','wallet','TrueMoney','nattaya@email.com',1,'2026-04-13 16:23:19');
/*!40000 ALTER TABLE `payment_method` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `promotion`
--

DROP TABLE IF EXISTS `promotion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotion` (
  `promotion_id` varchar(20) NOT NULL,
  `promotion_name` varchar(150) NOT NULL,
  `promotion_desc` text DEFAULT NULL,
  `discount_type` enum('fixed','percentage') NOT NULL DEFAULT 'fixed',
  `discount_value` decimal(10,2) NOT NULL,
  `min_fare` decimal(10,2) NOT NULL DEFAULT 0.00,
  `valid_from` datetime NOT NULL,
  `valid_until` datetime NOT NULL,
  `max_usage` int(10) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`promotion_id`),
  KEY `idx_promotion_dates` (`valid_from`,`valid_until`),
  CONSTRAINT `chk_promotion_dates` CHECK (`valid_until` > `valid_from`),
  CONSTRAINT `chk_discount_value` CHECK (`discount_value` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `promotion`
--

LOCK TABLES `promotion` WRITE;
/*!40000 ALTER TABLE `promotion` DISABLE KEYS */;
INSERT INTO `promotion` VALUES ('PROMO001','NEWUSER50','ส่วนลดผู้ใช้ใหม่ 50 บาท','fixed',50.00,20.00,'2026-01-01 00:00:00','2026-12-31 23:59:59',1),('PROMO002','SAVE10PCT','ลด 10% ทุกการเดินทาง','percentage',10.00,80.00,'2026-01-01 00:00:00','2026-06-30 23:59:59',99),('PROMO003','FREE','ส่วนลด 100%','percentage',9999.00,0.00,'2026-01-01 00:00:00','2026-07-07 23:59:59',5);
/*!40000 ALTER TABLE `promotion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `review`
--

DROP TABLE IF EXISTS `review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `review` (
  `review_id` varchar(20) NOT NULL,
  `booking_id` varchar(20) NOT NULL,
  `customer_id` varchar(20) NOT NULL,
  `rating` tinyint(3) unsigned NOT NULL,
  `description` text DEFAULT NULL,
  `reviewed_at` datetime NOT NULL DEFAULT current_timestamp(),
  `driver_id` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`review_id`),
  UNIQUE KEY `booking_id` (`booking_id`),
  KEY `idx_review_customer` (`customer_id`),
  KEY `fk_review_driver` (`driver_id`),
  CONSTRAINT `fk_review_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_review_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_review_driver` FOREIGN KEY (`driver_id`) REFERENCES `driver` (`driver_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_rating` CHECK (`rating` between 1 and 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `review`
--

LOCK TABLES `review` WRITE;
/*!40000 ALTER TABLE `review` DISABLE KEYS */;
INSERT INTO `review` VALUES ('R001','B001','C001',5,'คนขับสุภาพมาก ตรงเวลา แนะนำเลย','2026-04-13 16:23:19',NULL),('R002','B002','C002',4,'โดยรวมดี รถสะอาด','2026-04-13 16:23:19',NULL);
/*!40000 ALTER TABLE `review` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle`
--

DROP TABLE IF EXISTS `vehicle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle` (
  `vehicle_id` varchar(20) NOT NULL,
  `category` varchar(20) DEFAULT NULL,
  `vehicle_type` varchar(45) NOT NULL,
  `brand` varchar(45) NOT NULL,
  `model` varchar(45) NOT NULL,
  `license_number` varchar(45) NOT NULL,
  `driver_id` varchar(20) NOT NULL,
  PRIMARY KEY (`vehicle_id`),
  UNIQUE KEY `license_number` (`license_number`),
  UNIQUE KEY `uq_vehicle_license` (`license_number`),
  KEY `idx_vehicle_driver` (`driver_id`),
  CONSTRAINT `fk_vehicle_driver` FOREIGN KEY (`driver_id`) REFERENCES `driver` (`driver_id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle`
--

LOCK TABLES `vehicle` WRITE;
/*!40000 ALTER TABLE `vehicle` DISABLE KEYS */;
INSERT INTO `vehicle` VALUES ('V001','รถยนต์','sedan','Toyota','Camry','กข-1234 กรุงเทพ','D001'),('V002','มอไซต์','sedan','Honda','PCX','ขค-5678 นนทบุรี','D002'),('V003','มอไซต์','รุ่นรถแรง','ช่างบุญ','รถไถ','รถแต่ง - 777','D003'),('V004','มอไซต์','รถมอไซต์','ช่างบเอ็ม','BBM','999888','D004'),('V005','รถยนต์','รถยนต์','ช่างคนิน','GTR-456','887','D005');
/*!40000 ALTER TABLE `vehicle` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-04-15  6:56:27
