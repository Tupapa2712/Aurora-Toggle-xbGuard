scriptTitle = "Toggle xbGuard / Stealth Servers"
scriptAuthor = "Tupapa2712"
scriptVersion = 2
scriptDescription = "Finds any stealth server plugin (plugin1..plugin5) in Hdd1:\\launch.ini, disables it (Offline) and restores exactly the same slot later. All other plugins are preserved."
scriptPermissions = { "filesystem" }

-- Path configuration
local INI_PATH      = "Hdd1:\\launch.ini"
local STATE_PATH    = "Hdd1:\\toggle_stealth_state.ini"   -- remembers the slots we disabled
local BACKUP_PATH   = "Hdd1:\\launch.ini.bak"             -- first backup only, never overwritten
local DEFAULT_SERVER = "Hdd:\\Servidores\\xbGuard.xex"    -- fallback if there is no saved state

-- Network flags applied under [Settings]:
--   servers ON  (Online)  -> liveblock=false, livestrong=false, fakelive=false, sockpatch=true
--   servers OFF (Offline) -> liveblock=true,  livestrong=false, fakelive=false
local MANAGE_NETWORK_SETTINGS = true

-- Any plugin value containing one of these words is treated as a stealth server.
local SERVER_KEYS = { "xbguard", "proto", "infinity", "xbonline", "honline",
                      "ninja", "xbls", "stealth", "cipher", "xbnetwork", "tethered" }

local function splitLines(text)
    local lines = {}
    local pos = 1
    while pos <= #text do
        local s, e = text:find("\r?\n", pos)
        if s then
            table.insert(lines, { text = text:sub(pos, s - 1), eol = text:sub(s, e) })
            pos = e + 1
        else
            table.insert(lines, { text = text:sub(pos), eol = "" })
            break
        end
    end
    return lines
end

local function joinLines(lines)
    local out = {}
    for i = 1, #lines do
        out[i] = lines[i].text .. lines[i].eol
    end
    return table.concat(out)
end

local function trim(s)
    return (s or ""):match("^%s*(.-)%s*$")
end

local function toAuroraPath(dashlaunchPath)
    return (dashlaunchPath:gsub("^[hH][dD][dD]:\\", "Hdd1:\\", 1))
end

local function isServerValue(val)
    local v = (val or ""):lower()
    if v == "" then return false end
    for _, key in ipairs(SERVER_KEYS) do
        if v:find(key, 1, true) then return true end
    end
    return false
end

local function parseSlot(trimmedLine)
    local key, num, val = trimmedLine:match("^([Pp][Ll][Uu][Gg][Ii][Nn]([1-5]))%s*=%s*(.-)%s*$")
    if not key then return nil end
    return key:lower(), tonumber(num), trim(val)
end

-- Returns a list with every active stealth plugin: { index, slot, value }
local function findActiveServers(lines)
    local found = {}
    local section = ""
    for i, item in ipairs(lines) do
        local t = trim(item.text)
        local sec = t:match("^%[([^%]]+)%]$")
        if sec then
            section = sec:lower()
        elseif section == "plugins" and t ~= "" and t:sub(1, 1) ~= ";" and t:sub(1, 1) ~= "#" then
            local slot, num, val = parseSlot(t)
            if slot and isServerValue(val) then
                table.insert(found, { index = i, slot = slot, value = val })
            end
        end
    end
    return found
end

local function statusText(active)
    if #active == 0 then
        return "Stealth servers: DISABLED (Offline)"
    end
    local parts = {}
    for _, s in ipairs(active) do
        table.insert(parts, s.slot .. " = " .. s.value)
    end
    return "Stealth servers: ENABLED\n  " .. table.concat(parts, "\n  ")
end

local function saveState(active)
    local out = { "[StealthState]", "version = 2" }
    for _, s in ipairs(active) do
        table.insert(out, s.slot .. " = " .. s.value)
    end
    return FileSystem.WriteFile(STATE_PATH, table.concat(out, "\r\n") .. "\r\n") ~= false
end

-- Reads the remembered slots.  Returns a list { slot, value }.
local function loadState()
    local saved = {}
    if not FileSystem.FileExists(STATE_PATH) then return saved end
    local content = FileSystem.ReadFile(STATE_PATH)
    if not content then return saved end
    local section = ""
    for _, item in ipairs(splitLines(content)) do
        local t = trim(item.text)
        local sec = t:match("^%[([^%]]+)%]$")
        if sec then
            section = sec:lower()
        elseif section == "stealthstate" and t ~= "" and t:sub(1, 1) ~= ";" and t:sub(1, 1) ~= "#" then
            local slot, num, val = parseSlot(t)
            if slot and val and val ~= "" then
                table.insert(saved, { slot = slot, value = val })
            end
        end
    end
    return saved
end

local function updateNetworkSettings(lines, map)
    if not MANAGE_NETWORK_SETTINGS or not map then return end
    local section = ""
    for _, item in ipairs(lines) do
        local t = trim(item.text)
        local sec = t:match("^%[([^%]]+)%]$")
        if sec then
            section = sec:lower()
        elseif section == "settings" and t ~= "" and t:sub(1, 1) ~= ";" and t:sub(1, 1) ~= "#" then
            local key = t:match("^([%a_]+)%s*=")
            if key then
                local k = key:lower()
                if map[k] ~= nil then
                    item.text = k .. " = " .. map[k]
                end
            end
        end
    end
end

-- Compatibilidad con el marcador de la v3 interna: ;TOGGLE_XBGUARD_SLOT=pluginN
local function markerSlot(lines)
    for _, item in ipairs(lines) do
        local t = trim(item.text)
        local s = t:match("^;TOGGLE_XBGUARD_SLOT=([Pp][Ll][Uu][Gg][Ii][Nn][1-5])$")
        if s then return s:lower() end
    end
    return nil
end

local function findLineBySlot(lines, slot)
    local section = ""
    for i, item in ipairs(lines) do
        local t = trim(item.text)
        local sec = t:match("^%[([^%]]+)%]$")
        if sec then
            section = sec:lower()
        elseif section == "plugins" and t ~= "" and t:sub(1, 1) ~= ";" and t:sub(1, 1) ~= "#" then
            local s, num, val = parseSlot(t)
            if s == slot then return i, val end
        end
    end
    return nil, nil
end

-- Disable every active server: remember its slot, then leave the slot empty.
local function disableServers(lines, active)
    if not saveState(active) then
        return false, "Could not write " .. STATE_PATH
    end
    for _, s in ipairs(active) do
        lines[s.index].text = s.slot .. " ="
    end
    updateNetworkSettings(lines, {
        liveblock  = "true",
        livestrong = "false",
        fakelive   = "false",
    })
    return true, nil
end

-- Restore the remembered slots, or use DEFAULT_SERVER in the first free slot.
local function enableServers(lines)
    local saved = loadState()
    if #saved == 0 then
        -- Primero el marcador de la v3 interna; si no, el primer slot libre.
        local freeSlot = markerSlot(lines)
        if not freeSlot then
            for n = 1, 5 do
                local slot = "plugin" .. n
                local idx, val = findLineBySlot(lines, slot)
                if idx and (val == nil or val == "") then
                    freeSlot = slot
                    break
                end
            end
        end
        if not freeSlot then
            return false, "No free plugin slot (plugin1..plugin5) to enable the server."
        end
        if not FileSystem.FileExists(toAuroraPath(DEFAULT_SERVER)) then
            return false, "Could not find:\n" .. toAuroraPath(DEFAULT_SERVER) ..
                "\n\nDisable the server once with this script or set DEFAULT_SERVER in Main.lua."
        end
        saved = { { slot = freeSlot, value = DEFAULT_SERVER } }
    end

    for _, s in ipairs(saved) do
        local idx, val = findLineBySlot(lines, s.slot)
        if not idx then
            return false, "Could not find " .. s.slot .. " under [Plugins]."
        end
        if val ~= nil and val ~= "" and not isServerValue(val) then
            return false, s.slot .. " is now used by another plugin:\n" .. val
        end
        lines[idx].text = s.slot .. " = " .. s.value
    end

    updateNetworkSettings(lines, {
        liveblock  = "false",
        livestrong = "false",
        fakelive   = "false",
        sockpatch  = "true",
    })
    return true, nil
end

function main()
    if not FileSystem.FileExists(INI_PATH) then
        Script.ShowMessageBox("Error", "Could not find " .. INI_PATH, "OK")
        return
    end

    local content = FileSystem.ReadFile(INI_PATH)
    if not content or content == "" then
        Script.ShowMessageBox("Error", "Could not read " .. INI_PATH, "OK")
        return
    end

    local lines = splitLines(content)
    local active = findActiveServers(lines)
    local isEnabled = (#active > 0)

    local promptMsg = "Current status:\n" .. statusText(active) .. "\n\n"
    if isEnabled then
        promptMsg = promptMsg .. "Disable ALL detected stealth servers? Their slot and path are saved so you can enable them again later. Your other plugins are not touched."
    else
        promptMsg = promptMsg .. "Enable the saved stealth servers again in their original slots?"
    end

    local choice = Script.ShowMessageBox(
        "Toggle Stealth Servers",
        promptMsg,
        isEnabled and "Disable (Offline)" or "Enable (Online)",
        "Cancel"
    )

    if not choice or choice.Canceled or choice.Button ~= 1 then
        return
    end

    -- First run: keep one untouched copy of launch.ini.
    if not FileSystem.FileExists(BACKUP_PATH) then
        FileSystem.WriteFile(BACKUP_PATH, content)
    end

    local ok, errMsg
    local statusMsg
    if isEnabled then
        ok, errMsg = disableServers(lines, active)
        local savedList = {}
        for _, s in ipairs(active) do
            table.insert(savedList, "  " .. s.slot .. " = " .. s.value)
        end
        statusMsg = "Stealth servers DISABLED (Offline).\n\nSaved for later:\n" .. table.concat(savedList, "\n") ..
                    "\n\nliveblock = true (Aurora cover downloads stay active).\n\nYour console will reboot to apply changes."
    else
        ok, errMsg = enableServers(lines)
        statusMsg = "Stealth servers ENABLED (Online).\n\nliveblock = false, sockpatch = true.\n\nYour console will reboot to apply changes."
    end

    if not ok then
        Script.ShowMessageBox("Error", errMsg or "Could not update launch.ini", "OK")
        return
    end

    if FileSystem.WriteFile(INI_PATH, joinLines(lines)) == false then
        Script.ShowMessageBox("Error", "Could not save " .. INI_PATH, "OK")
        return
    end

    local ret = Script.ShowMessageBox("Toggle Stealth Servers", statusMsg, "Reboot now", "Later")
    if ret and not ret.Canceled and ret.Button == 1 then
        if Aurora.Reboot then
            Aurora.Reboot()
        else
            Aurora.Restart()
        end
    end
end
