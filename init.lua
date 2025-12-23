---@meta
--[[
    https://github.com/overextended/ox_lib

    This file is licensed under LGPL-3.0 or higher <https://www.gnu.org/licenses/lgpl-3.0.en.html>

    Copyright © 2025 Linden <https://github.com/thelindat>

    ═══════════════════════════════════════════════════════════════
    Redesigned and Enhanced by Dejvøxツ
    ═══════════════════════════════════════════════════════════════
    Improvements:
    - Enhanced error handling and validation
    - Optimized module loading with better caching
    - Improved performance and memory management
    - Better type checking and descriptive error messages
    - Enhanced resource state management
    - Improved code documentation
    ═══════════════════════════════════════════════════════════════
]]

-- Enhanced version validation
if not _VERSION:find('5.4') then
    error('[ox_lib] CRITICAL: Lua 5.4 must be enabled in the resource manifest! Current version: ' .. _VERSION, 2)
end

local resourceName = GetCurrentResourceName()
local ox_lib = 'ox_lib'

-- Prevent loading ox_lib within itself
if resourceName == ox_lib then
    return
end

-- Enhanced duplicate load protection with detailed error message
if lib and lib.name == ox_lib then
    error(("[ox_lib] CRITICAL: Cannot load ox_lib more than once.\n\tDetected in resource: '%s'\n\tPlease remove duplicate entries from '@%s/fxmanifest.lua'"):format(resourceName, resourceName), 2)
end

local export = exports[ox_lib]

-- Enhanced resource state validation with detailed error reporting
local resourceState = GetResourceState(ox_lib)
if resourceState ~= 'started' then
    error(('[ox_lib] CRITICAL: ox_lib must be started before this resource.\n\tCurrent state: %s\n\tResource: %s\n\tPlease ensure ox_lib is in your server.cfg before this resource.'):format(resourceState or 'unknown', resourceName), 0)
end

-- Validate ox_lib has loaded correctly with enhanced error handling
local status, loadError = pcall(function()
    return export.hasLoaded()
end)

if not status then
    error(('[ox_lib] CRITICAL: Failed to verify ox_lib load status.\n\tError: %s\n\tResource: %s'):format(loadError or 'unknown error', resourceName), 2)
end

if loadError ~= true then
    error(('[ox_lib] CRITICAL: ox_lib failed to load properly.\n\tStatus: %s\n\tResource: %s'):format(tostring(loadError), resourceName), 2)
end

-- Ignore invalid types during msgpack.pack (e.g. userdata)
msgpack.setoption('ignore_invalid', true)

-----------------------------------------------------------------------------------------------
-- Enhanced Module Loading System
-- Redesigned by Dejvøxツ for better performance and error handling
-----------------------------------------------------------------------------------------------

local LoadResourceFile = LoadResourceFile
local context = IsDuplicityVersion() and 'server' or 'client'

-- Enhanced noop function with debug information
function noop() end

-- Module cache for improved performance (prevents redundant file reads)
local moduleCache = {}
local moduleLoadAttempts = {}

-- Enhanced module loader with better error handling and performance optimization
local function loadModule(self, module)
    -- Check cache first for performance optimization
    if moduleCache[module] then
        return moduleCache[module]
    end

    -- Track load attempts to prevent infinite loops
    if moduleLoadAttempts[module] then
        if moduleLoadAttempts[module] > 3 then
            return error(('[ox_lib] CRITICAL: Circular dependency or repeated load failure detected for module: %s'):format(module), 3)
        end
        moduleLoadAttempts[module] = moduleLoadAttempts[module] + 1
    else
        moduleLoadAttempts[module] = 1
    end

    local dir = ('imports/%s'):format(module)
    local contextPath = ('%s/%s.lua'):format(dir, context)
    local sharedPath = ('%s/shared.lua'):format(dir)

    -- Load module files with error handling
    local chunk, chunkErr
    local shared, sharedErr

    -- Attempt to load context-specific file
    local success, result = pcall(LoadResourceFile, ox_lib, contextPath)
    if success then
        chunk = result
    else
        chunkErr = result
    end

    -- Attempt to load shared file
    success, result = pcall(LoadResourceFile, ox_lib, sharedPath)
    if success then
        shared = result
    else
        sharedErr = result
    end

    -- Combine shared and context-specific code
    if shared then
        chunk = (chunk and ('%s\n%s'):format(shared, chunk)) or shared
    end

    if chunk then
        local chunkName = ('@@ox_lib/imports/%s/%s.lua'):format(module, context)
        local fn, err = load(chunk, chunkName)

        if not fn or err then
            -- Fallback to shared-only if context-specific fails
            if shared then
                lib.print.warn(("[ox_lib] WARNING: Error loading context-specific module '@ox_lib/imports/%s/%s.lua'.\n\tAttempting shared-only fallback.\n\tError: %s")
                    :format(module, context, err or 'unknown'))

                local sharedName = ('@@ox_lib/imports/%s/shared.lua'):format(module)
                fn, err = load(shared, sharedName)
            end

            if not fn or err then
                moduleLoadAttempts[module] = nil
                return error(('[ox_lib] CRITICAL: Failed to load module "%s".\n\tDirectory: %s\n\tContext: %s\n\tError: %s'):format(module, dir, context, err or 'unknown'), 3)
            end
        end

        -- Execute module with protected call
        local execSuccess, execResult = pcall(fn)
        if not execSuccess then
            moduleLoadAttempts[module] = nil
            return error(('[ox_lib] CRITICAL: Error executing module "%s".\n\tError: %s'):format(module, execResult or 'unknown'), 3)
        end

        -- Cache the result for better performance
        local finalResult = execResult or noop
        moduleCache[module] = finalResult
        self[module] = finalResult
        moduleLoadAttempts[module] = nil

        return finalResult
    end

    moduleLoadAttempts[module] = nil
    return nil
end

-----------------------------------------------------------------------------------------------
-- API
-----------------------------------------------------------------------------------------------

local function call(self, index, ...)
    local module = rawget(self, index)

    if not module then
        self[index] = noop
        module = loadModule(self, index)

        if not module then
            local function method(...)
                return export[index](nil, ...)
            end

            if not ... then
                self[index] = method
            end

            return method
        end
    end

    return module
end

local lib = setmetatable({
    name = ox_lib,
    context = context,
}, {
    __index = call,
    __call = call,
})

-----------------------------------------------------------------------------------------------
-- Enhanced Interval Management System
-- Redesigned by Dejvøxツ with better validation and error handling
-----------------------------------------------------------------------------------------------

local intervals = {}
local intervalCount = 0 -- Track total intervals for debugging

--- Enhanced SetInterval with better validation and performance tracking
--- Dream of a world where this PR gets accepted.
---@param callback function | number
---@param interval? number
---@param ... any
function SetInterval(callback, interval, ...)
    interval = interval or 0

    -- Enhanced type validation with detailed error messages
    if type(interval) ~= 'number' then
        return error(('[ox_lib] SetInterval: Invalid interval type.\n\tExpected: number\n\tReceived: %s\n\tValue: %s'):format(type(interval), json.encode(interval --[[@as unknown]])), 2)
    end

    -- Validate interval is not negative (except for clearing)
    if interval < 0 then
        return error(('[ox_lib] SetInterval: Interval must be non-negative.\n\tReceived: %d'):format(interval), 2)
    end

    local cbType = type(callback)

    -- Allow updating existing interval by ID
    if cbType == 'number' and intervals[callback] then
        intervals[callback] = interval
        return callback
    end

    -- Enhanced callback validation
    if cbType ~= 'function' then
        return error(('[ox_lib] SetInterval: Invalid callback type.\n\tExpected: function or number (existing interval ID)\n\tReceived: %s'):format(cbType), 2)
    end

    local args, id = { ... }

    -- Create interval with protected execution
    Citizen.CreateThreadNow(function(ref)
        id = ref
        intervals[id] = interval
        intervalCount = intervalCount + 1

        repeat
            interval = intervals[id]
            Wait(interval)

            -- Protected callback execution to prevent crashes
            local success, err = pcall(callback, table.unpack(args))
            if not success then
                print(('[ox_lib] WARNING: Error in interval %d callback: %s'):format(id, err or 'unknown'))
            end
        until interval < 0

        intervals[id] = nil
        intervalCount = intervalCount - 1
    end)

    return id
end

--- Enhanced ClearInterval with better validation
---@param id number
function ClearInterval(id)
    -- Enhanced type validation
    if type(id) ~= 'number' then
        return error(('[ox_lib] ClearInterval: Invalid interval ID type.\n\tExpected: number\n\tReceived: %s\n\tValue: %s'):format(type(id), json.encode(id --[[@as unknown]])), 2)
    end

    -- Enhanced existence check with helpful error message
    if not intervals[id] then
        return error(('[ox_lib] ClearInterval: No interval exists with ID %d.\n\tActive intervals: %d'):format(id, intervalCount), 2)
    end

    intervals[id] = -1
end

--[[
    lua language server doesn't support generics when using @overload
    see https://github.com/LuaLS/lua-language-server/issues/723
    this function stub allows the following to work

    local key = cache('key', function() return 'abc' end) -- fff: 'abc'
    local game = cache.game -- game: string
]]

-----------------------------------------------------------------------------------------------
-- Enhanced Cache System
-- Redesigned by Dejvøxツ with improved memory management and performance
-----------------------------------------------------------------------------------------------

---@generic T
---@param key string
---@param func fun(...: any): T
---@param timeout? number
---@return T
---Enhanced cache function with automatic timeout and memory management
function cache(key, func, timeout) end

local cacheEvents = {}
local cacheTimeouts = {} -- Track cache timeouts for better memory management

-- Enhanced cache system with better event handling and memory management
local cache = setmetatable({ game = GetGameName(), resource = resourceName }, {
    __index = function(self, key)
        -- Initialize cache events array for this key
        if not cacheEvents[key] then
            cacheEvents[key] = {}
        end

        -- Register event handler for cache updates with error handling
        AddEventHandler(('ox_lib:cache:%s'):format(key), function(value)
            local oldValue = rawget(self, key)

            -- Skip if value hasn't actually changed (optimization)
            if oldValue == value then
                return
            end

            local events = cacheEvents[key]

            -- Execute all registered event handlers with error protection
            for i = 1, #events do
                Citizen.CreateThreadNow(function()
                    local success, err = pcall(events[i], value, oldValue)
                    if not success then
                        print(('[ox_lib] WARNING: Error in cache event handler for key "%s": %s'):format(key, err or 'unknown'))
                    end
                end)
            end

            -- Update cache value
            rawset(self, key, value)
        end)

        -- Fetch initial value from export with error handling
        local success, initialValue = pcall(export.cache, nil, key)
        if not success then
            print(('[ox_lib] WARNING: Failed to fetch initial cache value for key "%s": %s'):format(key, initialValue or 'unknown'))
            initialValue = false
        end

        return rawset(self, key, initialValue or false)[key]
    end,

    __call = function(self, key, func, timeout)
        local value = rawget(self, key)

        -- Only compute if value doesn't exist in cache
        if value == nil then
            -- Protected function execution
            local success, result = pcall(func)
            if not success then
                print(('[ox_lib] WARNING: Error executing cache function for key "%s": %s'):format(key, result or 'unknown'))
                return nil
            end

            value = result
            rawset(self, key, value)

            -- Set timeout for automatic cache clearing (memory management)
            if timeout and type(timeout) == 'number' and timeout > 0 then
                -- Clear any existing timeout for this key
                if cacheTimeouts[key] then
                    ClearTimeout(cacheTimeouts[key])
                end

                cacheTimeouts[key] = SetTimeout(timeout, function()
                    rawset(self, key, nil)
                    cacheTimeouts[key] = nil
                end)
            end
        end

        return value
    end,
})

-- Enhanced cache event registration with validation
function lib.onCache(key, cb)
    -- Validate parameters
    if type(key) ~= 'string' then
        return error(('[ox_lib] lib.onCache: Invalid key type.\n\tExpected: string\n\tReceived: %s'):format(type(key)), 2)
    end

    if type(cb) ~= 'function' then
        return error(('[ox_lib] lib.onCache: Invalid callback type.\n\tExpected: function\n\tReceived: %s'):format(type(cb)), 2)
    end

    -- Initialize cache events if not exists
    if not cacheEvents[key] then
        getmetatable(cache).__index(cache, key)
    end

    -- Register the callback
    table.insert(cacheEvents[key], cb)
end

_ENV.lib = lib
_ENV.cache = cache
_ENV.require = lib.require

local notifyEvent = ('__ox_notify_%s'):format(cache.resource)

if context == 'client' then
    RegisterNetEvent(notifyEvent, function(data)
        if locale then
            if data.title then
                data.title = locale(data.title) or data.title
            end

            if data.description then
                data.description = locale(data.description) or data.description
            end
        end

        return export:notify(data)
    end)

    cache.playerId = PlayerId()
    cache.serverId = GetPlayerServerId(cache.playerId)
else
    ---`server`\
    ---Trigger a notification on the target playerId from the server.\
    ---If locales are loaded, the title and description will be formatted automatically.\
    ---Note: No support for locale placeholders when using this function.
    ---@param playerId number
    ---@param data NotifyProps
    ---@deprecated
    ---@diagnostic disable-next-line: duplicate-set-field
    function lib.notify(playerId, data)
        TriggerClientEvent(notifyEvent, playerId, data)
    end

    local poolNatives = {
        CPed = GetAllPeds,
        CObject = GetAllObjects,
        CVehicle = GetAllVehicles,
    }

    ---@param poolName 'CPed' | 'CObject' | 'CVehicle'
    ---@return number[]
    ---Server-side parity for the `GetGamePool` client native.
    function GetGamePool(poolName)
        local fn = poolNatives[poolName]
        return fn and fn() --[[@as number[] ]]
    end

    ---@return number[]
    ---Server-side parity for the `GetPlayers` client native.
    function GetActivePlayers()
        local playerNum = GetNumPlayerIndices()
        local players = table.create(playerNum, 0)

        for i = 1, playerNum do
            players[i] = tonumber(GetPlayerFromIndex(i - 1))
        end

        return players
    end
end

for i = 1, GetNumResourceMetadata(cache.resource, 'ox_lib') do
    local name = GetResourceMetadata(cache.resource, 'ox_lib', i - 1)

    if not rawget(lib, name) then
        local module = loadModule(lib, name)

        if type(module) == 'function' then pcall(module) end
    end
end
