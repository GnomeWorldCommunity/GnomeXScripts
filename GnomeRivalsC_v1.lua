--[[
    GnomeRivalsC v5.0 — rewrite (Part 1/3: core)
    Xeno Executor | Key: GnomeR582GWC-dd5
    Hotkeys: RightShift menu | RightCtrl ESP | RMB/Q aim | V mark | B clear | N noclip
]]

local DEBUG = false
local function log(...) if DEBUG then print("[GnomeRivalsC]", ...) end end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local HS         = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local LP         = Players.LocalPlayer


local UNLOAD_KEY = "\0\0\0\0unload"
if getgenv()[UNLOAD_KEY] then pcall(getgenv()[UNLOAD_KEY]) end

local Cam = workspace:FindFirstChild("Camera") or workspace.CurrentCamera
if not Cam then
    local ok, c = pcall(function() return workspace:WaitForChild("Camera", 5) end)
    Cam = ok and c or workspace.CurrentCamera
end


local HAS_DRAWING = false
pcall(function()
    local t = Drawing.new("Square")
    HAS_DRAWING = t ~= nil
    if t then t:Remove() end
end)
if not HAS_DRAWING then
    warn("[GnomeRivalsC] No Drawing API — abort")
    return
end

local mousemoverel = getgenv().mousemoverel or mousemoverel
local HAS_MOUSEMOVE = type(mousemoverel) == "function"

local HAS_FS = false
pcall(function()
    if type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" then
        HAS_FS = true
    end
end)

local CAPS = {
    drawing   = HAS_DRAWING,
    mousemove = HAS_MOUSEMOVE,
    fs        = HAS_FS,
    vim       = pcall(function() return game:GetService("VirtualInputManager") end),
    vu        = pcall(function() return game:GetService("VirtualUser") end),
    gc        = pcall(getgc),
    hook      = pcall(getrawmetatable, game),
    silent    = pcall(function() return getnamecallmethod end),
}


local VALID_KEY = "GnomeR582GWC-dd5"
local KEY_FILE  = "GnomeRivalsC_key.txt"
local KEY_OK    = false

local function readKey()
    if not HAS_FS then return nil end
    local ok, exists = pcall(isfile, KEY_FILE)
    if not ok or not exists then return nil end
    local ok2, raw = pcall(readfile, KEY_FILE)
    if not ok2 or not raw then return nil end
    return (raw:gsub("%s+", ""))
end

local function saveKey(k)
    if not HAS_FS then return false end
    return pcall(writefile, KEY_FILE, k)
end

local function guiParent()
    local ok, h = pcall(gethui)
    if ok and h then return h end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local function promptKey()
    local kg = Instance.new("ScreenGui")
    kg.Name = "GnomeRivalsC_Key"
    kg.ResetOnSpawn = false
    kg.IgnoreGuiInset = true
    kg.DisplayOrder = 1000
    kg.Parent = guiParent()

    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(320, 160)
    f.Position = UDim2.new(0.5, -160, 0.5, -80)
    f.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    f.BorderSizePixel = 0
    f.Parent = kg
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(0, 210, 255); st.Thickness = 1; st.Transparency = 0.3; st.Parent = f

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 0, 30)
    t.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    t.BorderSizePixel = 0
    t.Text = "  GNOME RIVALS C — KEY"
    t.TextColor3 = Color3.fromRGB(0, 210, 255)
    t.TextSize = 13
    t.Font = Enum.Font.GothamBold
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = f
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 8); tc.Parent = t

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -24, 0, 32)
    box.Position = UDim2.fromOffset(12, 50)
    box.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    box.BorderSizePixel = 0
    box.Text = ""
    box.PlaceholderText = "GnomeR582GWC-dd5"
    box.TextColor3 = Color3.fromRGB(230, 230, 230)
    box.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
    box.Font = Enum.Font.Gotham
    box.TextSize = 13
    box.ClearTextOnFocus = false
    box.Parent = f
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = box

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -24, 0, 30)
    btn.Position = UDim2.fromOffset(12, 92)
    btn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    btn.BorderSizePixel = 0
    btn.Text = "ACTIVATE"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = f
    local bcc = Instance.new("UICorner"); bcc.CornerRadius = UDim.new(0, 6); bcc.Parent = btn

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -24, 0, 20)
    msg.Position = UDim2.fromOffset(12, 128)
    msg.BackgroundTransparency = 1
    msg.Text = ""
    msg.TextColor3 = Color3.fromRGB(255, 80, 80)
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 11
    msg.Parent = f

    local done = false
    btn.MouseButton1Click:Connect(function()
        local entered = (box.Text or ""):gsub("%s+", "")
        if entered == VALID_KEY then
            saveKey(entered)
            KEY_OK = true
            done = true
            pcall(function() kg:Destroy() end)
            log("key accepted & saved")
        else
            msg.Text = "Invalid key"
            box.Text = ""
        end
    end)
    box.FocusLost:Connect(function(enter)
        if enter then btn:Fire("MouseButton1Click") end
    end)
    return function() return done end
end

local savedKey = readKey()
if savedKey and savedKey == VALID_KEY then
    KEY_OK = true
    log("key loaded")
elseif HAS_FS then
    local isDone = promptKey()
    local t0 = tick()
    while not isDone() and (tick() - t0) < 300 do task.wait(0.1) end
    if not KEY_OK then warn("[GnomeRivalsC] key not entered"); return end
else
    KEY_OK = true
end


local CONFIG_FILE = "GnomeRivalsC_config.json"

local CFG = {
    enabled   = true,
    boxes     = true,
    names     = true,
    distance  = true,
    health    = true,
    tracers   = false,
    weaponESP = false,
    arrows    = false,
    hideDead  = true,
    maxDist   = 800,
    color     = Color3.fromRGB(0, 210, 255),
    teamColor = true,
    allyDist  = 15,
    speed = { enabled = false, value = 60 },
    fovOverride = { enabled = false, value = 120 },
    ui = { x = 60, y = 60, tab = "visuals", open = true },
    aim = {
        enabled    = true,
        speed      = 50,
        fov        = 250,
        sens       = 150,
        mode       = "auto",
        wallCheck  = true,
        prediction = false,
        circle     = true,
        autoFire   = true,
        click      = "auto",
        sniperMode = false,
        closest    = false,
        instant    = false,
        fovUnlim   = false,
        always360  = false,
        sniperDelay = 0.15,
        sniperFov  = 30,
        sniperOnly = true,
        wallbang   = false,
        autoReload = true,
        silentAim  = false,
        silentFOV  = 200,
        spinbot    = false,
        spinSpeed  = 30,
        aimKey     = "RMB",
        triggerBot = true,
        triggerFOV = 2.5,
        triggerDelay = 0.0,
    },
    weapon = {
        instantReload = false,
        noShootCooldown = false,
        rapidFire = false,
        noRecoil = false,
        noSpread = false,
        instantEquip = false,
        infiniteAmmo = false,
        autoHeal = false,
        autoHealHP = 35,
        removeCooldowns = false,
    },
    movement = {
        autoBHop = false,
        jumpBoost = false,
        jumpPower = 50,
        infiniteJump = false,
    },
    noclip = { enabled = false, key = "N" },
    hitbox = {
        enemy = { enabled = false, size = 3, transparency = 0.7 },
        self  = { enabled = false, size = 0.5, transparency = 0 },
    },
    katana = { enabled = false, range = 15, key = "F" },
}

local function deepCopy(t)
    local r = {}
    for k, v in pairs(t) do
        if type(v) == "table" then r[k] = deepCopy(v) else r[k] = v end
    end
    return r
end

local function serialize()
    local out = deepCopy(CFG)
    out.color = nil
    return out
end

local function applyLoaded(t)
    if type(t) ~= "table" then return end
    local function sb(d, s, k) if type(s[k]) == "boolean" then d[k] = s[k] end end
    local function sn(d, s, k) if type(s[k]) == "number" then d[k] = s[k] end end
    local function ss(d, s, k) if type(s[k]) == "string" then d[k] = s[k] end end
    for _, k in ipairs({"enabled","boxes","names","distance","health","tracers",
        "weaponESP","arrows","hideDead","teamColor"}) do sb(CFG, t, k) end
    sn(CFG, t, "maxDist"); sn(CFG, t, "allyDist")
    if type(t.ui) == "table" then
        sn(CFG.ui, t.ui, "x"); sn(CFG.ui, t.ui, "y")
        ss(CFG.ui, t.ui, "tab"); sb(CFG.ui, t.ui, "open")
    end
    if type(t.speed) == "table" then sb(CFG.speed, t.speed, "enabled"); sn(CFG.speed, t.speed, "value") end
    if type(t.fovOverride) == "table" then sb(CFG.fovOverride, t.fovOverride, "enabled"); sn(CFG.fovOverride, t.fovOverride, "value") end
    if type(t.aim) == "table" then
        local a = t.aim
        for _, k in ipairs({"enabled","wallCheck","prediction","circle","autoFire",
            "sniperMode","closest","instant","fovUnlim","always360","sniperOnly","wallbang",
            "autoReload","silentAim","spinbot","triggerBot"}) do sb(CFG.aim, a, k) end
        for _, k in ipairs({"speed","fov","sens","sniperDelay","sniperFov","silentFOV",
            "spinSpeed","triggerFOV","triggerDelay"}) do sn(CFG.aim, a, k) end
        for _, k in ipairs({"mode","click","aimKey"}) do ss(CFG.aim, a, k) end
    end
    if type(t.weapon) == "table" then
        local w = t.weapon
        for _, k in ipairs({"instantReload","noShootCooldown","rapidFire","noRecoil","noSpread",
            "instantEquip","infiniteAmmo","autoHeal","removeCooldowns"}) do sb(CFG.weapon, w, k) end
        sn(CFG.weapon, w, "autoHealHP")
    end
    if type(t.movement) == "table" then
        local m = t.movement
        for _, k in ipairs({"autoBHop","jumpBoost","infiniteJump"}) do sb(CFG.movement, m, k) end
        sn(CFG.movement, m, "jumpPower")
    end
    if type(t.noclip) == "table" then sb(CFG.noclip, t.noclip, "enabled"); ss(CFG.noclip, t.noclip, "key") end
    if type(t.hitbox) == "table" then
        if type(t.hitbox.enemy) == "table" then
            sb(CFG.hitbox.enemy, t.hitbox.enemy, "enabled")
            sn(CFG.hitbox.enemy, t.hitbox.enemy, "size")
            sn(CFG.hitbox.enemy, t.hitbox.enemy, "transparency")
        end
        if type(t.hitbox.self) == "table" then
            sb(CFG.hitbox.self, t.hitbox.self, "enabled")
            sn(CFG.hitbox.self, t.hitbox.self, "size")
            sn(CFG.hitbox.self, t.hitbox.self, "transparency")
        end
    end
    if type(t.katana) == "table" then
        sb(CFG.katana, t.katana, "enabled")
        sn(CFG.katana, t.katana, "range")
        ss(CFG.katana, t.katana, "key")
    end
end

local function saveConfig(silent)
    if not HAS_FS then return false end
    local ok, json = pcall(function() return HS:JSONEncode(serialize()) end)
    if not ok or not json then return false end
    local ok2 = pcall(writefile, CONFIG_FILE, json)
    if not ok2 then return false end
    if not silent then log("config saved") end
    return true
end

local function loadConfig(silent)
    if not HAS_FS then return false end
    local ok, exists = pcall(isfile, CONFIG_FILE)
    if not ok or not exists then return false end
    local ok2, raw = pcall(readfile, CONFIG_FILE)
    if not ok2 or not raw then return false end
    local ok3, tbl = pcall(function() return HS:JSONDecode(raw) end)
    if not ok3 or type(tbl) ~= "table" then return false end
    applyLoaded(tbl)
    if not silent then log("config loaded") end
    return true
end


local tracked, conns = {}, {}
local rmbDown = false
local activeHead = nil
local candCount = 0
local aimMode = "cframe"
local aiming = false
local lastDt = 1/60
local savedCamType = nil
local fireActive = false
local fireCheck = 0
local btnDown = false
local fireCount = 0
local fireLast = 0
local forced = {}
local plrTeam = {}
local myTeam = nil
local colorMode = false
local teamSource = "spawn"
local teamClock = 0
local mySpawn = nil
local spawnPos = {}
local spawnTeam = {}
local clusterValid = false
local origSizes = {}
local aimLostTimer = 0
local headHoldTimer = 0
local lastTargetPlr = nil
local teamCache = {}
local visCache = {}
local bboxCache = {}
local vpCache = { t = 0, vp = Vector2.new(1920, 1080) }
local sniperTimer = 0
local triggerTimer = 0
local spinClock = 0
local weaponClock = 0
local healClock = 0
local katanaClock = 0
local hitboxClock = 0
local gcCache = {}
local gcScanned = false
local lastRescan = 0


local gui, frame
local applyMode, stopAim, rescanSpawns, dumpTeams, rebuildSpawnTeam, rebuildClicker
local noclipStart, noclipStop, restoreHitboxes, reloadPlayers
local installSilentAim, removeSilentAim, installHook, removeHook
local refreshTeams, recordSpawn, classifySpawn, isTeammate
local validHead, aimPos, fireRelease, fireTick
local screenBox, project, isVisible, bestTarget, pickTarget
local applyWeaponMods, hasAnyWeaponMod, ensureScan, scanGC, setCached

local SCAN_FIELDS = {
    "ShootRecoil", "ShootSpread", "ShootCooldown", "ShootBurstCooldown",
    "ReloadTime", "ReloadDuration", "EquipTime", "EquipCooldown",
    "AttackCooldown", "SwingCooldown", "MeleeCooldown",
    "DashCooldown", "SpinCooldown", "AbilityCooldown", "Cooldown", "CooldownTime",
    "Ammo", "MaxAmmo", "FireRate",
    "ShootDelay", "FireDelay", "Recoil", "Spread",
}

function scanGC()
    for k in pairs(gcCache) do gcCache[k] = nil end
    local found = 0
    local ok, gc = pcall(function() return getgc(true) end)
    if not ok or type(gc) ~= "table" then gcScanned = false; return 0 end
    for _, obj in pairs(gc) do
        if type(obj) == "table" and not obj.ClassName then
            for _, field in ipairs(SCAN_FIELDS) do
                local okr, v = pcall(rawget, obj, field)
                if okr and v ~= nil then
                    local list = gcCache[field]
                    if not list then list = {}; gcCache[field] = list end
                    list[#list + 1] = obj
                    found = found + 1
                end
            end
        end
    end
    gcScanned = true
    return found
end

function setCached(field, value)
    local list = gcCache[field]
    if not list then return 0 end
    local n = 0
    for _, tbl in ipairs(list) do
        if type(tbl) == "table" then
            local ok = pcall(function() tbl[field] = value end)
            if ok then n = n + 1 end
        end
    end
    return n
end

function hasAnyWeaponMod()
    local w = CFG.weapon
    return w.instantReload or w.noShootCooldown or w.rapidFire or w.noRecoil
        or w.noSpread or w.instantEquip or w.infiniteAmmo or w.removeCooldowns
end

function applyWeaponMods()
    if not gcScanned then return end
    if not hasAnyWeaponMod() then return end
    if CFG.weapon.noRecoil then setCached("ShootRecoil", 0) end
    if CFG.weapon.noSpread then setCached("ShootSpread", 0) end
    if CFG.weapon.noShootCooldown then
        setCached("ShootCooldown", 0.001); setCached("AttackCooldown", 0.001)
    end
    if CFG.weapon.rapidFire then
        setCached("ShootCooldown", 0.001); setCached("ShootBurstCooldown", 0.001)
        setCached("AttackCooldown", 0.001); setCached("FireRate", 999)
    end
    if CFG.weapon.instantReload then setCached("ReloadTime", 0); setCached("ReloadDuration", 0) end
    if CFG.weapon.instantEquip then setCached("EquipTime", 0); setCached("EquipCooldown", 0) end
    if CFG.weapon.infiniteAmmo then setCached("Ammo", 999); setCached("MaxAmmo", 999) end
    if CFG.weapon.removeCooldowns then
        setCached("DashCooldown", 0); setCached("SpinCooldown", 0)
        setCached("AbilityCooldown", 0); setCached("Cooldown", 0)
        setCached("CooldownTime", 0); setCached("SwingCooldown", 0.001)
        setCached("MeleeCooldown", 0.001)
    end
end


function ensureScan(force)
    if not force and gcScanned and next(gcCache) ~= nil then return end
    local now = tick()
    if not force and now - lastRescan < 3 then return end
    lastRescan = now
    scanGC()
end


local function mk(class, props)
    local d = Drawing.new(class)
    for k, v in pairs(props) do d[k] = v end
    return d
end
local function kill(d)
    if d then pcall(function() d.Visible = false; d:Remove() end) end
end


local function recFor(plr)
    local r = tracked[plr]
    if r then return r end
    r = { conns = {} }
    tracked[plr] = r
    return r
end

local function ensure(rec)
    if rec.box then return true end
    local ok = pcall(function()
        rec.box    = mk("Square", {Thickness = 1, Filled = false, Visible = false})
        rec.hbg    = mk("Line",   {Thickness = 4, Visible = false})
        rec.hfill  = mk("Line",   {Thickness = 4, Visible = false})
        rec.name   = mk("Text",   {Size = 13, Center = true, Outline = true, Visible = false})
        rec.dist   = mk("Text",   {Size = 12, Center = true, Outline = true, Visible = false})
        rec.trace  = mk("Line",   {Thickness = 1, Visible = false})
        rec.weapon = mk("Text",   {Size = 11, Center = true, Outline = true, Visible = false})
        rec.arrow  = mk("Triangle", {Thickness = 2, Filled = true, Visible = false})
    end)
    return ok and rec.box ~= nil
end

local function hide(rec)
    for _, k in ipairs({"box","hbg","hfill","name","dist","trace","weapon","arrow"}) do
        local d = rec[k]
        if d then d.Visible = false end
    end
end

local function destroy(rec)
    for _, k in ipairs({"box","hbg","hfill","name","dist","trace","weapon","arrow"}) do
        kill(rec[k])
        rec[k] = nil
    end
end

function project(v3)
    local sp = Cam:WorldToViewportPoint(v3)
    if sp.Z <= 0 then return nil end
    return Vector2.new(sp.X, sp.Y)
end


function screenBox(char, plr)
    if not char or not char.Parent then return nil end
    local head = char:FindFirstChild("Head")
    local hrp  = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    if not head or not hrp then return nil end

    local ph = Cam:WorldToViewportPoint(head.Position)
    local pf = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0)) 
    if ph.Z <= 0 and pf.Z <= 0 then return nil end

    local topX, topY, botX, botY
    if ph.Z > 0 then topX, topY = ph.X, ph.Y end
    if pf.Z > 0 then botX, botY = pf.X, pf.Y end
    if not topX or not botX then return nil end

    
    local height = math.abs(botY - topY)
    if height < 4 then return nil end

    
    local w = height * 0.55
    local cx = (topX + botX) * 0.5
    local minX = cx - w * 0.5
    local maxX = cx + w * 0.5
    local minY = math.min(topY, botY) - height * 0.08
    local maxY = math.max(topY, botY) + height * 0.05

    return Vector2.new(minX, minY), Vector2.new(maxX, maxY)
end


local TEAM_KEYS = {"Team","TeamId","TeamName","TeamIndex","TeamNumber","team","teamId","teamName","teamIndex"}
local TEAM_CHILDREN = {"Team","TeamId","TeamName","TeamIndex"}
local LS_NAMES = {"Team","TeamName","Squad","Side","Faction"}

local function probe(inst)
    if not inst then return nil end
    for _, k in ipairs(TEAM_KEYS) do
        local ok, v = pcall(function() return inst:GetAttribute(k) end)
        if ok and v ~= nil then return tostring(v) end
    end
    for _, n in ipairs(TEAM_CHILDREN) do
        local c = inst:FindFirstChild(n)
        if c and c:IsA("ValueBase") then return tostring(c.Value) end
    end
    return nil
end

local function rawTeam(plr)
    local t = plr.Team
    if t then return "team:" .. t.Name end
    local ls = plr:FindFirstChild("leaderstats")
    if ls then
        for _, n in ipairs(LS_NAMES) do
            local v = ls:FindFirstChild(n)
            if v and v:IsA("ValueBase") then return "ls:" .. tostring(v.Value) end
        end
    end
    local a = probe(plr); if a then return "attr:" .. a end
    local b = probe(plr.Character); if b then return "char:" .. b end
    return nil
end

function rebuildSpawnTeam()
    spawnTeam = {}; clusterValid = false
    if not mySpawn then return end
    local list = {}
    for p, pos in pairs(spawnPos) do
        if p ~= LP then list[#list + 1] = {plr = p, d = (pos - mySpawn).Magnitude} end
    end
    if #list < 2 then return end
    table.sort(list, function(a, b) return a.d < b.d end)
    local half = math.max(1, math.floor(#list / 2))
    local cut, bestGap = #list, 0
    for i = 1, half - 1 do
        local g = list[i + 1].d - list[i].d
        if g > bestGap then bestGap, cut = g, i end
    end
    if bestGap < CFG.allyDist * 0.75 then cut = #list end
    for i = 1, math.min(cut, #list) do
        if list[i].d <= CFG.allyDist then spawnTeam[list[i].plr] = true end
    end
    clusterValid = true
end

function recordSpawn(plr)
    task.spawn(function()
        local char = plr.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 3)
        if not hrp then return end
        task.wait(0.4)
        if plr.Character ~= char then return end
        spawnPos[plr] = hrp.Position
        pcall(rebuildSpawnTeam)
    end)
end

function rescanSpawns()
    spawnPos = {}; spawnTeam = {}; clusterValid = false; mySpawn = nil
    task.spawn(function()
        local char = LP.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 3)
        if not hrp then return end
        task.wait(0.5)
        mySpawn = hrp.Position
        for p in pairs(tracked) do recordSpawn(p) end
        pcall(rebuildSpawnTeam)
    end)
end

function classifySpawn(plr)
    local sp = spawnPos[plr]
    if not mySpawn or not sp then return nil end
    if clusterValid then return spawnTeam[plr] == true end
    return (sp - mySpawn).Magnitude <= CFG.allyDist
end

function refreshTeams()
    myTeam = rawTeam(LP)
    plrTeam = {}
    local counts, distinct = {}, 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            plrTeam[p] = rawTeam(p)
            local c = p.TeamColor
            if counts[c] == nil then counts[c] = 0; distinct = distinct + 1 end
            counts[c] = counts[c] + 1
        end
    end
    colorMode = distinct >= 2 and (counts[LP.TeamColor] or 0) > 0
    if myTeam then teamSource = "team"
    elseif colorMode then teamSource = "color"
    else teamSource = "spawn" end
    for k in pairs(teamCache) do teamCache[k] = nil end
end

function isTeammate(plr)
    local f = forced[plr]
    if f ~= nil then return f end
    local now = tick()
    local c = teamCache[plr]
    if c and now - c.t < 0.5 then return c.v end
    local theirs = plrTeam[plr]
    local res
    if myTeam and theirs then res = (myTeam == theirs)
    elseif colorMode then res = (plr.TeamColor == LP.TeamColor)
    else
        local auto = classifySpawn(plr)
        res = auto == true
    end
    teamCache[plr] = { t = now, v = res }
    return res
end

function dumpTeams()
    log("=== team probe ===")
    log("source:", teamSource, "| allyDist:", CFG.allyDist, "| clusterValid:", clusterValid)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local sp = spawnPos[p]
            local d = (sp and mySpawn) and tostring(math.floor((sp - mySpawn).Magnitude)) or "n/a"
            log(string.format("%s | team=%s | color=%s | spawnDist=%s | cluster=%s | ally=%s",
                p.Name, tostring(rawTeam(p)), tostring(p.TeamColor), d,
                tostring(spawnTeam[p]), tostring(classifySpawn(p))))
        end
    end
    log("=== end ===")
end

local function playerUnderCursor()
    local ml = UIS:GetMouseLocation()
    local ok, ray = pcall(function() return Cam:ViewportPointToRay(ml.X, ml.Y) end)
    if not ok or not ray then return nil end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist
    local filt = { Cam }
    if LP.Character then table.insert(filt, LP.Character) end
    local vm = workspace:FindFirstChild("Viewmodels")
    if vm then table.insert(filt, vm) end
    rp.FilterDescendantsInstances = filt
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
    if not hit then return nil end
    local m = hit.Instance
    while m and m ~= workspace do
        local p = Players:GetPlayerFromCharacter(m)
        if p then return p end
        m = m.Parent
    end
    return nil
end


local function track(plr)
    if plr == LP or tracked[plr] then return end
    local r = recFor(plr)
    r.char = plr.Character
    if r.char then recordSpawn(plr) end
    table.insert(r.conns, plr.CharacterAdded:Connect(function(c)
        r.char = c
        recordSpawn(plr)
    end))
    table.insert(r.conns, plr.CharacterRemoving:Connect(function() r.char = nil end))
end

function reloadPlayers(silent)
    activeHead = nil
    if aiming then aiming = false; stopAim() end
    if fireActive then fireActive = false; fireRelease() end
    for plr, rec in pairs(tracked) do
        for _, c in ipairs(rec.conns) do pcall(function() c:Disconnect() end) end
        destroy(rec)
        tracked[plr] = nil
    end
    forced = {}; plrTeam = {}; spawnPos = {}; spawnTeam = {}
    clusterValid = false; mySpawn = nil; myTeam = nil; colorMode = false
    for k in pairs(teamCache) do teamCache[k] = nil end
    task.spawn(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then track(p) end
        end
        pcall(refreshTeams); pcall(rescanSpawns)
        if not silent then
            local n = 0
            for _ in pairs(tracked) do n = n + 1 end
            log("players reloaded | tracked=" .. tostring(n))
        end
    end)
end

task.spawn(function()
    for _, p in ipairs(Players:GetPlayers()) do track(p) end
end)
table.insert(conns, Players.PlayerAdded:Connect(track))
table.insert(conns, Players.PlayerRemoving:Connect(function(p)
    local r = tracked[p]
    if r then
        for _, c in ipairs(r.conns) do c:Disconnect() end
        destroy(r); tracked[p] = nil
    end
    forced[p] = nil; plrTeam[p] = nil; spawnPos[p] = nil; spawnTeam[p] = nil
    teamCache[p] = nil; visCache[p] = nil; bboxCache[p] = nil
    pcall(rebuildSpawnTeam)
end))


do
    if not LP.Character then
        local ok, c = pcall(function() return LP.CharacterAdded:Wait() end)
        if ok and c then LP.Character = c end
    end
end

table.insert(conns, LP.CharacterAdded:Connect(function(c)
    task.wait(0.2)
    origSizes = {}
    for k in pairs(visCache) do visCache[k] = nil end
    for k in pairs(bboxCache) do bboxCache[k] = nil end
    pcall(rescanSpawns)
    if CFG.noclip.enabled and noclipStart then noclipStart() end
end))

task.spawn(function()
    while true do
        task.wait(5)
        local total = 0
        for _ in pairs(tracked) do total = total + 1 end
        if total < #Players:GetPlayers() - 1 then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and not tracked[p] then track(p) end
            end
            pcall(refreshTeams)
        end
    end
end)


function restoreHitboxes(who)
    if who == "enemy" then
        for _, rec in pairs(tracked) do
            if rec.origSizes then
                for part, sz in pairs(rec.origSizes) do
                    if part and part.Parent then part.Size = sz end
                end
                rec.origSizes = nil
            end
        end
    elseif who == "self" then
        local char = LP.Character
        if char and origSizes then
            for part, sz in pairs(origSizes) do
                if part and part.Parent then part.Size = sz end
            end
            origSizes = {}
        end
    end
end





table.insert(conns, RunService.RenderStepped:Connect(function()
    Cam = workspace.CurrentCamera
    if not Cam then return end
    local vpNow = tick()
    if vpNow - vpCache.t > 0.2 then
        vpCache.vp = Cam.ViewportSize
        vpCache.t = vpNow
    end
    local vp = vpCache.vp
    teamClock = teamClock + 1
    if teamClock % 60 == 0 then pcall(refreshTeams) end

    for plr, rec in pairs(tracked) do
        if not ensure(rec) then hide(rec); continue end
        local char = rec.char
        local hum  = char and char.Parent and char:FindFirstChildOfClass("Humanoid")
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
        if not CFG.enabled or not hum or not root or (CFG.hideDead and hum.Health <= 0) or isTeammate(plr) then
            hide(rec); continue
        end
        local dist = (Cam.CFrame.Position - root.Position).Magnitude
        if dist > CFG.maxDist then hide(rec); continue end
        local tl, br = screenBox(char, plr)
        if not tl then hide(rec); continue end
        local col = CFG.color
        if CFG.teamColor and plr.TeamColor and plr.TeamColor.Color then
            col = plr.TeamColor.Color
        end
        local w, hgt = br.X - tl.X, br.Y - tl.Y
        if w < 2 or hgt < 2 then hide(rec); continue end

        if CFG.boxes then
            rec.box.Color = col; rec.box.Position = tl
            rec.box.Size = Vector2.new(w, hgt); rec.box.Visible = true
        else rec.box.Visible = false end

        if CFG.health then
            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local hx = tl.X - 7; local fy = br.Y - hgt * pct
            local th = math.clamp(4 * (400 / math.max(dist, 1)), 1, 4)
            rec.hbg.Thickness = th; rec.hfill.Thickness = th
            rec.hbg.From = Vector2.new(hx, tl.Y); rec.hbg.To = Vector2.new(hx, br.Y)
            rec.hbg.Color = Color3.fromRGB(20, 20, 20); rec.hbg.Visible = true
            rec.hfill.From = Vector2.new(hx, fy); rec.hfill.To = Vector2.new(hx, br.Y)
            rec.hfill.Color = Color3.fromRGB(60, 255, 90):Lerp(Color3.fromRGB(255, 60, 60), 1 - pct)
            rec.hfill.Visible = true
        else rec.hbg.Visible = false; rec.hfill.Visible = false end

        if CFG.names then
            rec.name.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
            rec.name.Color = col
            rec.name.Position = Vector2.new(tl.X + w/2, tl.Y - 16)
            rec.name.Visible = true
        else rec.name.Visible = false end

        if CFG.distance then
            rec.dist.Text = string.format("%dm", math.floor(dist))
            rec.dist.Color = Color3.fromRGB(230, 230, 230)
            rec.dist.Position = Vector2.new(tl.X + w/2, br.Y + 2)
            rec.dist.Visible = true
        else rec.dist.Visible = false end

        if CFG.tracers then
            rec.trace.From = Vector2.new(vp.X/2, vp.Y)
            rec.trace.To = Vector2.new(tl.X + w/2, br.Y)
            rec.trace.Color = col; rec.trace.Visible = true
        else rec.trace.Visible = false end

        if CFG.weaponESP and rec.weapon then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then
                local ammo = tool:GetAttribute("Ammo") or tool:GetAttribute("CurrentAmmo")
                local maxA = tool:GetAttribute("MaxAmmo") or tool:GetAttribute("MagSize")
                local label = tool.Name
                if ammo and maxA then label = string.format("%s [%s/%s]", tool.Name, tostring(ammo), tostring(maxA)) end
                rec.weapon.Text = label
                rec.weapon.Color = col
                rec.weapon.Position = Vector2.new(tl.X + w/2, tl.Y - 32)
                rec.weapon.Visible = true
            else rec.weapon.Visible = false end
        elseif rec.weapon then rec.weapon.Visible = false end

        if CFG.arrows and rec.arrow then
            local sp = Cam:WorldToViewportPoint(root.Position)
            if sp.Z <= 0 or sp.X < 0 or sp.X > vp.X or sp.Y < 0 or sp.Y > vp.Y then
                local sc = Vector2.new(vp.X/2, vp.Y/2)
                local dir
                if sp.Z <= 0 then dir = -Vector2.new(sp.X - sc.X, sp.Y - sc.Y)
                else dir = Vector2.new(sp.X - sc.X, sp.Y - sc.Y) end
                if dir.Magnitude < 1 then dir = Vector2.new(0, -1) end
                dir = dir.Unit
                local rad = math.min(vp.X, vp.Y) * 0.42
                local pos = sc + dir * rad
                local perp = Vector2.new(-dir.Y, dir.X)
                rec.arrow.PointA = pos + dir * 14
                rec.arrow.PointB = pos - dir * 6 + perp * 8
                rec.arrow.PointC = pos - dir * 6 - perp * 8
                rec.arrow.Color = col
                rec.arrow.Visible = true
            else rec.arrow.Visible = false end
        elseif rec.arrow then rec.arrow.Visible = false end
    end
end))


getgenv()[UNLOAD_KEY] = function()
    getgenv()[UNLOAD_KEY] = nil
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    for _, r in pairs(tracked) do
        for _, c in ipairs(r.conns) do pcall(function() c:Disconnect() end) end
        destroy(r)
    end
    tracked = {}
    forced = {}; spawnPos = {}; spawnTeam = {}; origSizes = {}
    teamCache = {}; visCache = {}; bboxCache = {}
    for k in pairs(gcCache) do gcCache[k] = nil end
    gcScanned = false
end

log("Part 1/3 loaded — core ready.")




local fovCircle = nil
do
    local ok = pcall(function()
        fovCircle = mk("Circle", {
            Thickness = 1, Filled = false, NumSides = 64,
            Color = CFG.color, Visible = false,
        })
    end)
    if not ok then fovCircle = nil end
end


local VIM = nil; pcall(function() VIM = game:GetService("VirtualInputManager") end)
local VU  = nil; pcall(function() VU  = game:GetService("VirtualUser") end)
local press, release, clickPair = nil, nil, nil
local clickMode = "none"


function rebuildClicker()
    press, release, clickPair, clickMode = nil, nil, nil, "none"
    local okM, m1 = pcall(function() return getgenv().mouse1click or mouse1click end)
    local okP, pr = pcall(function() return getgenv().mouse1press or mouse1press end)
    local okR, rl = pcall(function() return getgenv().mouse1release or mouse1release end)
    local hasM = okM and type(m1) == "function"
    local hasP = okP and okR and type(pr) == "function" and type(rl) == "function"
    local want = CFG.aim.click

    local function usePress()
        press, release, clickMode = pr, rl, "press"
    end
    local function useVU()
        clickPair = function()
            if not Cam then return end
            local vp = Cam.ViewportSize
            VU:ClickButton1(Vector2.new(vp.X/2, vp.Y/2))
        end
        clickMode = "virtualuser"
    end
    local function useMouse()
        clickPair = function() m1() end
        clickMode = "mouse1click"
    end
    local function useVIM()
        press = function()
            if not Cam then return end
            local vp = Cam.ViewportSize
            VIM:SendMouseButtonEvent(math.floor(vp.X/2), math.floor(vp.Y/2), 0, true, game, 1)
        end
        release = function()
            if not Cam then return end
            local vp = Cam.ViewportSize
            VIM:SendMouseButtonEvent(math.floor(vp.X/2), math.floor(vp.Y/2), 0, false, game, 1)
        end
        clickMode = "vim"
    end

    if want == "auto" then
        if hasP then usePress()
        elseif VU then useVU()
        elseif hasM then useMouse()
        elseif VIM then useVIM()
        else clickMode = "none" end
    elseif want == "press" and hasP then usePress()
    elseif want == "vu" and VU then useVU()
    elseif want == "mouse" and hasM then useMouse()
    elseif want == "vim" and VIM then useVIM()
    end

    
    if not press and not clickPair then
        if hasP then usePress()
        elseif VU then useVU()
        elseif hasM then useMouse()
        elseif VIM then useVIM() end
    end
end
rebuildClicker()


local wrap = newcclosure or function(f) return f end
local silentHookOn, silentOldNamecall, silentMT = false, nil, nil

function installSilentAim()
    if silentHookOn then return true end
    local ok, mt = pcall(getrawmetatable, game)
    if not ok or not mt then return false end
    local okOld, old = pcall(function() return rawget(mt, "__namecall") end)
    if not okOld or not old then return false end
    local okSet = pcall(setreadonly, mt, false)
    local okW = pcall(function()
        mt.__namecall = wrap(function(self, ...)
            if activeHead and CFG.aim.enabled and CFG.aim.silentAim and validHead(activeHead) then
                local method = getnamecallmethod()
                if method == "FireServer" or method == "InvokeServer" then
                    local args = {...}
                    local want = aimPos(activeHead)
                    for i, a in ipairs(args) do
                        if typeof(a) == "Vector3" then
                            local mag = a.Magnitude
                            if mag > 0.9 and mag < 1.1 then
                                
                                local base = (self.Position or Vector3.new())
                                local dir = (want - base)
                                if dir.Magnitude > 0.01 then
                                    args[i] = dir.Unit
                                end
                            end
                        end
                    end
                    return old(self, unpack(args))
                end
            end
            return old(self, ...)
        end)
    end)
    if not okW then
        if okSet then pcall(setreadonly, mt, true) end
        return false
    end
    if okSet then pcall(setreadonly, mt, true) end
    silentMT, silentOldNamecall, silentHookOn = mt, old, true
    return true
end

function removeSilentAim()
    if not silentHookOn or not silentMT or not silentOldNamecall then return end
    local okSet = pcall(setreadonly, silentMT, false)
    pcall(function() silentMT.__namecall = silentOldNamecall end)
    if okSet then pcall(setreadonly, silentMT, true) end
    silentHookOn = false
end


local hookOn, oldNewIndex, mtRef = false, nil, nil
local lastAimDt = 1/60

function aimPos(part)
    if not part then return Vector3.new() end
    local pos = part.Position
    if CFG.aim.prediction then
        local ping = 0
        pcall(function() ping = LP:GetNetworkPing() end)
        local t = 0.12 + ping / 1000
        pos = pos + part.AssemblyLinearVelocity * t
    end
    return pos
end

function validHead(h)
    if not h or not h.Parent then return false end
    local hum = h.Parent:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

function installHook()
    if hookOn then return true end
    local ok, mt = pcall(getrawmetatable, game)
    if not ok or not mt then return false end
    local okOld, old = pcall(function() return rawget(mt, "__newindex") end)
    if not okOld or not old then return false end
    local okSet = pcall(setreadonly, mt, false)
    local okWrite = pcall(function()
        mt.__newindex = wrap(function(self, k, v)
            if self == Cam and k == "CFrame" and activeHead and CFG.aim.enabled and validHead(activeHead) then
                local ok2, want = pcall(CFrame.lookAt, v.Position, aimPos(activeHead))
                if ok2 then
                    local base = math.clamp(CFG.aim.speed / 100, 0.01, 1)
                    local a = 1 - math.exp(-base * lastAimDt * 30)
                    v = v:Lerp(want, a)
                end
            end
            return old(self, k, v)
        end)
    end)
    if not okWrite then
        if okSet then pcall(setreadonly, mt, true) end
        return false
    end
    if okSet then pcall(setreadonly, mt, true) end
    mtRef, oldNewIndex, hookOn = mt, old, true
    return true
end

function removeHook()
    if not hookOn or not mtRef or not oldNewIndex then return end
    local okSet = pcall(setreadonly, mtRef, false)
    pcall(function() mtRef.__newindex = oldNewIndex end)
    if okSet then pcall(setreadonly, mtRef, true) end
    hookOn = false
end

function applyMode()
    local want = CFG.aim.mode
    if want == "auto" then
        if HAS_MOUSEMOVE then want = "mouse"
        else want = "hook" end
    end
    if want == "mouse" and not HAS_MOUSEMOVE then want = "hook" end
    if want == "hook" and not installHook() then want = HAS_MOUSEMOVE and "mouse" or "cframe" end
    if want ~= "hook" then removeHook() end
    aimMode = want
end
applyMode()


local function isVisible(targetPart, targetChar, plr)
    if CFG.aim.wallbang then return true end
    local now = tick()
    local c = plr and visCache[plr]
    if c and now - c.t < 0.08 then return c.v end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist
    local filt = { Cam }
    if LP.Character then table.insert(filt, LP.Character) end
    if targetChar then table.insert(filt, targetChar) end
    local vm = workspace:FindFirstChild("Viewmodels")
    if vm then table.insert(filt, vm) end
    rp.FilterDescendantsInstances = filt
    rp.IgnoreWater = true
    rp.CollisionGroup = "Default"
    local origin = Cam.CFrame.Position
    local points = { targetPart.Position }
    if targetChar then
        local ut = targetChar:FindFirstChild("UpperTorso") or targetChar:FindFirstChild("Torso")
        if ut then table.insert(points, ut.Position) end
        local hrp = targetChar:FindFirstChild("HumanoidRootPart")
        if hrp then table.insert(points, hrp.Position) end
    end
    local res = false
    for _, p in ipairs(points) do
        local dir = p - origin
        local hit = workspace:Raycast(origin, dir, rp)
        if not hit then res = true; break end
        if hit.Instance:IsDescendantOf(targetChar) then res = true; break end
        if (hit.Position - origin).Magnitude < 2 then res = true; break end
    end
    if plr then visCache[plr] = { t = now, v = res } end
    return res
end

local function targetPart(char, hum)
    return char:FindFirstChild("Head") or hum.RootPart or char.PrimaryPart
end


function bestTarget(center)
    local best, bestPlr, bestD, bestW = nil, nil, math.huge, math.huge
    candCount = 0
    local use360 = CFG.aim.always360 or (CFG.aim.fovUnlim and rmbDown)
    local camPos = Cam.CFrame.Position
    local fovLimit = use360 and math.huge or CFG.aim.fov
    for plr, rec in pairs(tracked) do
        if plr ~= LP and not isTeammate(plr) then
            local char = rec.char
            local hum  = char and char.Parent and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = targetPart(char, hum)
                if part then
                    local sp = Cam:WorldToViewportPoint(part.Position)
                    if sp.Z > 0 then
                        local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if sd <= fovLimit then
                            if isVisible(part, char, plr) then
                                candCount = candCount + 1
                                local wd = (camPos - part.Position).Magnitude
                                if use360 then
                                    if wd < bestW then best, bestPlr, bestD, bestW = part, plr, sd, wd end
                                else
                                    if sd < bestD then best, bestPlr, bestD, bestW = part, plr, sd, wd end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best, bestPlr, bestD
end


function pickTarget(center)
    local cand, candPlr, candD = bestTarget(center)

    
    if CFG.aim.closest then
        if cand and validHead(cand) then
            if activeHead and validHead(activeHead) then
                local camPos = Cam.CFrame.Position
                local dOld = (camPos - activeHead.Position).Magnitude
                local dNew = (camPos - cand.Position).Magnitude
                if dNew < dOld * 0.85 then
                    activeHead = cand
                    lastTargetPlr = candPlr
                    headHoldTimer = 0
                end
            else
                activeHead = cand
                lastTargetPlr = candPlr
                headHoldTimer = 0
            end
        elseif activeHead and not validHead(activeHead) then
            activeHead = nil
            lastTargetPlr = nil
        end
        return
    end

    
    local keep = false
    if activeHead and validHead(activeHead) then
        local sp = Cam:WorldToViewportPoint(activeHead.Position)
        local limit = (CFG.aim.always360 or (CFG.aim.fovUnlim and rmbDown)) and math.huge or CFG.aim.fov * 1.6
        keep = sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - center).Magnitude <= limit
    end

    if keep then
        headHoldTimer = headHoldTimer + lastAimDt
        
        if cand and cand ~= activeHead and validHead(cand) and headHoldTimer >= 0.12 then
            local a = Cam:WorldToViewportPoint(activeHead.Position)
            local b = Cam:WorldToViewportPoint(cand.Position)
            local da = (Vector2.new(a.X, a.Y) - center).Magnitude
            local db = (Vector2.new(b.X, b.Y) - center).Magnitude
            if db < da * 0.75 then
                activeHead = cand
                lastTargetPlr = candPlr
                headHoldTimer = 0
            end
        end
    else
        activeHead = cand
        lastTargetPlr = candPlr
        headHoldTimer = 0
    end
end


local function isAimActive()
    if not CFG.aim.enabled then return false end
    local key = CFG.aim.aimKey or "RMB"
    local down = false
    if key == "RMB" then down = rmbDown
    elseif key == "Q" then down = UIS:IsKeyDown(Enum.KeyCode.Q)
    elseif key == "E" then down = UIS:IsKeyDown(Enum.KeyCode.E)
    elseif key == "Shift" then down = UIS:IsKeyDown(Enum.KeyCode.LeftShift)
    end
    if CFG.aim.sniperMode then
        local scoped = rmbDown
        if CFG.aim.sniperOnly then scoped = rmbDown and Cam.FieldOfView <= CFG.aim.sniperFov end
        return down and scoped
    end
    return down
end


function startAim()
    if aimMode == "cframe" then
        savedCamType = Cam.CameraType
        Cam.CameraType = Enum.CameraType.Scriptable
    end
end

function stopAim()
    if savedCamType and Cam.CameraType == Enum.CameraType.Scriptable then
        pcall(function() Cam.CameraType = savedCamType end)
    end
    savedCamType = nil
    activeHead = nil
    lastTargetPlr = nil
    headHoldTimer = 0
end


local function mouseAim(dt)
    if not activeHead then return end
    local sp = Cam:WorldToViewportPoint(aimPos(activeHead))
    if sp.Z <= 0 then return end
    local delta = Vector2.new(sp.X, sp.Y) - (Cam.ViewportSize / 2)
    if delta.Magnitude < 1.5 then return end
    local gain  = CFG.aim.sens / 400
    local scale = math.clamp(dt * 60, 0.25, 2)
    local step  = delta * gain * scale
    local cap = math.min(220, delta.Magnitude * 0.35)
    if step.Magnitude > cap then step = step.Unit * cap end
    mousemoverel(step.X, step.Y)
end


local function cframeAim(dt)
    if not activeHead then return end
    if Cam.CameraType ~= Enum.CameraType.Scriptable then
        Cam.CameraType = Enum.CameraType.Scriptable
    end
    local target = aimPos(activeHead)
    local cur = Cam.CFrame
    local speed = math.clamp(CFG.aim.speed, 1, 100)
    local alpha = 1 - math.exp(-speed * dt / 30)
    local want = CFrame.lookAt(cur.Position, target)
    Cam.CFrame = cur:Lerp(want, alpha)
end


local FIRE_COOLDOWN = 0.04
local FIRE_JITTER = 0.01

function fireTick()
    local now = tick()
    if now - fireLast < FIRE_COOLDOWN + math.random() * FIRE_JITTER then return end
    fireLast = now
    fireCount = fireCount + 1
    if press then
        if btnDown then pcall(release); btnDown = false
        else pcall(press); btnDown = true end
    elseif clickPair then
        pcall(clickPair)
    end
end

function fireRelease()
    if btnDown and release then pcall(release) end
    btnDown = false
end


local function aimedAt(head, tolDeg)
    if not head or not head.Parent then return false end
    local camPos = Cam.CFrame.Position
    local dir = (head.Position - camPos)
    if dir.Magnitude < 0.1 then return true end
    local dot = Cam.CFrame.LookVector:Dot(dir.Unit)
    local tol = math.cos(math.rad(tolDeg or 3))
    return dot >= tol
end


local function triggerBotStep(dt)
    if not CFG.aim.triggerBot or not CFG.aim.enabled then return end
    if not activeHead or not validHead(activeHead) then return end
    if not aimedAt(activeHead, CFG.aim.triggerFOV or 2.5) then return end
    if not isVisible(activeHead, activeHead.Parent, lastTargetPlr) then return end
    triggerTimer = triggerTimer + dt
    local delay = CFG.aim.triggerDelay or 0
    if triggerTimer < delay then return end
    triggerTimer = 0
    
    if press then
        if not btnDown then pcall(press); btnDown = true end
    elseif clickPair then
        pcall(clickPair)
    end
end


local BIND = "GnomeRivalsAim"

local function aimStep(dt)
    Cam = workspace.CurrentCamera
    if not Cam then return end
    if not pickTarget or not isVisible then return end
    lastDt = dt
    lastAimDt = dt
    local vp = Cam.ViewportSize
    local center = vp / 2
    rmbDown = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

    
    if fovCircle then
        if CFG.aim.enabled and CFG.aim.circle then
            fovCircle.Position = center
            local r = CFG.aim.fov
            if CFG.aim.always360 or (CFG.aim.fovUnlim and rmbDown) then
                r = math.max(vp.X, vp.Y)
            end
            fovCircle.Radius = r
            fovCircle.Color = CFG.color
            fovCircle.Visible = true
        else fovCircle.Visible = false end
    end

    local active = isAimActive()

    if not active then
        if aiming then aiming = false; stopAim() end
        if fireActive then fireActive = false; fireRelease() end
        activeHead = nil; fireCheck = 0; sniperTimer = 0; triggerTimer = 0
        return
    end

    
    if CFG.aim.sniperMode then
        sniperTimer = sniperTimer + dt
        if sniperTimer < CFG.aim.sniperDelay then return end
    end

    pickTarget(center)

    if not aiming then aiming = true; startAim() end

    if not activeHead then
        if fireActive then fireActive = false; fireRelease() end
        fireCheck = 0
        aimLostTimer = aimLostTimer + dt
        
        if aimLostTimer >= 0.8 then
            aimLostTimer = 0
            pcall(refreshTeams)
        end
        return
    else
        aimLostTimer = 0
    end

    
    if CFG.aim.triggerBot then
        triggerBotStep(dt)
    end

    
    if CFG.aim.instant then
        if aimedAt(activeHead, 4) and isVisible(activeHead, activeHead.Parent, lastTargetPlr) then
            fireActive = true
        else
            fireActive = false
        end
    else
        if not fireActive then
            fireCheck = fireCheck + dt
            if fireCheck >= 0.05 then
                fireCheck = 0
                if isVisible(activeHead, activeHead.Parent, lastTargetPlr) then
                    fireActive = true
                end
            end
        end
    end

    if CFG.aim.autoFire and fireActive and not CFG.aim.triggerBot then
        fireTick()
    end

    if aimMode == "hook" then return end
    if aimMode == "mouse" then mouseAim(dt) else cframeAim(dt) end
end


local aimConn = nil
local function bindAim()
    pcall(function() RunService:UnbindFromRenderStep(BIND) end)
    local prio = 2000
    local ok, v = pcall(function() return Enum.RenderPriority.Last.Value end)
    if ok and type(v) == "number" then prio = v end
    if not pcall(function() RunService:BindToRenderStep(BIND, prio, aimStep) end) then
        if aimConn then aimConn:Disconnect() end
        aimConn = RunService.RenderStepped:Connect(aimStep)
    end
end
bindAim()


local _oldUnload = getgenv()[UNLOAD_KEY]
getgenv()[UNLOAD_KEY] = function()
    if _oldUnload then pcall(_oldUnload) end
    pcall(function() RunService:UnbindFromRenderStep(BIND) end)
    if aimConn then pcall(function() aimConn:Disconnect() end) end
    pcall(fireRelease); pcall(stopAim); pcall(removeHook); pcall(removeSilentAim)
    kill(fovCircle)
end

log("Part 2/3 loaded — AIM + silent + trigger bot ready.")




local noclipConn = nil
local noclipHum = nil
local noclipParts = {}
local noclipOrigCollide = {}

local function noclipApply(char)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            if noclipOrigCollide[p] == nil then
                noclipOrigCollide[p] = p.CanCollide
            end
            if p.CanCollide then p.CanCollide = false end
        end
    end
end

local function noclipRestore(char)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            local orig = noclipOrigCollide[p]
            if orig ~= nil then
                p.CanCollide = orig
                noclipOrigCollide[p] = nil
            else
                p.CanCollide = true
            end
        end
    end
end

function noclipStart()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if not CFG.noclip.enabled then return end
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
        end
        noclipApply(char)
    end)
end

function noclipStop()
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    local char = LP.Character
    if char then
        noclipRestore(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
    end
    noclipOrigCollide = {}
end


local speedHum = nil
local speedConn = nil

local function bindSpeedHum(hum)
    if speedConn then pcall(function() speedConn:Disconnect() end); speedConn = nil end
    speedHum = hum
    if CFG.speed.enabled then hum.WalkSpeed = CFG.speed.value end
end

local function unbindSpeedHum()
    if speedConn then pcall(function() speedConn:Disconnect() end); speedConn = nil end
    speedHum = nil
end

do
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h then bindSpeedHum(h) end
end

table.insert(conns, LP.CharacterAdded:Connect(function(c)
    task.wait(0.2)
    local hum = c:FindFirstChildOfClass("Humanoid") or c:WaitForChild("Humanoid", 10)
    if hum then bindSpeedHum(hum) end
end))

table.insert(conns, LP.CharacterRemoving:Connect(function()
    unbindSpeedHum()
end))


table.insert(conns, RunService.Stepped:Connect(function()
    if not CFG.speed.enabled or not speedHum then return end
    if speedHum.WalkSpeed ~= CFG.speed.value then
        speedHum.WalkSpeed = CFG.speed.value
    end
end))

table.insert(conns, RunService.Heartbeat:Connect(function()
    if not CFG.speed.enabled or not speedHum then return end
    
    if speedHum.WalkSpeed ~= 16 then
        pcall(function() speedHum.WalkSpeed = 16 end)
    end
end))


table.insert(conns, RunService.RenderStepped:Connect(function()
    if not CFG.fovOverride.enabled then return end
    if aiming and aimMode == "cframe" then return end 
    Cam = workspace.CurrentCamera
    if not Cam then return end
    local scale = 120 / math.clamp(CFG.fovOverride.value, 70, 250)
    local cf = Cam.CFrame
    Cam.CFrame = CFrame.fromMatrix(cf.Position, cf.RightVector * scale, cf.UpVector * scale, -cf.LookVector)
end))


local VIM2 = nil; pcall(function() VIM2 = game:GetService("VirtualInputManager") end)

local function isTextFocused()
    local ok, f = pcall(function() return UIS:GetFocusedTextBox() end)
    return ok and f ~= nil
end

table.insert(conns, RunService.Heartbeat:Connect(function(dt)
    
    if hasAnyWeaponMod() then
        weaponClock = weaponClock + dt
        if weaponClock >= 2 then
            weaponClock = 0
            if gcScanned then pcall(applyWeaponMods) end
        end
    end

    
    if CFG.weapon.autoHeal then
        healClock = healClock + dt
        if healClock >= 0.4 then
            healClock = 0
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and hum.Health <= CFG.weapon.autoHealHP then
                local bp = LP:FindFirstChild("Backpack")
                if bp then
                    for _, tool in ipairs(bp:GetChildren()) do
                        if tool:IsA("Tool") then
                            local n = tool.Name:lower()
                            if string.find(n, "med", 1, true) or string.find(n, "bandage", 1, true) then
                                pcall(function()
                                    hum:EquipTool(tool)
                                    task.wait(0.05)
                                    if VIM2 then
                                        local vp = Cam and Cam.ViewportSize or Vector2.new(960, 540)
                                        VIM2:SendMouseButtonEvent(math.floor(vp.X/2), math.floor(vp.Y/2), 0, true, game, 1)
                                        task.wait(0.02)
                                        VIM2:SendMouseButtonEvent(math.floor(vp.X/2), math.floor(vp.Y/2), 0, false, game, 1)
                                    else
                                        tool:Activate()
                                    end
                                end)
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    
    if CFG.movement.autoBHop or CFG.movement.jumpBoost then
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if CFG.movement.autoBHop and hum.MoveDirection.Magnitude > 0.1 then
                local ok, st = pcall(function() return hum:GetState() end)
                if ok and st == Enum.HumanoidStateType.Landed then
                    hum.Jump = true
                end
            end
            if CFG.movement.jumpBoost then
                hum.JumpPower = CFG.movement.jumpPower
            end
        end
    end

    
    if CFG.aim.spinbot then
        spinClock = spinClock + dt
        if spinClock >= 0.05 then
            spinClock = 0
            if Cam and not aiming then
                local angle = (tick() * CFG.aim.spinSpeed) % 360
                local cf = Cam.CFrame
                Cam.CFrame = CFrame.new(cf.Position) * CFrame.Angles(0, math.rad(angle), 0)
            end
        end
    end

    
    if CFG.katana.enabled then
        katanaClock = katanaClock + dt
        if katanaClock >= 0.1 then
            katanaClock = 0
            if not isTextFocused() then
                local char = LP.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local myPos = hrp.Position
                    local threat = false
                    for plr, rec in pairs(tracked) do
                        if plr ~= LP and not isTeammate(plr) then
                            local c = rec.char
                            local h = c and c.Parent and c:FindFirstChildOfClass("Humanoid")
                            if h and h.Health > 0 then
                                local r = c:FindFirstChild("HumanoidRootPart")
                                if r and (r.Position - myPos).Magnitude <= CFG.katana.range then
                                    threat = true; break
                                end
                            end
                        end
                    end
                    if threat and VIM2 then
                        pcall(function()
                            local key = Enum.KeyCode[CFG.katana.key or "F"]
                            VIM2:SendKeyEvent(true, key, false, game)
                            task.wait(0.05)
                            VIM2:SendKeyEvent(false, key, false, game)
                        end)
                    end
                end
            end
        end
    end
end))


table.insert(conns, UIS.JumpRequest:Connect(function()
    if CFG.movement.infiniteJump then
        local char = LP.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if hum.JumpPower < 50 then hum.JumpPower = 50 end
                hum.Jump = true
            end
        end
    end
end))


table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        if gui then
            gui.Enabled = true
            frame.Visible = not frame.Visible
            CFG.ui.open = frame.Visible
            saveConfig(true)
        end
    elseif i.KeyCode == Enum.KeyCode.RightControl then
        CFG.enabled = not CFG.enabled
        saveConfig(true)
    elseif i.KeyCode == Enum.KeyCode.V then
        local p = playerUnderCursor()
        if p and p ~= LP then
            forced[p] = not isTeammate(p)
            pcall(refreshTeams)
        end
    elseif i.KeyCode == Enum.KeyCode.B then
        forced = {}
        pcall(refreshTeams)
    elseif i.KeyCode == Enum.KeyCode[CFG.noclip.key or "N"] then
        CFG.noclip.enabled = not CFG.noclip.enabled
        if CFG.noclip.enabled then noclipStart() else noclipStop() end
        saveConfig(true)
    end
end))


gui = Instance.new("ScreenGui")
gui.Name = "GnomeRivalsC"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = guiParent()
gui.Enabled = true

frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(300, 640)
frame.Position = UDim2.fromOffset(CFG.ui.x or 60, CFG.ui.y or 60)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
frame.BorderSizePixel = 0
frame.Visible = CFG.ui.open ~= false
frame.Parent = gui

local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = frame
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 210, 255); stroke.Thickness = 1; stroke.Transparency = 0.4
stroke.Parent = frame


local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
title.BorderSizePixel = 0
title.Text = "  GNOME RIVALS C v5.0"
title.TextColor3 = Color3.fromRGB(0, 210, 255)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame
local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 8); tc.Parent = title


local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.fromOffset(70, 30)
fpsLabel.Position = UDim2.new(1, -76, 0, 0)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS --"
fpsLabel.TextColor3 = Color3.fromRGB(150, 150, 155)
fpsLabel.TextSize = 11
fpsLabel.Font = Enum.Font.Gotham
fpsLabel.TextXAlignment = Enum.TextXAlignment.Right
fpsLabel.Parent = frame


local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 26)
tabBar.Position = UDim2.fromOffset(8, 34)
tabBar.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
tabBar.BorderSizePixel = 0
tabBar.Parent = frame
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 5); tbc.Parent = tabBar

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 2)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar


local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -16, 0, 24)
searchBox.Position = UDim2.fromOffset(8, 64)
searchBox.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
searchBox.BorderSizePixel = 0
searchBox.PlaceholderText = "Search..."
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(230, 230, 230)
searchBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 11
searchBox.ClearTextOnFocus = false
searchBox.Parent = frame
local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 5); sbc.Parent = searchBox


local holder = Instance.new("ScrollingFrame")
holder.Size = UDim2.new(1, -16, 1, -124)
holder.Position = UDim2.fromOffset(8, 92)
holder.BackgroundTransparency = 1
holder.BorderSizePixel = 0
holder.ScrollBarThickness = 3
holder.CanvasSize = UDim2.new()
holder.AutomaticCanvasSize = Enum.AutomaticSize.Y
holder.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = holder


local tabs = { visuals = {}, aim = {}, weapon = {}, movement = {}, misc = {}, config = {} }
local currentTab = CFG.ui.tab or "visuals"
local paintRows = {}
local rowTags = {}
local tabButtons = {}
local paintMap = {}

local function setTabVisible(tab)
    currentTab = tab
    CFG.ui.tab = tab
    for name, list in pairs(tabs) do
        local vis = (name == tab)
        for _, obj in ipairs(list) do
            if obj and obj.Parent then obj.Visible = vis end
        end
    end
    saveConfig(true)
end

local function makeTabButton(name, label)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(44, 26)
    btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 10
    btn.Text = label
    btn.TextColor3 = Color3.fromRGB(150, 150, 155)
    btn.Parent = tabBar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = btn

    local function paint()
        if currentTab == name then
            btn.TextColor3 = Color3.fromRGB(0, 210, 255)
            btn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
        else
            btn.TextColor3 = Color3.fromRGB(150, 150, 155)
            btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
        end
    end

    paintMap[btn] = paint
    tabButtons[name] = btn
    table.insert(paintRows, paint)

    btn.MouseButton1Click:Connect(function()
        setTabVisible(name)
        for _, f in pairs(paintMap) do
            pcall(f)
        end
    end)

    paint()
    return btn
end

local tabDefs = {
    {"visuals", "VIS"},
    {"aim", "AIM"},
    {"weapon", "WPN"},
    {"movement", "MOVE"},
    {"misc", "MISC"},
    {"config", "CFG"},
}
for _, def in ipairs(tabDefs) do
    makeTabButton(def[1], def[2])
end


local function addToTab(tab, obj)
    table.insert(tabs[tab], obj)
    if currentTab ~= tab then obj.Visible = false end
    return obj
end

local function row(tab, text, get, set)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = holder
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = btn
    local function paint()
        btn.TextColor3 = get() and Color3.fromRGB(0, 230, 140) or Color3.fromRGB(150, 150, 155)
        btn.Text = "  " .. (get() and "[x] " or "[  ] ") .. text
    end
    btn.MouseButton1Click:Connect(function() set(not get()); paint(); saveConfig(true) end)
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    end)
    paint()
    table.insert(paintRows, paint)
    rowTags[btn] = text:lower()
    addToTab(tab, btn)
    return btn
end

local function actionRow(tab, text, fn)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 24)
    btn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = Color3.fromRGB(0, 210, 255)
    btn.Text = "  " .. text
    btn.Parent = holder
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = btn
    btn.MouseButton1Click:Connect(fn)
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(44, 44, 54)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    end)
    rowTags[btn] = text:lower()
    addToTab(tab, btn)
    return btn
end

local function cycleRow(tab, text, options, get, set)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = holder
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = btn
    local function paint()
        btn.TextColor3 = Color3.fromRGB(0, 210, 255)
        btn.Text = "  " .. text .. ": " .. string.upper(tostring(get()))
    end
    btn.MouseButton1Click:Connect(function()
        local cur = get(); local idx = 1
        for i, o in ipairs(options) do if o == cur then idx = i break end end
        set(options[idx % #options + 1]); paint(); saveConfig(true)
    end)
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    end)
    paint()
    table.insert(paintRows, paint)
    rowTags[btn] = text:lower()
    addToTab(tab, btn)
    return btn
end

local function header(tab, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = Color3.fromRGB(0, 210, 255)
    l.Text = "  " .. text
    l.Parent = holder
    rowTags[l] = text:lower()
    addToTab(tab, l)
    return l
end

local function slider(tab, text, min, max, get, set)
    local w2 = Instance.new("Frame")
    w2.Size = UDim2.new(1, 0, 0, 32)
    w2.BackgroundTransparency = 1
    w2.Parent = holder
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 14)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(170, 170, 175)
    lbl.Parent = w2
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 12)
    bar.Position = UDim2.fromOffset(0, 16)
    bar.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    bar.BorderSizePixel = 0
    bar.Parent = w2
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 4); bc.Parent = bar
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 210, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 4); fc.Parent = fill
    local function paint()
        local pct = (get() - min) / (max - min)
        fill.Size = UDim2.fromScale(math.clamp(pct, 0, 1), 1)
        lbl.Text = string.format("%s: %d", text, math.floor(get()))
    end
    local dragging = false
    local function setFromX(x)
        local pct = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(math.floor(min + pct * (max - min))); paint()
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; setFromX(i.Position.X)
        end
    end)
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            setFromX(i.Position.X)
        end
    end))
    table.insert(conns, UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging then saveConfig(true) end
            dragging = false
        end
    end))
    paint()
    table.insert(paintRows, paint)
    rowTags[w2] = text:lower()
    addToTab(tab, w2)
    return w2
end

local function colorSlider(tab, label, getC, setC)
    local r = slider(tab, label .. " R", 0, 255, function() return math.floor(getC().R * 255) end, function(v) setC(Color3.fromRGB(v, math.floor(getC().G*255), math.floor(getC().B*255))) end)
    local g = slider(tab, label .. " G", 0, 255, function() return math.floor(getC().G * 255) end, function(v) setC(Color3.fromRGB(math.floor(getC().R*255), v, math.floor(getC().B*255))) end)
    local b = slider(tab, label .. " B", 0, 255, function() return math.floor(getC().B * 255) end, function(v) setC(Color3.fromRGB(math.floor(getC().R*255), math.floor(getC().G*255), v)) end)
end



header("visuals", "VISUALS")
row("visuals", "Enabled", function() return CFG.enabled end, function(v) CFG.enabled = v end)
row("visuals", "Boxes", function() return CFG.boxes end, function(v) CFG.boxes = v end)
row("visuals", "Names", function() return CFG.names end, function(v) CFG.names = v end)
row("visuals", "Distance", function() return CFG.distance end, function(v) CFG.distance = v end)
row("visuals", "Health Bar", function() return CFG.health end, function(v) CFG.health = v end)
row("visuals", "Tracers", function() return CFG.tracers end, function(v) CFG.tracers = v end)
row("visuals", "Weapon ESP", function() return CFG.weaponESP end, function(v) CFG.weaponESP = v end)
row("visuals", "Out-of-FOV Arrows", function() return CFG.arrows end, function(v) CFG.arrows = v end)
row("visuals", "Team Colors", function() return CFG.teamColor end, function(v) CFG.teamColor = v end)
row("visuals", "Hide Dead", function() return CFG.hideDead end, function(v) CFG.hideDead = v end)
slider("visuals", "Max Dist", 100, 2000, function() return CFG.maxDist end, function(v) CFG.maxDist = v end)


header("aim", "AIM")
row("aim", "Aimbot", function() return CFG.aim.enabled end, function(v) CFG.aim.enabled = v end)
cycleRow("aim", "Method", {"auto", "mouse", "hook", "cframe"}, function() return CFG.aim.mode end, function(v)
    CFG.aim.mode = v
    if aiming and stopAim then stopAim(); aiming = false end
    if applyMode then pcall(applyMode) end
end)
cycleRow("aim", "Aim Key", {"RMB", "Q", "E", "Shift"}, function() return CFG.aim.aimKey or "RMB" end, function(v) CFG.aim.aimKey = v end)
row("aim", "Wall Check", function() return CFG.aim.wallCheck end, function(v) CFG.aim.wallCheck = v end)
row("aim", "Wallbang", function() return CFG.aim.wallbang end, function(v) CFG.aim.wallbang = v end)
row("aim", "Prediction", function() return CFG.aim.prediction end, function(v) CFG.aim.prediction = v end)
row("aim", "FOV Circle", function() return CFG.aim.circle end, function(v) CFG.aim.circle = v end)
row("aim", "Auto Fire", function() return CFG.aim.autoFire end, function(v) CFG.aim.autoFire = v end)
row("aim", "Trigger Bot", function() return CFG.aim.triggerBot end, function(v) CFG.aim.triggerBot = v end)
slider("aim", "Trigger FOV", 1, 20, function() return math.floor((CFG.aim.triggerFOV or 2.5) * 10) end, function(v) CFG.aim.triggerFOV = v / 10 end)
slider("aim", "Trigger Delay", 0, 100, function() return math.floor((CFG.aim.triggerDelay or 0) * 1000) end, function(v) CFG.aim.triggerDelay = v / 1000 end)
cycleRow("aim", "Trigger Type", {"auto", "mouse", "vim", "press", "vu"}, function() return CFG.aim.click end, function(v)
    CFG.aim.click = v
    if rebuildClicker then pcall(rebuildClicker) end
end)
row("aim", "Sniper Mode", function() return CFG.aim.sniperMode end, function(v) CFG.aim.sniperMode = v end)
row("aim", "Closest Target", function() return CFG.aim.closest end, function(v) CFG.aim.closest = v end)
row("aim", "Instant Shot", function() return CFG.aim.instant end, function(v) CFG.aim.instant = v end)
row("aim", "FOV Unlimited", function() return CFG.aim.fovUnlim end, function(v) CFG.aim.fovUnlim = v end)
row("aim", "Always 360", function() return CFG.aim.always360 end, function(v) CFG.aim.always360 = v end)
row("aim", "Sniper Only Weapon", function() return CFG.aim.sniperOnly end, function(v) CFG.aim.sniperOnly = v end)
slider("aim", "Sniper Delay", 0, 50, function() return CFG.aim.sniperDelay * 100 end, function(v) CFG.aim.sniperDelay = v / 100 end)
slider("aim", "Sniper FOV", 5, 100, function() return CFG.aim.sniperFov end, function(v) CFG.aim.sniperFov = v end)
row("aim", "Silent Aim", function() return CFG.aim.silentAim end, function(v)
    CFG.aim.silentAim = v
    if v then
        if not installSilentAim() then log("silent aim failed") end
    else
        removeSilentAim()
    end
end)
slider("aim", "Silent FOV", 20, 600, function() return CFG.aim.silentFOV end, function(v) CFG.aim.silentFOV = v end)
row("aim", "Spinbot", function() return CFG.aim.spinbot end, function(v) CFG.aim.spinbot = v end)
slider("aim", "Spin Speed", 1, 100, function() return CFG.aim.spinSpeed end, function(v) CFG.aim.spinSpeed = v end)
slider("aim", "FOV", 20, 600, function() return CFG.aim.fov end, function(v) CFG.aim.fov = v end)
slider("aim", "Speed", 1, 100, function() return CFG.aim.speed end, function(v) CFG.aim.speed = v end)
slider("aim", "Sens", 10, 400, function() return CFG.aim.sens end, function(v) CFG.aim.sens = v end)


header("weapon", "WEAPON")
row("weapon", "Instant Reload", function() return CFG.weapon.instantReload end, function(v) CFG.weapon.instantReload = v end)
row("weapon", "No Shoot Cooldown", function() return CFG.weapon.noShootCooldown end, function(v) CFG.weapon.noShootCooldown = v end)
row("weapon", "Rapid Fire", function() return CFG.weapon.rapidFire end, function(v) CFG.weapon.rapidFire = v end)
row("weapon", "No Recoil", function() return CFG.weapon.noRecoil end, function(v) CFG.weapon.noRecoil = v end)
row("weapon", "No Spread", function() return CFG.weapon.noSpread end, function(v) CFG.weapon.noSpread = v end)
row("weapon", "Instant Equip", function() return CFG.weapon.instantEquip end, function(v) CFG.weapon.instantEquip = v end)
row("weapon", "Infinite Ammo", function() return CFG.weapon.infiniteAmmo end, function(v) CFG.weapon.infiniteAmmo = v end)
row("weapon", "Remove Cooldowns", function() return CFG.weapon.removeCooldowns end, function(v) CFG.weapon.removeCooldowns = v end)
row("weapon", "Auto Heal", function() return CFG.weapon.autoHeal end, function(v) CFG.weapon.autoHeal = v end)
slider("weapon", "Auto Heal HP", 10, 90, function() return CFG.weapon.autoHealHP end, function(v) CFG.weapon.autoHealHP = v end)
actionRow("weapon", "Force rescan GC", function()
    local n = scanGC()
    log("GC rescan: " .. tostring(n) .. " entries")
end)


header("movement", "MOVEMENT")
row("movement", "Auto BHop", function() return CFG.movement.autoBHop end, function(v) CFG.movement.autoBHop = v end)
row("movement", "Jump Boost", function() return CFG.movement.jumpBoost end, function(v) CFG.movement.jumpBoost = v end)
slider("movement", "Jump Power", 10, 200, function() return CFG.movement.jumpPower end, function(v) CFG.movement.jumpPower = v end)
row("movement", "Infinite Jump", function() return CFG.movement.infiniteJump end, function(v) CFG.movement.infiniteJump = v end)
row("movement", "Speed Boost", function() return CFG.speed.enabled end, function(v)
    CFG.speed.enabled = v
    if not v and speedHum then speedHum.WalkSpeed = 16 end
end)
slider("movement", "Speed Value", 16, 200, function() return CFG.speed.value end, function(v) CFG.speed.value = v end)
row("movement", "Noclip", function() return CFG.noclip.enabled end, function(v)
    CFG.noclip.enabled = v
    if v then if noclipStart then noclipStart() end else if noclipStop then noclipStop() end end
end)
row("movement", "Custom FOV", function() return CFG.fovOverride.enabled end, function(v) CFG.fovOverride.enabled = v end)
slider("movement", "FOV Value", 70, 250, function() return CFG.fovOverride.value end, function(v) CFG.fovOverride.value = v end)


header("misc", "MISC")
actionRow("misc", "Reload Players (ESP+aim)", function() if reloadPlayers then pcall(reloadPlayers, false) end end)
row("misc", "Auto-Reload on Loss", function() return CFG.aim.autoReload end, function(v) CFG.aim.autoReload = v end)
actionRow("misc", "Rescan spawns", function() if rescanSpawns then pcall(rescanSpawns) end end)
actionRow("misc", "Clear marks", function() forced = {}; pcall(refreshTeams) end)
actionRow("misc", "Dump to console", function() if dumpTeams then pcall(dumpTeams) end end)
header("misc", "KATANA")
row("misc", "Auto Katana", function() return CFG.katana.enabled end, function(v) CFG.katana.enabled = v end)
slider("misc", "Katana Range", 5, 50, function() return CFG.katana.range end, function(v) CFG.katana.range = v end)
header("misc", "HITBOX (visual)")
row("misc", "Enemy Hitbox", function() return CFG.hitbox.enemy.enabled end, function(v)
    CFG.hitbox.enemy.enabled = v
    if not v and restoreHitboxes then restoreHitboxes("enemy") end
end)
slider("misc", "Enemy Size", 1, 10, function() return CFG.hitbox.enemy.size end, function(v) CFG.hitbox.enemy.size = v end)
row("misc", "Self Hitbox", function() return CFG.hitbox.self.enabled end, function(v)
    CFG.hitbox.self.enabled = v
    if not v and restoreHitboxes then restoreHitboxes("self") end
end)
slider("misc", "Self Size", 1, 10, function() return math.floor(CFG.hitbox.self.size * 10) end, function(v) CFG.hitbox.self.size = v / 10 end)


header("config", "CONFIG")
actionRow("config", "Save Config", function() saveConfig(false) end)
actionRow("config", "Load Config", function()
    if loadConfig(false) then
        for _, p in ipairs(paintRows) do pcall(p) end
        if applyMode then pcall(applyMode) end
        if rebuildClicker then pcall(rebuildClicker) end
    end
end)
actionRow("config", "Reset Config", function()
    local defaults = {
        enabled = true, boxes = true, names = true, distance = true, health = true,
        tracers = false, weaponESP = false, arrows = false, hideDead = true,
        maxDist = 800, teamColor = true, allyDist = 15,
        ui = { x = 60, y = 60, tab = "visuals", open = true },
        speed = { enabled = false, value = 60 },
        fovOverride = { enabled = false, value = 120 },
        aim = {
            enabled = true, speed = 50, fov = 250, sens = 150, mode = "auto",
            wallCheck = true, prediction = false, circle = true,
            autoFire = true, click = "auto", sniperMode = false, closest = false,
            instant = false, fovUnlim = false, always360 = false,
            sniperDelay = 0.15, sniperFov = 30, sniperOnly = true,
            wallbang = false, autoReload = true, silentAim = false,
            silentFOV = 200, spinbot = false, spinSpeed = 30,
            aimKey = "RMB", triggerBot = true, triggerFOV = 2.5, triggerDelay = 0.0,
        },
        weapon = {
            instantReload = false, noShootCooldown = false, rapidFire = false,
            noRecoil = false, noSpread = false, instantEquip = false,
            infiniteAmmo = false, autoHeal = false, autoHealHP = 35,
            removeCooldowns = false,
        },
        movement = {
            autoBHop = false, jumpBoost = false, jumpPower = 50, infiniteJump = false,
        },
        noclip = { enabled = false, key = "N" },
        hitbox = { enemy = { enabled = false, size = 3, transparency = 0.7 },
                   self = { enabled = false, size = 0.5, transparency = 0 } },
        katana = { enabled = false, range = 15, key = "F" },
    }
    applyLoaded(defaults)
    for _, p in ipairs(paintRows) do pcall(p) end
    if applyMode then pcall(applyMode) end
    if rebuildClicker then pcall(rebuildClicker) end
    saveConfig(true)
    log("config reset")
end)
header("config", "COLOR")
colorSlider("config", "ESP", function() return CFG.color end, function(c) CFG.color = c end)
header("config", "DIAGNOSTICS")
do
    local diag = Instance.new("TextLabel")
    diag.Size = UDim2.new(1, 0, 0, 120)
    diag.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    diag.BorderSizePixel = 0
    diag.Font = Enum.Font.Code
    diag.TextSize = 11
    diag.TextColor3 = Color3.fromRGB(200, 200, 205)
    diag.TextXAlignment = Enum.TextXAlignment.Left
    diag.TextYAlignment = Enum.TextYAlignment.Top
    diag.Text = string.format(
        "  Drawing:   %s\n  MouseMove: %s\n  FS:        %s\n  VIM:       %s\n  VirtualUser: %s\n  getgc:     %s\n  hook:      %s\n  silent:    %s\n  mode:      %s\n  click:     %s",
        tostring(CAPS.drawing), tostring(CAPS.mousemove), tostring(CAPS.fs),
        tostring(CAPS.vim), tostring(CAPS.vu), tostring(CAPS.gc),
        tostring(CAPS.hook), tostring(CAPS.silent), tostring(aimMode), tostring(clickMode)
    )
    diag.Parent = holder
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(0, 5); dc.Parent = diag
    rowTags[diag] = "diagnostics"
    addToTab("config", diag)
end
actionRow("config", "UNLOAD SCRIPT", function()
    local f = getgenv()[UNLOAD_KEY]
    if f then pcall(f) end
end)


searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = searchBox.Text:lower()
    for obj, tag in pairs(rowTags) do
        if obj and obj.Parent then
            if q == "" or string.find(tag, q, 1, true) then
                obj.Visible = true
            else
                obj.Visible = false
            end
        end
    end
    if q ~= "" then
        
        for name, list in pairs(tabs) do
            for _, obj in ipairs(list) do
                if obj and obj.Parent then
                    local tag = rowTags[obj]
                    if tag and string.find(tag, q, 1, true) then
                        obj.Visible = true
                    end
                end
            end
        end
    else
        setTabVisible(currentTab)
    end
end)


setTabVisible(currentTab)


local drag, dragStart, startPos
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        drag, dragStart, startPos = true, i.Position, frame.Position
    end
end)
table.insert(conns, UIS.InputChanged:Connect(function(i)
    if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        frame.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
    end
end))
table.insert(conns, UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 and drag then
        drag = false
        CFG.ui.x = frame.Position.X.Offset
        CFG.ui.y = frame.Position.Y.Offset
        saveConfig(true)
    end
end))


local fpsAccum, fpsFrames, fpsLast = 0, 0, tick()
table.insert(conns, RunService.RenderStepped:Connect(function(dt)
    fpsAccum = fpsAccum + dt
    fpsFrames = fpsFrames + 1
    if fpsAccum >= 0.5 then
        local fps = math.floor(fpsFrames / fpsAccum)
        fpsLabel.Text = "FPS " .. tostring(fps)
        fpsLabel.TextColor3 = fps >= 50 and Color3.fromRGB(0, 230, 140)
            or (fps >= 30 and Color3.fromRGB(255, 200, 50)
            or Color3.fromRGB(255, 80, 80))
        fpsAccum = 0; fpsFrames = 0
    end
end))


table.insert(conns, RunService.Heartbeat:Connect(function()
    
end))


if HAS_FS then
    if loadConfig(true) then
        for _, p in ipairs(paintRows) do pcall(p) end
        if applyMode then pcall(applyMode) end
        if rebuildClicker then pcall(rebuildClicker) end
        
        if CFG.speed.enabled then
            local c = LP.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h and bindSpeedHum then bindSpeedHum(h) end
        end
        if CFG.noclip.enabled and noclipStart then noclipStart() end
        if CFG.aim.silentAim then pcall(installSilentAim) end
    end
end


local autosaveClock = 0
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
    autosaveClock = autosaveClock + dt
    if autosaveClock >= 5 then
        autosaveClock = 0
        saveConfig(true)
    end
end))


local _prevUnload = getgenv()[UNLOAD_KEY]
getgenv()[UNLOAD_KEY] = function()
    if _prevUnload then pcall(_prevUnload) end
    pcall(noclipStop)
    if speedConn then pcall(function() speedConn:Disconnect() end) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    if gui then pcall(function() gui:Destroy() end) end
    kill(fovCircle)
end

log("Part 3/3 loaded — movement, heartbeat, hotkeys, UI ready. Script fully loaded.")