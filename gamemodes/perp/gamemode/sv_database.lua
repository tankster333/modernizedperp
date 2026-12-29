--[[
    PERP Modern Database Layer (sv_database.lua)
    Replaces legacy GMod 12 `tmysql` with a modern dual-backend database driver:
      1. MySQLOO v9 (`mysqloo`) — Recommended for dedicated production servers
         (MySQL 8.0+ / MariaDB 10.6+, InnoDB, utf8mb4, async queries, auto-reconnect,
         prepared statement support).
      2. Native GMod SQLite (`sql.*`) — Zero-dependency automatic fallback or local
         server backend with automatic schema bootstrapping on first launch.

    Result Format Compatibility:
      Every callback receives `(rows, status, err)` where each row supports BOTH:
        - Positional column access (`rows[1][1]`, `rows[1][2]`, ...) matching the
          exact SELECT projection order expected by all PERP modules
        - Associative column access (`rows[1].rp_name_first`, `rows[1].cash`, ...)
]]

PERP = PERP or {}
PERP.DB = PERP.DB or {}

-- Configure your database backend here (or override in sv_hooks.lua / server config)
PERP_DB_CONFIG = PERP_DB_CONFIG or {
    -- "auto" tries MySQLOO v9 first and falls back cleanly to built-in SQLite if unavailable.
    -- Set explicitly to "mysqloo" or "sqlite" to force a specific engine.
    Backend  = "auto",
    Host     = "127.0.0.1",
    Port     = 3306,
    Username = "gmod_perp",
    Password = "CHANGE_ME",
    Database = "gmod_perp",
    Socket   = "",
}

local dbHandle = nil
local activeBackend = nil
local isConnected = false
local queryQueue = {}

-- Extract ordered column list from a SELECT statement so positional rows[i][colIndex]
-- always align with the exact column order specified in the query.
local function extractSelectColumns(sqlStr)
    local selectBody = string.match(sqlStr, "^%s*[Ss][Ee][Ll][Ee][Cc][Tt]%s+(.-)%s+[Ff][Rr][Oo][Mm]%s+")
    if not selectBody then return nil end
    if string.Trim(selectBody) == "*" then return nil end

    local cols = {}
    local depth = 0
    local current = ""
    for i = 1, #selectBody do
        local ch = string.sub(selectBody, i, i)
        if ch == "(" then
            depth = depth + 1
            current = current .. ch
        elseif ch == ")" then
            depth = math.max(0, depth - 1)
            current = current .. ch
        elseif ch == "," and depth == 0 then
            table.insert(cols, string.Trim(current))
            current = ""
        else
            current = current .. ch
        end
    end
    if string.Trim(current) ~= "" then
        table.insert(cols, string.Trim(current))
    end

    local names = {}
    for idx, expr in ipairs(cols) do
        -- Check for explicit alias: `expr AS alias`
        local alias = string.match(expr, "%s+[Aa][Ss]%s+`?([%w_]+)`?%s*$")
        if alias then
            names[idx] = alias
        else
            -- Handle table.column or `column`
            local clean = string.gsub(expr, "`", "")
            local dotPart = string.match(clean, "%.([%w_]+)%s*$")
            names[idx] = string.Trim(dotPart or clean)
        end
    end
    return names
end

-- Convert an associative row table into a dual positional + associative row
local function normalizeRows(rawRows, sqlStr)
    if not rawRows or not istable(rawRows) then
        return {}
    end

    local colOrder = extractSelectColumns(sqlStr)
    local normalized = {}

    for rowIdx, assocRow in ipairs(rawRows) do
        local outRow = {}
        -- Copy associative keys first
        for k, v in pairs(assocRow) do
            outRow[k] = v
        end

        if colOrder and #colOrder > 0 then
            for colIdx, colName in ipairs(colOrder) do
                local val = assocRow[colName]
                if val == nil then
                    -- Case-insensitive fallback lookup (MySQL vs SQLite casing)
                    local lowerTarget = string.lower(colName)
                    for k, v in pairs(assocRow) do
                        if string.lower(tostring(k)) == lowerTarget then
                            val = v
                            break
                        end
                    end
                end
                outRow[colIdx] = val
            end
        else
            local idx = 1
            for _, v in pairs(assocRow) do
                outRow[idx] = v
                idx = idx + 1
            end
        end

        normalized[rowIdx] = outRow
    end

    return normalized
end

-- Translate minor MySQL-specific DML clauses so built-in SQLite runs identically
local function adaptSQLForSQLite(queryStr)
    local q = queryStr
    -- SQLite default builds do not support LIMIT inside UPDATE / DELETE
    if string.match(q, "^%s*[Uu][Pp][Dd][Aa][Tt][Ee]%s+") or string.match(q, "^%s*[Dd][Ee][Ll][Ee][Tt][Ee]%s+") then
        q = string.gsub(q, "%s+[Ll][Ii][Mm][Ii][Tt]%s+%d+%s*;?%s*$", "")
    end
    -- Normalize MySQL single-quoted numeric increments if any
    q = string.gsub(q, "`numTopics`%s*=%s*`numTopics`%s*%+%s*'1'", "`numTopics` = `numTopics` + 1")
    q = string.gsub(q, "`numPosts`%s*=%s*`numPosts`%s*%+%s*'1'", "`numPosts` = `numPosts` + 1")
    return q
end

-- Bootstrap core tables automatically when using SQLite backend
local function bootstrapSQLiteSchema()
    local fuelCols = {}
    for i = 1, 55 do
        table.insert(fuelCols, "`" .. i .. "` INTEGER NOT NULL DEFAULT 10000")
    end

    local ddl = {
        [[CREATE TABLE IF NOT EXISTS `perp_users` (
            `uid` INTEGER NOT NULL DEFAULT 0,
            `id` TEXT PRIMARY KEY,
            `steamid` TEXT NOT NULL,
            `blacklists` TEXT NOT NULL DEFAULT '',
            `rp_name_first` TEXT NOT NULL DEFAULT 'John',
            `rp_name_last` TEXT NOT NULL DEFAULT 'Doe',
            `time_played` INTEGER NOT NULL DEFAULT 0,
            `cash` INTEGER NOT NULL DEFAULT 5000,
            `model` TEXT NOT NULL DEFAULT '',
            `items` TEXT NOT NULL DEFAULT '',
            `storage` TEXT NOT NULL DEFAULT '',
            `skills` TEXT NOT NULL DEFAULT '',
            `genes` TEXT NOT NULL DEFAULT '5;0;0;0;0;0;0;',
            `formulas` TEXT NOT NULL DEFAULT '',
            `organization` INTEGER NOT NULL DEFAULT 0,
            `bank` INTEGER NOT NULL DEFAULT 10000,
            `vehicles` TEXT NOT NULL DEFAULT '',
            `ringtones` TEXT NOT NULL DEFAULT '',
            `ammo_pistol` INTEGER NOT NULL DEFAULT 0,
            `ammo_rifle` INTEGER NOT NULL DEFAULT 0,
            `ammo_shotgun` INTEGER NOT NULL DEFAULT 0,
            `ringtone` INTEGER NOT NULL DEFAULT 1,
            `last_played` TEXT NOT NULL DEFAULT '0',
            `fuelleft` INTEGER NOT NULL DEFAULT 10000,
            `lastcar` TEXT,
            `ticket` INTEGER
        );]],
        "CREATE INDEX IF NOT EXISTS `idx_perp_users_steamid` ON `perp_users` (`steamid`);",
        "CREATE INDEX IF NOT EXISTS `idx_perp_users_uid` ON `perp_users` (`uid`);",
        "CREATE TABLE IF NOT EXISTS `perp_fuel` (`uid` INTEGER PRIMARY KEY, " .. table.concat(fuelCols, ", ") .. ");",
        [[CREATE TABLE IF NOT EXISTS `perp_organization` (
            `id` INTEGER PRIMARY KEY AUTOINCREMENT,
            `name` TEXT NOT NULL,
            `motd` TEXT NOT NULL,
            `owner` TEXT NOT NULL
        );]],
        [[CREATE TABLE IF NOT EXISTS `perp_system` (
            `key` TEXT PRIMARY KEY,
            `value` TEXT NOT NULL
        );]],
        [[CREATE TABLE IF NOT EXISTS `perp_bname` (
            `id` INTEGER PRIMARY KEY AUTOINCREMENT,
            `name` TEXT NOT NULL
        );]],
        [[CREATE TABLE IF NOT EXISTS `perp_spawn_locations` (
            `steamid` TEXT NOT NULL,
            `vector` TEXT NOT NULL,
            `angle` TEXT NOT NULL,
            `deathtime` INTEGER NOT NULL DEFAULT 0
        );]],
        [[CREATE TABLE IF NOT EXISTS `customize_car` (
            `steamid` TEXT NOT NULL,
            `carid` TEXT NOT NULL,
            `red` TEXT DEFAULT '255',
            `green` TEXT DEFAULT '255',
            `blue` TEXT DEFAULT '255',
            PRIMARY KEY (`steamid`, `carid`)
        );]],
        [[CREATE TABLE IF NOT EXISTS `ip_intel` (
            `steamid` TEXT PRIMARY KEY,
            `ip` TEXT NOT NULL DEFAULT '',
            `name` TEXT NOT NULL DEFAULT '',
            `first_seen` INTEGER NOT NULL DEFAULT 0,
            `last_seen` INTEGER NOT NULL DEFAULT 0,
            `num_seen` INTEGER NOT NULL DEFAULT 1,
            `unique_id` INTEGER NOT NULL DEFAULT 0,
            `rp_name` TEXT NOT NULL DEFAULT '',
            `play_time` INTEGER NOT NULL DEFAULT 0,
            `strikes` INTEGER NOT NULL DEFAULT 0
        );]],
        [[CREATE TABLE IF NOT EXISTS `server_bans` (
            `steamid` TEXT PRIMARY KEY,
            `unban_time` TEXT NOT NULL DEFAULT '0',
            `unban_time_fixed` TEXT NOT NULL DEFAULT '',
            `banner_name` TEXT NOT NULL DEFAULT '',
            `reason` TEXT NOT NULL DEFAULT '',
            `banned_name` TEXT NOT NULL DEFAULT ''
        );]],
        [[CREATE TABLE IF NOT EXISTS `server_bans_logs` (
            `id` INTEGER PRIMARY KEY AUTOINCREMENT,
            `steamid` TEXT NOT NULL,
            `type` TEXT NOT NULL,
            `committed_by` TEXT NOT NULL,
            `reason` TEXT NOT NULL
        );]],
        [[CREATE TABLE IF NOT EXISTS `server_bans_points` (
            `id` INTEGER PRIMARY KEY AUTOINCREMENT,
            `steamid` TEXT NOT NULL,
            `time` TEXT NOT NULL
        );]],
        [[CREATE TABLE IF NOT EXISTS `smf_members` (
            `id_member` INTEGER PRIMARY KEY AUTOINCREMENT,
            `member_name` TEXT NOT NULL DEFAULT '',
            `id_group` INTEGER NOT NULL DEFAULT 4,
            `passwd` TEXT NOT NULL DEFAULT '',
            `aim` TEXT NOT NULL DEFAULT '',
            `yim` TEXT NOT NULL DEFAULT '',
            `member_ip` TEXT NOT NULL DEFAULT ''
        );]],
        [[CREATE TABLE IF NOT EXISTS `smf_members_change_pw` (
            `passwd` TEXT NOT NULL,
            `steamid` TEXT NOT NULL
        );]],
        [[CREATE TABLE IF NOT EXISTS `smf_themes` (
            `id_member` INTEGER NOT NULL DEFAULT 0,
            `id_theme` INTEGER NOT NULL DEFAULT 1,
            `variable` TEXT NOT NULL DEFAULT '',
            `value` TEXT NOT NULL DEFAULT ''
        );]],
        [[CREATE TABLE IF NOT EXISTS `smf_messages` (
            `ID_MSG` INTEGER PRIMARY KEY AUTOINCREMENT,
            `ID_TOPIC` INTEGER NOT NULL DEFAULT 0,
            `ID_BOARD` INTEGER NOT NULL DEFAULT 0,
            `posterTime` INTEGER NOT NULL DEFAULT 0,
            `ID_MEMBER` INTEGER NOT NULL DEFAULT 0,
            `subject` TEXT NOT NULL DEFAULT '',
            `posterName` TEXT NOT NULL DEFAULT '',
            `posterEmail` TEXT NOT NULL DEFAULT '',
            `posterIP` TEXT NOT NULL DEFAULT '',
            `body` TEXT NOT NULL DEFAULT ''
        );]],
        [[CREATE TABLE IF NOT EXISTS `smf_topics` (
            `ID_TOPIC` INTEGER PRIMARY KEY AUTOINCREMENT,
            `ID_BOARD` INTEGER NOT NULL DEFAULT 0,
            `ID_FIRST_MSG` INTEGER NOT NULL DEFAULT 0,
            `ID_LAST_MSG` INTEGER NOT NULL DEFAULT 0,
            `ID_MEMBER_STARTED` INTEGER NOT NULL DEFAULT 0,
            `numReplies` INTEGER NOT NULL DEFAULT 0,
            `numViews` INTEGER NOT NULL DEFAULT 0
        );]],
        [[CREATE TABLE IF NOT EXISTS `smf_boards` (
            `ID_BOARD` INTEGER PRIMARY KEY AUTOINCREMENT,
            `numTopics` INTEGER NOT NULL DEFAULT 0,
            `numPosts` INTEGER NOT NULL DEFAULT 0,
            `ID_LAST_MSG` INTEGER NOT NULL DEFAULT 0,
            `ID_MSG_UPDATED` INTEGER NOT NULL DEFAULT 0
        );]],
    }

    sql.Begin()
    for _, stmt in ipairs(ddl) do
        local ok = sql.Query(stmt)
        if ok == false then
            ErrorNoHalt("[PERP.DB SQLite Bootstrap] Error: " .. tostring(sql.LastError()) .. "\n")
        end
    end
    sql.Commit()

    -- Seed default system calendar keys if missing
    local dateId = (GAMEMODE and GAMEMODE.ServerDateIdentifier) or 1
    local defaults = {
        { "date_year_" .. dateId,  "2026" },
        { "date_month_" .. dateId, "1" },
        { "date_day_" .. dateId,   "1" },
    }
    for _, pair in ipairs(defaults) do
        sql.Query("INSERT OR IGNORE INTO `perp_system` (`key`, `value`) VALUES (" .. sql.SQLStr(pair[1]) .. ", " .. sql.SQLStr(pair[2]) .. ")")
    end
end

local function flushQueue()
    if #queryQueue == 0 then return end
    local pending = queryQueue
    queryQueue = {}
    for _, item in ipairs(pending) do
        PERP.DB.Query(item.sql, item.cb)
    end
end

function PERP.DB.Initialize(host, user, pass, dbName, port, socket)
    if host then PERP_DB_CONFIG.Host = host end
    if user then PERP_DB_CONFIG.Username = user end
    if pass then PERP_DB_CONFIG.Password = pass end
    if dbName then PERP_DB_CONFIG.Database = dbName end
    if port then PERP_DB_CONFIG.Port = tonumber(port) or 3306 end
    if socket then PERP_DB_CONFIG.Socket = socket end

    local wantMySQL = (PERP_DB_CONFIG.Backend == "mysqloo" or PERP_DB_CONFIG.Backend == "auto")
    local hasMySQLOO = false

    if wantMySQL then
        hasMySQLOO = pcall(require, "mysqloo") and (mysqloo ~= nil)
    end

    if hasMySQLOO then
        activeBackend = "mysqloo"
        MsgN("[PERP.DB] Connecting via MySQLOO v9 to " .. PERP_DB_CONFIG.Host .. ":" .. tostring(PERP_DB_CONFIG.Port) .. "/" .. PERP_DB_CONFIG.Database)

        dbHandle = mysqloo.connect(
            PERP_DB_CONFIG.Host,
            PERP_DB_CONFIG.Username,
            PERP_DB_CONFIG.Password,
            PERP_DB_CONFIG.Database,
            PERP_DB_CONFIG.Port,
            PERP_DB_CONFIG.Socket ~= "" and PERP_DB_CONFIG.Socket or nil
        )

        dbHandle:setAutoReconnect(true)
        dbHandle:setMultiStatements(false)

        function dbHandle:onConnected()
            isConnected = true
            MsgN("[PERP.DB] MySQLOO v9 connected successfully (utf8mb4).")
            local charsetQ = self:query("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci")
            charsetQ:start()
            flushQueue()
            hook.Run("PERP_DatabaseConnected", "mysqloo")
        end

        function dbHandle:onConnectionFailed(err)
            isConnected = false
            ErrorNoHalt("[PERP.DB] MySQLOO connection failed: " .. tostring(err) .. "\n")
            if PERP_DB_CONFIG.Backend == "auto" then
                MsgN("[PERP.DB] Falling back to built-in GMod SQLite backend.")
                activeBackend = "sqlite"
                isConnected = true
                bootstrapSQLiteSchema()
                flushQueue()
                hook.Run("PERP_DatabaseConnected", "sqlite")
            end
        end

        dbHandle:connect()
    else
        activeBackend = "sqlite"
        isConnected = true
        MsgN("[PERP.DB] Initialized built-in GMod SQLite backend (install gmsv_mysqloo to use MySQL 8/MariaDB).")
        bootstrapSQLiteSchema()
        flushQueue()
        hook.Run("PERP_DatabaseConnected", "sqlite")
    end
end

function PERP.DB.GetBackend()
    return activeBackend or "uninitialized"
end

function PERP.DB.IsConnected()
    return isConnected
end

function PERP.DB.Escape(str)
    local s = tostring(str or "")
    if activeBackend == "mysqloo" and dbHandle then
        return dbHandle:escape(s)
    end
    -- sql.SQLStr wraps in single quotes; strip outer quotes to match escape() contract
    local quoted = sql.SQLStr(s)
    return string.sub(quoted, 2, #quoted - 1)
end

function PERP.DB.Query(sqlStr, callback)
    if not activeBackend then
        PERP.DB.Initialize()
    end

    if activeBackend == "mysqloo" then
        if not isConnected or not dbHandle then
            table.insert(queryQueue, { sql = sqlStr, cb = callback })
            return
        end

        local q = dbHandle:query(sqlStr)

        function q:onSuccess(data)
            if callback then
                local rows = normalizeRows(data, sqlStr)
                callback(rows, true, nil)
            end
        end

        function q:onError(err, failedSql)
            ErrorNoHalt("[PERP.DB MySQLOO Error] " .. tostring(err) .. "\n  Query: " .. tostring(failedSql) .. "\n")
            if callback then
                callback({}, false, err)
            end
        end

        q:start()
        return
    end

    -- Built-in SQLite backend
    local adapted = adaptSQLForSQLite(sqlStr)
    local raw = sql.Query(adapted)
    if raw == false then
        local err = sql.LastError()
        ErrorNoHalt("[PERP.DB SQLite Error] " .. tostring(err) .. "\n  Query: " .. tostring(adapted) .. "\n")
        if callback then
            callback({}, false, err)
        end
        return
    end

    if callback then
        local rows = normalizeRows(raw or {}, sqlStr)
        callback(rows, true, nil)
    end
end

-- Modern Prepared Statement helper for new/upgraded queries
function PERP.DB.Prepare(sqlTemplate, params, callback)
    params = params or {}
    if activeBackend == "mysqloo" and isConnected and dbHandle then
        local stmt = dbHandle:prepare(sqlTemplate)
        for i, val in ipairs(params) do
            if isnumber(val) then
                stmt:setNumber(i, val)
            elseif isbool(val) then
                stmt:setBoolean(i, val)
            elseif val == nil then
                stmt:setNull(i)
            else
                stmt:setString(i, tostring(val))
            end
        end

        function stmt:onSuccess(data)
            if callback then
                callback(normalizeRows(data, sqlTemplate), true, nil)
            end
        end

        function stmt:onError(err)
            ErrorNoHalt("[PERP.DB Prepared Error] " .. tostring(err) .. "\n")
            if callback then
                callback({}, false, err)
            end
        end

        stmt:start()
        return
    end

    -- Safe parameter binding fallback for SQLite or queued MySQLOO
    local idx = 0
    local bound = string.gsub(sqlTemplate, "%?", function()
        idx = idx + 1
        local val = params[idx]
        if val == nil then return "NULL" end
        if isnumber(val) then return tostring(val) end
        if isbool(val) then return val and "1" or "0" end
        return "'" .. PERP.DB.Escape(tostring(val)) .. "'"
    end)

    PERP.DB.Query(bound, callback)
end

-- Passive legacy shim so third-party addons referencing tmysql never break
if not tmysql then
    tmysql = {
        initialize = function(host, user, pass, db, port)
            PERP.DB.Initialize(host, user, pass, db, port)
        end,
        query = function(sqlStr, callback)
            PERP.DB.Query(sqlStr, callback)
        end,
        escape = function(str)
            return PERP.DB.Escape(str)
        end,
    }
end
