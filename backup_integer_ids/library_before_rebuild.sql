-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: library
-- ------------------------------------------------------
-- Server version	8.4.13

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
-- Table structure for table `account_ledger`
--

DROP TABLE IF EXISTS `account_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `account_ledger` (
  `entry_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int unsigned NOT NULL,
  `entry_date` datetime NOT NULL,
  `entry_type` enum('FINE_CHARGE','PAYMENT','WAIVER','ADJUSTMENT') NOT NULL,
  `debit_amount` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'Increases what the student owes',
  `credit_amount` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'Reduces what the student owes (payment / waiver)',
  `balance_after` decimal(12,2) NOT NULL,
  `fine_id` bigint unsigned DEFAULT NULL,
  `payment_id` bigint unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`entry_id`),
  KEY `ix_account_ledger_acct_date` (`account_id`,`entry_date`),
  KEY `ix_account_ledger_date` (`entry_date`,`entry_type`),
  KEY `ix_account_ledger_fine` (`fine_id`),
  KEY `ix_account_ledger_payment` (`payment_id`),
  CONSTRAINT `fk_account_ledger_account` FOREIGN KEY (`account_id`) REFERENCES `user_accounts` (`account_id`),
  CONSTRAINT `fk_account_ledger_fine` FOREIGN KEY (`fine_id`) REFERENCES `fines` (`fine_id`),
  CONSTRAINT `fk_account_ledger_payment` FOREIGN KEY (`payment_id`) REFERENCES `fine_payments` (`payment_id`),
  CONSTRAINT `ck_account_ledger_amt` CHECK (((`debit_amount` >= 0) and (`credit_amount` >= 0) and ((`debit_amount` = 0) or (`credit_amount` = 0)) and ((`debit_amount` + `credit_amount`) > 0)))
) ENGINE=InnoDB AUTO_INCREMENT=54 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Append-only student ledger';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `account_ledger`
--

LOCK TABLES `account_ledger` WRITE;
/*!40000 ALTER TABLE `account_ledger` DISABLE KEYS */;
INSERT INTO `account_ledger` VALUES (1,4,'2026-03-06 00:00:00','FINE_CHARGE',6.00,0.00,6.00,1,NULL,'OVERDUE fine #1'),(2,2,'2026-09-24 00:00:00','FINE_CHARGE',2.00,0.00,2.00,2,NULL,'OVERDUE fine #2'),(3,4,'2026-01-30 00:00:00','FINE_CHARGE',2.00,0.00,8.00,3,NULL,'OVERDUE fine #3'),(4,3,'2026-09-28 00:00:00','FINE_CHARGE',8.00,0.00,8.00,4,NULL,'OVERDUE fine #4'),(5,5,'2026-02-03 00:00:00','FINE_CHARGE',8.00,0.00,8.00,5,NULL,'OVERDUE fine #5'),(6,3,'2026-08-24 00:00:00','FINE_CHARGE',4.00,0.00,12.00,6,NULL,'OVERDUE fine #6'),(7,1,'2026-04-14 00:00:00','FINE_CHARGE',8.00,0.00,8.00,7,NULL,'OVERDUE fine #7'),(8,1,'2026-03-10 00:00:00','FINE_CHARGE',4.00,0.00,12.00,8,NULL,'OVERDUE fine #8'),(9,4,'2026-06-19 00:00:00','FINE_CHARGE',2.00,0.00,10.00,9,NULL,'OVERDUE fine #9'),(10,2,'2026-03-14 00:00:00','FINE_CHARGE',10.00,0.00,12.00,10,NULL,'OVERDUE fine #10'),(11,5,'2026-06-23 00:00:00','FINE_CHARGE',8.00,0.00,16.00,11,NULL,'OVERDUE fine #11'),(12,2,'2026-02-07 00:00:00','FINE_CHARGE',6.00,0.00,18.00,12,NULL,'OVERDUE fine #12'),(13,5,'2026-05-19 00:00:00','FINE_CHARGE',4.00,0.00,20.00,13,NULL,'OVERDUE fine #13'),(14,6,'2026-03-05 00:00:00','FINE_CHARGE',2.00,0.00,2.00,14,NULL,'OVERDUE fine #14'),(15,2,'2026-07-23 00:00:00','FINE_CHARGE',10.00,0.00,28.00,15,NULL,'OVERDUE fine #15'),(16,2,'2026-06-18 00:00:00','FINE_CHARGE',6.00,0.00,34.00,16,NULL,'OVERDUE fine #16'),(17,4,'2026-03-13 00:00:00','FINE_CHARGE',6.00,0.00,16.00,17,NULL,'OVERDUE fine #17'),(18,4,'2026-01-28 00:00:00','FINE_CHARGE',2.00,0.00,18.00,18,NULL,'OVERDUE fine #18'),(19,5,'2026-02-01 00:00:00','FINE_CHARGE',8.00,0.00,28.00,19,NULL,'OVERDUE fine #19'),(20,1,'2026-03-08 00:00:00','FINE_CHARGE',4.00,0.00,16.00,20,NULL,'OVERDUE fine #20'),(21,2,'2026-03-12 00:00:00','FINE_CHARGE',10.00,0.00,44.00,21,NULL,'OVERDUE fine #21'),(22,5,'2026-06-21 00:00:00','FINE_CHARGE',8.00,0.00,36.00,22,NULL,'OVERDUE fine #22'),(23,2,'2026-02-05 00:00:00','FINE_CHARGE',6.00,0.00,50.00,23,NULL,'OVERDUE fine #23'),(24,5,'2026-05-17 00:00:00','FINE_CHARGE',4.00,0.00,40.00,24,NULL,'OVERDUE fine #24'),(25,6,'2026-05-21 00:00:00','FINE_CHARGE',10.00,0.00,12.00,25,NULL,'OVERDUE fine #25'),(26,6,'2026-03-03 00:00:00','FINE_CHARGE',2.00,0.00,14.00,26,NULL,'OVERDUE fine #26'),(27,4,'2026-01-28 11:30:00','PAYMENT',0.00,2.00,16.00,18,1,'Payment (CARD) on fine #18'),(28,4,'2026-02-02 11:30:00','PAYMENT',0.00,2.00,14.00,3,2,'Payment (NET_BANKING) on fine #3'),(29,5,'2026-02-02 11:30:00','PAYMENT',0.00,4.00,36.00,19,3,'Payment (NET_BANKING) on fine #19'),(30,2,'2026-02-07 11:30:00','PAYMENT',0.00,6.00,44.00,12,4,'Payment (CASH) on fine #12'),(31,2,'2026-02-10 11:30:00','PAYMENT',0.00,6.00,38.00,23,5,'Payment (NET_BANKING) on fine #23'),(32,6,'2026-03-05 11:30:00','PAYMENT',0.00,2.00,12.00,26,6,'Payment (CARD) on fine #26'),(33,4,'2026-03-07 11:30:00','PAYMENT',0.00,6.00,8.00,1,7,'Payment (UPI) on fine #1'),(34,6,'2026-03-07 11:30:00','PAYMENT',0.00,1.00,11.00,14,8,'Payment (CARD) on fine #14'),(35,1,'2026-03-12 11:30:00','PAYMENT',0.00,4.00,12.00,8,9,'Payment (CASH) on fine #8'),(36,2,'2026-03-15 11:30:00','PAYMENT',0.00,10.00,28.00,21,10,'Payment (UPI) on fine #21'),(37,4,'2026-03-18 11:30:00','PAYMENT',0.00,6.00,2.00,17,11,'Payment (UPI) on fine #17'),(38,1,'2026-04-15 11:30:00','PAYMENT',0.00,8.00,4.00,7,12,'Payment (NET_BANKING) on fine #7'),(39,5,'2026-05-17 11:30:00','PAYMENT',0.00,2.00,34.00,24,13,'Payment (CASH) on fine #24'),(40,5,'2026-05-20 11:30:00','PAYMENT',0.00,4.00,30.00,13,14,'Payment (UPI) on fine #13'),(41,4,'2026-06-22 11:30:00','PAYMENT',0.00,1.00,1.00,9,15,'Payment (UPI) on fine #9'),(42,2,'2026-06-22 11:30:00','PAYMENT',0.00,6.00,22.00,16,16,'Payment (CASH) on fine #16'),(43,5,'2026-06-25 11:30:00','PAYMENT',0.00,8.00,22.00,22,17,'Payment (CARD) on fine #22'),(44,5,'2026-06-28 11:30:00','PAYMENT',0.00,8.00,14.00,11,18,'Payment (NET_BANKING) on fine #11'),(45,3,'2026-08-24 11:30:00','PAYMENT',0.00,4.00,8.00,6,19,'Payment (CARD) on fine #6'),(46,2,'2026-09-26 11:30:00','PAYMENT',0.00,2.00,20.00,2,20,'Payment (CARD) on fine #2'),(47,3,'2026-10-02 11:30:00','PAYMENT',0.00,4.00,4.00,4,21,'Payment (CASH) on fine #4'),(48,5,'2026-12-19 00:00:00','WAIVER',0.00,8.00,6.00,5,NULL,'Waiver on fine #5: Student hospitalised during due period'),(49,6,'2026-12-19 00:00:00','FINE_CHARGE',950.00,0.00,961.00,32,NULL,'LOST_BOOK fine #32'),(50,6,'2026-12-19 11:08:20','PAYMENT',0.00,500.00,461.00,32,32,'Payment (UPI) on fine #32'),(51,4,'2026-12-19 00:00:00','FINE_CHARGE',12.00,0.00,13.00,33,NULL,'OVERDUE fine #33'),(52,4,'2026-12-19 00:00:00','FINE_CHARGE',150.00,0.00,163.00,34,NULL,'DAMAGE fine #34'),(53,4,'2026-12-19 11:08:20','PAYMENT',0.00,150.00,13.00,34,33,'Payment (CASH) on fine #34');
/*!40000 ALTER TABLE `account_ledger` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_account_ledger_bu` BEFORE UPDATE ON `account_ledger` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'account_ledger is append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_account_ledger_bd` BEFORE DELETE ON `account_ledger` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'account_ledger is append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `authors`
--

DROP TABLE IF EXISTS `authors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `authors` (
  `author_id` int unsigned NOT NULL AUTO_INCREMENT,
  `full_name` varchar(150) NOT NULL,
  PRIMARY KEY (`author_id`),
  KEY `ix_authors_name` (`full_name`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `authors`
--

LOCK TABLES `authors` WRITE;
/*!40000 ALTER TABLE `authors` DISABLE KEYS */;
INSERT INTO `authors` VALUES (17,'Andrew Hunt'),(23,'B. S. Grewal'),(22,'Blake Masters'),(2,'Brian W. Kernighan'),(5,'Charles E. Leiserson'),(7,'Clifford Stein'),(20,'Daniel Kahneman'),(18,'David Thomas'),(3,'Dennis M. Ritchie'),(8,'Erich Gamma'),(19,'Frederick P. Brooks Jr.'),(16,'Gerald Jay Sussman'),(15,'Harold Abelson'),(11,'John Vlissides'),(12,'Joshua Bloch'),(26,'Kevin Wayne'),(13,'Paul Horowitz'),(21,'Peter Thiel'),(10,'Ralph Johnson'),(9,'Richard Helm'),(1,'Robert C. Martin'),(25,'Robert Sedgewick'),(6,'Ronald L. Rivest'),(24,'S. Timoshenko'),(4,'Thomas H. Cormen'),(14,'Winfield Hill');
/*!40000 ALTER TABLE `authors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `book_authors`
--

DROP TABLE IF EXISTS `book_authors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book_authors` (
  `book_id` int unsigned NOT NULL,
  `author_id` int unsigned NOT NULL,
  `author_order` tinyint unsigned NOT NULL DEFAULT '1',
  PRIMARY KEY (`book_id`,`author_id`),
  KEY `ix_book_authors_author` (`author_id`),
  CONSTRAINT `fk_book_authors_author` FOREIGN KEY (`author_id`) REFERENCES `authors` (`author_id`),
  CONSTRAINT `fk_book_authors_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book_authors`
--

LOCK TABLES `book_authors` WRITE;
/*!40000 ALTER TABLE `book_authors` DISABLE KEYS */;
INSERT INTO `book_authors` VALUES (1,1,1),(2,2,1),(2,3,2),(3,4,1),(3,5,2),(3,6,3),(3,7,4),(4,8,1),(4,9,2),(4,10,3),(4,11,4),(5,12,1),(6,1,1),(7,13,1),(7,14,2),(8,15,1),(8,16,2),(9,17,1),(9,18,2),(10,19,1),(11,20,1),(12,21,1),(12,22,2),(13,23,1),(14,24,1),(15,25,1),(15,26,2);
/*!40000 ALTER TABLE `book_authors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `book_copies`
--

DROP TABLE IF EXISTS `book_copies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book_copies` (
  `copy_id` int unsigned NOT NULL AUTO_INCREMENT,
  `book_id` int unsigned NOT NULL,
  `accession_no` varchar(20) NOT NULL,
  `status` enum('AVAILABLE','ISSUED','DAMAGED','LOST','WITHDRAWN') NOT NULL DEFAULT 'AVAILABLE',
  `condition_grade` enum('NEW','GOOD','FAIR','POOR') NOT NULL DEFAULT 'NEW',
  `shelf_location` varchar(30) DEFAULT NULL,
  `acquired_on` date NOT NULL,
  `purchase_price` decimal(10,2) DEFAULT NULL,
  `vendor` varchar(120) DEFAULT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`copy_id`),
  UNIQUE KEY `uq_book_copies_accession` (`accession_no`),
  KEY `ix_book_copies_book_status` (`book_id`,`status`),
  KEY `ix_book_copies_acquired` (`acquired_on`),
  CONSTRAINT `fk_book_copies_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`),
  CONSTRAINT `ck_book_copies_price` CHECK (((`purchase_price` is null) or (`purchase_price` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book_copies`
--

LOCK TABLES `book_copies` WRITE;
/*!40000 ALTER TABLE `book_copies` DISABLE KEYS */;
INSERT INTO `book_copies` VALUES (1,1,'ACC-0001','AVAILABLE','NEW','R01-S1','2025-02-07',1080.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(2,1,'ACC-0002','AVAILABLE','NEW','R01-S2','2025-02-10',1080.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(3,1,'ACC-0003','AVAILABLE','NEW','R01-S3','2025-02-13',1080.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(4,2,'ACC-0004','AVAILABLE','NEW','R02-S1','2025-02-24',765.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(5,2,'ACC-0005','LOST','NEW','R02-S2','2025-02-27',765.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(6,3,'ACC-0006','AVAILABLE','NEW','R03-S1','2025-03-13',1620.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(7,3,'ACC-0007','AVAILABLE','NEW','R03-S2','2025-03-16',1620.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(8,3,'ACC-0008','AVAILABLE','NEW','R03-S3','2025-03-19',1620.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(9,4,'ACC-0009','ISSUED','NEW','R04-S1','2025-03-30',990.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(10,4,'ACC-0010','ISSUED','NEW','R04-S2','2025-04-02',990.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(11,5,'ACC-0011','AVAILABLE','NEW','R05-S1','2025-04-16',1350.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(12,5,'ACC-0012','AVAILABLE','NEW','R05-S2','2025-04-19',1350.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(13,6,'ACC-0013','AVAILABLE','NEW','R06-S1','2025-05-03',1170.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(14,7,'ACC-0014','AVAILABLE','NEW','R07-S1','2025-05-20',3150.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(15,7,'ACC-0015','AVAILABLE','NEW','R07-S2','2025-05-23',3150.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(16,8,'ACC-0016','ISSUED','NEW','R08-S1','2025-06-06',810.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(17,9,'ACC-0017','AVAILABLE','NEW','R09-S1','2025-06-23',1260.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(18,9,'ACC-0018','AVAILABLE','NEW','R09-S2','2025-06-26',1260.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(19,10,'ACC-0019','ISSUED','NEW','R10-S1','2025-07-10',630.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(20,11,'ACC-0020','AVAILABLE','NEW','R11-S1','2025-07-27',540.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(21,11,'ACC-0021','DAMAGED','NEW','R11-S2','2025-07-30',540.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(22,12,'ACC-0022','AVAILABLE','NEW','R12-S1','2025-08-13',450.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(23,13,'ACC-0023','AVAILABLE','NEW','R13-S1','2025-08-30',720.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(24,13,'ACC-0024','AVAILABLE','NEW','R13-S2','2025-09-02',720.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(25,13,'ACC-0025','AVAILABLE','NEW','R13-S3','2025-09-05',720.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(26,14,'ACC-0026','AVAILABLE','NEW','R14-S1','2025-09-16',585.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(27,14,'ACC-0027','WITHDRAWN','NEW','R14-S2','2025-09-19',585.00,'Campus Books Pvt Ltd',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20'),(32,15,'BK000015-001','AVAILABLE','NEW',NULL,'2026-12-19',NULL,NULL,NULL,'2026-12-19 12:05:53','2026-12-19 12:05:53');
/*!40000 ALTER TABLE `book_copies` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_copies_bi` BEFORE INSERT ON `book_copies` FOR EACH ROW BEGIN
  IF NEW.status <> 'AVAILABLE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'New copies must be inserted with status AVAILABLE';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_copies_ai` AFTER INSERT ON `book_copies` FOR EACH ROW BEGIN
  INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
  VALUES (NEW.acquired_on, 'ACQUIRED', NEW.copy_id, NEW.book_id, NEW.purchase_price,
          CONCAT('Accession ', NEW.accession_no));

  IF NEW.purchase_price IS NOT NULL AND NEW.purchase_price > 0 THEN
    INSERT INTO library_ledger (entry_date, entry_type, direction, amount, copy_id, description)
    VALUES (CAST(NEW.acquired_on AS DATETIME), 'BOOK_PURCHASE', 'DEBIT', NEW.purchase_price,
            NEW.copy_id, CONCAT('Purchase of copy ', NEW.accession_no));
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_copies_bu` BEFORE UPDATE ON `book_copies` FOR EACH ROW BEGIN
  IF NEW.book_id <> OLD.book_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A copy cannot be moved to a different book';
  END IF;
  IF OLD.status <> NEW.status THEN
    IF OLD.status = 'WITHDRAWN' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Withdrawn copies are final and cannot change status';
    ELSEIF OLD.status = 'LOST' AND NEW.status <> 'AVAILABLE' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A lost copy can only be marked recovered (AVAILABLE)';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_copies_au` AFTER UPDATE ON `book_copies` FOR EACH ROW BEGIN
  DECLARE v_value DECIMAL(10,2);
  IF OLD.status <> NEW.status THEN
    SELECT list_price INTO v_value FROM books WHERE book_id = NEW.book_id;

    IF NEW.status = 'LOST' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
      VALUES (CURDATE(), 'LOST', NEW.copy_id, NEW.book_id, v_value, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'WITHDRAWN' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
      VALUES (CURDATE(), 'WITHDRAWN', NEW.copy_id, NEW.book_id, v_value, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'DAMAGED' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, notes)
      VALUES (CURDATE(), 'DAMAGED', NEW.copy_id, NEW.book_id, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'AVAILABLE' AND OLD.status = 'LOST' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
      VALUES (CURDATE(), 'RECOVERED', NEW.copy_id, NEW.book_id, v_value, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'AVAILABLE' AND OLD.status = 'DAMAGED' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, notes)
      VALUES (CURDATE(), 'REPAIRED', NEW.copy_id, NEW.book_id, CONCAT('Accession ', NEW.accession_no));
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `book_loans`
--

DROP TABLE IF EXISTS `book_loans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book_loans` (
  `loan_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `copy_id` int unsigned NOT NULL,
  `student_id` int unsigned NOT NULL,
  `issued_by` int unsigned NOT NULL,
  `issued_on` date NOT NULL,
  `due_date` date NOT NULL,
  `returned_on` date DEFAULT NULL,
  `received_by` int unsigned DEFAULT NULL,
  `lost_on` date DEFAULT NULL,
  `status` enum('ISSUED','RETURNED','LOST') NOT NULL DEFAULT 'ISSUED',
  `renewal_count` tinyint unsigned NOT NULL DEFAULT '0',
  `notes` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `open_copy_id` int unsigned GENERATED ALWAYS AS (if((`status` = _utf8mb4'ISSUED'),`copy_id`,NULL)) STORED,
  PRIMARY KEY (`loan_id`),
  UNIQUE KEY `uq_loans_one_open_per_copy` (`open_copy_id`),
  KEY `ix_loans_student_status` (`student_id`,`status`),
  KEY `ix_loans_copy_issued` (`copy_id`,`issued_on`),
  KEY `ix_loans_issued_on` (`issued_on`),
  KEY `ix_loans_due` (`status`,`due_date`),
  KEY `ix_loans_issued_by` (`issued_by`),
  KEY `ix_loans_received_by` (`received_by`),
  CONSTRAINT `fk_loans_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`),
  CONSTRAINT `fk_loans_issuer` FOREIGN KEY (`issued_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `fk_loans_receiver` FOREIGN KEY (`received_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `fk_loans_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`user_id`),
  CONSTRAINT `ck_loans_dates` CHECK ((`due_date` >= `issued_on`)),
  CONSTRAINT `ck_loans_state` CHECK ((((`status` = _latin1'ISSUED') and (`returned_on` is null) and (`lost_on` is null)) or ((`status` = _latin1'RETURNED') and (`returned_on` is not null) and (`lost_on` is null)) or ((`status` = _latin1'LOST') and (`lost_on` is not null) and (`returned_on` is null))))
) ENGINE=InnoDB AUTO_INCREMENT=134 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book_loans`
--

LOCK TABLES `book_loans` WRITE;
/*!40000 ALTER TABLE `book_loans` DISABLE KEYS */;
INSERT INTO `book_loans` (`loan_id`, `copy_id`, `student_id`, `issued_by`, `issued_on`, `due_date`, `returned_on`, `received_by`, `lost_on`, `status`, `renewal_count`, `notes`, `created_at`) VALUES (1,1,6,3,'2026-01-14','2026-01-28','2026-01-26',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(2,1,7,1,'2026-02-17','2026-03-03','2026-03-06',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(3,1,8,2,'2026-03-23','2026-04-06','2026-03-29',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(4,1,9,3,'2026-04-26','2026-05-10','2026-05-07',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(5,1,10,1,'2026-05-30','2026-06-20','2026-06-15',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(6,1,11,2,'2026-07-03','2026-08-02','2026-07-08',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(7,1,4,3,'2026-08-06','2026-08-20','2026-08-16',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(8,1,5,1,'2026-09-09','2026-09-23','2026-09-24',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(9,1,6,2,'2026-10-13','2026-10-27','2026-10-17',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(10,2,7,1,'2026-01-15','2026-01-29','2026-01-30',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(11,2,8,2,'2026-02-18','2026-03-04','2026-02-22',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(12,2,9,3,'2026-03-24','2026-04-07','2026-04-02',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(13,2,10,1,'2026-04-27','2026-05-18','2026-05-11',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(14,2,11,2,'2026-05-31','2026-06-30','2026-06-19',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(15,2,4,3,'2026-07-04','2026-07-18','2026-07-12',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(16,2,5,1,'2026-08-07','2026-08-21','2026-08-20',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(17,2,6,2,'2026-09-10','2026-09-24','2026-09-28',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(18,2,7,3,'2026-10-14','2026-10-28','2026-10-21',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(19,3,8,2,'2026-01-16','2026-01-30','2026-02-03',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(20,3,9,3,'2026-02-19','2026-03-05','2026-02-26',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(21,3,10,1,'2026-03-25','2026-04-15','2026-04-06',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(22,3,11,2,'2026-04-28','2026-05-28','2026-05-15',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(23,3,4,3,'2026-06-01','2026-06-15','2026-06-07',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(24,3,5,1,'2026-07-05','2026-07-19','2026-07-16',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(25,3,6,2,'2026-08-08','2026-08-22','2026-08-24',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(26,3,7,3,'2026-09-11','2026-09-25','2026-09-16',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(27,3,8,1,'2026-10-15','2026-10-29','2026-10-25',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(28,4,9,3,'2026-01-17','2026-01-31','2026-01-22',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(29,4,10,1,'2026-02-20','2026-03-13','2026-03-02',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(30,4,11,2,'2026-03-26','2026-04-25','2026-04-10',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(31,5,10,1,'2026-01-18','2026-02-08','2026-01-26',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(32,5,11,2,'2026-02-21','2026-03-23','2026-03-06',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(33,5,4,3,'2026-03-27','2026-04-10','2026-04-14',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(34,6,11,2,'2026-01-19','2026-02-18','2026-01-30',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(35,6,4,3,'2026-02-22','2026-03-08','2026-03-10',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(36,6,5,1,'2026-03-28','2026-04-11','2026-04-02',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(37,6,6,2,'2026-05-01','2026-05-15','2026-05-11',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(38,6,7,3,'2026-06-04','2026-06-18','2026-06-19',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(39,6,8,1,'2026-07-08','2026-07-22','2026-07-12',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(40,6,9,2,'2026-08-11','2026-08-25','2026-08-20',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(41,6,10,3,'2026-09-14','2026-10-05','2026-09-28',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(42,7,4,3,'2026-01-20','2026-02-03','2026-02-03',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(43,7,5,1,'2026-02-23','2026-03-09','2026-03-14',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(44,7,6,2,'2026-03-29','2026-04-12','2026-04-06',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(45,7,7,3,'2026-05-02','2026-05-16','2026-05-15',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(46,7,8,1,'2026-06-05','2026-06-19','2026-06-23',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(47,7,9,2,'2026-07-09','2026-07-23','2026-07-16',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(48,7,10,3,'2026-08-12','2026-09-02','2026-08-24',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(49,7,11,1,'2026-09-15','2026-10-15','2026-10-02',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(50,8,5,1,'2026-01-21','2026-02-04','2026-02-07',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(51,8,6,2,'2026-02-24','2026-03-10','2026-03-02',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(52,8,7,3,'2026-03-30','2026-04-13','2026-04-10',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(53,8,8,1,'2026-05-03','2026-05-17','2026-05-19',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(54,8,9,2,'2026-06-06','2026-06-20','2026-06-11',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(55,8,10,3,'2026-07-10','2026-07-31','2026-07-20',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(56,8,11,1,'2026-08-13','2026-09-12','2026-08-28',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(57,8,4,2,'2026-09-16','2026-09-30','2026-09-20',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(58,9,6,2,'2026-01-13','2026-01-27','2026-01-17',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(59,10,7,3,'2026-01-14','2026-01-28','2026-01-21',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(60,11,8,1,'2026-01-15','2026-01-29','2026-01-25',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(61,11,9,2,'2026-02-18','2026-03-04','2026-03-05',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(62,11,10,3,'2026-03-24','2026-04-14','2026-03-28',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(63,11,11,1,'2026-04-27','2026-05-27','2026-05-06',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(64,11,4,2,'2026-05-31','2026-06-14','2026-06-14',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(65,11,5,3,'2026-07-04','2026-07-18','2026-07-23',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(66,12,9,2,'2026-01-16','2026-01-30','2026-01-29',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(67,12,10,3,'2026-02-19','2026-03-12','2026-03-09',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(68,12,11,1,'2026-03-25','2026-04-24','2026-04-01',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(69,12,4,2,'2026-04-28','2026-05-12','2026-05-10',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(70,12,5,3,'2026-06-01','2026-06-15','2026-06-18',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(71,12,6,1,'2026-07-05','2026-07-19','2026-07-11',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(72,16,5,3,'2026-01-20','2026-02-03','2026-01-29',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(73,16,6,1,'2026-02-23','2026-03-09','2026-03-09',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(74,17,6,1,'2026-01-21','2026-02-04','2026-02-02',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(75,17,7,2,'2026-02-24','2026-03-10','2026-03-13',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(76,17,8,3,'2026-03-30','2026-04-13','2026-04-05',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(77,17,9,1,'2026-05-03','2026-05-17','2026-05-14',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(78,17,10,2,'2026-06-06','2026-06-27','2026-06-22',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(79,17,11,3,'2026-07-10','2026-08-09','2026-07-15',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(80,17,4,1,'2026-08-13','2026-08-27','2026-08-23',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(81,18,7,2,'2026-01-13','2026-01-27','2026-01-28',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(82,18,8,3,'2026-02-16','2026-03-02','2026-02-20',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(83,18,9,1,'2026-03-22','2026-04-05','2026-03-31',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(84,18,10,2,'2026-04-25','2026-05-16','2026-05-09',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(85,18,11,3,'2026-05-29','2026-06-28','2026-06-17',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(86,18,4,1,'2026-07-02','2026-07-16','2026-07-10',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(87,18,5,2,'2026-08-05','2026-08-19','2026-08-18',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(88,19,8,3,'2026-01-14','2026-01-28','2026-02-01',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(89,22,11,3,'2026-01-17','2026-02-16','2026-01-28',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(90,22,4,1,'2026-02-20','2026-03-06','2026-03-08',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(91,22,5,2,'2026-03-26','2026-04-09','2026-03-31',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(92,22,6,3,'2026-04-29','2026-05-13','2026-05-09',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(93,23,4,1,'2026-01-18','2026-02-01','2026-02-01',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(94,23,5,2,'2026-02-21','2026-03-07','2026-03-12',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(95,23,6,3,'2026-03-27','2026-04-10','2026-04-04',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(96,23,7,1,'2026-04-30','2026-05-14','2026-05-13',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(97,23,8,2,'2026-06-03','2026-06-17','2026-06-21',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(98,24,5,2,'2026-01-19','2026-02-02','2026-02-05',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(99,24,6,3,'2026-02-22','2026-03-08','2026-02-28',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(100,24,7,1,'2026-03-28','2026-04-11','2026-04-08',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(101,24,8,2,'2026-05-01','2026-05-15','2026-05-17',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(102,24,9,3,'2026-06-04','2026-06-18','2026-06-09',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(103,25,6,3,'2026-01-20','2026-02-03','2026-01-24',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(104,25,7,1,'2026-02-23','2026-03-09','2026-03-04',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(105,25,8,2,'2026-03-29','2026-04-12','2026-04-12',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(106,25,9,3,'2026-05-02','2026-05-16','2026-05-21',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(107,25,10,1,'2026-06-05','2026-06-26','2026-06-13',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(108,26,7,1,'2026-01-21','2026-02-04','2026-01-28',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(109,26,8,2,'2026-02-24','2026-03-10','2026-03-08',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(110,27,8,2,'2026-01-13','2026-01-27','2026-01-23',3,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(111,27,9,3,'2026-02-16','2026-03-02','2026-03-03',1,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20'),(128,5,9,2,'2026-10-10','2026-10-24',NULL,2,'2026-12-19','LOST',0,NULL,'2026-12-19 11:08:20'),(129,9,8,3,'2026-11-24','2026-12-08',NULL,NULL,NULL,'ISSUED',0,NULL,'2026-12-19 11:08:20'),(130,10,5,1,'2026-12-19','2027-01-09',NULL,NULL,NULL,'ISSUED',1,NULL,'2026-12-19 11:08:20'),(131,19,6,2,'2026-12-19','2027-01-02',NULL,NULL,NULL,'ISSUED',0,NULL,'2026-12-19 11:08:20'),(132,16,10,3,'2026-12-19','2027-01-09',NULL,NULL,NULL,'ISSUED',0,NULL,'2026-12-19 11:08:20'),(133,3,7,1,'2026-11-29','2026-12-13','2026-12-19',2,NULL,'RETURNED',0,NULL,'2026-12-19 11:08:20');
/*!40000 ALTER TABLE `book_loans` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_loans_bi` BEFORE INSERT ON `book_loans` FOR EACH ROW BEGIN
  DECLARE v_copy_status VARCHAR(10);
  DECLARE v_user_status VARCHAR(10);
  DECLARE v_enrollment  VARCHAR(10);
  DECLARE v_max_books   TINYINT UNSIGNED;
  DECLARE v_block_limit DECIMAL(10,2);
  DECLARE v_open_loans  INT DEFAULT 0;
  DECLARE v_overdue     INT DEFAULT 0;
  DECLARE v_dues        DECIMAL(12,2) DEFAULT 0;

  IF NEW.status = 'ISSUED' THEN
    SELECT status INTO v_copy_status FROM book_copies WHERE copy_id = NEW.copy_id;
    IF v_copy_status IS NULL OR v_copy_status <> 'AVAILABLE' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy is not available for issue';
    END IF;

    SELECT u.status, s.enrollment_status, p.max_books, p.fine_block_limit
      INTO v_user_status, v_enrollment, v_max_books, v_block_limit
      FROM students s
      JOIN users u         ON u.user_id   = s.user_id
      JOIN loan_policies p ON p.policy_id = s.policy_id
     WHERE s.user_id = NEW.student_id;

    IF v_user_status IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown student';
    END IF;
    IF v_user_status <> 'ACTIVE' OR v_enrollment <> 'ENROLLED' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student account is not active / not enrolled';
    END IF;

    SELECT COUNT(*) INTO v_open_loans FROM book_loans
     WHERE student_id = NEW.student_id AND status = 'ISSUED';
    IF v_open_loans >= v_max_books THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Borrowing limit reached for this student';
    END IF;

    SELECT COUNT(*) INTO v_overdue FROM book_loans
     WHERE student_id = NEW.student_id AND status = 'ISSUED' AND due_date < CURDATE();
    IF v_overdue > 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student has overdue books - return them before borrowing';
    END IF;

    SELECT outstanding_balance INTO v_dues FROM user_accounts WHERE student_id = NEW.student_id;
    IF v_dues > v_block_limit THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Outstanding dues exceed the borrowing block limit';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_loans_ai` AFTER INSERT ON `book_loans` FOR EACH ROW BEGIN
  DECLARE v_book INT UNSIGNED;
  SELECT book_id INTO v_book FROM book_copies WHERE copy_id = NEW.copy_id;

  INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, loan_id, student_id)
  VALUES (NEW.issued_on, 'ISSUED', NEW.copy_id, v_book, NEW.loan_id, NEW.student_id);

  IF NEW.status = 'ISSUED' THEN
    UPDATE book_copies SET status = 'ISSUED' WHERE copy_id = NEW.copy_id;
  ELSEIF NEW.status = 'RETURNED' THEN          -- historical import
    INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, loan_id, student_id)
    VALUES (NEW.returned_on, 'RETURNED', NEW.copy_id, v_book, NEW.loan_id, NEW.student_id);
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_loans_bu` BEFORE UPDATE ON `book_loans` FOR EACH ROW BEGIN
  IF NEW.copy_id <> OLD.copy_id OR NEW.student_id <> OLD.student_id OR NEW.issued_on <> OLD.issued_on THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy, student and issue date of a loan cannot be changed';
  END IF;
  IF OLD.status <> 'ISSUED' THEN
    IF NEW.status <> OLD.status
       OR NOT (NEW.returned_on <=> OLD.returned_on)
       OR NOT (NEW.lost_on <=> OLD.lost_on) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Closed loans are immutable';
    END IF;
  ELSEIF NEW.status = 'RETURNED' AND NEW.returned_on < OLD.issued_on THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be before issue date';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_loans_au` AFTER UPDATE ON `book_loans` FOR EACH ROW BEGIN
  DECLARE v_book INT UNSIGNED;
  IF OLD.status = 'ISSUED' AND NEW.status = 'RETURNED' THEN
    SELECT book_id INTO v_book FROM book_copies WHERE copy_id = NEW.copy_id;
    UPDATE book_copies SET status = 'AVAILABLE' WHERE copy_id = NEW.copy_id AND status = 'ISSUED';
    INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, loan_id, student_id)
    VALUES (NEW.returned_on, 'RETURNED', NEW.copy_id, v_book, NEW.loan_id, NEW.student_id);
  ELSEIF OLD.status = 'ISSUED' AND NEW.status = 'LOST' THEN
    UPDATE book_copies SET status = 'LOST' WHERE copy_id = NEW.copy_id;   -- copy trigger writes the LOST ledger row
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `book_stock_ledger`
--

DROP TABLE IF EXISTS `book_stock_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book_stock_ledger` (
  `ledger_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `event_date` date NOT NULL,
  `event_type` enum('ACQUIRED','ISSUED','RETURNED','DAMAGED','REPAIRED','LOST','RECOVERED','WITHDRAWN') NOT NULL,
  `copy_id` int unsigned NOT NULL,
  `book_id` int unsigned NOT NULL COMMENT 'Denormalised from book_copies for fast analytics',
  `loan_id` bigint unsigned DEFAULT NULL,
  `student_id` int unsigned DEFAULT NULL,
  `value_amount` decimal(10,2) DEFAULT NULL COMMENT 'Purchase price (ACQUIRED) or replacement value (LOST / WITHDRAWN)',
  `notes` varchar(255) DEFAULT NULL,
  `recorded_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ledger_id`),
  KEY `ix_stock_ledger_date_type` (`event_date`,`event_type`),
  KEY `ix_stock_ledger_book_date` (`book_id`,`event_date`),
  KEY `ix_stock_ledger_copy` (`copy_id`),
  KEY `ix_stock_ledger_loan` (`loan_id`),
  CONSTRAINT `fk_stock_ledger_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`),
  CONSTRAINT `fk_stock_ledger_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`)
) ENGINE=InnoDB AUTO_INCREMENT=263 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Append-only book/copy movement ledger';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book_stock_ledger`
--

LOCK TABLES `book_stock_ledger` WRITE;
/*!40000 ALTER TABLE `book_stock_ledger` DISABLE KEYS */;
INSERT INTO `book_stock_ledger` VALUES (1,'2025-02-07','ACQUIRED',1,1,NULL,NULL,1080.00,'Accession ACC-0001','2026-12-19 11:08:20'),(2,'2025-02-10','ACQUIRED',2,1,NULL,NULL,1080.00,'Accession ACC-0002','2026-12-19 11:08:20'),(3,'2025-02-13','ACQUIRED',3,1,NULL,NULL,1080.00,'Accession ACC-0003','2026-12-19 11:08:20'),(4,'2025-02-24','ACQUIRED',4,2,NULL,NULL,765.00,'Accession ACC-0004','2026-12-19 11:08:20'),(5,'2025-02-27','ACQUIRED',5,2,NULL,NULL,765.00,'Accession ACC-0005','2026-12-19 11:08:20'),(6,'2025-03-13','ACQUIRED',6,3,NULL,NULL,1620.00,'Accession ACC-0006','2026-12-19 11:08:20'),(7,'2025-03-16','ACQUIRED',7,3,NULL,NULL,1620.00,'Accession ACC-0007','2026-12-19 11:08:20'),(8,'2025-03-19','ACQUIRED',8,3,NULL,NULL,1620.00,'Accession ACC-0008','2026-12-19 11:08:20'),(9,'2025-03-30','ACQUIRED',9,4,NULL,NULL,990.00,'Accession ACC-0009','2026-12-19 11:08:20'),(10,'2025-04-02','ACQUIRED',10,4,NULL,NULL,990.00,'Accession ACC-0010','2026-12-19 11:08:20'),(11,'2025-04-16','ACQUIRED',11,5,NULL,NULL,1350.00,'Accession ACC-0011','2026-12-19 11:08:20'),(12,'2025-04-19','ACQUIRED',12,5,NULL,NULL,1350.00,'Accession ACC-0012','2026-12-19 11:08:20'),(13,'2025-05-03','ACQUIRED',13,6,NULL,NULL,1170.00,'Accession ACC-0013','2026-12-19 11:08:20'),(14,'2025-05-20','ACQUIRED',14,7,NULL,NULL,3150.00,'Accession ACC-0014','2026-12-19 11:08:20'),(15,'2025-05-23','ACQUIRED',15,7,NULL,NULL,3150.00,'Accession ACC-0015','2026-12-19 11:08:20'),(16,'2025-06-06','ACQUIRED',16,8,NULL,NULL,810.00,'Accession ACC-0016','2026-12-19 11:08:20'),(17,'2025-06-23','ACQUIRED',17,9,NULL,NULL,1260.00,'Accession ACC-0017','2026-12-19 11:08:20'),(18,'2025-06-26','ACQUIRED',18,9,NULL,NULL,1260.00,'Accession ACC-0018','2026-12-19 11:08:20'),(19,'2025-07-10','ACQUIRED',19,10,NULL,NULL,630.00,'Accession ACC-0019','2026-12-19 11:08:20'),(20,'2025-07-27','ACQUIRED',20,11,NULL,NULL,540.00,'Accession ACC-0020','2026-12-19 11:08:20'),(21,'2025-07-30','ACQUIRED',21,11,NULL,NULL,540.00,'Accession ACC-0021','2026-12-19 11:08:20'),(22,'2025-08-13','ACQUIRED',22,12,NULL,NULL,450.00,'Accession ACC-0022','2026-12-19 11:08:20'),(23,'2025-08-30','ACQUIRED',23,13,NULL,NULL,720.00,'Accession ACC-0023','2026-12-19 11:08:20'),(24,'2025-09-02','ACQUIRED',24,13,NULL,NULL,720.00,'Accession ACC-0024','2026-12-19 11:08:20'),(25,'2025-09-05','ACQUIRED',25,13,NULL,NULL,720.00,'Accession ACC-0025','2026-12-19 11:08:20'),(26,'2025-09-16','ACQUIRED',26,14,NULL,NULL,585.00,'Accession ACC-0026','2026-12-19 11:08:20'),(27,'2025-09-19','ACQUIRED',27,14,NULL,NULL,585.00,'Accession ACC-0027','2026-12-19 11:08:20'),(28,'2026-01-14','ISSUED',1,1,1,6,NULL,NULL,'2026-12-19 11:08:20'),(29,'2026-01-26','RETURNED',1,1,1,6,NULL,NULL,'2026-12-19 11:08:20'),(30,'2026-02-17','ISSUED',1,1,2,7,NULL,NULL,'2026-12-19 11:08:20'),(31,'2026-03-06','RETURNED',1,1,2,7,NULL,NULL,'2026-12-19 11:08:20'),(32,'2026-03-23','ISSUED',1,1,3,8,NULL,NULL,'2026-12-19 11:08:20'),(33,'2026-03-29','RETURNED',1,1,3,8,NULL,NULL,'2026-12-19 11:08:20'),(34,'2026-04-26','ISSUED',1,1,4,9,NULL,NULL,'2026-12-19 11:08:20'),(35,'2026-05-07','RETURNED',1,1,4,9,NULL,NULL,'2026-12-19 11:08:20'),(36,'2026-05-30','ISSUED',1,1,5,10,NULL,NULL,'2026-12-19 11:08:20'),(37,'2026-06-15','RETURNED',1,1,5,10,NULL,NULL,'2026-12-19 11:08:20'),(38,'2026-07-03','ISSUED',1,1,6,11,NULL,NULL,'2026-12-19 11:08:20'),(39,'2026-07-08','RETURNED',1,1,6,11,NULL,NULL,'2026-12-19 11:08:20'),(40,'2026-08-06','ISSUED',1,1,7,4,NULL,NULL,'2026-12-19 11:08:20'),(41,'2026-08-16','RETURNED',1,1,7,4,NULL,NULL,'2026-12-19 11:08:20'),(42,'2026-09-09','ISSUED',1,1,8,5,NULL,NULL,'2026-12-19 11:08:20'),(43,'2026-09-24','RETURNED',1,1,8,5,NULL,NULL,'2026-12-19 11:08:20'),(44,'2026-10-13','ISSUED',1,1,9,6,NULL,NULL,'2026-12-19 11:08:20'),(45,'2026-10-17','RETURNED',1,1,9,6,NULL,NULL,'2026-12-19 11:08:20'),(46,'2026-01-15','ISSUED',2,1,10,7,NULL,NULL,'2026-12-19 11:08:20'),(47,'2026-01-30','RETURNED',2,1,10,7,NULL,NULL,'2026-12-19 11:08:20'),(48,'2026-02-18','ISSUED',2,1,11,8,NULL,NULL,'2026-12-19 11:08:20'),(49,'2026-02-22','RETURNED',2,1,11,8,NULL,NULL,'2026-12-19 11:08:20'),(50,'2026-03-24','ISSUED',2,1,12,9,NULL,NULL,'2026-12-19 11:08:20'),(51,'2026-04-02','RETURNED',2,1,12,9,NULL,NULL,'2026-12-19 11:08:20'),(52,'2026-04-27','ISSUED',2,1,13,10,NULL,NULL,'2026-12-19 11:08:20'),(53,'2026-05-11','RETURNED',2,1,13,10,NULL,NULL,'2026-12-19 11:08:20'),(54,'2026-05-31','ISSUED',2,1,14,11,NULL,NULL,'2026-12-19 11:08:20'),(55,'2026-06-19','RETURNED',2,1,14,11,NULL,NULL,'2026-12-19 11:08:20'),(56,'2026-07-04','ISSUED',2,1,15,4,NULL,NULL,'2026-12-19 11:08:20'),(57,'2026-07-12','RETURNED',2,1,15,4,NULL,NULL,'2026-12-19 11:08:20'),(58,'2026-08-07','ISSUED',2,1,16,5,NULL,NULL,'2026-12-19 11:08:20'),(59,'2026-08-20','RETURNED',2,1,16,5,NULL,NULL,'2026-12-19 11:08:20'),(60,'2026-09-10','ISSUED',2,1,17,6,NULL,NULL,'2026-12-19 11:08:20'),(61,'2026-09-28','RETURNED',2,1,17,6,NULL,NULL,'2026-12-19 11:08:20'),(62,'2026-10-14','ISSUED',2,1,18,7,NULL,NULL,'2026-12-19 11:08:20'),(63,'2026-10-21','RETURNED',2,1,18,7,NULL,NULL,'2026-12-19 11:08:20'),(64,'2026-01-16','ISSUED',3,1,19,8,NULL,NULL,'2026-12-19 11:08:20'),(65,'2026-02-03','RETURNED',3,1,19,8,NULL,NULL,'2026-12-19 11:08:20'),(66,'2026-02-19','ISSUED',3,1,20,9,NULL,NULL,'2026-12-19 11:08:20'),(67,'2026-02-26','RETURNED',3,1,20,9,NULL,NULL,'2026-12-19 11:08:20'),(68,'2026-03-25','ISSUED',3,1,21,10,NULL,NULL,'2026-12-19 11:08:20'),(69,'2026-04-06','RETURNED',3,1,21,10,NULL,NULL,'2026-12-19 11:08:20'),(70,'2026-04-28','ISSUED',3,1,22,11,NULL,NULL,'2026-12-19 11:08:20'),(71,'2026-05-15','RETURNED',3,1,22,11,NULL,NULL,'2026-12-19 11:08:20'),(72,'2026-06-01','ISSUED',3,1,23,4,NULL,NULL,'2026-12-19 11:08:20'),(73,'2026-06-07','RETURNED',3,1,23,4,NULL,NULL,'2026-12-19 11:08:20'),(74,'2026-07-05','ISSUED',3,1,24,5,NULL,NULL,'2026-12-19 11:08:20'),(75,'2026-07-16','RETURNED',3,1,24,5,NULL,NULL,'2026-12-19 11:08:20'),(76,'2026-08-08','ISSUED',3,1,25,6,NULL,NULL,'2026-12-19 11:08:20'),(77,'2026-08-24','RETURNED',3,1,25,6,NULL,NULL,'2026-12-19 11:08:20'),(78,'2026-09-11','ISSUED',3,1,26,7,NULL,NULL,'2026-12-19 11:08:20'),(79,'2026-09-16','RETURNED',3,1,26,7,NULL,NULL,'2026-12-19 11:08:20'),(80,'2026-10-15','ISSUED',3,1,27,8,NULL,NULL,'2026-12-19 11:08:20'),(81,'2026-10-25','RETURNED',3,1,27,8,NULL,NULL,'2026-12-19 11:08:20'),(82,'2026-01-17','ISSUED',4,2,28,9,NULL,NULL,'2026-12-19 11:08:20'),(83,'2026-01-22','RETURNED',4,2,28,9,NULL,NULL,'2026-12-19 11:08:20'),(84,'2026-02-20','ISSUED',4,2,29,10,NULL,NULL,'2026-12-19 11:08:20'),(85,'2026-03-02','RETURNED',4,2,29,10,NULL,NULL,'2026-12-19 11:08:20'),(86,'2026-03-26','ISSUED',4,2,30,11,NULL,NULL,'2026-12-19 11:08:20'),(87,'2026-04-10','RETURNED',4,2,30,11,NULL,NULL,'2026-12-19 11:08:20'),(88,'2026-01-18','ISSUED',5,2,31,10,NULL,NULL,'2026-12-19 11:08:20'),(89,'2026-01-26','RETURNED',5,2,31,10,NULL,NULL,'2026-12-19 11:08:20'),(90,'2026-02-21','ISSUED',5,2,32,11,NULL,NULL,'2026-12-19 11:08:20'),(91,'2026-03-06','RETURNED',5,2,32,11,NULL,NULL,'2026-12-19 11:08:20'),(92,'2026-03-27','ISSUED',5,2,33,4,NULL,NULL,'2026-12-19 11:08:20'),(93,'2026-04-14','RETURNED',5,2,33,4,NULL,NULL,'2026-12-19 11:08:20'),(94,'2026-01-19','ISSUED',6,3,34,11,NULL,NULL,'2026-12-19 11:08:20'),(95,'2026-01-30','RETURNED',6,3,34,11,NULL,NULL,'2026-12-19 11:08:20'),(96,'2026-02-22','ISSUED',6,3,35,4,NULL,NULL,'2026-12-19 11:08:20'),(97,'2026-03-10','RETURNED',6,3,35,4,NULL,NULL,'2026-12-19 11:08:20'),(98,'2026-03-28','ISSUED',6,3,36,5,NULL,NULL,'2026-12-19 11:08:20'),(99,'2026-04-02','RETURNED',6,3,36,5,NULL,NULL,'2026-12-19 11:08:20'),(100,'2026-05-01','ISSUED',6,3,37,6,NULL,NULL,'2026-12-19 11:08:20'),(101,'2026-05-11','RETURNED',6,3,37,6,NULL,NULL,'2026-12-19 11:08:20'),(102,'2026-06-04','ISSUED',6,3,38,7,NULL,NULL,'2026-12-19 11:08:20'),(103,'2026-06-19','RETURNED',6,3,38,7,NULL,NULL,'2026-12-19 11:08:20'),(104,'2026-07-08','ISSUED',6,3,39,8,NULL,NULL,'2026-12-19 11:08:20'),(105,'2026-07-12','RETURNED',6,3,39,8,NULL,NULL,'2026-12-19 11:08:20'),(106,'2026-08-11','ISSUED',6,3,40,9,NULL,NULL,'2026-12-19 11:08:20'),(107,'2026-08-20','RETURNED',6,3,40,9,NULL,NULL,'2026-12-19 11:08:20'),(108,'2026-09-14','ISSUED',6,3,41,10,NULL,NULL,'2026-12-19 11:08:20'),(109,'2026-09-28','RETURNED',6,3,41,10,NULL,NULL,'2026-12-19 11:08:20'),(110,'2026-01-20','ISSUED',7,3,42,4,NULL,NULL,'2026-12-19 11:08:20'),(111,'2026-02-03','RETURNED',7,3,42,4,NULL,NULL,'2026-12-19 11:08:20'),(112,'2026-02-23','ISSUED',7,3,43,5,NULL,NULL,'2026-12-19 11:08:20'),(113,'2026-03-14','RETURNED',7,3,43,5,NULL,NULL,'2026-12-19 11:08:20'),(114,'2026-03-29','ISSUED',7,3,44,6,NULL,NULL,'2026-12-19 11:08:20'),(115,'2026-04-06','RETURNED',7,3,44,6,NULL,NULL,'2026-12-19 11:08:20'),(116,'2026-05-02','ISSUED',7,3,45,7,NULL,NULL,'2026-12-19 11:08:20'),(117,'2026-05-15','RETURNED',7,3,45,7,NULL,NULL,'2026-12-19 11:08:20'),(118,'2026-06-05','ISSUED',7,3,46,8,NULL,NULL,'2026-12-19 11:08:20'),(119,'2026-06-23','RETURNED',7,3,46,8,NULL,NULL,'2026-12-19 11:08:20'),(120,'2026-07-09','ISSUED',7,3,47,9,NULL,NULL,'2026-12-19 11:08:20'),(121,'2026-07-16','RETURNED',7,3,47,9,NULL,NULL,'2026-12-19 11:08:20'),(122,'2026-08-12','ISSUED',7,3,48,10,NULL,NULL,'2026-12-19 11:08:20'),(123,'2026-08-24','RETURNED',7,3,48,10,NULL,NULL,'2026-12-19 11:08:20'),(124,'2026-09-15','ISSUED',7,3,49,11,NULL,NULL,'2026-12-19 11:08:20'),(125,'2026-10-02','RETURNED',7,3,49,11,NULL,NULL,'2026-12-19 11:08:20'),(126,'2026-01-21','ISSUED',8,3,50,5,NULL,NULL,'2026-12-19 11:08:20'),(127,'2026-02-07','RETURNED',8,3,50,5,NULL,NULL,'2026-12-19 11:08:20'),(128,'2026-02-24','ISSUED',8,3,51,6,NULL,NULL,'2026-12-19 11:08:20'),(129,'2026-03-02','RETURNED',8,3,51,6,NULL,NULL,'2026-12-19 11:08:20'),(130,'2026-03-30','ISSUED',8,3,52,7,NULL,NULL,'2026-12-19 11:08:20'),(131,'2026-04-10','RETURNED',8,3,52,7,NULL,NULL,'2026-12-19 11:08:20'),(132,'2026-05-03','ISSUED',8,3,53,8,NULL,NULL,'2026-12-19 11:08:20'),(133,'2026-05-19','RETURNED',8,3,53,8,NULL,NULL,'2026-12-19 11:08:20'),(134,'2026-06-06','ISSUED',8,3,54,9,NULL,NULL,'2026-12-19 11:08:20'),(135,'2026-06-11','RETURNED',8,3,54,9,NULL,NULL,'2026-12-19 11:08:20'),(136,'2026-07-10','ISSUED',8,3,55,10,NULL,NULL,'2026-12-19 11:08:20'),(137,'2026-07-20','RETURNED',8,3,55,10,NULL,NULL,'2026-12-19 11:08:20'),(138,'2026-08-13','ISSUED',8,3,56,11,NULL,NULL,'2026-12-19 11:08:20'),(139,'2026-08-28','RETURNED',8,3,56,11,NULL,NULL,'2026-12-19 11:08:20'),(140,'2026-09-16','ISSUED',8,3,57,4,NULL,NULL,'2026-12-19 11:08:20'),(141,'2026-09-20','RETURNED',8,3,57,4,NULL,NULL,'2026-12-19 11:08:20'),(142,'2026-01-13','ISSUED',9,4,58,6,NULL,NULL,'2026-12-19 11:08:20'),(143,'2026-01-17','RETURNED',9,4,58,6,NULL,NULL,'2026-12-19 11:08:20'),(144,'2026-01-14','ISSUED',10,4,59,7,NULL,NULL,'2026-12-19 11:08:20'),(145,'2026-01-21','RETURNED',10,4,59,7,NULL,NULL,'2026-12-19 11:08:20'),(146,'2026-01-15','ISSUED',11,5,60,8,NULL,NULL,'2026-12-19 11:08:20'),(147,'2026-01-25','RETURNED',11,5,60,8,NULL,NULL,'2026-12-19 11:08:20'),(148,'2026-02-18','ISSUED',11,5,61,9,NULL,NULL,'2026-12-19 11:08:20'),(149,'2026-03-05','RETURNED',11,5,61,9,NULL,NULL,'2026-12-19 11:08:20'),(150,'2026-03-24','ISSUED',11,5,62,10,NULL,NULL,'2026-12-19 11:08:20'),(151,'2026-03-28','RETURNED',11,5,62,10,NULL,NULL,'2026-12-19 11:08:20'),(152,'2026-04-27','ISSUED',11,5,63,11,NULL,NULL,'2026-12-19 11:08:20'),(153,'2026-05-06','RETURNED',11,5,63,11,NULL,NULL,'2026-12-19 11:08:20'),(154,'2026-05-31','ISSUED',11,5,64,4,NULL,NULL,'2026-12-19 11:08:20'),(155,'2026-06-14','RETURNED',11,5,64,4,NULL,NULL,'2026-12-19 11:08:20'),(156,'2026-07-04','ISSUED',11,5,65,5,NULL,NULL,'2026-12-19 11:08:20'),(157,'2026-07-23','RETURNED',11,5,65,5,NULL,NULL,'2026-12-19 11:08:20'),(158,'2026-01-16','ISSUED',12,5,66,9,NULL,NULL,'2026-12-19 11:08:20'),(159,'2026-01-29','RETURNED',12,5,66,9,NULL,NULL,'2026-12-19 11:08:20'),(160,'2026-02-19','ISSUED',12,5,67,10,NULL,NULL,'2026-12-19 11:08:20'),(161,'2026-03-09','RETURNED',12,5,67,10,NULL,NULL,'2026-12-19 11:08:20'),(162,'2026-03-25','ISSUED',12,5,68,11,NULL,NULL,'2026-12-19 11:08:20'),(163,'2026-04-01','RETURNED',12,5,68,11,NULL,NULL,'2026-12-19 11:08:20'),(164,'2026-04-28','ISSUED',12,5,69,4,NULL,NULL,'2026-12-19 11:08:20'),(165,'2026-05-10','RETURNED',12,5,69,4,NULL,NULL,'2026-12-19 11:08:20'),(166,'2026-06-01','ISSUED',12,5,70,5,NULL,NULL,'2026-12-19 11:08:20'),(167,'2026-06-18','RETURNED',12,5,70,5,NULL,NULL,'2026-12-19 11:08:20'),(168,'2026-07-05','ISSUED',12,5,71,6,NULL,NULL,'2026-12-19 11:08:20'),(169,'2026-07-11','RETURNED',12,5,71,6,NULL,NULL,'2026-12-19 11:08:20'),(170,'2026-01-20','ISSUED',16,8,72,5,NULL,NULL,'2026-12-19 11:08:20'),(171,'2026-01-29','RETURNED',16,8,72,5,NULL,NULL,'2026-12-19 11:08:20'),(172,'2026-02-23','ISSUED',16,8,73,6,NULL,NULL,'2026-12-19 11:08:20'),(173,'2026-03-09','RETURNED',16,8,73,6,NULL,NULL,'2026-12-19 11:08:20'),(174,'2026-01-21','ISSUED',17,9,74,6,NULL,NULL,'2026-12-19 11:08:20'),(175,'2026-02-02','RETURNED',17,9,74,6,NULL,NULL,'2026-12-19 11:08:20'),(176,'2026-02-24','ISSUED',17,9,75,7,NULL,NULL,'2026-12-19 11:08:20'),(177,'2026-03-13','RETURNED',17,9,75,7,NULL,NULL,'2026-12-19 11:08:20'),(178,'2026-03-30','ISSUED',17,9,76,8,NULL,NULL,'2026-12-19 11:08:20'),(179,'2026-04-05','RETURNED',17,9,76,8,NULL,NULL,'2026-12-19 11:08:20'),(180,'2026-05-03','ISSUED',17,9,77,9,NULL,NULL,'2026-12-19 11:08:20'),(181,'2026-05-14','RETURNED',17,9,77,9,NULL,NULL,'2026-12-19 11:08:20'),(182,'2026-06-06','ISSUED',17,9,78,10,NULL,NULL,'2026-12-19 11:08:20'),(183,'2026-06-22','RETURNED',17,9,78,10,NULL,NULL,'2026-12-19 11:08:20'),(184,'2026-07-10','ISSUED',17,9,79,11,NULL,NULL,'2026-12-19 11:08:20'),(185,'2026-07-15','RETURNED',17,9,79,11,NULL,NULL,'2026-12-19 11:08:20'),(186,'2026-08-13','ISSUED',17,9,80,4,NULL,NULL,'2026-12-19 11:08:20'),(187,'2026-08-23','RETURNED',17,9,80,4,NULL,NULL,'2026-12-19 11:08:20'),(188,'2026-01-13','ISSUED',18,9,81,7,NULL,NULL,'2026-12-19 11:08:20'),(189,'2026-01-28','RETURNED',18,9,81,7,NULL,NULL,'2026-12-19 11:08:20'),(190,'2026-02-16','ISSUED',18,9,82,8,NULL,NULL,'2026-12-19 11:08:20'),(191,'2026-02-20','RETURNED',18,9,82,8,NULL,NULL,'2026-12-19 11:08:20'),(192,'2026-03-22','ISSUED',18,9,83,9,NULL,NULL,'2026-12-19 11:08:20'),(193,'2026-03-31','RETURNED',18,9,83,9,NULL,NULL,'2026-12-19 11:08:20'),(194,'2026-04-25','ISSUED',18,9,84,10,NULL,NULL,'2026-12-19 11:08:20'),(195,'2026-05-09','RETURNED',18,9,84,10,NULL,NULL,'2026-12-19 11:08:20'),(196,'2026-05-29','ISSUED',18,9,85,11,NULL,NULL,'2026-12-19 11:08:20'),(197,'2026-06-17','RETURNED',18,9,85,11,NULL,NULL,'2026-12-19 11:08:20'),(198,'2026-07-02','ISSUED',18,9,86,4,NULL,NULL,'2026-12-19 11:08:20'),(199,'2026-07-10','RETURNED',18,9,86,4,NULL,NULL,'2026-12-19 11:08:20'),(200,'2026-08-05','ISSUED',18,9,87,5,NULL,NULL,'2026-12-19 11:08:20'),(201,'2026-08-18','RETURNED',18,9,87,5,NULL,NULL,'2026-12-19 11:08:20'),(202,'2026-01-14','ISSUED',19,10,88,8,NULL,NULL,'2026-12-19 11:08:20'),(203,'2026-02-01','RETURNED',19,10,88,8,NULL,NULL,'2026-12-19 11:08:20'),(204,'2026-01-17','ISSUED',22,12,89,11,NULL,NULL,'2026-12-19 11:08:20'),(205,'2026-01-28','RETURNED',22,12,89,11,NULL,NULL,'2026-12-19 11:08:20'),(206,'2026-02-20','ISSUED',22,12,90,4,NULL,NULL,'2026-12-19 11:08:20'),(207,'2026-03-08','RETURNED',22,12,90,4,NULL,NULL,'2026-12-19 11:08:20'),(208,'2026-03-26','ISSUED',22,12,91,5,NULL,NULL,'2026-12-19 11:08:20'),(209,'2026-03-31','RETURNED',22,12,91,5,NULL,NULL,'2026-12-19 11:08:20'),(210,'2026-04-29','ISSUED',22,12,92,6,NULL,NULL,'2026-12-19 11:08:20'),(211,'2026-05-09','RETURNED',22,12,92,6,NULL,NULL,'2026-12-19 11:08:20'),(212,'2026-01-18','ISSUED',23,13,93,4,NULL,NULL,'2026-12-19 11:08:20'),(213,'2026-02-01','RETURNED',23,13,93,4,NULL,NULL,'2026-12-19 11:08:20'),(214,'2026-02-21','ISSUED',23,13,94,5,NULL,NULL,'2026-12-19 11:08:20'),(215,'2026-03-12','RETURNED',23,13,94,5,NULL,NULL,'2026-12-19 11:08:20'),(216,'2026-03-27','ISSUED',23,13,95,6,NULL,NULL,'2026-12-19 11:08:20'),(217,'2026-04-04','RETURNED',23,13,95,6,NULL,NULL,'2026-12-19 11:08:20'),(218,'2026-04-30','ISSUED',23,13,96,7,NULL,NULL,'2026-12-19 11:08:20'),(219,'2026-05-13','RETURNED',23,13,96,7,NULL,NULL,'2026-12-19 11:08:20'),(220,'2026-06-03','ISSUED',23,13,97,8,NULL,NULL,'2026-12-19 11:08:20'),(221,'2026-06-21','RETURNED',23,13,97,8,NULL,NULL,'2026-12-19 11:08:20'),(222,'2026-01-19','ISSUED',24,13,98,5,NULL,NULL,'2026-12-19 11:08:20'),(223,'2026-02-05','RETURNED',24,13,98,5,NULL,NULL,'2026-12-19 11:08:20'),(224,'2026-02-22','ISSUED',24,13,99,6,NULL,NULL,'2026-12-19 11:08:20'),(225,'2026-02-28','RETURNED',24,13,99,6,NULL,NULL,'2026-12-19 11:08:20'),(226,'2026-03-28','ISSUED',24,13,100,7,NULL,NULL,'2026-12-19 11:08:20'),(227,'2026-04-08','RETURNED',24,13,100,7,NULL,NULL,'2026-12-19 11:08:20'),(228,'2026-05-01','ISSUED',24,13,101,8,NULL,NULL,'2026-12-19 11:08:20'),(229,'2026-05-17','RETURNED',24,13,101,8,NULL,NULL,'2026-12-19 11:08:20'),(230,'2026-06-04','ISSUED',24,13,102,9,NULL,NULL,'2026-12-19 11:08:20'),(231,'2026-06-09','RETURNED',24,13,102,9,NULL,NULL,'2026-12-19 11:08:20'),(232,'2026-01-20','ISSUED',25,13,103,6,NULL,NULL,'2026-12-19 11:08:20'),(233,'2026-01-24','RETURNED',25,13,103,6,NULL,NULL,'2026-12-19 11:08:20'),(234,'2026-02-23','ISSUED',25,13,104,7,NULL,NULL,'2026-12-19 11:08:20'),(235,'2026-03-04','RETURNED',25,13,104,7,NULL,NULL,'2026-12-19 11:08:20'),(236,'2026-03-29','ISSUED',25,13,105,8,NULL,NULL,'2026-12-19 11:08:20'),(237,'2026-04-12','RETURNED',25,13,105,8,NULL,NULL,'2026-12-19 11:08:20'),(238,'2026-05-02','ISSUED',25,13,106,9,NULL,NULL,'2026-12-19 11:08:20'),(239,'2026-05-21','RETURNED',25,13,106,9,NULL,NULL,'2026-12-19 11:08:20'),(240,'2026-06-05','ISSUED',25,13,107,10,NULL,NULL,'2026-12-19 11:08:20'),(241,'2026-06-13','RETURNED',25,13,107,10,NULL,NULL,'2026-12-19 11:08:20'),(242,'2026-01-21','ISSUED',26,14,108,7,NULL,NULL,'2026-12-19 11:08:20'),(243,'2026-01-28','RETURNED',26,14,108,7,NULL,NULL,'2026-12-19 11:08:20'),(244,'2026-02-24','ISSUED',26,14,109,8,NULL,NULL,'2026-12-19 11:08:20'),(245,'2026-03-08','RETURNED',26,14,109,8,NULL,NULL,'2026-12-19 11:08:20'),(246,'2026-01-13','ISSUED',27,14,110,8,NULL,NULL,'2026-12-19 11:08:20'),(247,'2026-01-23','RETURNED',27,14,110,8,NULL,NULL,'2026-12-19 11:08:20'),(248,'2026-02-16','ISSUED',27,14,111,9,NULL,NULL,'2026-12-19 11:08:20'),(249,'2026-03-03','RETURNED',27,14,111,9,NULL,NULL,'2026-12-19 11:08:20'),(250,'2026-10-10','ISSUED',5,2,128,9,NULL,NULL,'2026-12-19 11:08:20'),(251,'2026-12-19','LOST',5,2,NULL,NULL,850.00,'Accession ACC-0005','2026-12-19 11:08:20'),(252,'2026-11-24','ISSUED',9,4,129,8,NULL,NULL,'2026-12-19 11:08:20'),(253,'2026-12-19','ISSUED',10,4,130,5,NULL,NULL,'2026-12-19 11:08:20'),(254,'2026-12-19','ISSUED',19,10,131,6,NULL,NULL,'2026-12-19 11:08:20'),(255,'2026-12-19','ISSUED',16,8,132,10,NULL,NULL,'2026-12-19 11:08:20'),(256,'2026-11-29','ISSUED',3,1,133,7,NULL,NULL,'2026-12-19 11:08:20'),(257,'2026-12-19','RETURNED',3,1,133,7,NULL,NULL,'2026-12-19 11:08:20'),(258,'2026-12-19','DAMAGED',3,1,NULL,NULL,NULL,'Accession ACC-0003','2026-12-19 11:08:20'),(259,'2026-12-19','REPAIRED',3,1,NULL,NULL,NULL,'Accession ACC-0003','2026-12-19 11:08:20'),(260,'2026-12-19','WITHDRAWN',27,14,NULL,NULL,650.00,'Accession ACC-0027','2026-12-19 11:08:20'),(261,'2026-12-19','DAMAGED',21,11,NULL,NULL,NULL,'Accession ACC-0021','2026-12-19 11:08:20'),(262,'2026-12-19','ACQUIRED',32,15,NULL,NULL,NULL,'Accession BK000015-001','2026-12-19 12:05:53');
/*!40000 ALTER TABLE `book_stock_ledger` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_stock_ledger_bu` BEFORE UPDATE ON `book_stock_ledger` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'book_stock_ledger is append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_book_stock_ledger_bd` BEFORE DELETE ON `book_stock_ledger` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'book_stock_ledger is append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `books`
--

DROP TABLE IF EXISTS `books`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `books` (
  `book_id` int unsigned NOT NULL AUTO_INCREMENT,
  `isbn` varchar(17) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `subtitle` varchar(255) DEFAULT NULL,
  `edition` varchar(30) DEFAULT NULL,
  `publisher_id` int unsigned DEFAULT NULL,
  `category_id` smallint unsigned NOT NULL,
  `publication_year` smallint unsigned DEFAULT NULL,
  `language_code` char(2) NOT NULL DEFAULT 'en',
  `pages` smallint unsigned DEFAULT NULL,
  `list_price` decimal(10,2) NOT NULL COMMENT 'Replacement value; basis for lost-book fine and overdue-fine cap',
  `description` text,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`book_id`),
  UNIQUE KEY `uq_books_isbn` (`isbn`),
  KEY `ix_books_category` (`category_id`),
  KEY `ix_books_publisher` (`publisher_id`),
  KEY `ix_books_title` (`title`),
  FULLTEXT KEY `ft_books_search` (`title`,`subtitle`),
  CONSTRAINT `fk_books_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`),
  CONSTRAINT `fk_books_publisher` FOREIGN KEY (`publisher_id`) REFERENCES `publishers` (`publisher_id`),
  CONSTRAINT `ck_books_price` CHECK ((`list_price` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `books`
--

LOCK TABLES `books` WRITE;
/*!40000 ALTER TABLE `books` DISABLE KEYS */;
INSERT INTO `books` VALUES (1,'9780132350884','Clean Code',NULL,NULL,1,2,2008,'en',464,1200.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(2,'9780131103627','The C Programming Language',NULL,'2nd',1,2,1988,'en',272,850.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(3,'9780262046305','Introduction to Algorithms',NULL,'4th',2,2,2022,'en',1312,1800.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(4,'9780201633610','Design Patterns',NULL,NULL,3,2,1994,'en',416,1100.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(5,'9780134685991','Effective Java',NULL,'3rd',3,2,2018,'en',412,1500.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(6,'9780134494166','Clean Architecture',NULL,NULL,1,2,2017,'en',432,1300.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(7,'9780521809269','The Art of Electronics',NULL,'3rd',5,3,2015,'en',1192,3500.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(8,'9780262510875','Structure and Interpretation of Computer Programs',NULL,'2nd',2,2,1996,'en',657,900.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(9,'9780135957059','The Pragmatic Programmer',NULL,'20th Anniversary',6,2,2019,'en',352,1400.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(10,'9780201835953','The Mythical Man-Month',NULL,'Anniversary',3,2,1995,'en',336,700.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(11,'9780374533557','Thinking, Fast and Slow',NULL,NULL,7,6,2011,'en',499,600.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(12,'9780804139298','Zero to One',NULL,NULL,8,6,2014,'en',224,500.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(13,NULL,'Higher Engineering Mathematics',NULL,'44th',9,5,2017,'en',1300,800.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(14,NULL,'Engineering Mechanics',NULL,NULL,10,4,1956,'en',520,650.00,NULL,1,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(15,'9780321573513','Algorithms (4th Edition)',NULL,NULL,NULL,6,NULL,'en',NULL,7200.00,NULL,1,'2026-12-19 12:05:53','2026-12-19 12:05:53');
/*!40000 ALTER TABLE `books` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `category_id` smallint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `parent_category_id` smallint unsigned DEFAULT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uq_categories_name` (`name`),
  KEY `ix_categories_parent` (`parent_category_id`),
  CONSTRAINT `fk_categories_parent` FOREIGN KEY (`parent_category_id`) REFERENCES `categories` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Subject classification, optional one-level-up hierarchy';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Engineering',NULL),(2,'Computer Science',1),(3,'Electronics',1),(4,'Mechanical',1),(5,'Mathematics',NULL),(6,'Management',NULL);
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `damage_reports`
--

DROP TABLE IF EXISTS `damage_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `damage_reports` (
  `damage_id` int unsigned NOT NULL AUTO_INCREMENT,
  `copy_id` int unsigned NOT NULL,
  `loan_id` bigint unsigned DEFAULT NULL COMMENT 'Loan during which the damage was found (NULL = found on shelf)',
  `reported_by` int unsigned NOT NULL,
  `reported_on` date NOT NULL,
  `severity` enum('MINOR','MODERATE','SEVERE','UNUSABLE') NOT NULL,
  `description` varchar(500) NOT NULL,
  `repair_cost` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'Estimated, later replaced by actual cost (library expense)',
  `student_charge` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'Amount charged to the borrower (becomes a DAMAGE fine)',
  `resolution` enum('OPEN','REPAIRED','WRITTEN_OFF') NOT NULL DEFAULT 'OPEN',
  `resolved_on` date DEFAULT NULL,
  PRIMARY KEY (`damage_id`),
  KEY `ix_damage_copy` (`copy_id`),
  KEY `ix_damage_loan` (`loan_id`),
  KEY `ix_damage_reported_on` (`reported_on`),
  KEY `ix_damage_reporter` (`reported_by`),
  CONSTRAINT `fk_damage_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`),
  CONSTRAINT `fk_damage_loan` FOREIGN KEY (`loan_id`) REFERENCES `book_loans` (`loan_id`),
  CONSTRAINT `fk_damage_reporter` FOREIGN KEY (`reported_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `ck_damage_amounts` CHECK (((`repair_cost` >= 0) and (`student_charge` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `damage_reports`
--

LOCK TABLES `damage_reports` WRITE;
/*!40000 ALTER TABLE `damage_reports` DISABLE KEYS */;
INSERT INTO `damage_reports` VALUES (1,3,133,2,'2026-12-19','MODERATE','Coffee spill - pages 120-160 stained and warped',180.00,150.00,'REPAIRED','2026-12-19'),(2,27,NULL,1,'2026-12-19','UNUSABLE','Water damage - binding and pages destroyed',0.00,0.00,'WRITTEN_OFF','2026-12-19'),(3,21,NULL,3,'2026-12-19','MINOR','Loose cover - needs re-binding',60.00,0.00,'OPEN',NULL);
/*!40000 ALTER TABLE `damage_reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `department_id` smallint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(10) NOT NULL,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`department_id`),
  UNIQUE KEY `uq_departments_code` (`code`),
  UNIQUE KEY `uq_departments_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='College departments (students belong to one)';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
INSERT INTO `departments` VALUES (1,'CSE','Computer Science and Engineering'),(2,'ECE','Electronics and Communication Engineering'),(3,'MECH','Mechanical Engineering'),(4,'CIVIL','Civil Engineering'),(5,'MBA','Master of Business Administration');
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fine_payments`
--

DROP TABLE IF EXISTS `fine_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fine_payments` (
  `payment_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `fine_id` bigint unsigned NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `paid_on` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `method` enum('CASH','UPI','CARD','NET_BANKING','DEMAND_DRAFT') NOT NULL,
  `reference_no` varchar(60) DEFAULT NULL COMMENT 'UPI/bank transaction reference',
  `receipt_no` varchar(30) DEFAULT NULL,
  `received_by` int unsigned NOT NULL,
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `uq_payments_receipt` (`receipt_no`),
  KEY `ix_payments_fine` (`fine_id`),
  KEY `ix_payments_paid_on` (`paid_on`),
  KEY `ix_payments_received_by` (`received_by`),
  CONSTRAINT `fk_payments_by` FOREIGN KEY (`received_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `fk_payments_fine` FOREIGN KEY (`fine_id`) REFERENCES `fines` (`fine_id`),
  CONSTRAINT `ck_payments_amount` CHECK ((`amount` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Append-only: payments are never edited or deleted (receipt_no is set once)';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fine_payments`
--

LOCK TABLES `fine_payments` WRITE;
/*!40000 ALTER TABLE `fine_payments` DISABLE KEYS */;
INSERT INTO `fine_payments` VALUES (1,18,2.00,'2026-01-28 11:30:00','CARD','TXN00000018','RCT-202601-000001',3),(2,3,2.00,'2026-02-02 11:30:00','NET_BANKING','TXN00000003','RCT-202602-000002',2),(3,19,4.00,'2026-02-02 11:30:00','NET_BANKING','TXN00000019','RCT-202602-000003',1),(4,12,6.00,'2026-02-07 11:30:00','CASH',NULL,'RCT-202602-000004',2),(5,23,6.00,'2026-02-10 11:30:00','NET_BANKING','TXN00000023','RCT-202602-000005',3),(6,26,2.00,'2026-03-05 11:30:00','CARD','TXN00000026','RCT-202603-000006',1),(7,1,6.00,'2026-03-07 11:30:00','UPI','TXN00000001','RCT-202603-000007',2),(8,14,1.00,'2026-03-07 11:30:00','CARD','TXN00000014','RCT-202603-000008',3),(9,8,4.00,'2026-03-12 11:30:00','CASH',NULL,'RCT-202603-000009',1),(10,21,10.00,'2026-03-15 11:30:00','UPI','TXN00000021','RCT-202603-000010',3),(11,17,6.00,'2026-03-18 11:30:00','UPI','TXN00000017','RCT-202603-000011',3),(12,7,8.00,'2026-04-15 11:30:00','NET_BANKING','TXN00000007','RCT-202604-000012',1),(13,24,2.00,'2026-05-17 11:30:00','CASH',NULL,'RCT-202605-000013',3),(14,13,4.00,'2026-05-20 11:30:00','UPI','TXN00000013','RCT-202605-000014',2),(15,9,1.00,'2026-06-22 11:30:00','UPI','TXN00000009','RCT-202606-000015',1),(16,16,6.00,'2026-06-22 11:30:00','CASH',NULL,'RCT-202606-000016',1),(17,22,8.00,'2026-06-25 11:30:00','CARD','TXN00000022','RCT-202606-000017',3),(18,11,8.00,'2026-06-28 11:30:00','NET_BANKING','TXN00000011','RCT-202606-000018',2),(19,6,4.00,'2026-08-24 11:30:00','CARD','TXN00000006','RCT-202608-000019',3),(20,2,2.00,'2026-09-26 11:30:00','CARD','TXN00000002','RCT-202609-000020',2),(21,4,4.00,'2026-10-02 11:30:00','CASH',NULL,'RCT-202610-000021',3),(32,32,500.00,'2026-12-19 11:08:20','UPI','UPI-DEMO-0001','RCT-202612-000032',3),(33,34,150.00,'2026-12-19 11:08:20','CASH',NULL,'RCT-202612-000033',3);
/*!40000 ALTER TABLE `fine_payments` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fine_payments_bi` BEFORE INSERT ON `fine_payments` FOR EACH ROW BEGIN
  DECLARE v_outstanding DECIMAL(10,2);
  SELECT outstanding_amount INTO v_outstanding FROM fines WHERE fine_id = NEW.fine_id;
  IF v_outstanding IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine not found';
  END IF;
  IF NEW.amount > v_outstanding THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment exceeds the outstanding amount of the fine';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fine_payments_ai` AFTER INSERT ON `fine_payments` FOR EACH ROW BEGIN
  DECLARE v_student INT UNSIGNED;
  DECLARE v_type    VARCHAR(10);
  DECLARE v_acc     INT UNSIGNED;
  DECLARE v_bal     DECIMAL(12,2);

  SELECT student_id, fine_type INTO v_student, v_type FROM fines WHERE fine_id = NEW.fine_id;

  UPDATE fines SET paid_amount = paid_amount + NEW.amount WHERE fine_id = NEW.fine_id;  -- status recomputed by trg_fines_bu
  UPDATE user_accounts SET total_paid = total_paid + NEW.amount WHERE student_id = v_student;
  SELECT account_id, outstanding_balance INTO v_acc, v_bal FROM user_accounts WHERE student_id = v_student;

  INSERT INTO account_ledger (account_id, entry_date, entry_type, debit_amount, credit_amount,
                              balance_after, fine_id, payment_id, description)
  VALUES (v_acc, NEW.paid_on, 'PAYMENT', 0, NEW.amount, v_bal, NEW.fine_id, NEW.payment_id,
          CONCAT('Payment (', NEW.method, ') on fine #', NEW.fine_id));

  INSERT INTO library_ledger (entry_date, entry_type, direction, amount, payment_id, description)
  VALUES (NEW.paid_on,
          CASE v_type WHEN 'OVERDUE'   THEN 'FINE_COLLECTION'
                      WHEN 'DAMAGE'    THEN 'DAMAGE_RECOVERY'
                      WHEN 'LOST_BOOK' THEN 'LOST_BOOK_RECOVERY'
                      ELSE 'OTHER_INCOME' END,
          'CREDIT', NEW.amount, NEW.payment_id,
          CONCAT(v_type, ' fine #', NEW.fine_id, ' paid by ', NEW.method));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fine_payments_bu` BEFORE UPDATE ON `fine_payments` FOR EACH ROW BEGIN
  -- the only permitted change: stamping the receipt number once
  IF NOT (OLD.receipt_no IS NULL AND NEW.receipt_no IS NOT NULL
          AND NEW.fine_id = OLD.fine_id AND NEW.amount = OLD.amount
          AND NEW.paid_on = OLD.paid_on AND NEW.method = OLD.method) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payments are append-only';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fine_payments_bd` BEFORE DELETE ON `fine_payments` FOR EACH ROW BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payments are append-only';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `fines`
--

DROP TABLE IF EXISTS `fines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fines` (
  `fine_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int unsigned NOT NULL,
  `loan_id` bigint unsigned DEFAULT NULL,
  `damage_id` int unsigned DEFAULT NULL,
  `fine_type` enum('OVERDUE','DAMAGE','LOST_BOOK','OTHER') NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `paid_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `waived_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `outstanding_amount` decimal(10,2) GENERATED ALWAYS AS (((`amount` - `paid_amount`) - `waived_amount`)) STORED,
  `status` enum('PENDING','PARTIALLY_PAID','PAID','WAIVED') NOT NULL DEFAULT 'PENDING',
  `overdue_days` smallint unsigned DEFAULT NULL,
  `assessed_on` date NOT NULL,
  `assessed_by` int unsigned DEFAULT NULL,
  `waive_reason` varchar(255) DEFAULT NULL,
  `waived_by` int unsigned DEFAULT NULL,
  `waived_on` date DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `uniq_loan_fine` varchar(40) GENERATED ALWAYS AS (if(((`loan_id` is not null) and (`fine_type` in (_utf8mb4'OVERDUE',_utf8mb4'LOST_BOOK'))),concat(`loan_id`,_utf8mb4':',`fine_type`),NULL)) STORED,
  PRIMARY KEY (`fine_id`),
  UNIQUE KEY `uq_fines_loan_type` (`uniq_loan_fine`),
  UNIQUE KEY `uq_fines_damage` (`damage_id`),
  KEY `ix_fines_student_status` (`student_id`,`status`),
  KEY `ix_fines_loan` (`loan_id`),
  KEY `ix_fines_assessed_on` (`assessed_on`),
  KEY `ix_fines_assessed_by` (`assessed_by`),
  KEY `ix_fines_waived_by` (`waived_by`),
  CONSTRAINT `fk_fines_assessed_by` FOREIGN KEY (`assessed_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `fk_fines_damage` FOREIGN KEY (`damage_id`) REFERENCES `damage_reports` (`damage_id`),
  CONSTRAINT `fk_fines_loan` FOREIGN KEY (`loan_id`) REFERENCES `book_loans` (`loan_id`),
  CONSTRAINT `fk_fines_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`user_id`),
  CONSTRAINT `fk_fines_waived_by` FOREIGN KEY (`waived_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `ck_fines_amount` CHECK (((`amount` > 0) and (`paid_amount` >= 0) and (`waived_amount` >= 0))),
  CONSTRAINT `ck_fines_balance` CHECK (((`paid_amount` + `waived_amount`) <= `amount`)),
  CONSTRAINT `ck_fines_damage_ref` CHECK (((`fine_type` <> _latin1'DAMAGE') or (`damage_id` is not null)))
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fines`
--

LOCK TABLES `fines` WRITE;
/*!40000 ALTER TABLE `fines` DISABLE KEYS */;
INSERT INTO `fines` (`fine_id`, `student_id`, `loan_id`, `damage_id`, `fine_type`, `amount`, `paid_amount`, `waived_amount`, `status`, `overdue_days`, `assessed_on`, `assessed_by`, `waive_reason`, `waived_by`, `waived_on`, `notes`, `created_at`) VALUES (1,7,2,NULL,'OVERDUE',6.00,6.00,0.00,'PAID',3,'2026-03-06',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(2,5,8,NULL,'OVERDUE',2.00,2.00,0.00,'PAID',1,'2026-09-24',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(3,7,10,NULL,'OVERDUE',2.00,2.00,0.00,'PAID',1,'2026-01-30',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(4,6,17,NULL,'OVERDUE',8.00,4.00,0.00,'PARTIALLY_PAID',4,'2026-09-28',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(5,8,19,NULL,'OVERDUE',8.00,0.00,8.00,'WAIVED',4,'2026-02-03',3,'Student hospitalised during due period',1,'2026-12-19',NULL,'2026-12-19 11:08:20'),(6,6,25,NULL,'OVERDUE',4.00,4.00,0.00,'PAID',2,'2026-08-24',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(7,4,33,NULL,'OVERDUE',8.00,8.00,0.00,'PAID',4,'2026-04-14',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(8,4,35,NULL,'OVERDUE',4.00,4.00,0.00,'PAID',2,'2026-03-10',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(9,7,38,NULL,'OVERDUE',2.00,1.00,0.00,'PARTIALLY_PAID',1,'2026-06-19',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(10,5,43,NULL,'OVERDUE',10.00,0.00,0.00,'PENDING',5,'2026-03-14',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(11,8,46,NULL,'OVERDUE',8.00,8.00,0.00,'PAID',4,'2026-06-23',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(12,5,50,NULL,'OVERDUE',6.00,6.00,0.00,'PAID',3,'2026-02-07',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(13,8,53,NULL,'OVERDUE',4.00,4.00,0.00,'PAID',2,'2026-05-19',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(14,9,61,NULL,'OVERDUE',2.00,1.00,0.00,'PARTIALLY_PAID',1,'2026-03-05',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(15,5,65,NULL,'OVERDUE',10.00,0.00,0.00,'PENDING',5,'2026-07-23',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(16,5,70,NULL,'OVERDUE',6.00,6.00,0.00,'PAID',3,'2026-06-18',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(17,7,75,NULL,'OVERDUE',6.00,6.00,0.00,'PAID',3,'2026-03-13',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(18,7,81,NULL,'OVERDUE',2.00,2.00,0.00,'PAID',1,'2026-01-28',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(19,8,88,NULL,'OVERDUE',8.00,4.00,0.00,'PARTIALLY_PAID',4,'2026-02-01',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(20,4,90,NULL,'OVERDUE',4.00,0.00,0.00,'PENDING',2,'2026-03-08',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(21,5,94,NULL,'OVERDUE',10.00,10.00,0.00,'PAID',5,'2026-03-12',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(22,8,97,NULL,'OVERDUE',8.00,8.00,0.00,'PAID',4,'2026-06-21',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(23,5,98,NULL,'OVERDUE',6.00,6.00,0.00,'PAID',3,'2026-02-05',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(24,8,101,NULL,'OVERDUE',4.00,2.00,0.00,'PARTIALLY_PAID',2,'2026-05-17',3,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(25,9,106,NULL,'OVERDUE',10.00,0.00,0.00,'PENDING',5,'2026-05-21',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(26,9,111,NULL,'OVERDUE',2.00,2.00,0.00,'PAID',1,'2026-03-03',1,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(32,9,128,NULL,'LOST_BOOK',950.00,500.00,0.00,'PARTIALLY_PAID',NULL,'2026-12-19',2,NULL,NULL,NULL,'Replacement value 850.00 + processing fee 100.00','2026-12-19 11:08:20'),(33,7,133,NULL,'OVERDUE',12.00,0.00,0.00,'PENDING',6,'2026-12-19',2,NULL,NULL,NULL,NULL,'2026-12-19 11:08:20'),(34,7,133,1,'DAMAGE',150.00,150.00,0.00,'PAID',NULL,'2026-12-19',2,NULL,NULL,NULL,'MODERATE damage: Coffee spill - pages 120-160 stained and warped','2026-12-19 11:08:20');
/*!40000 ALTER TABLE `fines` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fines_bi` BEFORE INSERT ON `fines` FOR EACH ROW BEGIN
  DECLARE v_loan_student INT UNSIGNED;
  IF NEW.paid_amount <> 0 OR NEW.waived_amount <> 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'New fines must start with nothing paid or waived';
  END IF;
  IF NEW.loan_id IS NOT NULL THEN
    SELECT student_id INTO v_loan_student FROM book_loans WHERE loan_id = NEW.loan_id;
    IF v_loan_student IS NULL OR v_loan_student <> NEW.student_id THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine student does not match the loan borrower';
    END IF;
  END IF;
  SET NEW.status = 'PENDING';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fines_ai` AFTER INSERT ON `fines` FOR EACH ROW BEGIN
  DECLARE v_acc INT UNSIGNED;
  DECLARE v_bal DECIMAL(12,2);

  UPDATE user_accounts SET total_fined = total_fined + NEW.amount WHERE student_id = NEW.student_id;
  SELECT account_id, outstanding_balance INTO v_acc, v_bal FROM user_accounts WHERE student_id = NEW.student_id;

  INSERT INTO account_ledger (account_id, entry_date, entry_type, debit_amount, credit_amount,
                              balance_after, fine_id, description)
  VALUES (v_acc, CAST(NEW.assessed_on AS DATETIME), 'FINE_CHARGE', NEW.amount, 0,
          v_bal, NEW.fine_id, CONCAT(NEW.fine_type, ' fine #', NEW.fine_id));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fines_bu` BEFORE UPDATE ON `fines` FOR EACH ROW BEGIN
  IF NEW.amount <> OLD.amount OR NEW.student_id <> OLD.student_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine amount / student cannot be changed - waive and re-raise instead';
  END IF;
  IF NEW.paid_amount < OLD.paid_amount OR NEW.waived_amount < OLD.waived_amount THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paid / waived amounts can only increase';
  END IF;
  SET NEW.status = CASE
    WHEN NEW.amount - NEW.paid_amount - NEW.waived_amount <= 0
         THEN IF(NEW.paid_amount > 0, 'PAID', 'WAIVED')
    WHEN NEW.paid_amount > 0 THEN 'PARTIALLY_PAID'
    ELSE 'PENDING'
  END;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_fines_au` AFTER UPDATE ON `fines` FOR EACH ROW BEGIN
  DECLARE v_delta DECIMAL(10,2);
  DECLARE v_acc INT UNSIGNED;
  DECLARE v_bal DECIMAL(12,2);

  IF NEW.waived_amount > OLD.waived_amount THEN
    SET v_delta = NEW.waived_amount - OLD.waived_amount;
    UPDATE user_accounts SET total_waived = total_waived + v_delta WHERE student_id = NEW.student_id;
    SELECT account_id, outstanding_balance INTO v_acc, v_bal FROM user_accounts WHERE student_id = NEW.student_id;

    INSERT INTO account_ledger (account_id, entry_date, entry_type, debit_amount, credit_amount,
                                balance_after, fine_id, description)
    VALUES (v_acc, CAST(COALESCE(NEW.waived_on, CURDATE()) AS DATETIME), 'WAIVER', 0, v_delta,
            v_bal, NEW.fine_id, CONCAT('Waiver on fine #', NEW.fine_id, ': ', COALESCE(NEW.waive_reason, '')));
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `librarians`
--

DROP TABLE IF EXISTS `librarians`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `librarians` (
  `user_id` int unsigned NOT NULL,
  `user_type` varchar(10) NOT NULL DEFAULT 'LIBRARIAN',
  `employee_code` varchar(20) NOT NULL,
  `designation` enum('HEAD_LIBRARIAN','ASSISTANT_LIBRARIAN','LIBRARY_CLERK') NOT NULL DEFAULT 'LIBRARY_CLERK',
  `can_waive_fines` tinyint(1) NOT NULL DEFAULT '0',
  `joined_on` date NOT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_librarians_code` (`employee_code`),
  KEY `fk_librarians_user` (`user_id`,`user_type`),
  CONSTRAINT `fk_librarians_user` FOREIGN KEY (`user_id`, `user_type`) REFERENCES `users` (`user_id`, `user_type`),
  CONSTRAINT `ck_librarians_type` CHECK ((`user_type` = _latin1'LIBRARIAN'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `librarians`
--

LOCK TABLES `librarians` WRITE;
/*!40000 ALTER TABLE `librarians` DISABLE KEYS */;
INSERT INTO `librarians` VALUES (1,'LIBRARIAN','LIB-001','HEAD_LIBRARIAN',1,'2015-06-01'),(2,'LIBRARIAN','LIB-002','ASSISTANT_LIBRARIAN',0,'2019-08-12'),(3,'LIBRARIAN','LIB-003','LIBRARY_CLERK',0,'2022-01-17');
/*!40000 ALTER TABLE `librarians` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `library_account`
--

DROP TABLE IF EXISTS `library_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `library_account` (
  `account_id` tinyint unsigned NOT NULL,
  `name` varchar(80) NOT NULL,
  `opening_balance` decimal(14,2) NOT NULL DEFAULT '0.00',
  `current_balance` decimal(14,2) NOT NULL DEFAULT '0.00',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`account_id`),
  CONSTRAINT `ck_library_account_single` CHECK ((`account_id` = 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Single-row consolidated library account; balance maintained by trigger on library_ledger';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `library_account`
--

LOCK TABLES `library_account` WRITE;
/*!40000 ALTER TABLE `library_account` DISABLE KEYS */;
INSERT INTO `library_account` VALUES (1,'Consolidated Library Account',0.00,119966.00,'2026-12-19 11:08:20');
/*!40000 ALTER TABLE `library_account` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `library_ledger`
--

DROP TABLE IF EXISTS `library_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `library_ledger` (
  `entry_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `entry_date` datetime NOT NULL,
  `entry_type` enum('FINE_COLLECTION','DAMAGE_RECOVERY','LOST_BOOK_RECOVERY','OTHER_INCOME','BOOK_PURCHASE','REPAIR_EXPENSE','OTHER_EXPENSE') NOT NULL,
  `direction` enum('CREDIT','DEBIT') NOT NULL COMMENT 'CREDIT = money in, DEBIT = money out',
  `amount` decimal(12,2) NOT NULL,
  `balance_after` decimal(14,2) NOT NULL,
  `payment_id` bigint unsigned DEFAULT NULL,
  `copy_id` int unsigned DEFAULT NULL,
  `damage_id` int unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`entry_id`),
  KEY `ix_library_ledger_date` (`entry_date`,`entry_type`),
  KEY `ix_library_ledger_payment` (`payment_id`),
  KEY `ix_library_ledger_copy` (`copy_id`),
  KEY `ix_library_ledger_damage` (`damage_id`),
  CONSTRAINT `fk_library_ledger_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`),
  CONSTRAINT `fk_library_ledger_damage` FOREIGN KEY (`damage_id`) REFERENCES `damage_reports` (`damage_id`),
  CONSTRAINT `fk_library_ledger_payment` FOREIGN KEY (`payment_id`) REFERENCES `fine_payments` (`payment_id`),
  CONSTRAINT `ck_library_ledger_amount` CHECK ((`amount` > 0)),
  CONSTRAINT `ck_library_ledger_dir` CHECK ((((`entry_type` in (_latin1'FINE_COLLECTION',_latin1'DAMAGE_RECOVERY',_latin1'LOST_BOOK_RECOVERY',_latin1'OTHER_INCOME')) and (`direction` = _latin1'CREDIT')) or ((`entry_type` in (_latin1'BOOK_PURCHASE',_latin1'REPAIR_EXPENSE',_latin1'OTHER_EXPENSE')) and (`direction` = _latin1'DEBIT'))))
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Append-only consolidated library cash ledger';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `library_ledger`
--

LOCK TABLES `library_ledger` WRITE;
/*!40000 ALTER TABLE `library_ledger` DISABLE KEYS */;
INSERT INTO `library_ledger` VALUES (1,'2024-11-19 10:00:00','OTHER_INCOME','CREDIT',150000.00,150000.00,NULL,NULL,NULL,'Annual library grant'),(2,'2025-02-07 00:00:00','BOOK_PURCHASE','DEBIT',1080.00,148920.00,NULL,1,NULL,'Purchase of copy ACC-0001'),(3,'2025-02-10 00:00:00','BOOK_PURCHASE','DEBIT',1080.00,147840.00,NULL,2,NULL,'Purchase of copy ACC-0002'),(4,'2025-02-13 00:00:00','BOOK_PURCHASE','DEBIT',1080.00,146760.00,NULL,3,NULL,'Purchase of copy ACC-0003'),(5,'2025-02-24 00:00:00','BOOK_PURCHASE','DEBIT',765.00,145995.00,NULL,4,NULL,'Purchase of copy ACC-0004'),(6,'2025-02-27 00:00:00','BOOK_PURCHASE','DEBIT',765.00,145230.00,NULL,5,NULL,'Purchase of copy ACC-0005'),(7,'2025-03-13 00:00:00','BOOK_PURCHASE','DEBIT',1620.00,143610.00,NULL,6,NULL,'Purchase of copy ACC-0006'),(8,'2025-03-16 00:00:00','BOOK_PURCHASE','DEBIT',1620.00,141990.00,NULL,7,NULL,'Purchase of copy ACC-0007'),(9,'2025-03-19 00:00:00','BOOK_PURCHASE','DEBIT',1620.00,140370.00,NULL,8,NULL,'Purchase of copy ACC-0008'),(10,'2025-03-30 00:00:00','BOOK_PURCHASE','DEBIT',990.00,139380.00,NULL,9,NULL,'Purchase of copy ACC-0009'),(11,'2025-04-02 00:00:00','BOOK_PURCHASE','DEBIT',990.00,138390.00,NULL,10,NULL,'Purchase of copy ACC-0010'),(12,'2025-04-16 00:00:00','BOOK_PURCHASE','DEBIT',1350.00,137040.00,NULL,11,NULL,'Purchase of copy ACC-0011'),(13,'2025-04-19 00:00:00','BOOK_PURCHASE','DEBIT',1350.00,135690.00,NULL,12,NULL,'Purchase of copy ACC-0012'),(14,'2025-05-03 00:00:00','BOOK_PURCHASE','DEBIT',1170.00,134520.00,NULL,13,NULL,'Purchase of copy ACC-0013'),(15,'2025-05-20 00:00:00','BOOK_PURCHASE','DEBIT',3150.00,131370.00,NULL,14,NULL,'Purchase of copy ACC-0014'),(16,'2025-05-23 00:00:00','BOOK_PURCHASE','DEBIT',3150.00,128220.00,NULL,15,NULL,'Purchase of copy ACC-0015'),(17,'2025-06-06 00:00:00','BOOK_PURCHASE','DEBIT',810.00,127410.00,NULL,16,NULL,'Purchase of copy ACC-0016'),(18,'2025-06-23 00:00:00','BOOK_PURCHASE','DEBIT',1260.00,126150.00,NULL,17,NULL,'Purchase of copy ACC-0017'),(19,'2025-06-26 00:00:00','BOOK_PURCHASE','DEBIT',1260.00,124890.00,NULL,18,NULL,'Purchase of copy ACC-0018'),(20,'2025-07-10 00:00:00','BOOK_PURCHASE','DEBIT',630.00,124260.00,NULL,19,NULL,'Purchase of copy ACC-0019'),(21,'2025-07-27 00:00:00','BOOK_PURCHASE','DEBIT',540.00,123720.00,NULL,20,NULL,'Purchase of copy ACC-0020'),(22,'2025-07-30 00:00:00','BOOK_PURCHASE','DEBIT',540.00,123180.00,NULL,21,NULL,'Purchase of copy ACC-0021'),(23,'2025-08-13 00:00:00','BOOK_PURCHASE','DEBIT',450.00,122730.00,NULL,22,NULL,'Purchase of copy ACC-0022'),(24,'2025-08-30 00:00:00','BOOK_PURCHASE','DEBIT',720.00,122010.00,NULL,23,NULL,'Purchase of copy ACC-0023'),(25,'2025-09-02 00:00:00','BOOK_PURCHASE','DEBIT',720.00,121290.00,NULL,24,NULL,'Purchase of copy ACC-0024'),(26,'2025-09-05 00:00:00','BOOK_PURCHASE','DEBIT',720.00,120570.00,NULL,25,NULL,'Purchase of copy ACC-0025'),(27,'2025-09-16 00:00:00','BOOK_PURCHASE','DEBIT',585.00,119985.00,NULL,26,NULL,'Purchase of copy ACC-0026'),(28,'2025-09-19 00:00:00','BOOK_PURCHASE','DEBIT',585.00,119400.00,NULL,27,NULL,'Purchase of copy ACC-0027'),(29,'2026-01-28 11:30:00','FINE_COLLECTION','CREDIT',2.00,119402.00,1,NULL,NULL,'OVERDUE fine #18 paid by CARD'),(30,'2026-02-02 11:30:00','FINE_COLLECTION','CREDIT',2.00,119404.00,2,NULL,NULL,'OVERDUE fine #3 paid by NET_BANKING'),(31,'2026-02-02 11:30:00','FINE_COLLECTION','CREDIT',4.00,119408.00,3,NULL,NULL,'OVERDUE fine #19 paid by NET_BANKING'),(32,'2026-02-07 11:30:00','FINE_COLLECTION','CREDIT',6.00,119414.00,4,NULL,NULL,'OVERDUE fine #12 paid by CASH'),(33,'2026-02-10 11:30:00','FINE_COLLECTION','CREDIT',6.00,119420.00,5,NULL,NULL,'OVERDUE fine #23 paid by NET_BANKING'),(34,'2026-03-05 11:30:00','FINE_COLLECTION','CREDIT',2.00,119422.00,6,NULL,NULL,'OVERDUE fine #26 paid by CARD'),(35,'2026-03-07 11:30:00','FINE_COLLECTION','CREDIT',6.00,119428.00,7,NULL,NULL,'OVERDUE fine #1 paid by UPI'),(36,'2026-03-07 11:30:00','FINE_COLLECTION','CREDIT',1.00,119429.00,8,NULL,NULL,'OVERDUE fine #14 paid by CARD'),(37,'2026-03-12 11:30:00','FINE_COLLECTION','CREDIT',4.00,119433.00,9,NULL,NULL,'OVERDUE fine #8 paid by CASH'),(38,'2026-03-15 11:30:00','FINE_COLLECTION','CREDIT',10.00,119443.00,10,NULL,NULL,'OVERDUE fine #21 paid by UPI'),(39,'2026-03-18 11:30:00','FINE_COLLECTION','CREDIT',6.00,119449.00,11,NULL,NULL,'OVERDUE fine #17 paid by UPI'),(40,'2026-04-15 11:30:00','FINE_COLLECTION','CREDIT',8.00,119457.00,12,NULL,NULL,'OVERDUE fine #7 paid by NET_BANKING'),(41,'2026-05-17 11:30:00','FINE_COLLECTION','CREDIT',2.00,119459.00,13,NULL,NULL,'OVERDUE fine #24 paid by CASH'),(42,'2026-05-20 11:30:00','FINE_COLLECTION','CREDIT',4.00,119463.00,14,NULL,NULL,'OVERDUE fine #13 paid by UPI'),(43,'2026-06-22 11:30:00','FINE_COLLECTION','CREDIT',1.00,119464.00,15,NULL,NULL,'OVERDUE fine #9 paid by UPI'),(44,'2026-06-22 11:30:00','FINE_COLLECTION','CREDIT',6.00,119470.00,16,NULL,NULL,'OVERDUE fine #16 paid by CASH'),(45,'2026-06-25 11:30:00','FINE_COLLECTION','CREDIT',8.00,119478.00,17,NULL,NULL,'OVERDUE fine #22 paid by CARD'),(46,'2026-06-28 11:30:00','FINE_COLLECTION','CREDIT',8.00,119486.00,18,NULL,NULL,'OVERDUE fine #11 paid by NET_BANKING'),(47,'2026-08-24 11:30:00','FINE_COLLECTION','CREDIT',4.00,119490.00,19,NULL,NULL,'OVERDUE fine #6 paid by CARD'),(48,'2026-09-26 11:30:00','FINE_COLLECTION','CREDIT',2.00,119492.00,20,NULL,NULL,'OVERDUE fine #2 paid by CARD'),(49,'2026-10-02 11:30:00','FINE_COLLECTION','CREDIT',4.00,119496.00,21,NULL,NULL,'OVERDUE fine #4 paid by CASH'),(50,'2026-12-19 11:08:20','LOST_BOOK_RECOVERY','CREDIT',500.00,119996.00,32,NULL,NULL,'LOST_BOOK fine #32 paid by UPI'),(51,'2026-12-19 11:08:20','DAMAGE_RECOVERY','CREDIT',150.00,120146.00,33,NULL,NULL,'DAMAGE fine #34 paid by CASH'),(52,'2026-12-19 11:08:20','REPAIR_EXPENSE','DEBIT',180.00,119966.00,NULL,3,1,'Repair of copy ACC-0003');
/*!40000 ALTER TABLE `library_ledger` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_library_ledger_bi` BEFORE INSERT ON `library_ledger` FOR EACH ROW BEGIN
  DECLARE v_bal DECIMAL(14,2);
  UPDATE library_account
     SET current_balance = current_balance + IF(NEW.direction = 'CREDIT', NEW.amount, -NEW.amount)
   WHERE account_id = 1;
  SELECT current_balance INTO v_bal FROM library_account WHERE account_id = 1;
  SET NEW.balance_after = v_bal;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_library_ledger_bu` BEFORE UPDATE ON `library_ledger` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'library_ledger is append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_library_ledger_bd` BEFORE DELETE ON `library_ledger` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'library_ledger is append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `loan_policies`
--

DROP TABLE IF EXISTS `loan_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_policies` (
  `policy_id` tinyint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(30) NOT NULL,
  `max_books` tinyint unsigned NOT NULL,
  `loan_days` smallint unsigned NOT NULL,
  `max_renewals` tinyint unsigned NOT NULL DEFAULT '1',
  `renewal_days` smallint unsigned NOT NULL DEFAULT '7',
  `fine_per_day` decimal(6,2) NOT NULL,
  `fine_block_limit` decimal(10,2) NOT NULL COMMENT 'Cannot borrow while outstanding dues exceed this',
  `lost_book_fee` decimal(8,2) NOT NULL DEFAULT '0.00' COMMENT 'Processing fee added to replacement cost of a lost book',
  PRIMARY KEY (`policy_id`),
  UNIQUE KEY `uq_loan_policies_name` (`name`),
  CONSTRAINT `ck_loan_policies` CHECK (((`max_books` > 0) and (`loan_days` > 0) and (`fine_per_day` >= 0) and (`fine_block_limit` >= 0) and (`lost_book_fee` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Borrowing rules per student category (UG / PG / Research ...)';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loan_policies`
--

LOCK TABLES `loan_policies` WRITE;
/*!40000 ALTER TABLE `loan_policies` DISABLE KEYS */;
INSERT INTO `loan_policies` VALUES (1,'UG',3,14,2,7,2.00,100.00,100.00),(2,'PG',5,21,2,7,2.00,200.00,100.00),(3,'RESEARCH',10,30,3,14,1.00,500.00,100.00);
/*!40000 ALTER TABLE `loan_policies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `loan_renewals`
--

DROP TABLE IF EXISTS `loan_renewals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_renewals` (
  `renewal_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `loan_id` bigint unsigned NOT NULL,
  `renewed_on` date NOT NULL,
  `previous_due_date` date NOT NULL,
  `new_due_date` date NOT NULL,
  `renewed_by` int unsigned NOT NULL,
  PRIMARY KEY (`renewal_id`),
  KEY `ix_renewals_loan` (`loan_id`),
  KEY `ix_renewals_by` (`renewed_by`),
  CONSTRAINT `fk_renewals_by` FOREIGN KEY (`renewed_by`) REFERENCES `librarians` (`user_id`),
  CONSTRAINT `fk_renewals_loan` FOREIGN KEY (`loan_id`) REFERENCES `book_loans` (`loan_id`),
  CONSTRAINT `ck_renewals_dates` CHECK ((`new_due_date` > `previous_due_date`))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Audit trail of due-date extensions';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loan_renewals`
--

LOCK TABLES `loan_renewals` WRITE;
/*!40000 ALTER TABLE `loan_renewals` DISABLE KEYS */;
INSERT INTO `loan_renewals` VALUES (1,130,'2026-12-19','2027-01-02','2027-01-09',2);
/*!40000 ALTER TABLE `loan_renewals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `publishers`
--

DROP TABLE IF EXISTS `publishers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `publishers` (
  `publisher_id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `city` varchar(80) DEFAULT NULL,
  PRIMARY KEY (`publisher_id`),
  UNIQUE KEY `uq_publishers_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `publishers`
--

LOCK TABLES `publishers` WRITE;
/*!40000 ALTER TABLE `publishers` DISABLE KEYS */;
INSERT INTO `publishers` VALUES (1,'Prentice Hall','Upper Saddle River'),(2,'MIT Press','Cambridge'),(3,'Addison-Wesley','Boston'),(4,'Pearson','London'),(5,'Cambridge University Press','Cambridge'),(6,'Pragmatic Bookshelf','Raleigh'),(7,'Farrar, Straus and Giroux','New York'),(8,'Crown Business','New York'),(9,'Khanna Publishers','New Delhi'),(10,'McGraw-Hill','New York');
/*!40000 ALTER TABLE `publishers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students` (
  `user_id` int unsigned NOT NULL,
  `user_type` varchar(10) NOT NULL DEFAULT 'STUDENT',
  `roll_no` varchar(20) NOT NULL,
  `department_id` smallint unsigned NOT NULL,
  `program` varchar(50) NOT NULL COMMENT 'e.g. B.Tech, M.Tech, MBA, PhD',
  `admission_year` smallint unsigned NOT NULL,
  `current_year` tinyint unsigned NOT NULL DEFAULT '1',
  `policy_id` tinyint unsigned NOT NULL,
  `enrollment_status` enum('ENROLLED','GRADUATED','WITHDRAWN') NOT NULL DEFAULT 'ENROLLED',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_students_roll` (`roll_no`),
  KEY `ix_students_department` (`department_id`),
  KEY `ix_students_policy` (`policy_id`),
  KEY `fk_students_user` (`user_id`,`user_type`),
  CONSTRAINT `fk_students_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`),
  CONSTRAINT `fk_students_policy` FOREIGN KEY (`policy_id`) REFERENCES `loan_policies` (`policy_id`),
  CONSTRAINT `fk_students_user` FOREIGN KEY (`user_id`, `user_type`) REFERENCES `users` (`user_id`, `user_type`),
  CONSTRAINT `ck_students_type` CHECK ((`user_type` = _latin1'STUDENT'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `students`
--

LOCK TABLES `students` WRITE;
/*!40000 ALTER TABLE `students` DISABLE KEYS */;
INSERT INTO `students` VALUES (4,'STUDENT','CSE21B001',1,'B.Tech',2021,4,1,'ENROLLED'),(5,'STUDENT','CSE22B014',1,'B.Tech',2022,3,1,'ENROLLED'),(6,'STUDENT','ECE22B007',2,'B.Tech',2022,3,1,'ENROLLED'),(7,'STUDENT','ECE23B021',2,'B.Tech',2023,2,1,'ENROLLED'),(8,'STUDENT','MEC23B005',3,'B.Tech',2023,2,1,'ENROLLED'),(9,'STUDENT','CIV24B011',4,'B.Tech',2024,1,1,'ENROLLED'),(10,'STUDENT','MBA24P003',5,'MBA',2024,2,2,'ENROLLED'),(11,'STUDENT','CSE23R002',1,'PhD',2023,3,3,'ENROLLED'),(12,'STUDENT','CSE25B030',1,'B.Tech',2025,1,1,'ENROLLED');
/*!40000 ALTER TABLE `students` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_students_ai` AFTER INSERT ON `students` FOR EACH ROW BEGIN
  INSERT INTO user_accounts (student_id, opened_on) VALUES (NEW.user_id, CURDATE());
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `user_accounts`
--

DROP TABLE IF EXISTS `user_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_accounts` (
  `account_id` int unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int unsigned NOT NULL,
  `total_fined` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_paid` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_waived` decimal(12,2) NOT NULL DEFAULT '0.00',
  `outstanding_balance` decimal(12,2) GENERATED ALWAYS AS (((`total_fined` - `total_paid`) - `total_waived`)) STORED,
  `status` enum('ACTIVE','CLOSED') NOT NULL DEFAULT 'ACTIVE',
  `opened_on` date NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`account_id`),
  UNIQUE KEY `uq_user_accounts_student` (`student_id`),
  CONSTRAINT `fk_user_accounts_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`user_id`),
  CONSTRAINT `ck_user_accounts` CHECK (((`total_fined` >= 0) and (`total_paid` >= 0) and (`total_waived` >= 0) and ((`total_paid` + `total_waived`) <= `total_fined`)))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='One per student, created automatically by trigger; maintained only by triggers';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_accounts`
--

LOCK TABLES `user_accounts` WRITE;
/*!40000 ALTER TABLE `user_accounts` DISABLE KEYS */;
INSERT INTO `user_accounts` (`account_id`, `student_id`, `total_fined`, `total_paid`, `total_waived`, `status`, `opened_on`, `updated_at`) VALUES (1,4,16.00,12.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(2,5,50.00,30.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(3,6,12.00,8.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(4,7,180.00,167.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(5,8,40.00,26.00,8.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(6,9,964.00,503.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(7,10,0.00,0.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(8,11,0.00,0.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20'),(9,12,0.00,0.00,0.00,'ACTIVE','2026-12-19','2026-12-19 11:08:20');
/*!40000 ALTER TABLE `user_accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_type` varchar(10) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL COMMENT 'bcrypt/argon2 hash only - never store plain text',
  `full_name` varchar(120) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `status` enum('ACTIVE','SUSPENDED','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_users_email` (`email`),
  UNIQUE KEY `uq_users_id_type` (`user_id`,`user_type`),
  CONSTRAINT `ck_users_type` CHECK ((`user_type` in (_latin1'STUDENT',_latin1'LIBRARIAN')))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'LIBRARIAN','meera.iyer@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Meera Iyer','9000000001','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(2,'LIBRARIAN','suresh.naidu@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Suresh Naidu','9000000002','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(3,'LIBRARIAN','anita.rao@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Anita Rao','9000000003','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(4,'STUDENT','aarav.sharma@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Aarav Sharma','9100000004','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(5,'STUDENT','diya.reddy@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Diya Reddy','9100000005','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(6,'STUDENT','rohan.verma@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Rohan Verma','9100000006','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(7,'STUDENT','sneha.patil@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Sneha Patil','9100000007','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(8,'STUDENT','karthik.nair@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Karthik Nair','9100000008','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(9,'STUDENT','fatima.khan@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Fatima Khan','9100000009','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(10,'STUDENT','vikram.singh@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Vikram Singh','9100000010','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(11,'STUDENT','priya.menon@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Priya Menon','9100000011','ACTIVE',NULL,'2026-12-19 11:08:19','2026-12-19 11:08:19'),(12,'STUDENT','nikhil.rao@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH','Nikhil Rao','9100000012','ACTIVE',NULL,'2026-12-19 11:08:20','2026-12-19 11:08:20');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'library'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_book_performance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_book_performance`(IN p_from DATE, IN p_to DATE, IN p_tier VARCHAR(10))
BEGIN
  WITH copies AS (
    SELECT book_id, COUNT(*) AS active_copies, MIN(acquired_on) AS first_acquired_on
      FROM book_copies WHERE status <> 'WITHDRAWN' GROUP BY book_id
  ), loans AS (
    SELECT bc.book_id, COUNT(*) AS total_issues, COUNT(DISTINCT bl.student_id) AS distinct_borrowers,
           ROUND(AVG(DATEDIFF(COALESCE(bl.returned_on, bl.lost_on, p_to), bl.issued_on)), 1) AS avg_days_held,
           MAX(bl.issued_on) AS last_issued_in_window
      FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id
     WHERE bl.issued_on BETWEEN p_from AND p_to
     GROUP BY bc.book_id
  ), last_ever AS (
    SELECT bc.book_id, MAX(bl.issued_on) AS last_issued_ever
      FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id GROUP BY bc.book_id
  ), metrics AS (
    SELECT b.book_id, b.isbn, b.title, c.active_copies,
           COALESCE(l.total_issues, 0) AS total_issues,
           COALESCE(l.distinct_borrowers, 0) AS distinct_borrowers,
           l.avg_days_held, le.last_issued_ever,
           ROUND(COALESCE(l.total_issues, 0) / c.active_copies, 2) AS issues_per_copy
      FROM books b
      JOIN copies c ON c.book_id = b.book_id
      LEFT JOIN loans l      ON l.book_id  = b.book_id
      LEFT JOIN last_ever le ON le.book_id = b.book_id
     WHERE b.is_active = 1 AND c.first_acquired_on <= DATE_SUB(p_to, INTERVAL 60 DAY)
  ), ranked AS (
    SELECT m.*, CUME_DIST() OVER (PARTITION BY (total_issues > 0) ORDER BY issues_per_copy) AS cd
      FROM metrics m
  ), tiered AS (
    SELECT r.*, CASE WHEN total_issues = 0 THEN 'LOW'
                     WHEN cd > 0.80 THEN 'TOP'
                     WHEN cd <= 0.25 THEN 'UNDER'
                     ELSE 'AVERAGE' END AS performance_tier
      FROM ranked r
  )
  SELECT book_id, isbn, title, active_copies, total_issues, distinct_borrowers, avg_days_held,
         issues_per_copy, last_issued_ever, performance_tier
    FROM tiered
   WHERE p_tier IS NULL OR performance_tier = p_tier
   ORDER BY issues_per_copy DESC, total_issues DESC, title;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_issue_book` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_issue_book`(
  IN p_accession_no VARCHAR(20), IN p_student_id INT UNSIGNED, IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_copy INT UNSIGNED DEFAULT NULL;
  DECLARE v_days SMALLINT UNSIGNED DEFAULT NULL;
  DECLARE v_loan BIGINT UNSIGNED;

  SELECT copy_id INTO v_copy FROM book_copies WHERE accession_no = p_accession_no;
  IF v_copy IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown accession number';
  END IF;

  SELECT p.loan_days INTO v_days
    FROM students s JOIN loan_policies p ON p.policy_id = s.policy_id
   WHERE s.user_id = p_student_id;
  IF v_days IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown student';
  END IF;

  INSERT INTO book_loans (copy_id, student_id, issued_by, issued_on, due_date, status)
  VALUES (v_copy, p_student_id, p_librarian_id, CURDATE(), DATE_ADD(CURDATE(), INTERVAL v_days DAY), 'ISSUED');
  SET v_loan = LAST_INSERT_ID();

  SELECT bl.loan_id, b.title, bc.accession_no, bl.issued_on, bl.due_date
    FROM book_loans bl
    JOIN book_copies bc ON bc.copy_id = bl.copy_id
    JOIN books b        ON b.book_id  = bc.book_id
   WHERE bl.loan_id = v_loan;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_mark_lost` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_mark_lost`(IN p_loan_id BIGINT UNSIGNED, IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_status  VARCHAR(10) DEFAULT NULL;
  DECLARE v_student INT UNSIGNED;
  DECLARE v_price   DECIMAL(10,2);
  DECLARE v_fee     DECIMAL(8,2);
  DECLARE v_amount  DECIMAL(10,2);
  DECLARE v_fine_id BIGINT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT bl.status, bl.student_id, b.list_price, p.lost_book_fee
    INTO v_status, v_student, v_price, v_fee
    FROM book_loans bl
    JOIN students s      ON s.user_id   = bl.student_id
    JOIN loan_policies p ON p.policy_id = s.policy_id
    JOIN book_copies bc  ON bc.copy_id  = bl.copy_id
    JOIN books b         ON b.book_id   = bc.book_id
   WHERE bl.loan_id = p_loan_id
     FOR UPDATE;

  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found'; END IF;
  IF v_status <> 'ISSUED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only open loans can be marked lost'; END IF;

  SET v_amount = v_price + v_fee;
  UPDATE book_loans SET status = 'LOST', lost_on = CURDATE(), received_by = p_librarian_id WHERE loan_id = p_loan_id;
  INSERT INTO fines (student_id, loan_id, fine_type, amount, assessed_on, assessed_by, notes)
  VALUES (v_student, p_loan_id, 'LOST_BOOK', v_amount, CURDATE(), p_librarian_id,
          CONCAT('Replacement value ', v_price, ' + processing fee ', v_fee));
  SET v_fine_id = LAST_INSERT_ID();
  COMMIT;

  SELECT p_loan_id AS loan_id, v_fine_id AS fine_id, v_amount AS fine_amount;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_record_payment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_record_payment`(
  IN p_fine_id BIGINT UNSIGNED, IN p_amount DECIMAL(10,2), IN p_method VARCHAR(15),
  IN p_reference_no VARCHAR(60), IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_pay BIGINT UNSIGNED;
  DECLARE v_receipt VARCHAR(30);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  INSERT INTO fine_payments (fine_id, amount, paid_on, method, reference_no, received_by)
  VALUES (p_fine_id, p_amount, NOW(), p_method, p_reference_no, p_librarian_id);
  SET v_pay = LAST_INSERT_ID();
  SET v_receipt = CONCAT('RCT-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(v_pay, 6, '0'));
  UPDATE fine_payments SET receipt_no = v_receipt WHERE payment_id = v_pay;
  COMMIT;

  SELECT v_pay AS payment_id, v_receipt AS receipt_no, f.status AS fine_status, f.outstanding_amount
    FROM fines f WHERE f.fine_id = p_fine_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_register_librarian` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_register_librarian`(
  IN p_email VARCHAR(190), IN p_password_hash VARCHAR(255), IN p_full_name VARCHAR(120),
  IN p_phone VARCHAR(20),  IN p_employee_code VARCHAR(20), IN p_designation VARCHAR(25),
  IN p_can_waive_fines TINYINT(1), IN p_joined_on DATE)
BEGIN
  DECLARE v_uid INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  INSERT INTO users (user_type, email, password_hash, full_name, phone)
  VALUES ('LIBRARIAN', p_email, p_password_hash, p_full_name, p_phone);
  SET v_uid = LAST_INSERT_ID();
  INSERT INTO librarians (user_id, employee_code, designation, can_waive_fines, joined_on)
  VALUES (v_uid, p_employee_code, p_designation, p_can_waive_fines, p_joined_on);
  COMMIT;

  SELECT v_uid AS user_id, p_employee_code AS employee_code;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_register_student` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_register_student`(
  IN p_email VARCHAR(190), IN p_password_hash VARCHAR(255), IN p_full_name VARCHAR(120),
  IN p_phone VARCHAR(20),  IN p_roll_no VARCHAR(20),        IN p_department_code VARCHAR(10),
  IN p_program VARCHAR(50), IN p_admission_year SMALLINT UNSIGNED,
  IN p_current_year TINYINT UNSIGNED, IN p_policy_name VARCHAR(30))
BEGIN
  DECLARE v_dept   SMALLINT UNSIGNED DEFAULT NULL;
  DECLARE v_policy TINYINT UNSIGNED  DEFAULT NULL;
  DECLARE v_uid    INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  SELECT department_id INTO v_dept   FROM departments   WHERE code = p_department_code;
  SELECT policy_id     INTO v_policy FROM loan_policies WHERE name = p_policy_name;
  IF v_dept   IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown department code'; END IF;
  IF v_policy IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown loan policy'; END IF;

  START TRANSACTION;
  INSERT INTO users (user_type, email, password_hash, full_name, phone)
  VALUES ('STUDENT', p_email, p_password_hash, p_full_name, p_phone);
  SET v_uid = LAST_INSERT_ID();
  INSERT INTO students (user_id, roll_no, department_id, program, admission_year, current_year, policy_id)
  VALUES (v_uid, p_roll_no, v_dept, p_program, p_admission_year, p_current_year, v_policy);
  COMMIT;

  SELECT v_uid AS user_id, p_roll_no AS roll_no;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_renew_loan` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_renew_loan`(IN p_loan_id BIGINT UNSIGNED, IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_status   VARCHAR(10) DEFAULT NULL;
  DECLARE v_due      DATE;
  DECLARE v_count    TINYINT UNSIGNED;
  DECLARE v_max      TINYINT UNSIGNED;
  DECLARE v_days     SMALLINT UNSIGNED;
  DECLARE v_new_due  DATE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT bl.status, bl.due_date, bl.renewal_count, p.max_renewals, p.renewal_days
    INTO v_status, v_due, v_count, v_max, v_days
    FROM book_loans bl
    JOIN students s      ON s.user_id   = bl.student_id
    JOIN loan_policies p ON p.policy_id = s.policy_id
   WHERE bl.loan_id = p_loan_id
     FOR UPDATE;

  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found'; END IF;
  IF v_status <> 'ISSUED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only open loans can be renewed'; END IF;
  IF v_due < CURDATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overdue loans cannot be renewed - return the book'; END IF;
  IF v_count >= v_max THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal limit reached'; END IF;

  SET v_new_due = DATE_ADD(v_due, INTERVAL v_days DAY);
  INSERT INTO loan_renewals (loan_id, renewed_on, previous_due_date, new_due_date, renewed_by)
  VALUES (p_loan_id, CURDATE(), v_due, v_new_due, p_librarian_id);
  UPDATE book_loans SET due_date = v_new_due, renewal_count = renewal_count + 1 WHERE loan_id = p_loan_id;
  COMMIT;

  SELECT p_loan_id AS loan_id, v_due AS previous_due_date, v_new_due AS new_due_date, v_count + 1 AS renewals_used;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_repair_copy` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_repair_copy`(
  IN p_damage_id INT UNSIGNED, IN p_actual_cost DECIMAL(10,2), IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_copy INT UNSIGNED DEFAULT NULL;
  DECLARE v_res  VARCHAR(12);
  DECLARE v_acc  VARCHAR(20);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT d.copy_id, d.resolution, c.accession_no INTO v_copy, v_res, v_acc
    FROM damage_reports d JOIN book_copies c ON c.copy_id = d.copy_id
   WHERE d.damage_id = p_damage_id FOR UPDATE;

  IF v_copy IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage report not found'; END IF;
  IF v_res <> 'OPEN' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage report is already resolved'; END IF;

  UPDATE damage_reports SET resolution = 'REPAIRED', resolved_on = CURDATE(), repair_cost = p_actual_cost
   WHERE damage_id = p_damage_id;
  UPDATE book_copies SET status = 'AVAILABLE' WHERE copy_id = v_copy AND status = 'DAMAGED';

  IF p_actual_cost > 0 THEN
    INSERT INTO library_ledger (entry_date, entry_type, direction, amount, copy_id, damage_id, description)
    VALUES (NOW(), 'REPAIR_EXPENSE', 'DEBIT', p_actual_cost, v_copy, p_damage_id,
            CONCAT('Repair of copy ', v_acc));
  END IF;
  COMMIT;

  SELECT p_damage_id AS damage_id, v_copy AS copy_id, 'AVAILABLE' AS new_copy_status, p_actual_cost AS repair_cost;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_report_damage` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_report_damage`(
  IN p_copy_id INT UNSIGNED, IN p_loan_id BIGINT UNSIGNED, IN p_severity VARCHAR(10),
  IN p_description VARCHAR(500), IN p_repair_cost DECIMAL(10,2), IN p_student_charge DECIMAL(10,2),
  IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_copy_status VARCHAR(10) DEFAULT NULL;
  DECLARE v_loan_copy   INT UNSIGNED DEFAULT NULL;
  DECLARE v_loan_status VARCHAR(10) DEFAULT NULL;
  DECLARE v_student     INT UNSIGNED DEFAULT NULL;
  DECLARE v_damage_id   INT UNSIGNED;
  DECLARE v_fine_id     BIGINT UNSIGNED DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_severity NOT IN ('MINOR','MODERATE','SEVERE','UNUSABLE') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Severity must be MINOR, MODERATE, SEVERE or UNUSABLE';
  END IF;

  START TRANSACTION;
  SELECT status INTO v_copy_status FROM book_copies WHERE copy_id = p_copy_id FOR UPDATE;
  IF v_copy_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy not found'; END IF;
  IF v_copy_status <> 'AVAILABLE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage can only be reported on a copy that is back on the shelf (AVAILABLE)';
  END IF;

  IF p_loan_id IS NOT NULL THEN
    SELECT copy_id, status, student_id INTO v_loan_copy, v_loan_status, v_student
      FROM book_loans WHERE loan_id = p_loan_id;
    IF v_loan_copy IS NULL OR v_loan_copy <> p_copy_id THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan does not belong to this copy';
    END IF;
    IF v_loan_status <> 'RETURNED' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage can only be linked to a RETURNED loan';
    END IF;
  ELSEIF p_student_charge > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A student charge needs a loan to bill against';
  END IF;

  INSERT INTO damage_reports (copy_id, loan_id, reported_by, reported_on, severity, description,
                              repair_cost, student_charge, resolution, resolved_on)
  VALUES (p_copy_id, p_loan_id, p_librarian_id, CURDATE(), p_severity, p_description,
          p_repair_cost, p_student_charge,
          IF(p_severity = 'UNUSABLE', 'WRITTEN_OFF', 'OPEN'),
          IF(p_severity = 'UNUSABLE', CURDATE(), NULL));
  SET v_damage_id = LAST_INSERT_ID();

  IF p_student_charge > 0 THEN
    INSERT INTO fines (student_id, loan_id, damage_id, fine_type, amount, assessed_on, assessed_by, notes)
    VALUES (v_student, p_loan_id, v_damage_id, 'DAMAGE', p_student_charge, CURDATE(), p_librarian_id,
            CONCAT(p_severity, ' damage: ', LEFT(p_description, 180)));
    SET v_fine_id = LAST_INSERT_ID();
  END IF;

  UPDATE book_copies SET status = IF(p_severity = 'UNUSABLE', 'WITHDRAWN', 'DAMAGED') WHERE copy_id = p_copy_id;
  COMMIT;

  SELECT v_damage_id AS damage_id, v_fine_id AS fine_id,
         IF(p_severity = 'UNUSABLE', 'WITHDRAWN', 'DAMAGED') AS new_copy_status;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_return_book` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_return_book`(
  IN p_loan_id BIGINT UNSIGNED, IN p_librarian_id INT UNSIGNED, IN p_return_date DATE)
BEGIN
  DECLARE v_status  VARCHAR(10) DEFAULT NULL;
  DECLARE v_due     DATE;
  DECLARE v_issued  DATE;
  DECLARE v_student INT UNSIGNED;
  DECLARE v_rate    DECIMAL(6,2);
  DECLARE v_price   DECIMAL(10,2);
  DECLARE v_ret     DATE;
  DECLARE v_late    INT DEFAULT 0;
  DECLARE v_fine    DECIMAL(10,2) DEFAULT 0;
  DECLARE v_fine_id BIGINT UNSIGNED DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  SET v_ret = COALESCE(p_return_date, CURDATE());

  START TRANSACTION;
  SELECT bl.status, bl.due_date, bl.issued_on, bl.student_id, p.fine_per_day, b.list_price
    INTO v_status, v_due, v_issued, v_student, v_rate, v_price
    FROM book_loans bl
    JOIN students s      ON s.user_id   = bl.student_id
    JOIN loan_policies p ON p.policy_id = s.policy_id
    JOIN book_copies bc  ON bc.copy_id  = bl.copy_id
    JOIN books b         ON b.book_id   = bc.book_id
   WHERE bl.loan_id = p_loan_id
     FOR UPDATE;

  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found'; END IF;
  IF v_status <> 'ISSUED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan is already closed'; END IF;
  IF v_ret < v_issued THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date is before the issue date'; END IF;
  IF v_ret > CURDATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be in the future'; END IF;

  UPDATE book_loans
     SET status = 'RETURNED', returned_on = v_ret, received_by = p_librarian_id
   WHERE loan_id = p_loan_id;

  SET v_late = GREATEST(DATEDIFF(v_ret, v_due), 0);
  IF v_late > 0 THEN
    SET v_fine = LEAST(v_late * v_rate, v_price);
    IF v_fine > 0 THEN
      INSERT INTO fines (student_id, loan_id, fine_type, amount, overdue_days, assessed_on, assessed_by)
      VALUES (v_student, p_loan_id, 'OVERDUE', v_fine, v_late, v_ret, p_librarian_id);
      SET v_fine_id = LAST_INSERT_ID();
    END IF;
  END IF;
  COMMIT;

  SELECT p_loan_id AS loan_id, v_ret AS returned_on, v_late AS days_late,
         v_fine AS fine_amount, v_fine_id AS fine_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_student_account_statement` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_student_account_statement`(
  IN p_student_id INT UNSIGNED, IN p_from DATE, IN p_to DATE)
BEGIN
  SELECT s.user_id AS student_id, s.roll_no, u.full_name, d.code AS department,
         a.total_fined, a.total_paid, a.total_waived, a.outstanding_balance
    FROM students s
    JOIN users u ON u.user_id = s.user_id
    JOIN departments d ON d.department_id = s.department_id
    JOIN user_accounts a ON a.student_id = s.user_id
   WHERE s.user_id = p_student_id;

  SELECT l.entry_date, l.entry_type, l.debit_amount, l.credit_amount, l.balance_after, l.description
    FROM account_ledger l
    JOIN user_accounts a ON a.account_id = l.account_id
   WHERE a.student_id = p_student_id
     AND l.entry_date >= COALESCE(p_from, '1000-01-01')
     AND l.entry_date <  DATE_ADD(COALESCE(p_to, '9999-12-30'), INTERVAL 1 DAY)
   ORDER BY l.entry_date, l.entry_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_waive_fine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_waive_fine`(
  IN p_fine_id BIGINT UNSIGNED, IN p_amount DECIMAL(10,2), IN p_reason VARCHAR(255), IN p_librarian_id INT UNSIGNED)
BEGIN
  DECLARE v_can  TINYINT(1) DEFAULT NULL;
  DECLARE v_out  DECIMAL(10,2) DEFAULT NULL;
  DECLARE v_amt  DECIMAL(10,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason)) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A reason is required to waive a fine';
  END IF;

  START TRANSACTION;
  SELECT can_waive_fines INTO v_can FROM librarians WHERE user_id = p_librarian_id;
  IF v_can IS NULL OR v_can = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This librarian is not authorised to waive fines';
  END IF;

  SELECT outstanding_amount INTO v_out FROM fines WHERE fine_id = p_fine_id FOR UPDATE;
  IF v_out IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine not found'; END IF;
  IF v_out = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nothing outstanding on this fine'; END IF;

  SET v_amt = COALESCE(p_amount, v_out);            -- NULL = waive everything outstanding
  IF v_amt <= 0 OR v_amt > v_out THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Waiver amount must be between 0 and the outstanding amount';
  END IF;

  UPDATE fines
     SET waived_amount = waived_amount + v_amt, waive_reason = p_reason,
         waived_by = p_librarian_id, waived_on = CURDATE()
   WHERE fine_id = p_fine_id;
  COMMIT;

  SELECT fine_id, status, waived_amount, outstanding_amount FROM fines WHERE fine_id = p_fine_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-19 12:22:34
