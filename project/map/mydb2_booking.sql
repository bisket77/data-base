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
INSERT INTO `booking` VALUES ('B001','C001','PROMO001','LOC001','LOC002',12.50,30.00,150.00,100.00,'2026-04-13 16:23:19','completed',NULL),('B002','C002',NULL,'LOC003','LOC004',3.20,15.00,85.00,85.00,'2026-04-13 16:23:19','completed',NULL),('B003','C001','PROMO001','LOC001','LOC002',12.50,30.00,30.00,85.00,'2026-04-16 22:12:10','completed','D001'),('B004','C002','PROMO001','LOC002','LOC003',12.50,30.00,30.00,85.00,'2026-04-16 22:12:10','completed','D002'),('B005','C001','PROMO001','LOC003','LOC004',12.50,30.00,30.00,85.00,'2026-04-16 22:12:10','completed','D003'),('B006','C002',NULL,'LOC001','LOC003',12.50,30.00,30.00,85.00,'2026-04-16 22:12:10','completed','D004'),('B007','C001','PROMO001','LOC002','LOC004',12.50,30.00,30.00,85.00,'2026-04-16 22:12:10','completed','D005'),('B008','C003','PROMO002','LOC005','LOC005',1.34,4.00,39.00,35.00,'2026-04-19 21:00:51','completed','D005'),('B009','C007','PROMO003','LOC005','LOC005',3.85,13.00,77.00,0.00,'2026-04-21 10:35:43','completed','D003'),('B010','C003','PROMO001','LOC005','LOC005',0.21,2.00,26.00,0.00,'2026-04-28 09:36:29','completed','D004'),('B013','C003','PROMO002','LOC005','LOC005',0.86,3.00,33.00,30.00,'2026-04-28 21:21:59','pending','D001'),('B014','C003','PROMO003','LOC005','LOC005',0.12,0.00,21.00,0.00,'2026-04-28 21:30:29','pending','D002'),('B015','C003',NULL,'LOC005','LOC005',0.33,1.00,25.00,25.00,'2026-04-28 21:32:09','completed','D001'),('B016','C003','PROMO001','LOC005','LOC005',0.20,1.00,24.00,0.00,'2026-04-28 21:54:16','pending','D002'),('B017','C003',NULL,'LOC005','LOC005',0.29,1.00,24.00,24.00,'2026-04-28 22:00:04','pending','D001'),('B018','C003',NULL,'LOC005','LOC005',3.09,9.00,63.00,63.00,'2026-04-28 22:08:58','pending','D001'),('B019','C003',NULL,'LOC005','LOC005',0.80,3.00,32.00,32.00,'2026-04-28 23:22:14','pending','D001'),('B020','C003','PROMO001','LOC005','LOC005',1.17,5.00,39.00,0.00,'2026-04-28 23:24:53','pending','D002');
/*!40000 ALTER TABLE `booking` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-04-29 18:02:59
