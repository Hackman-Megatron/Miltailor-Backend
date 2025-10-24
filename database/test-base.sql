-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Oct 24, 2025 at 09:50 AM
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

--
-- Dumping data for table `articles`
--

INSERT INTO `articles` (`id`, `nom`, `categorie`, `institution`, `quantite`, `unite_mesure`, `emplacement`, `etagere`, `statut`, `type`, `created_at`, `updated_at`) VALUES
('d63416d9-b08b-11f0-8e63-18dbf201ea17', 'Tissu Kaki Standard 150cm', 'Tissus', 'Police', 550.00, 'Mètres', 'Entrepôt A', 'A1-01', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 04:46:12'),
('d634213e-b08b-11f0-8e63-18dbf201ea17', 'Tissu Camouflage Forêt', 'Tissus', 'Armée Nationale - Division Est', 35.00, 'Unité', 'Entrepôt B', 'B2-05', 'Faible', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 04:43:18'),
('d6342573-b08b-11f0-8e63-18dbf201ea17', 'Fil à coudre Noir - Bobine 5000m', 'Fils', 'Armée Nationale - Quartier Général', 200.00, 'Unité', 'Entrepôt A', 'A1-02', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d63427ea-b08b-11f0-8e63-18dbf201ea17', 'Fil à coudre Kaki - Bobine 5000m', 'Fils', 'Armée Nationale - Division Est', 150.00, 'Unité', 'Entrepôt B', 'B1-03', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d634298b-b08b-11f0-8e63-18dbf201ea17', 'Boutons Dorés 25mm', 'Boutons', 'Armée Nationale - Quartier Général', 5000.00, 'Unité', 'Entrepôt A', 'A2-01', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d6342b22-b08b-11f0-8e63-18dbf201ea17', 'Boutons Argentés 20mm', 'Boutons', 'Armée Nationale - Division Est', 30.00, 'Unité', 'Entrepôt B', 'B2-01', 'Faible', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d6342cc0-b08b-11f0-8e63-18dbf201ea17', 'Fermeture éclair 60cm Noir', 'Fermetures', 'Armée Nationale - Quartier Général', 800.00, 'Unité', 'Entrepôt A', 'A2-02', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d6342e9d-b08b-11f0-8e63-18dbf201ea17', 'Fermeture éclair 40cm Kaki', 'Fermetures', 'Armée Nationale - Division Est', 45.00, 'Unité', 'Entrepôt B', 'B2-02', 'Faible', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d63430f6-b08b-11f0-8e63-18dbf201ea17', 'Galon doré officier', 'Accessoires', 'Armée Nationale - Quartier Général', 300.00, 'Unité', 'Entrepôt A', 'A3-01', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d6343363-b08b-11f0-8e63-18dbf201ea17', '├ëcusson National brodé', 'Accessoires', 'Armée Nationale - Quartier Général', 1200.00, 'Unité', 'Entrepôt A', 'A3-02', 'Normal', 'matiere_premiere', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d6350dce-b08b-11f0-8e63-18dbf201ea17', 'Uniforme Tenue de Combat - Taille M', 'Uniformes', 'Armée Nationale - Quartier Général', 470.00, 'Unité', 'Entrep├┤t C', 'C1-01', 'Normal', 'uniforme_fini', '2025-10-24 03:45:08', '2025-10-24 04:43:18'),
('d63514c1-b08b-11f0-8e63-18dbf201ea17', 'Uniforme Tenue de Combat - Taille L', 'Uniformes', 'Armée Nationale - Quartier Général', 180.00, 'Unité', 'Entrep├┤t C', 'C1-02', 'Normal', 'uniforme_fini', '2025-10-24 03:45:08', '2025-10-24 04:43:18'),
('d63516fe-b08b-11f0-8e63-18dbf201ea17', 'Uniforme Tenue de Combat - Taille XL', 'Uniformes', 'Armée Nationale - Division Est', 40.00, 'Unité', 'Entrep├┤t D', 'D1-01', 'Faible', 'uniforme_fini', '2025-10-24 03:45:08', '2025-10-24 04:43:18'),
('d63518dc-b08b-11f0-8e63-18dbf201ea17', 'Uniforme Tenue de Cérémonie - Taille M', 'Uniformes', 'Armée Nationale - Quartier Général', 120.00, 'Unité', 'Entrep├┤t C', 'C2-01', 'Normal', 'uniforme_fini', '2025-10-24 03:45:08', '2025-10-24 05:10:51'),
('d6351ba3-b08b-11f0-8e63-18dbf201ea17', 'Uniforme Tenue de Cérémonie - Taille L', 'Uniformes', 'Armée Nationale - Division Est', 25.00, 'Unité', 'Entrep├┤t D', 'D2-01', 'Faible', 'uniforme_fini', '2025-10-24 03:45:08', '2025-10-24 05:10:51');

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

--
-- Dumping data for table `commandes`
--

INSERT INTO `commandes` (`id`, `numero`, `institution`, `article`, `quantite`, `prix_unitaire`, `montant`, `statut`, `priorite`, `date_commande`, `date_livraison_prevue`, `created_at`, `updated_at`) VALUES
('4cfdf38a-b0ba-11f0-8e63-18dbf201ea17', 'CMD-2025-0007', 'Armée', 'Uniforme Tenue de Combat - Taille M', 5.00, 5000.00, 25000.00, 'Livrée', 'Normale', '2025-10-24 09:17:45', '2025-10-27', '2025-10-24 09:17:45', '2025-10-24 09:18:08'),
('d636ece2-b08b-11f0-8e63-18dbf201ea17', 'CMD-2024-001', 'Division Ouest', 'Uniforme Tenue de Combat - Taille M', 150.00, 300.00, 45000.00, 'Livrée', 'Haute', '2025-10-24 03:45:08', '2024-11-15', '2025-10-24 03:45:08', '2025-10-24 08:45:59'),
('d636f4f8-b08b-11f0-8e63-18dbf201ea17', 'CMD-2024-002', 'Division Nord', 'Uniforme Tenue de Cérémonie - Taille L', 80.00, 400.00, 32000.00, 'En attente', 'Normale', '2025-10-24 03:45:08', '2024-11-30', '2025-10-24 03:45:08', '2025-10-24 08:45:59'),
('d636f813-b08b-11f0-8e63-18dbf201ea17', 'CMD-2024-003', 'Division Sud', 'Uniforme Tenue de Combat - Taille XL', 200.00, 300.00, 60000.00, 'En production', 'Urgente', '2025-10-24 03:45:08', '2024-11-10', '2025-10-24 03:45:08', '2025-10-24 08:45:59'),
('d636f9dc-b08b-11f0-8e63-18dbf201ea17', 'CMD-2024-004', 'Garde Présidentielle', 'Uniforme Tenue de Cérémonie - Taille M', 50.00, 500.00, 25000.00, '', 'Urgente', '2025-10-24 03:45:08', '2024-10-20', '2025-10-24 03:45:08', '2025-10-24 08:45:59'),
('d636fb4e-b08b-11f0-8e63-18dbf201ea17', 'CMD-2024-005', 'Division Est', 'Uniforme Tenue de Combat - Taille L', 120.00, 300.00, 36000.00, 'En attente', 'Normale', '2025-10-24 03:45:08', '2024-12-05', '2025-10-24 03:45:08', '2025-10-24 08:45:59'),
('d636fde4-b08b-11f0-8e63-18dbf201ea17', 'CMD-2024-006', 'Forces Spéciales', 'Uniforme Tenue de Combat - Taille M', 100.00, 350.00, 35000.00, '', 'Haute', '2025-10-24 03:45:08', '2024-10-15', '2025-10-24 03:45:08', '2025-10-24 08:45:59');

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

--
-- Dumping data for table `fournisseurs`
--

INSERT INTO `fournisseurs` (`id`, `nom`, `email`, `telephone`, `adresse`, `date_creation`, `updated_at`) VALUES
('158167f1-b092-11f0-8e63-18dbf201ea17', 'ggggg', 'gggggg@gmail.com', '+237690909090', 'hhhh', '2025-10-24 04:29:52', '2025-10-24 04:29:52');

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

--
-- Dumping data for table `historique`
--

INSERT INTO `historique` (`id`, `action`, `type_activite`, `table_concernee`, `record_id`, `utilisateur_id`, `utilisateur_nom`, `role`, `montant`, `details`, `date_action`) VALUES
('069fb221-b08d-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-002', 'Administrateur Division Est', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 03:53:39'),
('1583e1d7-b092-11f0-8e63-18dbf201ea17', 'Création', 'autre', 'fournisseurs', '0', 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Création du fournisseur ggggg', '2025-10-24 04:29:52'),
('221e06d9-b0ba-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 09:16:33'),
('2b583554-b0b3-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 08:26:42'),
('32585aa1-b0a1-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 06:18:02'),
('345aa187-b094-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 04:45:02'),
('4405fcc1-b091-11f0-8e63-18dbf201ea17', 'Déconnexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Déconnexion manuelle', '2025-10-24 04:24:00'),
('4cfefce3-b0ba-11f0-8e63-18dbf201ea17', 'Création de commande', 'commande', 'commandes', '0', 'admin-001', 'Super Administrateur Principal', 'Super Administrateur', 25000.00, '{\"numero\":\"CMD-2025-0007\",\"institution\":\"Armée\",\"article\":\"Uniforme Tenue de Combat - Taille M\",\"quantite\":5,\"prix_unitaire\":5000,\"montant\":25000}', '2025-10-24 09:17:45'),
('4dc72915-b0b7-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 08:56:17'),
('50fa0b49-b095-11f0-8e63-18dbf201ea17', 'Modification de commande', 'commande', 'commandes', 'd636ece2-b08b-11f0-8e63-18dbf201ea17', 'admin-001', 'Super Administrateur Principal', 'Super Administrateur', NULL, '{\"modifications\":{\"statut\":\"Livrée\"},\"ancien_statut\":\"En production\"}', '2025-10-24 04:53:00'),
('53899780-b097-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 05:07:23'),
('552c6f4c-b091-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 04:24:29'),
('565e68c5-b08d-11f0-8e63-18dbf201ea17', 'Déconnexion', 'autre', 'sessions', NULL, 'admin-002', 'Administrateur Division Est', NULL, NULL, 'Déconnexion manuelle', '2025-10-24 03:55:53'),
('5aced9e8-b0ba-11f0-8e63-18dbf201ea17', 'Modification de commande', 'commande', 'commandes', '4cfdf38a-b0ba-11f0-8e63-18dbf201ea17', 'admin-001', 'Super Administrateur Principal', 'Super Administrateur', NULL, '{\"modifications\":{\"statut\":\"Livrée\"},\"ancien_statut\":\"En attente\"}', '2025-10-24 09:18:08'),
('5dadd4be-b094-11f0-8e63-18dbf201ea17', 'Modification de mouvement', 'mouvement', 'mouvements', 'd639dcd8-b08b-11f0-8e63-18dbf201ea17', 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Modification: Sortie Interne de 100 unités pour Tissu Kaki Standard 150cm', '2025-10-24 04:46:12'),
('6d7bc2f1-b08d-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 03:56:32'),
('907776af-b099-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 05:23:24'),
('9c12665d-b099-11f0-8e63-18dbf201ea17', 'Modification de commande', 'commande', 'commandes', 'd636ece2-b08b-11f0-8e63-18dbf201ea17', 'admin-001', 'Super Administrateur Principal', 'Super Administrateur', NULL, '{\"modifications\":{\"statut\":\"Livrée\"},\"ancien_statut\":\"\"}', '2025-10-24 05:23:44'),
('a5939c26-b0a0-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-002', 'Administrateur Division Est', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 06:14:06'),
('be09007d-b0a8-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 07:12:03'),
('d994ffa9-b08e-11f0-8e63-18dbf201ea17', 'Modification de mouvement', 'mouvement', 'mouvements', 'd63c5402-b08b-11f0-8e63-18dbf201ea17', 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Modification: Entrée Interne de 50 unités pour Uniforme Tenue de Combat - Taille M', '2025-10-24 04:06:43'),
('e1c86edd-b08f-11f0-8e63-18dbf201ea17', 'Connexion', 'autre', 'sessions', NULL, 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Connexion depuis ::ffff:127.0.0.1', '2025-10-24 04:14:06'),
('e2acabe0-b0a0-11f0-8e63-18dbf201ea17', 'Déconnexion', 'autre', 'sessions', NULL, 'admin-002', 'Administrateur Division Est', NULL, NULL, 'Déconnexion manuelle', '2025-10-24 06:15:49'),
('f5ea9f73-b08f-11f0-8e63-18dbf201ea17', 'Modification de mouvement', 'mouvement', 'mouvements', 'd63c5402-b08b-11f0-8e63-18dbf201ea17', 'admin-001', 'Super Administrateur Principal', NULL, NULL, 'Modification: Entrée Externe de 50 unités pour Uniforme Tenue de Combat - Taille M', '2025-10-24 04:14:40');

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

--
-- Dumping data for table `mouvements`
--

INSERT INTO `mouvements` (`id`, `type`, `article_id`, `quantite`, `date`, `source_destination`, `reference`, `notes`, `utilisateur_id`, `created_at`, `updated_at`) VALUES
('d639dcd8-b08b-11f0-8e63-18dbf201ea17', 'Sortie Interne', 'd63416d9-b08b-11f0-8e63-18dbf201ea17', 100.00, '2025-10-19 03:45:08', 'Fournisseur TextilesRDC', 'BL-2024-089', '', 'admin-001', '2025-10-24 03:45:08', '2025-10-24 04:46:12'),
('d63b60ae-b08b-11f0-8e63-18dbf201ea17', 'Sortie Interne', 'd63416d9-b08b-11f0-8e63-18dbf201ea17', 50.00, '2025-10-21 03:45:08', 'Atelier de confection', 'BS-2024-023', NULL, 'admin-002', '2025-10-24 03:45:08', '2025-10-24 03:45:08'),
('d63c5402-b08b-11f0-8e63-18dbf201ea17', 'Entrée Externe', 'd6350dce-b08b-11f0-8e63-18dbf201ea17', 50.00, '2025-10-22 03:45:08', 'Atelier de confection', 'BE-2024-012', '', 'admin-001', '2025-10-24 03:45:08', '2025-10-24 04:14:40'),
('d63db715-b08b-11f0-8e63-18dbf201ea17', 'Sortie Externe', 'd6350dce-b08b-11f0-8e63-18dbf201ea17', 30.00, '2025-10-23 03:45:08', 'Division Ouest', 'BL-2024-156', NULL, 'admin-001', '2025-10-24 03:45:08', '2025-10-24 03:45:08');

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

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `utilisateur_id`, `token`, `refresh_token`, `ip_address`, `user_agent`, `derniere_activite`, `date_connexion`, `date_deconnexion`, `statut`) VALUES
('069cf093-b08d-11f0-8e63-18dbf201ea17', 'admin-002', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMiIsImVtYWlsIjoiYWRtaW5AbWlsaXRhcnkuZ292Iiwicm9sZSI6IkFkbWluaXN0cmF0ZXVyIiwiaWF0IjoxNzYxMjc4MDE5LCJleHAiOjE3NjEyNzg5MTl9.Sw2L1JJPRSHnqP6j3OtTJS8JcHhExtO7iD0BZPR4kSs', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMiIsImVtYWlsIjoiYWRtaW5AbWlsaXRhcnkuZ292IiwidHlwZSI6InJlZnJlc2giLCJpYXQiOjE3NjEyNzgwMTksImV4cCI6MTc2MTg4MjgxOX0.bpqfsFDeM-m78hU3CXgkDJ84t4Wyqqy1fKZqHr44zH8', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 03:55:53', '2025-10-24 03:53:39', '2025-10-24 03:55:53', 'logout'),
('221af592-b0ba-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyOTczOTMsImV4cCI6MTc2MTI5ODI5M30.HvoqrIgFFNUwlSyspQl-_fdWoiXL2_APlMMJ4n0F5gU', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI5NzM5MywiZXhwIjoxNzYxOTAyMTkzfQ.NCoEvxllhhOW-ZSSSTnLq38BHSFwEHOh0IrCBpSSm7Y', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 09:38:59', '2025-10-24 09:16:33', '2025-10-24 09:38:59', 'expired'),
('2b567648-b0b3-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyOTQ0MDIsImV4cCI6MTc2MTI5NTMwMn0.PNv3TA1CCn9jNDplLjM1y_ld6DsbdC4IGPQtMsN_3Ao', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI5NDQwMiwiZXhwIjoxNzYxODk5MjAyfQ.BDvhDcsWlN1pukNBxxEMPquJZLyV2_kXuoT_Mm8K58Y', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 08:42:39', '2025-10-24 08:26:42', '2025-10-24 08:42:39', 'expired'),
('32578cf0-b0a1-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyODY2ODIsImV4cCI6MTc2MTI4NzU4Mn0.kgxKfNtEXZT4b--pGGp-quluTuNYGF0A8lcTtTfbucY', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI4NjY4MiwiZXhwIjoxNzYxODkxNDgyfQ.MWLInB323-KsRyFov3i1-aQ4LzsX6fvJtrBOQ109Rvc', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 07:05:58', '2025-10-24 06:18:02', '2025-10-24 07:05:58', 'expired'),
('34596c28-b094-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyODExMDIsImV4cCI6MTc2MTI4MjAwMn0.XBwiRhya11ayQ9FSBXj3ByGtdATshjxHzz9bomAqK7s', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI4MTEwMiwiZXhwIjoxNzYxODg1OTAyfQ.BmQYAWHreDqHODHNPQxIZNRwrNdbe3ZjpH51yO-dCbk', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 05:06:39', '2025-10-24 04:45:02', '2025-10-24 05:06:39', 'expired'),
('4dc35c98-b0b7-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyOTYxNzcsImV4cCI6MTc2MTI5NzA3N30.XUiJ8D3yC-J-6Z0crrRLHfpyDXIC0E2x-UqoCp8xT9M', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI5NjE3NywiZXhwIjoxNzYxOTAwOTc3fQ.aknmAQRJevZLsXnaxSLerXvSsQiCoVj36ii-f4nXGDk', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 09:12:34', '2025-10-24 08:56:17', '2025-10-24 09:12:34', 'expired'),
('53888d90-b097-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyODI0NDMsImV4cCI6MTc2MTI4MzM0M30.yqSeuoG1rmTzAB_9xjbnHfFlrQToXA8qH_I9MfpsXsY', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI4MjQ0MywiZXhwIjoxNzYxODg3MjQzfQ.IKNxcTXZIHyA4jNYul5cNqm4lFn7_BB0vqlq_25Im0M', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 05:22:55', '2025-10-24 05:07:23', '2025-10-24 05:22:55', 'expired'),
('552b62c7-b091-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyNzk5NDEsImV4cCI6MTc2MTI4MDg0MX0.3lEwTEq0oEUjXvgI9oGPsDvbrwKTgOsxCsiaEmbF3G0', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI3OTk0MSwiZXhwIjoxNzYxODg0NzQxfQ.5Vq7JVh39zV35gq4Ehr0iSx4Wj0MoklB0LtMEXG4K2E', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 04:43:36', '2025-10-24 04:24:29', '2025-10-24 04:43:36', 'expired'),
('6d7a30ab-b08d-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyNzgxOTIsImV4cCI6MTc2MTI3OTA5Mn0.LKgOmOa3jxsFL0oQhWF7hjyBA78eUGvkpowx872vbyE', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI3ODE5MiwiZXhwIjoxNzYxODgyOTkyfQ.GOuZsg1uuwbAnCx8oJRJCyRP7Di10n7MHbjrPaydQ_s', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 04:12:22', '2025-10-24 03:56:32', '2025-10-24 04:12:22', 'expired'),
('907561c1-b099-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyODM0MDQsImV4cCI6MTc2MTI4NDMwNH0.gt9QUNh_cnWA8Qb6G0Oxkq2YckQA6qhnBqo33SDO15o', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI4MzQwNCwiZXhwIjoxNzYxODg4MjA0fQ.tJn1rAUNKoe8akHBVMVDR990pv-XH6nxVfGT1STEqeA', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 05:48:20', '2025-10-24 05:23:24', '2025-10-24 05:48:20', 'expired'),
('a5902dca-b0a0-11f0-8e63-18dbf201ea17', 'admin-002', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMiIsImVtYWlsIjoiYWRtaW5AbWlsaXRhcnkuZ292Iiwicm9sZSI6IkFkbWluaXN0cmF0ZXVyIiwiaWF0IjoxNzYxMjg2NDQ2LCJleHAiOjE3NjEyODczNDZ9.klMp_tvOcZl1UAibtWutJqA4d3eSzMvV-oAQln0VlJc', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMiIsImVtYWlsIjoiYWRtaW5AbWlsaXRhcnkuZ292IiwidHlwZSI6InJlZnJlc2giLCJpYXQiOjE3NjEyODY0NDYsImV4cCI6MTc2MTg5MTI0Nn0.lOCFKRqeGEpN6v2nz-FHdAyGMHcrrMnzTeZCVSWw6b8', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 06:15:49', '2025-10-24 06:14:06', '2025-10-24 06:15:49', 'logout'),
('be069a52-b0a8-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyODk5MjMsImV4cCI6MTc2MTI5MDgyM30.8ErrMVRM2OmOXRbL38UCCluwxT0femboMOuAlw3p4ZI', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI4OTkyMywiZXhwIjoxNzYxODk0NzIzfQ.wsg7f86WMnaed3LDBIINOmOhg-1BqW2DtT3jZ_AeUeI', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 08:26:08', '2025-10-24 07:12:03', '2025-10-24 08:26:08', 'expired'),
('e1c7288d-b08f-11f0-8e63-18dbf201ea17', 'admin-001', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJyb2xlIjoiU3VwZXIgQWRtaW5pc3RyYXRldXIiLCJpYXQiOjE3NjEyNzk3NzUsImV4cCI6MTc2MTI4MDY3NX0.XOF88V6g54wsU95FN3yqU6TUzcZNRf7KCK9DGu-mVy8', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImFkbWluLTAwMSIsImVtYWlsIjoic3VwZXJhZG1pbkBtaWxpdGFyeS5nb3YiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc2MTI3OTc3NSwiZXhwIjoxNzYxODg0NTc1fQ.8-41aWHDFGV7gyH4_ybrMwsv7wEOx-4NJnHPTbli0s8', '::ffff:127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:144.0) Gecko/20100101 Firefox/144.0', '2025-10-24 04:24:00', '2025-10-24 04:14:06', '2025-10-24 04:24:00', 'logout');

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
