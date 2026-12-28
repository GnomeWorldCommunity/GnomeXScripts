local CURRENT_VERSION = "1.0.0"
local VERSION_URL = "https://raw.githubusercontent.com/GnomeWorldCommunity/GnomeXScripts/refs/heads/rivals-Xeno-roblox/version.json"

local function parseVer(v)
    local t = {}
    for n in tostring(v):gmatch("%d+") do t[#t+1] = tonumber(n) end
    return t
end

local function isNewer(lat, cur)
    local a, b = parseVer(cur), parseVer(lat)
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if y > x then return true end
        if y < x then return false end
    end
    return false
end

local function guiParent()
    local ok, h = pcall(gethui)
    if ok and h then return h end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

local function showUpdate(latest, url, discord, changelog)
    local gui = Instance.new("ScreenGui")
    gui.Name = "GnomeRivalsC_Update"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1001
    gui.Parent = guiParent()

    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(380, 230)
    f.Position = UDim2.new(0.5, -190, 0.5, -115)
    f.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    f.BorderSizePixel = 0
    f.Parent = gui
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(0, 210, 255); st.Thickness = 1; st.Transparency = 0.3; st.Parent = f

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    title.BorderSizePixel = 0
    title.Text = "  GNOME RIVALS C — UPDATE"
    title.TextColor3 = Color3.fromRGB(0, 210, 255)
    title.TextSize = 13
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = f
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 8); tc.Parent = title

    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -24, 0, 80)
    body.Position = UDim2.fromOffset(12, 40)
    body.BackgroundTransparency = 1
    body.Text = string.format("Вышла новая версия: %s\nТекущая: %s\n\n%s\n\nЗайди в Discord GnomeXS или скопируй ссылку.", tostring(latest), CURRENT_VERSION, tostring(changelog or ""))
    body.TextColor3 = Color3.fromRGB(230, 230, 230)
    body.TextSize = 12
    body.Font = Enum.Font.Gotham
    body.TextWrapped = true
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.Parent = f

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(1, -24, 0, 30)
    copyBtn.Position = UDim2.fromOffset(12, 130)
    copyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    copyBtn.BorderSizePixel = 0
    copyBtn.Text = "Скопировать ссылку на новую версию"
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 12
    copyBtn.Parent = f
    local bcc = Instance.new("UICorner"); bcc.CornerRadius = UDim.new(0, 6); bcc.Parent = copyBtn

    local copied = Instance.new("TextLabel")
    copied.Size = UDim2.new(1, -24, 0, 18)
    copied.Position = UDim2.fromOffset(12, 164)
    copied.BackgroundTransparency = 1
    copied.Text = ""
    copied.TextColor3 = Color3.fromRGB(60, 255, 90)
    copied.Font = Enum.Font.Gotham
    copied.TextSize = 11
    copied.Parent = f

    copyBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            pcall(setclipboard, url)
            copied.Text = "Скопировано!"
        else
            copied.Text = "Скопируй вручную: " .. url
        end
    end)

    local discordBtn = Instance.new("TextButton")
    discordBtn.Size = UDim2.new(1, -24, 0, 26)
    discordBtn.Position = UDim2.fromOffset(12, 186)
    discordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    discordBtn.BorderSizePixel = 0
    discordBtn.Text = "Открыть Discord GnomeXS"
    discordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    discordBtn.Font = Enum.Font.GothamBold
    discordBtn.TextSize = 12
    discordBtn.Parent = f
    local dcc = Instance.new("UICorner"); dcc.CornerRadius = UDim.new(0, 6); dcc.Parent = discordBtn
    discordBtn.MouseButton1Click:Connect(function()
        pcall(function() game:GetService("GuiService"):OpenUrl(discord) end)
    end)
end

local ok, raw = pcall(function() return game:HttpGet(VERSION_URL, true) end)
if not ok or not raw then
    warn("[GnomeRivalsC] failed to check updates")
    return
end

local ok2, data = pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
if not ok2 or type(data) ~= "table" then
    warn("[GnomeRivalsC] invalid version.json")
    return
end

local latest = tostring(data.version or "")
if isNewer(latest, CURRENT_VERSION) then
    showUpdate(latest, data.main or "", data.discord or "", data.changelog or "")
    return
end

local main = data.main
if type(main) ~= "string" or main == "" then
    warn("[GnomeRivalsC] no main url")
    return
end
loadstring(game:HttpGet(main, true))()
