-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Oct 24, 2025 at 10:23 AM
-- Server version: 9.1.0
-- PHP Version: 8.3.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `stock_management`
--

-- --------------------------------------------------------

--
-- Table structure for table `articles`
--

DROP TABLE IF EXISTS `articles`;
CREATE TABLE IF NOT EXISTS `articles` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `nom` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `categorie` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `institution` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantite` decimal(10,2) NOT NULL DEFAULT '0.00',
  `unite_mesure` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Unit├®',
  `emplacement` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `etagere` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `statut` enum('Normal','Faible') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Normal',
  `type` enum('matiere_premiere','uniforme_fini') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'matiere_premiere',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_categorie` (`categorie`),
  KEY `idx_institution` (`institution`),
  KEY `idx_statut` (`statut`),
  KEY `idx_type` (`type`),
  KEY `idx_quantite` (`quantite`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
CREATE TABLE IF NOT EXISTS `categories` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `nom` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `unite_mesure` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Unit├®',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nom` (`nom`),
  KEY `idx_nom` (`nom`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `nom`, `description`, `unite_mesure`, `created_at`, `updated_at`) VALUES
('cb374352-b08b-11f0-8e63-18dbf201ea17', 'Tissus', 'Matières textiles pour la confection', 'Mètres', '2025-10-24 03:44:50', '2025-10-24 05:37:02'),
('cb3752a4-b08b-11f0-8e63-18dbf201ea17', 'Fils', 'Fils à coudre de différentes couleurs et épaisseurs', 'Bobines', '2025-10-24 03:44:50', '2025-10-24 05:37:02'),
('cb375cb2-b08b-11f0-8e63-18dbf201ea17', 'Boutons', 'Boutons métalliques et plastiques', 'Pièces', '2025-10-24 03:44:50', '2025-10-24 05:37:02'),
('cb375ddc-b08b-11f0-8e63-18dbf201ea17', 'Fermetures', 'Fermetures éclair et autres systèmes de fermeture', 'Pièces', '2025-10-24 03:44:50', '2025-10-24 05:37:02'),
('cb375f3b-b08b-11f0-8e63-18dbf201ea17', 'Accessoires', 'Accessoires divers pour uniformes', 'Pièces', '2025-10-24 03:44:50', '2025-10-24 05:37:02'),
('cb375fec-b08b-11f0-8e63-18dbf201ea17', 'Uniformes', 'Uniformes terminés prêts à être distribués', 'Unités', '2025-10-24 03:44:50', '2025-10-24 05:37:02');

-- --------------------------------------------------------

--
-- Table structure for table `commandes`
--

DROP TABLE IF EXISTS `commandes`;
CREATE TABLE IF NOT EXISTS `commandes` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `numero` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `institution` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `article` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantite` decimal(10,2) NOT NULL,
  `prix_unitaire` decimal(10,2) DEFAULT '0.00' COMMENT 'Prix unitaire de l''article',
  `montant` decimal(10,2) NOT NULL,
  `statut` enum('En attente','En production','Livrée') COLLATE utf8mb4_unicode_ci NOT NULL,
  `priorite` enum('Basse','Normale','Haute','Urgente') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Normale',
  `date_commande` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `date_livraison_prevue` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `numero` (`numero`),
  KEY `idx_numero` (`numero`),
  KEY `idx_institution` (`institution`),
  KEY `idx_statut` (`statut`),
  KEY `idx_priorite` (`priorite`),
  KEY `idx_date_commande` (`date_commande`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fournisseurs`
--

DROP TABLE IF EXISTS `fournisseurs`;
CREATE TABLE IF NOT EXISTS `fournisseurs` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `nom` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telephone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `adresse` text COLLATE utf8mb4_unicode_ci,
  `date_creation` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_nom` (`nom`),
  KEY `idx_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `historique`
--

DROP TABLE IF EXISTS `historique`;
CREATE TABLE IF NOT EXISTS `historique` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `action` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_activite` enum('connexion','commande','stock','mouvement','utilisateur','autre') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'autre',
  `table_concernee` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `record_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `utilisateur_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `utilisateur_nom` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `montant` decimal(10,2) DEFAULT NULL,
  `details` text COLLATE utf8mb4_unicode_ci,
  `date_action` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_utilisateur_id` (`utilisateur_id`),
  KEY `idx_table_concernee` (`table_concernee`),
  KEY `idx_type_activite` (`type_activite`),
  KEY `idx_date_action` (`date_action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `mouvements`
--

DROP TABLE IF EXISTS `mouvements`;
CREATE TABLE IF NOT EXISTS `mouvements` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `type` enum('Entrée Externe','Entrée Interne','Sortie Externe','Sortie Interne') COLLATE utf8mb4_unicode_ci NOT NULL,
  `article_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantite` decimal(10,2) NOT NULL,
  `date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `source_destination` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reference` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `utilisateur_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_article_id` (`article_id`),
  KEY `idx_utilisateur_id` (`utilisateur_id`),
  KEY `idx_type` (`type`),
  KEY `idx_date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
CREATE TABLE IF NOT EXISTS `sessions` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `utilisateur_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `refresh_token` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `derniere_activite` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `date_connexion` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `date_deconnexion` timestamp NULL DEFAULT NULL,
  `statut` enum('active','expired','logout') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  PRIMARY KEY (`id`),
  KEY `idx_utilisateur_id` (`utilisateur_id`),
  KEY `idx_token` (`token`),
  KEY `idx_refresh_token` (`refresh_token`),
  KEY `idx_statut` (`statut`),
  KEY `idx_derniere_activite` (`derniere_activite`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE IF NOT EXISTS `users` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT (uuid()),
  `nom_complet` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('Administrateur','Super Administrateur') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Administrateur',
  `telephone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `institution` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `statut` enum('Actif','D├®sactiv├®') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Actif',
  `date_creation` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_email` (`email`),
  KEY `idx_statut` (`statut`),
  KEY `idx_role` (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `nom_complet`, `email`, `password`, `role`, `telephone`, `institution`, `statut`, `date_creation`, `updated_at`) VALUES
('admin-001', 'Super Administrateur Principal', 'superadmin@military.gov', '$2a$10$gLxyQOSoM/TF2oReiopE0.jeFdy1jb1oqHIeyMnhOvTwiksmbpP/q', 'Super Administrateur', '+243 000 000 001', 'Armée Nationale - Quartier Général', 'Actif', '2025-10-24 03:44:50', '2025-10-24 05:48:05'),
('admin-002', 'Administrateur Division Est', 'admin@military.gov', '$2a$10$1O9Fp9LGoW/7/ydDk5iX9.bFSZ7AaPtFtGnuSVEFfOGt/a3rLvWLi', 'Administrateur', '+243 000 000 002', 'Armée Nationale - Division Est', 'Actif', '2025-10-24 03:44:50', '2025-10-24 05:48:05');

--
-- Constraints for dumped tables
--

--
-- Constraints for table `articles`
--
ALTER TABLE `articles`
  ADD CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`categorie`) REFERENCES `categories` (`nom`) ON UPDATE CASCADE;

--
-- Constraints for table `historique`
--
ALTER TABLE `historique`
  ADD CONSTRAINT `historique_ibfk_1` FOREIGN KEY (`utilisateur_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `mouvements`
--
ALTER TABLE `mouvements`
  ADD CONSTRAINT `mouvements_ibfk_1` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `mouvements_ibfk_2` FOREIGN KEY (`utilisateur_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `sessions`
--
ALTER TABLE `sessions`
  ADD CONSTRAINT `sessions_ibfk_1` FOREIGN KEY (`utilisateur_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
