--[[
    ═══════════════════════════════════════════════════════════════
    ox_lib - Enhanced FiveM Library
    ═══════════════════════════════════════════════════════════════
    Original Author: Overextended
    Redesigned by: DJV SCRIPTS|Dejvøxツ

    A comprehensive library of shared functions and utilities
    for FiveM and RedM resources with enhanced performance,
    error handling, and developer experience.
    ═══════════════════════════════════════════════════════════════
]]

-- FiveM Configuration
fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
lua54 'yes'
games { 'rdr3', 'gta5' }
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

-- Resource Metadata
name 'ox_lib'
author 'Overextended'
version '3.30.6-redesigned'
license 'LGPL-3.0-or-later'
repository 'https://github.com/overextended/ox_lib'
description 'A library of shared functions to utilise in other resources. Enhanced by Dejvøxツ with improved error handling, performance optimizations, and better developer experience.'

-- Server Requirements
dependencies {
    '/server:7290',  -- Minimum server version
    '/onesync',      -- OneSync required
}

-- User Interface
ui_page 'web/build/index.html'

-----------------------------------------------------------------------------------------------
-- Files Configuration
-- Enhanced organization for better maintainability
-----------------------------------------------------------------------------------------------

files {
    -- Core initialization files
    'init.lua',
    'resource/settings.lua',

    -- Import modules (client & shared)
    'imports/**/client.lua',
    'imports/**/shared.lua',

    -- Web UI assets (Enhanced by Dejvøxツ)
    'web/build/index.html',
    'web/build/**/*',
    'web/build/assets/dejvox-theme.css',  -- Custom theme by Dejvøxツ
    'web/build/DESIGN_SHOWCASE.html',     -- Visual redesign showcase

    -- Localization files
    'locales/*.json',
}

-----------------------------------------------------------------------------------------------
-- Shared Scripts
-- Loaded on both client and server
-----------------------------------------------------------------------------------------------

-- Core initialization (must be loaded first)
shared_script 'resource/init.lua'

-- Shared modules
shared_scripts {
    'resource/**/shared.lua',
    -- 'resource/**/shared/*.lua'  -- Nested shared modules (disabled)
}

-----------------------------------------------------------------------------------------------
-- Client Scripts
-- Loaded only on client side
-----------------------------------------------------------------------------------------------

client_scripts {
    'resource/**/client.lua',     -- Main client modules
    'resource/**/client/*.lua'    -- Nested client modules
}

-----------------------------------------------------------------------------------------------
-- Server Scripts
-- Loaded only on server side
-----------------------------------------------------------------------------------------------

server_scripts {
    -- Priority server imports (loaded first)
    'imports/callback/server.lua',
    'imports/getFilesInDirectory/server.lua',

    -- Server modules
    'resource/**/server.lua',     -- Main server modules
    'resource/**/server/*.lua',   -- Nested server modules
}
