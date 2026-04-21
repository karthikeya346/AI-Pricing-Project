-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: localhost    Database: ecommerce_pricing
-- ------------------------------------------------------
-- Server version	8.0.45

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
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin` (
  `admin_id` int NOT NULL AUTO_INCREMENT,
  `admin_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(50) NOT NULL,
  PRIMARY KEY (`admin_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` VALUES (1,'Nikhil Admin','admin@example.com','admin123','Pricing Manager'),(2,'K.Nikhil Sai','nikhilsaikandru6@gmail.com','Kns@2006','Manager'),(3,'Karthi','karthi@gmail.com','Bks@2006','Product_manager');
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `category`
--

DROP TABLE IF EXISTS `category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `category` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `category_name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `category_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `category`
--

LOCK TABLES `category` WRITE;
/*!40000 ALTER TABLE `category` DISABLE KEYS */;
INSERT INTO `category` VALUES (1,'Electronics','Electronic gadgets and devices'),(2,'Fashion','Clothing and accessories'),(3,'Grocery','Daily essential grocery products'),(4,'Appliances','Home and kitchen appliances');
/*!40000 ALTER TABLE `category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `competitor_price`
--

DROP TABLE IF EXISTS `competitor_price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `competitor_price` (
  `competitor_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `competitor_name` varchar(100) NOT NULL,
  `competitor_price` decimal(10,2) NOT NULL,
  `recorded_date` date NOT NULL,
  PRIMARY KEY (`competitor_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `competitor_price_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `competitor_price`
--

LOCK TABLES `competitor_price` WRITE;
/*!40000 ALTER TABLE `competitor_price` DISABLE KEYS */;
INSERT INTO `competitor_price` VALUES (1,1,'Amazon',1999.00,'2026-03-18'),(2,2,'Flipkart',22999.00,'2026-03-18'),(3,3,'Myntra',799.00,'2026-03-18'),(4,4,'BigBasket',1050.00,'2026-03-18'),(5,5,'Amazon',3450.00,'2026-03-18');
/*!40000 ALTER TABLE `competitor_price` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory`
--

DROP TABLE IF EXISTS `inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventory` (
  `inventory_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `stock_available` int NOT NULL,
  `reorder_level` int NOT NULL,
  `last_updated` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`inventory_id`),
  UNIQUE KEY `product_id` (`product_id`),
  CONSTRAINT `inventory_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory`
--

LOCK TABLES `inventory` WRITE;
/*!40000 ALTER TABLE `inventory` DISABLE KEYS */;
INSERT INTO `inventory` VALUES (1,1,25,10,'2026-03-19 14:40:33'),(2,2,170,15,'2026-03-19 14:40:33'),(3,3,150,30,'2026-03-19 14:40:33'),(4,4,200,50,'2026-03-19 14:40:33'),(5,5,18,8,'2026-03-19 14:40:33'),(6,7,25,5,'2026-03-19 17:23:31');
/*!40000 ALTER TABLE `inventory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `price_recommendation`
--

DROP TABLE IF EXISTS `price_recommendation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `price_recommendation` (
  `recommendation_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `predicted_demand` varchar(20) NOT NULL,
  `recommended_price` decimal(10,2) NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `generated_on` datetime DEFAULT CURRENT_TIMESTAMP,
  `approved_by_admin` int DEFAULT NULL,
  PRIMARY KEY (`recommendation_id`),
  KEY `product_id` (`product_id`),
  KEY `approved_by_admin` (`approved_by_admin`),
  CONSTRAINT `price_recommendation_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`),
  CONSTRAINT `price_recommendation_ibfk_2` FOREIGN KEY (`approved_by_admin`) REFERENCES `admin` (`admin_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `price_recommendation`
--

LOCK TABLES `price_recommendation` WRITE;
/*!40000 ALTER TABLE `price_recommendation` DISABLE KEYS */;
INSERT INTO `price_recommendation` VALUES (1,1,'High',1994.00,'High demand and low stock, Adjusted based on competitor pricing','2026-03-19 15:14:32',NULL),(2,2,'Medium',22994.00,'Stable demand trend, Adjusted based on competitor pricing','2026-03-19 15:14:32',NULL),(3,3,'Low',765.00,'Low demand and excess stock','2026-03-19 15:14:32',NULL),(4,4,'Low',990.00,'Low demand and excess stock','2026-03-19 15:14:32',NULL),(5,5,'Medium',3445.00,'Stable demand trend, Adjusted based on competitor pricing','2026-03-19 15:14:32',NULL);
/*!40000 ALTER TABLE `price_recommendation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product`
--

DROP TABLE IF EXISTS `product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product` (
  `product_id` int NOT NULL AUTO_INCREMENT,
  `product_name` varchar(150) NOT NULL,
  `category_id` int NOT NULL,
  `brand` varchar(100) DEFAULT NULL,
  `base_price` decimal(10,2) NOT NULL,
  `current_price` decimal(10,2) NOT NULL,
  `cost_price` decimal(10,2) NOT NULL,
  `product_status` varchar(50) DEFAULT 'Active',
  PRIMARY KEY (`product_id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `product_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `category` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product`
--

LOCK TABLES `product` WRITE;
/*!40000 ALTER TABLE `product` DISABLE KEYS */;
INSERT INTO `product` VALUES (1,'Wireless Earbuds',1,'Boat',1800.00,1950.00,1500.00,'Active'),(2,'Smartphone',1,'Samsung',22000.00,23500.00,21000.00,'Active'),(3,'Men T-Shirt',2,'Puma',700.00,850.00,500.00,'Active'),(4,'Rice Bag 10KG',3,'India Gate',950.00,1100.00,900.00,'Active'),(5,'Mixer Grinder',4,'Prestige',3200.00,3500.00,3000.00,'Active'),(6,'Laptops',1,'Mac Air',120000.00,130000.00,110000.00,'Active'),(7,'Laptop',1,'Mac Air',110000.00,120000.00,100000.00,'Active');
/*!40000 ALTER TABLE `product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_history`
--

DROP TABLE IF EXISTS `sales_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_history` (
  `sale_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `sale_date` date NOT NULL,
  `units_sold` int NOT NULL,
  `selling_price` decimal(10,2) NOT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  PRIMARY KEY (`sale_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `sales_history_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_history`
--

LOCK TABLES `sales_history` WRITE;
/*!40000 ALTER TABLE `sales_history` DISABLE KEYS */;
INSERT INTO `sales_history` VALUES (1,1,'2026-03-10',55,1950.00,107250.00),(2,1,'2026-03-12',48,1950.00,93600.00),(3,1,'2026-03-15',60,1950.00,117000.00),(4,2,'2026-03-10',18,23500.00,423000.00),(5,2,'2026-03-12',22,23500.00,517000.00),(6,2,'2026-03-15',25,23500.00,587500.00),(7,3,'2026-03-10',12,850.00,10200.00),(8,3,'2026-03-12',15,850.00,12750.00),(9,3,'2026-03-15',10,850.00,8500.00),(10,4,'2026-03-10',8,1100.00,8800.00),(11,4,'2026-03-12',6,1100.00,6600.00),(12,4,'2026-03-15',7,1100.00,7700.00),(13,5,'2026-03-10',35,3500.00,122500.00),(14,5,'2026-03-12',40,3500.00,140000.00),(15,5,'2026-03-15',38,3500.00,133000.00);
/*!40000 ALTER TABLE `sales_history` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-03-19 18:13:31
