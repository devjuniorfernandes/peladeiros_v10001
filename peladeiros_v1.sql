-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Tempo de geração: 11-Dez-2026 às 13:12
-- Versão do servidor: 10.4.28-MariaDB
-- versão do PHP: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `peladeiros_v1`
--

-- --------------------------------------------------------

--
-- Estrutura da tabela `app_settings`
--

CREATE TABLE `app_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(100) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `app_settings`
--

INSERT INTO `app_settings` (`id`, `key`, `value`, `created_at`, `updated_at`) VALUES
(1, 'app_store_url', NULL, '2026-12-10 15:39:34', '2026-12-10 15:39:34'),
(2, 'google_play_url', NULL, '2026-12-10 15:39:34', '2026-12-10 15:39:34'),
(3, 'update_notice_enabled', '1', '2026-12-10 15:39:34', '2026-12-10 15:39:34'),
(4, 'update_notice_force', '1', '2026-12-10 15:39:34', '2026-12-10 15:39:34'),
(5, 'update_notice_version', '1.0.0.0.1', '2026-12-10 15:39:34', '2026-12-10 15:39:34'),
(6, 'update_notice_title', 'Nova atualização disponível!', '2026-12-10 15:39:34', '2026-12-10 15:39:34'),
(7, 'update_notice_message', 'Existe uma nova versão da App Peladeiros com melhorias e novidades. Atualiza já na loja!', '2026-12-10 15:39:34', '2026-12-10 15:39:34');

-- --------------------------------------------------------

--
-- Estrutura da tabela `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-2109fd709e7180fb22bcf34dfdd55f30', 'i:1;', 1796847605),
('laravel-cache-2109fd709e7180fb22bcf34dfdd55f30:timer', 'i:1796847605;', 1796847605),
('laravel-cache-28e05a56256c1262ac3938901c3305a6', 'i:2;', 1796913226),
('laravel-cache-28e05a56256c1262ac3938901c3305a6:timer', 'i:1796913226;', 1796913226),
('laravel-cache-3476780d834bac84d5891a86da28692f', 'i:1;', 1796913435),
('laravel-cache-3476780d834bac84d5891a86da28692f:timer', 'i:1796913435;', 1796913435),
('laravel-cache-9d5404777f54e09e0f3bdae1f9ecf2bb', 'i:1;', 1796903138),
('laravel-cache-9d5404777f54e09e0f3bdae1f9ecf2bb:timer', 'i:1796903138;', 1796903138),
('laravel-cache-a3affa0d1e1a3c72b78aa984c3367a05', 'i:9;', 1796913818),
('laravel-cache-a3affa0d1e1a3c72b78aa984c3367a05:timer', 'i:1796913818;', 1796913818),
('laravel-cache-ad4c84694e703449d39904aa8c5702e0', 'i:4;', 1796913744),
('laravel-cache-ad4c84694e703449d39904aa8c5702e0:timer', 'i:1796913744;', 1796913744),
('laravel-cache-b18630c52973dc5571d87d7237d1cbd6', 'i:3;', 1796913435),
('laravel-cache-b18630c52973dc5571d87d7237d1cbd6:timer', 'i:1796913435;', 1796913435),
('laravel-cache-c1b40d6355d8cc902abbdea87d27790a', 'i:1;', 1796913141),
('laravel-cache-c1b40d6355d8cc902abbdea87d27790a:timer', 'i:1796913141;', 1796913141),
('laravel-cache-d2bfa8e8b749d2772a21edee7b70a2b3', 'i:11;', 1796912539),
('laravel-cache-d2bfa8e8b749d2772a21edee7b70a2b3:timer', 'i:1796912539;', 1796912539),
('laravel-cache-d4237849617179b862e28900985c6274', 'i:5;', 1796858919),
('laravel-cache-d4237849617179b862e28900985c6274:timer', 'i:1796858919;', 1796858919),
('laravel-cache-dfb530fe5ef7c4fb4ab598b089038e58', 'i:1;', 1796923644),
('laravel-cache-dfb530fe5ef7c4fb4ab598b089038e58:timer', 'i:1796923644;', 1796923644),
('laravel-cache-e48dde5e5d4327a8f4aef8bf883a1334', 'i:4;', 1796922857),
('laravel-cache-e48dde5e5d4327a8f4aef8bf883a1334:timer', 'i:1796922857;', 1796922857),
('laravel-cache-e7cf66797159dc3cd3e85f72e15bb551', 'i:2;', 1796913582),
('laravel-cache-e7cf66797159dc3cd3e85f72e15bb551:timer', 'i:1796913582;', 1796913582),
('laravel-cache-e9b6cc1432541b9ceebf113eee05eeba', 'i:23;', 1796923048),
('laravel-cache-e9b6cc1432541b9ceebf113eee05eeba:timer', 'i:1796923048;', 1796923048),
('laravel-cache-f02a488f09bf44dc93020449b56b88d0', 'i:1;', 1796847454),
('laravel-cache-f02a488f09bf44dc93020449b56b88d0:timer', 'i:1796847454;', 1796847454),
('laravel-cache-f0879e74102d8c6c3a999e6628c3d571', 'i:2;', 1796922280),
('laravel-cache-f0879e74102d8c6c3a999e6628c3d571:timer', 'i:1796922280;', 1796922280),
('laravel-cache-f0f10aa046e570875ec2c91a6a746030', 'i:1;', 1796855441),
('laravel-cache-f0f10aa046e570875ec2c91a6a746030:timer', 'i:1796855441;', 1796855441),
('laravel-cache-f1f70ec40aaa556905d4a030501c0ba4', 'i:7;', 1796846851),
('laravel-cache-f1f70ec40aaa556905d4a030501c0ba4:timer', 'i:1796846851;', 1796846851);
INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-roster:project:v5:23ea7002c9df90c6c767254381cdc046', 'O:26:\"Laravel\\Roster\\ProjectScan\":10:{s:8:\"basePath\";s:61:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/\";s:3:\"php\";O:35:\"Laravel\\Roster\\Ecosystems\\Ecosystem\":2:{s:9:\"\0*\0byName\";a:139:{s:11:\"beste/clock\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"beste/clock\";s:10:\"\0*\0version\";s:5:\"4.0.0\";s:9:\"\0*\0source\";E:43:\"Laravel\\Roster\\Enums\\PackageSource:Composer\";s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/beste/clock\";}s:21:\"beste/in-memory-cache\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"beste/in-memory-cache\";s:10:\"\0*\0version\";s:5:\"1.6.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/beste/in-memory-cache\";}s:10:\"beste/json\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:10:\"beste/json\";s:10:\"\0*\0version\";s:5:\"1.8.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:78:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/beste/json\";}s:10:\"brick/math\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:10:\"brick/math\";s:10:\"\0*\0version\";s:5:\"1.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:78:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/brick/math\";}s:31:\"carbonphp/carbon-doctrine-types\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:31:\"carbonphp/carbon-doctrine-types\";s:10:\"\0*\0version\";s:5:\"3.2.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:99:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/carbonphp/carbon-doctrine-types\";}s:12:\"cuyz/valinor\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"cuyz/valinor\";s:10:\"\0*\0version\";s:5:\"2.8.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/cuyz/valinor\";}s:23:\"dflydev/dot-access-data\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:23:\"dflydev/dot-access-data\";s:10:\"\0*\0version\";s:5:\"3.0.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:91:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/dflydev/dot-access-data\";}s:18:\"doctrine/inflector\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"doctrine/inflector\";s:10:\"\0*\0version\";s:5:\"2.1.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/doctrine/inflector\";}s:14:\"doctrine/lexer\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"doctrine/lexer\";s:10:\"\0*\0version\";s:5:\"3.0.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/doctrine/lexer\";}s:29:\"dragonmantank/cron-expression\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:29:\"dragonmantank/cron-expression\";s:10:\"\0*\0version\";s:5:\"3.6.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:97:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/dragonmantank/cron-expression\";}s:23:\"egulias/email-validator\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:23:\"egulias/email-validator\";s:10:\"\0*\0version\";s:5:\"4.0.5\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:91:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/egulias/email-validator\";}s:21:\"fig/http-message-util\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"fig/http-message-util\";s:10:\"\0*\0version\";s:5:\"1.1.5\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/fig/http-message-util\";}s:16:\"firebase/php-jwt\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"firebase/php-jwt\";s:10:\"\0*\0version\";s:5:\"7.2.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/firebase/php-jwt\";}s:18:\"fruitcake/php-cors\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"fruitcake/php-cors\";s:10:\"\0*\0version\";s:5:\"1.4.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/fruitcake/php-cors\";}s:11:\"google/auth\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"google/auth\";s:10:\"\0*\0version\";s:6:\"1.55.4\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/auth\";}s:17:\"google/cloud-core\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"google/cloud-core\";s:10:\"\0*\0version\";s:6:\"1.74.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/cloud-core\";}s:20:\"google/cloud-storage\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"google/cloud-storage\";s:10:\"\0*\0version\";s:5:\"2.7.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/cloud-storage\";}s:20:\"google/common-protos\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"google/common-protos\";s:10:\"\0*\0version\";s:6:\"4.15.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/common-protos\";}s:10:\"google/gax\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:10:\"google/gax\";s:10:\"\0*\0version\";s:6:\"1.52.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:78:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/gax\";}s:15:\"google/grpc-gcp\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"google/grpc-gcp\";s:10:\"\0*\0version\";s:5:\"0.5.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/grpc-gcp\";}s:18:\"google/longrunning\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"google/longrunning\";s:10:\"\0*\0version\";s:5:\"0.9.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/longrunning\";}s:15:\"google/protobuf\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"google/protobuf\";s:10:\"\0*\0version\";s:6:\"5.36.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/google/protobuf\";}s:27:\"graham-campbell/result-type\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:27:\"graham-campbell/result-type\";s:10:\"\0*\0version\";s:5:\"1.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:95:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/graham-campbell/result-type\";}s:9:\"grpc/grpc\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:9:\"grpc/grpc\";s:10:\"\0*\0version\";s:6:\"1.86.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:77:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/grpc/grpc\";}s:17:\"guzzlehttp/guzzle\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"guzzlehttp/guzzle\";s:10:\"\0*\0version\";s:5:\"8.6.4\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/guzzlehttp/guzzle\";}s:19:\"guzzlehttp/promises\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"guzzlehttp/promises\";s:10:\"\0*\0version\";s:5:\"3.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/guzzlehttp/promises\";}s:15:\"guzzlehttp/psr7\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"guzzlehttp/psr7\";s:10:\"\0*\0version\";s:5:\"3.6.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/guzzlehttp/psr7\";}s:23:\"guzzlehttp/uri-template\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:23:\"guzzlehttp/uri-template\";s:10:\"\0*\0version\";s:5:\"2.0.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:91:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/guzzlehttp/uri-template\";}s:19:\"kreait/firebase-php\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"kreait/firebase-php\";s:10:\"\0*\0version\";s:5:\"8.8.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:4:\"^8.8\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/kreait/firebase-php\";}s:22:\"kreait/firebase-tokens\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"kreait/firebase-tokens\";s:10:\"\0*\0version\";s:5:\"5.6.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/kreait/firebase-tokens\";}s:17:\"laravel/framework\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"laravel/framework\";s:10:\"\0*\0version\";s:7:\"13.45.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^13.17\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/framework\";}s:15:\"laravel/prompts\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"laravel/prompts\";s:10:\"\0*\0version\";s:6:\"0.3.28\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/prompts\";}s:15:\"laravel/sanctum\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"laravel/sanctum\";s:10:\"\0*\0version\";s:5:\"4.5.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:4:\"^4.5\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/sanctum\";}s:28:\"laravel/serializable-closure\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:28:\"laravel/serializable-closure\";s:10:\"\0*\0version\";s:5:\"2.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:96:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/serializable-closure\";}s:14:\"laravel/tinker\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"laravel/tinker\";s:10:\"\0*\0version\";s:5:\"3.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:4:\"^3.0\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/tinker\";}s:12:\"lcobucci/jwt\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"lcobucci/jwt\";s:10:\"\0*\0version\";s:5:\"5.7.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/lcobucci/jwt\";}s:17:\"league/commonmark\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"league/commonmark\";s:10:\"\0*\0version\";s:7:\"2.10.11\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/commonmark\";}s:13:\"league/config\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:13:\"league/config\";s:10:\"\0*\0version\";s:5:\"1.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:81:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/config\";}s:16:\"league/flysystem\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"league/flysystem\";s:10:\"\0*\0version\";s:6:\"3.36.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/flysystem\";}s:22:\"league/flysystem-local\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"league/flysystem-local\";s:10:\"\0*\0version\";s:6:\"3.35.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/flysystem-local\";}s:26:\"league/mime-type-detection\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:26:\"league/mime-type-detection\";s:10:\"\0*\0version\";s:6:\"1.17.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:94:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/mime-type-detection\";}s:10:\"league/uri\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:10:\"league/uri\";s:10:\"\0*\0version\";s:6:\"7.10.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:78:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/uri\";}s:21:\"league/uri-interfaces\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"league/uri-interfaces\";s:10:\"\0*\0version\";s:6:\"7.10.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/league/uri-interfaces\";}s:15:\"monolog/monolog\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"monolog/monolog\";s:10:\"\0*\0version\";s:6:\"3.13.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/monolog/monolog\";}s:22:\"mtdowling/jmespath.php\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"mtdowling/jmespath.php\";s:10:\"\0*\0version\";s:6:\"2.11.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/mtdowling/jmespath.php\";}s:13:\"nesbot/carbon\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:13:\"nesbot/carbon\";s:10:\"\0*\0version\";s:6:\"3.15.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:81:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/nesbot/carbon\";}s:12:\"nette/schema\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"nette/schema\";s:10:\"\0*\0version\";s:5:\"1.4.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/nette/schema\";}s:11:\"nette/utils\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"nette/utils\";s:10:\"\0*\0version\";s:5:\"4.1.6\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/nette/utils\";}s:16:\"nikic/php-parser\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"nikic/php-parser\";s:10:\"\0*\0version\";s:6:\"5.10.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/nikic/php-parser\";}s:19:\"nunomaduro/termwind\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"nunomaduro/termwind\";s:10:\"\0*\0version\";s:5:\"2.4.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/nunomaduro/termwind\";}s:19:\"phpoption/phpoption\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"phpoption/phpoption\";s:10:\"\0*\0version\";s:6:\"1.10.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpoption/phpoption\";}s:9:\"psr/cache\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:9:\"psr/cache\";s:10:\"\0*\0version\";s:5:\"3.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:77:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/cache\";}s:9:\"psr/clock\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:9:\"psr/clock\";s:10:\"\0*\0version\";s:5:\"1.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:77:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/clock\";}s:13:\"psr/container\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:13:\"psr/container\";s:10:\"\0*\0version\";s:5:\"2.0.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:81:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/container\";}s:20:\"psr/event-dispatcher\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"psr/event-dispatcher\";s:10:\"\0*\0version\";s:5:\"1.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/event-dispatcher\";}s:15:\"psr/http-client\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"psr/http-client\";s:10:\"\0*\0version\";s:5:\"1.0.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/http-client\";}s:16:\"psr/http-factory\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"psr/http-factory\";s:10:\"\0*\0version\";s:5:\"1.1.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/http-factory\";}s:16:\"psr/http-message\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"psr/http-message\";s:10:\"\0*\0version\";s:3:\"2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/http-message\";}s:7:\"psr/log\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:7:\"psr/log\";s:10:\"\0*\0version\";s:5:\"3.0.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:75:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/log\";}s:16:\"psr/simple-cache\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"psr/simple-cache\";s:10:\"\0*\0version\";s:5:\"3.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psr/simple-cache\";}s:9:\"psy/psysh\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:9:\"psy/psysh\";s:10:\"\0*\0version\";s:7:\"0.12.24\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:77:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/psy/psysh\";}s:17:\"ramsey/collection\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"ramsey/collection\";s:10:\"\0*\0version\";s:5:\"2.1.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/ramsey/collection\";}s:11:\"ramsey/uuid\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"ramsey/uuid\";s:10:\"\0*\0version\";s:6:\"4.10.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/ramsey/uuid\";}s:17:\"rize/uri-template\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"rize/uri-template\";s:10:\"\0*\0version\";s:5:\"0.4.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/rize/uri-template\";}s:13:\"symfony/clock\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:13:\"symfony/clock\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:81:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/clock\";}s:15:\"symfony/console\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"symfony/console\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/console\";}s:20:\"symfony/css-selector\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"symfony/css-selector\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/css-selector\";}s:29:\"symfony/deprecation-contracts\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:29:\"symfony/deprecation-contracts\";s:10:\"\0*\0version\";s:5:\"3.8.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:97:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/deprecation-contracts\";}s:21:\"symfony/error-handler\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"symfony/error-handler\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/error-handler\";}s:24:\"symfony/event-dispatcher\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:24:\"symfony/event-dispatcher\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:92:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/event-dispatcher\";}s:34:\"symfony/event-dispatcher-contracts\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:34:\"symfony/event-dispatcher-contracts\";s:10:\"\0*\0version\";s:5:\"3.8.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:102:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/event-dispatcher-contracts\";}s:14:\"symfony/finder\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"symfony/finder\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/finder\";}s:23:\"symfony/http-foundation\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:23:\"symfony/http-foundation\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:91:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/http-foundation\";}s:19:\"symfony/http-kernel\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"symfony/http-kernel\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/http-kernel\";}s:14:\"symfony/mailer\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"symfony/mailer\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/mailer\";}s:12:\"symfony/mime\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"symfony/mime\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/mime\";}s:22:\"symfony/polyfill-ctype\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-ctype\";s:10:\"\0*\0version\";s:6:\"1.37.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-ctype\";}s:26:\"symfony/polyfill-deepclone\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:26:\"symfony/polyfill-deepclone\";s:10:\"\0*\0version\";s:6:\"1.44.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:94:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-deepclone\";}s:30:\"symfony/polyfill-intl-grapheme\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:30:\"symfony/polyfill-intl-grapheme\";s:10:\"\0*\0version\";s:6:\"1.44.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:98:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-intl-grapheme\";}s:25:\"symfony/polyfill-intl-idn\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:25:\"symfony/polyfill-intl-idn\";s:10:\"\0*\0version\";s:6:\"1.43.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-intl-idn\";}s:32:\"symfony/polyfill-intl-normalizer\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:32:\"symfony/polyfill-intl-normalizer\";s:10:\"\0*\0version\";s:6:\"1.43.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:100:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-intl-normalizer\";}s:25:\"symfony/polyfill-mbstring\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:25:\"symfony/polyfill-mbstring\";s:10:\"\0*\0version\";s:6:\"1.44.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-mbstring\";}s:22:\"symfony/polyfill-php80\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-php80\";s:10:\"\0*\0version\";s:6:\"1.43.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-php80\";}s:22:\"symfony/polyfill-php82\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-php82\";s:10:\"\0*\0version\";s:6:\"1.43.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-php82\";}s:22:\"symfony/polyfill-php84\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-php84\";s:10:\"\0*\0version\";s:6:\"1.43.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-php84\";}s:22:\"symfony/polyfill-php85\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-php85\";s:10:\"\0*\0version\";s:6:\"1.44.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-php85\";}s:22:\"symfony/polyfill-php86\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-php86\";s:10:\"\0*\0version\";s:6:\"1.44.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-php86\";}s:21:\"symfony/polyfill-time\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"symfony/polyfill-time\";s:10:\"\0*\0version\";s:6:\"1.42.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-time\";}s:15:\"symfony/process\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"symfony/process\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/process\";}s:15:\"symfony/routing\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"symfony/routing\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/routing\";}s:25:\"symfony/service-contracts\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:25:\"symfony/service-contracts\";s:10:\"\0*\0version\";s:5:\"3.8.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/service-contracts\";}s:14:\"symfony/string\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"symfony/string\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/string\";}s:19:\"symfony/translation\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"symfony/translation\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/translation\";}s:29:\"symfony/translation-contracts\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:29:\"symfony/translation-contracts\";s:10:\"\0*\0version\";s:5:\"3.8.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:97:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/translation-contracts\";}s:11:\"symfony/uid\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"symfony/uid\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/uid\";}s:18:\"symfony/var-dumper\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"symfony/var-dumper\";s:10:\"\0*\0version\";s:5:\"8.2.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/var-dumper\";}s:33:\"tijsverkoyen/css-to-inline-styles\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:33:\"tijsverkoyen/css-to-inline-styles\";s:10:\"\0*\0version\";s:5:\"2.4.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:101:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/tijsverkoyen/css-to-inline-styles\";}s:16:\"vlucas/phpdotenv\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"vlucas/phpdotenv\";s:10:\"\0*\0version\";s:5:\"5.8.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/vlucas/phpdotenv\";}s:19:\"voku/portable-ascii\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"voku/portable-ascii\";s:10:\"\0*\0version\";s:5:\"2.1.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/voku/portable-ascii\";}s:15:\"composer/semver\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"composer/semver\";s:10:\"\0*\0version\";s:5:\"3.6.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/composer/semver\";}s:14:\"fakerphp/faker\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"fakerphp/faker\";s:10:\"\0*\0version\";s:6:\"1.24.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:5:\"^1.23\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/fakerphp/faker\";}s:11:\"filp/whoops\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"filp/whoops\";s:10:\"\0*\0version\";s:6:\"2.19.4\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/filp/whoops\";}s:21:\"hamcrest/hamcrest-php\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"hamcrest/hamcrest-php\";s:10:\"\0*\0version\";s:5:\"3.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/hamcrest/hamcrest-php\";}s:22:\"laravel/agent-detector\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"laravel/agent-detector\";s:10:\"\0*\0version\";s:5:\"2.0.5\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/agent-detector\";}s:13:\"laravel/boost\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:13:\"laravel/boost\";s:10:\"\0*\0version\";s:6:\"2.11.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:5:\"^2.11\";s:7:\"\0*\0path\";s:81:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/boost\";}s:11:\"laravel/mcp\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"laravel/mcp\";s:10:\"\0*\0version\";s:5:\"1.3.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/mcp\";}s:12:\"laravel/pail\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"laravel/pail\";s:10:\"\0*\0version\";s:5:\"1.3.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^1.2.5\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/pail\";}s:11:\"laravel/pao\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"laravel/pao\";s:10:\"\0*\0version\";s:5:\"1.1.6\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^1.0.6\";s:7:\"\0*\0path\";s:79:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/pao\";}s:12:\"laravel/pint\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"laravel/pint\";s:10:\"\0*\0version\";s:6:\"1.32.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:5:\"^1.27\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/pint\";}s:14:\"laravel/roster\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"laravel/roster\";s:10:\"\0*\0version\";s:5:\"1.1.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/laravel/roster\";}s:15:\"mockery/mockery\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"mockery/mockery\";s:10:\"\0*\0version\";s:6:\"1.6.15\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:4:\"^1.6\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/mockery/mockery\";}s:17:\"myclabs/deep-copy\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"myclabs/deep-copy\";s:10:\"\0*\0version\";s:6:\"1.14.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/myclabs/deep-copy\";}s:20:\"nunomaduro/collision\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"nunomaduro/collision\";s:10:\"\0*\0version\";s:5:\"8.9.6\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:4:\"^8.6\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/nunomaduro/collision\";}s:18:\"orchestra/sidekick\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"orchestra/sidekick\";s:10:\"\0*\0version\";s:6:\"1.2.23\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/orchestra/sidekick\";}s:16:\"phar-io/manifest\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:16:\"phar-io/manifest\";s:10:\"\0*\0version\";s:5:\"2.0.4\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:84:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phar-io/manifest\";}s:15:\"phar-io/version\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"phar-io/version\";s:10:\"\0*\0version\";s:5:\"3.2.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phar-io/version\";}s:25:\"phpunit/php-code-coverage\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:25:\"phpunit/php-code-coverage\";s:10:\"\0*\0version\";s:6:\"12.5.8\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpunit/php-code-coverage\";}s:25:\"phpunit/php-file-iterator\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:25:\"phpunit/php-file-iterator\";s:10:\"\0*\0version\";s:5:\"6.0.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpunit/php-file-iterator\";}s:19:\"phpunit/php-invoker\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"phpunit/php-invoker\";s:10:\"\0*\0version\";s:5:\"6.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:87:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpunit/php-invoker\";}s:25:\"phpunit/php-text-template\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:25:\"phpunit/php-text-template\";s:10:\"\0*\0version\";s:5:\"5.0.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpunit/php-text-template\";}s:17:\"phpunit/php-timer\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"phpunit/php-timer\";s:10:\"\0*\0version\";s:5:\"8.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpunit/php-timer\";}s:15:\"phpunit/phpunit\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:15:\"phpunit/phpunit\";s:10:\"\0*\0version\";s:7:\"12.5.47\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:8:\"^12.5.12\";s:7:\"\0*\0path\";s:83:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/phpunit/phpunit\";}s:20:\"sebastian/cli-parser\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"sebastian/cli-parser\";s:10:\"\0*\0version\";s:5:\"4.2.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/cli-parser\";}s:20:\"sebastian/comparator\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"sebastian/comparator\";s:10:\"\0*\0version\";s:5:\"7.1.8\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/comparator\";}s:20:\"sebastian/complexity\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:20:\"sebastian/complexity\";s:10:\"\0*\0version\";s:5:\"5.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:88:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/complexity\";}s:14:\"sebastian/diff\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"sebastian/diff\";s:10:\"\0*\0version\";s:5:\"7.0.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/diff\";}s:21:\"sebastian/environment\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:21:\"sebastian/environment\";s:10:\"\0*\0version\";s:5:\"8.1.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:89:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/environment\";}s:18:\"sebastian/exporter\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"sebastian/exporter\";s:10:\"\0*\0version\";s:5:\"7.0.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/exporter\";}s:22:\"sebastian/global-state\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"sebastian/global-state\";s:10:\"\0*\0version\";s:5:\"8.0.3\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/global-state\";}s:23:\"sebastian/lines-of-code\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:23:\"sebastian/lines-of-code\";s:10:\"\0*\0version\";s:5:\"4.0.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:91:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/lines-of-code\";}s:27:\"sebastian/object-enumerator\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:27:\"sebastian/object-enumerator\";s:10:\"\0*\0version\";s:5:\"7.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:95:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/object-enumerator\";}s:26:\"sebastian/object-reflector\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:26:\"sebastian/object-reflector\";s:10:\"\0*\0version\";s:5:\"5.0.0\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:94:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/object-reflector\";}s:27:\"sebastian/recursion-context\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:27:\"sebastian/recursion-context\";s:10:\"\0*\0version\";s:5:\"7.0.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:95:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/recursion-context\";}s:14:\"sebastian/type\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:14:\"sebastian/type\";s:10:\"\0*\0version\";s:5:\"6.0.4\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:82:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/type\";}s:17:\"sebastian/version\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"sebastian/version\";s:10:\"\0*\0version\";s:5:\"6.0.2\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/sebastian/version\";}s:28:\"staabm/side-effects-detector\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:28:\"staabm/side-effects-detector\";s:10:\"\0*\0version\";s:5:\"1.0.5\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:96:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/staabm/side-effects-detector\";}s:22:\"symfony/polyfill-php83\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:22:\"symfony/polyfill-php83\";s:10:\"\0*\0version\";s:6:\"1.44.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:90:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/polyfill-php83\";}s:12:\"symfony/yaml\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"symfony/yaml\";s:10:\"\0*\0version\";s:5:\"8.2.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:80:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/symfony/yaml\";}s:17:\"theseer/tokenizer\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"theseer/tokenizer\";s:10:\"\0*\0version\";s:5:\"2.0.1\";s:9:\"\0*\0source\";r:8;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:0;s:13:\"\0*\0constraint\";s:0:\"\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/vendor/theseer/tokenizer\";}}s:11:\"\0*\0packages\";O:32:\"Laravel\\Roster\\PackageCollection\":2:{s:8:\"\0*\0items\";a:139:{i:0;r:5;i:1;r:13;i:2;r:21;i:3;r:29;i:4;r:37;i:5;r:45;i:6;r:53;i:7;r:61;i:8;r:69;i:9;r:77;i:10;r:85;i:11;r:93;i:12;r:101;i:13;r:109;i:14;r:117;i:15;r:125;i:16;r:133;i:17;r:141;i:18;r:149;i:19;r:157;i:20;r:165;i:21;r:173;i:22;r:181;i:23;r:189;i:24;r:197;i:25;r:205;i:26;r:213;i:27;r:221;i:28;r:229;i:29;r:237;i:30;r:245;i:31;r:253;i:32;r:261;i:33;r:269;i:34;r:277;i:35;r:285;i:36;r:293;i:37;r:301;i:38;r:309;i:39;r:317;i:40;r:325;i:41;r:333;i:42;r:341;i:43;r:349;i:44;r:357;i:45;r:365;i:46;r:373;i:47;r:381;i:48;r:389;i:49;r:397;i:50;r:405;i:51;r:413;i:52;r:421;i:53;r:429;i:54;r:437;i:55;r:445;i:56;r:453;i:57;r:461;i:58;r:469;i:59;r:477;i:60;r:485;i:61;r:493;i:62;r:501;i:63;r:509;i:64;r:517;i:65;r:525;i:66;r:533;i:67;r:541;i:68;r:549;i:69;r:557;i:70;r:565;i:71;r:573;i:72;r:581;i:73;r:589;i:74;r:597;i:75;r:605;i:76;r:613;i:77;r:621;i:78;r:629;i:79;r:637;i:80;r:645;i:81;r:653;i:82;r:661;i:83;r:669;i:84;r:677;i:85;r:685;i:86;r:693;i:87;r:701;i:88;r:709;i:89;r:717;i:90;r:725;i:91;r:733;i:92;r:741;i:93;r:749;i:94;r:757;i:95;r:765;i:96;r:773;i:97;r:781;i:98;r:789;i:99;r:797;i:100;r:805;i:101;r:813;i:102;r:821;i:103;r:829;i:104;r:837;i:105;r:845;i:106;r:853;i:107;r:861;i:108;r:869;i:109;r:877;i:110;r:885;i:111;r:893;i:112;r:901;i:113;r:909;i:114;r:917;i:115;r:925;i:116;r:933;i:117;r:941;i:118;r:949;i:119;r:957;i:120;r:965;i:121;r:973;i:122;r:981;i:123;r:989;i:124;r:997;i:125;r:1005;i:126;r:1013;i:127;r:1021;i:128;r:1029;i:129;r:1037;i:130;r:1045;i:131;r:1053;i:132;r:1061;i:133;r:1069;i:134;r:1077;i:135;r:1085;i:136;r:1093;i:137;r:1101;i:138;r:1109;}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}}s:2:\"js\";O:37:\"Laravel\\Roster\\Ecosystems\\JsEcosystem\":3:{s:9:\"\0*\0byName\";a:6:{s:17:\"@tailwindcss/vite\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:17:\"@tailwindcss/vite\";s:10:\"\0*\0version\";s:5:\"4.0.0\";s:9:\"\0*\0source\";E:38:\"Laravel\\Roster\\Enums\\PackageSource:Npm\";s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^4.0.0\";s:7:\"\0*\0path\";s:91:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/node_modules/@tailwindcss/vite\";}s:12:\"concurrently\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:12:\"concurrently\";s:10:\"\0*\0version\";s:6:\"10.0.3\";s:9:\"\0*\0source\";r:1264;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:7:\"^10.0.3\";s:7:\"\0*\0path\";s:86:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/node_modules/concurrently\";}s:19:\"laravel-vite-plugin\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:19:\"laravel-vite-plugin\";s:10:\"\0*\0version\";s:3:\"3.1\";s:9:\"\0*\0source\";r:1264;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:4:\"^3.1\";s:7:\"\0*\0path\";s:93:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/node_modules/laravel-vite-plugin\";}s:11:\"tailwindcss\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:11:\"tailwindcss\";s:10:\"\0*\0version\";s:5:\"4.0.0\";s:9:\"\0*\0source\";r:1264;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^4.0.0\";s:7:\"\0*\0path\";s:85:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/node_modules/tailwindcss\";}s:4:\"vite\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:4:\"vite\";s:10:\"\0*\0version\";s:5:\"8.0.0\";s:9:\"\0*\0source\";r:1264;s:6:\"\0*\0dev\";b:1;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^8.0.0\";s:7:\"\0*\0path\";s:78:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/node_modules/vite\";}s:18:\"@laravel/multiplex\";O:22:\"Laravel\\Roster\\Package\":7:{s:7:\"\0*\0name\";s:18:\"@laravel/multiplex\";s:10:\"\0*\0version\";s:5:\"0.4.1\";s:9:\"\0*\0source\";r:1264;s:6:\"\0*\0dev\";b:0;s:9:\"\0*\0direct\";b:1;s:13:\"\0*\0constraint\";s:6:\"^0.4.1\";s:7:\"\0*\0path\";s:92:\"/Users/utilizador/Desktop/Build_new/peladeiro/peladeiros-api/node_modules/@laravel/multiplex\";}}s:11:\"\0*\0packages\";O:32:\"Laravel\\Roster\\PackageCollection\":2:{s:8:\"\0*\0items\";a:6:{i:0;r:1261;i:1;r:1269;i:2;r:1277;i:3;r:1285;i:4;r:1293;i:5;r:1301;}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:17:\"\0*\0packageManager\";N;}s:6:\"stacks\";O:30:\"Laravel\\Roster\\Support\\EnumSet\":1:{s:8:\"\0*\0cases\";a:1:{i:0;E:30:\"Laravel\\Roster\\Enums\\Stack:Api\";}}s:21:\"browserTestFrameworks\";O:30:\"Laravel\\Roster\\Support\\EnumSet\":1:{s:8:\"\0*\0cases\";a:0:{}}s:9:\"frontends\";O:30:\"Laravel\\Roster\\Support\\EnumSet\":1:{s:8:\"\0*\0cases\";a:0:{}}s:6:\"agents\";O:30:\"Laravel\\Roster\\Support\\EnumSet\":1:{s:8:\"\0*\0cases\";a:2:{i:0;E:37:\"Laravel\\Roster\\Enums\\Agent:ClaudeCode\";i:1;E:32:\"Laravel\\Roster\\Enums\\Agent:Codex\";}}s:7:\"editors\";O:30:\"Laravel\\Roster\\Support\\EnumSet\":1:{s:8:\"\0*\0cases\";a:0:{}}s:17:\"minimumPhpVersion\";s:3:\"8.3\";s:10:\"starterKit\";N;}', 1796920693);

-- --------------------------------------------------------

--
-- Estrutura da tabela `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `deletion_requests`
--

CREATE TABLE `deletion_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `target_type` enum('account','team') NOT NULL,
  `requester_user_id` bigint(20) UNSIGNED NOT NULL,
  `team_id` bigint(20) UNSIGNED DEFAULT NULL,
  `reason` varchar(500) DEFAULT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `admin_notes` varchar(500) DEFAULT NULL,
  `reviewed_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `due_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `device_tokens`
--

CREATE TABLE `device_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `fcm_token` varchar(512) NOT NULL,
  `platform` enum('android','ios') NOT NULL,
  `device_name` varchar(120) DEFAULT NULL,
  `last_seen_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `device_tokens`
--

INSERT INTO `device_tokens` (`id`, `user_id`, `fcm_token`, `platform`, `device_name`, `last_seen_at`, `created_at`, `updated_at`) VALUES
(2, 2, 'danerTutQX2X7RnRCm0Vxs:APA91bFszByK2MMOwQ-ajnU22mAATVhc49T7L6ZqptKlAoUxvqgSAg9eRMNCfGxu1g5964dGjWCpx08nSa1CP5Iax0DdYs8-zwusdJbbZQUGbJ8IUSglWjU', 'android', NULL, '2026-12-10 16:13:18', '2026-12-09 19:16:56', '2026-12-10 16:13:18'),
(4, 4, 'fWN1MVSnRHS-1HfFA3trly:APA91bGt2qyEHEuZ_pDaSGHpioaYFPDqAeG8XJYOVUSiTgwOz7N2nSnMZkRDsBCfv5Nq5RH5repBpQ8PqkeeB0Vdr2vJHtuoalct5y-Fz-sPwZlqaH3jwhE', 'android', NULL, '2026-12-10 13:43:16', '2026-12-10 10:45:27', '2026-12-10 13:43:16'),
(5, 6, 'duTgsWNESX2CyWePPqVy4Q:APA91bHiFpffpHnkOIEse9YrKgmgpbQAmVfaOLin59DOSNC99kjXc9wO4IFo3ZKtlusb9m9O8r-28JX2Z3-4oBMp0eVffi25A7W9rn_1NUYXQWX-duRurlE', 'android', NULL, '2026-12-10 13:36:21', '2026-12-10 13:36:21', '2026-12-10 13:36:21');

-- --------------------------------------------------------

--
-- Estrutura da tabela `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` varchar(255) NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `fields`
--

CREATE TABLE `fields` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(150) NOT NULL,
  `province_id` bigint(20) UNSIGNED NOT NULL,
  `municipality_id` bigint(20) UNSIGNED NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `created_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `team_id` bigint(20) UNSIGNED DEFAULT NULL,
  `is_verified` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `fields`
--

INSERT INTO `fields` (`id`, `name`, `province_id`, `municipality_id`, `address`, `created_by_user_id`, `team_id`, `is_verified`, `created_at`, `updated_at`) VALUES
(1, 'Campo do Kilamba', 11, 94, 'Centralidade do Kilamba, Luanda', NULL, NULL, 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(2, 'Campo da Cidadela', 11, 92, 'Cidadela Desportiva, Luanda', NULL, NULL, 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(3, 'Campo do Prenda', 11, 92, 'Bairro Prenda, Luanda', NULL, NULL, 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(4, 'Campo de Talatona', 11, 93, 'Talatona, Luanda', NULL, NULL, 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(5, 'Campo do Rocha Pinto', 11, 92, 'Rocha Pinto, Luanda', NULL, NULL, 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(6, 'Campo de Viana', 11, 96, 'Sede de Viana, Luanda', NULL, NULL, 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(7, 'sdff', 1, 3, NULL, 2, NULL, 0, '2026-12-09 21:42:33', '2026-12-09 21:42:33');

-- --------------------------------------------------------

--
-- Estrutura da tabela `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `jobs`
--

INSERT INTO `jobs` (`id`, `queue`, `payload`, `attempts`, `reserved_at`, `available_at`, `created_at`) VALUES
(15, 'default', '{\"uuid\":\"1087a930-b44c-4592-8d19-8c693504ca7b\",\"displayName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":3,\"maxExceptions\":null,\"failOnTimeout\":false,\"countCrashesAsExceptions\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"deleteWhenMissingModels\":false,\"data\":{\"commandName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"command\":\"O:31:\\\"App\\\\Jobs\\\\SendFcmNotificationJob\\\":1:{s:14:\\\"notificationId\\\";s:36:\\\"01a26035-c027-7564-9931-c00f2e7655c7\\\";}\",\"batchId\":null},\"createdAt\":1796910465,\"delay\":null}', 0, NULL, 1796910465, 1796910465),
(16, 'default', '{\"uuid\":\"31e5c8bc-d0a1-44bc-95a3-8ccd9445b67a\",\"displayName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":3,\"maxExceptions\":null,\"failOnTimeout\":false,\"countCrashesAsExceptions\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"deleteWhenMissingModels\":false,\"data\":{\"commandName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"command\":\"O:31:\\\"App\\\\Jobs\\\\SendFcmNotificationJob\\\":1:{s:14:\\\"notificationId\\\";s:36:\\\"01a26035-c047-727e-bd70-90d2b5db2a76\\\";}\",\"batchId\":null},\"createdAt\":1796910465,\"delay\":null}', 0, NULL, 1796910465, 1796910465),
(17, 'default', '{\"uuid\":\"c0de8e73-7b55-4e46-8ae2-a808fb876dd5\",\"displayName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":3,\"maxExceptions\":null,\"failOnTimeout\":false,\"countCrashesAsExceptions\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"deleteWhenMissingModels\":false,\"data\":{\"commandName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"command\":\"O:31:\\\"App\\\\Jobs\\\\SendFcmNotificationJob\\\":1:{s:14:\\\"notificationId\\\";s:36:\\\"01a26035-c048-7f64-9035-1b546b49a43c\\\";}\",\"batchId\":null},\"createdAt\":1796910465,\"delay\":null}', 0, NULL, 1796910465, 1796910465),
(18, 'default', '{\"uuid\":\"99d98e16-882b-4ba3-b8f6-3989dc73c608\",\"displayName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"job\":\"Illuminate\\\\Queue\\\\CallQueuedHandler@call\",\"maxTries\":3,\"maxExceptions\":null,\"failOnTimeout\":false,\"countCrashesAsExceptions\":false,\"backoff\":null,\"timeout\":null,\"retryUntil\":null,\"deleteWhenMissingModels\":false,\"data\":{\"commandName\":\"App\\\\Jobs\\\\SendFcmNotificationJob\",\"command\":\"O:31:\\\"App\\\\Jobs\\\\SendFcmNotificationJob\\\":1:{s:14:\\\"notificationId\\\";s:36:\\\"01a26035-c054-7efd-bc0b-5d4c5134ca09\\\";}\",\"batchId\":null},\"createdAt\":1796910465,\"delay\":null}', 0, NULL, 1796910465, 1796910465);

-- --------------------------------------------------------

--
-- Estrutura da tabela `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `matches`
--

CREATE TABLE `matches` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `inviting_team_id` bigint(20) UNSIGNED NOT NULL,
  `invited_team_id` bigint(20) UNSIGNED NOT NULL,
  `created_by_user_id` bigint(20) UNSIGNED NOT NULL,
  `field_id` bigint(20) UNSIGNED DEFAULT NULL,
  `field_name` varchar(150) NOT NULL,
  `match_date` date NOT NULL,
  `match_time` time NOT NULL,
  `scheduled_at` datetime NOT NULL,
  `alternative_days` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`alternative_days`)),
  `observations` text DEFAULT NULL,
  `is_open_for_players` tinyint(1) NOT NULL DEFAULT 0,
  `open_slots_limit` smallint(5) UNSIGNED DEFAULT NULL,
  `status` enum('proposed','confirmed','realized','cancelled') NOT NULL DEFAULT 'proposed',
  `cancellation_reason` varchar(300) DEFAULT NULL,
  `cancelled_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `confirmed_at` timestamp NULL DEFAULT NULL,
  `realized_at` timestamp NULL DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `reminder_sent_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `matches`
--

INSERT INTO `matches` (`id`, `inviting_team_id`, `invited_team_id`, `created_by_user_id`, `field_id`, `field_name`, `match_date`, `match_time`, `scheduled_at`, `alternative_days`, `observations`, `is_open_for_players`, `open_slots_limit`, `status`, `cancellation_reason`, `cancelled_by_user_id`, `confirmed_at`, `realized_at`, `cancelled_at`, `reminder_sent_at`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 2, 2, 'Campo da Cidadela', '2026-12-12', '20:00:00', '2026-12-12 20:00:00', '[\"wed\"]', 'ok', 1, NULL, 'realized', NULL, NULL, '2026-12-09 21:24:20', '2026-12-09 21:26:10', NULL, NULL, '2026-12-09 21:21:59', '2026-12-09 21:26:10'),
(2, 2, 1, 2, 7, 'sdff', '2026-12-12', '20:00:00', '2026-12-12 20:00:00', '[\"wed\",\"fri\",\"sat\"]', NULL, 0, NULL, 'realized', NULL, NULL, '2026-12-09 21:46:49', '2026-12-09 21:49:41', NULL, NULL, '2026-12-09 21:42:35', '2026-12-09 21:49:41');

-- --------------------------------------------------------

--
-- Estrutura da tabela `match_attendances`
--

CREATE TABLE `match_attendances` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `match_id` bigint(20) UNSIGNED NOT NULL,
  `team_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `status` enum('going','not_going') NOT NULL,
  `responded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `match_goals`
--

CREATE TABLE `match_goals` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `match_id` bigint(20) UNSIGNED NOT NULL,
  `team_id` bigint(20) UNSIGNED NOT NULL,
  `player_user_id` bigint(20) UNSIGNED NOT NULL,
  `goals_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `match_goals`
--

INSERT INTO `match_goals` (`id`, `match_id`, `team_id`, `player_user_id`, `goals_count`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 2, 2, '2026-12-09 21:25:22', '2026-12-09 21:25:22');

-- --------------------------------------------------------

--
-- Estrutura da tabela `match_open_participants`
--

CREATE TABLE `match_open_participants` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `match_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `joined_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `match_results`
--

CREATE TABLE `match_results` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `match_id` bigint(20) UNSIGNED NOT NULL,
  `inviting_team_score` tinyint(3) UNSIGNED NOT NULL,
  `invited_team_score` tinyint(3) UNSIGNED NOT NULL,
  `submitted_by_team_id` bigint(20) UNSIGNED NOT NULL,
  `submitted_by_user_id` bigint(20) UNSIGNED NOT NULL,
  `status` enum('submitted','confirmed','contested') NOT NULL DEFAULT 'submitted',
  `confirmed_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `confirmed_at` timestamp NULL DEFAULT NULL,
  `contested_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `contested_reason` varchar(400) DEFAULT NULL,
  `contested_at` timestamp NULL DEFAULT NULL,
  `stats_applied_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `match_results`
--

INSERT INTO `match_results` (`id`, `match_id`, `inviting_team_score`, `invited_team_score`, `submitted_by_team_id`, `submitted_by_user_id`, `status`, `confirmed_by_user_id`, `confirmed_at`, `contested_by_user_id`, `contested_reason`, `contested_at`, `stats_applied_at`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 2, 2, 2, 'confirmed', 3, '2026-12-09 21:26:10', NULL, NULL, NULL, '2026-12-09 21:26:10', '2026-12-09 21:25:22', '2026-12-09 21:26:10'),
(2, 2, 0, 0, 1, 3, 'confirmed', 2, '2026-12-09 21:49:41', NULL, NULL, NULL, '2026-12-09 21:49:41', '2026-12-09 21:48:29', '2026-12-09 21:49:41');

-- --------------------------------------------------------

--
-- Estrutura da tabela `match_status_logs`
--

CREATE TABLE `match_status_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `match_id` bigint(20) UNSIGNED NOT NULL,
  `from_status` varchar(30) DEFAULT NULL,
  `to_status` varchar(30) NOT NULL,
  `actor_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `match_status_logs`
--

INSERT INTO `match_status_logs` (`id`, `match_id`, `from_status`, `to_status`, `actor_user_id`, `metadata`, `created_at`) VALUES
(1, 1, NULL, 'proposed', 2, '{\"field_name\":\"Campo da Cidadela\",\"scheduled_at\":\"2026-12-12T20:00:00+00:00\"}', '2026-12-09 21:21:59'),
(2, 1, 'proposed', 'confirmed', 3, NULL, '2026-12-09 21:24:20'),
(3, 1, 'confirmed', 'result_submitted', 2, '{\"score\":\"3 \\u2013 2\",\"submitted_by_team_id\":2}', '2026-12-09 21:25:22'),
(4, 1, 'confirmed', 'realized', 3, '{\"score\":\"3 \\u2013 2\"}', '2026-12-09 21:26:10'),
(5, 2, NULL, 'proposed', 2, '{\"field_name\":\"sdff\",\"scheduled_at\":\"2026-12-12T20:00:00+00:00\"}', '2026-12-09 21:42:35'),
(6, 2, 'proposed', 'confirmed', 3, NULL, '2026-12-09 21:46:49'),
(7, 2, 'confirmed', 'result_submitted', 3, '{\"score\":\"0 \\u2013 0\",\"submitted_by_team_id\":1}', '2026-12-09 21:48:29'),
(8, 2, 'confirmed', 'realized', 2, '{\"score\":\"0 \\u2013 0\"}', '2026-12-09 21:49:41');

-- --------------------------------------------------------

--
-- Estrutura da tabela `match_team_ratings`
--

CREATE TABLE `match_team_ratings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `match_id` bigint(20) UNSIGNED NOT NULL,
  `rater_user_id` bigint(20) UNSIGNED NOT NULL,
  `rater_team_id` bigint(20) UNSIGNED NOT NULL,
  `rated_team_id` bigint(20) UNSIGNED NOT NULL,
  `rating` tinyint(3) UNSIGNED NOT NULL,
  `comment` varchar(400) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `match_team_ratings`
--

INSERT INTO `match_team_ratings` (`id`, `match_id`, `rater_user_id`, `rater_team_id`, `rated_team_id`, `rating`, `comment`, `created_at`, `updated_at`) VALUES
(1, 2, 3, 1, 2, 4, NULL, '2026-12-09 22:13:30', '2026-12-09 22:13:30'),
(2, 1, 3, 1, 2, 2, NULL, '2026-12-09 22:14:00', '2026-12-09 22:14:00'),
(3, 1, 2, 2, 1, 4, NULL, '2026-12-10 16:17:11', '2026-12-10 16:17:11');

-- --------------------------------------------------------

--
-- Estrutura da tabela `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_12_07_142533_create_personal_access_tokens_table', 1),
(5, '2026_12_07_150000_update_users_table_for_peladeiros', 1),
(6, '2026_12_07_150100_create_locations_and_fields_tables', 1),
(7, '2026_12_07_150200_create_player_profiles_table', 1),
(8, '2026_12_07_150300_create_teams_and_memberships_tables', 1),
(9, '2026_12_07_150400_create_matches_and_results_tables', 1),
(10, '2026_12_07_150500_create_notifications_and_device_tokens_tables', 1),
(11, '2026_12_09_180000_add_official_teams_and_open_matches_support', 2),
(12, '2026_12_09_220000_create_match_attendances_table', 2),
(13, '2026_12_09_230000_create_match_team_ratings_table', 3),
(14, '2026_12_09_235000_add_team_id_to_fields_table', 3),
(15, '2026_12_10_090000_add_is_admin_to_users_table', 4),
(16, '2026_12_10_120000_create_team_reports_table', 4),
(17, '2026_12_10_150000_create_deletion_requests_table', 5),
(18, '2026_12_10_160000_create_app_settings_table', 5);

-- --------------------------------------------------------

--
-- Estrutura da tabela `municipalities`
--

CREATE TABLE `municipalities` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `province_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(120) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `municipalities`
--

INSERT INTO `municipalities` (`id`, `province_id`, `name`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 1, 'Dande', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(2, 1, 'Ambriz', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(3, 1, 'Bula Atumba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(4, 1, 'Dembos', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(5, 1, 'Nambuangongo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(6, 1, 'Pango Aluquém', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(7, 2, 'Benguela', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(8, 2, 'Lobito', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(9, 2, 'Catumbela', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(10, 2, 'Baía Farta', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(11, 2, 'Balombo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(12, 2, 'Bocoio', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(13, 2, 'Caimbambo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(14, 2, 'Chongorói', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(15, 2, 'Cubal', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(16, 2, 'Ganda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(17, 3, 'Cuito', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(18, 3, 'Andulo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(19, 3, 'Camacupa', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(20, 3, 'Catabola', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(21, 3, 'Chinguar', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(22, 3, 'Chitembo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(23, 3, 'Cuemba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(24, 3, 'Cunhinga', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(25, 3, 'Nharea', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(26, 4, 'Cabinda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(27, 4, 'Belize', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(28, 4, 'Buco-Zau', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(29, 4, 'Cacongo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(30, 5, 'Menongue', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(31, 5, 'Calai', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(32, 5, 'Cuangar', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(33, 5, 'Cuchi', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(34, 5, 'Cuito Cuanavale', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(35, 5, 'Dirico', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(36, 5, 'Mavinga', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(37, 5, 'Nancova', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(38, 5, 'Rivungo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(39, 6, 'Cazengo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(40, 6, 'Ambaca', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(41, 6, 'Banga', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(42, 6, 'Bolongongo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(43, 6, 'Cambambe', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(44, 6, 'Golungo Alto', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(45, 6, 'Gonguembo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(46, 6, 'Lucala', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(47, 6, 'Quiculungo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(48, 6, 'Samba Cajú', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(49, 7, 'Sumbe', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(50, 7, 'Amboim', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(51, 7, 'Cassongue', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(52, 7, 'Cela', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(53, 7, 'Conda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(54, 7, 'Ebo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(55, 7, 'Libolo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(56, 7, 'Mussende', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(57, 7, 'Porto Amboim', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(58, 7, 'Quibala', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(59, 7, 'Quilenda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(60, 7, 'Seles', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(61, 8, 'Cuanhama', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(62, 8, 'Cahama', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(63, 8, 'Curoca', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(64, 8, 'Cuvelai', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(65, 8, 'Namacunde', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(66, 8, 'Ombadja', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(67, 9, 'Huambo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(68, 9, 'Bailundo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(69, 9, 'Caála', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(70, 9, 'Cachiungo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(71, 9, 'Chicala-Choloanga', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(72, 9, 'Chinjenje', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(73, 9, 'Ecunha', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(74, 9, 'Londuimbali', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(75, 9, 'Longonjo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(76, 9, 'Mungo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(77, 9, 'Ucuma', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(78, 10, 'Lubango', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(79, 10, 'Caconda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(80, 10, 'Cacula', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(81, 10, 'Caluquembe', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(82, 10, 'Chiange', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(83, 10, 'Chibia', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(84, 10, 'Chicomba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(85, 10, 'Chipindo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(86, 10, 'Cuvango', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(87, 10, 'Humpata', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(88, 10, 'Jamba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(89, 10, 'Matala', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(90, 10, 'Quilengues', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(91, 10, 'Quipungo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(92, 11, 'Luanda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(93, 11, 'Talatona', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(94, 11, 'Kilamba Kiaxi', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(95, 11, 'Belas', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(96, 11, 'Viana', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(97, 11, 'Cazenga', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(98, 11, 'Cacuaco', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(99, 11, 'Icolo e Bengo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(100, 11, 'Quiçama', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(101, 12, 'Chitato', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(102, 12, 'Cambulo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(103, 12, 'Capenda-Camulemba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(104, 12, 'Caungula', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(105, 12, 'Cuango', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(106, 12, 'Cuílo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(107, 12, 'Lóvua', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(108, 12, 'Lubalo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(109, 12, 'Lucapa', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(110, 12, 'Xá-Muteba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(111, 13, 'Saurimo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(112, 13, 'Cacolo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(113, 13, 'Dala', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(114, 13, 'Muconda', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(115, 14, 'Malanje', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(116, 14, 'Cacuso', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(117, 14, 'Calandula', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(118, 14, 'Cambundi-Catembo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(119, 14, 'Cangandala', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(120, 14, 'Caombo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(121, 14, 'Cuaba Nzogo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(122, 14, 'Cunda-Dia-Baze', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(123, 14, 'Luquembo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(124, 14, 'Marimba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(125, 14, 'Massango', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(126, 14, 'Mucari', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(127, 14, 'Quela', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(128, 14, 'Quirima', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(129, 15, 'Moxico', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(130, 15, 'Alto Zambeze', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(131, 15, 'Bundas', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(132, 15, 'Camanongue', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(133, 15, 'Léua', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(134, 15, 'Luacano', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(135, 15, 'Luau', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(136, 15, 'Luchazes', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(137, 15, 'Cameia', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(138, 16, 'Moçâmedes', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(139, 16, 'Bibala', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(140, 16, 'Camucuio', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(141, 16, 'Tômbwa', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(142, 16, 'Virei', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(143, 17, 'Uíge', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(144, 17, 'Alto Cauale', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(145, 17, 'Ambuíla', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(146, 17, 'Bembe', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(147, 17, 'Buengas', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(148, 17, 'Bungo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(149, 17, 'Damba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(150, 17, 'Milunga', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(151, 17, 'Mucaba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(152, 17, 'Negage', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(153, 17, 'Puri', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(154, 17, 'Quimbele', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(155, 17, 'Quitexe', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(156, 17, 'Sanza Pombo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(157, 17, 'Songo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(158, 17, 'Zombo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(159, 18, 'Mbanza Kongo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(160, 18, 'Cuimba', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(161, 18, 'Nóqui', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(162, 18, 'Nzeto', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(163, 18, 'Soyo', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(164, 18, 'Tomboco', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40');

-- --------------------------------------------------------

--
-- Estrutura da tabela `notifications`
--

CREATE TABLE `notifications` (
  `id` char(36) NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `type` varchar(64) NOT NULL,
  `title` varchar(160) NOT NULL,
  `body` varchar(400) NOT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`data`)),
  `read_at` timestamp NULL DEFAULT NULL,
  `sent_via_fcm_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `type`, `title`, `body`, `data`, `read_at`, `sent_via_fcm_at`, `created_at`, `updated_at`) VALUES
('01a25c76-c78c-7381-94e9-98ec576d359b', 2, 'team_invitation_received', 'Novo convite de equipa', 'Xamariz FC convidou-te para integrar o plantel.', '{\"entity_type\":\"membership_request\",\"entity_id\":\"1\",\"route\":\"\\/invitations?tab=convites\"}', '2026-12-09 21:20:39', '2026-12-09 19:20:22', '2026-12-09 19:20:17', '2026-12-09 21:20:39'),
('01a25c77-1902-734f-8f2a-0437f10ba0a9', 3, 'membership_accepted', 'Convite aceite!', 'Ju Bivina aceitou integrar o Xamariz FC.', '{\"entity_type\":\"team\",\"entity_id\":\"1\",\"route\":\"\\/teams\\/1\"}', '2026-12-09 22:13:14', '2026-12-09 19:20:41', '2026-12-09 19:20:38', '2026-12-09 22:13:14'),
('01a25ce6-3166-7cb8-8ff0-b05468bac0af', 3, 'match_invitation_received', 'Novo convite de partida', 'FC Testemunha convidou o Xamariz FC para 12/12/2026 • 20h00.', '{\"entity_type\":\"match\",\"entity_id\":\"1\",\"route\":\"\\/matches\\/1\"}', '2026-12-09 22:12:57', '2026-12-09 21:22:03', '2026-12-09 21:21:59', '2026-12-09 22:12:57'),
('01a25ce8-59e3-76ed-8165-c026e6728914', 2, 'match_invitation_accepted', 'Partida confirmada!', 'Xamariz FC aceitou o confronto em Campo da Cidadela.', '{\"entity_type\":\"match\",\"entity_id\":\"1\",\"route\":\"\\/matches\\/1\"}', '2026-12-10 15:41:01', '2026-12-09 21:24:25', '2026-12-09 21:24:20', '2026-12-10 15:41:01'),
('01a25ce9-4ad0-7912-8a52-dbc49232762f', 3, 'match_result_submitted', 'Resultado submetido — confirma o placar', 'Foi registado o resultado 3 – 2 no jogo FC Testemunha vs Xamariz FC.', '{\"entity_type\":\"match\",\"entity_id\":\"1\",\"route\":\"\\/matches\\/1\"}', '2026-12-09 21:55:59', '2026-12-09 21:25:27', '2026-12-09 21:25:22', '2026-12-09 21:55:59'),
('01a25cea-0468-7aac-9cc9-cbbfacab6e01', 2, 'match_result_confirmed', 'Resultado oficial confirmado', 'FC Testemunha 3 – 2 Xamariz FC foi confirmado.', '{\"entity_type\":\"match\",\"entity_id\":\"1\",\"route\":\"\\/matches\\/1\"}', '2026-12-10 15:41:01', '2026-12-09 21:26:14', '2026-12-09 21:26:10', '2026-12-10 15:41:01'),
('01a25cea-046c-7d4b-92a8-e7b40448c6c0', 2, 'match_result_confirmed', 'Resultado oficial confirmado', 'FC Testemunha 3 – 2 Xamariz FC foi confirmado.', '{\"entity_type\":\"match\",\"entity_id\":\"1\",\"route\":\"\\/matches\\/1\"}', '2026-12-10 15:41:01', '2026-12-09 21:26:15', '2026-12-09 21:26:10', '2026-12-10 15:41:01'),
('01a25cea-046f-738d-a347-7deb06ecf2b0', 3, 'match_result_confirmed', 'Resultado oficial confirmado', 'FC Testemunha 3 – 2 Xamariz FC foi confirmado.', '{\"entity_type\":\"match\",\"entity_id\":\"1\",\"route\":\"\\/matches\\/1\"}', '2026-12-09 21:45:29', '2026-12-09 21:26:17', '2026-12-09 21:26:10', '2026-12-09 21:45:29'),
('01a25cf9-0ee0-7c08-98ec-6fd807d133e9', 3, 'match_invitation_received', 'Novo convite de partida', 'FC Testemunha convidou o Xamariz FC para 12/12/2026 • 20h00.', '{\"entity_type\":\"match\",\"entity_id\":\"2\",\"route\":\"\\/matches\\/2\"}', '2026-12-09 22:13:07', '2026-12-09 21:42:40', '2026-12-09 21:42:35', '2026-12-09 22:13:07'),
('01a25cfc-ed1a-7f37-84c8-03aed4ae5d3f', 2, 'match_invitation_accepted', 'Partida confirmada!', 'Xamariz FC aceitou o confronto em sdff.', '{\"entity_type\":\"match\",\"entity_id\":\"2\",\"route\":\"\\/matches\\/2\"}', '2026-12-10 15:41:01', '2026-12-09 21:46:51', '2026-12-09 21:46:49', '2026-12-10 15:41:01'),
('01a25cfe-7497-7902-b495-087b2e0d827b', 2, 'match_result_submitted', 'Resultado submetido — confirma o placar', 'Foi registado o resultado 0 – 0 no jogo FC Testemunha vs Xamariz FC.', '{\"entity_type\":\"match\",\"entity_id\":\"2\",\"route\":\"\\/matches\\/2\"}', '2026-12-10 15:41:01', '2026-12-09 21:48:32', '2026-12-09 21:48:29', '2026-12-10 15:41:01'),
('01a25cff-8e4a-7645-9859-a947d2d238ae', 2, 'match_result_confirmed', 'Resultado oficial confirmado', 'FC Testemunha 0 – 0 Xamariz FC foi confirmado.', '{\"entity_type\":\"match\",\"entity_id\":\"2\",\"route\":\"\\/matches\\/2\"}', '2026-12-10 15:41:01', '2026-12-09 21:49:47', '2026-12-09 21:49:41', '2026-12-10 15:41:01'),
('01a25cff-8e4c-7768-878d-2baeadd23b21', 2, 'match_result_confirmed', 'Resultado oficial confirmado', 'FC Testemunha 0 – 0 Xamariz FC foi confirmado.', '{\"entity_type\":\"match\",\"entity_id\":\"2\",\"route\":\"\\/matches\\/2\"}', '2026-12-10 15:41:01', '2026-12-09 21:49:49', '2026-12-09 21:49:41', '2026-12-10 15:41:01'),
('01a25cff-8e4d-755c-82e3-6aa9e8b15256', 3, 'match_result_confirmed', 'Resultado oficial confirmado', 'FC Testemunha 0 – 0 Xamariz FC foi confirmado.', '{\"entity_type\":\"match\",\"entity_id\":\"2\",\"route\":\"\\/matches\\/2\"}', '2026-12-09 22:13:04', '2026-12-09 21:49:50', '2026-12-09 21:49:41', '2026-12-09 22:13:04'),
('01a26035-c027-7564-9931-c00f2e7655c7', 2, 'admin_announcement', 'Amanhã é um bom dia para jogar', 'Encontra uma equipa perto da tua localidade, marca um jogo e chama os teus amigos para se divertirem...', '{\"route\":\"\\/home\"}', '2026-12-10 15:41:01', NULL, '2026-12-10 12:47:45', '2026-12-10 15:41:01'),
('01a26035-c047-727e-bd70-90d2b5db2a76', 3, 'admin_announcement', 'Amanhã é um bom dia para jogar', 'Encontra uma equipa perto da tua localidade, marca um jogo e chama os teus amigos para se divertirem...', '{\"route\":\"\\/home\"}', NULL, NULL, '2026-12-10 12:47:45', '2026-12-10 12:47:45'),
('01a26035-c048-7f64-9035-1b546b49a43c', 4, 'admin_announcement', 'Amanhã é um bom dia para jogar', 'Encontra uma equipa perto da tua localidade, marca um jogo e chama os teus amigos para se divertirem...', '{\"route\":\"\\/home\"}', NULL, NULL, '2026-12-10 12:47:45', '2026-12-10 12:47:45'),
('01a26035-c054-7efd-bc0b-5d4c5134ca09', 5, 'admin_announcement', 'Amanhã é um bom dia para jogar', 'Encontra uma equipa perto da tua localidade, marca um jogo e chama os teus amigos para se divertirem...', '{\"route\":\"\\/home\"}', NULL, NULL, '2026-12-10 12:47:45', '2026-12-10 12:47:45'),
('01a2603d-08c4-751e-8dd0-d4317b9fc647', 2, 'admin_announcement', 'Amanhã é Sexta-Feira bom dia para Jogar', 'Encontra uma equipa, marca um jogo e chamas os teus amigos para se divertirem...', '{\"route\":\"\\/notifications\"}', '2026-12-10 15:41:01', '2026-12-10 12:55:43', '2026-12-10 12:55:42', '2026-12-10 15:41:01'),
('01a2603d-0e84-7bba-8e22-172d82a89e78', 3, 'admin_announcement', 'Amanhã é Sexta-Feira bom dia para Jogar', 'Encontra uma equipa, marca um jogo e chamas os teus amigos para se divertirem...', '{\"route\":\"\\/notifications\"}', NULL, '2026-12-10 12:55:45', '2026-12-10 12:55:43', '2026-12-10 12:55:45'),
('01a2603d-156e-709f-9f98-0b1daeb0f729', 4, 'admin_announcement', 'Amanhã é Sexta-Feira bom dia para Jogar', 'Encontra uma equipa, marca um jogo e chamas os teus amigos para se divertirem...', '{\"route\":\"\\/notifications\"}', NULL, '2026-12-10 12:55:46', '2026-12-10 12:55:45', '2026-12-10 12:55:46'),
('01a2603d-1a78-7f78-9c24-a032f36c7a3a', 5, 'admin_announcement', 'Amanhã é Sexta-Feira bom dia para Jogar', 'Encontra uma equipa, marca um jogo e chamas os teus amigos para se divertirem...', '{\"route\":\"\\/notifications\"}', NULL, NULL, '2026-12-10 12:55:46', '2026-12-10 12:55:46'),
('01a2605d-2eb9-70f9-91b2-312570794511', 2, 'team_invitation_received', 'Novo convite de equipa', 'Xamariz Fc convidou-te para integrar o plantel.', '{\"entity_type\":\"membership_request\",\"entity_id\":\"2\",\"route\":\"\\/invitations?tab=convites\"}', '2026-12-10 15:40:58', '2026-12-10 13:30:51', '2026-12-10 13:30:49', '2026-12-10 15:40:58'),
('01a2605d-825b-7f5c-9a7a-a42b0139f1c7', 4, 'membership_accepted', 'Convite aceite!', 'Ju Bivina aceitou integrar o Xamariz Fc.', '{\"entity_type\":\"team\",\"entity_id\":\"3\",\"route\":\"\\/teams\\/3\"}', NULL, '2026-12-10 13:31:12', '2026-12-10 13:31:10', '2026-12-10 13:31:12'),
('01a2605e-4004-7414-80db-9e3ea86c8615', 6, 'team_invitation_received', 'Novo convite de equipa', 'Xamariz Fc convidou-te para integrar o plantel.', '{\"entity_type\":\"membership_request\",\"entity_id\":\"3\",\"route\":\"\\/invitations?tab=convites\"}', '2026-12-10 13:32:19', NULL, '2026-12-10 13:31:59', '2026-12-10 13:32:19'),
('01a2605e-a295-7462-b56a-e09f90743e0c', 4, 'membership_accepted', 'Convite aceite!', 'Isaías Adão aceitou integrar o Xamariz Fc.', '{\"entity_type\":\"team\",\"entity_id\":\"3\",\"route\":\"\\/teams\\/3\"}', NULL, '2026-12-10 13:32:27', '2026-12-10 13:32:24', '2026-12-10 13:32:27');

-- --------------------------------------------------------

--
-- Estrutura da tabela `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(4, 'App\\Models\\User', 2, 'android', '3eab58cc2098cc2ccc58395875902d8a5d5397810210c54aa9a4fdefc354d56d', '[\"*\"]', '2026-12-10 12:47:11', NULL, '2026-12-09 19:16:35', '2026-12-10 12:47:11'),
(6, 'App\\Models\\User', 4, 'android', '63a3594d344bbabfa23661354f4e9c5410c38ac892f13e73a8d58166c3f07a34', '[\"*\"]', '2026-12-10 13:43:16', NULL, '2026-12-10 10:44:38', '2026-12-10 13:43:16'),
(9, 'App\\Models\\User', 6, 'android', '12b5da0f6134213dfc857669953e6550101b5d2683fa9405b7210bf2763015ef', '[\"*\"]', '2026-12-10 13:32:30', NULL, '2026-12-10 13:31:21', '2026-12-10 13:32:30'),
(10, 'App\\Models\\User', 6, 'android', '23c7f258ed4f9f52729e437f32fff68c60f66bb3acd8425ad52f8b2c6667b317', '[\"*\"]', '2026-12-10 13:38:42', NULL, '2026-12-10 13:36:15', '2026-12-10 13:38:42'),
(11, 'App\\Models\\User', 2, 'android', 'e0fb82946b045e8fae9769a874f2826c3b9fbbb0dddc437f9db14bd40220a335', '[\"*\"]', '2026-12-10 16:17:18', NULL, '2026-12-10 16:03:51', '2026-12-10 16:17:18');

-- --------------------------------------------------------

--
-- Estrutura da tabela `player_profiles`
--

CREATE TABLE `player_profiles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `province_id` bigint(20) UNSIGNED NOT NULL,
  `municipality_id` bigint(20) UNSIGNED NOT NULL,
  `position` enum('goalkeeper','defender','midfielder','forward') NOT NULL,
  `bio` varchar(300) DEFAULT NULL,
  `matches_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `goals_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `active_teams_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `player_profiles`
--

INSERT INTO `player_profiles` (`id`, `user_id`, `full_name`, `photo_path`, `province_id`, `municipality_id`, `position`, `bio`, `matches_count`, `goals_count`, `active_teams_count`, `created_at`, `updated_at`) VALUES
(1, 1, 'Junior Fernandes', 'avatars/f1569986-bc7e-4117-ac2d-60c5e3fac9fd.jpg', 11, 95, 'midfielder', 'Muito bom de bola', 0, 0, 0, '2026-12-09 15:17:11', '2026-12-09 16:38:37'),
(2, 2, 'Ju Bivina', 'avatars/a251a6b9-ff45-48cd-bf9f-59a739cfc49c.jpg', 11, 95, 'forward', 'Grande Fraco', 2, 2, 3, '2026-12-09 19:16:55', '2026-12-10 15:16:02'),
(3, 3, 'Dono da Boca', NULL, 4, 27, 'defender', NULL, 2, 0, 1, '2026-12-09 21:24:04', '2026-12-09 22:22:27'),
(4, 4, 'Adriano Mateus Faria', 'avatars/a25e14bd-0a20-48dd-a2d9-366d251f8858.jpg', 11, 95, 'forward', 'Quero jogar', 0, 0, 1, '2026-12-10 10:45:23', '2026-12-10 13:27:20'),
(5, 6, 'Isaías Adão', 'avatars/cd95eab2-a9b8-4932-8a4f-34b703cb4f01.jpg', 11, 95, 'forward', 'muito craque', 0, 0, 1, '2026-12-10 13:23:53', '2026-12-10 13:37:40');

-- --------------------------------------------------------

--
-- Estrutura da tabela `provinces`
--

CREATE TABLE `provinces` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `code` varchar(10) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `provinces`
--

INSERT INTO `provinces` (`id`, `name`, `code`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Bengo', 'BGO', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(2, 'Benguela', 'BGU', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(3, 'Bié', 'BIE', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(4, 'Cabinda', 'CAB', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(5, 'Cuando Cubango', 'CCU', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(6, 'Cuanza Norte', 'CNO', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(7, 'Cuanza Sul', 'CSU', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(8, 'Cunene', 'CNN', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(9, 'Huambo', 'HUA', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(10, 'Huíla', 'HUI', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(11, 'Luanda', 'LUA', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(12, 'Lunda Norte', 'LNO', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(13, 'Lunda Sul', 'LSU', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(14, 'Malanje', 'MAL', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(15, 'Moxico', 'MOX', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(16, 'Namibe', 'NAM', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(17, 'Uíge', 'UIG', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40'),
(18, 'Zaire', 'ZAI', 1, '2026-12-09 14:15:40', '2026-12-09 14:15:40');

-- --------------------------------------------------------

--
-- Estrutura da tabela `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('dS13f6Wij9D6HRUNvgG1saIhmJQjpWGI9sd9RtiY', 5, '192.168.88.244', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJPNHJBaEdIcWZMSHB2UUltMWlCbWVNQVlaeUNQZUNRRW1udGdTZWhJIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzE5Mi4xNjguODguMjQ0OjgwMDAiLCJyb3V0ZSI6ImxhbmRpbmcifSwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119LCJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI6NSwicGFzc3dvcmRfaGFzaF93ZWIiOiI2MDNmYjk4MWRjNjM4MGZiNDcyODhhNDllOTM0MDc0NGFkZjA4YmI3NjkxMDBmM2EzOWY3ODZhY2M5YWI3ZWM0In0=', 1796921988);

-- --------------------------------------------------------

--
-- Estrutura da tabela `teams`
--

CREATE TABLE `teams` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `created_by_user_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(120) NOT NULL,
  `slug` varchar(140) NOT NULL,
  `emblem_path` varchar(255) DEFAULT NULL,
  `cover_path` varchar(255) DEFAULT NULL,
  `province_id` bigint(20) UNSIGNED NOT NULL,
  `municipality_id` bigint(20) UNSIGNED NOT NULL,
  `description` varchar(500) NOT NULL,
  `favorite_field_id` bigint(20) UNSIGNED DEFAULT NULL,
  `favorite_field_custom` varchar(150) DEFAULT NULL,
  `available_days` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`available_days`)),
  `is_accepting_players` tinyint(1) NOT NULL DEFAULT 1,
  `is_official` tinyint(1) NOT NULL DEFAULT 0,
  `matches_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `active_players_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `wins_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `draws_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `losses_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `teams`
--

INSERT INTO `teams` (`id`, `created_by_user_id`, `name`, `slug`, `emblem_path`, `cover_path`, `province_id`, `municipality_id`, `description`, `favorite_field_id`, `favorite_field_custom`, `available_days`, `is_accepting_players`, `is_official`, `matches_count`, `active_players_count`, `wins_count`, `draws_count`, `losses_count`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 3, 'Xamariz FC', 'xamariz-fc-hlmvk', 'teams/emblems/0365742b-b695-47fc-a2b9-766532aa89a2.jpg', 'teams/covers/8b2b9bbc-47f4-42dd-b8ce-5ecdf7d16c9c.jpg', 11, 95, 'Melhor clube das Agências de Marketing', NULL, NULL, '[\"fri\",\"sat\"]', 0, 0, 2, 2, 0, 1, 1, '2026-12-09 19:19:44', '2026-12-10 15:46:14', '2026-12-10 15:46:14'),
(2, 2, 'FC Testemunha', 'fc-testemunha-lqkss', 'teams/emblems/ac5b8933-8158-49b0-9e50-2d42faf94927.jpg', NULL, 1, 3, 'ok ok.', NULL, NULL, '[]', 1, 0, 2, 1, 1, 1, 0, '2026-12-09 21:20:17', '2026-12-10 15:18:11', NULL),
(3, 4, 'Xamariz Fc', 'adf-fc-jqukc', 'teams/emblems/55e3aa99-fdd9-489d-8f3a-9b242748ea01.jpg', 'teams/covers/d9c78fb1-5797-4391-820b-34ffea82d1a8.jpg', 11, 95, 'A melhor equipa de Angola', NULL, 'AFA', '[\"sat\",\"sun\",\"fri\"]', 1, 1, 0, 3, 0, 0, 0, '2026-12-10 13:27:20', '2026-12-10 15:49:15', NULL);

-- --------------------------------------------------------

--
-- Estrutura da tabela `team_memberships`
--

CREATE TABLE `team_memberships` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `team_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `role` enum('manager','member') NOT NULL DEFAULT 'member',
  `status` enum('active','left','removed') NOT NULL DEFAULT 'active',
  `active_flag` tinyint(4) GENERATED ALWAYS AS (case when `status` = 'active' then 1 else NULL end) STORED,
  `jersey_number` tinyint(3) UNSIGNED DEFAULT NULL,
  `joined_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `ended_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `team_memberships`
--

INSERT INTO `team_memberships` (`id`, `team_id`, `user_id`, `role`, `status`, `jersey_number`, `joined_at`, `ended_at`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 'manager', 'active', NULL, '2026-12-09 19:19:44', NULL, '2026-12-09 19:19:44', '2026-12-09 19:19:44'),
(2, 1, 2, 'member', 'active', NULL, '2026-12-09 19:20:38', NULL, '2026-12-09 19:20:38', '2026-12-09 19:20:38'),
(3, 2, 2, 'manager', 'active', NULL, '2026-12-09 21:20:17', NULL, '2026-12-09 21:20:17', '2026-12-09 21:20:17'),
(4, 3, 4, 'manager', 'active', NULL, '2026-12-10 13:27:20', NULL, '2026-12-10 13:27:20', '2026-12-10 13:27:20'),
(5, 3, 2, 'member', 'active', NULL, '2026-12-10 13:31:10', NULL, '2026-12-10 13:31:10', '2026-12-10 13:31:10'),
(6, 3, 6, 'member', 'active', NULL, '2026-12-10 13:32:24', NULL, '2026-12-10 13:32:24', '2026-12-10 13:32:24');

-- --------------------------------------------------------

--
-- Estrutura da tabela `team_membership_requests`
--

CREATE TABLE `team_membership_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `team_id` bigint(20) UNSIGNED NOT NULL,
  `player_user_id` bigint(20) UNSIGNED NOT NULL,
  `initiated_by_user_id` bigint(20) UNSIGNED NOT NULL,
  `direction` enum('player_to_team','team_to_player') NOT NULL,
  `status` enum('pending','accepted','rejected','cancelled') NOT NULL DEFAULT 'pending',
  `pending_flag` tinyint(4) GENERATED ALWAYS AS (case when `status` = 'pending' then 1 else NULL end) STORED,
  `message` varchar(300) DEFAULT NULL,
  `responded_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `responded_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `team_membership_requests`
--

INSERT INTO `team_membership_requests` (`id`, `team_id`, `player_user_id`, `initiated_by_user_id`, `direction`, `status`, `message`, `responded_by_user_id`, `responded_at`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 3, 'team_to_player', 'accepted', NULL, 2, '2026-12-09 19:20:38', '2026-12-09 19:20:17', '2026-12-09 19:20:38'),
(2, 3, 2, 4, 'team_to_player', 'accepted', NULL, 2, '2026-12-10 13:31:10', '2026-12-10 13:30:49', '2026-12-10 13:31:10'),
(3, 3, 6, 4, 'team_to_player', 'accepted', NULL, 6, '2026-12-10 13:32:24', '2026-12-10 13:31:59', '2026-12-10 13:32:24');

-- --------------------------------------------------------

--
-- Estrutura da tabela `team_reports`
--

CREATE TABLE `team_reports` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `team_id` bigint(20) UNSIGNED NOT NULL,
  `reporter_user_id` bigint(20) UNSIGNED NOT NULL,
  `reason` enum('unsportsmanlike','fake_team','no_show','offensive_content','other') NOT NULL,
  `description` varchar(600) DEFAULT NULL,
  `status` enum('pending','reviewed','resolved','dismissed') NOT NULL DEFAULT 'pending',
  `admin_notes` varchar(500) DEFAULT NULL,
  `reviewed_by_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura da tabela `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `firebase_uid` varchar(128) DEFAULT NULL,
  `phone_e164` varchar(20) DEFAULT NULL,
  `onboarding_completed_at` timestamp NULL DEFAULT NULL,
  `status` enum('active','suspended','deleted') NOT NULL DEFAULT 'active',
  `is_admin` tinyint(1) NOT NULL DEFAULT 0,
  `last_login_at` timestamp NULL DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `users`
--

INSERT INTO `users` (`id`, `firebase_uid`, `phone_e164`, `onboarding_completed_at`, `status`, `is_admin`, `last_login_at`, `name`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'pt64PXkEQKfPrdMTdhayCRly7FL2', '+244923873711', '2026-12-09 15:17:11', 'deleted', 0, '2026-12-09 16:37:31', 'Junior Fernandes', NULL, NULL, NULL, NULL, '2026-12-09 15:16:29', '2026-12-09 19:06:42', '2026-12-09 19:06:42'),
(2, NULL, NULL, '2026-12-09 19:16:55', 'active', 0, '2026-12-10 16:03:51', 'Ju Bivina', 'dev.juniorfernandes@gmail.com', NULL, '$2y$12$DuW6apJ8M.D/EepFT4nOZ.yh9r5gqiS6J4Lhv.N7bSqhh888Yomde', NULL, '2026-12-09 19:16:35', '2026-12-10 16:03:51', NULL),
(3, NULL, NULL, '2026-12-09 19:19:44', 'deleted', 0, '2026-12-09 19:19:05', 'Dono da Boca', 'team@xamarizmarketing.com', NULL, '$2y$12$mT7YBcYkeSVBOlahigsVfOJb7QE2NXodGqDpGDqyG2NHkixYn54La', NULL, '2026-12-09 19:19:05', '2026-12-10 13:21:46', '2026-12-10 13:21:46'),
(4, NULL, NULL, '2026-12-10 10:45:23', 'active', 0, '2026-12-10 10:44:38', 'Adriano Mateus Faria', 'caxeadriano@gmail.com', NULL, '$2y$12$eNkOT230W.ehRLNyy1HA1.EO3eLC//7uDLHofdKpDdZCu85mlL0SG', NULL, '2026-12-10 10:44:38', '2026-12-10 10:45:23', NULL),
(5, NULL, NULL, '2026-12-10 12:44:13', 'active', 1, '2026-12-10 12:44:41', 'Administrador Peladeiros', 'admin@aopeladeiros.online', NULL, '$2y$12$yeWZ2gS.KGR5IdB4gOkRuu7XsOpvPRd6rVlqZmXlFTu4Nk4obdxm.', NULL, '2026-12-10 12:44:13', '2026-12-10 12:44:41', NULL),
(6, NULL, NULL, '2026-12-10 13:23:53', 'active', 0, '2026-12-10 13:36:15', 'Isaías Adão', 'manicoadao2003@gmail.com', NULL, '$2y$12$4ty6BXE3ujKfGv0ZWHdY8uf4jZjXJn9KKDZT7tknHRBe2AJe.Gim.', NULL, '2026-12-10 13:22:54', '2026-12-10 13:36:15', NULL);

--
-- Índices para tabelas despejadas
--

--
-- Índices para tabela `app_settings`
--
ALTER TABLE `app_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `app_settings_key_unique` (`key`);

--
-- Índices para tabela `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Índices para tabela `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Índices para tabela `deletion_requests`
--
ALTER TABLE `deletion_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `deletion_requests_team_id_foreign` (`team_id`),
  ADD KEY `deletion_requests_reviewed_by_user_id_foreign` (`reviewed_by_user_id`),
  ADD KEY `deletion_requests_status_due_at_index` (`status`,`due_at`),
  ADD KEY `del_req_user_type_status_idx` (`requester_user_id`,`target_type`,`status`);

--
-- Índices para tabela `device_tokens`
--
ALTER TABLE `device_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `device_tokens_fcm_token_unique` (`fcm_token`),
  ADD KEY `device_tokens_user_id_platform_index` (`user_id`,`platform`);

--
-- Índices para tabela `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  ADD KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`);

--
-- Índices para tabela `fields`
--
ALTER TABLE `fields`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fields_municipality_id_foreign` (`municipality_id`),
  ADD KEY `fields_created_by_user_id_foreign` (`created_by_user_id`),
  ADD KEY `fields_province_id_municipality_id_index` (`province_id`,`municipality_id`),
  ADD KEY `fields_name_index` (`name`),
  ADD KEY `fields_team_id_is_verified_index` (`team_id`,`is_verified`);

--
-- Índices para tabela `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Índices para tabela `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Índices para tabela `matches`
--
ALTER TABLE `matches`
  ADD PRIMARY KEY (`id`),
  ADD KEY `matches_created_by_user_id_foreign` (`created_by_user_id`),
  ADD KEY `matches_field_id_foreign` (`field_id`),
  ADD KEY `matches_cancelled_by_user_id_foreign` (`cancelled_by_user_id`),
  ADD KEY `idx_matches_inviting` (`inviting_team_id`,`status`,`scheduled_at`),
  ADD KEY `idx_matches_invited` (`invited_team_id`,`status`,`scheduled_at`),
  ADD KEY `idx_matches_status_sched` (`status`,`scheduled_at`),
  ADD KEY `matches_open_discovery_idx` (`is_open_for_players`,`status`,`scheduled_at`);

--
-- Índices para tabela `match_attendances`
--
ALTER TABLE `match_attendances`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `match_attendances_match_id_user_id_unique` (`match_id`,`user_id`),
  ADD KEY `match_attendances_team_id_foreign` (`team_id`),
  ADD KEY `match_attendances_user_id_foreign` (`user_id`),
  ADD KEY `match_attendances_match_id_team_id_status_index` (`match_id`,`team_id`,`status`);

--
-- Índices para tabela `match_goals`
--
ALTER TABLE `match_goals`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_match_team_player_goal` (`match_id`,`team_id`,`player_user_id`),
  ADD KEY `match_goals_team_id_foreign` (`team_id`),
  ADD KEY `match_goals_player_user_id_index` (`player_user_id`);

--
-- Índices para tabela `match_open_participants`
--
ALTER TABLE `match_open_participants`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `match_open_participants_match_id_user_id_unique` (`match_id`,`user_id`),
  ADD KEY `match_open_participants_user_id_index` (`user_id`);

--
-- Índices para tabela `match_results`
--
ALTER TABLE `match_results`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `match_results_match_id_unique` (`match_id`),
  ADD KEY `match_results_submitted_by_team_id_foreign` (`submitted_by_team_id`),
  ADD KEY `match_results_submitted_by_user_id_foreign` (`submitted_by_user_id`),
  ADD KEY `match_results_confirmed_by_user_id_foreign` (`confirmed_by_user_id`),
  ADD KEY `match_results_contested_by_user_id_foreign` (`contested_by_user_id`);

--
-- Índices para tabela `match_status_logs`
--
ALTER TABLE `match_status_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `match_status_logs_actor_user_id_foreign` (`actor_user_id`),
  ADD KEY `match_status_logs_match_id_created_at_index` (`match_id`,`created_at`);

--
-- Índices para tabela `match_team_ratings`
--
ALTER TABLE `match_team_ratings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `match_team_ratings_unique` (`match_id`,`rater_user_id`,`rated_team_id`),
  ADD KEY `match_team_ratings_rater_user_id_foreign` (`rater_user_id`),
  ADD KEY `match_team_ratings_rater_team_id_foreign` (`rater_team_id`),
  ADD KEY `match_team_ratings_rated_team_id_index` (`rated_team_id`);

--
-- Índices para tabela `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Índices para tabela `municipalities`
--
ALTER TABLE `municipalities`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `municipalities_province_id_name_unique` (`province_id`,`name`),
  ADD KEY `municipalities_province_id_is_active_index` (`province_id`,`is_active`);

--
-- Índices para tabela `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_notif_user_read_created` (`user_id`,`read_at`,`created_at`);

--
-- Índices para tabela `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Índices para tabela `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Índices para tabela `player_profiles`
--
ALTER TABLE `player_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `player_profiles_user_id_unique` (`user_id`),
  ADD KEY `player_profiles_municipality_id_foreign` (`municipality_id`),
  ADD KEY `idx_player_loc_pos` (`province_id`,`municipality_id`,`position`),
  ADD KEY `player_profiles_position_index` (`position`),
  ADD KEY `player_profiles_full_name_index` (`full_name`);

--
-- Índices para tabela `provinces`
--
ALTER TABLE `provinces`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `provinces_name_unique` (`name`),
  ADD UNIQUE KEY `provinces_code_unique` (`code`);

--
-- Índices para tabela `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Índices para tabela `teams`
--
ALTER TABLE `teams`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `teams_slug_unique` (`slug`),
  ADD KEY `teams_created_by_user_id_foreign` (`created_by_user_id`),
  ADD KEY `teams_municipality_id_foreign` (`municipality_id`),
  ADD KEY `teams_favorite_field_id_foreign` (`favorite_field_id`),
  ADD KEY `teams_province_id_municipality_id_index` (`province_id`,`municipality_id`),
  ADD KEY `teams_name_index` (`name`),
  ADD KEY `teams_is_accepting_players_province_id_index` (`is_accepting_players`,`province_id`),
  ADD KEY `teams_is_official_index` (`is_official`);

--
-- Índices para tabela `team_memberships`
--
ALTER TABLE `team_memberships`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_team_user_active` (`team_id`,`user_id`,`active_flag`),
  ADD KEY `team_memberships_user_id_status_index` (`user_id`,`status`),
  ADD KEY `team_memberships_team_id_role_status_index` (`team_id`,`role`,`status`);

--
-- Índices para tabela `team_membership_requests`
--
ALTER TABLE `team_membership_requests`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_team_player_pending_req` (`team_id`,`player_user_id`,`pending_flag`),
  ADD KEY `team_membership_requests_initiated_by_user_id_foreign` (`initiated_by_user_id`),
  ADD KEY `team_membership_requests_responded_by_user_id_foreign` (`responded_by_user_id`),
  ADD KEY `idx_req_player_dir_status` (`player_user_id`,`direction`,`status`),
  ADD KEY `idx_req_team_dir_status` (`team_id`,`direction`,`status`);

--
-- Índices para tabela `team_reports`
--
ALTER TABLE `team_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `team_reports_reporter_user_id_foreign` (`reporter_user_id`),
  ADD KEY `team_reports_reviewed_by_user_id_foreign` (`reviewed_by_user_id`),
  ADD KEY `team_reports_status_created_at_index` (`status`,`created_at`),
  ADD KEY `team_reports_team_id_status_index` (`team_id`,`status`);

--
-- Índices para tabela `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD UNIQUE KEY `users_firebase_uid_unique` (`firebase_uid`),
  ADD UNIQUE KEY `users_phone_e164_unique` (`phone_e164`),
  ADD KEY `users_status_index` (`status`),
  ADD KEY `users_is_admin_index` (`is_admin`);

--
-- AUTO_INCREMENT de tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `app_settings`
--
ALTER TABLE `app_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `deletion_requests`
--
ALTER TABLE `deletion_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `device_tokens`
--
ALTER TABLE `device_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `fields`
--
ALTER TABLE `fields`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT de tabela `matches`
--
ALTER TABLE `matches`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `match_attendances`
--
ALTER TABLE `match_attendances`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `match_goals`
--
ALTER TABLE `match_goals`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de tabela `match_open_participants`
--
ALTER TABLE `match_open_participants`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `match_results`
--
ALTER TABLE `match_results`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `match_status_logs`
--
ALTER TABLE `match_status_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de tabela `match_team_ratings`
--
ALTER TABLE `match_team_ratings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT de tabela `municipalities`
--
ALTER TABLE `municipalities`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=165;

--
-- AUTO_INCREMENT de tabela `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de tabela `player_profiles`
--
ALTER TABLE `player_profiles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `provinces`
--
ALTER TABLE `provinces`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT de tabela `teams`
--
ALTER TABLE `teams`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `team_memberships`
--
ALTER TABLE `team_memberships`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de tabela `team_membership_requests`
--
ALTER TABLE `team_membership_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `team_reports`
--
ALTER TABLE `team_reports`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Restrições para despejos de tabelas
--

--
-- Limitadores para a tabela `deletion_requests`
--
ALTER TABLE `deletion_requests`
  ADD CONSTRAINT `deletion_requests_requester_user_id_foreign` FOREIGN KEY (`requester_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `deletion_requests_reviewed_by_user_id_foreign` FOREIGN KEY (`reviewed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `deletion_requests_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE SET NULL;

--
-- Limitadores para a tabela `device_tokens`
--
ALTER TABLE `device_tokens`
  ADD CONSTRAINT `device_tokens_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `fields`
--
ALTER TABLE `fields`
  ADD CONSTRAINT `fields_created_by_user_id_foreign` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fields_municipality_id_foreign` FOREIGN KEY (`municipality_id`) REFERENCES `municipalities` (`id`),
  ADD CONSTRAINT `fields_province_id_foreign` FOREIGN KEY (`province_id`) REFERENCES `provinces` (`id`),
  ADD CONSTRAINT `fields_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE SET NULL;

--
-- Limitadores para a tabela `matches`
--
ALTER TABLE `matches`
  ADD CONSTRAINT `matches_cancelled_by_user_id_foreign` FOREIGN KEY (`cancelled_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `matches_created_by_user_id_foreign` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `matches_field_id_foreign` FOREIGN KEY (`field_id`) REFERENCES `fields` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `matches_invited_team_id_foreign` FOREIGN KEY (`invited_team_id`) REFERENCES `teams` (`id`),
  ADD CONSTRAINT `matches_inviting_team_id_foreign` FOREIGN KEY (`inviting_team_id`) REFERENCES `teams` (`id`);

--
-- Limitadores para a tabela `match_attendances`
--
ALTER TABLE `match_attendances`
  ADD CONSTRAINT `match_attendances_match_id_foreign` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_attendances_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_attendances_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `match_goals`
--
ALTER TABLE `match_goals`
  ADD CONSTRAINT `match_goals_match_id_foreign` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_goals_player_user_id_foreign` FOREIGN KEY (`player_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_goals_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `match_open_participants`
--
ALTER TABLE `match_open_participants`
  ADD CONSTRAINT `match_open_participants_match_id_foreign` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_open_participants_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `match_results`
--
ALTER TABLE `match_results`
  ADD CONSTRAINT `match_results_confirmed_by_user_id_foreign` FOREIGN KEY (`confirmed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `match_results_contested_by_user_id_foreign` FOREIGN KEY (`contested_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `match_results_match_id_foreign` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_results_submitted_by_team_id_foreign` FOREIGN KEY (`submitted_by_team_id`) REFERENCES `teams` (`id`),
  ADD CONSTRAINT `match_results_submitted_by_user_id_foreign` FOREIGN KEY (`submitted_by_user_id`) REFERENCES `users` (`id`);

--
-- Limitadores para a tabela `match_status_logs`
--
ALTER TABLE `match_status_logs`
  ADD CONSTRAINT `match_status_logs_actor_user_id_foreign` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `match_status_logs_match_id_foreign` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `match_team_ratings`
--
ALTER TABLE `match_team_ratings`
  ADD CONSTRAINT `match_team_ratings_match_id_foreign` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_team_ratings_rated_team_id_foreign` FOREIGN KEY (`rated_team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_team_ratings_rater_team_id_foreign` FOREIGN KEY (`rater_team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `match_team_ratings_rater_user_id_foreign` FOREIGN KEY (`rater_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `municipalities`
--
ALTER TABLE `municipalities`
  ADD CONSTRAINT `municipalities_province_id_foreign` FOREIGN KEY (`province_id`) REFERENCES `provinces` (`id`);

--
-- Limitadores para a tabela `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `player_profiles`
--
ALTER TABLE `player_profiles`
  ADD CONSTRAINT `player_profiles_municipality_id_foreign` FOREIGN KEY (`municipality_id`) REFERENCES `municipalities` (`id`),
  ADD CONSTRAINT `player_profiles_province_id_foreign` FOREIGN KEY (`province_id`) REFERENCES `provinces` (`id`),
  ADD CONSTRAINT `player_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `teams`
--
ALTER TABLE `teams`
  ADD CONSTRAINT `teams_created_by_user_id_foreign` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `teams_favorite_field_id_foreign` FOREIGN KEY (`favorite_field_id`) REFERENCES `fields` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `teams_municipality_id_foreign` FOREIGN KEY (`municipality_id`) REFERENCES `municipalities` (`id`),
  ADD CONSTRAINT `teams_province_id_foreign` FOREIGN KEY (`province_id`) REFERENCES `provinces` (`id`);

--
-- Limitadores para a tabela `team_memberships`
--
ALTER TABLE `team_memberships`
  ADD CONSTRAINT `team_memberships_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `team_memberships_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `team_membership_requests`
--
ALTER TABLE `team_membership_requests`
  ADD CONSTRAINT `team_membership_requests_initiated_by_user_id_foreign` FOREIGN KEY (`initiated_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `team_membership_requests_player_user_id_foreign` FOREIGN KEY (`player_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `team_membership_requests_responded_by_user_id_foreign` FOREIGN KEY (`responded_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `team_membership_requests_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE;

--
-- Limitadores para a tabela `team_reports`
--
ALTER TABLE `team_reports`
  ADD CONSTRAINT `team_reports_reporter_user_id_foreign` FOREIGN KEY (`reporter_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `team_reports_reviewed_by_user_id_foreign` FOREIGN KEY (`reviewed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `team_reports_team_id_foreign` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
