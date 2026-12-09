-- ============================================================
-- PT OSI ELECTRONICS BATAM - LOGBOOK DIGITAL IQC
-- Complete Clean MySQL Dump for InfinityFree (if0_43310880_iqc)
-- ============================================================

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';
START TRANSACTION;
SET time_zone = '+07:00';

DROP TABLE IF EXISTS `audit_trails`;
DROP TABLE IF EXISTS `mrb_dispositions`;
DROP TABLE IF EXISTS `nest_processes`;
DROP TABLE IF EXISTS `defects`;
DROP TABLE IF EXISTS `measurements`;
DROP TABLE IF EXISTS `logbooks`;
DROP TABLE IF EXISTS `receivings`;
DROP TABLE IF EXISTS `defect_categories`;
DROP TABLE IF EXISTS `part_parameters`;
DROP TABLE IF EXISTS `parts`;
DROP TABLE IF EXISTS `suppliers`;
DROP TABLE IF EXISTS `instruments`;
DROP TABLE IF EXISTS `users`;
DROP TABLE IF EXISTS `sessions`;
DROP TABLE IF EXISTS `cache`;

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `nik` varchar(255) NOT NULL UNIQUE,
  `nip` varchar(255) DEFAULT NULL,
  `role` varchar(50) NOT NULL DEFAULT 'inspector_ee',
  `status_aktif` tinyint(1) NOT NULL DEFAULT 1,
  `shift` varchar(10) NOT NULL DEFAULT '1',
  `email` varchar(255) DEFAULT NULL UNIQUE,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `suppliers` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_supplier` varchar(50) NOT NULL UNIQUE,
  `nama_supplier` varchar(255) NOT NULL,
  `alamat` text DEFAULT NULL,
  `kontak` varchar(100) DEFAULT NULL,
  `negara_asal` varchar(100) NOT NULL DEFAULT 'Indonesia',
  `status_aktif` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `parts` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_part` varchar(50) NOT NULL UNIQUE,
  `nama_part` varchar(255) NOT NULL,
  `spesifikasi` text DEFAULT NULL,
  `kategori_komoditas` enum('ee_part','automotive','wire_harness') NOT NULL DEFAULT 'ee_part',
  `standar_aql` varchar(100) NOT NULL DEFAULT 'MIL-STD-105E AQL 0.65',
  `level_inspeksi` varchar(100) NOT NULL DEFAULT 'General Level II',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `part_parameters` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `part_id` bigint(20) UNSIGNED NOT NULL,
  `nama_parameter` varchar(150) NOT NULL,
  `nominal` decimal(12,4) DEFAULT NULL,
  `batas_min` decimal(12,4) DEFAULT NULL,
  `batas_max` decimal(12,4) DEFAULT NULL,
  `satuan` varchar(30) NOT NULL DEFAULT 'mm',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_part_parameters_part_id` (`part_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `defect_categories` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_defect` varchar(50) NOT NULL UNIQUE,
  `nama_defect` varchar(150) NOT NULL,
  `deskripsi` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `receivings` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `no_grn_iqa` varchar(50) NOT NULL UNIQUE,
  `tanggal_terima` datetime NOT NULL,
  `supplier_id` bigint(20) UNSIGNED NOT NULL,
  `part_id` bigint(20) UNSIGNED NOT NULL,
  `no_po` varchar(50) NOT NULL,
  `no_lot` varchar(50) NOT NULL,
  `qty_datang` int(11) NOT NULL,
  `status_antrean` enum('menunggu_inspeksi','dalam_inspeksi','selesai') NOT NULL DEFAULT 'menunggu_inspeksi',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_receivings_supplier_id` (`supplier_id`),
  KEY `idx_receivings_part_id` (`part_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `logbooks` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `receiving_id` bigint(20) UNSIGNED NOT NULL,
  `inspector_id` bigint(20) UNSIGNED NOT NULL,
  `qty_sampel` int(11) NOT NULL DEFAULT 5,
  `status` enum('draft','menunggu_penetapan','perlu_revisi','accept','return_to_vendor','scrap','rework') NOT NULL DEFAULT 'draft',
  `tanggal_inspeksi` datetime NOT NULL,
  `visual_packaging` varchar(50) DEFAULT 'ok',
  `visual_esd_moisture` varchar(50) DEFAULT 'ok',
  `visual_body` varchar(50) DEFAULT 'ok',
  `visual_terminal` varchar(50) DEFAULT 'ok',
  `visual_notes` text DEFAULT NULL,
  `date_code` varchar(50) DEFAULT NULL,
  `manufacturing_date` date DEFAULT NULL,
  `expiration_date` date DEFAULT NULL,
  `is_expired` tinyint(1) NOT NULL DEFAULT 0,
  `shelf_life_status` varchar(50) DEFAULT 'valid',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_logbooks_receiving_id` (`receiving_id`),
  KEY `idx_logbooks_inspector_id` (`inspector_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `measurements` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `logbook_id` bigint(20) UNSIGNED NOT NULL,
  `part_parameter_id` bigint(20) UNSIGNED NOT NULL,
  `sample_number` int(11) NOT NULL,
  `nilai_ukur` decimal(12,4) DEFAULT NULL,
  `status_toleransi` enum('pass','fail') NOT NULL DEFAULT 'pass',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_measurements_logbook_id` (`logbook_id`),
  KEY `idx_measurements_param_id` (`part_parameter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `defects` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `logbook_id` bigint(20) UNSIGNED NOT NULL,
  `defect_category_id` bigint(20) UNSIGNED NOT NULL,
  `qty_defect` int(11) NOT NULL DEFAULT 1,
  `tingkat_keparahan` enum('minor','major','critical') NOT NULL DEFAULT 'major',
  `deskripsi` text DEFAULT NULL,
  `foto_bukti` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_defects_logbook_id` (`logbook_id`),
  KEY `idx_defects_category_id` (`defect_category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `nest_processes` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `logbook_id` bigint(20) UNSIGNED NOT NULL,
  `inspector_id` bigint(20) UNSIGNED NOT NULL,
  `kronologi_masalah` text NOT NULL,
  `bukti_pendukung` varchar(255) DEFAULT NULL,
  `diajukan_pada` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_nest_logbook_id` (`logbook_id`),
  KEY `idx_nest_inspector_id` (`inspector_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `mrb_dispositions` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `logbook_id` bigint(20) UNSIGNED NOT NULL,
  `supervisor_id` bigint(20) UNSIGNED NOT NULL,
  `status_keputusan` enum('accept','return_to_vendor','scrap','rework','perlu_revisi') NOT NULL,
  `catatan` text NOT NULL,
  `diputuskan_pada` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_mrb_logbook_id` (`logbook_id`),
  KEY `idx_mrb_supervisor_id` (`supervisor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `audit_trails` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `aksi` varchar(100) NOT NULL,
  `objek_data` varchar(255) NOT NULL,
  `nilai_sebelum` text DEFAULT NULL,
  `nilai_sesudah` text DEFAULT NULL,
  `alamat_ip` varchar(45) DEFAULT NULL,
  `waktu` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_audit_trails_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `instruments` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `instrument_code` varchar(50) NOT NULL UNIQUE,
  `name` varchar(255) NOT NULL,
  `brand_model` varchar(255) NOT NULL,
  `measuring_range` varchar(255) NOT NULL,
  `calibration_due_date` date NOT NULL,
  `last_verified_at` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- EXACT DATA FROM LOCAL DATABASE (NO DUPLICATES)
-- ============================================================

-- Data for table `users` (6 rows)
LOCK TABLES `users` WRITE;
INSERT INTO `users` (`id`, `name`, `nik`, `nip`, `role`, `status_aktif`, `shift`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES (1, 'Hendra Wijaya', 'ADM-001', 'ADM-001', 'admin', 1, '1', 'admin@iqc.local', NULL, '$2y$12$1IaUu1YUdyBAAFUvV6AcaOqD0JOj7H2WNojWuO9n0UiOIQkyXPC3a', NULL, '2026-11-15 06:01:08', '2026-11-15 06:01:08');
INSERT INTO `users` (`id`, `name`, `nik`, `nip`, `role`, `status_aktif`, `shift`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES (2, 'Bambang Sudarsono', 'LOG-001', 'LOG-001', 'master_data', 1, '1', 'logistik@iqc.local', NULL, '$2y$12$JLpPgHpj3wShbfPEaU/zwOY00SahuYsLK4.rgfm6P45Rdkwqf84L2', NULL, '2026-11-15 06:01:08', '2026-11-15 06:01:08');
INSERT INTO `users` (`id`, `name`, `nik`, `nip`, `role`, `status_aktif`, `shift`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES (3, 'Kislistiyono', 'SPV-001', 'SPV-001', 'supervisor', 1, '1', 'supervisor@iqc.local', NULL, '$2y$12$bMg0cfQnlcF1Gwu7V1r1OepdvtHnyye5Gqn8Djws.jWP6z0tlO6Ym', NULL, '2026-11-15 06:01:08', '2026-11-15 06:01:08');
INSERT INTO `users` (`id`, `name`, `nik`, `nip`, `role`, `status_aktif`, `shift`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES (4, 'Serlin Yolanda', 'INS-EE-001', '3312411105', 'inspector_ee', 1, '1', 'serlin.yolanda@iqc.local', NULL, '$2y$12$o/.Ju.8jcnTpG3u9Hw1vzuWRpuSxSY/6MVaiM4DqW/ou2r2H5s/bK', NULL, '2026-11-15 06:01:08', '2026-11-15 06:01:08');
INSERT INTO `users` (`id`, `name`, `nik`, `nip`, `role`, `status_aktif`, `shift`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES (5, 'Rudi Hartono', 'INS-AUTO-001', '3312411106', 'inspector_automotive', 1, '2', 'rudi.hartono@iqc.local', NULL, '$2y$12$b8l.Xp4wi94KZYMJRe9s7uk.0sLumvOvj13TUrKdjD77Q7freUqwi', NULL, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `users` (`id`, `name`, `nik`, `nip`, `role`, `status_aktif`, `shift`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES (6, 'Ahmad Fauzi', 'INS-WH-001', '3312411107', 'inspector_wire_harness', 1, '1', 'ahmad.fauzi@iqc.local', NULL, '$2y$12$1u3PapPWc4EL7m9/Hp.SYuYNfoVO9Aps607B6p9fz16THp34v24Y2', NULL, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
UNLOCK TABLES;

-- Data for table `suppliers` (7 rows)
LOCK TABLES `suppliers` WRITE;
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (1, 'SUP-STM-01', 'PT STMicroelectronics Indonesia', 'Jl. Beringin Mukakuning, Batamindo Industrial Park, Batam', '+62 778 611200', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (2, 'SUP-TDK-02', 'PT TDK Electronics Indonesia', 'Kawasan Industri Panbil Lot 1-4, Mukakuning, Batam', '+62 778 404100', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (3, 'SUP-OMR-03', 'PT Omron Manufacturing Indonesia', 'EJIP Industrial Park Plot 5C, Cikarang Selatan, Bekasi', '+62 21 8970111', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (4, 'SUP-TXI-04', 'PT Texas Instruments Batam', 'Batamindo Industrial Park Blok 12, Batam', '+62 778 611500', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (5, 'SUP-HRS-05', 'PT Hirose Electric Indonesia', 'EJIP Industrial Park Plot 3B-1, Cikarang, Jawa Barat', '+62 21 8970222', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (6, 'SUP-YAZ-06', 'PT Yazaki Wiring Technologies', 'Kota Bukit Indah Industrial Estate, Purwakarta', '+62 264 351888', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `suppliers` (`id`, `kode_supplier`, `nama_supplier`, `alamat`, `kontak`, `negara_asal`, `status_aktif`, `created_at`, `updated_at`) VALUES (7, 'SUP-DEN-07', 'PT Denso Indonesia', 'Kawasan Industri MM2100 Blok KK, Cikarang Barat', '+62 21 8980333', 'Indonesia', 1, '2026-11-15 06:01:09', '2026-11-15 06:01:09');
UNLOCK TABLES;

-- Data for table `parts` (7 rows)
LOCK TABLES `parts` WRITE;
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (1, 'EE-MCU-3204-STM', 'Microcontroller 32-Bit ARM Cortex-M4', 'LQFP-64 Package, 168MHz, 512KB Flash, RoHS Compliant', 'ee_part', 'MIL-STD-105E AQL 0.65', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (2, 'CAP-CER-0805-10U', 'SMD Ceramic Chip Capacitor 10µF 25V', 'Package 0805 X7R ±10%, Tape & Reel Packaging', 'ee_part', 'MIL-STD-105E AQL 1.0', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (3, 'IC-REG-LM2596-5V', 'Step-Down Voltage Regulator IC 5.0V 3A', 'TO-263-5 Surface Mount, Fixed 5.0V Output', 'ee_part', 'MIL-STD-105E AQL 0.65', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (4, 'AUTO-RLY-12V-40A', 'Automotive Power Relay 12V 40A Sealed', 'ISO Micro 280 Terminal, IP67 Dust/Water Resistant', 'automotive', 'MIL-STD-105E AQL 0.40', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (5, 'AUTO-SNS-SPD-01', 'Wheel Speed Sensor Magnetic Pickup', 'Hall Effect Wheel Speed Sensor, Operating -40C to 125C', 'automotive', 'MIL-STD-105E AQL 0.40', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (6, 'WH-CONN-HDR-20P', 'Wire Harness Header Connector 20-Pin 2.54mm', 'Dual Row Shrouded Header with Positive Locking Mechanism', 'wire_harness', 'MIL-STD-105E AQL 1.0', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `parts` (`id`, `kode_part`, `nama_part`, `spesifikasi`, `kategori_komoditas`, `standar_aql`, `level_inspeksi`, `created_at`, `updated_at`) VALUES (7, 'WH-CBL-UL1007-22', 'Hook-Up Lead Wire UL1007 AWG22 PVC Stranded', '300V 80C tinned copper wire, 1000ft reel', 'wire_harness', 'MIL-STD-105E AQL 1.0', 'General Level II', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
UNLOCK TABLES;

-- Data for table `part_parameters` (15 rows)
LOCK TABLES `part_parameters` WRITE;
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (1, 1, 'Panjang Body (mm)', 14, 13.9, 14.1, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (2, 1, 'Lebar Body (mm)', 14, 13.9, 14.1, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (3, 1, 'Pin Pitch (mm)', 0.5, 0.45, 0.55, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (4, 2, 'Panjang (mm)', 2, 1.9, 2.1, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (5, 2, 'Lebar (mm)', 1.25, 1.15, 1.35, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (6, 2, 'Kapasitansi (µF)', 10, 9, 11, 'µF', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (7, 3, 'Output Voltage (V)', 5, 4.85, 5.15, 'V', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (8, 3, 'Quiescent Current (mA)', 5, 4, 6, 'mA', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (9, 4, 'Coil Resistance (Ω)', 85, 80, 90, 'Ω', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (10, 4, 'Pull-in Voltage (V)', 7.5, 7, 8, 'V', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (11, 4, 'Terminal Width (mm)', 6.3, 6.2, 6.4, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (12, 5, 'Internal Resistance (Ω)', 1200, 1100, 1300, 'Ω', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (13, 6, 'Pin Pitch (mm)', 2.54, 2.49, 2.59, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (14, 6, 'Terminal Insertion Force (N)', 25, 20, 30, 'N', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `part_parameters` (`id`, `part_id`, `nama_parameter`, `nominal`, `batas_min`, `batas_max`, `satuan`, `created_at`, `updated_at`) VALUES (15, 7, 'Outer Diameter (mm)', 1.6, 1.5, 1.7, 'mm', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
UNLOCK TABLES;

-- Data for table `defect_categories` (6 rows)
LOCK TABLES `defect_categories` WRITE;
INSERT INTO `defect_categories` (`id`, `kode_defect`, `nama_defect`, `deskripsi`, `created_at`, `updated_at`) VALUES (1, 'DEF-PIN-01', 'Solder Bridge / Pin Bent', 'Pin bengkok, patah, atau terdapat short solder bridge antar pin IC.', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `defect_categories` (`id`, `kode_defect`, `nama_defect`, `deskripsi`, `created_at`, `updated_at`) VALUES (2, 'DEF-PKG-02', 'Damaged Packaging / Seal Void', 'Kemasan reel atau moisture barrier bag sobek atau HIC (Humidity Indicator) berubah warna.', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `defect_categories` (`id`, `kode_defect`, `nama_defect`, `deskripsi`, `created_at`, `updated_at`) VALUES (3, 'DEF-OX-03', 'Lead Pin Oxidation / Tarnish', 'Oksidasi pada terminal atau kaki komponen yang mengganggu solderability.', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `defect_categories` (`id`, `kode_defect`, `nama_defect`, `deskripsi`, `created_at`, `updated_at`) VALUES (4, 'DEF-CRK-04', 'Ceramic Body Crack / Chipping', 'Retakan mikro atau gumpil pada body keramik kapasitor atau IC mold package.', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `defect_categories` (`id`, `kode_defect`, `nama_defect`, `deskripsi`, `created_at`, `updated_at`) VALUES (5, 'DEF-POL-05', 'Reverse Polarity / Marking Erased', 'Orientasi marking dot pin 1 terbalik atau kode part pudar/terhapus.', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `defect_categories` (`id`, `kode_defect`, `nama_defect`, `deskripsi`, `created_at`, `updated_at`) VALUES (6, 'DEF-INS-06', 'Terminal Crimping Loose / Pull-out', 'Crimping terminal wire harness longgar atau tidak tahan uji tarik.', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
UNLOCK TABLES;

-- Data for table `receivings` (34 rows)
LOCK TABLES `receivings` WRITE;
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (5, 'GRN-202611-005', '2026-11-13 06:01:09', 4, 3, 'PO-2026-EE-0870', 'LOT-TXI-4480D', 3200, 'selesai', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (6, 'GRN-202611-006', '2026-11-12 06:01:09', 3, 1, 'PO-2026-EE-0865', 'LOT-OMR-7711C', 1500, 'dalam_inspeksi', '2026-11-15 06:01:09', '2026-11-15 06:01:09');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (7, 'GRN-202611-007', '2026-11-14 06:01:10', 5, 6, 'PO-2026-WH-0439', 'LOT-HRS-8899Z', 2000, 'dalam_inspeksi', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (8, 'GRN-202610-091', '2026-11-08 06:01:10', 1, 1, 'PO-HIST-001', 'LOT-HIST-901', 4000, 'selesai', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (9, 'GRN-202610-092', '2026-11-09 06:01:10', 1, 2, 'PO-HIST-002', 'LOT-HIST-902', 4000, 'selesai', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (10, 'GRN-202610-093', '2026-11-10 06:01:10', 1, 4, 'PO-HIST-003', 'LOT-HIST-903', 4000, 'selesai', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (11, 'GRN-202610-094', '2026-11-11 06:01:10', 1, 6, 'PO-HIST-004', 'LOT-HIST-904', 4000, 'selesai', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (12, 'GRN-202610-095', '2026-11-12 06:01:10', 1, 1, 'PO-HIST-005', 'LOT-HIST-905', 4000, 'selesai', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (13, 'GRN-202610-096', '2026-11-13 06:01:10', 1, 2, 'PO-HIST-006', 'LOT-HIST-906', 4000, 'selesai', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (98, 'GR-202611-0176', '2026-11-18 12:02:55', 3, 5, 'PO-2026-AUTO-9639', 'LOT-OMR-2625C', 24100, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (99, 'GR-202611-0177', '2026-11-18 06:24:55', 5, 4, 'PO-2026-AUTO-8096', 'LOT-HIR-2611J', 16000, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (100, 'GR-202611-0178', '2026-11-17 04:04:55', 7, 4, 'PO-2026-AUTO-2925', 'LOT-DEN-2627K', 5100, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (101, 'GR-202611-0179', '2026-11-18 18:16:55', 1, 4, 'PO-2026-AUTO-1134', 'LOT-STM-2646C', 22300, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (102, 'GR-202611-0180', '2026-11-18 01:07:55', 3, 4, 'PO-2026-AUTO-8861', 'LOT-OMR-2611A', 5600, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (103, 'GR-202611-0181', '2026-11-16 16:46:55', 6, 7, 'PO-2026-WH-9228', 'LOT-YAZ-2639B', 24800, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (104, 'GR-202611-0182', '2026-11-18 14:34:55', 6, 7, 'PO-2026-WH-1537', 'LOT-YAZ-2610D', 8600, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (105, 'GR-202611-0183', '2026-11-18 01:28:55', 2, 6, 'PO-2026-WH-9841', 'LOT-TDK-2634M', 1100, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (106, 'GR-202611-0184', '2026-11-17 12:04:55', 5, 6, 'PO-2026-WH-6289', 'LOT-HIR-2639U', 18000, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (107, 'GR-202611-0185', '2026-11-18 15:47:55', 7, 6, 'PO-2026-WH-5916', 'LOT-DEN-2611G', 17600, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (108, 'GR-202611-0186', '2026-11-18 02:00:55', 7, 6, 'PO-2026-WH-5334', 'LOT-DEN-2640V', 9400, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (109, 'GR-202611-0187', '2026-11-16 02:35:55', 3, 6, 'PO-2026-WH-7948', 'LOT-OMR-2631U', 12200, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (110, 'GR-202611-0188', '2026-11-18 15:23:55', 6, 6, 'PO-2026-WH-1898', 'LOT-YAZ-2636A', 16300, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (111, 'GR-202611-0189', '2026-11-17 22:09:55', 7, 6, 'PO-2026-WH-9644', 'LOT-DEN-2647E', 21900, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (112, 'GR-202611-0190', '2026-11-17 18:35:55', 1, 6, 'PO-2026-WH-3487', 'LOT-STM-2645J', 17800, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (113, 'GR-202611-0191', '2026-11-18 19:11:55', 7, 6, 'PO-2026-WH-1102', 'LOT-DEN-2614J', 17100, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (114, 'GR-202611-0192', '2026-11-17 22:23:55', 3, 6, 'PO-2026-WH-5568', 'LOT-OMR-2644T', 15300, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (115, 'GR-202611-0193', '2026-11-17 05:40:55', 4, 6, 'PO-2026-WH-1683', 'LOT-TEX-2645A', 4300, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (116, 'GR-202611-0194', '2026-11-18 11:32:55', 2, 7, 'PO-2026-WH-3060', 'LOT-TDK-2623J', 11800, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (117, 'GR-202611-0195', '2026-11-18 00:15:55', 6, 7, 'PO-2026-WH-8408', 'LOT-YAZ-2618R', 24300, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (118, 'GR-202611-0196', '2026-11-16 23:33:55', 4, 7, 'PO-2026-WH-9604', 'LOT-TEX-2622B', 20700, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (119, 'GR-202611-0197', '2026-11-18 17:15:55', 5, 6, 'PO-2026-WH-7218', 'LOT-HIR-2622M', 5600, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (120, 'GR-202611-0198', '2026-11-18 02:31:55', 4, 7, 'PO-2026-WH-3798', 'LOT-TEX-2628C', 3900, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (121, 'GR-202611-0199', '2026-11-16 23:19:55', 4, 7, 'PO-2026-WH-7169', 'LOT-TEX-2614W', 21400, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `receivings` (`id`, `no_grn_iqa`, `tanggal_terima`, `supplier_id`, `part_id`, `no_po`, `no_lot`, `qty_datang`, `status_antrean`, `created_at`, `updated_at`) VALUES (122, 'GR-202611-0200', '2026-11-18 15:35:55', 7, 6, 'PO-2026-WH-7744', 'LOT-DEN-2633M', 4000, 'selesai', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
UNLOCK TABLES;

-- Data for table `logbooks` (34 rows)
LOCK TABLES `logbooks` WRITE;
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (1, 5, 4, 5, 'accept', '2026-11-13 06:01:09', '2026-11-15 06:01:09', '2026-11-15 06:01:09', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (2, 6, 4, 5, 'menunggu_penetapan', '2026-11-15 01:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (3, 7, 6, 5, 'perlu_revisi', '2026-11-14 20:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (4, 8, 4, 5, 'rework', '2026-11-09 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (5, 9, 4, 5, 'return_to_vendor', '2026-11-10 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (6, 10, 4, 5, 'accept', '2026-11-11 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (7, 11, 4, 5, 'rework', '2026-11-12 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (8, 12, 4, 5, 'scrap', '2026-11-13 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (9, 13, 4, 5, 'return_to_vendor', '2026-11-14 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10', 'pass', 'pass', 'pass', 'pass', NULL, NULL, NULL, NULL, 0, 'normal');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (19, 98, 5, 5, 'accept', '2026-11-18 15:32:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2641', '2026-10-15 00:00:00', '2028-10-15 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (20, 99, 5, 5, 'accept', '2026-11-18 10:57:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2642', '2026-10-22 00:00:00', '2028-10-22 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (21, 100, 5, 5, 'accept', '2026-11-17 05:41:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2639', '2026-10-01 00:00:00', '2028-10-01 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (22, 101, 5, 5, 'accept', '2026-11-18 19:44:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2644', '2026-11-05 00:00:00', '2028-11-05 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (23, 102, 5, 5, 'return_to_vendor', '2026-11-18 03:45:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'fail', 'pass', 'fail', 'pass', 'Minor chip or packaging dent detected during incoming visual inspection.', '2637', '2026-09-17 00:00:00', '2028-09-17 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (24, 103, 6, 5, 'scrap', '2026-11-16 19:16:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'fail', 'pass', 'fail', 'pass', 'Minor chip or packaging dent detected during incoming visual inspection.', '2641', '2026-10-15 00:00:00', '2028-10-15 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (25, 104, 6, 5, 'rework', '2026-11-18 16:57:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2638', '2026-09-24 00:00:00', '2028-09-24 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (26, 105, 6, 5, 'accept', '2026-11-18 04:44:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2643', '2026-10-29 00:00:00', '2028-10-29 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (27, 106, 6, 5, 'accept', '2026-11-17 14:30:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2642', '2026-10-22 00:00:00', '2028-10-22 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (28, 107, 6, 5, 'accept', '2026-11-18 20:03:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2638', '2026-09-24 00:00:00', '2028-09-24 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (29, 108, 6, 5, 'accept', '2026-11-18 05:27:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2636', '2026-09-10 00:00:00', '2028-09-10 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (30, 109, 6, 5, 'accept', '2026-11-16 06:59:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2636', '2026-09-10 00:00:00', '2028-09-10 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (31, 110, 6, 5, 'accept', '2026-11-18 18:45:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2639', '2026-10-01 00:00:00', '2028-10-01 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (32, 111, 6, 5, 'accept', '2026-11-18 00:32:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2642', '2026-10-22 00:00:00', '2028-10-22 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (33, 112, 6, 5, 'return_to_vendor', '2026-11-17 21:12:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2635', '2026-09-03 00:00:00', '2028-09-03 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (34, 113, 6, 5, 'scrap', '2026-11-18 23:27:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'fail', 'pass', 'fail', 'pass', 'Minor chip or packaging dent detected during incoming visual inspection.', '2638', '2026-09-24 00:00:00', '2028-09-24 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (35, 114, 6, 5, 'rework', '2026-11-18 03:02:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2637', '2026-09-17 00:00:00', '2028-09-17 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (36, 115, 6, 5, 'accept', '2026-11-17 08:55:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2646', '2026-11-19 00:00:00', '2028-11-19 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (37, 116, 6, 5, 'accept', '2026-11-18 12:57:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2646', '2026-11-19 00:00:00', '2028-11-19 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (38, 117, 6, 5, 'accept', '2026-11-18 04:25:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2636', '2026-09-10 00:00:00', '2028-09-10 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (39, 118, 6, 5, 'accept', '2026-11-17 01:02:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2640', '2026-10-08 00:00:00', '2028-10-08 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (40, 119, 6, 5, 'accept', '2026-11-18 19:42:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2635', '2026-09-03 00:00:00', '2028-09-03 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (41, 120, 6, 5, 'accept', '2026-11-18 04:43:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2644', '2026-11-05 00:00:00', '2028-11-05 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (42, 121, 6, 5, 'accept', '2026-11-17 02:56:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'pass', 'pass', 'pass', 'pass', 'All visual criteria conform to incoming quality standard.', '2636', '2026-09-10 00:00:00', '2028-09-10 00:00:00', 0, 'valid');
INSERT INTO `logbooks` (`id`, `receiving_id`, `inspector_id`, `qty_sampel`, `status`, `tanggal_inspeksi`, `created_at`, `updated_at`, `visual_packaging`, `visual_esd_moisture`, `visual_body`, `visual_terminal`, `visual_notes`, `date_code`, `manufacturing_date`, `expiration_date`, `is_expired`, `shelf_life_status`) VALUES (43, 122, 6, 5, 'return_to_vendor', '2026-11-18 19:47:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55', 'fail', 'pass', 'fail', 'pass', 'Minor chip or packaging dent detected during incoming visual inspection.', '2639', '2026-10-01 00:00:00', '2028-10-01 00:00:00', 0, 'valid');
UNLOCK TABLES;

-- Data for table `measurements` (255 rows)
LOCK TABLES `measurements` WRITE;
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (1, 1, 7, 1, 4.96, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (2, 1, 7, 2, 5.01, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (3, 1, 7, 3, 5.05, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (4, 1, 7, 4, 4.99, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (5, 1, 7, 5, 4.94, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (6, 1, 8, 1, 4.98, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (7, 1, 8, 2, 4.93, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (8, 1, 8, 3, 5.09, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (9, 1, 8, 4, 5, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (10, 1, 8, 5, 5.08, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (11, 2, 1, 1, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (12, 2, 1, 2, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (13, 2, 1, 3, 14.35, 'fail', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (14, 2, 1, 4, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (15, 2, 1, 5, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (16, 2, 2, 1, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (17, 2, 2, 2, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (18, 2, 2, 3, 14.35, 'fail', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (19, 2, 2, 4, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (20, 2, 2, 5, 14, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (21, 2, 3, 1, 0.5, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (22, 2, 3, 2, 0.5, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (23, 2, 3, 3, 14.35, 'fail', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (24, 2, 3, 4, 0.5, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (25, 2, 3, 5, 0.5, 'pass', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (35, 19, 12, 1, 1199, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (36, 19, 12, 2, 1197, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (37, 19, 12, 3, 1196, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (38, 19, 12, 4, 1201.2, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (39, 19, 12, 5, 1202.8, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (40, 20, 9, 1, 85.22, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (41, 20, 9, 2, 85.1, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (42, 20, 9, 3, 85.11, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (43, 20, 9, 4, 84.91, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (44, 20, 9, 5, 84.78, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (45, 20, 10, 1, 7.495, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (46, 20, 10, 2, 7.512, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (47, 20, 10, 3, 7.522, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (48, 20, 10, 4, 7.487, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (49, 20, 10, 5, 7.52, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (50, 20, 11, 1, 6.3, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (51, 20, 11, 2, 6.298, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (52, 20, 11, 3, 6.302, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (53, 20, 11, 4, 6.305, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (54, 20, 11, 5, 6.297, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (55, 21, 9, 1, 85.27, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (56, 21, 9, 2, 84.78, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (57, 21, 9, 3, 85.15, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (58, 21, 9, 4, 84.99, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (59, 21, 9, 5, 84.82, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (60, 21, 10, 1, 7.504, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (61, 21, 10, 2, 7.529, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (62, 21, 10, 3, 7.519, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (63, 21, 10, 4, 7.481, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (64, 21, 10, 5, 7.498, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (65, 21, 11, 1, 6.305, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (66, 21, 11, 2, 6.295, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (67, 21, 11, 3, 6.3, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (68, 21, 11, 4, 6.301, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (69, 21, 11, 5, 6.305, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (70, 22, 9, 1, 85.17, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (71, 22, 9, 2, 84.78, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (72, 22, 9, 3, 85.04, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (73, 22, 9, 4, 84.82, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (74, 22, 9, 5, 85.23, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (75, 22, 10, 1, 7.524, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (76, 22, 10, 2, 7.482, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (77, 22, 10, 3, 7.509, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (78, 22, 10, 4, 7.491, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (79, 22, 10, 5, 7.499, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (80, 22, 11, 1, 6.297, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (81, 22, 11, 2, 6.302, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (82, 22, 11, 3, 6.297, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (83, 22, 11, 4, 6.301, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (84, 22, 11, 5, 6.304, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (85, 23, 9, 1, 84.82, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (86, 23, 9, 2, 84.86, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (87, 23, 9, 3, 90.15, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (88, 23, 9, 4, 84.94, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (89, 23, 9, 5, 85.07, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (90, 23, 10, 1, 7.529, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (91, 23, 10, 2, 7.513, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (92, 23, 10, 3, 8.15, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (93, 23, 10, 4, 7.5, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (94, 23, 10, 5, 7.477, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (95, 23, 11, 1, 6.298, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (96, 23, 11, 2, 6.298, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (97, 23, 11, 3, 6.55, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (98, 23, 11, 4, 6.297, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (99, 23, 11, 5, 6.296, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (100, 24, 15, 1, 1.597, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (101, 24, 15, 2, 1.595, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (102, 24, 15, 3, 1.85, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (103, 24, 15, 4, 1.601, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (104, 24, 15, 5, 1.602, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (105, 25, 15, 1, 1.6, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (106, 25, 15, 2, 1.606, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (107, 25, 15, 3, 1.85, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (108, 25, 15, 4, 1.598, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (109, 25, 15, 5, 1.601, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (110, 26, 13, 1, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (111, 26, 13, 2, 2.541, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (112, 26, 13, 3, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (113, 26, 13, 4, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (114, 26, 13, 5, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (115, 26, 14, 1, 24.79, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (116, 26, 14, 2, 25.12, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (117, 26, 14, 3, 24.94, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (118, 26, 14, 4, 25.05, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (119, 26, 14, 5, 24.98, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (120, 27, 13, 1, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (121, 27, 13, 2, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (122, 27, 13, 3, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (123, 27, 13, 4, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (124, 27, 13, 5, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (125, 27, 14, 1, 25.24, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (126, 27, 14, 2, 24.81, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (127, 27, 14, 3, 25.03, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (128, 27, 14, 4, 24.72, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (129, 27, 14, 5, 24.72, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (130, 28, 13, 1, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (131, 28, 13, 2, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (132, 28, 13, 3, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (133, 28, 13, 4, 2.541, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (134, 28, 13, 5, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (135, 28, 14, 1, 24.71, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (136, 28, 14, 2, 24.77, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (137, 28, 14, 3, 24.79, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (138, 28, 14, 4, 25.12, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (139, 28, 14, 5, 24.96, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (140, 29, 13, 1, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (141, 29, 13, 2, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (142, 29, 13, 3, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (143, 29, 13, 4, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (144, 29, 13, 5, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (145, 29, 14, 1, 25.18, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (146, 29, 14, 2, 25.02, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (147, 29, 14, 3, 25.12, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (148, 29, 14, 4, 25.19, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (149, 29, 14, 5, 24.97, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (150, 30, 13, 1, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (151, 30, 13, 2, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (152, 30, 13, 3, 2.537, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (153, 30, 13, 4, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (154, 30, 13, 5, 2.541, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (155, 30, 14, 1, 25.18, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (156, 30, 14, 2, 24.8, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (157, 30, 14, 3, 24.97, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (158, 30, 14, 4, 25.27, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (159, 30, 14, 5, 25.1, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (160, 31, 13, 1, 2.537, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (161, 31, 13, 2, 2.537, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (162, 31, 13, 3, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (163, 31, 13, 4, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (164, 31, 13, 5, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (165, 31, 14, 1, 25.16, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (166, 31, 14, 2, 25.18, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (167, 31, 14, 3, 24.75, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (168, 31, 14, 4, 24.79, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (169, 31, 14, 5, 25.23, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (170, 32, 13, 1, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (171, 32, 13, 2, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (172, 32, 13, 3, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (173, 32, 13, 4, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (174, 32, 13, 5, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (175, 32, 14, 1, 25.17, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (176, 32, 14, 2, 25.06, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (177, 32, 14, 3, 24.84, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (178, 32, 14, 4, 25.04, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (179, 32, 14, 5, 24.92, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (180, 33, 13, 1, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (181, 33, 13, 2, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (182, 33, 13, 3, 2.74, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (183, 33, 13, 4, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (184, 33, 13, 5, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (185, 33, 14, 1, 25.12, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (186, 33, 14, 2, 24.78, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (187, 33, 14, 3, 30.15, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (188, 33, 14, 4, 25.23, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (189, 33, 14, 5, 25.08, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (190, 34, 13, 1, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (191, 34, 13, 2, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (192, 34, 13, 3, 2.74, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (193, 34, 13, 4, 2.537, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (194, 34, 13, 5, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (195, 34, 14, 1, 25.18, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (196, 34, 14, 2, 24.76, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (197, 34, 14, 3, 30.15, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (198, 34, 14, 4, 25.14, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (199, 34, 14, 5, 25.1, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (200, 35, 13, 1, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (201, 35, 13, 2, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (202, 35, 13, 3, 2.74, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (203, 35, 13, 4, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (204, 35, 13, 5, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (205, 35, 14, 1, 24.83, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (206, 35, 14, 2, 25.13, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (207, 35, 14, 3, 30.15, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (208, 35, 14, 4, 25.27, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (209, 35, 14, 5, 24.84, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (210, 36, 13, 1, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (211, 36, 13, 2, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (212, 36, 13, 3, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (213, 36, 13, 4, 2.537, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (214, 36, 13, 5, 2.542, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (215, 36, 14, 1, 24.99, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (216, 36, 14, 2, 25.08, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (217, 36, 14, 3, 25.03, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (218, 36, 14, 4, 24.75, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (219, 36, 14, 5, 24.99, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (220, 37, 15, 1, 1.602, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (221, 37, 15, 2, 1.601, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (222, 37, 15, 3, 1.597, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (223, 37, 15, 4, 1.603, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (224, 37, 15, 5, 1.597, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (225, 38, 15, 1, 1.595, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (226, 38, 15, 2, 1.606, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (227, 38, 15, 3, 1.602, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (228, 38, 15, 4, 1.599, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (229, 38, 15, 5, 1.6, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (230, 39, 15, 1, 1.606, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (231, 39, 15, 2, 1.602, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (232, 39, 15, 3, 1.6, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (233, 39, 15, 4, 1.604, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (234, 39, 15, 5, 1.598, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (235, 40, 13, 1, 2.541, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (236, 40, 13, 2, 2.541, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (237, 40, 13, 3, 2.537, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (238, 40, 13, 4, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (239, 40, 13, 5, 2.538, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (240, 40, 14, 1, 24.78, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (241, 40, 14, 2, 24.78, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (242, 40, 14, 3, 25.14, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (243, 40, 14, 4, 25.01, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (244, 40, 14, 5, 24.92, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (245, 41, 15, 1, 1.601, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (246, 41, 15, 2, 1.604, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (247, 41, 15, 3, 1.606, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (248, 41, 15, 4, 1.596, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (249, 41, 15, 5, 1.602, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (250, 42, 15, 1, 1.603, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (251, 42, 15, 2, 1.605, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (252, 42, 15, 3, 1.604, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (253, 42, 15, 4, 1.6, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (254, 42, 15, 5, 1.605, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (255, 43, 13, 1, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (256, 43, 13, 2, 2.54, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (257, 43, 13, 3, 2.74, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (258, 43, 13, 4, 2.539, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (259, 43, 13, 5, 2.543, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (260, 43, 14, 1, 24.88, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (261, 43, 14, 2, 25.24, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (262, 43, 14, 3, 30.15, 'fail', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (263, 43, 14, 4, 24.87, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `measurements` (`id`, `logbook_id`, `part_parameter_id`, `sample_number`, `nilai_ukur`, `status_toleransi`, `created_at`, `updated_at`) VALUES (264, 43, 14, 5, 24.9, 'pass', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
UNLOCK TABLES;

-- Data for table `defects` (7 rows)
LOCK TABLES `defects` WRITE;
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (1, 2, 1, 4, 'critical', 'Ditemukan pin 12 dan 13 bengkok parah (bent leads) pada 4 chip dalam reel 1.', 'defects/sample_bent_pin.jpg', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (2, 4, 1, 12, 'major', 'Defect historis untuk analisis Pareto IQC.', NULL, '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (3, 5, 4, 8, 'critical', 'Defect historis untuk analisis Pareto IQC.', NULL, '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (4, 6, 2, 5, 'minor', 'Defect historis untuk analisis Pareto IQC.', NULL, '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (5, 7, 6, 7, 'major', 'Defect historis untuk analisis Pareto IQC.', NULL, '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (6, 8, 3, 6, 'major', 'Defect historis untuk analisis Pareto IQC.', NULL, '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `defects` (`id`, `logbook_id`, `defect_category_id`, `qty_defect`, `tingkat_keparahan`, `deskripsi`, `foto_bukti`, `created_at`, `updated_at`) VALUES (7, 9, 5, 3, 'critical', 'Defect historis untuk analisis Pareto IQC.', NULL, '2026-11-15 06:01:10', '2026-11-15 06:01:10');
UNLOCK TABLES;

-- Data for table `nest_processes` (1 rows)
LOCK TABLES `nest_processes` WRITE;
INSERT INTO `nest_processes` (`id`, `logbook_id`, `inspector_id`, `kronologi_masalah`, `bukti_pendukung`, `diajukan_pada`, `created_at`, `updated_at`) VALUES (1, 2, 4, 'Pada saat inspeksi visual dan pengukuran sample #3, ditemukan anomali dimensi body dan pin pitch melengkung. Lot berpotensi menyebabkan solder bridging pada lini SMT jika langsung diproses.', 'nest/nest_evidence_001.pdf', '2026-11-15 02:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
UNLOCK TABLES;

-- Data for table `mrb_dispositions` (15 rows)
LOCK TABLES `mrb_dispositions` WRITE;
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (1, 1, 3, 'accept', 'Semua parameter dimensi dan output voltage dalam rentang toleransi standar. Lolos QC.', '2026-11-13 08:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (2, 3, 3, 'perlu_revisi', 'Mohon lakukan verifikasi ulang pada alat ukur Caliper No. CAL-04 dan ukur 5 sampel tambahan pada reel ke-2.', '2026-11-15 00:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (3, 4, 3, 'rework', 'Keputusan disposisi MRB telah disetujui berdasarkan SOP IQC.', '2026-11-09 09:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (4, 5, 3, 'return_to_vendor', 'Keputusan disposisi MRB telah disetujui berdasarkan SOP IQC.', '2026-11-10 09:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (5, 6, 3, 'accept', 'Keputusan disposisi MRB telah disetujui berdasarkan SOP IQC.', '2026-11-11 09:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (6, 7, 3, 'rework', 'Keputusan disposisi MRB telah disetujui berdasarkan SOP IQC.', '2026-11-12 09:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (7, 8, 3, 'scrap', 'Keputusan disposisi MRB telah disetujui berdasarkan SOP IQC.', '2026-11-13 09:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (8, 9, 3, 'return_to_vendor', 'Keputusan disposisi MRB telah disetujui berdasarkan SOP IQC.', '2026-11-14 09:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (18, 23, 3, 'return_to_vendor', 'MRB Disposition evaluated: return_to_vendor. Material non-conformance logged and supplier CAR initiated.', '2026-11-18 04:45:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (19, 24, 3, 'scrap', 'MRB Disposition evaluated: scrap. Material non-conformance logged and supplier CAR initiated.', '2026-11-16 20:16:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (20, 25, 3, 'rework', 'MRB Disposition evaluated: rework. Material non-conformance logged and supplier CAR initiated.', '2026-11-18 17:57:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (21, 33, 3, 'return_to_vendor', 'MRB Disposition evaluated: return_to_vendor. Material non-conformance logged and supplier CAR initiated.', '2026-11-17 22:12:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (22, 34, 3, 'scrap', 'MRB Disposition evaluated: scrap. Material non-conformance logged and supplier CAR initiated.', '2026-11-19 00:27:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (23, 35, 3, 'rework', 'MRB Disposition evaluated: rework. Material non-conformance logged and supplier CAR initiated.', '2026-11-18 04:02:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
INSERT INTO `mrb_dispositions` (`id`, `logbook_id`, `supervisor_id`, `status_keputusan`, `catatan`, `diputuskan_pada`, `created_at`, `updated_at`) VALUES (24, 43, 3, 'return_to_vendor', 'MRB Disposition evaluated: return_to_vendor. Material non-conformance logged and supplier CAR initiated.', '2026-11-18 20:47:55', '2026-11-18 20:53:55', '2026-11-18 20:53:55');
UNLOCK TABLES;

-- Data for table `audit_trails` (24 rows)
LOCK TABLES `audit_trails` WRITE;
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (1, 1, 'SYSTEM_INIT', 'Database Schema v5.0 (Proposal 12 Entities)', NULL, 'Database initialized with 12 entities and 6 roles', '127.0.0.1', '2026-11-10 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (2, 2, 'CREATE_GRN', 'Receiving GRN-202611-001 (Part: EE-MCU-3204-STM)', NULL, 'Lot LOT-STM-2610A Qty 2500 enrolled to incoming queue', '192.168.1.45', '2026-11-15 02:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (3, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-202611-003 (Part: AUTO-RLY-12V-40A, Komoditas: Automotive)', 'Inspector Role: inspector_ee (Commodity: ee_part)', 'BLOCKED: Komoditas material (automotive) tidak cocok dengan hak akses inspektur!', '192.168.1.88', '2026-11-15 03:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (4, 4, 'NEST_INITIATED', 'Logbook #2 (GRN-202611-006)', 'Status: draft', 'Status: menunggu_penetapan (Kronologi NEST diajukan ke Supervisor)', '192.168.1.88', '2026-11-15 02:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (5, 3, 'MRB_DISPOSITION', 'Logbook #1', 'Status: draft', 'Status: accept (Disposisi: Accept / Lolos)', '192.168.1.12', '2026-11-13 06:01:10', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (6, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-9869 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-15 06:01:14', '2026-11-15 06:01:14', '2026-11-15 06:01:14');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (7, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-2706 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-17 13:56:43', '2026-11-17 13:56:43', '2026-11-17 13:56:43');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (8, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-8365 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-17 14:17:39', '2026-11-17 14:17:39', '2026-11-17 14:17:39');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (9, 4, 'ROLE_ACCESS_DENIED', 'Route: receivings', 'User Role: inspector_ee', 'Required Roles: master_data, admin', '127.0.0.1', '2026-11-18 13:37:43', '2026-11-18 13:37:43', '2026-11-18 13:37:43');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (10, 4, 'ROLE_ACCESS_DENIED', 'Route: receivings', 'User Role: inspector_ee', 'Required Roles: master_data, admin', '127.0.0.1', '2026-11-18 13:38:07', '2026-11-18 13:38:07', '2026-11-18 13:38:07');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (11, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-4842 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 14:05:03', '2026-11-18 14:05:03', '2026-11-18 14:05:03');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (12, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-2388 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 14:06:47', '2026-11-18 14:06:47', '2026-11-18 14:06:47');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (13, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-1115 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 14:28:11', '2026-11-18 14:28:11', '2026-11-18 14:28:11');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (14, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-7265 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 14:46:20', '2026-11-18 14:46:20', '2026-11-18 14:46:20');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (15, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-5420 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 14:51:08', '2026-11-18 14:51:08', '2026-11-18 14:51:08');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (16, 4, 'LOGOUT', 'User Logout: Serlin Yolanda', NULL, NULL, '127.0.0.1', '2026-11-18 15:00:56', '2026-11-18 15:00:56', '2026-11-18 15:00:56');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (17, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-1548 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 15:13:04', '2026-11-18 15:13:04', '2026-11-18 15:13:04');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (18, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-1102 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 20:54:02', '2026-11-18 20:54:02', '2026-11-18 20:54:02');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (19, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-9660 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 20:54:56', '2026-11-18 20:54:56', '2026-11-18 20:54:56');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (20, 4, 'ROLE_ACCESS_DENIED', 'Route: receivings', 'User Role: inspector_ee', 'Required Roles: master_data, admin', '127.0.0.1', '2026-11-18 20:57:39', '2026-11-18 20:57:39', '2026-11-18 20:57:39');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (21, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-3701 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 21:02:15', '2026-11-18 21:02:15', '2026-11-18 21:02:15');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (22, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-202611-003 (Part: AUTO-RLY-12V-40A, Komoditas: Automotive)', 'Inspector Role: inspector_ee (EE Part Inspector)', 'BLOCKED: Material commodity (Automotive) does not match inspector authorization!', '127.0.0.1', '2026-11-18 21:02:40', '2026-11-18 21:02:40', '2026-11-18 21:02:40');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (23, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-5929 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 21:07:53', '2026-11-18 21:07:53', '2026-11-18 21:07:53');
INSERT INTO `audit_trails` (`id`, `user_id`, `aksi`, `objek_data`, `nilai_sebelum`, `nilai_sesudah`, `alamat_ip`, `waktu`, `created_at`, `updated_at`) VALUES (24, 4, 'POKA_YOKE_REJECTED', 'Receiving GRN-TEST-3206 (Part: AUTO-RLY-12V-40A)', 'Inspector: inspector_ee', 'BLOCKED by Poka-Yoke Guard', '127.0.0.1', '2026-11-18 21:31:12', '2026-11-18 21:31:12', '2026-11-18 21:31:12');
UNLOCK TABLES;

-- Data for table `instruments` (5 rows)
LOCK TABLES `instruments` WRITE;
INSERT INTO `instruments` (`id`, `instrument_code`, `name`, `brand_model`, `measuring_range`, `calibration_due_date`, `last_verified_at`, `created_at`, `updated_at`) VALUES (1, 'INS-CAL-01', 'Vernier Caliper Digital', 'Mitutoyo 500-196-30', '0 - 150 mm (Resolusi 0.01 mm)', '2027-05-15', '2026-11-15', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `instruments` (`id`, `instrument_code`, `name`, `brand_model`, `measuring_range`, `calibration_due_date`, `last_verified_at`, `created_at`, `updated_at`) VALUES (2, 'INS-MIC-01', 'Digital Outside Micrometer', 'Mitutoyo 293-240-30', '0 - 25 mm (Resolusi 0.001 mm)', '2027-06-20', '2026-11-15', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `instruments` (`id`, `instrument_code`, `name`, `brand_model`, `measuring_range`, `calibration_due_date`, `last_verified_at`, `created_at`, `updated_at`) VALUES (3, 'INS-DMM-01', 'Precision Digital Multimeter', 'Fluke 87V Industrial', '0 - 1000 V / Resistance / Capacitance', '2027-08-10', '2026-11-15', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `instruments` (`id`, `instrument_code`, `name`, `brand_model`, `measuring_range`, `calibration_due_date`, `last_verified_at`, `created_at`, `updated_at`) VALUES (4, 'INS-PIN-01', 'Pin Gauge Set Grade 1', 'EISEN EP Series', '0.200 - 10.000 mm (Toleransi +-0.001 mm)', '2027-11-01', '2026-11-15', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
INSERT INTO `instruments` (`id`, `instrument_code`, `name`, `brand_model`, `measuring_range`, `calibration_due_date`, `last_verified_at`, `created_at`, `updated_at`) VALUES (5, 'INS-OPT-01', 'High-Accuracy Optical Microscope', 'Keyence VHX-7000', 'Perbesaran 20x - 2000x 4K', '2027-09-30', '2026-11-15', '2026-11-15 06:01:10', '2026-11-15 06:01:10');
UNLOCK TABLES;

SET FOREIGN_KEY_CHECKS=1;
COMMIT;
