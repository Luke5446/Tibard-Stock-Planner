/* =========================================================================
   stock_planner_feed.sql  -  ONE PASTE FOR THE STOCK PLANNER'S "PASTE STOCK DATA"
   -------------------------------------------------------------------------
   Server TIB-SQL-002, read-only, both companies. Paste the whole script
   into SQL 1.xlsx (Power Query / Sql.Database, Query=) and refresh. It
   returns ONE table, laid out exactly as the Stock Planner's stock paste
   reads it (https://luke5446.github.io/Tibard-Stock-Planner/?edit ->
   "Paste stock data from Sage"): select column A to the last column, from
   the first data row down (header row is harmless, it is skipped), Ctrl+C,
   paste, done. Replaces Container Plan 2026 V2.xlsx's MRP DATA tab.

   Columns the planner reads (by position):
     A Code   B Description   C Carton qty   D 12M sales   E 6M sales
     F 3M sales   G Bulk stock   H Home stock   I On POP   J Free stock
     K Flag (OBS / REQ)   L On SOP
   Columns M onwards are extra information only, the planner ignores them:
     M OH stock   N OH on SOP   O OH on POP   P Tibard 6M   Q OH 6M
     R Tab (Stock / Bespoke-OH / NHSP / Trims)
     S Type: Clockwork / Trims / Other supplier[: name] (from the @plan list;
       the planner reads this column and shows a badge) or NEW? (see below)
     T Sage preferred supplier (information, to check the Type)

   Figures:
     Bulk stock  = Tibard stock on the BULK<code> item, every warehouse
                   (empty for Tibard's own codes since 27 Nov 2026; carries
                   untissued OH stock as BULKOH... since 14 Dec 2026)
     Home stock  = Tibard stock on the home code, every warehouse
     On POP      = outstanding on live Tibard purchase orders, home code
                   + BULK code (containers are bought in on the home code
                   since 27 Nov 2026, OH lines on the BULK code)
     On SOP      = outstanding on live Tibard sales orders, home + BULK code
                   (includes intercompany orders from OLIVER)
     Free stock  = Bulk + Home - On SOP (the planner recalculates this itself)
     Sales       = Sage views bm_Tib_Sales_12_6_3_Grouped (Tibard) and
                   bm_OH_Sales_Grouped (OH), added together per code as the
                   old sheet's Bespoke-OH tab did (Tibard and OH shown
                   separately in P and Q)
     Carton qty and OBS / REQ flag are NOT in Sage: they are hard-coded in
     the @plan list below, taken from the planner on 17 Dec 2026. To change
     a flag or carton, or add a code, edit that list.

   NEW? rows: a code not in the @plan list that has a BULK item in Sage or
   Clockwork (CLO003) as its preferred supplier, and some stock, PO or SO
   quantity. These sit at the bottom: add them to @plan (with carton, tab and
   type) or delete the rows before pasting.
   ========================================================================= */
SET NOCOUNT ON;

/* ---------------------------------------------- the planner's code list -- */
/* (Seq, Code, Tab, CartonQty, Flag, Type) - order = planner order, 17 Dec 2026 */
DECLARE @plan TABLE (Seq int, Code varchar(60) COLLATE DATABASE_DEFAULT, Tab varchar(20),
                     CartonQty int, Flag varchar(3), Type varchar(30));
/* Type: '' or 'CW' = Clockwork container stock (the default), 'TRIM' = trims /
   labels / cloth, 'OTHER' or a supplier name (e.g. 'Eurocap') = finished goods
   from another supplier. The planner shows a Trims / Other supplier badge on
   the row, with the supplier name when one is given. */
INSERT INTO @plan (Seq, Code, Tab, CartonQty, Flag, Type) VALUES
(1,'AP031603','Stock',90,'',''),(2,'AP300501PC','Stock',80,'',''),(3,'AP300503','Stock',80,'',''),(4,'AP300531','Stock',80,'',''),
(5,'AP300547BS','Stock',80,'',''),(6,'AP352803','Stock',160,'',''),(7,'AP352815','Stock',160,'',''),(8,'APP061564','Stock',80,'',''),
(9,'APP300503','Stock',80,'',''),(10,'APP300603','Stock',200,'',''),(11,'APP352803','Stock',160,'',''),(12,'APPR15003','Stock',80,'',''),
(13,'APPR15503','Stock',160,'',''),(14,'CJ0193XS01','Stock',40,'',''),(15,'CJ0193SS01','Stock',40,'',''),(16,'CJ0193MM01','Stock',40,'',''),
(17,'CJ0193LL01','Stock',40,'',''),(18,'CJ0193XL01','Stock',40,'',''),(19,'CJ01935201','Stock',40,'',''),(20,'CJ01935401','Stock',40,'',''),
(21,'CJ01935601','Stock',40,'',''),(22,'CJ01936001','Stock',40,'',''),(23,'CICJ0193XS01','Stock',40,'',''),(24,'CICJ0193SS01','Stock',40,'',''),
(25,'CICJ0193MM01','Stock',40,'',''),(26,'CICJ0193LL01','Stock',40,'',''),(27,'CICJ0193XL01','Stock',40,'',''),(28,'CICJ01935201','Stock',40,'',''),
(29,'CICJ01935401','Stock',40,'',''),(30,'CICJ01935601','Stock',40,'',''),(31,'CICJ01936001','Stock',40,'',''),(32,'CJ0193XS03','Stock',40,'',''),
(33,'CJ0193SS03','Stock',40,'',''),(34,'CJ0193MM03','Stock',40,'',''),(35,'CJ0193LL03','Stock',40,'',''),(36,'CJ0193XL03','Stock',40,'',''),
(37,'CJ01935203','Stock',40,'',''),(38,'CJ01935403','Stock',40,'',''),(39,'CJ01935603','Stock',40,'',''),(40,'CJ01936003','Stock',40,'',''),
(41,'CICJ0193XS03','Stock',40,'',''),(42,'CICJ0193SS03','Stock',40,'',''),(43,'CICJ0193MM03','Stock',40,'',''),(44,'CICJ0193LL03','Stock',40,'',''),
(45,'CICJ0193XL03','Stock',40,'',''),(46,'CICJ01935203','Stock',40,'',''),(47,'CICJ01935403','Stock',40,'',''),(48,'CICJ01935603','Stock',40,'',''),
(49,'CJM0193XS01','Stock',40,'',''),(50,'CJM0193SS01','Stock',40,'',''),(51,'CJM0193MM01','Stock',40,'',''),(52,'CJM0193LL01','Stock',40,'',''),
(53,'CJM0193XL01','Stock',40,'',''),(54,'CJM01935201','Stock',40,'',''),(55,'CJM01935401','Stock',40,'',''),(56,'CJM01935601','Stock',40,'',''),
(57,'CJM01936001','Stock',40,'',''),(58,'CICJM0193XS01','Stock',40,'',''),(59,'CICJM0193SS01','Stock',40,'',''),(60,'CICJM0193MM01','Stock',40,'',''),
(61,'CICJM0193LL01','Stock',40,'',''),(62,'CICJM0193XL01','Stock',40,'',''),(63,'CICJM01935201','Stock',40,'',''),(64,'CICJM01935401','Stock',40,'',''),
(65,'CICJM01935601','Stock',40,'',''),(66,'CICJM01936001','Stock',40,'',''),(67,'CJM0193XS03','Stock',40,'',''),(68,'CJM0193SS03','Stock',40,'',''),
(69,'CJM0193MM03','Stock',40,'',''),(70,'CJM0193LL03','Stock',40,'',''),(71,'CJM0193XL03','Stock',40,'',''),(72,'CJM01935203','Stock',40,'',''),
(73,'CJM01935403','Stock',40,'',''),(74,'CJM01935603','Stock',40,'',''),(75,'CICJM0193XS03','Stock',40,'',''),(76,'CICJM0193SS03','Stock',40,'',''),
(77,'CICJM0193MM03','Stock',40,'',''),(78,'CICJM0193LL03','Stock',40,'',''),(79,'CICJM0193XL03','Stock',40,'',''),(80,'CICJM01935203','Stock',40,'',''),
(81,'CICJM01935403','Stock',40,'',''),(82,'CICJM01935603','Stock',40,'',''),(83,'CICJM01936003','Stock',40,'',''),(84,'CT0196XS03','Stock',40,'',''),
(85,'CT0196SS03','Stock',40,'',''),(86,'CT0196MM03','Stock',40,'',''),(87,'CT0196LL03','Stock',40,'',''),(88,'CT0196XL03','Stock',40,'',''),
(89,'CT01964603','Stock',40,'',''),(90,'CT01964803','Stock',40,'',''),(91,'CT01965003','Stock',40,'',''),(92,'CT01964628','Stock',40,'',''),
(93,'CT0196LL26','Stock',40,'',''),(94,'CT0196LL28','Stock',40,'',''),(95,'CT0196MM26','Stock',40,'',''),(96,'CT0196MM28','Stock',40,'',''),
(97,'CT0196SS26','Stock',40,'',''),(98,'CT0196SS28','Stock',40,'',''),(99,'CT0196XL26','Stock',40,'',''),(100,'CT0196XL28','Stock',40,'',''),
(101,'CT0196XS26','Stock',40,'',''),(102,'CT0196XS28','Stock',40,'',''),(103,'CT3082LL03','Stock',42,'',''),(104,'CT30824803','Stock',42,'',''),
(105,'CT30824826','Stock',40,'',''),(106,'CT3082LL26','Stock',40,'',''),(107,'CT3082LL28','Stock',40,'',''),(108,'CT3082MM03','Stock',42,'',''),
(109,'CT3082MM26','Stock',40,'',''),(110,'CT3082MM28','Stock',40,'',''),(111,'CT3082SS03','Stock',42,'',''),(112,'CT3082SS26','Stock',40,'',''),
(113,'CT3082SS28','Stock',40,'',''),(114,'CT3082XL03','Stock',42,'',''),(115,'CT3082XL26','Stock',40,'',''),(116,'CT3082XL28','Stock',40,'',''),
(117,'CT3082XS03','Stock',42,'',''),(118,'CT3082XS26','Stock',40,'',''),(119,'CT3082XXL03','Stock',42,'',''),(120,'CT30825426','Stock',42,'',''),
(121,'CT3082XXL26','Stock',40,'',''),(122,'CT3082XXL28','Stock',40,'',''),(123,'HT0152LL72','Stock',200,'',''),(124,'HT016001','Stock',400,'',''),
(125,'HT016003','Stock',400,'',''),(126,'HTM016003','Stock',400,'',''),(127,'MILAPP052103PC','Stock',60,'',''),(128,'MILAP059764','Stock',80,'',''),
(129,'PEAPP052103PC','Stock',60,'',''),(130,'PEAP059764','Stock',80,'',''),(131,'SLAPP048503','Stock',200,'',''),(132,'TB0201LL03S','Stock',60,'',''),
(133,'TB0201LL15S','Stock',60,'',''),(134,'TB0201MM03S','Stock',60,'',''),(135,'TB0201MM15S','Stock',60,'',''),(136,'TB0201SS03','Stock',60,'',''),
(137,'TB0201SS15S','Stock',60,'',''),(138,'TB0201XL03','Stock',60,'',''),(139,'TB0201XL15S','Stock',60,'',''),(140,'TGIAPP241403','Stock',120,'',''),
(141,'TGIWCL241507','Stock',400,'',''),(142,'TGICJ01935203','Stock',40,'',''),(143,'TGICJ01935403','Stock',40,'',''),(144,'TGICJ01935603','Stock',40,'',''),
(145,'TGICJ01935803','Stock',40,'',''),(146,'TGICJ0193LL03','Stock',40,'',''),(147,'TGICJ0193MM03','Stock',40,'',''),(148,'TGICJ0193SS03','Stock',40,'',''),
(149,'TGICJ0193XL03','Stock',40,'',''),(150,'TGICJ0193XS03','Stock',40,'',''),(151,'TWAP052003','Stock',72,'',''),(152,'TWAP052031','Stock',72,'',''),
(153,'TWAP052031P','Stock',72,'',''),(154,'TWAP052034','Stock',72,'',''),(155,'TWAPP0771224','Stock',32,'',''),(156,'TWAPP0772224','Stock',48,'',''),
(157,'TWAPP281503','Stock',108,'',''),(158,'TWCICJRS0193LL01','Stock',32,'',''),(159,'TWCICJRS0193LL03','Stock',32,'',''),(160,'TWCICJRS0193MM01','Stock',32,'',''),
(161,'TWCICJRS0193MM03','Stock',32,'',''),(162,'TWCICJRS0193XL01','Stock',32,'',''),(163,'TWCICJRS0193XL03','Stock',32,'',''),(164,'TWCJRS0193MM01','Stock',32,'',''),
(165,'TWCT3082LL03','Stock',36,'',''),(166,'TWCT3082MM03','Stock',36,'',''),(167,'TWCT3082MM26','Stock',36,'',''),(168,'TWTB0231MM03','Stock',48,'',''),
(169,'TWHTA9200001','Stock',50,'','Supertouch'),(170,'WAGHTM016015','Stock',400,'',''),(171,'WAGCJM01935201','Stock',40,'',''),(172,'WAGCJM01935401','Stock',40,'',''),
(173,'WAGCJM01935601','Stock',41,'',''),(174,'WAGCJM0193LL01','Stock',40,'',''),(175,'WAGCJM0193MM01','Stock',40,'',''),(176,'WAGCJM0193SS01','Stock',40,'',''),
(177,'WAGCJM0193XL01','Stock',40,'',''),(178,'WAGCJM0193XS01','Stock',40,'',''),(179,'AP352801PC','Stock',160,'REQ',''),(180,'AP271503','Stock',170,'REQ',''),
(181,'PEHTM0203','Stock',200,'','Eurocap'),(182,'MILHTM0203','Stock',200,'','Eurocap'),(183,'PEHTM0201','Stock',200,'','Eurocap'),(184,'MILHTM0201','Stock',200,'','Eurocap'),
(185,'WT4004LL01','Stock',40,'REQ',''),(186,'WT4004MM01','Stock',40,'REQ',''),(187,'WT4004SS01','Stock',40,'REQ',''),(188,'WT4004XL01','Stock',40,'REQ',''),
(189,'WT4004XX01','Stock',40,'REQ',''),(190,'ASKAPP066964/693','Stock',160,'REQ',''),(191,'CT01964601','Stock',40,'REQ',''),(192,'CT0196LL01','Stock',40,'REQ',''),
(193,'CT0196MM01','Stock',40,'REQ',''),(194,'CT0196SS01','Stock',40,'REQ',''),(195,'CT0196XL01','Stock',40,'REQ',''),(196,'FBAPP064007','Stock',120,'OBS',''),
(197,'FBAPP064022','Stock',120,'OBS',''),(198,'APP063203','Stock',80,'OBS',''),(199,'MILAPP052103','Stock',60,'OBS',''),(200,'PEAPP052103','Stock',60,'OBS',''),
(201,'MILAPP0596153','Stock',60,'OBS',''),(202,'PEAPP0596153','Stock',60,'OBS',''),(203,'TWAP052001','Stock',72,'OBS',''),(204,'TWAP058501','Stock',72,'OBS',''),
(205,'TWAP058503','Stock',72,'OBS',''),(206,'TWCJRS0193LL01','Stock',32,'OBS',''),(207,'TWCJRS0193XL01','Stock',32,'OBS',''),(208,'TWCT3082LL26','Stock',36,'OBS',''),
(209,'TWCT3082LL72','Stock',36,'OBS',''),(210,'TWCT3082MM72','Stock',36,'OBS',''),(211,'TWHT016001','Stock',100,'OBS',''),(212,'TWHT016003','Stock',100,'OBS',''),
(213,'NHSPLTR40320615U','NHSP',40,'',''),(214,'NHSPLTR40320815U','NHSP',40,'',''),(215,'NHSPLTR40321015U','NHSP',40,'',''),(216,'NHSPLTR40321215U','NHSP',40,'',''),
(217,'NHSPLTR40321415U','NHSP',40,'',''),(218,'NHSPLTR40321615U','NHSP',40,'',''),(219,'NHSPLTR40321815U','NHSP',40,'',''),(220,'NHSPLTR40322015U','NHSP',40,'',''),
(221,'NHSPLTR40322215U','NHSP',40,'',''),(222,'NHSPLTR40322415U','NHSP',40,'',''),(223,'NHSPLTR40322615U','NHSP',40,'',''),(224,'NHSPLTR40322815U','NHSP',40,'',''),
(225,'NHSPLTR40323015U','NHSP',40,'',''),(226,'NHSPLTR40323215U','NHSP',40,'',''),(227,'NHSPLTR40323415U','NHSP',40,'',''),(228,'NHSPLTR40323615U','NHSP',40,'',''),
(229,'NHSPLTR40323815U','NHSP',40,'',''),(230,'NHSPTT06480601/06','NHSP',40,'',''),(231,'NHSPTT06480801/06','NHSP',40,'',''),(232,'NHSPTT06481001/06','NHSP',40,'',''),
(233,'NHSPTT06481201/06','NHSP',40,'',''),(234,'NHSPTT06481401/06','NHSP',40,'',''),(235,'NHSPTT06481601/06','NHSP',40,'',''),(236,'NHSPTT06481801/06','NHSP',40,'',''),
(237,'NHSPTT06482001/06','NHSP',40,'',''),(238,'NHSPTT06482201/06','NHSP',40,'',''),(239,'NHSPTT06482401/06','NHSP',40,'',''),(240,'NHSPTT06482601/06','NHSP',40,'',''),
(241,'NHSPTT06482801/06','NHSP',40,'',''),(242,'NHSPTT06483001/06','NHSP',40,'',''),(243,'NHSPTT06483201/06','NHSP',40,'',''),(244,'NHSPTT06483401/06','NHSP',40,'',''),
(245,'NHSPTT06483601/06','NHSP',40,'',''),(246,'NHSPTT06483801/06','NHSP',40,'',''),(247,'NHSPLD90390601/06','NHSP',40,'',''),(248,'NHSPLD90390801/06','NHSP',40,'',''),
(249,'NHSPLD90391001/06','NHSP',40,'',''),(250,'NHSPLD90391201/06','NHSP',40,'',''),(251,'NHSPLD90391401/06','NHSP',40,'',''),(252,'NHSPLD90391601/06','NHSP',40,'',''),
(253,'NHSPLD90391801/06','NHSP',40,'',''),(254,'NHSPLD90392001/06','NHSP',40,'',''),(255,'NHSPLD90392201/06','NHSP',40,'',''),(256,'NHSPLD90392401/06','NHSP',40,'',''),
(257,'NHSPLD90392601/06','NHSP',40,'',''),(258,'NHSPLD90392801/06','NHSP',40,'',''),(259,'NHSPLD90393001/06','NHSP',40,'',''),(260,'NHSPLD90393201/06','NHSP',40,'',''),
(261,'NHSPLD90393401/06','NHSP',40,'',''),(262,'NHSPLD90393601/06','NHSP',40,'',''),(263,'NHSPLD90393801/06','NHSP',40,'',''),(264,'NHSPTT06480601/221','NHSP',40,'',''),
(265,'NHSPTT06480801/221','NHSP',40,'',''),(266,'NHSPTT06481001/221','NHSP',40,'',''),(267,'NHSPTT06481201/221','NHSP',40,'',''),(268,'NHSPTT06481401/221','NHSP',40,'',''),
(269,'NHSPTT06481601/221','NHSP',40,'',''),(270,'NHSPTT06481801/221','NHSP',40,'',''),(271,'NHSPTT06482001/221','NHSP',40,'',''),(272,'NHSPTT06482201/221','NHSP',40,'',''),
(273,'NHSPTT06482401/221','NHSP',40,'',''),(274,'NHSPTT06482601/221','NHSP',40,'',''),(275,'NHSPTT06482801/221','NHSP',40,'',''),(276,'NHSPTT06483001/221','NHSP',40,'',''),
(277,'NHSPTT06483201/221','NHSP',40,'',''),(278,'NHSPTT06483401/221','NHSP',40,'',''),(279,'NHSPTT06483601/221','NHSP',40,'',''),(280,'NHSPTT06483801/221','NHSP',40,'',''),
(281,'NHSPLD90390601/221','NHSP',40,'',''),(282,'NHSPLD90390801/221','NHSP',40,'',''),(283,'NHSPLD90391001/221','NHSP',40,'',''),(284,'NHSPLD90391201/221','NHSP',40,'',''),
(285,'NHSPLD90391401/221','NHSP',40,'',''),(286,'NHSPLD90391601/221','NHSP',40,'',''),(287,'NHSPLD90391801/221','NHSP',40,'',''),(288,'NHSPLD90392001/221','NHSP',40,'',''),
(289,'NHSPLD90392201/221','NHSP',40,'',''),(290,'NHSPLD90392401/221','NHSP',40,'',''),(291,'NHSPLD90392601/221','NHSP',40,'',''),(292,'NHSPLD90392801/221','NHSP',40,'',''),
(293,'NHSPLD90393001/221','NHSP',40,'',''),(294,'NHSPLD90393201/221','NHSP',40,'',''),(295,'NHSPTT06480601/01','NHSP',40,'',''),(296,'NHSPTT06480801/01','NHSP',40,'',''),
(297,'NHSPTT06481001/01','NHSP',40,'',''),(298,'NHSPTT06481201/01','NHSP',40,'',''),(299,'NHSPTT06481401/01','NHSP',40,'',''),(300,'NHSPTT06481601/01','NHSP',40,'',''),
(301,'NHSPTT06481801/01','NHSP',40,'',''),(302,'NHSPTT06482001/01','NHSP',40,'',''),(303,'NHSPTT06482201/01','NHSP',40,'',''),(304,'NHSPTT06482401/01','NHSP',40,'',''),
(305,'NHSPTT06482601/01','NHSP',40,'',''),(306,'NHSPTTG06493001/06','NHSP',40,'',''),(307,'NHSPTTG06493201/06','NHSP',40,'',''),(308,'NHSPTTG06493401/06','NHSP',40,'',''),
(309,'NHSPTTG06493601/06','NHSP',40,'',''),(310,'NHSPTTG06493801/06','NHSP',40,'',''),(311,'NHSPTTG06494001/06','NHSP',40,'',''),(312,'NHSPTTG06494201/06','NHSP',40,'',''),
(313,'NHSPTTG06494401/06','NHSP',40,'',''),(314,'NHSPTTG06494601/06','NHSP',40,'',''),(315,'NHSPTTG06494801/06','NHSP',40,'',''),(316,'NHSPTTG06495001/06','NHSP',40,'',''),
(317,'NHSPTTG06495201/06','NHSP',40,'',''),(318,'NHSPTTG06495401/06','NHSP',40,'',''),(319,'NHSPTTNCLTPS0692/01','NHSP',40,'',''),(320,'NHSPTTNCLTPS0892/01','NHSP',40,'',''),
(321,'NHSPTTNCLTPS1092/01','NHSP',40,'',''),(322,'NHSPTTNCLTPS1292/01','NHSP',40,'',''),(323,'NHSPTTNCLTPS1492/01','NHSP',40,'',''),(324,'NHSPTTNCLTPS1692/01','NHSP',40,'',''),
(325,'NHSPTTNCLTPS1892/01','NHSP',40,'',''),(326,'NHSPTTNCLTPS2092/01','NHSP',40,'',''),(327,'NHSPTTNCLTPS2292/01','NHSP',40,'',''),(328,'NHSPTTNCLTPS2492/01','NHSP',40,'',''),
(329,'NHSPTTNCLTPS2692/01','NHSP',40,'',''),(330,'NHSPTTNCLTPS2892/01','NHSP',40,'',''),(331,'NHSPTTNCMT3492/01','NHSP',40,'',''),(332,'NHSPTTNCMT3692/01','NHSP',40,'',''),
(333,'NHSPTTNCMT3892/01','NHSP',40,'',''),(334,'NHSPTTNCMT4092/01','NHSP',40,'',''),(335,'NHSPTTNCMT4292/01','NHSP',40,'',''),(336,'NHSPTTNCMT4492/01','NHSP',40,'',''),
(337,'NHSPTTNCMT4692/01','NHSP',40,'',''),(338,'NHSPTTNCMT4892/01','NHSP',40,'',''),(339,'NHSPTTNCMT5092/01','NHSP',40,'',''),(340,'NHSPMTR30892815U','NHSP',40,'',''),
(341,'NHSPMTR30893015U','NHSP',40,'',''),(342,'NHSPMTR30893215U','NHSP',40,'',''),(343,'NHSPMTR30893415U','NHSP',40,'',''),(344,'NHSPMTR30893615U','NHSP',40,'',''),
(345,'NHSPMTR30893815U','NHSP',40,'',''),(346,'NHSPMTR30894015U','NHSP',40,'',''),(347,'NHSPMTR30894215U','NHSP',40,'',''),(348,'NHSPMTR30894415U','NHSP',40,'',''),
(349,'NHSPMTR30894615U','NHSP',40,'',''),(350,'NHSPMTR30894815U','NHSP',40,'',''),(351,'NHSPMTR30895015U','NHSP',40,'',''),(352,'NHSPMTR30895215U','NHSP',40,'',''),
(353,'NHSPMTR30895415U','NHSP',40,'',''),(354,'NHSPTTG06493001/01','NHSP',40,'',''),(355,'NHSPTTG06493201/01','NHSP',40,'',''),(356,'NHSPTTG06493401/01','NHSP',40,'',''),
(357,'NHSPTTG06493601/01','NHSP',40,'',''),(358,'NHSPTTG06493801/01','NHSP',40,'',''),(359,'NHSPTTG06494001/01','NHSP',40,'',''),(360,'NHSPTTG06494201/01','NHSP',40,'',''),
(361,'NHSPTTG06494401/01','NHSP',40,'',''),(362,'NHSPTTG06494601/01','NHSP',40,'',''),(363,'NHSPTTG06494801/01','NHSP',40,'',''),(364,'NHSPTTG06495001/01','NHSP',40,'',''),
(365,'NHSPTTG06493001/221','NHSP',40,'',''),(366,'NHSPTTG06493201/221','NHSP',40,'',''),(367,'NHSPTTG06493401/221','NHSP',40,'',''),(368,'NHSPTTG06493601/221','NHSP',40,'',''),
(369,'NHSPTTG06493801/221','NHSP',40,'',''),(370,'NHSPTTG06494001/221','NHSP',40,'',''),(371,'NHSPTTG06494201/221','NHSP',40,'',''),(372,'NHSPTTG06494401/221','NHSP',40,'',''),
(373,'NHSPTTG06494601/221','NHSP',40,'',''),(374,'NHSPTTG06494801/221','NHSP',40,'',''),(375,'NHSPTTG06495001/221','NHSP',40,'',''),(376,'NHSPTTG06495201/221','NHSP',40,'',''),
(377,'NHSPTTG06495401/221','NHSP',40,'',''),(378,'NHSPTTG06495601/221','NHSP',40,'',''),(379,'AP3005ECO03','Stock',80,'',''),(380,'CICJ0193ECO5201','Stock',50,'',''),
(381,'CICJ0193ECOLL01','Stock',50,'',''),(382,'CICJ0193ECOMM01','Stock',50,'',''),(383,'CICJ0193ECOSS01','Stock',50,'',''),(384,'CICJ0193ECOXL01','Stock',50,'',''),
(385,'CICJ0193ECOXS01','Stock',50,'',''),(386,'CJ0193ECO5201','Stock',50,'',''),(387,'CJ0193ECOLL01','Stock',50,'',''),(388,'CJ0193ECOMM01','Stock',50,'',''),
(389,'CJ0193ECOSS01','Stock',50,'',''),(390,'CJ0193ECOXL01','Stock',50,'',''),(391,'CJ0193ECOXS01','Stock',50,'',''),(392,'CT3082ECOLL03','Stock',42,'',''),
(393,'CT3082ECOMM03','Stock',42,'',''),(394,'CT3082ECOSS03','Stock',42,'',''),(395,'CT3082ECOXL03','Stock',42,'',''),(396,'CT3082ECOXS03','Stock',42,'',''),
(397,'CT3082ECOXXL03','Stock',42,'',''),(398,'ALSCJM0193XS01','Bespoke-OH',40,'REQ',''),(399,'ALSCJM0193SS01','Bespoke-OH',40,'REQ',''),(400,'ALSCJM0193MM01','Bespoke-OH',40,'REQ',''),
(401,'ALSCJM0193LL01','Bespoke-OH',40,'REQ',''),(402,'ALSCJM0193XL01','Bespoke-OH',40,'REQ',''),(403,'ALSCJM01935201','Bespoke-OH',40,'REQ',''),(404,'ALSCJM01935401','Bespoke-OH',40,'REQ',''),
(405,'ALSCJM01935601','Bespoke-OH',40,'REQ',''),(406,'ALSCJM01936001','Bespoke-OH',40,'REQ',''),(407,'ALSCJM0193XS03','Bespoke-OH',40,'REQ',''),(408,'ALSCJM0193SS03','Bespoke-OH',40,'REQ',''),
(409,'ALSCJM0193MM03','Bespoke-OH',40,'REQ',''),(410,'ALSCJM0193LL03','Bespoke-OH',40,'REQ',''),(411,'ALSCJM0193XL03','Bespoke-OH',40,'REQ',''),(412,'ALSCJM01935203','Bespoke-OH',40,'REQ',''),
(413,'ALSCJM01935403','Bespoke-OH',40,'REQ',''),(414,'ALSCJM01935603','Bespoke-OH',40,'REQ',''),(415,'ALSCICJM0193XS03','Bespoke-OH',40,'REQ',''),(416,'ALSCICJM0193SS03','Bespoke-OH',40,'REQ',''),
(417,'ALSCICJM0193MM03','Bespoke-OH',40,'REQ',''),(418,'ALSCICJM0193LL03','Bespoke-OH',40,'REQ',''),(419,'ALSCICJM0193XL03','Bespoke-OH',40,'REQ',''),(420,'ALSCICJM01935203','Bespoke-OH',40,'REQ',''),
(421,'ALSCICJM01935403','Bespoke-OH',40,'REQ',''),(422,'ALSCICJM01935603','Bespoke-OH',40,'REQ',''),(423,'ALSCJ0193XS01','Bespoke-OH',40,'REQ',''),(424,'ALSCJ0193SS01','Bespoke-OH',40,'REQ',''),
(425,'ALSCJ0193MM01','Bespoke-OH',40,'REQ',''),(426,'ALSCJ0193LL01','Bespoke-OH',40,'REQ',''),(427,'ALSCJ0193XL01','Bespoke-OH',40,'REQ',''),(428,'ALSCJ01935201','Bespoke-OH',40,'REQ',''),
(429,'ALSCJ01935401','Bespoke-OH',40,'REQ',''),(430,'ALSCJ01935601','Bespoke-OH',40,'REQ',''),(431,'ALSCICJM0193XS01','Bespoke-OH',40,'REQ',''),(432,'ALSCICJM0193SS01','Bespoke-OH',40,'REQ',''),
(433,'ALSCICJM0193MM01','Bespoke-OH',40,'REQ',''),(434,'ALSCICJM0193LL01','Bespoke-OH',40,'REQ',''),(435,'ALSCICJM0193XL01','Bespoke-OH',40,'REQ',''),(436,'ALSCICJM01935201','Bespoke-OH',40,'REQ',''),
(437,'ALSCICJM01935401','Bespoke-OH',40,'REQ',''),(438,'ALSCICJM01935601','Bespoke-OH',40,'REQ',''),(439,'ALSCICJM01936001','Bespoke-OH',40,'REQ',''),(440,'ALSCICJ0193XS01','Stock',40,'REQ',''),
(441,'ALSCICJ0193SS01','Bespoke-OH',40,'REQ',''),(442,'ALSCICJ0193MM01','Bespoke-OH',40,'REQ',''),(443,'ALSCICJ0193LL01','Bespoke-OH',40,'REQ',''),(444,'ALSCICJ0193XL01','Bespoke-OH',40,'REQ',''),
(445,'ALSCICJ01935201','Bespoke-OH',40,'REQ',''),(446,'ALSCICJ01935401','Bespoke-OH',40,'REQ',''),(447,'ALSCICJ01935601','Bespoke-OH',40,'REQ',''),(448,'ALSCICJ01936001','Bespoke-OH',40,'REQ',''),
(449,'ALSCT3082XS03','Bespoke-OH',40,'REQ',''),(450,'ALSCT3082SS03','Bespoke-OH',40,'REQ',''),(451,'ALSCT3082MM03','Bespoke-OH',40,'REQ',''),(452,'ALSCT3082LL03','Bespoke-OH',40,'REQ',''),
(453,'ALSCT3082XL03','Bespoke-OH',40,'REQ',''),(454,'ALSCT3082XXL03','Bespoke-OH',40,'REQ',''),(455,'ALSCT30824803','Bespoke-OH',40,'REQ',''),(456,'ALSCT30825403','Bespoke-OH',40,'REQ',''),
(457,'ALSCT30825603','Bespoke-OH',40,'REQ',''),(458,'ALSCT30826003','Bespoke-OH',40,'REQ',''),(459,'ALSCT3082XS26','Bespoke-OH',40,'REQ',''),(460,'ALSCT3082SS26','Bespoke-OH',40,'REQ',''),
(461,'ALSCT3082MM26','Bespoke-OH',40,'REQ',''),(462,'ALSCT3082LL26','Bespoke-OH',40,'REQ',''),(463,'ALSCT3082XL26','Bespoke-OH',40,'REQ',''),(464,'ALSCT3082XXL26','Bespoke-OH',40,'REQ',''),
(465,'ALSCT30824826','Bespoke-OH',40,'REQ',''),(466,'ALSCT30825426','Bespoke-OH',40,'REQ',''),(467,'ALSAP300503','Bespoke-OH',80,'REQ',''),(468,'ALSAP300531','Bespoke-OH',60,'REQ',''),
(469,'ALSAP300547BS','Bespoke-OH',80,'REQ',''),(470,'OHCOAPP059614/200','Bespoke-OH',85,'REQ',''),(471,'OHCOAPP0596F14/200','Bespoke-OH',85,'REQ',''),(472,'OHCOAPP059914/200','Bespoke-OH',120,'REQ',''),
(473,'OHAP300503PC','Bespoke-OH',80,'',''),(474,'OHAP300515','Bespoke-OH',80,'',''),(475,'OHAP3005248','Bespoke-OH',80,'',''),(476,'OHAP300583','Bespoke-OH',80,'',''),
(477,'OHCJCUMBRIA3801','Bespoke-OH',40,'',''),(478,'OHCJCUMBRIA4001','Bespoke-OH',40,'',''),(479,'OHCJCUMBRIA4201','Bespoke-OH',40,'',''),(480,'OHCJCUMBRIA4401','Bespoke-OH',40,'',''),
(481,'OHCJCUMBRIA4601','Bespoke-OH',40,'',''),(482,'OHCJCUMBRIA4801','Bespoke-OH',40,'',''),(483,'OHCJCUMBRIA5001','Bespoke-OH',40,'',''),(484,'OHCJCUMBRIA5201','Bespoke-OH',40,'',''),
(485,'OHCJSCUMBRIA3401','Bespoke-OH',40,'',''),(486,'OHCJSCUMBRIA3601','Bespoke-OH',40,'',''),(487,'OHCJSCUMBRIA3801','Bespoke-OH',40,'',''),(488,'OHCJSCUMBRIA4001','Bespoke-OH',40,'',''),
(489,'OHCJSCUMBRIA4201','Bespoke-OH',40,'',''),(490,'OHCJSCUMBRIA4401','Bespoke-OH',40,'',''),(491,'OHCJSCUMBRIA4601','Bespoke-OH',40,'',''),(492,'OHCJSCUMBRIA4801','Bespoke-OH',40,'',''),
(493,'OHCJSCUMBRIA5001','Bespoke-OH',40,'',''),(494,'OHCJSCUMBRIA5201','Bespoke-OH',40,'',''),
/* Luke's additions, 17 Dec 2026 (Container Plan V3) */
(495,'CT01964826','Stock',40,'',''),(496,'CT01965028','Stock',40,'',''),(497,'CT01965428','Stock',40,'',''),(498,'CT30825403','Stock',42,'',''),
(499,'GC01983801','Stock',0,'OBS','OTHER'),(500,'GC01984001','Stock',0,'OBS','OTHER'),(501,'GC01984401','Stock',0,'OBS','OTHER'),
(502,'LABELA9200001','Trims',0,'','TRIM'),(503,'MESH2290901','Trims',0,'','TRIM'),(504,'TAXTABTIBECO16/01','Trims',0,'','TRIM');

IF OBJECT_ID('tempdb..#codes') IS NOT NULL DROP TABLE #codes;
IF OBJECT_ID('tempdb..#out')   IS NOT NULL DROP TABLE #out;

/* ------------------------- base code of any item: BULKxxx folds into xxx -- */
WITH
tib_items AS (
    SELECT  si.ItemID, LTRIM(RTRIM(si.Code)) COLLATE DATABASE_DEFAULT AS ItemCode,
            CASE WHEN LTRIM(RTRIM(si.Code)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(si.Code)), 5, 200)
                 ELSE LTRIM(RTRIM(si.Code)) END COLLATE DATABASE_DEFAULT AS Code,
            CASE WHEN LTRIM(RTRIM(si.Code)) LIKE 'BULK%' THEN 1 ELSE 0 END AS IsBulk,
            si.Name
    FROM    S200_LIVE.dbo.StockItem si
),
/* ------------------------------------------------ Tibard stock and POP -- */
tib_wh AS (
    SELECT  ti.Code,
            SUM(CASE WHEN ti.IsBulk = 1 THEN ISNULL(wi.ConfirmedQtyInStock,0) ELSE 0 END) AS StockBulk,
            SUM(CASE WHEN ti.IsBulk = 0 THEN ISNULL(wi.ConfirmedQtyInStock,0) ELSE 0 END) AS StockHome,
            SUM(ISNULL(wi.QuantityOnPOPOrder,0))                                           AS OnPOP
    FROM    tib_items ti
    JOIN    S200_LIVE.dbo.WarehouseItem wi ON wi.ItemID = ti.ItemID
    GROUP BY ti.Code
),
/* ----------------------------------------- Tibard live sales order lines -- */
sop_tib AS (
    SELECT  CASE WHEN LTRIM(RTRIM(sorl.ItemCode)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(sorl.ItemCode)), 5, 200)
                 ELSE LTRIM(RTRIM(sorl.ItemCode)) END COLLATE DATABASE_DEFAULT AS Code,
            SUM(sorl.LineQuantity - ISNULL(sorl.DespatchReceiptQuantity,0)) AS OnSOP
    FROM    S200_LIVE.dbo.SOPOrderReturn     sor
    JOIN    S200_LIVE.dbo.SOPOrderReturnLine sorl ON sorl.SOPOrderReturnID = sor.SOPOrderReturnID
    WHERE   sor.DocumentTypeID = 0 AND sor.DocumentStatusID = 0 AND sorl.LineTypeID = 0
      AND  (sorl.LineQuantity - ISNULL(sorl.DespatchReceiptQuantity,0)) > 0
    GROUP BY CASE WHEN LTRIM(RTRIM(sorl.ItemCode)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(sorl.ItemCode)), 5, 200)
                  ELSE LTRIM(RTRIM(sorl.ItemCode)) END
),
/* ------------------------------------------- Oliver Harvey, information -- */
oh AS (
    SELECT  CASE WHEN LTRIM(RTRIM(si.Code)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(si.Code)), 5, 200)
                 ELSE LTRIM(RTRIM(si.Code)) END COLLATE DATABASE_DEFAULT AS Code,
            SUM(ISNULL(wi.ConfirmedQtyInStock,0))  AS StockOH,
            SUM(ISNULL(wi.QuantityOnPOPOrder,0))   AS OnPOPOH
    FROM    OliverHarveyLive.dbo.StockItem si
    LEFT JOIN OliverHarveyLive.dbo.WarehouseItem wi ON wi.ItemID = si.ItemID
    GROUP BY CASE WHEN LTRIM(RTRIM(si.Code)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(si.Code)), 5, 200)
                  ELSE LTRIM(RTRIM(si.Code)) END
),
sop_oh AS (
    SELECT  CASE WHEN LTRIM(RTRIM(sorl.ItemCode)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(sorl.ItemCode)), 5, 200)
                 ELSE LTRIM(RTRIM(sorl.ItemCode)) END COLLATE DATABASE_DEFAULT AS Code,
            SUM(sorl.LineQuantity - ISNULL(sorl.DespatchReceiptQuantity,0)) AS OnSOP
    FROM    OliverHarveyLive.dbo.SOPOrderReturn     sor
    JOIN    OliverHarveyLive.dbo.SOPOrderReturnLine sorl ON sorl.SOPOrderReturnID = sor.SOPOrderReturnID
    WHERE   sor.DocumentTypeID = 0 AND sor.DocumentStatusID = 0 AND sorl.LineTypeID = 0
      AND  (sorl.LineQuantity - ISNULL(sorl.DespatchReceiptQuantity,0)) > 0
    GROUP BY CASE WHEN LTRIM(RTRIM(sorl.ItemCode)) LIKE 'BULK%' THEN SUBSTRING(LTRIM(RTRIM(sorl.ItemCode)), 5, 200)
                  ELSE LTRIM(RTRIM(sorl.ItemCode)) END
),
/* ------------------------------------------------ sales, the Sage views -- */
sales_tib AS (
    SELECT LTRIM(RTRIM(ItemCode)) COLLATE DATABASE_DEFAULT AS Code,
           SUM(ISNULL([3MSales],0)) AS S3, SUM(ISNULL([6MSales],0)) AS S6, SUM(ISNULL([12MSales],0)) AS S12
    FROM   S200_LIVE.dbo.bm_Tib_Sales_12_6_3_Grouped
    GROUP BY LTRIM(RTRIM(ItemCode))
),
sales_oh AS (
    SELECT LTRIM(RTRIM(ItemCode)) COLLATE DATABASE_DEFAULT AS Code,
           SUM(ISNULL([3MSales],0)) AS S3, SUM(ISNULL([6MSales],0)) AS S6, SUM(ISNULL([12MSales],0)) AS S12
    FROM   OliverHarveyLive.dbo.bm_OH_Sales_Grouped
    GROUP BY LTRIM(RTRIM(ItemCode))
),
/* ------------------------------------- preferred supplier, information -- */
supplier AS (
    SELECT  x.Code, x.SupplierAccountNumber, x.SupplierAccountName
    FROM (
        SELECT  LTRIM(RTRIM(si.Code)) COLLATE DATABASE_DEFAULT AS Code,
                pl.SupplierAccountNumber, pl.SupplierAccountName,
                ROW_NUMBER() OVER (PARTITION BY si.ItemID ORDER BY sis.Preferred DESC, sis.DateLastOrder DESC) AS rn
        FROM    S200_LIVE.dbo.StockItem si
        JOIN    S200_LIVE.dbo.StockItemSupplier sis ON sis.ItemID = si.ItemID
        JOIN    S200_LIVE.dbo.PLSupplierAccount pl  ON pl.PLSupplierAccountID = sis.SupplierID
        WHERE   si.Code NOT LIKE 'BULK%'
    ) x
    WHERE x.rn = 1
),
/* ----------------------------- Clockwork-looking codes not on the plan -- */
cw_candidates AS (
    SELECT DISTINCT ti.Code
    FROM   tib_items ti
    WHERE  ti.IsBulk = 1
    UNION
    SELECT DISTINCT LTRIM(RTRIM(si.Code)) COLLATE DATABASE_DEFAULT
    FROM   S200_LIVE.dbo.StockItem si
    JOIN   S200_LIVE.dbo.StockItemSupplier sis ON sis.ItemID = si.ItemID AND sis.Preferred = 1
    JOIN   S200_LIVE.dbo.PLSupplierAccount pl  ON pl.PLSupplierAccountID = sis.SupplierID
    WHERE  pl.SupplierAccountNumber = 'CLO003' AND si.Code NOT LIKE 'BULK%'
),
/* --------------------------------------------------- the row set -- */
codes AS (
    SELECT p.Seq, p.Code, p.Tab, p.CartonQty, p.Flag,
           CASE UPPER(LTRIM(RTRIM(ISNULL(p.Type,''))))
                WHEN ''      THEN 'Clockwork'
                WHEN 'CW'    THEN 'Clockwork'
                WHEN 'TRIM'  THEN 'Trims'
                WHEN 'OTHER' THEN 'Other supplier'
                ELSE 'Other supplier: ' + LTRIM(RTRIM(p.Type)) END AS Type
    FROM   @plan p
    UNION ALL
    SELECT 100000 + ROW_NUMBER() OVER (ORDER BY c.Code), c.Code, '', 0, '', 'NEW?'
    FROM   cw_candidates c
    LEFT JOIN @plan p ON p.Code = c.Code
    LEFT JOIN tib_wh  w ON w.Code = c.Code
    LEFT JOIN sop_tib s ON s.Code = c.Code
    WHERE  p.Code IS NULL
      AND (ISNULL(w.StockBulk,0) + ISNULL(w.StockHome,0) + ISNULL(w.OnPOP,0) + ISNULL(s.OnSOP,0)) > 0
)
SELECT
    c.Seq,
    c.Code                                                                        AS Code,          -- A
    LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(ISNULL(hn.Name, ISNULL(bn.Name, ISNULL(ohn.Name,''))),
        CHAR(9),' '), CHAR(13),' '), CHAR(10),' ')))                              AS Description,   -- B
    c.CartonQty                                                                   AS CartonQty,     -- C
    CAST(ISNULL(st.S12,0) + ISNULL(so.S12,0) AS int)                              AS Sales12M,      -- D
    CAST(ISNULL(st.S6,0)  + ISNULL(so.S6,0)  AS int)                              AS Sales6M,       -- E
    CAST(ISNULL(st.S3,0)  + ISNULL(so.S3,0)  AS int)                              AS Sales3M,       -- F
    CAST(ISNULL(w.StockBulk,0)               AS int)                              AS BulkStock,     -- G
    CAST(ISNULL(w.StockHome,0)               AS int)                              AS HomeStock,     -- H
    CAST(ISNULL(w.OnPOP,0)                   AS int)                              AS OnPOP,         -- I
    CAST(ISNULL(w.StockBulk,0) + ISNULL(w.StockHome,0) - ISNULL(sp.OnSOP,0) AS int) AS FreeStock,   -- J
    c.Flag                                                                        AS Flag,          -- K  OBS / REQ
    CAST(ISNULL(sp.OnSOP,0)                  AS int)                              AS OnSOP,         -- L
    CAST(ISNULL(o.StockOH,0)                 AS int)                              AS OHStock,       -- M
    CAST(ISNULL(soh.OnSOP,0)                 AS int)                              AS OHOnSOP,       -- N
    CAST(ISNULL(o.OnPOPOH,0)                 AS int)                              AS OHOnPOP,       -- O
    CAST(ISNULL(st.S6,0)                     AS int)                              AS Tib6M,         -- P
    CAST(ISNULL(so.S6,0)                     AS int)                              AS OH6M,          -- Q
    c.Tab                                                                         AS Tab,           -- R
    c.Type                                                                        AS Type,          -- S  Clockwork / Trims / Other supplier / NEW?
    LTRIM(RTRIM(ISNULL(sup.SupplierAccountNumber,'') + ' ' + ISNULL(sup.SupplierAccountName,''))) AS SageSupplier -- T
INTO    #out
FROM        codes c
LEFT JOIN   tib_items hn  ON hn.Code  = c.Code AND hn.IsBulk = 0
LEFT JOIN   tib_items bn  ON bn.Code  = c.Code AND bn.IsBulk = 1
LEFT JOIN   (SELECT LTRIM(RTRIM(Code)) COLLATE DATABASE_DEFAULT AS Code, MAX(Name) AS Name
             FROM OliverHarveyLive.dbo.StockItem GROUP BY LTRIM(RTRIM(Code))) ohn ON ohn.Code = c.Code
LEFT JOIN   tib_wh    w   ON w.Code   = c.Code
LEFT JOIN   sop_tib   sp  ON sp.Code  = c.Code
LEFT JOIN   oh        o   ON o.Code   = c.Code
LEFT JOIN   sop_oh    soh ON soh.Code = c.Code
LEFT JOIN   sales_tib st  ON st.Code  = c.Code
LEFT JOIN   sales_oh  so  ON so.Code  = c.Code
LEFT JOIN   supplier  sup ON sup.Code = c.Code;

/* ---- the one result: planner order, then any NEW? codes at the bottom ---- */
SELECT  Code, Description, CartonQty, Sales12M, Sales6M, Sales3M, BulkStock, HomeStock,
        OnPOP, FreeStock, Flag, OnSOP, OHStock, OHOnSOP, OHOnPOP, Tib6M, OH6M, Tab, Type, SageSupplier
FROM    #out
ORDER BY Seq;
