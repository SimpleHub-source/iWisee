-- iWiseeHUB | BUILD AN E-BIKE. Copy everything, last line: -- END iWiseeHUB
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
Build = false, Plug = false, Test = false, Buy = false, Rarity = 1, Job = false, Bay = false, Pizza = false,
Fix = false, Collect = false, Rent = false, Upgrade = false, Race = false, LaunchOff = 5, Tune = false,
TuneOff = 5, AFK = true, Lag = false,
}
local DOORS = {
Cockatoo1={-195.7,0.1,-39}, Rosella2={195.7,0.1,-29.2}, Cockatoo3={-195.7,0.1,28.8},
Rosella4={195.7,0.1,23.8}, Magpie7={-238.2,0.1,-107.5}, Galah4={-300.4,0.1,107.5},
Wattle2={348.4,0.1,-92}, Magpie3={-390.3,0.1,-107.5}, Lorikeet2={-428,0.1,-50.2},
Kookaburra10={-115.8,0.1,-342.2}, Gumnut3={-301.4,0.1,340.5}, Kookaburra16={56.4,0.1,-342.2},
School2={559,0.1,163.6}, Kookaburra3={-466.9,0.1,-364.8}, Wattle12={784.4,0.1,-83.2},
Ironbark12={-301.9,0.1,604.5}, Esplanade10={-676.5,0.1,-230.5}, Lookout4={784.4,0.1,107.5},
Esplanade20={-676.5,0.1,232}, Lorikeet13={-443.5,0.1,480.5}, Ironbark11={2.7,0.1,589},
Bottlebrush8={784.4,0.1,386.5}, Banksia43={666.6,0.1,-510.3}, Ironbark30={303.3,0.1,604.5},
}
local Act = {}
local notice, noticeAt = "", -100
local problem = nil
local function toast(head, message)
notice, noticeAt = head .. ": " .. message, os.clock()
end
local WHITE = Color3.fromRGB(255, 204, 72)
local BLACK = Color3.fromRGB(13, 13, 15)
local CARD = Color3.fromRGB(23, 23, 27)
local OFF = Color3.fromRGB(44, 44, 52)
local SOFT = Color3.fromRGB(181, 150, 86)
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
local SIDE = Color3.fromRGB(19, 19, 22)
local PICK = Color3.fromRGB(48, 48, 55)
local GREEN = Color3.fromRGB(214, 166, 52)
local WIDTH, HEIGHT, LEFT, INNER = 560, 330, 146, 390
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
stroke(window, 0.86)
pcall(function()
local view = workspace.CurrentCamera.ViewportSize
local scale = math.min(1, (view.X - 16) / WIDTH, (view.Y - 40) / HEIGHT)
if scale < 1 and scale > 0.4 then new("UIScale", window, { Scale = scale }) end
end)
local me_ = LP.Name
pcall(function()
if type(LP.DisplayName) == "string" and LP.DisplayName ~= "" then me_ = LP.DisplayName end
end)
local function face(parent, x, y, size, radius, kind)
local holder = frame(parent, x, y, size, size, PICK, radius)
pcall(function()
local image = new("ImageLabel", holder, {
Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
Image = "rbxthumb://type=" .. kind .. "&id=" .. tostring(LP.UserId) .. "&w=150&h=150",
})
corner(image, radius)
end)
return holder
end
local side = frame(window, 0, 0, LEFT, HEIGHT, SIDE, 14)
set(side, "Active", true)
frame(window, LEFT - 14, 0, 14, HEIGHT, SIDE)
local edge = frame(window, LEFT, 0, 1, HEIGHT, WHITE)
edge.BackgroundTransparency = 0.92
italic(text(side, 14, 12, 126, 20, "iWiseeHUB", 17), "iWiseeHUB")
local ver = text(side, 14, 32, 126, 12, "v1.0  |  Build An E-Bike", 9, SOFT)
set(ver, "Font", Enum.Font.Gotham)
draggable(side, window)
local who = frame(side, 10, HEIGHT - 44, 130, 34)
who.BackgroundTransparency = 1
face(who, 0, 1, 32, 16, "AvatarHeadShot")
local whoName = text(who, 40, 2, 92, 15, me_, 11)
set(whoName, "TextTruncate", Enum.TextTruncate.AtEnd)
local whoGame = text(who, 40, 18, 92, 12, "Build An E-Bike", 9, SOFT)
set(whoGame, "Font", Enum.Font.Gotham)
local header = frame(window, LEFT + 1, 0, WIDTH - LEFT - 1, 42)
header.BackgroundTransparency = 1
set(header, "Active", true)
local title = text(header, 12, 11, 220, 20, "Home", 15)
local hideButton = button(header, WIDTH - LEFT - 73, 9, 28, 24, "—", 13)
local closeButton = button(header, WIDTH - LEFT - 39, 9, 28, 24, "×", 17)
stroke(hideButton, 0.88)
stroke(closeButton, 0.88)
draggable(header, window)
local pages, navs = {}, {}
local current = "Home"
local function selectTab(name)
current = name
title.Text = name
for key, page in pairs(pages) do
local on = key == name
page.Visible = on
navs[key].back.BackgroundColor3 = on and PICK or SIDE
navs[key].label.TextColor3 = on and WHITE or SOFT
navs[key].dot.BackgroundColor3 = on and WHITE or PICK
navs[key].letter.TextColor3 = on and BLACK or SOFT
end
end
for i, entry in ipairs({ { "Home", "H" }, { "Build", "B" }, { "Jobs", "J" }, { "Money", "M" }, { "Race", "R" }, { "Settings", "S" } }) do
local name = entry[1]
local b = button(side, 8, 56 + (i - 1) * 36, 130, 32, "", 1, 9)
b.BackgroundColor3 = SIDE
local dot_ = frame(b, 9, 7, 18, 18, PICK, 6)
local letter = text(dot_, 0, 0, 18, 18, entry[2], 10, SOFT)
letter.TextXAlignment = Enum.TextXAlignment.Center
local label = text(b, 36, 0, 90, 32, name, 12, SOFT)
navs[name] = { back = b, dot = dot_, letter = letter, label = label }
local page = frame(window, LEFT + 11, 42, INNER, 262)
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
Act["paint" .. key] = paint
local function flipIt()
State[key] = not State[key]
paint()
if Act[key] then Act[key](State[key]) end
end
return flipIt, track
end
local function toggle(page, row, label, hint, key)
local card = button(pages[page], 0, (row - 1) * 36, INNER, 33, "", 1, 9)
stroke(card, 0.92)
text(card, 12, 3, 300, 15, label, 12)
local sub = text(card, 12, 18, 320, 12, hint, 9, SOFT)
set(sub, "Font", Enum.Font.Gotham)
local flipIt = switch(card, INNER - 50, 7, key)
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
local function panel(page, row, height)
local card = frame(pages[page], 0, (row - 1) * 36, INNER, height, CARD, 9)
stroke(card, 0.92)
local o = text(card, 12, 6, INNER - 24, height - 12, "", 10, SOFT)
set(o, "Font", Enum.Font.Gotham)
set(o, "TextYAlignment", Enum.TextYAlignment.Top)
set(o, "TextWrapped", true)
return o
end
local home = pages.Home
local welcome = frame(home, 0, 0, INNER, 92, CARD, 10)
stroke(welcome, 0.92)
text(welcome, 14, 12, 220, 12, "WELCOME BACK", 9, SOFT)
local bigName = text(welcome, 14, 28, 270, 26, me_, 21)
set(bigName, "TextTruncate", Enum.TextTruncate.AtEnd)
local tag_ = text(welcome, 14, 56, 270, 14, "@" .. LP.Name, 11, SOFT)
set(tag_, "Font", Enum.Font.Gotham)
set(tag_, "TextTruncate", Enum.TextTruncate.AtEnd)
local fun = text(welcome, 14, 72, 270, 14, "have fun :)", 10, SOFT)
set(fun, "Font", Enum.Font.Gotham)
face(welcome, INNER - 90, 6, 80, 12, "AvatarBust")
local stats = frame(home, 0, 98, INNER, 112, CARD, 10)
stroke(stats, 0.92)
local BARS = 26
local function graph(x, name, unit)
text(stats, x, 8, 60, 12, name, 10, SOFT)
local range = text(stats, x + 44, 8, 132, 12, "", 8, SOFT)
set(range, "TextXAlignment", Enum.TextXAlignment.Right)
set(range, "Font", Enum.Font.Gotham)
local value = text(stats, x, 22, 176, 22, "-- " .. unit, 17)
local bars, seen = {}, {}
for i = 1, BARS do
bars[i] = frame(stats, x + (i - 1) * 6.8, 66, 4, 2, PICK, 1)
end
return function(n)
seen[#seen + 1] = n
if #seen > BARS then table.remove(seen, 1) end
local low, high, sum = math.huge, 0, 0
for _, v in ipairs(seen) do
low, high, sum = math.min(low, v), math.max(high, v), sum + v
end
value.Text = n .. " " .. unit
range.Text = "min " .. low .. "  avg " .. math.floor(sum / #seen + 0.5) .. "  max " .. high
local offset = BARS - #seen
for i, v in ipairs(seen) do
local h = math.max(2, math.floor(20 * v / math.max(high, 1)))
local bar = bars[offset + i]
bar.Size = UDim2.new(0, 4, 0, h)
bar.Position = UDim2.new(0, x + (offset + i - 1) * 6.8, 0, 68 - h)
bar.BackgroundColor3 = GREEN
end
end
end
local showFps = graph(12, "FPS", "fps")
local showPing = graph(202, "Ping", "ms")
local lineMid = frame(stats, 12, 74, INNER - 24, 1, WHITE)
lineMid.BackgroundTransparency = 0.93
local function stat(x, label)
local value = text(stats, x, 80, 122, 15, "--", 12)
set(value, "TextTruncate", Enum.TextTruncate.AtEnd)
local small = text(stats, x, 95, 122, 12, label, 9, SOFT)
set(small, "Font", Enum.Font.Gotham)
return value
end
local playersText = stat(12, "Players")
local execText = stat(140, "Executor")
local sessionText = stat(268, "Session")
local homeCard = frame(home, 0, 216, INNER, 44, CARD, 10)
stroke(homeCard, 0.92)
local homeText = text(homeCard, 12, 6, INNER - 24, 32, "Loading...", 10, SOFT)
set(homeText, "Font", Enum.Font.Gotham)
set(homeText, "TextYAlignment", Enum.TextYAlignment.Top)
set(homeText, "TextWrapped", true)
do
local frames, mark, born = 0, os.clock(), os.clock()
pcall(function()
connect(game:GetService("RunService").Heartbeat, function() frames = frames + 1 end)
end)
local executor = "Unknown"
pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
execText.Text = executor
task.spawn(function()
while alive() do
task.wait(1)
local passed = os.clock() - mark
local fps = math.floor(frames / math.max(passed, 0.001) + 0.5)
frames, mark = 0, os.clock()
if window.Visible and current == "Home" then
pcall(function()
showFps(fps)
local ok, ping = pcall(function()
return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
end)
if not (ok and type(ping) == "number") then
ok, ping = pcall(function() return LP:GetNetworkPing() * 2000 end)
end
if ok and type(ping) == "number" then showPing(math.floor(ping + 0.5)) end
local most = 0
pcall(function() most = Players.MaxPlayers end)
playersText.Text = #Players:GetPlayers() .. (most and most > 0 and ("/" .. most) or "")
local s = math.floor(os.clock() - born)
sessionText.Text = math.floor(s / 60) .. "m " .. (s % 60) .. "s"
end)
end
end
end)
end
local RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
local function dropdown(page, row, title_, list, key)
local head = button(pages[page], 0, (row - 1) * 36, INNER, 33, "", 11, 9)
stroke(head, 0.75)
local menu = frame(pages[page], 0, (row - 1) * 36 - 74, INNER, 72, BLACK, 9)
stroke(menu, 0.3)
set(menu, "ZIndex", 10)
set(menu, "Active", true)
menu.Visible = false
local picks = {}
local function paint()
head.Text = title_ .. ": " .. list[State[key]] .. (menu.Visible and "   ▲" or "   ▼")
for i, b in ipairs(picks) do
b.BackgroundColor3 = i == State[key] and WHITE or CARD
b.TextColor3 = i == State[key] and BLACK or WHITE
end
end
for i, name in ipairs(list) do
local b = button(menu, 6 + ((i - 1) % 4) * 95, 6 + math.floor((i - 1) / 4) * 32, 91, 28, name, 11, 7)
set(b, "ZIndex", 11)
picks[i] = b
connect(b.MouseButton1Click, function()
State[key] = i
menu.Visible = false
paint()
if Act.Buy then Act.Buy(State.Buy) end
end)
end
connect(head.MouseButton1Click, function()
menu.Visible = not menu.Visible
paint()
end)
paint()
end
homeCard.Size = UDim2.new(0, 196, 0, 44)
homeText.Size = UDim2.new(0, 172, 0, 32)
local autoButton = button(pages.Home, 200, 216, 190, 44, "START FULL AUTO", 13, 10)
stroke(autoButton, 0.3, 1.5)
connect(autoButton.MouseButton1Click, function() if Act.FullAuto then Act.FullAuto() end end)
toggle("Build", 1, "Auto Build Bike", "Opens boxes, picks up parts and builds", "Build")
toggle("Build", 2, "Auto Plug Cable", "Grabs and plugs all four cables", "Plug")
toggle("Build", 3, "Auto Power On + Test Ride", "Powers on, rides it, returns home, rents out", "Test")
toggle("Build", 4, "Auto Buy Parts", "Buys the missing parts of the rarity below", "Buy")
dropdown("Build", 5, "Part rarity", RARITIES, "Rarity")
local buildText = panel("Build", 6, 76)
toggle("Jobs", 1, "Auto Job", "Works through the customer repair job", "Job")
toggle("Jobs", 2, "Auto Garage Repair", "Repair bay: test, fix, ring the bell", "Bay")
toggle("Jobs", 3, "Auto Take Pizza Order", "Answers, goes to the customer, comes back", "Pizza")
local jobText = panel("Jobs", 4, 148)
toggle("Money", 1, "Auto Repair Rent", "Fixes rental bikes that came back", "Fix")
toggle("Money", 2, "Auto Collect Cash", "Empties the cash box", "Collect")
toggle("Money", 3, "Auto Rent Out", "Rents out tested bikes", "Rent")
toggle("Money", 4, "Auto Upgrade Garage", "Buys garage rooms you can afford", "Upgrade")
local moneyText = panel("Money", 5, 112)
local SHIFT = { "-0.12s", "-0.08s", "-0.05s", "-0.02s", "normal", "+0.02s", "+0.05s", "+0.08s", "+0.12s" }
toggle("Race", 1, "Auto Race Rival", "Launches on green, boosts in the green zone", "Race")
selector("Race", 2, function() return "Race timing: " .. SHIFT[State.LaunchOff] end,
function(step) cycle("LaunchOff", SHIFT, step) end)
toggle("Race", 3, "Auto Tuning Perfect", "Revs and releases in the perfect zone", "Tune")
selector("Race", 4, function() return "Tuning release: " .. SHIFT[State.TuneOff] end,
function(step) cycle("TuneOff", SHIFT, step) end)
local raceText = panel("Race", 5, 112)
local infoCard = frame(pages.Settings, 0, 72, INNER, 150, CARD, 9)
stroke(infoCard, 0.92)
local info = text(infoCard, 12, 6, INNER - 24, 138, "Loading...", 9)
set(info, "Font", Enum.Font.Gotham)
set(info, "TextYAlignment", Enum.TextYAlignment.Top)
set(info, "TextWrapped", true)
local forgetButton = button(pages.Settings, 0, 228, 193, 30, "STOP ALL", 10, 9)
stroke(forgetButton, 0.85)
connect(forgetButton.MouseButton1Click, function() if Act.Forget then Act.Forget() end end)
local homeButton = button(pages.Settings, 197, 228, 193, 30, "SET HOME HERE", 10, 9)
stroke(homeButton, 0.6)
connect(homeButton.MouseButton1Click, function() if Act.SetHome then Act.SetHome() end end)
local dot = frame(window, LEFT + 13, HEIGHT - 16, 6, 6, SOFT, 3)
local status = text(window, LEFT + 25, HEIGHT - 22, 260, 18, "Starting...", 10, SOFT)
set(status, "Font", Enum.Font.Gotham)
set(status, "TextTruncate", Enum.TextTruncate.AtEnd)
local counter = text(window, WIDTH - 122, HEIGHT - 22, 110, 18, "", 10)
set(counter, "TextXAlignment", Enum.TextXAlignment.Right)
selectTab("Home")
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
local game_ = text(card, 0, 96, 290, 12, "B U I L D   A N   E - B I K E", 9, SOFT)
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
for _, o in ipairs({ badge, name, game_, back, stepText }) do o.Visible = false end
local who = LP.Name
pcall(function()
if type(LP.DisplayName) == "string" and LP.DisplayName ~= "" then who = LP.DisplayName end
end)
local face_ = frame(card, 117, 14, 56, 56, CARD, 28)
stroke(face_, 0.4, 1.5)
pcall(function()
local image = new("ImageLabel", face_, {
Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150",
})
corner(image, 28)
end)
local hello = text(card, 10, 80, 270, 24, "Welcome, " .. who, 18)
hello.TextXAlignment = Enum.TextXAlignment.Center
set(hello, "TextTruncate", Enum.TextTruncate.AtEnd)
italic(hello, "Welcome, " .. who)
local fun = text(card, 0, 110, 290, 18, "have fun :)", 13, SOFT)
fun.TextXAlignment = Enum.TextXAlignment.Center
task.wait(2.2)
end)
if not ok then warn("[iWiseeHUB] loading screen skipped") end
showWindow()
end)
task.delay(9, showWindow) -- never stay hidden
do
local function mini(x, y, w, label, key)
local card = button(pages.Settings, x, y, w, 30, "", 1, 9)
stroke(card, 0.88)
text(card, 10, 0, w - 58, 30, label, 10)
local flipIt = switch(card, w - 46, 6, key)
connect(card.MouseButton1Click, flipIt)
end
local afk = { blocked = {}, conn = nil }
local function nudge()
pcall(function()
local user = game:GetService("VirtualUser")
user:CaptureController()
user:ClickButton2(Vector2.new(0, 0))
end)
end
local function antiAfk(on)
if on then
if afk.conn then return end
if getconnections then
pcall(function()
for _, c in ipairs(getconnections(LP.Idled)) do
if pcall(function() c:Disable() end) then afk.blocked[#afk.blocked + 1] = c end
end
end)
end
afk.conn = connect(LP.Idled, nudge)
else
if afk.conn then pcall(function() afk.conn:Disconnect() end) end
afk.conn = nil
for _, c in ipairs(afk.blocked) do pcall(function() c:Enable() end) end
afk.blocked = {}
end
end
local lag = { saved = {}, conn = nil }
local EFFECTS = { "ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles", "PostEffect" }
local function keep(o, key, value)
local old = o[key]
if old ~= value then
o[key] = value
lag.saved[#lag.saved + 1] = { o, key, old }
end
end
local function lagItem(d)
if d:IsA("BasePart") then
keep(d, "CastShadow", false)
return
end
for _, class in ipairs(EFFECTS) do
if d:IsA(class) then
keep(d, "Enabled", false)
return
end
end
end
local function reduceLag(on)
if on then
if lag.conn then return end
local Lighting = game:GetService("Lighting")
pcall(keep, Lighting, "GlobalShadows", false)
pcall(function() keep(workspace.Terrain, "Decoration", false) end)
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
lag.conn = connect(workspace.DescendantAdded, function(d)
if State.Lag then pcall(lagItem, d) end
end)
task.spawn(function()
for _, holder in ipairs({ Lighting, workspace }) do
for index, d in ipairs(holder:GetDescendants()) do
if not (alive() and State.Lag) then return end
pcall(lagItem, d)
if index % 800 == 0 then task.wait() end
end
end
end)
else
if not lag.conn then return end
pcall(function() lag.conn:Disconnect() end)
lag.conn = nil
for i = #lag.saved, 1, -1 do
local item = lag.saved[i]
pcall(function() item[1][item[2]] = item[3] end)
end
lag.saved = {}
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
end
end
local function say(message)
toast("Server", message)
status.Text = notice
end
local function teleport(jobId)
local service = game:GetService("TeleportService")
local ok = pcall(function()
if jobId then
service:TeleportToPlaceInstance(game.PlaceId, jobId, LP)
else
service:Teleport(game.PlaceId, LP)
end
end)
if not ok then say("teleport failed, try again") end
end
local function httpGet(url)
local ok, body = pcall(function() return game:HttpGet(url) end)
if ok and type(body) == "string" then return body end
local ask = (syn and syn.request) or http_request or request
if ask then
local ok2, reply = pcall(ask, { Url = url, Method = "GET" })
if ok2 and type(reply) == "table" then return reply.Body end
end
return nil
end
local busy = false
local function changeServer(smallest)
if busy then return end
busy = true
say("searching for a server...")
task.spawn(function()
local ok, err = pcall(function()
local body = httpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
.. "/servers/Public?sortOrder=Asc&limit=100")
local data = body and game:GetService("HttpService"):JSONDecode(body)
local list = {}
for _, s in ipairs(data and data.data or {}) do
if s.id ~= game.JobId and type(s.playing) == "number" and s.playing < (s.maxPlayers or 0) then
list[#list + 1] = s
end
end
if #list == 0 then
say("no other server found, retry in a moment")
return
end
table.sort(list, function(a, b) return a.playing < b.playing end)
local pick = smallest and list[1] or list[math.random(1, #list)]
say("joining a server with " .. pick.playing .. " players")
teleport(pick.id)
end)
if not ok then
say("could not read the server list")
warn("[iWiseeHUB] servers: " .. tostring(err))
end
busy = false
end)
end
local function rejoin()
say("rejoining...")
local crowd = 0
pcall(function() crowd = #Players:GetPlayers() end)
if crowd > 1 and game.JobId ~= "" then teleport(game.JobId) else teleport(nil) end
end
mini(0, 0, 193, "Bypass Anti AFK", "AFK")
mini(197, 0, 193, "Reduce Lag", "Lag")
Act.AFK = antiAfk
Act.Lag = reduceLag
for i, entry in ipairs({
{ "REJOIN", rejoin },
{ "SMALL SERVER", function() changeServer(true) end },
{ "SERVER HOP", function() changeServer(false) end },
}) do
local b = button(pages.Settings, (i - 1) * 132, 34, 126, 30, entry[1], 10, 9)
stroke(b, 0.7)
connect(b.MouseButton1Click, entry[2])
end
if State.AFK then pcall(antiAfk, true) end
task.spawn(function()
local last = os.clock()
while alive() do
if os.clock() - last >= 240 then
last = os.clock()
if State.AFK then nudge() end
end
task.wait(10)
end
end)
local unload = env.IWISEE_UNLOAD
env.IWISEE_UNLOAD = function()
State.Lag = false
pcall(antiAfk, false)
pcall(reduceLag, false)
unload()
end
end
local function features()
local count = { fitted = 0, cables = 0, tests = 0, rented = 0, fixed = 0, collects = 0, jobs = 0,
bay = 0, orders = 0, pulls = 0, races = 0, bought = 0, upgrades = 0 }
local why = "Ready. Pick what to automate."
local buildNote = "Turn on Auto Build Bike to start."
local jobNote = "Nothing done yet."
local moneyNote = "Nothing collected yet."
local raceNote = "Race timing: taps at the middle of the green."
local problems = {}
local TIERS = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
local TIER_NO = {}
for i, name in ipairs(TIERS) do TIER_NO[name] = i end
local BUILD_ORDER = { "Controller", "Motor", "Battery", "FrontWheel", "RearWheel", "Suspension", "Brakes", "Display", "Lights" }
local KINDS = { "Frame", "Suspension", "FrontWheel", "RearWheel", "Brakes", "Motor", "Battery", "Controller", "Display", "Lights" }
local CABLES = { { "Power", "Battery" }, { "Drive", "Motor" }, { "Signal", "Display" }, { "Light", "Lights" } }
local function now() return os.clock() end
local function lower(value) return string.lower(tostring(value)) end
local function fail(where, err)
problems[#problems + 1] = where .. ": " .. string.sub(tostring(err), 1, 120)
if #problems > 5 then table.remove(problems, 1) end
end
local function attr(o, name)
local ok, value = pcall(function() return o:GetAttribute(name) end)
if ok then return value end
return nil
end
local function vec(t) return Vector3.new(t[1], t[2], t[3]) end
local function me()
local char = LP.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (hrp and hum) or hum.Health <= 0 then return nil end
return char, hrp, hum
end
local function serverNow()
local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
return (ok and type(t) == "number") and t or os.time()
end
local function ping()
local ok, value = pcall(function() return LP:GetNetworkPing() end)
if ok and type(value) == "number" and value >= 0 and value < 1 then return value end
return 0.06
end
local function settleTime()
return math.clamp(ping() + 0.09, 0.13, 0.4)
end
local function go(position)
local _, hrp, hum = me()
if not hrp then return false end
if (hrp.Position - position).Magnitude > 2.5 then
pcall(function() hum.Sit = false end)
pcall(function()
hrp.CFrame = CFrame.new(position)
hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
end)
task.wait(settleTime())
end
return true
end
local function here()
local _, hrp = me()
return hrp and hrp.Position or nil
end
local function pivot(o)
local ok, cf = pcall(function()
if o:IsA("BasePart") then return o.CFrame end
return o:GetPivot()
end)
if ok then return cf end
return nil
end
local function pause(seconds, key)
local till = now() + seconds
while alive() and now() < till do
if key and not State[key] then return false end
task.wait(math.min(0.2, math.max(till - now(), 0.01)))
end
return alive() and (not key or State[key])
end
local function remote(name)
local folder = RS:FindFirstChild("Remotes")
return folder and folder:FindFirstChild(name)
end
local Data = { event = nil, gc = nil, gcAt = -100, ride = "", rideAt = -100, top = nil, last = {}, mirror = {} }
local function fire(name, ...)
local target = remote(name)
if not target then
fail(name, "remote not found")
return false
end
local ok, err = pcall(target.FireServer, target, ...)
Data.dirty = true
if not ok then fail(name, err) end
return ok
end
local queue = {}
local absorbReply
local function idMap(t, letter, field)
local checked = 0
for key, value in pairs(t) do
if type(key) ~= "string" or not string.match(key, "^" .. letter .. "%d+$") then return false end
if type(value) ~= "table" or rawget(value, field) == nil then return false end
checked = checked + 1
if checked >= 4 then break end
end
return true
end
local function isState(t)
local items, bikes = rawget(t, "Items"), rawget(t, "Bikes")
if type(items) ~= "table" or type(bikes) ~= "table" then return false end
if not (idMap(items, "i", "Kind") and idMap(bikes, "b", "State")) then return false end
return next(items) ~= nil or next(bikes) ~= nil
end
local function busy()
return State.Build or State.Plug or State.Test or State.Buy or State.Bay or State.Pizza or State.Fix
or State.Collect or State.Rent or State.Upgrade or State.Race or State.Tune or State.Job
end
local suspectsIn
local SUSPECT = { Battery = true, Motor = true, Chain = true, Brakes = true, BackTyre = true, FrontTyre = true,
Lights = true, Seat = true }
local SYMPTOMS = { Slow = { "Battery", "Motor" }, Clunk = { "Chain", "Motor" }, Squishy = { "BackTyre", "FrontTyre" },
Skid = { "Brakes", "BackTyre" }, Bumpy = { "Seat", "BackTyre" }, Dark = { "Battery", "Lights" },
Rattle = { "Seat", "Chain" } }
suspectsIn = function(t)
local list = rawget(t, "Suspects")
if type(list) == "table" then
local out = {}
for k, v in pairs(list) do
if SUSPECT[v] then out[#out + 1] = v elseif SUSPECT[k] then out[#out + 1] = k end
end
if #out > 0 then return out end
end
return SYMPTOMS[rawget(t, "Symptom")]
end
local function idList(t)
local key, value = next(t)
if type(key) ~= "string" or type(value) ~= "table" then return nil end
local letter = string.match(key, "^([ib])%d+$")
if not letter then return nil end
local name = letter == "i" and "Kind" or "State"
if rawget(value, name) == nil or (letter == "i" and rawget(value, "Place") == nil) then return nil end
local size, top = 0, 0
for k in pairs(t) do
size = size + 1
top = math.max(top, tonumber(string.match(tostring(k), "%d+")) or 0)
end
return letter, size * 10 + top
end
local function gcScan()
Data.gcAt = now()
Data.dirty = false
local ok, list = pcall(getgc, true)
if not ok or type(list) ~= "table" then return end
local best, bestScore = nil, -1
local loose, looseScore = {}, { i = -1, b = -1 }
local suspects = nil
for i = 1, #list do
local t = list[i]
if type(t) == "table" then
local fine, yes = pcall(isState, t)
if fine and yes then
local score = (tonumber(rawget(t, "NextId")) or 0) * 10
if rawget(t, "Cash") ~= nil then score = score + 5 end
if rawget(t, "Stats") ~= nil then score = score + 3 end
if score > bestScore then best, bestScore = t, score end
else
local fine2, letter, score = pcall(idList, t)
if fine2 and letter and score > looseScore[letter] then loose[letter], looseScore[letter] = t, score end
end
local fine3, found = pcall(suspectsIn, t)
if fine3 and found then suspects = found end
end
if i % 40000 == 0 then task.wait() end
end
if not best and loose.i then best = { Items = loose.i, Bikes = loose.b or {} } end
Data.gc = best
Data.gcSuspects = suspects
end
local SYNC = { state = true, sync = true, data = true, save = true, ready = true, load = true, getstate = true,
getsave = true, getdata = true, hello = true, join = true, snapshot = true, requeststate = true }
local function poke()
for _, o in ipairs(RS:GetDescendants()) do
local name = string.gsub(lower(o.Name), "[%s_]", "")
if SYNC[name] then
pcall(function()
if o:IsA("RemoteEvent") then
o:FireServer()
elseif o:IsA("RemoteFunction") then
task.spawn(function() pcall(function() absorbReply(o.Name, o:InvokeServer()) end) end)
end
end)
end
end
fire("Build", "PutDown")
fire("Rent", "Collect")
end
task.spawn(function()
task.wait(1.5)
if alive() and not Data.event and not Data.gc then pcall(poke) end
end)
task.spawn(function()
while alive() and getgc do
local age = now() - Data.gcAt
if not Data.event and (not Data.scanned or (busy() and (age > 15 or (age > 3 and (Data.dirty or not Data.gc))))) then
pcall(gcScan)
Data.scanned = true
end
task.wait(0.15)
end
end)
local function S()
if Data.event then return Data.event, "server" end
if Data.gc then return Data.gc, "memory" end
return nil, "none"
end
local function loading()
return getgc and not Data.event and not Data.scanned
end
local function field(name)
local s = S()
if s and s[name] ~= nil then return s[name] end
return Data.mirror[name]
end
local function brief(value, depth)
if type(value) == "string" then return value:sub(1, 20) end
if type(value) == "table" and depth < 2 then
local parts = {}
for k, v in pairs(value) do
if #parts < 5 then parts[#parts + 1] = tostring(k) .. "=" .. brief(v, depth + 1) end
end
return "{" .. table.concat(parts, ",") .. "}"
end
return tostring(value):sub(1, 12)
end
local function addDoor(key)
for _, other in ipairs(queue) do
if other == key then return end
end
if #queue < 6 then queue[#queue + 1] = key end
end
local function absorb(channel, ...)
local args = { ... }
local head = type(args[1]) == "string" and args[1] or ""
local nodes = 0
local function walk(value, key, depth)
nodes = nodes + 1
if nodes > 400 then return end
if type(value) == "string" then
if channel == "Pizza" and DOORS[value] then
if head == "Door" then Data.handed = value else addDoor(value) end
end
return
end
if type(value) == "number" then
if channel == "Dyno" and value >= 0.815 and value <= 1.0001 and (key == "Top" or key == nil) then
Data.top = value
end
return
end
if type(value) ~= "table" or depth > 4 then return end
if channel == "Repair" then
local found = suspectsIn(value)
if found then Data.suspects = found end
end
if isState(value) then
Data.event = value
return
end
for k, v in pairs(value) do
if k == "Cash" or k == "CashBox" or k == "Upgrades" or k == "Stats" or k == "Races" then
Data.mirror[k] = v
end
if k ~= "Items" and k ~= "Bikes" then walk(v, k, depth + 1) end
end
end
for _, value in ipairs(args) do pcall(walk, value, nil, 1) end
if channel == "Ride" and head ~= "" then Data.ride, Data.rideAt = lower(head), now() end
if channel == "Pizza" and head == "Refused" then queue = {} end
local parts = {}
for i = 1, math.min(3, #args) do parts[#parts + 1] = brief(args[i], 0) end
Data.last[channel] = string.sub(table.concat(parts, " "), 1, 70)
end
absorbReply = function(channel, ...) pcall(absorb, channel, ...) end
local watched = {}
local function watch(o)
local ok, isEvent = pcall(function() return o:IsA("RemoteEvent") end)
if not (ok and isEvent) or watched[o] then return end
watched[o] = true
pcall(function()
connect(o.OnClientEvent, function(...)
pcall(absorb, o.Name, ...)
end)
end)
end
pcall(function()
for _, o in ipairs(RS:GetDescendants()) do watch(o) end
connect(RS.DescendantAdded, watch)
end)
local index, named = {}, {}
local WANTED = {}
for _, word in ipairs({ "buildstand", "stand", "workstand", "cashbox", "cashboxmodel", "till", "register",
"pizzasign", "upgradepizza", "repairsign", "upgraderepair", "cupssign", "upgradecups", "showroomsign",
"upgradeshowroom", "jobspot", "jobstand", "jobbike", "charger", "chargingstation", "repairbay", "repairstand",
"phone", "deliverydesk", "pizzaphone", "pizzacounter", "dyno", "dynostand", "dynomachine", "racecorner",
"cups", "racedesk" }) do
WANTED[word] = true
end
local PHRASES = { { "cash box", "cashbox" }, { "cashbox", "cashbox" }, { "repair bay", "repairbay" },
{ "dyno", "dyno" }, { "delivery desk", "deliverydesk" }, { "phone", "phone" }, { "race corner", "racecorner" },
{ "charger", "charger" }, { "build stand", "stand" }, { "work stand", "stand" } }
local signs, doorPoints = {}, {}
for key, p in pairs(DOORS) do doorPoints[#doorPoints + 1] = { key, vec(p) } end
local function readable(d)
if d:IsA("ProximityPrompt") then
return lower(tostring(d.ActionText) .. " " .. tostring(d.ObjectText)), false
end
if d:IsA("TextLabel") then return lower(d.Text), true end
return nil
end
local function holder(d)
local o = d
for _ = 1, 5 do
if not o then return nil end
if o:IsA("BasePart") or o:IsA("Model") then return o end
o = o.Parent
end
return nil
end
local function noteText(d)
local words, isSign = readable(d)
if not words or #words > 60 then return end
local o = holder(d)
if not o or (LP.Character and (o == LP.Character or o:IsDescendantOf(LP.Character))) then return end
for _, phrase in ipairs(PHRASES) do
if string.find(words, phrase[1], 1, true) then
local map = isSign and signs or named
map[phrase[2]] = map[phrase[2]] or {}
map[phrase[2]][#map[phrase[2]] + 1] = o
end
end
for _, mine_ in ipairs({ lower(LP.Name), lower(LP.DisplayName or LP.Name) }) do
if string.find(words, mine_ .. "'s", 1, true) then Data.myBoard = o end
end
end
local function note(d)
pcall(noteText, d)
local name = d.Name
if string.match(name, "^[ib]%d+$") then
index[name] = d
return
end
local id = attr(d, "Id") or attr(d, "ItemId") or attr(d, "BikeId") or attr(d, "Bike") or attr(d, "Item")
if type(id) == "string" and string.match(id, "^[ib]%d+$") then index[id] = d end
local word = string.gsub(lower(name), "[%s_]", "")
if WANTED[word] then
named[word] = named[word] or {}
named[word][#named[word] + 1] = d
end
end
local function noteMarker(d)
if now() - (Data.answeredAt or -100) > 4 or not d:IsA("BasePart") then return end
local at = d.Position
for _, door in ipairs(doorPoints) do
if Vector3.new(at.X - door[2].X, 0, at.Z - door[2].Z).Magnitude < 5 then
Data.marker = door[1]
end
end
end
pcall(function()
connect(workspace.DescendantAdded, function(d)
pcall(note, d)
pcall(noteMarker, d)
end)
end)
task.spawn(function()
for i, d in ipairs(workspace:GetDescendants()) do
pcall(note, d)
if i % 3000 == 0 then task.wait() end
end
end)
local plot, plotAt = nil, -100
local function findPlot()
if plot and plot.Parent then return plot end
if now() - plotAt < 8 then return nil end
plotAt = now()
local function mine(o)
for _, key in ipairs({ "Owner", "OwnerId", "UserId", "OwnerUserId", "Player" }) do
local v = attr(o, key)
if v ~= nil and (v == LP.UserId or v == LP.Name or v == tostring(LP.UserId)) then return true end
end
local value = o:FindFirstChild("Owner")
if value then
local ok, v = pcall(function() return value.Value end)
if ok and (v == LP or v == LP.Name or v == LP.UserId) then return true end
end
return o.Name == LP.Name or o.Name == tostring(LP.UserId)
end
if Data.myBoard and Data.myBoard.Parent then
local o = Data.myBoard
while o.Parent and o.Parent ~= workspace and o.Parent.Parent ~= workspace do o = o.Parent end
plot = o
return plot
end
for _, a in ipairs(workspace:GetChildren()) do
if a ~= LP.Character then
for _, b in ipairs(a:GetChildren()) do
if b ~= LP.Character and not b:IsA("BasePart") and mine(b) then
plot = b
return plot
end
end
if a:IsA("Model") and mine(a) then
plot = a
return plot
end
end
end
return nil
end
local function findNamed(words)
local root, first = findPlot(), nil
for _, word in ipairs(words) do
for _, o in ipairs(named[word] or {}) do
if o.Parent and pivot(o) then
local inside = false
if root then pcall(function() inside = o:IsDescendantOf(root) end) end
if inside then return o end
first = first or o
end
end
end
return first
end
local born = nil
local function spot(words, offset)
local o = findNamed(words)
local cf = o and pivot(o)
if cf then return cf.Position end
local mine_ = here()
born = born or mine_
local root = findPlot()
local base = root and offset and pivot(root)
if base then
local point = base:PointToWorldSpace(offset)
if mine_ and (mine_ - point).Magnitude < 220 then return point end
end
if offset and born and Vector3.new(born.X, 0, born.Z).Magnitude < 90 then
return offset + Vector3.new(0, born.Y - 3, 0)
end
for _, word in ipairs(words) do
for _, sign in ipairs(signs[word] or {}) do
local at = sign.Parent and pivot(sign)
if at and mine_ then return Vector3.new(at.Position.X, mine_.Y - 3, at.Position.Z) end
end
end
return nil
end
local function goSpot(point, side)
if not point then return false end
local mine_ = here()
if mine_ and (mine_ - point).Magnitude > 9 then go(point + (side or Vector3.new(3, 3, 0))) end
return true
end
local function goId(id)
local o = index[id]
local cf = o and o.Parent and pivot(o)
if cf then return goSpot(cf.Position, Vector3.new(4, 3, 0)) end
return false
end
local function number(id) return tonumber(string.match(id, "%d+")) or 0 end
local function sortedIds(map)
local list = {}
for id in pairs(map or {}) do list[#list + 1] = id end
table.sort(list, function(a, b) return number(a) < number(b) end)
return list
end
local function idsInWorld(letter)
local map = {}
for id, o in pairs(index) do
if string.sub(id, 1, 1) == letter and o.Parent then map[id] = true end
end
return sortedIds(map)
end
local function bikeState(b) return lower(b and b.State or "") end
local function bikesIn(...)
local want, out = {}, {}
for _, name in ipairs({ ... }) do want[name] = true end
local s = S()
if not s then return out end
for _, id in ipairs(sortedIds(s.Bikes)) do
if want[bikeState(s.Bikes[id])] then out[#out + 1] = id end
end
return out
end
local function standBike()
local list = bikesIn("onstand", "ready", "tested", "riding")
return list[1]
end
local HOLD = 7
local used, pending = {}, {}
local function fresh(t) return t and now() - t < HOLD end
local function fittedOn(s, bikeId)
local map = {}
for id, item in pairs(s.Items) do
if item.Bike == bikeId and lower(item.Place) == "fitted" then map[item.Kind] = { id = id, item = item } end
end
return map
end
local function spare(s, kind, most, want)
local best, bestScore = nil, -1
for _, id in ipairs(sortedIds(s.Items)) do
local item = s.Items[id]
local place = lower(item.Place)
local tier = TIER_NO[item.Tier] or 1
if item.Kind == kind and (place == "box" or place == "loose") and (not most or tier <= most)
and not fresh(used[id]) then
local score = tier + (item.Tier == want and 20 or 0) + (place == "loose" and 0.5 or 0)
if score > bestScore then best, bestScore = id, score end
end
end
return best
end
local skipUntil, tries = {}, {}
local blindAt, placedAt, placedKnown = -100, -100, {}
local function handle(id, item, bikeId)
if (tries[id] or 0) > 0 then fire("Build", "PutDown") end
goId(id)
if not State.Build then return false end
buildNote = (bikeId and "Fitting " or "Placing ") .. item.Tier .. " " .. item.Kind
if lower(item.Place) == "box" then
fire("Build", "Open", id)
task.wait(0.05)
end
fire("Build", "PickUp", id)
task.wait(0.05)
if bikeId then
if not goId(bikeId) then goSpot(spot({ "buildstand", "stand", "workstand" })) end
fire("Build", "Fit", bikeId)
else
goSpot(spot({ "buildstand", "stand", "workstand" }))
fire("Build", "Place")
end
used[id] = now()
tries[id] = (tries[id] or 0) + 1
if tries[id] > 3 then
tries[id] = 0
skipUntil[id] = now() + 45
fire("Build", "PutDown")
end
count.fitted = count.fitted + 1
return pause(0.08, "Build")
end
local function blindBuild()
if now() - blindAt < 8 then return end
blindAt = now()
local items = idsInWorld("i")
if #items == 0 then
buildNote = "No part data yet. Stand in your garage and buy a box, or see Settings."
return
end
for _, id in ipairs(items) do
if not State.Build or S() then return end
goId(id)
fire("Build", "Open", id)
task.wait(0.05)
fire("Build", "PickUp", id)
task.wait(0.05)
fire("Build", "Place")
pause(0.2, "Build")
local bikes = idsInWorld("b")
local bike = bikes[#bikes]
if bike then
goId(bike)
fire("Build", "Fit", bike)
end
task.wait(0.05)
fire("Build", "PutDown")
pause(0.1, "Build")
buildNote = "Trying part " .. id
end
end
local function newBike(s)
if not fresh(placedAt) then return nil end
for id, o in pairs(index) do
if string.sub(id, 1, 1) == "b" and o.Parent and not s.Bikes[id] and not placedKnown[id] then return id end
end
return nil
end
local function buildStep()
if loading() then
buildNote = "Reading your parts..."
return
end
local s = S()
if not s then
blindBuild()
return
end
local bikeId = standBike()
if bikeId then
placedAt = -100
else
bikeId = newBike(s)
end
if bikeId then
local bike = s.Bikes[bikeId]
if bike and bikeState(bike) ~= "onstand" then
buildNote = "Stand is taken: " .. bikeId .. " is " .. tostring(bike.State) .. " (turn on Power + Test)"
return
end
local on = fittedOn(s, bikeId)
pending[bikeId] = pending[bikeId] or {}
local sent = pending[bikeId]
local most = on.Controller and (TIER_NO[on.Controller.item.Tier] or 1) or sent.controllerTier
local missing = {}
for _, kind in ipairs(BUILD_ORDER) do
if not State.Build then return end
if not on[kind] and not fresh(sent[kind]) then
local id = spare(s, kind, kind == "Battery" and most or nil, TIERS[State.Rarity])
if id and now() >= (skipUntil[id] or 0) then
local item = s.Items[id]
if not handle(id, item, bikeId) then return end
sent[kind] = now()
if kind == "Controller" then
most = TIER_NO[item.Tier] or 1
sent.controllerTier = most
end
else
missing[#missing + 1] = kind
end
end
end
buildNote = #missing > 0 and ("Need parts: " .. table.concat(missing, ", ")) or ("All parts sent to " .. bikeId)
return
end
if fresh(placedAt) then return end
local frameId = spare(s, "Frame", nil, TIERS[State.Rarity])
if frameId and now() >= (skipUntil[frameId] or 0) then
placedKnown = {}
for id in pairs(index) do placedKnown[id] = true end
if handle(frameId, s.Items[frameId], nil) then placedAt = now() end
else
buildNote = "No spare frame. Buy one (Auto Buy Parts)."
end
end
local plugged = {}
local function plugStep()
if loading() then return end
local s = S()
if not s then
local bikes = idsInWorld("b")
local bikeId = bikes[#bikes]
if not bikeId or now() - (plugged[bikeId] or -100) < 8 then return end
plugged[bikeId] = now()
goId(bikeId)
for _, cable in ipairs(CABLES) do
if not State.Plug then return end
fire("Build", "Grab", bikeId, cable[1])
task.wait(0.08)
fire("Build", "Plug", bikeId)
pause(0.12, "Plug")
end
return
end
local bikeId = standBike()
local bike = bikeId and s.Bikes[bikeId]
if not bike or bikeState(bike) ~= "onstand" then return end
local on = fittedOn(s, bikeId)
local sent = pending[bikeId] or {}
if not (on.Controller or fresh(sent.Controller)) then return end
for _, cable in ipairs(CABLES) do
local name = cable[1]
local key = bikeId .. name
if (on[cable[2]] or fresh(sent[cable[2]])) and not (bike.Plugged and bike.Plugged[name])
and not fresh(plugged[key]) then
goId(bikeId)
buildNote = "Plugging " .. name .. " cable"
fire("Build", "Grab", bikeId, name)
task.wait(0.08)
fire("Build", "Plug", bikeId)
plugged[key] = now()
count.cables = count.cables + 1
if not pause(0.12, "Plug") then return end
end
end
end
local boughtAt, blindBought = {}, false
local function buyStep()
if loading() then return end
local tier = TIERS[State.Rarity]
local s = S()
if not s then
if blindBought then return end
blindBought = true
for _, kind in ipairs(KINDS) do
if not pause(0.2, "Buy") then return end
fire("Shop", "Buy", kind, tier)
end
count.bought = count.bought + #KINDS
buildNote = "Bought one " .. tier .. " set (no part data, so only once)"
return
end
local bikeId = standBike()
local bike = bikeId and s.Bikes[bikeId]
if bike and bikeState(bike) ~= "onstand" then return end
local on = bikeId and fittedOn(s, bikeId) or {}
for _, kind in ipairs(KINDS) do
local needed = not on[kind] and not (kind == "Frame" and bikeId)
if needed and not spare(s, kind, nil, tier) and now() - (boughtAt[kind] or -100) > 20 then
boughtAt[kind] = now()
if fire("Shop", "Buy", kind, tier) then
count.bought = count.bought + 1
buildNote = "Buying " .. tier .. " " .. kind
end
if not pause(0.25, "Buy") then return end
end
end
end
local holding = false
local function keyW(down)
if holding == down then return end
holding = down
pcall(function()
game:GetService("VirtualInputManager"):SendKeyEvent(down, Enum.KeyCode.W, false, game)
end)
end
local function vehicle()
local _, hrp, hum = me()
if not hrp then return nil end
local seat = hum.SeatPart
if seat then
local root = seat
pcall(function() root = seat.AssemblyRootPart or seat end)
return root, seat
end
return hrp, nil
end
local function autopilot(bikeId, key)
local root = vehicle()
if not root then return end
local start = root.Position
local look = root.CFrame.LookVector
local dir = Vector3.new(look.X, 0, look.Z)
if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
dir = dir.Unit
local began, mark, markPos, turned = now(), now(), start, -100
keyW(true)
while alive() and State[key] and now() - began < 150 do
local body, seat = vehicle()
if not body then break end
if seat then
pcall(function()
seat.ThrottleFloat = 1
seat.Throttle = 1
end)
end
local position = body.Position
local away = (position - start):Dot(dir)
local stuck = false
if now() - mark > 2.5 then
stuck = (position - markPos).Magnitude < 4
mark, markPos = now(), position
end
if (away > 170 or away < -20 or stuck) and now() - turned > 2 then
dir = dir * -1
start, turned = position, now()
pcall(function() body.CFrame = CFrame.new(position, position + dir) end)
end
pcall(function()
local v = body.AssemblyLinearVelocity
local flat = Vector3.new(v.X, 0, v.Z).Magnitude
if flat < 38 then
body.AssemblyLinearVelocity = Vector3.new(dir.X * 40, v.Y, dir.Z * 40)
end
end)
if Data.rideAt > began and (Data.ride == "pass" or Data.ride == "end" or Data.ride == "refused") then break end
local s = S()
local bike = s and bikeId and s.Bikes[bikeId]
if bike and now() - began > 4 then
local st = bikeState(bike)
if st ~= "ready" and st ~= "riding" then break end
end
why = "Test riding " .. tostring(bikeId) .. "  " .. math.floor(now() - began) .. "s"
task.wait()
end
keyW(false)
end
local home = nil
local function goHome()
if home then go(home + Vector3.new(0, 1, 0), 0.6) end
end
local function rentOut(bikeId)
buildNote = "Renting out " .. bikeId
fire("Rent", "RentOut", bikeId)
count.rented = count.rented + 1
end
local testAt, testFails = {}, {}
local function testRide(bikeId, key)
home = home or here()
local back = here()
goId(bikeId)
buildNote = "Starting test ride for " .. bikeId
Data.ride = ""
fire("Ride", "Start", bikeId, "Test")
local asked = now()
while alive() and State[key] and now() - asked < 1.5 do
local _, _, hum = me()
if hum and hum.SeatPart then break end
task.wait(0.05)
end
if not pause(0.15, key) then return end
if Data.ride ~= "refused" then autopilot(bikeId, key) end
local s = S()
local passed = Data.ride == "pass" or (s and s.Bikes[bikeId] and bikeState(s.Bikes[bikeId]) == "tested")
fire("Ride", "Home")
local left_ = now()
while alive() and now() - left_ < 1.2 do
local _, _, hum = me()
if not (hum and hum.SeatPart) then break end
task.wait(0.05)
end
task.wait(settleTime())
home = home or back
goHome()
if passed or not s then
count.tests = count.tests + 1
if State.Tune and s then
buildNote = "Test done, " .. bikeId .. " goes to the dyno"
else
rentOut(bikeId)
buildNote = "Test done, " .. bikeId .. " sent to rent"
end
else
testFails[bikeId] = (testFails[bikeId] or 0) + 1
buildNote = "Test not passed yet, will try again"
end
end
local wantsTune, tuned
local sentAt, pulled = {}, {}
local function testStep()
if loading() then return end
local s = S()
if not s then
local bikes = idsInWorld("b")
local bikeId = bikes[#bikes]
if not bikeId or now() - (testAt[bikeId] or -100) < 60 then return end
testAt[bikeId] = now()
goId(bikeId)
fire("Build", "Power", bikeId)
if not pause(0.4, "Test") then return end
testRide(bikeId, "Test")
return
end
local tested = bikesIn("tested")[1]
if State.Tune and wantsTune() then tested = nil end
if tested and now() - (testAt[tested] or -100) > 20 then
testAt[tested] = now()
rentOut(tested)
pause(0.2, "Test")
return
end
local ready = bikesIn("ready")[1]
if ready then
if now() >= (testAt[ready] or 0) + 15 then
testAt[ready] = now()
testRide(ready, "Test")
end
return
end
local bikeId = standBike()
local bike = bikeId and s.Bikes[bikeId]
if not bike or bikeState(bike) ~= "onstand" then return end
local on = fittedOn(s, bikeId)
local sent = pending[bikeId] or {}
for _, kind in ipairs(BUILD_ORDER) do
if not (on[kind] or fresh(sent[kind])) then return end
end
for _, cable in ipairs(CABLES) do
if not ((bike.Plugged and bike.Plugged[cable[1]]) or fresh(plugged[bikeId .. cable[1]])) then return end
end
if now() - (testAt["power" .. bikeId] or -100) < 2 then return end
testAt["power" .. bikeId] = now()
goId(bikeId)
buildNote = "Power on " .. bikeId
fire("Build", "Power", bikeId)
pause(0.3, "Test")
end
local fixAt = {}
local function fixStep()
local s = S()
local list = s and bikesIn("returned") or idsInWorld("b")
for _, bikeId in ipairs(list) do
if not State.Fix then return end
if now() - (fixAt[bikeId] or -100) > (s and 8 or 45) then
fixAt[bikeId] = now()
goId(bikeId)
moneyNote = "Repairing rental " .. bikeId
fire("Rent", "FixStart", bikeId)
if pause(3.12, "Fix") then count.fixed = count.fixed + 1 else fire("Rent", "FixStop") end
return
end
end
end
local collectAt = -100
local function collectStep()
if now() - collectAt < 10 then return end
collectAt = now()
local box = field("CashBox")
if type(box) == "number" and box <= 0 then return end
local point = spot({ "cashbox", "cashboxmodel", "till", "register" })
local back = here()
if point then goSpot(point) end
if fire("Rent", "Collect") then
count.collects = count.collects + 1
moneyNote = "Collected the cash box"
end
task.wait(0.15)
if point and back and (back - point).Magnitude > 9 then go(back) end
end
local rentAt = {}
local function rentStep()
local s = S()
local list = s and bikesIn("tested") or idsInWorld("b")
for _, bikeId in ipairs(list) do
if not State.Rent then return end
if now() - (rentAt[bikeId] or -100) > (s and 15 or 60) then
rentAt[bikeId] = now()
rentOut(bikeId)
pause(0.25, "Rent")
end
end
end
local UPGRADES = {
{ "Pizza", 0, Vector3.new(-35.35, 0, -30.27) }, { "Repair", 1000, Vector3.new(-35.35, 0, -39.02) },
{ "Cups", 3000, Vector3.new(-35.35, 0, -47.77) }, { "Showroom", 0, Vector3.new(-22.4, 0, -34.37) },
}
local upWait = {}
local function cashNow()
local s = S()
if s and type(s.Cash) == "number" then return s.Cash end
local stats = LP:FindFirstChild("leaderstats")
for _, v in ipairs(stats and stats:GetChildren() or {}) do
if lower(v.Name):find("cash") and type(v.Value) == "number" then return v.Value end
end
return nil
end
local function upgradeStep()
local owned = field("Upgrades")
local cash = cashNow()
for _, entry in ipairs(UPGRADES) do
local key, price = entry[1], entry[2]
local have = type(owned) == "table" and owned[key]
if not have and (not cash or cash >= price) and now() >= (upWait[key] or 0) then
upWait[key] = now() + 45
local back = here()
local point = spot({ lower(key) .. "sign", "upgrade" .. lower(key) }, entry[3])
if point then goSpot(point) end
fire("Upgrades", "Buy", key)
count.upgrades = count.upgrades + 1
moneyNote = "Asked to buy upgrade: " .. key
pause(0.35, "Upgrade")
if back then go(back) end
return
end
end
end
local function jobsDone()
local jobs = field("Jobs")
return type(jobs) == "table" and tonumber(jobs.Done) or nil
end
local function presses(from, to, gap, before)
for i = from, to do
if not pause(gap, "Job") then return false end
local done = jobsDone()
if before and done and done > before then return false end
fire("Jobs", "Press", i)
end
return true
end
local function jobStep()
local bench = spot({ "jobspot", "jobstand", "jobbike" }, Vector3.new(-15, 0, 4))
local charger = spot({ "charger", "chargingstation" }, Vector3.new(9.4, 0, -24.3))
if bench then goSpot(bench) end
fire("Jobs", "Answer")
local before = jobsDone()
jobNote = "Working on the customer bike"
local function run()
if not presses(1, 14, 0.41, before) then return end
if charger and bench then
jobNote = "Battery swap: going to the charger"
if not presses(1, 2, 0.43, before) then return end
goSpot(charger)
if not presses(2, 3, 1.03, before) then return end
goSpot(bench)
presses(3, 5, 1.03, before)
end
end
run()
if not State.Job then return end
count.jobs = count.jobs + 1
jobNote = "Job round done"
pause(0.4, "Job")
end
local SUSPECTS = { { "Battery", 1.5 }, { "Motor", 1.9 }, { "Chain", 1.7 }, { "Brakes", 1.9 },
{ "BackTyre", 1.4 }, { "FrontTyre", 1.4 }, { "Lights", 1.5 }, { "Seat", 1.4 } }
local function bayStep()
local bench = spot({ "repairbay", "repairstand" }, Vector3.new(-31, 0, -39.02))
if bench then goSpot(bench) end
local only = Data.suspects or Data.gcSuspects
Data.bayRound = (Data.bayRound or 0) + 1
if Data.bayRound % 3 == 0 then only = nil end
local want = {}
for _, name in ipairs(only or {}) do want[name] = true end
for _, suspect in ipairs(SUSPECTS) do
if not State.Bay then return end
if not only or want[suspect[1]] then
jobNote = "Repair bay: testing " .. suspect[1]
fire("Repair", "Test", suspect[1])
if not pause(suspect[2] + 0.08, "Bay") then return end
for i = 1, 5 do
fire("Repair", "Press", i)
if not pause(0.2, "Bay") then return end
end
end
end
fire("Repair", "Bell")
count.bay = count.bay + 1
Data.suspects = nil
Data.dirty = true
jobNote = "Repair bay: rang the bell"
pause(0.2, "Bay")
end
local answerAt = -100
local function orderInState()
local s = S()
if not s then return end
local nodes = 0
local function walk(value, depth)
nodes = nodes + 1
if nodes > 60 or depth > 3 then return end
if type(value) == "string" then
if DOORS[value] then addDoor(value) end
elseif type(value) == "table" then
for _, v in pairs(value) do walk(v, depth + 1) end
end
end
for _, key in ipairs({ "Order", "Run", "Delivery" }) do
if type(s[key]) == "table" then walk(s[key], 1) end
end
end
local function travel(from, to)
local distance = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude
return math.max(distance - 11, 0) / 40 + 0.25
end
local OTHERS = { "Build", "Plug", "Test", "Fix", "Rent", "Collect", "Upgrade", "Bay", "Job", "Race", "Tune" }
local function othersOn()
for _, key in ipairs(OTHERS) do
if State[key] then return true end
end
return false
end
local since, from_ = nil, nil
local function pizzaStep()
if #queue == 0 then orderInState() end
if #queue == 0 and Data.marker then
addDoor(Data.marker)
Data.marker = nil
end
if #queue == 0 then
since = nil
if now() - answerAt < 1 then return end
answerAt = now()
local desk = spot({ "phone", "deliverydesk", "pizzaphone", "pizzacounter" }, Vector3.new(-31, 0, -30.27))
if desk and not othersOn() then goSpot(desk) end
Data.answeredAt = now()
fire("Pizza", "Answer")
jobNote = "Waiting for a pizza order"
pause(0.25, "Pizza")
return
end
local mine_ = here()
if not mine_ then return end
home = home or mine_
local key = queue[1]
local door = vec(DOORS[key])
if not since then since, from_ = now(), mine_ end
local left = travel(from_, door) - (now() - since)
local there = Vector3.new(mine_.X - door.X, 0, mine_.Z - door.Z).Magnitude < 8
if left > 0 and othersOn() and not there then
jobNote = "Pizza for " .. key .. " leaves in " .. math.ceil(left) .. "s (doing other work)"
return
end
Data.handed = nil
go(door + Vector3.new(0, 3.5, 0))
local arrived = now()
while alive() and State.Pizza and (now() - since < travel(from_, door) + 0.4 or now() - arrived < 0.7)
and Data.handed ~= key do
jobNote = "At " .. key .. ": game accepts it in " .. math.max(0, math.ceil(travel(from_, door) - (now() - since))) .. "s"
task.wait(0.1)
end
if not State.Pizza then return end
if queue[1] == key then table.remove(queue, 1) end
count.orders = count.orders + 1
since, from_ = now(), door
if #queue == 0 then
since = nil
goHome()
jobNote = "Delivered, back home"
end
end
local OFFSETS = { -0.12, -0.08, -0.05, -0.02, 0, 0.02, 0.05, 0.08, 0.12 }
tuned = function(bike, id)
local value = bike and tonumber(bike.Tune) or 0
return value >= 100 or (pulled[id] or 0) >= 15
end
wantsTune = function()
local s = S()
if not s then return nil end
for _, id in ipairs(bikesIn("tested", "onrack", "parked")) do
if not tuned(s.Bikes[id], id) and now() - (sentAt[id] or -100) > 25 then return id end
end
return nil
end
local function tuneStep()
if loading() or now() < (Data.pullAt or 0) then return end
local s = S()
local onDyno = nil
if s then
onDyno = bikesIn("ondyno")[1]
if not onDyno then
local id = wantsTune()
if not id then
raceNote = "Tune: no bike that still needs tuning"
return
end
sentAt[id] = now()
raceNote = "Tune: sending " .. id .. " to the dyno"
goId(id)
fire("Rent", "TuneIt", id)
Data.pullAt = now() + 0.5
return
end
if tuned(s.Bikes[onDyno], onDyno) then
if now() - (sentAt["back" .. onDyno] or -100) > 10 then
sentAt["back" .. onDyno] = now()
sentAt[onDyno] = now()
raceNote = "Tune: " .. onDyno .. " finished"
fire("Rent", "ToStand", onDyno)
end
return
end
end
local point = spot({ "dyno", "dynostand", "dynomachine" })
if point then goSpot(point) elseif onDyno then
goId(onDyno)
end
local function pull()
local stats = field("Stats")
local first = type(stats) == "table" and (tonumber(stats.Pulls) or 0) == 0
local rise, band = first and 2.4 or 1.8, first and 0.45 or 0.22
local function target()
local top = first and 1 or Data.top or 0.91
return (top - band / 2) * rise + OFFSETS[State.TuneOff]
end
Data.top = nil
local started = now()
if not fire("Dyno", "Rev") then return false end
while alive() and State.Tune and now() - started < target() - 0.008 do task.wait() end
if not State.Tune then return false end
local held = now() - started
fire("Dyno", "Let", held)
count.pulls = count.pulls + 1
if onDyno then pulled[onDyno] = (pulled[onDyno] or 0) + 1 end
raceNote = string.format("Tune: released at %.2fs", held)
return true
end
for _ = 1, onDyno and 20 or 1 do
if not pull() or not State.Tune then break end
if not pause(1.2, "Tune") then return end
local after = S()
local bike = after and onDyno and after.Bikes[onDyno]
if bike and (bikeState(bike) ~= "ondyno" or tuned(bike, onDyno)) then break end
if #queue > 0 then break end
end
Data.pullAt = now() + 0.2
end
local function rivalTimes(rival)
local times = nil
pcall(function()
local module = RS.Shared.Logic:FindFirstChild("Race")
local race = require(module)
times = {}
for k = 1, 3 do
local boost = race.boost(rival, k)
times[k] = (boost.Green + boost.GreenTo) / 2
end
times.total = race.rivalTime(rival)
end)
if times and times[1] then return times, true end
local total = 24
return { total * 0.18 + 0.78, total * 0.42 + 0.585, total * 0.66 + 0.91, total = total }, false
end
local function until_(when)
while alive() and State.Race and now() < when do
if when - now() > 0.12 then task.wait(0.05) else task.wait() end
end
return alive() and State.Race
end
local function raceStep()
local races = field("Races")
local beaten = type(races) == "table" and tonumber(races.Beaten) or 0
local rival = math.min(beaten + 1, 21)
local mode = beaten >= 21 and "Again" or "Next"
local point = spot({ "racecorner", "cups", "racedesk" }, Vector3.new(-31, 0, -47.77))
if point then goSpot(point) end
fire("Race", "Ready")
if not pause(0.6, "Race") then return end
fire("Race", "Start", mode)
if not pause(1.5, "Race") then return end
local times, exact = rivalTimes(rival)
local lag = ping()
fire("Race", "Ready")
local green = now() + 4.6 + OFFSETS[State.LaunchOff]
raceNote = "Race vs rival " .. rival .. ": waiting for green"
if not until_(green + 0.08 - lag / 2) then return end
fire("Race", "Launch")
for k = 1, 3 do
if not until_(green + times[k] - lag / 2) then return end
fire("Race", "Boost", k)
raceNote = "Race vs rival " .. rival .. ": boost " .. k .. (exact and "" or " (estimated)")
end
if not until_(green + times.total + 3) then return end
fire("Race", "Leave")
count.races = count.races + 1
raceNote = "Race finished vs rival " .. rival
pause(3, "Race")
end
local function reset(map)
for key in pairs(map) do map[key] = nil end
end
Act.Build = function(on) if on then reset(skipUntil) reset(tries) reset(used) reset(pending) blindAt, placedAt, Data.dirty = -100, -100, true end end
Act.Buy = function(on) if on then reset(boughtAt) blindBought = false end end
Act.Plug = function(on) if on then reset(plugged) end end
Act.Test = function(on) if on then reset(testAt) home = home or here() else keyW(false) end end
Act.Fix = function(on) if on then reset(fixAt) end end
Act.Rent = function(on) if on then reset(rentAt) end end
Act.Collect = function(on) if on then collectAt = -100 end end
Act.Upgrade = function(on) if on then reset(upWait) end end
Act.Pizza = function(on) if on then queue, answerAt, home = {}, -100, here() or home end end
Act.Tune = function(on) if on then sentAt, pulled, Data.pullAt = {}, {}, 0 end end
local FULL = { "Buy", "Build", "Plug", "Test", "Fix", "Collect" }
local function fullOn()
for _, key in ipairs(FULL) do
if not State[key] then return false end
end
return true
end
Act.FullAuto = function()
local on = not fullOn()
for _, key in ipairs(FULL) do
State[key] = on
if Act["paint" .. key] then Act["paint" .. key]() end
if Act[key] then Act[key](on) end
end
toast("Full auto", on and "buy, build, cable, test, rent, repair, collect" or "stopped")
status.Text = notice
end
Act.SetHome = function()
home = here() or home
toast("Home", home and "saved, I return here" or "character not ready")
status.Text = notice
end
local SWITCHES = { "Build", "Plug", "Test", "Buy", "Job", "Bay", "Pizza", "Fix", "Collect", "Rent", "Upgrade", "Race", "Tune" }
Act.Forget = function()
for _, key in ipairs(SWITCHES) do
State[key] = false
if Act["paint" .. key] then Act["paint" .. key]() end
end
keyW(false)
queue = {}
toast("Stop", "everything is off")
status.Text = notice
end
local unload = env.IWISEE_UNLOAD
env.IWISEE_UNLOAD = function()
for _, key in ipairs(SWITCHES) do State[key] = false end
keyW(false)
unload()
end
local function bikeLine()
local s = S()
if not s then return "no data" end
local parts = {}
for _, id in ipairs(sortedIds(s.Bikes)) do
if #parts < 6 then parts[#parts + 1] = id .. "=" .. tostring(s.Bikes[id].State) end
end
return #parts > 0 and table.concat(parts, " ") or "none"
end
local function total(map)
local n = 0
for _ in pairs(map or {}) do n = n + 1 end
return n
end
local function infoText()
local s, source = S()
local lines = {
"Data: " .. source .. (s and ("  |  parts " .. total(s.Items) .. "  bikes " .. total(s.Bikes)) or "  (using world ids)"),
"Bikes: " .. bikeLine(),
"Plot: " .. (findPlot() and plot.Name or "not found") .. "  |  Cash: " .. tostring(cashNow() or "?"),
}
local n = 0
for channel, value in pairs(Data.last) do
if n < 4 then
lines[#lines + 1] = channel .. ": " .. value
n = n + 1
end
end
for i = math.max(1, #problems - 1), #problems do lines[#lines + 1] = problems[i] end
return table.concat(lines, "\n")
end
local function guarded(key, step)
if not State[key] then return end
local ok, err = pcall(step)
if not ok then
fail(key, err)
keyW(false)
task.wait(2)
end
end
local MOVERS = { { "Pizza", pizzaStep }, { "Race", raceStep }, { "Tune", tuneStep }, { "Build", buildStep },
{ "Plug", plugStep }, { "Test", testStep }, { "Fix", fixStep }, { "Rent", rentStep },
{ "Collect", collectStep }, { "Upgrade", upgradeStep }, { "Bay", bayStep }, { "Job", jobStep } }
task.spawn(function()
while alive() do
for _, entry in ipairs(MOVERS) do
if not alive() then return end
guarded(entry[1], entry[2])
if #queue > 0 and entry[1] ~= "Pizza" then guarded("Pizza", pizzaStep) end
end
task.wait(0.08)
end
end)
task.spawn(function()
while alive() do
guarded("Buy", buyStep)
task.wait(0.4)
end
end)
local seen = {}
task.spawn(function()
while alive() do
local ok, err = pcall(function()
for i, note in ipairs({ buildNote, jobNote, moneyNote, raceNote }) do
if seen[i] ~= note then
if seen[i] then why = note end
seen[i] = note
end
end
local active = 0
for _, key in ipairs(SWITCHES) do
if State[key] then active = active + 1 end
end
status.Text = (os.clock() - noticeAt < 3) and notice or why
counter.Text = active > 0 and (active .. " running") or "idle"
autoButton.Text = fullOn() and "STOP FULL AUTO" or "START FULL AUTO"
if not window.Visible then return end
if current == "Home" then homeText.Text = why end
if current == "Build" then
buildText.Text = buildNote .. "\nFitted " .. count.fitted .. "  |  Cables " .. count.cables
.. "  |  Tests " .. count.tests .. "  |  Bought " .. count.bought
end
if current == "Jobs" then
jobText.Text = jobNote .. "\nJob rounds " .. count.jobs .. "  |  Bay " .. count.bay
.. "  |  Pizzas " .. count.orders
end
if current == "Money" then
moneyText.Text = moneyNote .. "\nRented " .. count.rented .. "  |  Repairs " .. count.fixed
.. "  |  Collects " .. count.collects .. "\nBikes: " .. bikeLine()
end
if current == "Race" then
raceText.Text = raceNote .. "\nRaces " .. count.races .. "  |  Dyno pulls " .. count.pulls
end
if current == "Settings" then info.Text = infoText() end
end)
if not ok then fail("panel", err) end
task.wait(0.5)
end
end)
end
local ok, message = xpcall(features, function(err)
local trace = ""
pcall(function() trace = debug.traceback() end)
return tostring(err) .. "\n" .. trace
end)
if not ok then
problem = "[iWiseeHUB] features failed\n" .. tostring(message)
warn(problem)
status.Text = "ERROR: open Settings and send a screenshot"
info.Text = "ERROR\n" .. string.sub(tostring(message), 1, 300)
end
-- END iWiseeHUB
