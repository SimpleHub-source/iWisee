-- iWiseeHUB LOADER: one script for every game, with a key system.
-- Games are listed in games.lua, keys in keys.lua. This file rarely needs a change.
-- Keep the last line: -- END iWiseeHUB
local BASE = "https://raw.githubusercontent.com/SimpleHub-source/iWisee/refs/heads/main/"
local KEY_FILE = "iWiseeHub_key.txt"

local env = _G
if getgenv then env = getgenv() end
if env.IWISEE_LOADER then pcall(env.IWISEE_LOADER) end
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

-- ---------------- look ----------------
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(8, 8, 10)
local CARD = Color3.fromRGB(18, 18, 22)
local SOFT = Color3.fromRGB(140, 140, 152)

local function set(o, key, value)
    pcall(function() o[key] = value end)
end

local function new(class, parent, props)
    local o = Instance.new(class)
    for key, value in pairs(props) do set(o, key, value) end
    o.Parent = parent
    return o
end

local function corner(o, radius)
    pcall(function() new("UICorner", o, { CornerRadius = UDim.new(0, radius) }) end)
end

local function stroke(o, fade)
    pcall(function()
        local s = Instance.new("UIStroke")
        set(s, "Color", WHITE)
        set(s, "Transparency", fade)
        set(s, "Thickness", 1)
        pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
        s.Parent = o
    end)
end

local function frame(parent, x, y, w, h, color, radius)
    local f = new("Frame", parent, {
        Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
        BackgroundColor3 = color, BorderSizePixel = 0,
    })
    if radius then corner(f, radius) end
    return f
end

local function label(parent, x, y, w, h, content, size, color)
    return new("TextLabel", parent, {
        Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = content, TextColor3 = color or WHITE,
        TextSize = size, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center,
    })
end

local function button(parent, x, y, w, h, content, size, light)
    local b = new("TextButton", parent, {
        Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
        BackgroundColor3 = light and WHITE or CARD, BorderSizePixel = 0, AutoButtonColor = false,
        Text = content, TextColor3 = light and BLACK or WHITE, TextSize = size, Font = Enum.Font.GothamBold,
    })
    corner(b, 9)
    if not light then stroke(b, 0.8) end
    return b
end

local gui = new("ScreenGui", LP:WaitForChild("PlayerGui"), {
    Name = "iWiseeHubLoader", ResetOnSpawn = false, DisplayOrder = 1000000, IgnoreGuiInset = true,
})
local conns = {}
local function close()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    env.IWISEE_LOADER = nil
end
env.IWISEE_LOADER = close
local function connect(signal, fn)
    conns[#conns + 1] = signal:Connect(fn)
end

local WIDTH, HEIGHT = 320, 250
local window = frame(gui, 0, 0, WIDTH, HEIGHT, BLACK, 16)
set(window, "AnchorPoint", Vector2.new(0.5, 0.5))
window.Position = UDim2.new(0.5, 0, 0.5, 0)
set(window, "Active", true)
stroke(window, 0.7)
pcall(function()
    local view = workspace.CurrentCamera.ViewportSize
    local scale = math.min(1, (view.X - 16) / WIDTH, (view.Y - 40) / HEIGHT)
    if scale < 1 and scale > 0.4 then new("UIScale", window, { Scale = scale }) end
end)

local badge = frame(window, 14, 12, 30, 30, WHITE, 8)
label(badge, 0, 0, 30, 30, "iW", 14, BLACK)
local title = label(window, 52, 11, 200, 18, "iWiseeHUB", 17)
title.TextXAlignment = Enum.TextXAlignment.Left
local subtitle = label(window, 52, 30, 200, 12, "LOADER", 9, SOFT)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
local closeButton = button(window, WIDTH - 40, 12, 28, 26, "×", 17)
connect(closeButton.MouseButton1Click, close)

local status = label(window, 14, HEIGHT - 34, WIDTH - 28, 26, "Connecting...", 10, SOFT)
set(status, "TextWrapped", true)
local function say(message) status.Text = message end

local body = nil
local function page()
    if body then body:Destroy() end
    body = frame(window, 14, 52, WIDTH - 28, HEIGHT - 90, BLACK)
    body.BackgroundTransparency = 1
    return body
end

-- drag by the title area
local held, from, origin = nil, nil, nil
local handle = frame(window, 0, 0, WIDTH - 48, 48, BLACK)
handle.BackgroundTransparency = 1
set(handle, "Active", true)
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
connect(handle.InputBegan, function(i)
    if isPress(i) then held, from, origin = i, i.Position, window.Position end
end)
connect(UIS.InputChanged, function(i)
    if held and (i == held or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local dx, dy = i.Position.X - from.X, i.Position.Y - from.Y
        window.Position = UDim2.new(origin.X.Scale, origin.X.Offset + dx, origin.Y.Scale, origin.Y.Offset + dy)
    end
end)
connect(UIS.InputEnded, function(i)
    if held and (i == held or i.UserInputType == Enum.UserInputType.MouseButton1) then held = nil end
end)

-- ---------------- downloading ----------------
local function download(file)
    local ok, source = pcall(function() return game:HttpGet(BASE .. file) end)
    if not ok or type(source) ~= "string" or source == "" or source:sub(1, 3) == "404" then
        return nil, "cannot download " .. file
    end
    local compiler = loadstring
    if type(compiler) ~= "function" then return nil, "this executor has no loadstring" end
    local fn, problem = compiler(source)
    if not fn then return nil, file .. " is broken: " .. tostring(problem):sub(1, 80) end
    return fn
end

local function fetchTable(file)
    local fn, problem = download(file)
    if not fn then return nil, problem end
    local ok, value = pcall(fn)
    if ok and type(value) == "table" then return value end
    return nil, file .. " has a mistake: " .. tostring(value):sub(1, 80)
end

-- ---------------- keys ----------------
-- same function as in keymaker.lua
local function hash(text)
    local h = 2166136261
    text = "iWisee|" .. text
    for i = 1, #text do
        h = bit32.bxor(h, string.byte(text, i))
        local low, high = h % 65536, math.floor(h / 65536)
        h = (low * 16777619 + (high * 16777619) % 65536 * 65536) % 4294967296
    end
    return string.format("%08x", h)
end

local function trim(text)
    return (tostring(text):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- true when the key is in keys.lua and not expired (dates are read in WIB, UTC+7)
local function checkKey(keys, typed)
    typed = trim(typed)
    if typed == "" then return false, "Type your key first" end
    local mine = hash(typed)
    for _, entry in ipairs(keys.keys or {}) do
        if entry.hash == mine then
            if entry.expires and os.date("!%Y-%m-%d", os.time() + 7 * 3600) > entry.expires then
                return false, "This key has expired, get a new one"
            end
            return true, entry.expires and ("Key valid until " .. entry.expires) or "Key accepted"
        end
    end
    return false, "Wrong key"
end

local function savedKey()
    local ok, value = pcall(function()
        if isfile and not isfile(KEY_FILE) then return "" end
        return readfile(KEY_FILE)
    end)
    return ok and type(value) == "string" and trim(value) or ""
end

local function saveKey(value)
    pcall(function() writefile(KEY_FILE, value) end)
end

-- ---------------- games ----------------
local function clean(text)
    return " " .. trim(tostring(text):lower():gsub("[^%w]+", " ")) .. " "
end

local function findGame(games, gameName)
    -- 1) by number, the surest way
    for _, entry in ipairs(games) do
        for _, id in ipairs(entry.ids or {}) do
            if id == game.PlaceId or id == game.GameId then return entry end
        end
    end
    -- 2) by the name of the game
    if not gameName then return nil end
    local name = clean(gameName)
    for _, entry in ipairs(games) do
        for _, word in ipairs(entry.match or {}) do
            local wanted = clean(word)
            -- a single word must stand alone, a phrase may continue ("animal" also fits "animals")
            if not trim(wanted):find(" ") then
                if name:find(wanted, 1, true) then return entry end
            elseif name:find(wanted:sub(1, -2), 1, true) then
                return entry
            end
        end
    end
    return nil
end

local busy = false
local function run(entry)
    if busy then return true end
    busy = true
    say("Loading " .. entry.name .. "...")
    local fn, problem = download(entry.file)
    if not fn then
        busy = false
        say(problem)
        return false
    end
    close()
    local ok, message = pcall(fn)
    if not ok then warn("[iWiseeHUB] " .. entry.name .. ": " .. tostring(message)) end
    return true
end

local function showList(games)
    local root = page()
    subtitle.Text = "CHOOSE A GAME"
    local scroll = new("ScrollingFrame", root, {
        Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 1, -34), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, #games * 34),
    })
    for i, entry in ipairs(games) do
        local b = button(scroll, 1, (i - 1) * 34 + 1, WIDTH - 36, 30, entry.name, 12)
        connect(b.MouseButton1Click, function() run(entry) end)
    end
    local copyId = button(root, 0, HEIGHT - 90 - 28, WIDTH - 28, 28, "COPY GAME ID", 11)
    connect(copyId.MouseButton1Click, function()
        local content = "PlaceId " .. tostring(game.PlaceId) .. " | ids = { " .. tostring(game.GameId) .. " }"
        local copy = setclipboard or toclipboard
        if copy and pcall(copy, content) then
            say("Copied: " .. content)
        else
            say(content)
        end
    end)
    say("This game was not recognised. Pick one.")
end

local function openGame(games)
    say("Looking for your game...")
    local gameName = nil
    local entry = findGame(games, nil)
    if not entry then
        pcall(function()
            gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
        end)
        entry = findGame(games, gameName)
    end
    if entry then
        if not run(entry) then
            local problem = status.Text
            showList(games)
            say(problem)
        end
    else
        showList(games)
    end
end

local function showKey(keys, games, message)
    local root = page()
    subtitle.Text = "KEY SYSTEM"
    local box = new("TextBox", root, {
        Position = UDim2.new(0, 0, 0, 14), Size = UDim2.new(0, WIDTH - 28, 0, 38), BackgroundColor3 = CARD,
        BorderSizePixel = 0, Text = "", PlaceholderText = "Paste your key here", TextColor3 = WHITE,
        TextSize = 13, Font = Enum.Font.GothamBold, ClearTextOnFocus = false,
    })
    corner(box, 9)
    stroke(box, 0.7)
    local check = button(root, 0, 66, 141, 36, "CHECK KEY", 12, true)
    local get = button(root, 151, 66, 141, 36, "GET KEY", 12)
    local note = label(root, 0, 112, WIDTH - 28, 40, keys.note or "", 10, SOFT)
    set(note, "TextWrapped", true)
    say(message)

    local lastTry = -10
    connect(check.MouseButton1Click, function()
        if os.clock() - lastTry < 1.5 then return end
        lastTry = os.clock()
        local good, answer = checkKey(keys, box.Text)
        say(answer)
        if good then
            saveKey(trim(box.Text))
            task.spawn(openGame, games)
        end
    end)
    connect(get.MouseButton1Click, function()
        local link = keys.link or ""
        local copy = setclipboard or toclipboard
        if link ~= "" and copy and pcall(copy, link) then
            say("Link copied, open it in your browser")
        else
            say(link ~= "" and link or "No key link has been set")
        end
    end)
end

local function start()
    say("Connecting...")
    local games, gamesProblem = fetchTable("games.lua")
    local keys, keysProblem = fetchTable("keys.lua")
    if not games or not keys then
        local root = page()
        local again = button(root, 0, 56, WIDTH - 28, 38, "TRY AGAIN", 12, true)
        connect(again.MouseButton1Click, function() task.spawn(start) end)
        say(gamesProblem or keysProblem)
        return
    end
    local saved = savedKey()
    if saved ~= "" then
        local good, answer = checkKey(keys, saved)
        if good then
            openGame(games)
            return
        end
        showKey(keys, games, answer)
    else
        showKey(keys, games, "Enter your key to continue")
    end
end

task.spawn(function()
    local ok, message = pcall(start)
    if not ok then
        say("Loader error: " .. tostring(message):sub(1, 90))
        warn("[iWiseeHUB] loader: " .. tostring(message))
    end
end)
-- END iWiseeHUB
