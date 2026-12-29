# PERP Modernized GLua & Database Migration Guide

This package is a complete, zero-removal modernization of `https://github.com/msburgess3200/PERP` for modern Garry's Mod (x86-64 / Chromium / Modern GLua) and modern SQL databases (MySQL 8.0+ / MariaDB 10.6+ via MySQLOO v9, or zero-config built-in SQLite).

## Key Upgrades Applied (Zero Features Removed)

1. **Modern Database Layer (`gamemodes/perp/gamemode/sv_database.lua`)**
   - Replaced dead `tmysql` across all 13 server files with `PERP.DB.Query`, `PERP.DB.Escape`, and `PERP.DB.Prepare`.
   - Dual-backend engine: uses **MySQLOO v9** (`gmsv_mysqloo`) with automatic reconnection, query queuing, prepared statements, and `utf8mb4` support — and automatically falls back to **built-in GMod SQLite** (`sql.*`) with zero external dependencies for local/testing servers.
   - Preserves both positional (`row[1]`, `row[2]`) and associative (`row.rp_name_first`) column access.

2. **Modern SQL Schemas (`SQL/`)**
   - `SQL/gmod_perp.sql`: All 78 legacy tables upgraded from `MyISAM`/`latin1` to `InnoDB`/`utf8mb4_unicode_ci`, deprecated MySQL 8.0 `ZEROFILL` and integer display widths removed, missing `ip_intel` table added, `perp_organization.owner` widened to `VARCHAR(64)` for SteamIDs, `perp_fuel.uid` widened to `BIGINT UNSIGNED` for 32-bit CRC UniqueIDs, `server_bans_logs.committed_by` column typo fixed, and primary/secondary indexes added.
   - `SQL/gmod_perp_modern.sql`: Clean schema for fresh MySQL 8.0 / MariaDB installations.
   - `SQL/gmod_perp_sqlite.sql`: Standalone SQLite3 schema (also auto-bootstrapped on first boot).

3. **Modern `net` Library Networking (`sh_net.lua`, `sv_netstrings.lua`, `ass_net.lua`, `ass_netstrings.lua`)**
   - Migrated all 603 legacy `umsg.*` and `usermessage.Hook` calls across 60+ files to native Garry's Mod `net` channels (lifting the 255-byte usermessage limit).
   - Pre-registered all 95 PERP network strings and 15 ASSmod network strings via `util.AddNetworkString`.

4. **Modern GLua API Compatibility**
   - Replaced all 252 `SetNetworked*`/`GetNetworked*` calls with `SetNW*`/`GetNW*`.
   - Replaced all 46 removed `ValidEntity()` calls with `IsValid()`.
   - Replaced removed `SinglePlayer()` calls with `game.SinglePlayer()`.
   - Replaced deprecated `GAMEMODE:SetPlayerSpeed` with `SetWalkSpeed` / `SetRunSpeed`.
   - Replaced deprecated `GetConVarNumber`/`GetConVarString` with `GetConVar(...):GetFloat()`/`:GetString()`.
   - Replaced GMod 12 `http.Get` 3-argument signature with modern `http.Fetch`.
   - Fixed Entity `SetColor(r,g,b,a)` / `GetColor()` calls to use `Color` structs + `RENDERMODE_TRANSALPHA` (while preserving `CLuaParticle:SetColor(r,g,b)` on effects).
   - Replaced dead binary modules (`gatekeeper`, `pimpmyride`, `tmysql`) with native GLua equivalents and safe guards.
   - Fixed blocked `../` relative paths in `file.Exists` and `init.lua` FastDL resource scanner, plus the `file.Write` 3-arg bug in `sv_misc.lua`.
   - Updated Derma skins (`derma_skin.lua`, `derma_skin_bw.lua`) to modern `(panel, w, h)` signatures.

## Installation

1. Copy `gamemodes/perp` and `addons/assmod` into your Garry's Mod server directory.
2. **For MySQL 8.0 / MariaDB (Production)**:
   - Install the latest `gmsv_mysqloo` binary in `garrysmod/lua/bin/`.
   - Import `SQL/gmod_perp_modern.sql` (fresh server) or `SQL/gmod_perp.sql` (full legacy tables + game seed data; the old forum's rows were removed because they held real users' personal data).
   - Set your credentials in `gamemodes/perp/gamemode/sv_hooks.lua` (`SQL_INFO_1`..`SQL_INFO_4`). These override the host, username, password and database in `PERP_DB_CONFIG` (`sv_database.lua`).
3. **For Built-in SQLite (Zero-Config / Local Dev)**:
   - No setup needed! Leave `PERP_DB_CONFIG.Backend = "auto"` (or set `"sqlite"`). All tables bootstrap automatically on first start.

## Once ya got your gerbals in order

1. Start your server, join, and type ASS_GiveOwnership followed by your name in the server console.
