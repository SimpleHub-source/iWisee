-- iWiseeHUB | STARZ. Copy everything, last line: -- END iWiseeHUB
local env = _G
if getgenv then env = getgenv() end
if env.IWISEE_UNLOAD then pcall(env.IWISEE_UNLOAD) end
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local running = true
local function alive() return running end
local Conns = {}
local function connect(signal, fn)
local c = signal:Connect(fn)
Conns[#Conns + 1] = c
return c
end
local State = {
Catch = false, Reel = false, Santa = false, Drop = false, Gift = false, Sell = false, Buy = false,
Enchant = false, Astral = false, Title = false,
Mode = 1, Method = 1, Rarity = 1, SellWhen = 1, Lasso = 0, Stop = 1, AStop = 1, TitlePick = 1,
}
local MODES = { { "LEGIT" }, { "FAST 1s", 1 }, { "FAST 2s", 2 }, { "FAST 3s", 3 }, { "FAST 5s", 5 }, { "FAST 8s", 8 } }
local METHODS = { "AUTO", "GAME INPUT", "REMOTE" }
local RARITIES = { "ALL", "UNCOMMON+", "RARE+", "EPIC+", "LEGENDARY+", "SOLAR+", "MYTHIC+" }
local SELLS = { { "WHEN FULL" }, { "EVERY 1 MIN", 60 }, { "EVERY 2 MIN", 120 }, { "EVERY 5 MIN", 300 } }
local LASSOS = {
{ "FrayedRope", 0, 15 }, { "WoodenTether", 400, 20 }, { "GlassLoop", 1500, 24 }, { "BrassLoop", 3500, 32 },
{ "Moonthread", 8000, 55 }, { "CometCoil", 18000, 100 }, { "WishingWillow", 32000, 110 },
{ "CrystalWhip", 48000, 120 }, { "AstralLariat", 70000, 170 }, { "Frostbell", 150000, 240 },
{ "LodestarLoop", 160000, 230 }, { "CelestialLasso", 190000, 270 }, { "HollowLantern", 250000, 220 },
{ "SolarStaff", 320000, 330 }, { "NebulaChain", 460000, 420 }, { "MirageCrook", 540000, 450 },
{ "SunscaleGlaive", 600000, 520 }, { "DuneSerpent", 660000, 560 }, { "CraneFan", 700000, 545 },
{ "SunkenSovereign", 720000, 580 }, { "LanternLariat", 800000, 565 }, { "BlossomLasso", 950000, 590 },
{ "GlacierHalberd", 1400000, 640 }, { "StarforgeChain", 1600000, 760 }, { "FrostbiteLariat", 2000000, 700 },
{ "GlacialWarden", 2600000, 800 }, { "MyceliumWhip", 3900000, 960 }, { "SporelightLasso", 4300000, 880 },
{ "ElderbloomStaff", 6200000, 1000 }, { "MoonshroomScepter", 6900000, 950 }, { "EclipseScythe", 11500000, 1000 },
{ "SingularityCore", 22000000, 1500 }, { "InfinityLasso", 44000000, 1200 },
}
local ENCHANTS = { "Starlit", "Farreach", "Quickthread", "CalmOrbit", "GravityWell", "Corefinder", "Nightglass",
"CometHeart", "EclipsePact", "SecondDawn", "Constellation" }
local ASTRALS = { "GravityLock", "SlowOrbit", "Rhythm", "TwinCatch", "StarForge", "Echo" }
local STOPS = { "LEGENDARY", "EPIC OR BETTER" }
for _, name in ipairs(ENCHANTS) do STOPS[#STOPS + 1] = name end
local ASTOPS = { "ANY ASTRAL" }
for _, name in ipairs(ASTRALS) do ASTOPS[#ASTOPS + 1] = name end
local TITLES = { "NoviceStargazer", "SkyApprentice", "MeteorChaser", "Unbroken", "Enchanted", "StarHoarder",
"CosmicVoyager", "EternalWatcher", "HollowKeeper", "CrystalProspector", "StarPost", "ForestFriend",
"SantasHelper", "Toymaker", "Lamplighter", "NiceList", "WinterWisher", "VoidWalker", "VIP", "StarzCrew" }
local ZONES = {
{ "Meadows", "MEADOWS", 0, 30, 4 }, { "Quarry", "QUARRY", -1118, 768, 15 }, { "Sakura", "SAKURA", 923, 2159, 12 },
{ "Peaks", "PEAKS", -1000, -1050, 20 }, { "Glowcap", "GLOWCAP", 1687, 627, 30 }, { "Holly", "HOLLY (XMAS)", 1051, -914, 14 },
}
local Act = {}
local notice, noticeAt = "", -100
local problem = nil
local function toast(head, message)
notice, noticeAt = head .. ": " .. message, os.clock()
end
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(8, 8, 10)
local CARD = Color3.fromRGB(18, 18, 22)
local OFF = Color3.fromRGB(44, 44, 52)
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
local function stroke(o, fade, width)
pcall(function()
local s = Instance.new("UIStroke")
set(s, "Color", WHITE)
set(s, "Transparency", fade)
set(s, "Thickness", width or 1)
pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
s.Parent = o
end)
end
local function frame(parent, x, y, w, h, color, radius)
local f = new("Frame", parent, {
Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
BackgroundColor3 = color or BLACK, BorderSizePixel = 0,
})
if radius then corner(f, radius) end
return f
end
local function text(parent, x, y, w, h, content, size, color, class)
local o = new(class or "TextLabel", parent, {
Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
BackgroundTransparency = 1, BorderSizePixel = 0, Text = content,
TextColor3 = color or WHITE, TextSize = size, Font = Enum.Font.GothamBold,
TextXAlignment = Enum.TextXAlignment.Left,
})
return o
end
local function italic(o, content)
pcall(function() o.RichText = true end)
local ok, rich = pcall(function() return o.RichText end)
o.Text = (ok and rich == true) and ("<i>" .. content .. "</i>") or content
end
local function button(parent, x, y, w, h, content, size, radius)
local b = new("TextButton", parent, {
Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
BackgroundColor3 = CARD, BorderSizePixel = 0, AutoButtonColor = false,
Text = content, TextColor3 = WHITE, TextSize = size, Font = Enum.Font.GothamBold,
})
corner(b, radius or 8)
return b
end
local function isPress(i)
return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
local function draggable(handle, target)
local held, from, origin, moved = nil, nil, nil, false
connect(handle.InputBegan, function(i)
if isPress(i) then
held, from, origin, moved = i, i.Position, target.Position, false
end
end)
connect(UIS.InputChanged, function(i)
if not held then return end
if i == held or (held.UserInputType == Enum.UserInputType.MouseButton1
and i.UserInputType == Enum.UserInputType.MouseMovement) then
local dx, dy = i.Position.X - from.X, i.Position.Y - from.Y
if math.abs(dx) > 7 or math.abs(dy) > 7 then moved = true end
if moved then
target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + dx, origin.Y.Scale, origin.Y.Offset + dy)
end
end
end)
connect(UIS.InputEnded, function(i)
if held and (i == held or i.UserInputType == Enum.UserInputType.MouseButton1) then held = nil end
end)
return function() return moved end
end
local function screen(name, order)
local g = new("ScreenGui", LP:WaitForChild("PlayerGui"), {
Name = name, ResetOnSpawn = false, DisplayOrder = order, IgnoreGuiInset = true,
})
return g
end
local WIDTH, HEIGHT, INNER = 420, 302, 396
local Gui = screen("iWiseeHub", 999999)
local loadingGui = nil
env.IWISEE_UNLOAD = function()
running = false
for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
pcall(function() Gui:Destroy() end)
pcall(function() loadingGui:Destroy() end)
end
local window = frame(Gui, 0, 0, WIDTH, HEIGHT, BLACK, 14)
window.Visible = false
set(window, "AnchorPoint", Vector2.new(0.5, 0.5))
window.Position = UDim2.new(0.5, 0, 0.5, 0)
set(window, "Active", true)
stroke(window, 0.72)
pcall(function()
local view = workspace.CurrentCamera.ViewportSize
local scale = math.min(1, (view.X - 16) / WIDTH, (view.Y - 60) / HEIGHT)
if scale < 1 and scale > 0.4 then new("UIScale", window, { Scale = scale }) end
end)
local header = frame(window, 0, 0, WIDTH, 48)
header.BackgroundTransparency = 1
set(header, "Active", true)
local logo = frame(header, 12, 10, 30, 30, WHITE, 8)
local mark = text(logo, 0, 0, 30, 30, "iW", 14, BLACK)
mark.TextXAlignment = Enum.TextXAlignment.Center
italic(mark, "iW")
italic(text(header, 52, 9, 220, 18, "iWiseeHUB", 17), "iWiseeHUB")
text(header, 52, 28, 270, 12, "S T A R Z", 9, SOFT)
local hideButton = button(header, WIDTH - 72, 11, 28, 26, "—", 13)
local closeButton = button(header, WIDTH - 40, 11, 28, 26, "×", 17)
stroke(hideButton, 0.85)
stroke(closeButton, 0.85)
draggable(header, window)
local line = frame(window, 12, 48, INNER, 1, WHITE)
line.BackgroundTransparency = 0.82
pcall(function()
new("UIGradient", line, { Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
}) })
end)
local tabBar = frame(window, 12, 56, INNER, 28, CARD, 9)
local pages, tabs = {}, {}
local function selectTab(name)
for key, page in pairs(pages) do
local on = key == name
page.Visible = on
tabs[key].BackgroundColor3 = on and WHITE or CARD
tabs[key].TextColor3 = on and BLACK or SOFT
end
end
for i, name in ipairs({ "FARM", "EVENT", "TRAVEL", "SHOP", "GEAR", "INFO" }) do
local b = button(tabBar, 3 + (i - 1) * 65, 3, 64, 22, name, 10, 7)
tabs[name] = b
local page = frame(window, 12, 92, INNER, 180)
page.BackgroundTransparency = 1
pages[name] = page
connect(b.MouseButton1Click, function() selectTab(name) end)
end
local function switch(card, x, y, key)
local track = frame(card, x, y, 38, 18, OFF, 9)
local knob = frame(track, 2, 2, 14, 14, SOFT, 7)
local function paint()
local on = State[key]
track.BackgroundColor3 = on and WHITE or OFF
knob.BackgroundColor3 = on and BLACK or SOFT
local goal = UDim2.new(0, on and 22 or 2, 0, 2)
local ok = pcall(function()
game:GetService("TweenService"):Create(knob, TweenInfo.new(0.15), { Position = goal }):Play()
end)
if not ok then knob.Position = goal end
end
paint()
local function flipIt()
State[key] = not State[key]
paint()
if Act[key] then Act[key](State[key]) end
end
return flipIt, track
end
local function toggle(page, row, title, hint, key)
local card = button(pages[page], 0, (row - 1) * 36, INNER, 33, "", 1, 9)
stroke(card, 0.9)
text(card, 12, 3, 300, 15, title, 12)
local sub = text(card, 12, 18, 320, 12, hint, 9, SOFT)
set(sub, "Font", Enum.Font.Gotham)
local flipIt = switch(card, INNER - 52, 7, key)
connect(card.MouseButton1Click, flipIt)
end
local function selector(page, row, label, change, key)
local card = frame(pages[page], 0, (row - 1) * 36, INNER, 33, CARD, 9)
stroke(card, 0.9)
local shift = key and 48 or 0
local shownText = text(card, 12, 0, 296 - shift, 33, "", 11)
set(shownText, "TextTruncate", Enum.TextTruncate.AtEnd)
local left = button(card, INNER - 80 - shift, 5, 32, 23, "<", 14, 6)
local right = button(card, INNER - 42 - shift, 5, 32, 23, ">", 14, 6)
stroke(left, 0.7)
stroke(right, 0.7)
local function paint() shownText.Text = label() end
paint()
connect(left.MouseButton1Click, function() change(-1) paint() end)
connect(right.MouseButton1Click, function() change(1) paint() end)
if key then
local hit = button(card, INNER - 46, 3, 42, 27, "", 1, 9)
hit.BackgroundTransparency = 1
local flipIt = switch(hit, 2, 5, key)
connect(hit.MouseButton1Click, flipIt)
end
return paint
end
local function cycle(key, list, step)
State[key] = (State[key] - 1 + step) % #list + 1
end
local function action(page, x, row, w, content, fn)
local b = button(pages[page], x, (row - 1) * 36, w, 33, content, 11, 9)
stroke(b, 0.8)
connect(b.MouseButton1Click, fn)
return b
end
local function panel(page, row, height)
local card = frame(pages[page], 0, (row - 1) * 36, INNER, height, CARD, 9)
stroke(card, 0.9)
local o = text(card, 12, 6, INNER - 24, height - 12, "", 10, SOFT)
set(o, "Font", Enum.Font.Gotham)
set(o, "TextYAlignment", Enum.TextYAlignment.Top)
set(o, "TextWrapped", true)
return o
end
toggle("FARM", 1, "Auto Perfect Catch Star", "Aims at your star, full charge, throws", "Catch")
toggle("FARM", 2, "Auto Reel Mini Game", "Keeps the star inside your zone", "Reel")
selector("FARM", 3, function() return "Reel mode: " .. MODES[State.Mode][1] end,
function(step) cycle("Mode", MODES, step) end)
selector("FARM", 4, function() return "Target rarity: " .. RARITIES[State.Rarity] end,
function(step) cycle("Rarity", RARITIES, step) end)
selector("FARM", 5, function() return "Cast method: " .. METHODS[State.Method] end,
function(step) cycle("Method", METHODS, step) end)
toggle("EVENT", 1, "Auto Santa Presents", "Lassos Santa's falling presents first", "Santa")
toggle("EVENT", 2, "Auto Collect Dropped Presents", "Goes to presents on the ground and opens them", "Drop")
toggle("EVENT", 3, "Auto Daily Christmas Gift", "Today's present at the Christmas tree", "Gift")
local eventText = panel("EVENT", 4, 69)
for i, zone in ipairs(ZONES) do
action("TRAVEL", (i - 1) % 2 * 202, math.floor((i - 1) / 2) + 1, 194, zone[2], function()
if Act.Travel then Act.Travel(zone) end
end)
end
action("TRAVEL", 0, 4, INNER, "BACK TO LAST SPOT", function() if Act.Back then Act.Back() end end)
toggle("SHOP", 1, "Auto Sell Stars", "Sells everything at once", "Sell")
selector("SHOP", 2, function() return "Sell: " .. SELLS[State.SellWhen][1] end,
function(step) cycle("SellWhen", SELLS, step) end)
action("SHOP", 0, 3, INNER, "SELL ALL NOW", function() if Act.SellNow then Act.SellNow() end end)
selector("SHOP", 4, function()
local pick = LASSOS[State.Lasso]
return "Buy lasso: " .. (pick and pick[1] or "NEXT UPGRADE")
end, function(step) State.Lasso = (State.Lasso + step) % (#LASSOS + 1) end, "Buy")
local shopText = panel("SHOP", 5, 33)
selector("GEAR", 1, function() return "Enchant until: " .. STOPS[State.Stop] end,
function(step) cycle("Stop", STOPS, step) end, "Enchant")
selector("GEAR", 2, function() return "Astral until: " .. ASTOPS[State.AStop] end,
function(step) cycle("AStop", ASTOPS, step) end, "Astral")
selector("GEAR", 3, function() return "Title: " .. TITLES[State.TitlePick] end,
function(step) cycle("TitlePick", TITLES, step) end, "Title")
local gearText = panel("GEAR", 4, 69)
local infoCard = frame(pages.INFO, 0, 0, INNER, 134, CARD, 9)
stroke(infoCard, 0.9)
local info = text(infoCard, 12, 8, INNER - 24, 118, "Loading...", 11)
set(info, "Font", Enum.Font.Gotham)
set(info, "TextYAlignment", Enum.TextYAlignment.Top)
set(info, "TextWrapped", true)
local recordButton = button(pages.INFO, 0, 142, 194, 32, "RECORD ACTIONS: OFF", 10, 9)
stroke(recordButton, 0.85)
connect(recordButton.MouseButton1Click, function()
local on = Act.Record and Act.Record()
recordButton.Text = on and "RECORD ACTIONS: ON" or "RECORD ACTIONS: OFF"
end)
local copyButton = button(pages.INFO, 202, 142, 194, 32, "COPY REPORT", 11, 9)
stroke(copyButton, 0.6)
local dot = frame(window, 14, HEIGHT - 17, 6, 6, SOFT, 3)
local status = text(window, 26, HEIGHT - 23, 270, 18, "Starting...", 10, SOFT)
set(status, "Font", Enum.Font.Gotham)
set(status, "TextTruncate", Enum.TextTruncate.AtEnd)
local counter = text(window, WIDTH - 112, HEIGHT - 23, 100, 18, "CAUGHT  0", 10)
set(counter, "TextXAlignment", Enum.TextXAlignment.Right)
selectTab("FARM")
connect(copyButton.MouseButton1Click, function()
local content = problem or "[iWiseeHUB] features are still loading"
if Act.Report then
local ok, value = pcall(Act.Report)
content = ok and value or (content .. "\nreport failed: " .. tostring(value))
end
local copy = setclipboard or toclipboard
if copy and pcall(copy, content) then
toast("Report", "copied, paste it in the chat")
else
toast("Report", "clipboard is not supported")
print(content)
end
status.Text = notice
end)
local floating = button(Gui, 0, 0, 46, 46, "iW", 15, 23)
floating.Position = UDim2.new(0, 12, 0.32, 0)
floating.BackgroundColor3 = BLACK
floating.Visible = false
italic(floating, "iW")
stroke(floating, 0.25, 1.5)
local floatMoved = draggable(floating, floating)
local function flip()
window.Visible = not window.Visible
end
connect(floating.MouseButton1Click, function()
if not floatMoved() then flip() end
end)
connect(hideButton.MouseButton1Click, flip)
connect(UIS.InputBegan, function(i, typing)
if not typing and i.KeyCode == Enum.KeyCode.RightShift then flip() end
end)
local closeAsked = -100
connect(closeButton.MouseButton1Click, function()
if os.clock() - closeAsked < 2 then
env.IWISEE_UNLOAD()
else
closeAsked = os.clock()
closeButton.Text = "?"
task.delay(2, function() if alive() then closeButton.Text = "×" end end)
end
end)
local shown = false
local function showWindow()
pcall(function() loadingGui:Destroy() end)
if shown or not alive() then return end
shown = true
window.Visible = true
floating.Visible = true
end
task.spawn(function()
local ok = pcall(function()
loadingGui = screen("iWiseeHubLoading", 1000000)
local shade = new("Frame", loadingGui, {
Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 0.35, BorderSizePixel = 0,
})
local card = frame(shade, 0, 0, 290, 158, BLACK, 16)
set(card, "AnchorPoint", Vector2.new(0.5, 0.5))
card.Position = UDim2.new(0.5, 0, 0.5, 0)
stroke(card, 0.7)
local badge = frame(card, 123, 16, 44, 44, WHITE, 12)
local letters = text(badge, 0, 0, 44, 44, "iW", 19, BLACK)
letters.TextXAlignment = Enum.TextXAlignment.Center
italic(letters, "iW")
local name = text(card, 0, 68, 290, 26, "iWiseeHUB", 23)
name.TextXAlignment = Enum.TextXAlignment.Center
italic(name, "iWiseeHUB")
local game_ = text(card, 0, 96, 290, 12, "S T A R Z", 9, SOFT)
game_.TextXAlignment = Enum.TextXAlignment.Center
local back = frame(card, 35, 122, 220, 3, OFF, 2)
local front = frame(back, 0, 0, 0, 3, WHITE, 2)
local stepText = text(card, 0, 132, 290, 14, "", 9, SOFT)
stepText.TextXAlignment = Enum.TextXAlignment.Center
local steps = { "Building interface", "Preparing features", "Ready" }
for i = 1, 36 do
front.Size = UDim2.new(i / 36, 0, 0, 3)
stepText.Text = steps[math.min(3, math.floor((i - 1) / 12) + 1)]
task.wait(0.04)
if not alive() then return end
end
task.wait(0.2)
end)
if not ok then warn("[iWiseeHUB] loading screen skipped") end
showWindow()
end)
task.delay(8, showWindow) -- never stay hidden
local function features()
local CS = game:GetService("CollectionService")
local logs, res, recorded = {}, {}, {}
local count = { caught = 0, failed = 0, value = 0, sold = 0, presents = 0, rolls = 0 }
local function addLog(line)
logs[#logs + 1] = line
if #logs > 20 then table.remove(logs, 1) end
end
local function show(value, depth)
if type(value) == "string" then return '"' .. value .. '"' end
if type(value) ~= "table" then return tostring(value) end
if (depth or 0) >= 1 then return "{..}" end
local parts = {}
for key, item in pairs(value) do
parts[#parts + 1] = tostring(key) .. "=" .. show(item, 1)
if #parts >= 6 then break end
end
return "{" .. table.concat(parts, ",") .. "}"
end
local function argText(...)
local parts = {}
for i = 1, select("#", ...) do parts[#parts + 1] = show((select(i, ...))) end
return table.concat(parts, ",")
end
local function path(base, ...)
for _, name in ipairs({ ... }) do
if not base then return nil end
base = base:FindFirstChild(name)
end
return base
end
local function req(module, label)
if not module then return nil end
local ok, value = pcall(require, module)
if ok then return value end
addLog("require " .. label .. ": " .. tostring(value))
return nil
end
local function attr(name)
local ok, value = pcall(function() return LP:GetAttribute(name) end)
if ok then return value end
return nil
end
local function serverNow()
local ok, value = pcall(function() return workspace:GetServerTimeNow() end)
return ok and value or os.time()
end
local function root()
local char = LP.Character
return char and char:FindFirstChild("HumanoidRootPart")
end
local function pivot(object)
local ok, value = pcall(function()
if object:IsA("BasePart") then return object.Position end
return object:GetPivot().Position
end)
if ok then return value end
return nil
end
local function waitFor(seconds, fn)
local limit = os.clock() + seconds
while alive() do
local value = fn()
if value then return value end
if os.clock() >= limit then return nil end
task.wait(0.05)
end
return nil
end
local Remotes = nil
local function remote(name)
return name and Remotes and Remotes:FindFirstChild(name)
end
local function fire(name, ...)
local r = remote(name)
if not r then
res[name] = "remote missing"
return false
end
if r.ClassName == "RemoteFunction" then
task.spawn(pcall, r.InvokeServer, r, ...)
return true
end
return (pcall(r.FireServer, r, ...))
end
local known = {}
local BANNED = { "robux", "product", "pass", "admin", "result", "event", "changed", "skin" }
local function find(key, exact, any, also)
if known[key] then return known[key] end
if not Remotes then return nil end
for _, name in ipairs(exact) do
if Remotes:FindFirstChild(name) then
known[key] = name
return name
end
end
for _, child in ipairs(Remotes:GetChildren()) do
local low = child.Name:lower()
local first, second = false, also == nil
for _, word in ipairs(any) do if low:find(word, 1, true) then first = true end end
for _, word in ipairs(also or {}) do if low:find(word, 1, true) then second = true end end
if first and second then
for _, word in ipairs(BANNED) do if low:find(word, 1, true) then first = false end end
if first then
known[key] = child.Name
return child.Name
end
end
end
return nil
end
local function buyRemote()
return find("buy", { "RequestBuyLasso", "BuyLasso", "RequestPurchaseLasso", "PurchaseLasso", "RequestLasso",
"RequestBuy" }, { "lasso" }, { "buy", "purchase" })
end
local function titleRemote()
return find("title", { "RequestEquipTitle", "EquipTitle", "RequestSetTitle", "SetTitle", "RequestTitle" }, { "title" })
end
local function giftRemote()
return find("gift", { "RequestChristmasGift", "ClaimChristmasGift", "RequestChristmasPresent",
"RequestDailyPresent", "ClaimDailyPresent" }, { "christmas", "daily" }, { "gift", "present" })
end
local Game = {}
local function loadModules()
local client = path(LP:FindFirstChild("PlayerScripts"), "Client", "Controllers")
Game.view = req(path(client, "StarRenderController"), "StarRender")
Game.flags = req(path(client, "DebugFlags"), "DebugFlags")
local shared = RS:FindFirstChild("Shared")
Game.starPath = req(path(shared, "Util", "StarPath"), "StarPath")
Game.zones = req(path(shared, "Util", "ZoneVolumes"), "ZoneVolumes")
Game.math = req(path(shared, "Util", "LassoMath"), "LassoMath")
Game.balance = req(path(shared, "Config", "Balance"), "Balance")
end
local function chargeTime()
local ok, value = pcall(function() return Game.balance.lasso.chargeTime end)
return (ok and type(value) == "number" and value) or 1.3
end
local function reach()
local ok, value = pcall(function() return Game.math.reach(1) end)
if ok and type(value) == "number" then return value end
return nil
end
local VIM = nil
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local vimOk = VIM ~= nil and pcall(function() VIM:SendMouseMoveEvent(0, 0, game) end)
local function viewport()
local ok, size = pcall(function() return workspace.CurrentCamera.ViewportSize end)
return ok and size or Vector2.new(800, 360)
end
local function covered(x, y)
for _, o in ipairs({ window, floating }) do
local ok, hit = pcall(function()
if not o.Visible then return false end
local p, s = o.AbsolutePosition, o.AbsoluteSize
return x > p.X - 8 and x < p.X + s.X + 8 and y > p.Y - 8 and y < p.Y + s.Y + 66
end)
if ok and hit then return true end
end
return false
end
local inset = 36
pcall(function() inset = game:GetService("GuiService"):GetGuiInset().Y end)
local function onButton(x, y)
local ok, hit = pcall(function()
for _, o in ipairs(LP.PlayerGui:GetGuiObjectsAtPosition(x, y - inset)) do
if o:IsA("GuiButton") and o.Visible then return true end
end
return false
end)
return ok and hit
end
local SPOTS = { { 0.5, 0.42 }, { 0.83, 0.42 }, { 0.17, 0.42 }, { 0.5, 0.14 }, { 0.83, 0.2 }, { 0.17, 0.2 } }
local function freePoint()
local size = viewport()
for _, spot in ipairs(SPOTS) do
local x, y = size.X * spot[1], size.Y * spot[2]
if not covered(x, y) and not onButton(x, y) then return x, y end
end
return size.X * 0.83, size.Y * 0.3
end
local function mouse(down, x, y)
pcall(function() VIM:SendMouseButtonEvent(x, y, 0, down, game, 0) end)
end
local function reelFrame()
local gui = LP:FindFirstChild("PlayerGui")
local reel = path(gui, "CFS_Lasso", "Reel")
if reel and reel.Visible then return reel end
return nil
end
local Last = { cast = nil, catch = nil }
local extra = 0
local castLinks = {}
local function listenResults()
local cast, catch, present = remote("CastResult"), remote("CatchResult"), remote("PresentOpened")
if cast then
if type(getconnections) == "function" then
local ok, list = pcall(getconnections, cast.OnClientEvent)
if ok and type(list) == "table" then castLinks = list end
end
connect(cast.OnClientEvent, function(id, ok, reason, latch)
Last.cast = { id = id, ok = ok and true or false, reason = reason, latch = latch }
if not ok then res.cast = "rejected: " .. tostring(reason) end
end)
end
if catch then
connect(catch.OnClientEvent, function(id, ok, rarity, _, _, reason, _, _, value)
Last.catch = { id = id, ok = ok and true or false }
if ok then
count.caught = count.caught + 1
if type(value) == "number" then count.value = count.value + value end
res.catch = "caught " .. tostring(rarity)
else
count.failed = count.failed + 1
res.catch = "failed: " .. tostring(reason)
if MODES[State.Mode][2] then extra = math.min(extra + 1, 8) end
end
end)
end
if present then
connect(present.OnClientEvent, function() count.presents = count.presents + 1 end)
end
end
local hooked, hookTried = false, false
local recording = false
local Mine = { id = nil }
local queue = {}
local function ensureHook()
if hookTried then return hooked end
hookTried = true
if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return false end
local old = nil
local function handler(self, ...)
local method = getnamecallmethod()
if running and (method == "FireServer" or method == "InvokeServer") and Remotes then
local ours = type(checkcaller) == "function" and checkcaller()
local ok, name = pcall(function() return self.Parent == Remotes and self.Name end)
if not ours and ok and name then
local first, second = ...
if name == "CancelReel" and second == "cancel" and Mine.id ~= nil and first == Mine.id then
return nil
end
if name == "RequestCatch" and (State.Catch or State.Reel) and second == false then
local third = select(3, ...)
return old(self, first, true, third)
end
if recording then queue[#queue + 1] = { name, { ... } } end
end
end
return old(self, ...)
end
local ok = pcall(function()
local wrapped = type(newcclosure) == "function" and newcclosure(handler) or handler
old = hookmetamethod(game, "__namecall", wrapped)
end)
hooked = ok and old ~= nil
return hooked
end
local ROUTINE = { ShowLasso = true, CrewProgress = true, RequestCast = true, CancelReel = true }
local function drainRecords()
while #queue > 0 do
local entry = table.remove(queue, 1)
local name, args = entry[1], entry[2]
if not ROUTINE[name] then
local first = args[1]
local low = name:lower()
if low:find("buy") or low:find("purchase") then
for _, lasso in ipairs(LASSOS) do if first == lasso[1] then known.buy = name end end
end
if low:find("title") then known.title = name end
if (low:find("present") or low:find("gift")) and low:find("christmas") then known.gift = name end
recorded[#recorded + 1] = name .. "(" .. argText(table.unpack(args)) .. ")"
if #recorded > 25 then table.remove(recorded, 1) end
toast("Recorded", name)
end
end
end
Act.Record = function()
if not ensureHook() then
toast("Record", "this executor cannot hook")
return false
end
recording = not recording
if recording then toast("Record", "now do the action by hand once") end
return recording
end
local bad = {}
local busy, wantMove = false, false
local function lassoData()
local id = attr("LassoId") or "FrayedRope"
for index, lasso in ipairs(LASSOS) do
if lasso[1] == id then return index, lasso end
end
return nil, nil
end
local function packFull()
local have, cap = attr("BackpackCount"), attr("BackpackCapacity")
return type(have) == "number" and type(cap) == "number" and cap > 0 and have >= cap
end
local function starRecords()
local list = {}
if Game.view and Game.view.getStars then
pcall(function()
local now = serverNow()
for _, s in pairs(Game.view.getStars()) do
local pos = s.part and s.part.Position
if not pos then pos = Game.view.positionAt(s, now) end
local flying = true
if not s.frozenAt and s.path and Game.starPath then
pcall(function()
flying = Game.starPath.isFlying(s.path, now) and Game.starPath.hasStarted(s.path, now)
end)
end
if pos and flying and not s.frozenAt and s.own ~= false then
list[#list + 1] = { key = s.id, id = s.id, pos = pos, zone = s.zoneId, gift = s.gift,
order = s.rarity and s.rarity.order, weight = s.weight, object = s.part }
end
end
end)
end
if #list == 0 then
local folder = workspace:FindFirstChild("CFS_ClientStars")
if folder then
for _, object in ipairs(folder:GetChildren()) do
local pos = pivot(object)
if pos then list[#list + 1] = { key = object, pos = pos, object = object } end
end
end
end
return list
end
local function currentZone(pos)
local ok, id = pcall(function() return Game.zones.at(pos).id end)
if ok then return id end
return nil
end
local function pickStar(needId)
local r = root()
if not r then return nil end
local here = currentZone(r.Position)
local range = reach()
local _, lasso = lassoData()
local full = packFull()
local best, score = nil, -math.huge
for _, star in ipairs(starRecords()) do
local gift = star.gift ~= nil and star.gift ~= false
local ok = (bad[star.key] or 0) < os.clock()
if needId and type(star.id) ~= "number" then ok = false end
if here and star.zone and star.zone ~= here then ok = false end
if not State.Catch and not gift then ok = false end
if not gift then
if full then ok = false end
if star.order and star.order < State.Rarity then ok = false end
if star.weight and lasso and star.weight > lasso[3] then ok = false end
end
local distance = (star.pos - r.Position).Magnitude
if range and distance > range then ok = false end
if ok then
local value = (star.order or 1) * 100 - distance
if gift and State.Santa then value = value + 100000 end
if value > score then best, score = star, value end
end
end
return best
end
local function starPos(star)
if star.object and star.object.Parent then return pivot(star.object) or star.pos end
return star.pos
end
local function equipLasso()
local char = LP.Character
if not char then return false end
local function lassoIn(container)
for _, item in ipairs(container and container:GetChildren() or {}) do
if item.ClassName == "Tool" and (item:GetAttribute("CFS_Lasso") or item:GetAttribute("LassoId")) then
return item
end
end
return nil
end
if lassoIn(char) then return true end
local tool = lassoIn(LP:FindFirstChild("Backpack"))
local human = char:FindFirstChildOfClass("Humanoid")
if not tool or not human then return false end
pcall(function() human:EquipTool(tool) end)
task.wait(0.35)
return true
end
local function aim(target, x, y)
local px, py = x, y
pcall(function()
local cam = workspace.CurrentCamera
local ray = cam:ViewportPointToRay(x, y)
local offset = cam.CFrame:VectorToObjectSpace(ray.Direction.Unit)
cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target)
* CFrame.lookAt(Vector3.new(0, 0, 0), offset):Inverse()
local at, visible = cam:WorldToViewportPoint(target)
if visible then px, py = at.X, at.Y end
end)
pcall(function() VIM:SendMouseMoveEvent(px, py, game) end)
return px, py
end
local function gameCast(star)
local x, y = freePoint()
local px, py = aim(starPos(star), x, y)
task.wait(0.05)
px, py = aim(starPos(star), x, y)
Last.cast, Last.catch = nil, nil
mouse(true, px, py)
local stop = os.clock() + chargeTime() + 0.12
while os.clock() < stop and alive() do
px, py = aim(starPos(star), x, y)
task.wait(0.04)
end
mouse(false, px, py)
local answer = waitFor(3, function() return Last.cast end)
if not answer then return "silent" end
if not answer.ok then return "rejected" end
waitFor(5, reelFrame)
waitFor(90, function() return not reelFrame() end)
waitFor(3, function() return Last.catch end)
return "done"
end
local function links(on)
for _, link in ipairs(castLinks) do
pcall(function() if on then link:Enable() else link:Disable() end end)
end
end
local function remoteReady()
return Game.view ~= nil and (hooked or #castLinks > 0) and remote("RequestCast") ~= nil
end
local function wanted()
return State.Catch or State.Santa
end
local function remoteCast(star)
local id = star.id
Mine.id = id
if not hooked then links(false) end
Last.cast, Last.catch = nil, nil
fire("ShowLasso", "charge")
task.wait(chargeTime())
fire("RequestCast", id, 1)
local answer = waitFor(4, function() return Last.cast and Last.cast.id == id and Last.cast end)
task.wait(0.05)
links(true)
if not answer then
fire("ShowLasso", "drop")
Mine.id = nil
return "silent"
end
if not answer.ok then
fire("ShowLasso", "drop")
Mine.id = nil
return "rejected"
end
if type(answer.latch) == "number" then
task.wait(math.max(0, math.min(answer.latch - serverNow(), 6)))
end
local quick = MODES[State.Mode][2]
local duration = quick and (quick + extra) or (6 + math.random() * 2 + extra)
local from = os.clock()
while os.clock() - from < duration do
if not alive() or not wanted() then
fire("CancelReel", id, "cancel")
fire("ShowLasso", "drop")
Mine.id = nil
return "stopped"
end
if Last.catch then break end
fire("ShowLasso", "reel", math.min(0.99, 0.35 + 0.64 * (os.clock() - from) / duration), true)
task.wait(0.15)
end
fire("RequestCatch", id, true, false)
waitFor(4, function() return Last.catch end)
Mine.id = nil
return "done"
end
local autoChoice = vimOk and "GAME" or "REMOTE"
local silent = 0
local function methodNow()
if State.Method == 2 then return "GAME" end
if State.Method == 3 then return "REMOTE" end
if autoChoice == "REMOTE" and not remoteReady() and vimOk then return "GAME" end
return autoChoice
end
local function catchStep()
if not wanted() or wantMove or busy or reelFrame() then return end
ensureHook()
local method = methodNow()
if method == "GAME" and not vimOk then
res.farm = "Game input not supported: set method REMOTE"
return
end
if method == "REMOTE" and not remoteReady() then
res.farm = "Remote method not supported here: set method AUTO"
return
end
if not root() then return end
local star = pickStar(method == "REMOTE")
if not star then
if State.Catch and packFull() then
res.farm = "Backpack full: turn on Auto Sell"
else
res.farm = State.Catch and "No star of yours in reach, waiting" or "Waiting for Santa presents"
end
return
end
busy = true
local ok, result = pcall(function()
if not equipLasso() then
res.farm = "Lasso not found: hold it once (slot 1)"
return "nolasso"
end
res.farm = "Throwing (" .. method .. (star.gift and ", present)" or ")")
if method == "GAME" then return gameCast(star) end
return remoteCast(star)
end)
busy = false
if not ok then
links(true)
Mine.id = nil
error(result, 0)
end
if result == "silent" then
bad[star.key] = os.clock() + 6
silent = silent + 1
res.farm = "No answer to " .. method .. " throw (" .. silent .. ")"
if silent >= 3 and State.Method == 1 then
local other = method == "GAME" and "REMOTE" or "GAME"
if (other == "GAME" and vimOk) or (other == "REMOTE" and remoteReady()) then
autoChoice = other
toast("Cast", "switching to " .. other)
end
silent = 0
end
elseif result == "rejected" then
bad[star.key] = os.clock() + 10
elseif result == "done" then
silent = 0
bad[star.key] = os.clock() + 4
end
end
local reelState = { since = nil, held = false, x = 0, y = 0, star = nil, zone = nil, at = 0, sent = nil }
local function release()
if reelState.held then
reelState.held = false
mouse(false, reelState.x, reelState.y)
end
end
local flagOn = false
local function autoFlag(on)
if not Game.flags or on == flagOn then return end
flagOn = on
pcall(function() Game.flags.autoReel = on end)
end
local function reelStep()
if State.Reel then ensureHook() end
autoFlag(State.Reel)
local reel = State.Reel and reelFrame() or nil
if not reel then
release()
reelState.since, reelState.star = nil, nil
return
end
local now = os.clock()
reelState.since = reelState.since or now
local track = path(reel, "Bar", "Track")
local zone, star = track and track:FindFirstChild("Zone"), track and track:FindFirstChild("Star")
if zone and star and vimOk then
local z, s = zone.Position.X.Scale, star.Position.X.Scale
local dt = math.max(0.016, now - reelState.at)
local vz, vs = 0, 0
if reelState.star then
vz, vs = (z - reelState.zone) / dt, (s - reelState.star) / dt
end
reelState.zone, reelState.star, reelState.at = z, s, now
local lead = math.max(-0.1, math.min(0.1, vs * 0.06))
local hold = s + lead > z + vz * 0.12
if hold ~= reelState.held then
if hold then
reelState.x, reelState.y = freePoint()
reelState.held = true
mouse(true, reelState.x, reelState.y)
else
release()
end
end
end
local quick = MODES[State.Mode][2]
local answer = Last.cast
if quick and answer and answer.ok and Mine.id == nil and reelState.sent ~= answer.id
and now - reelState.since >= quick + extra then
reelState.sent = answer.id
release()
fire("RequestCatch", answer.id, true, false)
end
end
local lastSpot = nil
local function moveTo(cframe)
local char = LP.Character
local r = root()
if not char or not r then return false end
pcall(function()
r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
end)
local ok = pcall(function() char:PivotTo(cframe) end)
if not ok then r.CFrame = cframe end
return true
end
local spawns = {}
local function spawnOf(id)
if spawns[id] and spawns[id].Parent then return spawns[id] end
local world = workspace:FindFirstChild("World") or workspace
for _, object in ipairs(world:GetDescendants()) do
if object:IsA("BasePart") and object:GetAttribute("ZoneSpawn") == id then
spawns[id] = object
return object
end
end
return nil
end
Act.Travel = function(zone)
local r = root()
if not r then return end
if zone[1] == "Holly" and workspace:GetAttribute("CFS_Christmas") ~= true then
toast("Travel", "Hollyfrost is closed right now")
return
end
lastSpot = r.CFrame
local center = Vector3.new(zone[3], zone[5] + 30, zone[4])
task.spawn(function()
local part = spawnOf(zone[1])
if not part then
pcall(function() LP:RequestStreamAroundAsync(center) end)
part = spawnOf(zone[1])
end
if part then
moveTo(part.CFrame * CFrame.new(0, 4, 0))
else
moveTo(CFrame.new(center))
task.wait(1.5)
part = spawnOf(zone[1])
if part then moveTo(part.CFrame * CFrame.new(0, 4, 0)) end
end
toast("Travel", zone[2])
end)
end
Act.Back = function()
if not lastSpot then
toast("Travel", "no saved spot yet")
return
end
local here = root() and root().CFrame
moveTo(lastSpot)
lastSpot = here
end
local function errand(position, job)
wantMove = true
local free = waitFor(60, function() return not busy and not reelFrame() end)
wantMove = false
if not free then return false end
busy = true
local r = root()
local home = r and r.CFrame
local ok, message = pcall(function()
if position and r and (r.Position - position).Magnitude > 8 then
moveTo(CFrame.new(position + Vector3.new(0, 4, 0)))
task.wait(0.45)
end
job()
if home then moveTo(home) end
end)
busy = false
if not ok then addLog(tostring(message)) end
return ok
end
local function usePrompt(prompt)
if type(fireproximityprompt) == "function" then
pcall(fireproximityprompt, prompt)
task.wait((prompt.HoldDuration or 0) + 0.3)
return
end
pcall(function()
VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
task.wait((prompt.HoldDuration or 0) + 0.3)
VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end)
end
local prompts = {}
local function consider(object)
if object.ClassName == "ProximityPrompt" then prompts[object] = true end
end
local function isPresent(prompt)
local words = tostring(prompt.ActionText) .. " " .. tostring(prompt.ObjectText)
local node = prompt.Parent
for _ = 1, 3 do
if not node or node == workspace then break end
words = words .. " " .. node.Name
node = node.Parent
end
words = words:lower()
if words:find("tree") or words:find("today") or words:find("buy") or words:find("robux")
or words:find("send") or words:find("shop") then
return false
end
return words:find("present") ~= nil or words:find("gift") ~= nil
end
local tried = {}
local function dropStep()
for prompt in pairs(prompts) do
if not State.Drop or not alive() then return end
if not prompt.Parent then
prompts[prompt] = nil
elseif prompt.Enabled ~= false and (tried[prompt] or 0) < os.clock() and isPresent(prompt)
and prompt:IsDescendantOf(workspace) then
tried[prompt] = os.clock() + 12
local at = pivot(prompt.Parent)
if at then
errand(at, function()
usePrompt(prompt)
res.drop = "opened a present"
end)
end
end
end
end
local giftTold = false
local function giftStep()
if workspace:GetAttribute("CFS_Christmas") ~= true then
res.gift = "Christmas event is not active"
return
end
local nextAt = attr("ChristmasNextAt")
if type(nextAt) == "number" and nextAt > serverNow() then
res.gift = "next present in " .. math.ceil((nextAt - serverNow()) / 60) .. " min"
return
end
local spot = CS:GetTagged("CFS_GiftSpot")[1]
local name = giftRemote()
errand(spot and pivot(spot), function()
if name then
fire(name)
res.gift = "claim sent: " .. name
else
local at = root()
for prompt in pairs(prompts) do
local where = prompt.Parent and pivot(prompt.Parent)
if at and where and prompt.ObjectText == "Christmas Tree" and (where - at.Position).Magnitude < 24 then
usePrompt(prompt)
break
end
end
res.gift = "claim button unknown: record one claim in INFO"
if not giftTold then
giftTold = true
toast("Gift", "tap claim once with RECORD on")
end
end
end)
end
local soldAt = os.clock()
local function sellOnce()
fire("RequestSellAllQuote")
task.wait(0.8)
fire("RequestSellAll")
task.wait(1.2)
end
local function merchant()
for prompt in pairs(prompts) do
local words = (tostring(prompt.ObjectText) .. " " .. tostring(prompt.Parent and prompt.Parent.Name)
.. " " .. tostring(prompt.Parent and prompt.Parent.Parent and prompt.Parent.Parent.Name)):lower()
if words:find("merchant") and prompt.Parent then return pivot(prompt.Parent) end
end
return nil
end
local function sellNow()
local before = attr("BackpackCount")
sellOnce()
local after = attr("BackpackCount")
if type(before) == "number" and before > 0 and after == before then
local at = merchant()
if at then
errand(at, sellOnce)
after = attr("BackpackCount")
end
end
soldAt = os.clock()
if type(before) == "number" and type(after) == "number" then
count.sold = count.sold + math.max(0, before - after)
res.sell = "sold " .. math.max(0, before - after)
else
res.sell = "sell sent"
end
end
Act.SellNow = function()
task.spawn(function()
sellNow()
toast("Sell", tostring(res.sell))
end)
end
local function sellStep()
local gap = SELLS[State.SellWhen][2]
if gap then
if os.clock() - soldAt >= gap then sellNow() end
elseif packFull() or (attr("BackpackCapacity") == nil and os.clock() - soldAt >= 60) then
sellNow()
end
end
Act.Sell = function() soldAt = -1000 end
local buyWait = 0
local function money()
for _, key in ipairs({ "Lumens", "LumenCount", "Money", "Coins" }) do
local value = attr(key)
if type(value) == "number" then return value end
end
return nil
end
local function buyStep()
if os.clock() < buyWait then return end
local index = lassoData()
local after = index and index + 1
if after and LASSOS[after] and LASSOS[after][1] == "Frostbell" then after = after + 1 end
local target = LASSOS[State.Lasso] or (after and LASSOS[after])
if not target then
res.buy = index and "you have the best lasso" or "quest lasso equipped: pick one by name"
return
end
if attr("LassoId") == target[1] then
res.buy = target[1] .. " equipped"
return
end
local have = money()
if have and have < target[2] then
res.buy = "saving for " .. target[1] .. " (" .. target[2] .. ")"
return
end
local name = buyRemote()
if not name then
res.buy = "buy button unknown: record one purchase in INFO"
return
end
fire(name, target[1])
res.buy = name .. " " .. target[1]
buyWait = os.clock() + 15
end
Act.Buy = function() buyWait = 0 end
local function enchantNow()
local lasso, list = attr("LassoId"), attr("LassoEnchants")
if type(lasso) ~= "string" then return nil, nil end
if type(list) == "string" then
for key, value in string.gmatch(list, "([^,=]+)=([^,]+)") do
if key == lasso then return lasso, value end
end
end
return lasso, nil
end
local function has(list, value)
for _, item in ipairs(list) do if item == value then return true end end
return false
end
local function roll(astral)
local before = attr("LassoEnchants")
local key = astral and "AstralCores" or "StarCores"
local cores = attr(key)
if type(cores) ~= "number" or cores < 1 then
res.enchant = "no " .. (astral and "Astral" or "Star") .. " Cores"
return
end
if astral then fire("RequestEnchant", true) else fire("RequestEnchant") end
local changed = waitFor(4, function() return attr("LassoEnchants") ~= before or attr(key) ~= cores end)
if changed then
task.wait(0.4)
count.rolls = count.rolls + 1
local _, got = enchantNow()
res.enchant = "rolled " .. tostring(got)
else
res.enchant = "no answer to enchant"
task.wait(10)
end
end
local function enchantStep()
local lasso, current = enchantNow()
if not lasso then
res.enchant = "lasso data not found"
return
end
if State.Astral then
local pick = State.AStop == 1 and has(ASTRALS, current) or current == ASTOPS[State.AStop]
if not pick then
roll(true)
return
end
res.enchant = "got " .. tostring(current)
end
if State.Enchant then
local good
if State.Stop == 1 then
good = current == "SecondDawn" or current == "Constellation"
elseif State.Stop == 2 then
good = current == "SecondDawn" or current == "Constellation" or current == "CometHeart"
or current == "EclipsePact"
else
good = current == STOPS[State.Stop]
end
if good or has(ASTRALS, current) then
res.enchant = "keeping " .. tostring(current)
else
roll(false)
end
end
end
local titleSent, titleAt = nil, 0
local function titleStep()
local want = TITLES[State.TitlePick]
if titleSent == want and os.clock() - titleAt < 90 then return end
local name = titleRemote()
if not name then
res.title = "title button unknown: record one equip in INFO"
return
end
fire(name, want)
titleSent, titleAt = want, os.clock()
res.title = name .. " " .. want
end
Act.Title = function() titleSent = nil end
local executor = "Unknown"
pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
Act.Report = function()
local lines = { "[iWiseeHUB STARZ] executor " .. executor .. " | place " .. tostring(game.PlaceId),
"tools: input=" .. tostring(vimOk) .. " hook=" .. tostring(hooked) .. " connections=" .. #castLinks
.. " prompt=" .. tostring(type(fireproximityprompt) == "function") .. " starView=" .. tostring(Game.view ~= nil)
.. " flags=" .. tostring(Game.flags ~= nil) .. " method=" .. methodNow() }
local function add(line) lines[#lines + 1] = line end
local names = {}
for _, child in ipairs(Remotes and Remotes:GetChildren() or {}) do names[#names + 1] = child.Name end
table.sort(names)
add("REMOTES: " .. (Remotes and table.concat(names, " ") or "folder not found"))
local own = {}
pcall(function()
for key, value in pairs(LP:GetAttributes()) do own[#own + 1] = key .. "=" .. tostring(value):sub(1, 40) end
end)
table.sort(own)
add("PLAYER: " .. table.concat(own, ", "))
add("STARS: " .. #starRecords() .. " | caught " .. count.caught .. " failed " .. count.failed)
for key, value in pairs(res) do add(" " .. key .. " = " .. tostring(value)) end
local shownPrompts = 0
for prompt in pairs(prompts) do
if prompt.Parent and shownPrompts < 8 and isPresent(prompt) then
shownPrompts = shownPrompts + 1
add("prompt " .. prompt.Parent.Name .. ": " .. tostring(prompt.ObjectText) .. " / " .. tostring(prompt.ActionText))
end
end
add("RECORDED: " .. table.concat(recorded, "; "))
for _, line in ipairs(logs) do add("log " .. line) end
return table.concat(lines, "\n")
end
local function loop(interval, fn)
task.spawn(function()
while alive() do
local ok, message = pcall(fn)
if not ok then
addLog(tostring(message))
warn("[iWiseeHUB] " .. tostring(message))
task.wait(3)
end
task.wait(interval)
end
end)
end
local function every(gap, keys, fn)
local nextAt = 0
loop(0.5, function()
local on = false
for _, key in ipairs(keys) do on = on or State[key] end
if not on then
nextAt = 0
elseif os.clock() >= nextAt then
nextAt = os.clock() + gap
fn()
end
end)
end
local ready = false
local function start()
if ready or not alive() then return end
ready = true
loop(0.3, catchStep)
loop(0.03, reelStep)
every(2, { "Drop" }, dropStep)
every(45, { "Gift" }, giftStep)
every(2, { "Sell" }, sellStep)
every(3, { "Buy" }, buyStep)
every(1.5, { "Enchant", "Astral" }, enchantStep)
every(5, { "Title" }, titleStep)
end
local function clockText(seconds)
seconds = math.max(0, math.floor(seconds))
return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end
local function santaText()
local at = workspace:GetAttribute("CFS_SantaAt")
if type(at) ~= "number" then return "Santa: no flight announced yet" end
local past = serverNow() - at
if past < 0 then return "Santa arrives in " .. clockText(-past) end
if past <= 150 then return "SANTA IS FLYING NOW (" .. clockText(150 - past) .. " left)" end
return "Santa returns in about " .. clockText(1200 - past % 1200)
end
loop(0.6, function()
drainRecords()
local active = 0
for _, value in pairs(State) do if value == true then active = active + 1 end end
local line = not ready and "Connecting to the game..."
or (active == 0 and "Ready. Turn on what you need." or ((State.Catch or State.Santa) and res.farm)
or (active .. " features running"))
status.Text = (os.clock() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and WHITE or SOFT
counter.Text = "CAUGHT  " .. count.caught
eventText.Text = santaText() .. "\nPresents opened: " .. count.presents
.. "\nDrop: " .. tostring(res.drop or "-") .. "\nDaily gift: " .. tostring(res.gift or "-")
shopText.Text = State.Buy and tostring(res.buy or "-") or ("Sell: " .. tostring(res.sell or "-"))
local lasso, current = enchantNow()
gearText.Text = "Lasso: " .. tostring(lasso or "?") .. "  |  enchant: " .. tostring(current or "none")
.. "\nStar Cores " .. tostring(attr("StarCores") or "?") .. "  |  Astral Cores " .. tostring(attr("AstralCores") or "?")
.. "\nEnchant: " .. tostring(res.enchant or "-") .. "\nTitle: " .. tostring(res.title or "-")
info.Text = "Player: " .. LP.Name .. "  |  " .. executor
.. "\nCaught " .. count.caught .. "  |  failed " .. count.failed .. "  |  sold " .. count.sold
.. "\nCast: " .. methodNow() .. "  |  input " .. (vimOk and "yes" or "no") .. "  |  hook " .. (hooked and "yes" or "no")
.. "  |  links " .. #castLinks
.. "\n" .. tostring(res.farm or "") .. "\n" .. tostring(res.cast or "") .. "\n" .. tostring(res.catch or "")
end)
local function nudge()
pcall(function()
local user = game:GetService("VirtualUser")
user:CaptureController()
user:ClickButton2(Vector2.new(0, 0))
end)
end
connect(LP.Idled, nudge)
loop(240, nudge)
local function step(name, fn)
local ok, message = pcall(fn)
if not ok then addLog(name .. ": " .. tostring(message)) end
end
local cleanup = env.IWISEE_UNLOAD
env.IWISEE_UNLOAD = function()
release()
autoFlag(false)
links(true)
cleanup()
end
task.spawn(function()
step("remotes", function()
Remotes = RS:WaitForChild("Remotes", 15)
if not Remotes then addLog("Remotes folder not found") end
end)
step("modules", loadModules)
step("results", listenResults)
step("prompts", function()
connect(workspace.DescendantAdded, consider)
for _, object in ipairs(workspace:GetDescendants()) do consider(object) end
end)
start()
end)
task.delay(20, start)
end
local ok, message = xpcall(features, function(err)
local trace = ""
pcall(function() trace = debug.traceback() end)
return tostring(err) .. "\n" .. trace
end)
if not ok then
problem = "[iWiseeHUB] features failed\n" .. tostring(message)
warn(problem)
status.Text = "ERROR: open INFO, tap COPY REPORT"
info.Text = "ERROR\n" .. string.sub(tostring(message), 1, 300)
end
-- END iWiseeHUB
