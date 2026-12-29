-- ============================================================================
-- PERP Modernized Database Schema (MySQL 8.0+ / MariaDB 10.6+)
-- Converted from legacy MyISAM / latin1 dump:
--   * All 78 legacy tables upgraded to InnoDB + utf8mb4_unicode_ci
--   * Added missing `ip_intel` table referenced by ASSmod & sv_player.lua
--   * Fixed `perp_organization.owner` (INT -> VARCHAR(64) for SteamIDs)
--   * Fixed `perp_fuel.uid` (INT -> BIGINT UNSIGNED for 32-bit UniqueID CRC)
--   * Fixed `server_bans_logs.committed_by` column typo
--   * Removed deprecated MySQL 8.0 ZEROFILL and integer display widths
--   * Added proper PRIMARY KEY & secondary indexes on core PERP tables
--   * Preserved 100% of original tables and columns, plus the game seed data
--   * Removed all rows from the old forum (smf_*) tables: they held real users'
--     personal data. The table structures are kept because PERP still uses them
-- ============================================================================
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- phpMyAdmin SQL Dump
-- version 4.4.15.1
-- http://www.phpmyadmin.net
--
-- Host: localhost
-- Generation Time: Dec 13, 2015 at 05:10 AM
-- Server version: 5.7.9-log
-- PHP Version: 5.3.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `gmod_perp`
--

-- --------------------------------------------------------

--
-- Table structure for table `customize_car`
--

CREATE TABLE IF NOT EXISTS `customize_car` (
  `steamid` VARCHAR(64) NOT NULL,
  `carid` VARCHAR(32) NOT NULL,
  `red` text,
  `green` text,
  `blue` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `perp_bname`
--

CREATE TABLE IF NOT EXISTS `perp_bname` (
  `id` INT NOT NULL,
  `name` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `perp_bname`
--

INSERT INTO `perp_bname` (`id`, `name`) VALUES
(2, 'Fuck You'),
(1, 'John Doe');

-- --------------------------------------------------------

--
-- Table structure for table `perp_fuel`
--

CREATE TABLE IF NOT EXISTS `perp_fuel` (
  `uid` BIGINT UNSIGNED NOT NULL,
  `1` INT NOT NULL DEFAULT '10000',
  `2` INT NOT NULL DEFAULT '10000',
  `3` INT NOT NULL DEFAULT '10000',
  `4` INT NOT NULL DEFAULT '10000',
  `5` INT NOT NULL DEFAULT '10000',
  `6` INT NOT NULL DEFAULT '10000',
  `7` INT NOT NULL DEFAULT '10000',
  `8` INT NOT NULL DEFAULT '10000',
  `9` INT NOT NULL DEFAULT '10000',
  `10` INT NOT NULL DEFAULT '10000',
  `11` INT NOT NULL DEFAULT '10000',
  `12` INT NOT NULL DEFAULT '10000',
  `13` INT NOT NULL DEFAULT '10000',
  `14` INT NOT NULL DEFAULT '10000',
  `15` INT NOT NULL DEFAULT '10000',
  `16` INT NOT NULL DEFAULT '10000',
  `17` INT NOT NULL DEFAULT '10000',
  `18` INT NOT NULL DEFAULT '10000',
  `19` INT NOT NULL DEFAULT '10000',
  `20` INT NOT NULL DEFAULT '10000',
  `21` INT NOT NULL DEFAULT '10000',
  `22` INT NOT NULL DEFAULT '10000',
  `23` INT NOT NULL DEFAULT '10000',
  `24` INT NOT NULL DEFAULT '10000',
  `25` INT NOT NULL DEFAULT '10000',
  `26` INT NOT NULL DEFAULT '10000',
  `27` INT NOT NULL DEFAULT '10000',
  `28` INT NOT NULL DEFAULT '10000',
  `29` INT NOT NULL DEFAULT '10000',
  `30` INT NOT NULL DEFAULT '10000',
  `31` INT NOT NULL DEFAULT '10000',
  `32` INT NOT NULL DEFAULT '10000',
  `33` INT NOT NULL DEFAULT '10000',
  `34` INT NOT NULL DEFAULT '10000',
  `35` INT NOT NULL DEFAULT '10000',
  `36` INT NOT NULL DEFAULT '10000',
  `37` INT NOT NULL DEFAULT '10000',
  `38` INT NOT NULL DEFAULT '10000',
  `39` INT NOT NULL DEFAULT '10000',
  `40` INT NOT NULL DEFAULT '10000',
  `41` INT NOT NULL DEFAULT '10000',
  `42` INT NOT NULL DEFAULT '10000',
  `43` INT NOT NULL DEFAULT '10000',
  `44` INT NOT NULL DEFAULT '10000',
  `45` INT NOT NULL DEFAULT '10000',
  `46` INT NOT NULL DEFAULT '10000',
  `47` INT NOT NULL DEFAULT '10000',
  `48` INT NOT NULL DEFAULT '10000',
  `49` INT NOT NULL DEFAULT '10000',
  `50` INT NOT NULL DEFAULT '10000',
  `51` INT NOT NULL DEFAULT '10000',
  `52` INT NOT NULL DEFAULT '10000',
  `53` INT NOT NULL DEFAULT '10000',
  `54` INT NOT NULL DEFAULT '10000',
  `55` INT NOT NULL DEFAULT '10000'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `perp_fuel`
--

INSERT INTO `perp_fuel` (`uid`, `1`, `2`, `3`, `4`, `5`, `6`, `7`, `8`, `9`, `10`, `11`, `12`, `13`, `14`, `15`, `16`, `17`, `18`, `19`, `20`, `21`, `22`, `23`, `24`, `25`, `26`, `27`, `28`, `29`, `30`, `31`, `32`, `33`, `34`, `35`, `36`, `37`, `38`, `39`, `40`, `41`, `42`, `43`, `44`, `45`, `46`, `47`, `48`, `49`, `50`, `51`, `52`, `53`, `54`, `55`) VALUES
(1464280204, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000);

-- --------------------------------------------------------

--
-- Table structure for table `perp_organization`
--

CREATE TABLE IF NOT EXISTS `perp_organization` (
  `id` INT NOT NULL,
  `name` text NOT NULL,
  `motd` text NOT NULL,
  `owner` VARCHAR(64) NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `perp_organization`
--

INSERT INTO `perp_organization` (`id`, `name`, `motd`, `owner`) VALUES
(38, 'Grey City Warriors', 'Grow weed, make meth & sell guns', 8356),
(36, 'AN-Gaming Staff', 'No Current MOTD', 8319),
(37, 'tgst', 'http://tgszacman37.webs.com', 8354);

-- --------------------------------------------------------

--
-- Table structure for table `perp_spawn_locations`
--

CREATE TABLE IF NOT EXISTS `perp_spawn_locations` (
  `steamid` text NOT NULL,
  `vector` text NOT NULL,
  `angle` text NOT NULL,
  `deathtime` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `perp_spawn_locations`
--

INSERT INTO `perp_spawn_locations` (`steamid`, `vector`, `angle`, `deathtime`) VALUES
('STEAM_0:1:12383152', '-4424.017578 -709.358398 64.031250', '0.000 -88.616 0.000', 0),
('STEAM_0:0:59924134', '-6305.042969 -7913.229980 72.163750', '0.000 0.000 0.000', 0),
('STEAM_0:1:82407778', '-7543.169922 -6511.993164 72.031250', '0.000 -76.193 0.000', 0),
('STEAM_0:1:25884344', '-6305.042969 -7913.229980 72.163750', '0.000 0.000 0.000', 0);

-- --------------------------------------------------------

--
-- Table structure for table `perp_system`
--

CREATE TABLE IF NOT EXISTS `perp_system` (
  `key` text NOT NULL,
  `value` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `perp_system`
--

INSERT INTO `perp_system` (`key`, `value`) VALUES
('date_year_1', '1'),
('date_month_1', '2'),
('date_day_1', '38'),
('online_1', '1450011796'),
('players_1', '0');

-- --------------------------------------------------------

--
-- Table structure for table `perp_users`
--

CREATE TABLE IF NOT EXISTS `perp_users` (
  `uid` BIGINT UNSIGNED NOT NULL,
  `id` VARCHAR(64) NOT NULL,
  `steamid` VARCHAR(64) NOT NULL,
  `blacklists` text NOT NULL,
  `rp_name_first` text NOT NULL,
  `rp_name_last` text NOT NULL,
  `time_played` BIGINT NOT NULL,
  `cash` BIGINT NOT NULL,
  `model` text NOT NULL,
  `items` text NOT NULL,
  `storage` text NOT NULL,
  `skills` text NOT NULL,
  `genes` text NOT NULL,
  `formulas` text NOT NULL,
  `organization` INT NOT NULL DEFAULT '0',
  `bank` BIGINT NOT NULL,
  `vehicles` text NOT NULL,
  `ringtones` text NOT NULL,
  `ammo_pistol` INT UNSIGNED NOT NULL DEFAULT '0',
  `ammo_rifle` INT UNSIGNED NOT NULL DEFAULT '0',
  `ammo_shotgun` INT UNSIGNED NOT NULL DEFAULT '0',
  `ringtone` INT NOT NULL DEFAULT '1',
  `last_played` text NOT NULL,
  `fuelleft` INT NOT NULL DEFAULT '10000',
  `lastcar` text,
  `ticket` INT DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `perp_users`
--

INSERT INTO `perp_users` (`uid`, `id`, `steamid`, `blacklists`, `rp_name_first`, `rp_name_last`, `time_played`, `cash`, `model`, `items`, `storage`, `skills`, `genes`, `formulas`, `organization`, `bank`, `vehicles`, `ringtones`, `ammo_pistol`, `ammo_rifle`, `ammo_shotgun`, `ringtone`, `last_played`, `fuelleft`, `lastcar`, `ticket`) VALUES
(1464280204, 'STEAM_0:1:12383152', 'STEAM_0:1:12383152', '', 'James', 'Bond', 813, 0, '1_1_1', '', '', '6;0;0;0;0;0;0;0;0;0;0;0;0;', '0;0;0;0;0;0;0;', '', 0, 863, '', '', 00000000000, 00000000000, 00000000000, 1, '1449984740', 10000, '', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `serverguard_analytics`
--

CREATE TABLE IF NOT EXISTS `serverguard_analytics` (
  `id` INT NOT NULL,
  `date` varchar(10) NOT NULL,
  `data` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `serverguard_analytics`
--

INSERT INTO `serverguard_analytics` (`id`, `date`, `data`) VALUES
(1, '6-12-2015', '{"1":14,"2":{"1":"STEAM_0:1:12383152","2":"STEAM_0:1:80763226"}}'),
(2, '7-12-2015', '{"1":13,"2":{"1":"STEAM_0:1:12383152","2":"STEAM_0:0:132124148","3":"STEAM_0:1:25884344"}}'),
(3, '8-12-2015', '{"1":13,"2":{"1":"STEAM_0:0:66155889","2":"STEAM_0:1:12383152","3":"STEAM_0:1:25884344","4":"STEAM_0:0:132124148"}}'),
(4, '9-12-2015', '{"1":36,"2":{"1":"STEAM_0:1:12383152","2":"STEAM_0:0:59924134","3":"STEAM_0:1:82407778"}}'),
(5, '10-12-2015', '{"1":58,"2":{"1":"STEAM_0:1:12383152","2":"STEAM_0:1:25884344"}}'),
(6, '11-12-2015', '{"1":9,"2":{"1":"STEAM_0:1:12383152"}}'),
(7, '12-12-2015', '{"1":14,"2":{"1":"STEAM_0:1:12383152"}}');

-- --------------------------------------------------------

--
-- Table structure for table `serverguard_bans`
--

CREATE TABLE IF NOT EXISTS `serverguard_bans` (
  `id` INT NOT NULL,
  `steam_id` varchar(25) NOT NULL,
  `community_id` text NOT NULL,
  `player` varchar(255) NOT NULL,
  `reason` text NOT NULL,
  `start_time` INT NOT NULL,
  `end_time` INT NOT NULL,
  `admin` varchar(255) NOT NULL,
  `ip_address` varchar(15) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `serverguard_ranks`
--

CREATE TABLE IF NOT EXISTS `serverguard_ranks` (
  `id` INT NOT NULL,
  `unique_id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `color` varchar(40) NOT NULL,
  `immunity` INT NOT NULL,
  `texture` varchar(255) NOT NULL,
  `data` text
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `serverguard_ranks`
--

INSERT INTO `serverguard_ranks` (`id`, `unique_id`, `name`, `color`, `immunity`, `texture`, `data`) VALUES
(1, 'user', 'Guest', '{"r":100,"b":245,"a":255,"g":150}', 0, 'icon16/user.png', '{"Restrictions":{"Vehicles":2,"Hoverballs":6,"Emitters":3,"Props":128,"Wheels":10,"Sents":4,"Dynamite":3,"Effects":10,"Ragdolls":1,"Lamps":2,"Thrusters":10,"Buttons":6,"Lights":2,"Balloons":4,"Tools":[],"Npcs":1}}'),
(2, 'founder', 'Founder', '{"r":240,"b":0,"a":255,"g":0}', 99, 'icon16/award_star_gold_1.png', '[]'),
(3, 'superadmin', 'Super Administrator', '{"r":0,"b":0,"a":255,"g":150}', 25, 'icon16/award_star_silver_1.png', '{"Permissions":{"Sandbox settings":true,"Manage Prop-Protection":true,"Manage Ranks":false,"Bypass Prop Deletion":true,"Manage Players":true,"Extinguish":true,"Invisible":true,"Slay":true,"NPC Target":true,"Ban":true,"Manage Plugins":false,"Respond to Help Requests":true,"Noclip":true,"Set Armor":true,"Strip Weapons":true,"Bypass Prop-Protection":true,"Rcon":false,"Map Restart":true,"Clear Decals":true,"Send":true,"Give Ammo":true,"Manage Prop Blacklist":true,"Ragdoll":true,"Goto":true,"Manage MOTD":true,"Quick Menu":true,"Kick":true,"Freeze Props":true,"Spectate":true,"Screencap":true,"Ignite":true,"Manage Advertisements":true,"Permaban":true,"Return":true,"Admin":true,"Physgun Player":true,"Manage Reports":true,"Server Logs":true,"Bypass Prop Blacklist":true,"Freeze":true,"Announce":true,"Map":true,"Superadmin":true,"Manage Restrictions":false,"God mode":true,"Play Song":true,"Analytics":true,"Unban":true,"Give Weapon":true,"Mute":true,"Slap":true,"Respawn":true,"Set Health":true,"Bring":true},"Restrictions":{"Vehicles":8,"Hoverballs":20,"Emitters":12,"Props":512,"Wheels":50,"Sents":12,"Dynamite":12,"Effects":50,"Ragdolls":6,"Lamps":12,"Thrusters":50,"Buttons":30,"Lights":12,"Balloons":12,"Tools":[],"Npcs":4}}'),
(4, 'admin', 'Administrator', '{"r":117,"b":211,"a":255,"g":0}', 20, 'icon16/award_star_bronze_1.png', '{"Permissions":{"Sandbox settings":false,"Manage Prop-Protection":false,"Manage Ranks":false,"Bypass Prop Deletion":true,"Manage Players":true,"Extinguish":true,"Invisible":true,"Slay":true,"NPC Target":true,"Ban":true,"Manage Plugins":false,"Respond to Help Requests":true,"Noclip":true,"Set Armor":true,"Strip Weapons":true,"Map Restart":true,"Clear Decals":true,"Send":true,"Give Ammo":true,"Bypass Prop-Protection":true,"Ragdoll":true,"Goto":true,"Rcon":false,"Quick Menu":true,"Kick":true,"Manage MOTD":false,"Spectate":true,"Screencap":false,"Ignite":true,"Freeze Props":false,"Manage Advertisements":false,"Return":true,"Superadmin":false,"Physgun Player":true,"Manage Reports":true,"Server Logs":true,"Permaban":false,"Freeze":true,"Announce":true,"Map":true,"Admin":true,"Manage Restrictions":false,"God mode":true,"Play Song":false,"Analytics":false,"Unban":true,"Give Weapon":true,"Mute":true,"Slap":true,"Respawn":true,"Set Health":true,"Bring":true},"Restrictions":{"Vehicles":4,"Hoverballs":10,"Emitters":6,"Props":256,"Wheels":25,"Sents":8,"Dynamite":6,"Effects":25,"Ragdolls":4,"Lamps":6,"Thrusters":25,"Buttons":15,"Lights":6,"Balloons":6,"Tools":[],"Npcs":2}}');

-- --------------------------------------------------------

--
-- Table structure for table `serverguard_reports`
--

CREATE TABLE IF NOT EXISTS `serverguard_reports` (
  `id` INT NOT NULL,
  `name` varchar(255) NOT NULL,
  `steamID` varchar(255) NOT NULL DEFAULT 'Unknown',
  `text` text NOT NULL,
  `time` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `serverguard_users`
--

CREATE TABLE IF NOT EXISTS `serverguard_users` (
  `id` INT NOT NULL,
  `steam_id` varchar(25) NOT NULL,
  `rank` varchar(255) NOT NULL DEFAULT '',
  `name` varchar(255) NOT NULL,
  `last_played` INT NOT NULL,
  `data` text
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `serverguard_users`
--

INSERT INTO `serverguard_users` (`id`, `steam_id`, `rank`, `name`, `last_played`, `data`) VALUES
(1, 'STEAM_0:1:12383152', 'founder', '|CTS| SkyWalker - Need LUA Code', 1449983877, NULL),
(2, 'STEAM_0:1:80763226', 'user', '|CTS| Dreems_', 1449431183, NULL),
(3, 'STEAM_0:0:132124148', 'user', '|CTS| Pitch Black', 1449625067, NULL),
(4, 'STEAM_0:1:25884344', 'user', 'Luffy', 1449739398, NULL),
(5, 'STEAM_0:0:66155889', 'user', 'SighGun | Grid-Servers.net', 1449557875, NULL),
(6, 'STEAM_0:0:59924134', 'user', '|CTS| pixelpony', 1449709292, NULL),
(7, 'STEAM_0:1:82407778', 'user', '|CTS| LaserOfFartâ„¢ Kitties', 1449719008, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `server_bans`
--

CREATE TABLE IF NOT EXISTS `server_bans` (
  `steamid` VARCHAR(64) NOT NULL,
  `unban_time` text NOT NULL,
  `unban_time_fixed` text NOT NULL,
  `banner_name` text NOT NULL,
  `reason` text NOT NULL,
  `banned_name` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `server_bans_logs`
--

CREATE TABLE IF NOT EXISTS `server_bans_logs` (
  `steamid` text NOT NULL,
  `type` text NOT NULL,
  `committed_by` text NOT NULL,
  `reason` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `server_bans_points`
--

CREATE TABLE IF NOT EXISTS `server_bans_points` (
  `steamid` text NOT NULL,
  `time` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_albums`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_albums` (
  `id_album` INT NOT NULL,
  `album_of` INT NOT NULL DEFAULT '0',
  `featured` TINYINT NOT NULL DEFAULT '0',
  `name` varchar(255) NOT NULL DEFAULT '',
  `description` text NOT NULL,
  `master` INT NOT NULL DEFAULT '0',
  `icon` INT NOT NULL DEFAULT '0',
  `bigicon` INT NOT NULL DEFAULT '0',
  `passwd` varchar(64) NOT NULL DEFAULT '',
  `directory` text NOT NULL,
  `parent` INT NOT NULL DEFAULT '0',
  `access` varchar(255) NOT NULL DEFAULT '',
  `access_write` varchar(255) NOT NULL DEFAULT '',
  `approved` TINYINT NOT NULL DEFAULT '0',
  `a_order` INT NOT NULL DEFAULT '0',
  `child_level` INT NOT NULL DEFAULT '0',
  `id_last_media` INT NOT NULL DEFAULT '0',
  `num_items` INT NOT NULL DEFAULT '0',
  `options` text NOT NULL,
  `id_perm_profile` INT NOT NULL DEFAULT '0',
  `id_quota_profile` INT NOT NULL DEFAULT '0',
  `hidden` TINYINT NOT NULL DEFAULT '0',
  `allowed_members` varchar(255) NOT NULL DEFAULT '',
  `allowed_write` varchar(255) NOT NULL DEFAULT '',
  `denied_members` varchar(255) NOT NULL DEFAULT '',
  `denied_write` varchar(255) NOT NULL DEFAULT '',
  `id_topic` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_comments`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_comments` (
  `id_comment` INT NOT NULL,
  `id_member` INT NOT NULL DEFAULT '0',
  `id_media` INT NOT NULL DEFAULT '0',
  `id_album` INT NOT NULL DEFAULT '0',
  `message` text NOT NULL,
  `posted_on` INT NOT NULL DEFAULT '0',
  `last_edited` INT NOT NULL DEFAULT '0',
  `last_edited_by` INT NOT NULL DEFAULT '0',
  `last_edited_name` varchar(25) NOT NULL DEFAULT '',
  `approved` TINYINT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_fields`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_fields` (
  `id_field` INT NOT NULL,
  `name` varchar(100) NOT NULL DEFAULT '',
  `type` varchar(20) NOT NULL DEFAULT 'text',
  `options` text NOT NULL,
  `required` TINYINT NOT NULL DEFAULT '0',
  `searchable` TINYINT NOT NULL DEFAULT '0',
  `description` text NOT NULL,
  `bbc` TINYINT NOT NULL DEFAULT '0',
  `albums` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_field_data`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_field_data` (
  `id_field` INT NOT NULL DEFAULT '0',
  `id_media` INT NOT NULL DEFAULT '0',
  `value` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_files`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_files` (
  `id_file` INT NOT NULL,
  `filesize` INT NOT NULL DEFAULT '0',
  `filename` text NOT NULL,
  `width` INT NOT NULL DEFAULT '1',
  `height` INT NOT NULL DEFAULT '1',
  `directory` text NOT NULL,
  `id_album` INT NOT NULL DEFAULT '0',
  `exif` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_log_media`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_log_media` (
  `id_media` INT NOT NULL DEFAULT '0',
  `id_member` INT NOT NULL DEFAULT '0',
  `time` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_log_ratings`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_log_ratings` (
  `id_media` INT NOT NULL DEFAULT '0',
  `id_member` INT NOT NULL DEFAULT '0',
  `rating` TINYINT NOT NULL DEFAULT '0',
  `time` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_media`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_media` (
  `id_media` INT NOT NULL,
  `id_member` INT NOT NULL,
  `member_name` varchar(25) NOT NULL DEFAULT '',
  `last_edited` INT NOT NULL DEFAULT '0',
  `last_edited_by` INT NOT NULL DEFAULT '0',
  `last_edited_name` text NOT NULL,
  `id_file` INT NOT NULL DEFAULT '0',
  `id_thumb` INT NOT NULL DEFAULT '0',
  `id_preview` INT NOT NULL DEFAULT '0',
  `type` varchar(10) NOT NULL DEFAULT 'image',
  `album_id` INT NOT NULL DEFAULT '0',
  `rating` INT NOT NULL DEFAULT '0',
  `voters` MEDIUMINT NOT NULL DEFAULT '0',
  `weighted` float NOT NULL DEFAULT '0',
  `title` varchar(255) NOT NULL DEFAULT '',
  `description` text NOT NULL,
  `approved` TINYINT NOT NULL DEFAULT '0',
  `time_added` INT NOT NULL DEFAULT '0',
  `views` INT NOT NULL DEFAULT '0',
  `downloads` INT NOT NULL DEFAULT '0',
  `last_viewed` INT NOT NULL DEFAULT '0',
  `keywords` text NOT NULL,
  `embed_url` text NOT NULL,
  `id_last_comment` INT NOT NULL DEFAULT '0',
  `log_last_access_time` INT NOT NULL DEFAULT '0',
  `num_comments` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_perms`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_perms` (
  `id_group` INT NOT NULL DEFAULT '0',
  `id_profile` INT NOT NULL DEFAULT '0',
  `permission` varchar(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_quotas`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_quotas` (
  `id_profile` INT NOT NULL DEFAULT '0',
  `id_group` INT NOT NULL DEFAULT '0',
  `type` varchar(10) NOT NULL DEFAULT '',
  `quota` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_settings`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_settings` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `value` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_aeva_variables`
--

CREATE TABLE IF NOT EXISTS `smf_aeva_variables` (
  `id` INT NOT NULL,
  `type` varchar(15) NOT NULL DEFAULT '',
  `val1` text NOT NULL,
  `val2` text NOT NULL,
  `val3` text NOT NULL,
  `val4` text NOT NULL,
  `val5` text NOT NULL,
  `val6` text NOT NULL,
  `val7` text NOT NULL,
  `val8` text NOT NULL,
  `val9` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_attachments`
--

CREATE TABLE IF NOT EXISTS `smf_attachments` (
  `ID_ATTACH` INT unsigned NOT NULL,
  `ID_THUMB` INT unsigned NOT NULL DEFAULT '0',
  `ID_MSG` INT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `attachmentType` TINYINT unsigned NOT NULL DEFAULT '0',
  `filename` tinytext NOT NULL,
  `size` INT unsigned NOT NULL DEFAULT '0',
  `downloads` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `width` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `height` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `file_hash` varchar(40) NOT NULL DEFAULT ''
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_ban_groups`
--

CREATE TABLE IF NOT EXISTS `smf_ban_groups` (
  `ID_BAN_GROUP` MEDIUMINT unsigned NOT NULL,
  `name` varchar(20) NOT NULL DEFAULT '',
  `ban_time` INT unsigned NOT NULL DEFAULT '0',
  `expire_time` INT unsigned DEFAULT NULL,
  `cannot_access` TINYINT unsigned NOT NULL DEFAULT '0',
  `cannot_register` TINYINT unsigned NOT NULL DEFAULT '0',
  `cannot_post` TINYINT unsigned NOT NULL DEFAULT '0',
  `cannot_login` TINYINT unsigned NOT NULL DEFAULT '0',
  `reason` tinytext NOT NULL,
  `notes` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_ban_items`
--

CREATE TABLE IF NOT EXISTS `smf_ban_items` (
  `ID_BAN` MEDIUMINT unsigned NOT NULL,
  `ID_BAN_GROUP` SMALLINT unsigned NOT NULL DEFAULT '0',
  `ip_low1` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_high1` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_low2` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_high2` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_low3` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_high3` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_low4` TINYINT unsigned NOT NULL DEFAULT '0',
  `ip_high4` TINYINT unsigned NOT NULL DEFAULT '0',
  `hostname` tinytext NOT NULL,
  `email_address` tinytext NOT NULL,
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `hits` MEDIUMINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_boards`
--

CREATE TABLE IF NOT EXISTS `smf_boards` (
  `ID_BOARD` SMALLINT unsigned NOT NULL,
  `ID_CAT` TINYINT unsigned NOT NULL DEFAULT '0',
  `childLevel` TINYINT unsigned NOT NULL DEFAULT '0',
  `ID_PARENT` SMALLINT unsigned NOT NULL DEFAULT '0',
  `boardOrder` SMALLINT NOT NULL DEFAULT '0',
  `ID_LAST_MSG` INT unsigned NOT NULL DEFAULT '0',
  `ID_MSG_UPDATED` INT unsigned NOT NULL DEFAULT '0',
  `memberGroups` varchar(255) NOT NULL DEFAULT '-1,0',
  `name` tinytext NOT NULL,
  `description` text NOT NULL,
  `numTopics` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `numPosts` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `countPosts` TINYINT NOT NULL DEFAULT '0',
  `ID_THEME` TINYINT unsigned NOT NULL DEFAULT '0',
  `permission_mode` TINYINT unsigned NOT NULL DEFAULT '0',
  `override_theme` TINYINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_board_permissions`
--

CREATE TABLE IF NOT EXISTS `smf_board_permissions` (
  `ID_GROUP` SMALLINT NOT NULL DEFAULT '0',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `permission` varchar(30) NOT NULL DEFAULT '',
  `addDeny` TINYINT NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_calendar`
--

CREATE TABLE IF NOT EXISTS `smf_calendar` (
  `ID_EVENT` SMALLINT unsigned NOT NULL,
  `startDate` date NOT NULL DEFAULT '0001-01-01',
  `endDate` date NOT NULL DEFAULT '0001-01-01',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `title` varchar(48) NOT NULL DEFAULT '',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_calendar_holidays`
--

CREATE TABLE IF NOT EXISTS `smf_calendar_holidays` (
  `ID_HOLIDAY` SMALLINT unsigned NOT NULL,
  `eventDate` date NOT NULL DEFAULT '0001-01-01',
  `title` varchar(30) NOT NULL DEFAULT ''
) ENGINE=InnoDB AUTO_INCREMENT=168 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_categories`
--

CREATE TABLE IF NOT EXISTS `smf_categories` (
  `ID_CAT` TINYINT unsigned NOT NULL,
  `catOrder` TINYINT NOT NULL DEFAULT '0',
  `name` tinytext NOT NULL,
  `canCollapse` TINYINT NOT NULL DEFAULT '1'
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_collapsed_categories`
--

CREATE TABLE IF NOT EXISTS `smf_collapsed_categories` (
  `ID_CAT` TINYINT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_actions`
--

CREATE TABLE IF NOT EXISTS `smf_log_actions` (
  `ID_ACTION` INT unsigned NOT NULL,
  `logTime` INT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ip` char(16) NOT NULL DEFAULT '',
  `action` varchar(30) NOT NULL DEFAULT '',
  `extra` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=793 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_activity`
--

CREATE TABLE IF NOT EXISTS `smf_log_activity` (
  `date` date NOT NULL DEFAULT '0001-01-01',
  `hits` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `topics` SMALLINT unsigned NOT NULL DEFAULT '0',
  `posts` SMALLINT unsigned NOT NULL DEFAULT '0',
  `registers` SMALLINT unsigned NOT NULL DEFAULT '0',
  `mostOn` SMALLINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_banned`
--

CREATE TABLE IF NOT EXISTS `smf_log_banned` (
  `ID_BAN_LOG` MEDIUMINT unsigned NOT NULL,
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ip` char(16) NOT NULL DEFAULT '',
  `email` tinytext NOT NULL,
  `logTime` INT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_boards`
--

CREATE TABLE IF NOT EXISTS `smf_log_boards` (
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `ID_MSG` INT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_errors`
--

CREATE TABLE IF NOT EXISTS `smf_log_errors` (
  `ID_ERROR` MEDIUMINT unsigned NOT NULL,
  `logTime` INT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ip` char(16) NOT NULL DEFAULT '',
  `url` text NOT NULL,
  `message` text NOT NULL,
  `session` char(32) NOT NULL DEFAULT ''
) ENGINE=InnoDB AUTO_INCREMENT=1422 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_floodcontrol`
--

CREATE TABLE IF NOT EXISTS `smf_log_floodcontrol` (
  `ip` char(16) NOT NULL DEFAULT '',
  `logTime` INT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_karma`
--

CREATE TABLE IF NOT EXISTS `smf_log_karma` (
  `ID_TARGET` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_EXECUTOR` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `logTime` INT unsigned NOT NULL DEFAULT '0',
  `action` TINYINT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_mark_read`
--

CREATE TABLE IF NOT EXISTS `smf_log_mark_read` (
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `ID_MSG` INT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_notify`
--

CREATE TABLE IF NOT EXISTS `smf_log_notify` (
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `sent` TINYINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_online`
--

CREATE TABLE IF NOT EXISTS `smf_log_online` (
  `session` varchar(32) NOT NULL DEFAULT '',
  `logTime` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ip` INT unsigned NOT NULL DEFAULT '0',
  `url` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_polls`
--

CREATE TABLE IF NOT EXISTS `smf_log_polls` (
  `ID_POLL` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_CHOICE` TINYINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_search_messages`
--

CREATE TABLE IF NOT EXISTS `smf_log_search_messages` (
  `ID_SEARCH` TINYINT unsigned NOT NULL DEFAULT '0',
  `ID_MSG` INT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_search_results`
--

CREATE TABLE IF NOT EXISTS `smf_log_search_results` (
  `ID_SEARCH` TINYINT unsigned NOT NULL DEFAULT '0',
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_MSG` INT unsigned NOT NULL DEFAULT '0',
  `relevance` SMALLINT unsigned NOT NULL DEFAULT '0',
  `num_matches` SMALLINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_search_subjects`
--

CREATE TABLE IF NOT EXISTS `smf_log_search_subjects` (
  `word` varchar(20) NOT NULL DEFAULT '',
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_search_topics`
--

CREATE TABLE IF NOT EXISTS `smf_log_search_topics` (
  `ID_SEARCH` TINYINT unsigned NOT NULL DEFAULT '0',
  `ID_TOPIC` MEDIUMINT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_log_topics`
--

CREATE TABLE IF NOT EXISTS `smf_log_topics` (
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_MSG` INT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_membergroups`
--

CREATE TABLE IF NOT EXISTS `smf_membergroups` (
  `ID_GROUP` SMALLINT unsigned NOT NULL,
  `groupName` varchar(80) NOT NULL DEFAULT '',
  `onlineColor` varchar(20) NOT NULL DEFAULT '',
  `minPosts` MEDIUMINT NOT NULL DEFAULT '-1',
  `maxMessages` SMALLINT unsigned NOT NULL DEFAULT '0',
  `stars` tinytext NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_members`
--

CREATE TABLE IF NOT EXISTS `smf_members` (
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL,
  `memberName` varchar(80) NOT NULL DEFAULT '',
  `dateRegistered` INT unsigned NOT NULL DEFAULT '0',
  `posts` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_GROUP` SMALLINT unsigned NOT NULL DEFAULT '0',
  `lngfile` tinytext NOT NULL,
  `lastLogin` INT unsigned NOT NULL DEFAULT '0',
  `realName` tinytext NOT NULL,
  `instantMessages` SMALLINT NOT NULL DEFAULT '0',
  `unreadMessages` SMALLINT NOT NULL DEFAULT '0',
  `buddy_list` text NOT NULL,
  `pm_ignore_list` tinytext NOT NULL,
  `messageLabels` text NOT NULL,
  `passwd` varchar(64) NOT NULL DEFAULT '',
  `emailAddress` tinytext NOT NULL,
  `personalText` tinytext NOT NULL,
  `gender` TINYINT unsigned NOT NULL DEFAULT '0',
  `birthdate` date NOT NULL DEFAULT '0001-01-01',
  `websiteTitle` tinytext NOT NULL,
  `websiteUrl` tinytext NOT NULL,
  `location` tinytext NOT NULL,
  `ICQ` tinytext NOT NULL,
  `AIM` varchar(16) NOT NULL DEFAULT '',
  `YIM` varchar(32) NOT NULL DEFAULT '',
  `MSN` tinytext NOT NULL,
  `hideEmail` TINYINT NOT NULL DEFAULT '0',
  `showOnline` TINYINT NOT NULL DEFAULT '1',
  `timeFormat` varchar(80) NOT NULL DEFAULT '',
  `signature` text NOT NULL,
  `timeOffset` float NOT NULL DEFAULT '0',
  `avatar` tinytext NOT NULL,
  `pm_email_notify` TINYINT NOT NULL DEFAULT '0',
  `karmaBad` SMALLINT unsigned NOT NULL DEFAULT '0',
  `karmaGood` SMALLINT unsigned NOT NULL DEFAULT '0',
  `usertitle` tinytext NOT NULL,
  `notifyAnnouncements` TINYINT NOT NULL DEFAULT '1',
  `notifyOnce` TINYINT NOT NULL DEFAULT '1',
  `notifySendBody` TINYINT NOT NULL DEFAULT '0',
  `notifyTypes` TINYINT NOT NULL DEFAULT '2',
  `memberIP` tinytext NOT NULL,
  `memberIP2` tinytext NOT NULL,
  `secretQuestion` tinytext NOT NULL,
  `secretAnswer` varchar(64) NOT NULL DEFAULT '',
  `ID_THEME` TINYINT unsigned NOT NULL DEFAULT '0',
  `is_activated` TINYINT unsigned NOT NULL DEFAULT '1',
  `validation_code` varchar(10) NOT NULL DEFAULT '',
  `ID_MSG_LAST_VISIT` INT unsigned NOT NULL DEFAULT '0',
  `additionalGroups` tinytext NOT NULL,
  `smileySet` varchar(48) NOT NULL DEFAULT '',
  `ID_POST_GROUP` SMALLINT unsigned NOT NULL DEFAULT '0',
  `totalTimeLoggedIn` INT unsigned NOT NULL DEFAULT '0',
  `passwordSalt` varchar(5) NOT NULL DEFAULT '',
  `steamid` text NOT NULL,
  `bans_num` INT UNSIGNED NOT NULL DEFAULT '0000000000',
  `bans_cur` INT UNSIGNED NOT NULL DEFAULT '0000000001',
  `bans_banner` INT UNSIGNED NOT NULL DEFAULT '0000000000',
  `bans_reason` text NOT NULL,
  `aeva_items` INT NOT NULL DEFAULT '0',
  `aeva_comments` INT NOT NULL DEFAULT '0',
  `aeva_unseen` INT NOT NULL DEFAULT '-1',
  `aeva` varchar(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_members_change_pw`
--

CREATE TABLE IF NOT EXISTS `smf_members_change_pw` (
  `newpw` text NOT NULL,
  `steamid` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_members_pending`
--

CREATE TABLE IF NOT EXISTS `smf_members_pending` (
  `username` text NOT NULL,
  `nick` text NOT NULL,
  `steamid` text NOT NULL,
  `password` text NOT NULL,
  `setrank` text NOT NULL,
  `ipaddress` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_messages`
--

CREATE TABLE IF NOT EXISTS `smf_messages` (
  `ID_MSG` INT unsigned NOT NULL,
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `posterTime` INT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_MSG_MODIFIED` INT unsigned NOT NULL DEFAULT '0',
  `subject` tinytext NOT NULL,
  `posterName` tinytext NOT NULL,
  `posterEmail` tinytext NOT NULL,
  `posterIP` tinytext NOT NULL,
  `smileysEnabled` TINYINT NOT NULL DEFAULT '1',
  `modifiedTime` INT unsigned NOT NULL DEFAULT '0',
  `modifiedName` tinytext NOT NULL,
  `body` text NOT NULL,
  `icon` varchar(16) NOT NULL DEFAULT 'xx'
) ENGINE=InnoDB AUTO_INCREMENT=4637 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_message_icons`
--

CREATE TABLE IF NOT EXISTS `smf_message_icons` (
  `ID_ICON` SMALLINT unsigned NOT NULL,
  `title` varchar(80) NOT NULL DEFAULT '',
  `filename` varchar(80) NOT NULL DEFAULT '',
  `ID_BOARD` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `iconOrder` SMALLINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_moderators`
--

CREATE TABLE IF NOT EXISTS `smf_moderators` (
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_package_servers`
--

CREATE TABLE IF NOT EXISTS `smf_package_servers` (
  `ID_SERVER` SMALLINT unsigned NOT NULL,
  `name` tinytext NOT NULL,
  `url` tinytext NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_permissions`
--

CREATE TABLE IF NOT EXISTS `smf_permissions` (
  `ID_GROUP` SMALLINT NOT NULL DEFAULT '0',
  `permission` varchar(30) NOT NULL DEFAULT '',
  `addDeny` TINYINT NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_personal_messages`
--

CREATE TABLE IF NOT EXISTS `smf_personal_messages` (
  `ID_PM` INT unsigned NOT NULL,
  `ID_MEMBER_FROM` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `deletedBySender` TINYINT unsigned NOT NULL DEFAULT '0',
  `fromName` tinytext NOT NULL,
  `msgtime` INT unsigned NOT NULL DEFAULT '0',
  `subject` tinytext NOT NULL,
  `body` text NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=190 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_pm_recipients`
--

CREATE TABLE IF NOT EXISTS `smf_pm_recipients` (
  `ID_PM` INT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `labels` varchar(60) NOT NULL DEFAULT '-1',
  `bcc` TINYINT unsigned NOT NULL DEFAULT '0',
  `is_read` TINYINT unsigned NOT NULL DEFAULT '0',
  `deleted` TINYINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_polls`
--

CREATE TABLE IF NOT EXISTS `smf_polls` (
  `ID_POLL` MEDIUMINT unsigned NOT NULL,
  `question` tinytext NOT NULL,
  `votingLocked` TINYINT NOT NULL DEFAULT '0',
  `maxVotes` TINYINT unsigned NOT NULL DEFAULT '1',
  `expireTime` INT unsigned NOT NULL DEFAULT '0',
  `hideResults` TINYINT unsigned NOT NULL DEFAULT '0',
  `changeVote` TINYINT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `posterName` tinytext NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_poll_choices`
--

CREATE TABLE IF NOT EXISTS `smf_poll_choices` (
  `ID_POLL` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_CHOICE` TINYINT unsigned NOT NULL DEFAULT '0',
  `label` tinytext NOT NULL,
  `votes` SMALLINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_sessions`
--

CREATE TABLE IF NOT EXISTS `smf_sessions` (
  `session_id` char(32) NOT NULL,
  `last_update` INT unsigned NOT NULL,
  `data` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_settings`
--

CREATE TABLE IF NOT EXISTS `smf_settings` (
  `variable` tinytext NOT NULL,
  `value` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_smileys`
--

CREATE TABLE IF NOT EXISTS `smf_smileys` (
  `ID_SMILEY` SMALLINT unsigned NOT NULL,
  `code` varchar(30) NOT NULL DEFAULT '',
  `filename` varchar(48) NOT NULL DEFAULT '',
  `description` varchar(80) NOT NULL DEFAULT '',
  `smileyRow` TINYINT unsigned NOT NULL DEFAULT '0',
  `smileyOrder` SMALLINT unsigned NOT NULL DEFAULT '0',
  `hidden` TINYINT unsigned NOT NULL DEFAULT '0'
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_themes`
--

CREATE TABLE IF NOT EXISTS `smf_themes` (
  `ID_MEMBER` MEDIUMINT NOT NULL DEFAULT '0',
  `ID_THEME` TINYINT unsigned NOT NULL DEFAULT '1',
  `variable` tinytext NOT NULL,
  `value` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_topics`
--

CREATE TABLE IF NOT EXISTS `smf_topics` (
  `ID_TOPIC` MEDIUMINT unsigned NOT NULL,
  `isSticky` TINYINT NOT NULL DEFAULT '0',
  `ID_BOARD` SMALLINT unsigned NOT NULL DEFAULT '0',
  `ID_FIRST_MSG` INT unsigned NOT NULL DEFAULT '0',
  `ID_LAST_MSG` INT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER_STARTED` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_MEMBER_UPDATED` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `ID_POLL` MEDIUMINT unsigned NOT NULL DEFAULT '0',
  `numReplies` INT unsigned NOT NULL DEFAULT '0',
  `numViews` INT unsigned NOT NULL DEFAULT '0',
  `locked` TINYINT NOT NULL DEFAULT '0'
) ENGINE=InnoDB AUTO_INCREMENT=891 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_articles`
--

CREATE TABLE IF NOT EXISTS `smf_tp_articles` (
  `id` INT NOT NULL,
  `date` INT NOT NULL DEFAULT '0',
  `body` longtext,
  `intro` text,
  `useintro` TINYINT NOT NULL DEFAULT '1',
  `category` SMALLINT NOT NULL DEFAULT '0',
  `frontpage` TINYINT NOT NULL DEFAULT '1',
  `subject` text,
  `authorID` INT NOT NULL DEFAULT '0',
  `author` text,
  `frame` tinytext,
  `approved` TINYINT NOT NULL DEFAULT '1',
  `off` TINYINT NOT NULL DEFAULT '0',
  `options` text,
  `parse` TINYINT NOT NULL DEFAULT '0',
  `comments` TINYINT NOT NULL DEFAULT '0',
  `comments_var` text,
  `views` INT NOT NULL DEFAULT '0',
  `rating` text,
  `voters` text,
  `ID_THEME` SMALLINT NOT NULL DEFAULT '0',
  `shortname` tinytext,
  `sticky` TINYINT NOT NULL DEFAULT '0',
  `fileimport` text,
  `topic` INT NOT NULL DEFAULT '0',
  `locked` TINYINT NOT NULL DEFAULT '0',
  `illustration` text,
  `headers` text,
  `type` tinytext,
  `global_tag` text
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_blocks`
--

CREATE TABLE IF NOT EXISTS `smf_tp_blocks` (
  `id` INT NOT NULL,
  `type` SMALLINT NOT NULL DEFAULT '0',
  `frame` tinytext,
  `title` text,
  `body` text,
  `access` text,
  `bar` TINYINT NOT NULL DEFAULT '0',
  `pos` TINYINT NOT NULL DEFAULT '0',
  `off` TINYINT NOT NULL DEFAULT '0',
  `visible` text,
  `var1` INT DEFAULT NULL,
  `var2` INT DEFAULT NULL,
  `lang` text,
  `access2` text,
  `editgroups` text
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_data`
--

CREATE TABLE IF NOT EXISTS `smf_tp_data` (
  `id` INT NOT NULL,
  `type` TINYINT NOT NULL DEFAULT '0',
  `ID_MEMBER` INT NOT NULL DEFAULT '0',
  `value` SMALLINT NOT NULL DEFAULT '0',
  `item` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_dldata`
--

CREATE TABLE IF NOT EXISTS `smf_tp_dldata` (
  `id` BIGINT NOT NULL,
  `views` BIGINT NOT NULL,
  `downloads` BIGINT NOT NULL,
  `item` INT NOT NULL,
  `week` TINYINT NOT NULL,
  `year` SMALLINT NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_dlmanager`
--

CREATE TABLE IF NOT EXISTS `smf_tp_dlmanager` (
  `id` INT NOT NULL,
  `name` tinytext,
  `description` text,
  `icon` text,
  `category` INT NOT NULL DEFAULT '0',
  `type` tinytext,
  `downloads` INT NOT NULL DEFAULT '0',
  `views` INT NOT NULL DEFAULT '0',
  `file` text,
  `created` INT NOT NULL DEFAULT '0',
  `last_access` INT NOT NULL DEFAULT '0',
  `filesize` INT NOT NULL DEFAULT '0',
  `parent` INT NOT NULL DEFAULT '0',
  `access` text,
  `link` text,
  `authorID` INT NOT NULL DEFAULT '0',
  `screenshot` text,
  `rating` text,
  `voters` text,
  `subitem` INT NOT NULL DEFAULT '0',
  `files` INT NOT NULL DEFAULT '0',
  `global_tag` text
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_modules`
--

CREATE TABLE IF NOT EXISTS `smf_tp_modules` (
  `id` INT NOT NULL,
  `version` tinytext,
  `modulename` tinytext,
  `title` text,
  `subquery` tinytext,
  `autoload_run` tinytext,
  `autoload_admin` tinytext,
  `autorun` tinytext,
  `autorun_admin` tinytext,
  `db` text,
  `permissions` text,
  `active` TINYINT NOT NULL DEFAULT '0',
  `languages` text,
  `blockrender` tinytext,
  `adminhook` tinytext,
  `logo` tinytext,
  `tpversion` tinytext,
  `smfversion` tinytext,
  `description` text,
  `author` tinytext,
  `email` tinytext,
  `website` tinytext,
  `profile` tinytext,
  `frontsection` tinytext,
  `globaltags` tinytext
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_settings`
--

CREATE TABLE IF NOT EXISTS `smf_tp_settings` (
  `id` MEDIUMINT NOT NULL,
  `name` text,
  `value` text
) ENGINE=InnoDB AUTO_INCREMENT=131 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smf_tp_variables`
--

CREATE TABLE IF NOT EXISTS `smf_tp_variables` (
  `id` INT NOT NULL,
  `value1` text,
  `value2` text,
  `value3` text,
  `type` tinytext,
  `value4` text,
  `value5` INT NOT NULL DEFAULT '-2',
  `subtype` tinytext,
  `value7` text,
  `value8` text,
  `subtype2` INT NOT NULL DEFAULT '0'
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `perp_bname`
--
ALTER TABLE `perp_bname`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `perp_fuel`
--
ALTER TABLE `perp_fuel`
  ADD PRIMARY KEY (`uid`);

--
-- Indexes for table `perp_organization`
--
ALTER TABLE `perp_organization`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `perp_system`
--
ALTER TABLE `perp_system`
  ADD PRIMARY KEY (`key`(15));

--
-- Indexes for table `perp_users`
--
ALTER TABLE `perp_users`
  ADD PRIMARY KEY (`uid`,`id`(15),`steamid`(15));

--
-- Indexes for table `serverguard_analytics`
--
ALTER TABLE `serverguard_analytics`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `serverguard_bans`
--
ALTER TABLE `serverguard_bans`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `serverguard_ranks`
--
ALTER TABLE `serverguard_ranks`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `serverguard_reports`
--
ALTER TABLE `serverguard_reports`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `serverguard_users`
--
ALTER TABLE `serverguard_users`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_aeva_albums`
--
ALTER TABLE `smf_aeva_albums`
  ADD PRIMARY KEY (`id_album`),
  ADD KEY `album_of` (`album_of`),
  ADD KEY `id_of` (`id_album`,`album_of`,`featured`);

--
-- Indexes for table `smf_aeva_comments`
--
ALTER TABLE `smf_aeva_comments`
  ADD PRIMARY KEY (`id_comment`);

--
-- Indexes for table `smf_aeva_fields`
--
ALTER TABLE `smf_aeva_fields`
  ADD PRIMARY KEY (`id_field`);

--
-- Indexes for table `smf_aeva_field_data`
--
ALTER TABLE `smf_aeva_field_data`
  ADD PRIMARY KEY (`id_media`,`id_field`);

--
-- Indexes for table `smf_aeva_files`
--
ALTER TABLE `smf_aeva_files`
  ADD PRIMARY KEY (`id_file`);

--
-- Indexes for table `smf_aeva_log_media`
--
ALTER TABLE `smf_aeva_log_media`
  ADD PRIMARY KEY (`id_media`,`id_member`);

--
-- Indexes for table `smf_aeva_log_ratings`
--
ALTER TABLE `smf_aeva_log_ratings`
  ADD PRIMARY KEY (`id_media`,`id_member`);

--
-- Indexes for table `smf_aeva_media`
--
ALTER TABLE `smf_aeva_media`
  ADD PRIMARY KEY (`id_media`),
  ADD KEY `id_thumb` (`id_thumb`),
  ADD KEY `time_added` (`time_added`),
  ADD KEY `album_id` (`album_id`);

--
-- Indexes for table `smf_aeva_perms`
--
ALTER TABLE `smf_aeva_perms`
  ADD PRIMARY KEY (`id_group`,`id_profile`,`permission`);

--
-- Indexes for table `smf_aeva_quotas`
--
ALTER TABLE `smf_aeva_quotas`
  ADD PRIMARY KEY (`id_profile`,`id_group`,`type`);

--
-- Indexes for table `smf_aeva_settings`
--
ALTER TABLE `smf_aeva_settings`
  ADD PRIMARY KEY (`name`);

--
-- Indexes for table `smf_aeva_variables`
--
ALTER TABLE `smf_aeva_variables`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_attachments`
--
ALTER TABLE `smf_attachments`
  ADD PRIMARY KEY (`ID_ATTACH`),
  ADD UNIQUE KEY `ID_MEMBER` (`ID_MEMBER`,`ID_ATTACH`),
  ADD KEY `ID_MSG` (`ID_MSG`);

--
-- Indexes for table `smf_ban_groups`
--
ALTER TABLE `smf_ban_groups`
  ADD PRIMARY KEY (`ID_BAN_GROUP`);

--
-- Indexes for table `smf_ban_items`
--
ALTER TABLE `smf_ban_items`
  ADD PRIMARY KEY (`ID_BAN`),
  ADD KEY `ID_BAN_GROUP` (`ID_BAN_GROUP`);

--
-- Indexes for table `smf_boards`
--
ALTER TABLE `smf_boards`
  ADD PRIMARY KEY (`ID_BOARD`),
  ADD UNIQUE KEY `categories` (`ID_CAT`,`ID_BOARD`),
  ADD KEY `ID_PARENT` (`ID_PARENT`),
  ADD KEY `ID_MSG_UPDATED` (`ID_MSG_UPDATED`),
  ADD KEY `memberGroups` (`memberGroups`(48));

--
-- Indexes for table `smf_board_permissions`
--
ALTER TABLE `smf_board_permissions`
  ADD PRIMARY KEY (`ID_GROUP`,`ID_BOARD`,`permission`);

--
-- Indexes for table `smf_calendar`
--
ALTER TABLE `smf_calendar`
  ADD PRIMARY KEY (`ID_EVENT`),
  ADD KEY `startDate` (`startDate`),
  ADD KEY `endDate` (`endDate`),
  ADD KEY `topic` (`ID_TOPIC`,`ID_MEMBER`);

--
-- Indexes for table `smf_calendar_holidays`
--
ALTER TABLE `smf_calendar_holidays`
  ADD PRIMARY KEY (`ID_HOLIDAY`),
  ADD KEY `eventDate` (`eventDate`);

--
-- Indexes for table `smf_categories`
--
ALTER TABLE `smf_categories`
  ADD PRIMARY KEY (`ID_CAT`);

--
-- Indexes for table `smf_collapsed_categories`
--
ALTER TABLE `smf_collapsed_categories`
  ADD PRIMARY KEY (`ID_CAT`,`ID_MEMBER`);

--
-- Indexes for table `smf_log_actions`
--
ALTER TABLE `smf_log_actions`
  ADD PRIMARY KEY (`ID_ACTION`),
  ADD KEY `logTime` (`logTime`),
  ADD KEY `ID_MEMBER` (`ID_MEMBER`);

--
-- Indexes for table `smf_log_activity`
--
ALTER TABLE `smf_log_activity`
  ADD PRIMARY KEY (`date`),
  ADD KEY `hits` (`hits`),
  ADD KEY `mostOn` (`mostOn`);

--
-- Indexes for table `smf_log_banned`
--
ALTER TABLE `smf_log_banned`
  ADD PRIMARY KEY (`ID_BAN_LOG`),
  ADD KEY `logTime` (`logTime`);

--
-- Indexes for table `smf_log_boards`
--
ALTER TABLE `smf_log_boards`
  ADD PRIMARY KEY (`ID_MEMBER`,`ID_BOARD`);

--
-- Indexes for table `smf_log_errors`
--
ALTER TABLE `smf_log_errors`
  ADD PRIMARY KEY (`ID_ERROR`),
  ADD KEY `logTime` (`logTime`),
  ADD KEY `ID_MEMBER` (`ID_MEMBER`),
  ADD KEY `ip` (`ip`);

--
-- Indexes for table `smf_log_floodcontrol`
--
ALTER TABLE `smf_log_floodcontrol`
  ADD PRIMARY KEY (`ip`);

--
-- Indexes for table `smf_log_karma`
--
ALTER TABLE `smf_log_karma`
  ADD PRIMARY KEY (`ID_TARGET`,`ID_EXECUTOR`),
  ADD KEY `logTime` (`logTime`);

--
-- Indexes for table `smf_log_mark_read`
--
ALTER TABLE `smf_log_mark_read`
  ADD PRIMARY KEY (`ID_MEMBER`,`ID_BOARD`);

--
-- Indexes for table `smf_log_notify`
--
ALTER TABLE `smf_log_notify`
  ADD PRIMARY KEY (`ID_MEMBER`,`ID_TOPIC`,`ID_BOARD`);

--
-- Indexes for table `smf_log_online`
--
ALTER TABLE `smf_log_online`
  ADD PRIMARY KEY (`session`),
  ADD KEY `logTime` (`logTime`),
  ADD KEY `ID_MEMBER` (`ID_MEMBER`);

--
-- Indexes for table `smf_log_polls`
--
ALTER TABLE `smf_log_polls`
  ADD PRIMARY KEY (`ID_POLL`,`ID_MEMBER`,`ID_CHOICE`);

--
-- Indexes for table `smf_log_search_messages`
--
ALTER TABLE `smf_log_search_messages`
  ADD PRIMARY KEY (`ID_SEARCH`,`ID_MSG`);

--
-- Indexes for table `smf_log_search_results`
--
ALTER TABLE `smf_log_search_results`
  ADD PRIMARY KEY (`ID_SEARCH`,`ID_TOPIC`);

--
-- Indexes for table `smf_log_search_subjects`
--
ALTER TABLE `smf_log_search_subjects`
  ADD PRIMARY KEY (`word`,`ID_TOPIC`),
  ADD KEY `ID_TOPIC` (`ID_TOPIC`);

--
-- Indexes for table `smf_log_search_topics`
--
ALTER TABLE `smf_log_search_topics`
  ADD PRIMARY KEY (`ID_SEARCH`,`ID_TOPIC`);

--
-- Indexes for table `smf_log_topics`
--
ALTER TABLE `smf_log_topics`
  ADD PRIMARY KEY (`ID_MEMBER`,`ID_TOPIC`),
  ADD KEY `ID_TOPIC` (`ID_TOPIC`);

--
-- Indexes for table `smf_membergroups`
--
ALTER TABLE `smf_membergroups`
  ADD PRIMARY KEY (`ID_GROUP`),
  ADD KEY `minPosts` (`minPosts`);

--
-- Indexes for table `smf_members`
--
ALTER TABLE `smf_members`
  ADD PRIMARY KEY (`ID_MEMBER`),
  ADD KEY `memberName` (`memberName`(30)),
  ADD KEY `steamid` (`memberName`(30)),
  ADD KEY `dateRegistered` (`dateRegistered`),
  ADD KEY `ID_GROUP` (`ID_GROUP`),
  ADD KEY `birthdate` (`birthdate`),
  ADD KEY `posts` (`posts`),
  ADD KEY `lastLogin` (`lastLogin`),
  ADD KEY `lngfile` (`lngfile`(30)),
  ADD KEY `ID_POST_GROUP` (`ID_POST_GROUP`);

--
-- Indexes for table `smf_messages`
--
ALTER TABLE `smf_messages`
  ADD PRIMARY KEY (`ID_MSG`),
  ADD UNIQUE KEY `topic` (`ID_TOPIC`,`ID_MSG`),
  ADD UNIQUE KEY `ID_BOARD` (`ID_BOARD`,`ID_MSG`),
  ADD UNIQUE KEY `ID_MEMBER` (`ID_MEMBER`,`ID_MSG`),
  ADD KEY `ipIndex` (`posterIP`(15),`ID_TOPIC`),
  ADD KEY `participation` (`ID_MEMBER`,`ID_TOPIC`),
  ADD KEY `showPosts` (`ID_MEMBER`,`ID_BOARD`),
  ADD KEY `ID_TOPIC` (`ID_TOPIC`);

--
-- Indexes for table `smf_message_icons`
--
ALTER TABLE `smf_message_icons`
  ADD PRIMARY KEY (`ID_ICON`),
  ADD KEY `ID_BOARD` (`ID_BOARD`);

--
-- Indexes for table `smf_moderators`
--
ALTER TABLE `smf_moderators`
  ADD PRIMARY KEY (`ID_BOARD`,`ID_MEMBER`);

--
-- Indexes for table `smf_package_servers`
--
ALTER TABLE `smf_package_servers`
  ADD PRIMARY KEY (`ID_SERVER`);

--
-- Indexes for table `smf_permissions`
--
ALTER TABLE `smf_permissions`
  ADD PRIMARY KEY (`ID_GROUP`,`permission`);

--
-- Indexes for table `smf_personal_messages`
--
ALTER TABLE `smf_personal_messages`
  ADD PRIMARY KEY (`ID_PM`),
  ADD KEY `ID_MEMBER` (`ID_MEMBER_FROM`,`deletedBySender`),
  ADD KEY `msgtime` (`msgtime`);

--
-- Indexes for table `smf_pm_recipients`
--
ALTER TABLE `smf_pm_recipients`
  ADD PRIMARY KEY (`ID_PM`,`ID_MEMBER`),
  ADD UNIQUE KEY `ID_MEMBER` (`ID_MEMBER`,`deleted`,`ID_PM`);

--
-- Indexes for table `smf_polls`
--
ALTER TABLE `smf_polls`
  ADD PRIMARY KEY (`ID_POLL`);

--
-- Indexes for table `smf_poll_choices`
--
ALTER TABLE `smf_poll_choices`
  ADD PRIMARY KEY (`ID_POLL`,`ID_CHOICE`);

--
-- Indexes for table `smf_sessions`
--
ALTER TABLE `smf_sessions`
  ADD PRIMARY KEY (`session_id`);

--
-- Indexes for table `smf_settings`
--
ALTER TABLE `smf_settings`
  ADD PRIMARY KEY (`variable`(30));

--
-- Indexes for table `smf_smileys`
--
ALTER TABLE `smf_smileys`
  ADD PRIMARY KEY (`ID_SMILEY`);

--
-- Indexes for table `smf_themes`
--
ALTER TABLE `smf_themes`
  ADD PRIMARY KEY (`ID_THEME`,`ID_MEMBER`,`variable`(30)),
  ADD KEY `ID_MEMBER` (`ID_MEMBER`);

--
-- Indexes for table `smf_topics`
--
ALTER TABLE `smf_topics`
  ADD PRIMARY KEY (`ID_TOPIC`),
  ADD UNIQUE KEY `lastMessage` (`ID_LAST_MSG`,`ID_BOARD`),
  ADD UNIQUE KEY `firstMessage` (`ID_FIRST_MSG`,`ID_BOARD`),
  ADD UNIQUE KEY `poll` (`ID_POLL`,`ID_TOPIC`),
  ADD KEY `isSticky` (`isSticky`),
  ADD KEY `ID_BOARD` (`ID_BOARD`);

--
-- Indexes for table `smf_tp_articles`
--
ALTER TABLE `smf_tp_articles`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_blocks`
--
ALTER TABLE `smf_tp_blocks`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_data`
--
ALTER TABLE `smf_tp_data`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_dldata`
--
ALTER TABLE `smf_tp_dldata`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_dlmanager`
--
ALTER TABLE `smf_tp_dlmanager`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_modules`
--
ALTER TABLE `smf_tp_modules`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_settings`
--
ALTER TABLE `smf_tp_settings`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `smf_tp_variables`
--
ALTER TABLE `smf_tp_variables`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `perp_bname`
--
ALTER TABLE `perp_bname`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=3;
--
-- AUTO_INCREMENT for table `perp_organization`
--
ALTER TABLE `perp_organization`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=39;
--
-- AUTO_INCREMENT for table `serverguard_analytics`
--
ALTER TABLE `serverguard_analytics`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=8;
--
-- AUTO_INCREMENT for table `serverguard_bans`
--
ALTER TABLE `serverguard_bans`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `serverguard_ranks`
--
ALTER TABLE `serverguard_ranks`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=5;
--
-- AUTO_INCREMENT for table `serverguard_reports`
--
ALTER TABLE `serverguard_reports`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `serverguard_users`
--
ALTER TABLE `serverguard_users`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=8;
--
-- AUTO_INCREMENT for table `smf_aeva_albums`
--
ALTER TABLE `smf_aeva_albums`
  MODIFY `id_album` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_aeva_comments`
--
ALTER TABLE `smf_aeva_comments`
  MODIFY `id_comment` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_aeva_fields`
--
ALTER TABLE `smf_aeva_fields`
  MODIFY `id_field` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_aeva_files`
--
ALTER TABLE `smf_aeva_files`
  MODIFY `id_file` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=5;
--
-- AUTO_INCREMENT for table `smf_aeva_media`
--
ALTER TABLE `smf_aeva_media`
  MODIFY `id_media` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_aeva_variables`
--
ALTER TABLE `smf_aeva_variables`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=3;
--
-- AUTO_INCREMENT for table `smf_attachments`
--
ALTER TABLE `smf_attachments`
  MODIFY `ID_ATTACH` INT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=52;
--
-- AUTO_INCREMENT for table `smf_ban_groups`
--
ALTER TABLE `smf_ban_groups`
  MODIFY `ID_BAN_GROUP` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=18;
--
-- AUTO_INCREMENT for table `smf_ban_items`
--
ALTER TABLE `smf_ban_items`
  MODIFY `ID_BAN` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=22;
--
-- AUTO_INCREMENT for table `smf_boards`
--
ALTER TABLE `smf_boards`
  MODIFY `ID_BOARD` SMALLINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=52;
--
-- AUTO_INCREMENT for table `smf_calendar`
--
ALTER TABLE `smf_calendar`
  MODIFY `ID_EVENT` SMALLINT unsigned NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_calendar_holidays`
--
ALTER TABLE `smf_calendar_holidays`
  MODIFY `ID_HOLIDAY` SMALLINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=168;
--
-- AUTO_INCREMENT for table `smf_categories`
--
ALTER TABLE `smf_categories`
  MODIFY `ID_CAT` TINYINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=9;
--
-- AUTO_INCREMENT for table `smf_log_actions`
--
ALTER TABLE `smf_log_actions`
  MODIFY `ID_ACTION` INT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=793;
--
-- AUTO_INCREMENT for table `smf_log_banned`
--
ALTER TABLE `smf_log_banned`
  MODIFY `ID_BAN_LOG` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_log_errors`
--
ALTER TABLE `smf_log_errors`
  MODIFY `ID_ERROR` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=1422;
--
-- AUTO_INCREMENT for table `smf_membergroups`
--
ALTER TABLE `smf_membergroups`
  MODIFY `ID_GROUP` SMALLINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=23;
--
-- AUTO_INCREMENT for table `smf_members`
--
ALTER TABLE `smf_members`
  MODIFY `ID_MEMBER` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=2;
--
-- AUTO_INCREMENT for table `smf_messages`
--
ALTER TABLE `smf_messages`
  MODIFY `ID_MSG` INT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=4637;
--
-- AUTO_INCREMENT for table `smf_message_icons`
--
ALTER TABLE `smf_message_icons`
  MODIFY `ID_ICON` SMALLINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=13;
--
-- AUTO_INCREMENT for table `smf_package_servers`
--
ALTER TABLE `smf_package_servers`
  MODIFY `ID_SERVER` SMALLINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=4;
--
-- AUTO_INCREMENT for table `smf_personal_messages`
--
ALTER TABLE `smf_personal_messages`
  MODIFY `ID_PM` INT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=190;
--
-- AUTO_INCREMENT for table `smf_polls`
--
ALTER TABLE `smf_polls`
  MODIFY `ID_POLL` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=9;
--
-- AUTO_INCREMENT for table `smf_smileys`
--
ALTER TABLE `smf_smileys`
  MODIFY `ID_SMILEY` SMALLINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=20;
--
-- AUTO_INCREMENT for table `smf_topics`
--
ALTER TABLE `smf_topics`
  MODIFY `ID_TOPIC` MEDIUMINT unsigned NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=891;
--
-- AUTO_INCREMENT for table `smf_tp_articles`
--
ALTER TABLE `smf_tp_articles`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=2;
--
-- AUTO_INCREMENT for table `smf_tp_blocks`
--
ALTER TABLE `smf_tp_blocks`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=16;
--
-- AUTO_INCREMENT for table `smf_tp_data`
--
ALTER TABLE `smf_tp_data`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_tp_dldata`
--
ALTER TABLE `smf_tp_dldata`
  MODIFY `id` BIGINT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=5;
--
-- AUTO_INCREMENT for table `smf_tp_dlmanager`
--
ALTER TABLE `smf_tp_dlmanager`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=8;
--
-- AUTO_INCREMENT for table `smf_tp_modules`
--
ALTER TABLE `smf_tp_modules`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT;
--
-- AUTO_INCREMENT for table `smf_tp_settings`
--
ALTER TABLE `smf_tp_settings`
  MODIFY `id` MEDIUMINT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=131;
--
-- AUTO_INCREMENT for table `smf_tp_variables`
--
ALTER TABLE `smf_tp_variables`
  MODIFY `id` INT NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=3;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;


-- --------------------------------------------------------
-- Added Missing Table: `ip_intel`
-- Referenced by ass_security.lua, ass_pd_bans.lua, and sv_player.lua
-- --------------------------------------------------------

CREATE TABLE IF NOT EXISTS `ip_intel` (
  `steamid` VARCHAR(64) NOT NULL,
  `ip` VARCHAR(64) NOT NULL DEFAULT '',
  `name` VARCHAR(128) NOT NULL DEFAULT '',
  `first_seen` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `last_seen` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `num_seen` INT UNSIGNED NOT NULL DEFAULT 1,
  `unique_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `rp_name` VARCHAR(128) NOT NULL DEFAULT '',
  `play_time` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `strikes` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`steamid`),
  KEY `idx_ip_intel_ip` (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Modern Primary Keys & Indexes for Core PERP Tables
ALTER TABLE `perp_users`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_perp_users_steamid` (`steamid`),
  ADD KEY `idx_perp_users_uid` (`uid`),
  ADD KEY `idx_perp_users_org` (`organization`);

ALTER TABLE `perp_fuel`
  ADD PRIMARY KEY (`uid`);

ALTER TABLE `customize_car`
  ADD PRIMARY KEY (`steamid`, `carid`);

ALTER TABLE `server_bans`
  ADD PRIMARY KEY (`steamid`);
