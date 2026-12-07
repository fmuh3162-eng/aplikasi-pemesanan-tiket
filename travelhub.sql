-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 07, 2026 at 05:43 AM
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
-- Database: `travelhub`
--

-- --------------------------------------------------------

--
-- Table structure for table `pemesanans`
--

CREATE TABLE `pemesanans` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `tiket_id` int NOT NULL,
  `tanggal` varchar(20) NOT NULL,
  `jumlah_penumpang` int DEFAULT '1',
  `kursi` text,
  `total_harga` int NOT NULL,
  `status` enum('pending','sukses','cancelled') DEFAULT 'pending',
  `metode_bayar` varchar(50) DEFAULT NULL,
  `kode_booking` varchar(50) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `pemesanans`
--

INSERT INTO `pemesanans` (`id`, `user_id`, `tiket_id`, `tanggal`, `jumlah_penumpang`, `kursi`, `total_harga`, `status`, `metode_bayar`, `kode_booking`, `created_at`) VALUES
(1, 5, 130, '2/12/2026', 1, '[\"A1\"]', 4000000, 'sukses', 'QRIS', 'TRV1796190915927', '2026-12-02 05:55:15'),
(2, 6, 130, '2/12/2026', 1, '[\"A1\"]', 4000000, 'sukses', 'QRIS', 'TRV1796196253605', '2026-12-02 07:24:13'),
(3, 6, 149, '2/12/2026', 1, '[\"A1\"]', 3600000, 'sukses', 'QRIS', 'TRV1796196587441', '2026-12-02 07:29:47');

-- --------------------------------------------------------

--
-- Table structure for table `tikets`
--

CREATE TABLE `tikets` (
  `id` int NOT NULL,
  `nama` varchar(200) NOT NULL,
  `gambar` varchar(50) DEFAULT NULL,
  `harga` int NOT NULL,
  `asal` varchar(100) NOT NULL,
  `tujuan` varchar(100) NOT NULL,
  `kategori` enum('pesawat','kereta','bus','hotel') NOT NULL,
  `kelas` varchar(50) DEFAULT NULL,
  `rating` decimal(3,1) DEFAULT '0.0',
  `fasilitas` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `tikets`
--

INSERT INTO `tikets` (`id`, `nama`, `gambar`, `harga`, `asal`, `tujuan`, `kategori`, `kelas`, `rating`, `fasilitas`, `created_at`) VALUES
(1, 'Garuda Indonesia', '✈️', 1500000, 'Jakarta', 'Bali', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 07:40:10'),
(2, 'Lion Air', '✈️', 850000, 'Jakarta', 'Surabaya', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 07:40:10'),
(3, 'Argo Bromo', '🚆', 450000, 'Jakarta', 'Surabaya', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 07:40:10'),
(4, 'Villa Padi', '🏡', 1500000, 'Ubud', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 07:40:10'),
(5, 'Batik Air', '✈️', 950000, 'Jakarta', 'Makassar', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:17:05'),
(6, 'AirAsia', '✈️', 800000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:17:05'),
(7, 'Sriwijaya Air', '✈️', 700000, 'Jakarta', 'Medan', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:17:05'),
(8, 'TransNusa', '✈️', 650000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:17:05'),
(9, 'Super Air Jet', '✈️', 600000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:17:05'),
(10, 'Argo Dwipangga', '🚆', 500000, 'Jakarta', 'Solo', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:17:05'),
(11, 'Gajayana', '🚆', 380000, 'Jakarta', 'Malang', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:17:05'),
(12, 'Bima', '🚆', 500000, 'Jakarta', 'Surabaya', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:17:05'),
(13, 'Harapan Jaya', '🚌', 220000, 'Jakarta', 'Yogyakarta', 'bus', 'Super Executive', 0.0, NULL, '2026-05-29 10:17:05'),
(14, 'Rosalia Indah', '🚌', 250000, 'Jakarta', 'Solo', 'bus', 'Super Executive', 0.0, NULL, '2026-05-29 10:17:05'),
(15, 'Villa Kayu Raja', '🏡', 3000000, 'Seminyak', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:17:05'),
(16, 'The Ritz-Carlton', '🏨', 5000000, 'Jakarta', 'Jakarta', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:17:05'),
(17, 'Four Seasons', '🏨', 6000000, 'Bali', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:17:05'),
(18, 'Garuda Indonesia', '✈️', 1500000, 'Jakarta', 'Bali', 'pesawat', 'First Class', 0.0, NULL, '2026-05-29 10:18:40'),
(19, 'Garuda Indonesia', '✈️', 1200000, 'Jakarta', 'Bali', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:40'),
(20, 'Garuda Indonesia', '✈️', 850000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(21, 'Lion Air', '✈️', 850000, 'Jakarta', 'Surabaya', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(22, 'Lion Air', '✈️', 750000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(23, 'Lion Air', '✈️', 950000, 'Jakarta', 'Medan', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(24, 'Citilink', '✈️', 750000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(25, 'Citilink', '✈️', 650000, 'Surabaya', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(26, 'Citilink', '✈️', 550000, 'Jakarta', 'Yogyakarta', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(27, 'Batik Air', '✈️', 950000, 'Jakarta', 'Makassar', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:40'),
(28, 'Batik Air', '✈️', 750000, 'Jakarta', 'Manado', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(29, 'AirAsia', '✈️', 800000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(30, 'AirAsia', '✈️', 700000, 'Jakarta', 'Lombok', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(31, 'Sriwijaya Air', '✈️', 700000, 'Jakarta', 'Medan', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(32, 'Sriwijaya Air', '✈️', 650000, 'Jakarta', 'Palembang', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(33, 'TransNusa', '✈️', 650000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(34, 'Super Air Jet', '✈️', 600000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(35, 'Super Air Jet', '✈️', 500000, 'Jakarta', 'Surabaya', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(36, 'Pelita Air', '✈️', 800000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(37, 'NAM Air', '✈️', 600000, 'Jakarta', 'Bali', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:40'),
(38, 'Garuda Indonesia', '✈️', 3500000, 'Jakarta', 'Singapore', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(39, 'Garuda Indonesia', '✈️', 2500000, 'Jakarta', 'Singapore', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(40, 'Garuda Indonesia', '✈️', 4500000, 'Jakarta', 'Tokyo', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(41, 'Garuda Indonesia', '✈️', 3500000, 'Jakarta', 'Tokyo', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(42, 'Garuda Indonesia', '✈️', 5000000, 'Jakarta', 'Seoul', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(43, 'Garuda Indonesia', '✈️', 3800000, 'Jakarta', 'Seoul', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(44, 'Singapore Airlines', '✈️', 4000000, 'Jakarta', 'Singapore', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(45, 'Singapore Airlines', '✈️', 2800000, 'Jakarta', 'Singapore', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(46, 'Singapore Airlines', '✈️', 7000000, 'Jakarta', 'London', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(47, 'Singapore Airlines', '✈️', 5000000, 'Jakarta', 'London', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(48, 'Qatar Airways', '✈️', 8000000, 'Jakarta', 'Dubai', 'pesawat', 'First Class', 0.0, NULL, '2026-05-29 10:18:41'),
(49, 'Qatar Airways', '✈️', 6000000, 'Jakarta', 'Dubai', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(50, 'Qatar Airways', '✈️', 4500000, 'Jakarta', 'Dubai', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(51, 'Emirates', '✈️', 8500000, 'Jakarta', 'Dubai', 'pesawat', 'First Class', 0.0, NULL, '2026-05-29 10:18:41'),
(52, 'Emirates', '✈️', 6500000, 'Jakarta', 'Dubai', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(53, 'Emirates', '✈️', 4800000, 'Jakarta', 'Dubai', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(54, 'Japan Airlines', '✈️', 5000000, 'Jakarta', 'Tokyo', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(55, 'Japan Airlines', '✈️', 3800000, 'Jakarta', 'Tokyo', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(56, 'Korean Air', '✈️', 5500000, 'Jakarta', 'Seoul', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(57, 'Korean Air', '✈️', 4200000, 'Jakarta', 'Seoul', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(58, 'Malaysia Airlines', '✈️', 2500000, 'Jakarta', 'Kuala Lumpur', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(59, 'Malaysia Airlines', '✈️', 1800000, 'Jakarta', 'Kuala Lumpur', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(60, 'Thai Airways', '✈️', 3000000, 'Jakarta', 'Bangkok', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(61, 'Thai Airways', '✈️', 2200000, 'Jakarta', 'Bangkok', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(62, 'Cathay Pacific', '✈️', 5500000, 'Jakarta', 'Hong Kong', 'pesawat', 'Business', 0.0, NULL, '2026-05-29 10:18:41'),
(63, 'Cathay Pacific', '✈️', 4000000, 'Jakarta', 'Hong Kong', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(64, 'AirAsia X', '✈️', 1500000, 'Jakarta', 'Kuala Lumpur', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(65, 'AirAsia X', '✈️', 2500000, 'Jakarta', 'Bangkok', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(66, 'Scoot', '✈️', 2000000, 'Jakarta', 'Singapore', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:18:41'),
(67, 'Argo Bromo', '🚆', 450000, 'Jakarta Gambir', 'Surabaya Gubeng', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(68, 'Argo Bromo', '🚆', 350000, 'Jakarta Gambir', 'Surabaya Gubeng', 'kereta', 'Business', 0.0, NULL, '2026-05-29 10:25:38'),
(69, 'Argo Wilis', '🚆', 350000, 'Bandung', 'Surabaya Gubeng', 'kereta', 'Business', 0.0, NULL, '2026-05-29 10:25:38'),
(70, 'Argo Parahyangan', '🚆', 150000, 'Jakarta Gambir', 'Bandung', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(71, 'Argo Parahyangan', '🚆', 100000, 'Jakarta Gambir', 'Bandung', 'kereta', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(72, 'Taksaka', '🚆', 420000, 'Jakarta Gambir', 'Yogyakarta Tugu', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(73, 'Taksaka', '🚆', 320000, 'Jakarta Gambir', 'Yogyakarta Tugu', 'kereta', 'Business', 0.0, NULL, '2026-05-29 10:25:38'),
(74, 'Sancaka', '🚆', 250000, 'Yogyakarta Tugu', 'Surabaya Gubeng', 'kereta', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(75, 'Bima', '🚆', 500000, 'Jakarta Gambir', 'Surabaya Gubeng', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(76, 'Bangunkarta', '🚆', 280000, 'Jakarta Pasar Senen', 'Solo Balapan', 'kereta', 'Business', 0.0, NULL, '2026-05-29 10:25:38'),
(77, 'Gajayana', '🚆', 380000, 'Jakarta Gambir', 'Malang', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(78, 'Argo Dwipangga', '🚆', 500000, 'Jakarta Gambir', 'Solo Balapan', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(79, 'Argo Sindoro', '🚆', 480000, 'Jakarta Gambir', 'Semarang Tawang', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(80, 'Argo Merbabu', '🚆', 480000, 'Jakarta Gambir', 'Semarang Tawang', 'kereta', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(81, 'Jayabaya', '🚆', 200000, 'Jakarta Pasar Senen', 'Surabaya Pasar Turi', 'kereta', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(82, 'Sinar Jaya', '🚌', 150000, 'Jakarta', 'Bandung', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(83, 'Sinar Jaya', '🚌', 120000, 'Jakarta', 'Bandung', 'bus', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(84, 'Pahala Kencana', '🚌', 120000, 'Jakarta', 'Bogor', 'bus', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(85, 'Lorena', '🚌', 180000, 'Jakarta', 'Cirebon', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(86, 'ALS', '🚌', 200000, 'Jakarta', 'Semarang', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(87, 'Harapan Jaya', '🚌', 220000, 'Jakarta', 'Yogyakarta', 'bus', 'Super Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(88, 'Rosalia Indah', '🚌', 250000, 'Jakarta', 'Solo', 'bus', 'Super Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(89, 'Rosalia Indah', '🚌', 280000, 'Jakarta', 'Surabaya', 'bus', 'Super Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(90, 'Handoyo', '🚌', 200000, 'Jakarta', 'Semarang', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(91, 'Bejeu', '🚌', 220000, 'Jakarta', 'Surabaya', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(92, 'Putra Pelita', '🚌', 150000, 'Jakarta', 'Cirebon', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(93, 'Raya', '🚌', 180000, 'Jakarta', 'Tasikmalaya', 'bus', 'Executive', 0.0, NULL, '2026-05-29 10:25:38'),
(94, 'Villa Padi Hijau', '🏡', 1500000, 'Ubud', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(95, 'Sea View Villa', '🏖️', 2500000, 'Nusa Dua', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(96, 'Mountain Lodge', '⛰️', 1800000, 'Puncak', 'Jawa Barat', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(97, 'Bamboo Eco Villa', '🎋', 1200000, 'Ubud', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(98, 'Grand Hyatt', '🏨', 2000000, 'Jakarta', 'Jakarta', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(99, 'Hotel Santika', '🏨', 800000, 'Bandung', 'Bandung', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(100, 'Novotel', '🏨', 900000, 'Surabaya', 'Surabaya', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(101, 'The Ritz-Carlton', '🏨', 5000000, 'Jakarta', 'Jakarta', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(102, 'Four Seasons', '🏨', 6000000, 'Bali', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(103, 'Amanjiwo', '🏛️', 8000000, 'Magelang', 'Yogyakarta', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(104, 'Padma Resort', '🏨', 2200000, 'Legian', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(105, 'Villa Kayu Raja', '🏡', 3000000, 'Seminyak', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(106, 'Mulia Resort', '🏨', 3500000, 'Nusa Dua', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(107, 'Ayana Resort', '🏨', 4000000, 'Jimbaran', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(108, 'InterContinental', '🏨', 2800000, 'Bali', 'Bali', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(109, 'Marina Bay Sands', '🏨', 8000000, 'Singapore', 'Singapore', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(110, 'Raffles Hotel', '🏨', 7000000, 'Singapore', 'Singapore', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(111, 'The Fullerton', '🏨', 6500000, 'Singapore', 'Singapore', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(112, 'Park Royal', '🏨', 3500000, 'Singapore', 'Singapore', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(113, 'Hotel New Otani', '🏨', 4000000, 'Tokyo', 'Tokyo', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(114, 'Shinjuku Granbell', '🏨', 3500000, 'Tokyo', 'Tokyo', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(115, 'Capsule Hotel', '🏨', 800000, 'Tokyo', 'Tokyo', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(116, 'Lotte Hotel', '🏨', 5000000, 'Seoul', 'Seoul', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(117, 'Shilla Seoul', '🏨', 5500000, 'Seoul', 'Seoul', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(118, 'Myeongdong Hotel', '🏨', 2500000, 'Seoul', 'Seoul', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(119, 'Burj Al Arab', '🏨', 25000000, 'Dubai', 'Dubai', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(120, 'Atlantis The Palm', '🏨', 15000000, 'Dubai', 'Dubai', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(121, 'JW Marriott', '🏨', 5000000, 'Dubai', 'Dubai', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(122, 'The Savoy', '🏨', 8000000, 'London', 'London', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(123, 'The Ritz London', '🏨', 10000000, 'London', 'London', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(124, 'Hilton London', '🏨', 4000000, 'London', 'London', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(125, 'Four Seasons Paris', '🏨', 12000000, 'Paris', 'Paris', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(126, 'Ritz Paris', '🏨', 15000000, 'Paris', 'Paris', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(127, 'Ibis Paris', '🏨', 2000000, 'Paris', 'Paris', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(128, 'Waldorf Astoria', '🏨', 7000000, 'New York', 'New York', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(129, 'The Plaza', '🏨', 9000000, 'New York', 'New York', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(130, 'The Manhattan', '🏨', 4000000, 'New York', 'New York', 'hotel', NULL, 0.0, NULL, '2026-05-29 10:25:38'),
(131, 'Garuda Indonesia', '✈️', 3800000, 'Jakarta', 'Tokyo', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(132, 'Garuda Indonesia', '✈️', 3500000, 'Jakarta', 'Seoul', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(133, 'Singapore Airlines', '✈️', 2800000, 'Jakarta', 'Singapore', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(134, 'Malaysia Airlines', '✈️', 1800000, 'Jakarta', 'Kuala Lumpur', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(135, 'Thai Airways', '✈️', 2200000, 'Jakarta', 'Bangkok', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(136, 'Cathay Pacific', '✈️', 4000000, 'Jakarta', 'Hong Kong', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(137, 'Emirates', '✈️', 4800000, 'Jakarta', 'Dubai', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(138, 'Qatar Airways', '✈️', 4500000, 'Jakarta', 'Doha', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(139, 'Etihad Airways', '✈️', 4700000, 'Jakarta', 'Abu Dhabi', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(140, 'Turkish Airlines', '✈️', 5500000, 'Jakarta', 'Istanbul', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(141, 'KLM Royal Dutch', '✈️', 7000000, 'Jakarta', 'Amsterdam', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(142, 'Air France', '✈️', 7500000, 'Jakarta', 'Paris', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(143, 'British Airways', '✈️', 8000000, 'Jakarta', 'London', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(144, 'Lufthansa', '✈️', 7800000, 'Jakarta', 'Frankfurt', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(145, 'Swiss Air', '✈️', 8200000, 'Jakarta', 'Zurich', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(146, 'Qantas', '✈️', 6000000, 'Jakarta', 'Sydney', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(147, 'Air New Zealand', '✈️', 9000000, 'Jakarta', 'Auckland', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(148, 'China Airlines', '✈️', 3500000, 'Jakarta', 'Taipei', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38'),
(149, 'EVA Air', '✈️', 3600000, 'Jakarta', 'Taipei', 'pesawat', 'Economy', 0.0, NULL, '2026-05-29 10:25:38');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int NOT NULL,
  `username` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('user','admin') DEFAULT 'user',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`, `role`, `created_at`) VALUES
(1, 'Admin', 'admin@travelhub.com', '0192023a7bbd73250516f069df18b500', 'admin', '2026-05-29 07:40:10'),
(2, 'farid', 'farid1@gmail.com', 'e10adc3949ba59abbe56e057f20f883e', 'user', '2026-05-29 08:09:10'),
(3, 'HANA', 'HANA@gmail.com', 'e10adc3949ba59abbe56e057f20f883e', 'user', '2026-06-02 07:48:18'),
(4, 'mona', 'mona1@gmail.com', '827ccb0eea8a706c4c34a16891f84e7b', 'user', '2026-11-29 07:22:54'),
(5, 'adel', 'adel123@gmail.com', 'e10adc3949ba59abbe56e057f20f883e', 'user', '2026-12-02 05:33:32'),
(6, 'adelll', 'adel1@gmail.com', 'e10adc3949ba59abbe56e057f20f883e', 'user', '2026-12-02 06:07:56');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `pemesanans`
--
ALTER TABLE `pemesanans`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kode_booking` (`kode_booking`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `tiket_id` (`tiket_id`);

--
-- Indexes for table `tikets`
--
ALTER TABLE `tikets`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `pemesanans`
--
ALTER TABLE `pemesanans`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `tikets`
--
ALTER TABLE `tikets`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=150;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `pemesanans`
--
ALTER TABLE `pemesanans`
  ADD CONSTRAINT `pemesanans_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `pemesanans_ibfk_2` FOREIGN KEY (`tiket_id`) REFERENCES `tikets` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
