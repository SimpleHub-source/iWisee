-- iWiseeHUB | RACE A BADDIE. Copy everything, last line: -- END iWiseeHUB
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
Race = false, TargetPick = 1, RulePick = 2, Potion = false, Plot = false, Mill = false, Equip = false, Fuse = false,
Trail = false, Index = false, Playtime = false, Daily = false, AFK = true, Lag = false,
}
local TARGETS = { { "income", "Highest income" }, { "rarity", "Best rarity" }, { "near", "Nearest" } }
local RULES = { { 1.15, "Safe (much faster)" }, { 1, "Normal (faster)" }, { 0.75, "Risky" }, { 0, "Any baddie" } }
local Act = {}
local notice, noticeAt = "", -100
local problem = nil
local function toast(head, message)
notice, noticeAt = head .. ": " .. message, os.clock()
end
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(13, 13, 15)
local CARD = Color3.fromRGB(23, 23, 27)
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
local SIDE = Color3.fromRGB(19, 19, 22)
local PICK = Color3.fromRGB(48, 48, 55)
local GREEN = Color3.fromRGB(94, 160, 116)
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
local ver = text(side, 14, 32, 126, 12, "v1.0  |  Race A Baddie", 9, SOFT)
set(ver, "Font", Enum.Font.Gotham)
draggable(side, window)
local who = frame(side, 10, HEIGHT - 44, 130, 34)
who.BackgroundTransparency = 1
face(who, 0, 1, 32, 16, "AvatarHeadShot")
local whoName = text(who, 40, 2, 92, 15, me_, 11)
set(whoName, "TextTruncate", Enum.TextTruncate.AtEnd)
local whoGame = text(who, 40, 18, 92, 12, "Race A Baddie", 9, SOFT)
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
for i, entry in ipairs({ { "Home", "H" }, { "Race", "R" }, { "Base", "B" }, { "Rewards", "G" }, { "Settings", "S" } }) do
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
toggle("Race", 1, "Auto Race", "Goes to a baddie, starts the race and runs", "Race")
selector("Race", 2, function() return "Target: " .. TARGETS[State.TargetPick][2] end,
function(step) cycle("TargetPick", TARGETS, step) end)
selector("Race", 3, function() return "Opponent: " .. RULES[State.RulePick][2] end,
function(step) cycle("RulePick", RULES, step) end)
toggle("Race", 4, "Auto Use Potion", "Keeps the x2 boosts running", "Potion")
local raceText = panel("Race", 5, 112)
toggle("Base", 1, "Auto Upgrade Plot", "Buys the next plot level", "Plot")
toggle("Base", 2, "Auto Upgrade Treadmill", "Buys the next treadmill", "Mill")
toggle("Base", 3, "Auto Equip Best", "Puts your best baddies on the plot", "Equip")
toggle("Base", 4, "Auto Fuse", "3 same baddies, no mutation or aura", "Fuse")
toggle("Base", 5, "Auto Buy Trail", "Buys a better trail when you can", "Trail")
local baseText = panel("Base", 6, 76)
toggle("Rewards", 1, "Auto Claim Index", "Claims index cash and collection rewards", "Index")
toggle("Rewards", 2, "Auto Claim Playtime", "Playtime gifts 1 to 9", "Playtime")
toggle("Rewards", 3, "Auto Claim Daily", "Daily login reward", "Daily")
local rewardText = panel("Rewards", 4, 148)
local note = text(pages.Settings, 2, 69, INNER, 14, "Shop not found? Stand at it, then tap its SET button.", 9, SOFT)
set(note, "Font", Enum.Font.Gotham)
for i, entry in ipairs({ { "SET FUSE SHOP", "Fuse" }, { "SET TRAIL SHOP", "Trail" } }) do
local b = button(pages.Settings, (i - 1) * 197, 85, 193, 29, entry[1], 10, 9)
stroke(b, 0.85)
connect(b.MouseButton1Click, function() if Act.SetSpot then Act.SetSpot(entry[2]) end end)
end
local infoCard = frame(pages.Settings, 0, 118, INNER, 106, CARD, 9)
stroke(infoCard, 0.92)
local info = text(infoCard, 12, 5, INNER - 24, 96, "Loading...", 9)
set(info, "Font", Enum.Font.Gotham)
set(info, "TextYAlignment", Enum.TextYAlignment.Top)
set(info, "TextWrapped", true)
local forgetButton = button(pages.Settings, 0, 228, 193, 30, "CLEAR SET SHOPS", 10, 9)
stroke(forgetButton, 0.85)
connect(forgetButton.MouseButton1Click, function() if Act.Forget then Act.Forget() end end)
local copyButton = button(pages.Settings, 197, 228, 193, 30, "COPY REPORT", 11, 9)
stroke(copyButton, 0.6)
local dot = frame(window, LEFT + 13, HEIGHT - 16, 6, 6, SOFT, 3)
local status = text(window, LEFT + 25, HEIGHT - 22, 260, 18, "Starting...", 10, SOFT)
set(status, "Font", Enum.Font.Gotham)
set(status, "TextTruncate", Enum.TextTruncate.AtEnd)
local counter = text(window, WIDTH - 122, HEIGHT - 22, 110, 18, "", 10)
set(counter, "TextXAlignment", Enum.TextXAlignment.Right)
selectTab("Home")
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
local game_ = text(card, 0, 96, 290, 12, "R A C E   A   B A D D I E", 9, SOFT)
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
local Http = game:GetService("HttpService")
local SAVE = "iWisee_RaceABaddie_v1.json"
local logs, replies, events = {}, {}, {}
local count = { races = 0, wins = 0, losses = 0, plot = 0, mill = 0, fuses = 0, claims = 0, trails = 0, potions = 0 }
local why = "Ready. Pick what to automate."
local raceNote, baseNote, rewardNote = "Turn on Auto Race to start.", "Nothing bought yet.", "Nothing claimed yet."
local function now() return os.clock() end
local function lower(value) return string.lower(tostring(value)) end
local function addLog(line)
line = tostring(line)
if logs[#logs] == line then return end
logs[#logs + 1] = line
if #logs > 20 then table.remove(logs, 1) end
end
local function say(line) why = line end
local function attr(o, name)
local ok, value = pcall(function() return o:GetAttribute(name) end)
if ok then return value end
return nil
end
local function show(value, depth)
if type(value) == "string" then return '"' .. value:sub(1, 60) .. '"' end
if type(value) == "table" and depth < 3 then
local parts = {}
for k, v in pairs(value) do
if #parts < 12 then parts[#parts + 1] = tostring(k) .. "=" .. show(v, depth + 1) end
end
return "{" .. table.concat(parts, ",") .. "}"
end
return tostring(value):sub(1, 30)
end
local UNITS = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc" }
local function short(n)
n = tonumber(n) or 0
local i = 1
while n >= 1000 and i < #UNITS do
n = n / 1000
i = i + 1
end
if i == 1 then return tostring(math.floor(n)) end
return string.format("%.1f", n) .. UNITS[i]
end
local function me()
local char = LP.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (hrp and hum) or hum.Health <= 0 then return nil end
return char, hrp, hum
end
local function flat(a, b)
local dx, dz = a.X - b.X, a.Z - b.Z
return math.sqrt(dx * dx + dz * dz)
end
local function serverNow()
local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
return (ok and type(t) == "number") and t or os.time()
end
local function folder() return RS:FindFirstChild("RaceABaddie") end
local function remotes()
local f = folder()
return f and f:FindFirstChild("Remotes")
end
local function remote(name)
local r = remotes()
return r and r:FindFirstChild(name)
end
local function invoke(name, ...)
local target = remote(name)
if not target then
replies[name] = "remote not found"
return nil
end
local args = table.pack(...)
local result, done = nil, false
task.spawn(function()
result = table.pack(pcall(target.InvokeServer, target, table.unpack(args, 1, args.n)))
done = true
end)
local t = now()
while not done and now() - t < 8 do task.wait(0.05) end
local label = name .. (type(args[1]) == "string" and ("." .. args[1]) or "")
if not done then
replies[label] = "no answer"
return nil
end
local parts = {}
for i = 2, math.min(result.n, 5) do parts[#parts + 1] = show(result[i], 1) end
replies[label] = (result[1] and "" or "error ") .. table.concat(parts, ", "):sub(1, 180)
if not result[1] then return nil end
return result[2], result[3], result[4]
end
local function fire(name, ...)
local target = remote(name)
if not target then
replies[name] = "remote not found"
return false
end
return (pcall(target.FireServer, target, ...))
end
local PLOT_PRICES = { 0, 1200, 125000, 15000000, 2000000000 }
local TRAILS = {
{ "Grey", 1e5 }, { "Green", 1.2e6 }, { "Blue", 1.5e7 }, { "Purple", 2e8 }, { "Red", 3e9 }, { "Galaxy", 4e10 },
{ "Divine", 8e11 }, { "Eternal", 1.2e13 }, { "Inferno", 5e14 }, { "Emerald", 6e16 }, { "Shadow", 1.8e18 }, { "Eclipse", 4e19 },
}
local RARITIES = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5, Secret = 6, Divine = 7, ["World Boss"] = 8, Exclusive = 9 }
local FUSE_NEXT = { x3 = true, x5 = true, x15 = true, x50 = true, x200 = true }
local PLAY_MINUTES = { 1, 3, 6, 10, 15, 20, 30, 45, 60 }
local OLD_TIERS = { Bronze = "x3", Golden = "x5", Magma = "x15", Crystal = "x50", Galaxy = "x200", Divine = "x1000" }
local Config, configNote = nil, "built in list"
local function loadConfig()
local f = folder()
local module = f and f:FindFirstChild("Config")
if not module then return end
local done, value = false, nil
task.spawn(function()
local ok, result = pcall(require, module)
if ok then value = result else addLog("config: " .. tostring(result)) end
done = true
end)
local t = now()
while not done and now() - t < 5 do task.wait(0.1) end
if type(value) ~= "table" then return end
Config, configNote = value, "game config"
pcall(function()
local list = {}
for i, level in ipairs(value.Plot.Levels) do list[i] = level.price end
if #list > 0 then PLOT_PRICES = list end
end)
pcall(function()
local list = {}
for _, t_ in ipairs(value.Trails.List) do
if not (t_.exclusive or t_.locked) and type(t_.price) == "number" then list[#list + 1] = { t_.id, t_.price } end
end
table.sort(list, function(a, b) return a[2] < b[2] end)
if #list > 0 then TRAILS = list end
end)
pcall(function()
for i, r in ipairs(value.Baddies.Rarities) do RARITIES[r.id] = i end
end)
pcall(function()
local list = {}
for i, r in ipairs(value.PlaytimeRewards.Rewards) do list[i] = r.minutes end
if #list > 0 then PLAY_MINUTES = list end
end)
end
local function cash()
local stats = LP:FindFirstChild("leaderstats")
local list = { attr(LP, "Cash"), attr(LP, "Money") }
for _, v in ipairs(stats and stats:GetChildren() or {}) do
local name = lower(v.Name)
if name:find("cash") or name:find("money") then list[#list + 1] = v.Value end
end
for i = 1, 6 do
local value = list[i]
if type(value) == "number" then return value end
if type(value) == "string" then
local number, unit = value:gsub("[%$,%s]", ""):match("^([%d%.]+)(%a*)$")
if number and tonumber(number) then
for p, u in ipairs(UNITS) do
if lower(u) == lower(unit) then return tonumber(number) * 1000 ^ (p - 1) end
end
end
end
end
return nil
end
local blacklist = setmetatable({}, { __mode = "k" })
local function wild()
local ok, list = pcall(function() return game:GetService("CollectionService"):GetTagged("RaceABaddieWild") end)
return ok and list or {}
end
local function racing()
local id = attr(LP, "RacingBaddie")
return id ~= nil and id ~= ""
end
local function spotOf(model)
local root = model:FindFirstChild("HumanoidRootPart")
if root then return root.Position end
local ok, pivot = pcall(function() return model:GetPivot() end)
return ok and pivot.Position or nil
end
local function candidates()
local _, hrp = me()
local list, seen, strong = {}, 0, 0
if not hrp then return list, seen, strong end
local mine = tonumber(attr(LP, "Speed"))
local factor = RULES[State.RulePick][1]
local mode = TARGETS[State.TargetPick][1]
for _, model in ipairs(wild()) do
local id = attr(model, "BaddieId")
local racer = attr(model, "RacerUserId")
if id and model.Parent and attr(model, "RaceOwnerId") == nil and (racer == nil or racer == 0) and attr(model, "State") ~= "Race" then
local spot = spotOf(model)
if spot then
seen = seen + 1
local speed = tonumber(attr(model, "Speed")) or 0
if mine and factor > 0 and mine < speed * factor then
strong = strong + 1
elseif now() >= (blacklist[model] or 0) then
local income = tonumber(attr(model, "Income")) or 0
local distance = flat(hrp.Position, spot)
local score
if mode == "income" then
score = income - distance * 1e-9
elseif mode == "rarity" then
score = (RARITIES[attr(model, "Rarity")] or 0) * 1e19 + income
else
score = -distance
end
list[#list + 1] = { model = model, score = score, spot = spot, speed = speed, income = income }
end
end
end
end
table.sort(list, function(a, b) return a.score > b.score end)
return list, seen, strong
end
local function describe(model)
return tostring(attr(model, "DisplayName") or attr(model, "BaddieId") or model.Name)
.. " (" .. tostring(attr(model, "Rarity") or "?") .. ", $" .. short(attr(model, "Income")) .. "/s)"
end
local function place(position)
local char, hrp = me()
if not char then return false end
pcall(function() char:PivotTo(CFrame.new(position)) end)
pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
return true
end
local function promptOf(model)
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("ProximityPrompt") then return d end
end
local spot = spotOf(model)
local map = workspace:FindFirstChild("RaceABaddieMap")
for _, d in ipairs(spot and map and map:GetDescendants() or {}) do
if d:IsA("ProximityPrompt") then
local holder = d.Parent
local at = holder and (holder:IsA("BasePart") and holder.Position or (holder:IsA("Attachment") and holder.WorldPosition))
if at and flat(at, spot) < 8 then return d end
end
end
return nil
end
local function press(prompt)
local ok = false
if fireproximityprompt then ok = pcall(fireproximityprompt, prompt) end
if not ok then
ok = pcall(function()
prompt:InputHoldBegin()
task.wait((tonumber(prompt.HoldDuration) or 0) + 0.15)
prompt:InputHoldEnd()
end)
end
return ok
end
local function finishLine()
local key = attr(LP, "RaceFinish")
if key and key ~= "" then
local ok, list = pcall(function() return game:GetService("CollectionService"):GetTagged("RaceABaddieFinish") end)
for _, part in ipairs(ok and list or {}) do
if part:IsA("BasePart") and attr(part, "FinishKey") == key then return part end
end
end
local map = workspace:FindFirstChild("RaceABaddieMap")
for _, world in ipairs(map and map:GetChildren() or {}) do
if attr(world, "WorldIndex") == 1 then
local track = world:FindFirstChild("Track")
local line = track and track:FindFirstChild("StartLine")
line = line and (line:FindFirstChild("StartLine") or line)
if line and line:IsA("BasePart") then return line end
end
end
return nil
end
local target = nil
local lastEquip = -100
local function drive()
local _, hrp, hum = me()
if not hrp then return end
local part = finishLine()
if not part then
raceNote = "Racing, but I cannot find the finish line. Run to it yourself and send COPY REPORT."
task.wait(1)
return
end
local goal = part.Position.Z - part.Size.Z / 2
local half = math.max(2, part.Size.X / 2 - 4)
local x = math.clamp(hrp.Position.X, part.Position.X - half, part.Position.X + half)
local started, last, lastAt, reached = now(), hrp.Position, now(), nil
count.races = count.races + 1
say("Racing...")
while alive() and State.Race and racing() and now() - started < 95 do
_, hrp, hum = me()
if not hrp then break end
hum:MoveTo(Vector3.new(x, hrp.Position.Y, goal + 20))
if attr(LP, "JumpHint") == true then hum.Jump = true end
if now() - lastAt > 1.5 then
if flat(hrp.Position, last) < 3 and now() - started > 5 then hum.Jump = true end
last, lastAt = hrp.Position, now()
end
if hrp.Position.Z >= goal then
reached = reached or now()
if now() - reached > 0.6 then
fire("RaceEvent", "Finish")
reached = now() + 2
end
end
local left = math.max(0, math.floor(goal - hrp.Position.Z))
raceNote = "Racing " .. (target and describe(target) or "a baddie") .. "\n" .. left .. " studs to the finish"
task.wait(0.1)
end
_, hrp, hum = me()
if hrp then pcall(function() hum:MoveTo(hrp.Position) end) end
end
local fullUntil, fails, noPrompt = 0, 0, false
local function startRace()
if now() < fullUntil then
raceNote = "Plot and storage are full. Turn on Auto Fuse or make room."
return 2
end
local list, seen, strong = candidates()
if #list == 0 then
if seen == 0 then
raceNote = "No wild baddie around. Walk out of your base once so they load."
else
raceNote = "Waiting. " .. strong .. " of " .. seen .. " are too fast for you (your speed " .. short(attr(LP, "Speed")) .. ")."
end
return 2
end
local pick = list[1]
local model = pick.model
target = model
raceNote = "Going to " .. describe(model)
local _, hrp = me()
if not hrp then return 1 end
if flat(hrp.Position, pick.spot) > 9 then
place(pick.spot + Vector3.new(0, 2, -5))
task.wait(0.5)
end
if not (State.Race and model.Parent) then return 0.3 end
local spot = spotOf(model)
local _, here = me()
if spot and here and flat(here.Position, spot) > 9 then
place(spot + Vector3.new(0, 2, -5))
task.wait(0.2)
end
local prompt = promptOf(model)
if prompt then
press(prompt)
else
noPrompt = true
local _, _, hum = me()
local at = spotOf(model)
if hum and at then pcall(function() hum:MoveTo(at) end) end
end
local t = now()
while alive() and now() - t < 4 and not racing() do task.wait(0.1) end
if racing() then
fails = 0
drive()
return 1.5
end
fails = fails + 1
blacklist[model] = now() + 30
addLog("race not started: " .. describe(model))
raceNote = prompt and "The race did not start, trying another one."
or "No start button found on " .. describe(model) .. ". Send COPY REPORT."
return fails >= 5 and 5 or 0.6
end
local spots = {}
local function save()
if not writefile then return end
pcall(function() writefile(SAVE, Http:JSONEncode({ spots = spots })) end)
end
local function load_()
if not (isfile and readfile) then return end
pcall(function()
if isfile(SAVE) then
local data = Http:JSONDecode(readfile(SAVE))
if type(data) == "table" and type(data.spots) == "table" then spots = data.spots end
end
end)
end
local found = {}
local function shopSpot(kind)
local s = spots[kind]
if s then return Vector3.new(s[1], s[2], s[3]) end
if found[kind] ~= nil then return found[kind] or nil end
found[kind] = false
local word = lower(kind)
local roots = { workspace:FindFirstChild("RaceABaddieMap") or workspace }
for index, d in ipairs(roots[1]:GetDescendants()) do
local name = lower(d.Name)
local match = name:find(word) and (kind == "Fuse" or name:find("shop") or name:find("stand"))
if match and (d:IsA("BasePart") or d:IsA("Model")) then
local p = d:IsA("BasePart") and d.Position or spotOf(d)
if p then
found[kind] = p
break
end
end
if index % 2000 == 0 then task.wait() end
end
return found[kind] or nil
end
local function refusedForDistance(code)
local c = lower(code)
return c:find("far") ~= nil or c:find("near") ~= nil or c:find("range") ~= nil
end
local function atShop(kind, ask)
local ok, code = ask()
if ok == true or not refusedForDistance(code) or racing() then return ok, code end
local _, hrp = me()
local goal = shopSpot(kind)
if not (hrp and goal) then
addLog(kind .. " shop not found, use SET " .. kind:upper() .. " SHOP")
return ok, code
end
local back = hrp.Position
place(goal + Vector3.new(0, 3, 4))
task.wait(0.6)
ok, code = ask()
task.wait(0.2)
place(back)
return ok, code
end
local fuseRemote, fuseWait = nil, 0
local function askFuse(action, value)
local names = {}
if fuseRemote then
names[1] = fuseRemote
else
local r = remotes()
for _, o in ipairs(r and r:GetChildren() or {}) do
if o:IsA("RemoteFunction") and lower(o.Name):find("fuse") then names[#names + 1] = o.Name end
end
names[#names + 1] = "ShopAction"
names[#names + 1] = "BaddieEquip"
end
local ok, code = nil, nil
for _, name in ipairs(names) do
local a, b
if value ~= nil then a, b = invoke(name, action, value) else a, b = invoke(name, action) end
if a == true then
fuseRemote = name
return true, b
end
if a ~= nil and (code == nil or refusedForDistance(b)) then ok, code = a, b end
end
return ok, code
end
local function tierOk(tier)
if tier == nil or tier == "" then return true end
return FUSE_NEXT[OLD_TIERS[tier] or tier] == true
end
local function fusePick()
local ok, data = invoke("BaddieEquip", "List")
if ok ~= true or type(data) ~= "table" or type(data.items) ~= "table" then return nil, "cannot read your baddies" end
local groups = {}
for _, item in ipairs(data.items) do
if item.uid and item.id and not item.equipped and not item.locked and not item.aura and not item.mut and tierOk(item.tier) then
local key = tostring(item.id) .. "|" .. tostring(item.tier or "")
local g = groups[key]
if not g then
g = { uids = {}, income = tonumber(item.income) or 0, id = item.id }
groups[key] = g
end
if #g.uids < 3 then g.uids[#g.uids + 1] = item.uid end
end
end
local best = nil
for _, g in pairs(groups) do
if #g.uids == 3 and (not best or g.income > best.income) then best = g end
end
if not best then return nil, "no 3 same baddies free (equipped and locked ones are kept)" end
return best
end
local function fuseStep()
if now() < fuseWait then return end
local ends = tonumber(attr(LP, "FuseEndsAt")) or 0
if ends > 0 then
local left = math.ceil(ends - serverNow())
if left > 0 then
baseNote = "Fusing, ready in " .. math.floor(left / 60) .. "m " .. (left % 60) .. "s"
fuseWait = now() + math.min(left, 10)
return
end
local ok, code = atShop("Fuse", function() return askFuse("FuseClaim") end)
if ok == true then
count.fuses = count.fuses + 1
baseNote = "Fuse claimed."
fuseWait = now() + 2
else
baseNote = "Fuse is ready but the claim was refused: " .. tostring(code)
fuseWait = now() + 20
end
return
end
local group, message = fusePick()
if not group then
baseNote = "Auto Fuse: " .. message
fuseWait = now() + 20
return
end
local ok, code = atShop("Fuse", function() return askFuse("FuseStart", group.uids) end)
if ok == true then
baseNote = "Fusing 3x " .. tostring(group.id)
fuseWait = now() + 5
else
baseNote = "Fuse refused: " .. tostring(code)
fuseWait = now() + 30
end
end
local owned, misses, trailWait, bestOwned = {}, {}, 0, 0
local function trailStep()
if now() < trailWait then return end
for name, value in pairs(LP:GetAttributes()) do
if type(value) == "string" and lower(name):find("trail") then
for word in value:gmatch("%a+") do owned[word] = true end
end
end
for i, t in ipairs(TRAILS) do
if owned[t[1]] then bestOwned = math.max(bestOwned, i) end
end
local money = cash()
local pick = nil
for i = bestOwned + 1, #TRAILS do
local t = TRAILS[i]
if not owned[t[1]] and (misses[i] or 0) < 2 then
if money then
if money >= t[2] then pick = i end
else
pick = i
break
end
end
end
if not pick then
if not money then misses = {} end
trailWait = now() + 30
return
end
local id = TRAILS[pick][1]
local ok, code = atShop("Trail", function() return invoke("ShopAction", "TrailBuy", id) end)
if ok == true then
owned[id], bestOwned = true, math.max(bestOwned, pick)
count.trails = count.trails + 1
baseNote = "Bought the " .. id .. " trail"
invoke("ShopAction", "TrailEquip", id)
trailWait = now() + 3
elseif lower(code):find("own") then
owned[id], bestOwned = true, math.max(bestOwned, pick)
trailWait = now() + 1
else
misses[pick] = (misses[pick] or 0) + 1
trailWait = now() + 15
end
end
local plotWait, millWait = 0, 0
local function plotStep()
if now() < plotWait then return end
local level = tonumber(attr(LP, "PlotLevel")) or 1
local price = PLOT_PRICES[level + 1]
if not price then
baseNote = "The plot is at the top level."
plotWait = now() + 60
return
end
local money = cash()
if money and money < price then
plotWait = now() + 3
return
end
local ok = invoke("PlotBuy")
if ok == true then
count.plot = count.plot + 1
baseNote = "Plot upgraded."
plotWait = now() + 2
else
plotWait = now() + 12
end
end
local function millStep()
if now() < millWait then return end
local ok = invoke("TreadmillBuy")
if ok == true then
count.mill = count.mill + 1
baseNote = "Treadmill upgraded."
millWait = now() + 2
else
millWait = now() + 10
end
end
local indexWait, indexAt = 0, 0
local INDEX_IDS = { "Cash", "Speed", "Trail", "Baddie", "Title" }
local function indexStep()
if now() < indexWait then return end
indexWait = now() + 6
indexAt = indexAt % (#INDEX_IDS + 1) + 1
local ok
if indexAt == 1 then
ok = invoke("IndexClaim", "All")
else
ok = invoke("IndexReward", INDEX_IDS[indexAt - 1])
end
if ok == true then
count.claims = count.claims + 1
rewardNote = "Claimed an index reward."
end
end
local playWait, tried = 0, {}
local function playStep()
if now() < playWait then return end
playWait = now() + 5
local start = tonumber(attr(LP, "PlayStart"))
local claimed = tonumber(attr(LP, "PlayClaimed")) or 0
if not start then
playWait = now() + 60
for i = 1, #PLAY_MINUTES do
fire("Playtime", "Claim", i)
task.wait(0.2)
end
return
end
local passed = serverNow() - start
for i, minutes in ipairs(PLAY_MINUTES) do
local done = math.floor(claimed / 2 ^ (i - 1)) % 2 == 1
if not done and passed >= minutes * 60 and now() - (tried[i] or -100) > 30 then
tried[i] = now()
fire("Playtime", "Claim", i)
count.claims = count.claims + 1
rewardNote = "Claimed playtime gift " .. i
task.wait(0.3)
end
end
end
local dailyWait = 0
local function dailyStep()
if now() < dailyWait then return end
dailyWait = now() + 300
fire("DailyLogin", "Claim")
end
local potionWait, potionAt = 0, { Both = 0, Speed = 0 }
local BOOSTS = { { "Both", "StarterBoost" }, { "Speed", "SpeedBoost" } }
local DURATIONS = { 600, 900, 1800, 300 }
local function boostActive(name)
local value = attr(LP, name)
if type(value) ~= "number" or value <= 0 then return false end
if value > 1e8 then return value > serverNow() end
return true
end
local function stocked(kind)
for _, value in pairs(LP:GetAttributes()) do
if type(value) == "string" then
local seconds = value:match(kind .. ":(%d+)")
if seconds then return kind .. ":" .. seconds end
end
end
return nil
end
local function potionStep()
if now() < potionWait then return end
potionWait = now() + 12
for _, boost in ipairs(BOOSTS) do
local kind = boost[1]
if not boostActive(boost[2]) then
local key = stocked(kind)
if not key then
potionAt[kind] = potionAt[kind] % #DURATIONS + 1
key = kind .. ":" .. DURATIONS[potionAt[kind]]
end
if fire("Boosts", "Use", key) then count.potions = count.potions + 1 end
task.wait(0.3)
end
end
end
local function equipStep()
if now() - lastEquip < 30 then return end
lastEquip = now()
invoke("BaddieEquip", "EquipBest")
end
local LOST = { Lost = true, SecretLost = true, DivineLost = true, GaveUp = true }
local function onRace(kind, a)
if type(kind) ~= "string" then return end
events[kind] = show(a, 1):sub(1, 80)
if kind == "Won" then
count.wins = count.wins + 1
raceNote = "Won the race!"
lastEquip = now() - 28
elseif LOST[kind] then
count.losses = count.losses + 1
if target then blacklist[target] = now() + 90 end
raceNote = "Lost that one. Skipping it for a while."
elseif kind == "Full" then
fullUntil = now() + 45
elseif kind == "BossRest" and target then
blacklist[target] = now() + 600
end
end
Act.SetSpot = function(name)
local _, hrp = me()
if not hrp then return end
local p = hrp.Position
spots[name] = { p.X, p.Y, p.Z }
save()
toast("Saved", name .. " shop is here")
end
Act.Forget = function()
spots, found = {}, {}
save()
toast("Settings", "saved shops cleared")
end
Act.Race = function(on)
if on then
fails = 0
return
end
local _, hrp, hum = me()
if hrp then pcall(function() hum:MoveTo(hrp.Position) end) end
raceNote = "Auto Race is off."
end
Act.Equip = function(on) if on then lastEquip = -100 end end
Act.Fuse = function(on) if on then fuseWait = 0 end end
Act.Trail = function(on) if on then trailWait, misses = 0, {} end end
Act.Daily = function(on) if on then dailyWait = 0 end end
local function listing(map)
local parts = {}
for name, value in pairs(map) do parts[#parts + 1] = tostring(name) .. "=" .. tostring(value):sub(1, 40) end
table.sort(parts)
return table.concat(parts, ", ")
end
local function at(p)
if not p then return "?" end
return math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)
end
local executorName_ = "Unknown"
pcall(function() executorName_ = tostring((identifyexecutor or getexecutorname)()) end)
Act.Report = function()
local lines = { "[iWiseeHUB RACE A BADDIE] executor " .. executorName_ .. " | place " .. tostring(game.PlaceId) }
local function add(line) lines[#lines + 1] = line end
local names = {}
local r = remotes()
for _, o in ipairs(r and r:GetChildren() or {}) do
if #names < 45 then names[#names + 1] = o.Name .. (o:IsA("RemoteFunction") and "()" or "") end
end
add("REMOTES: " .. table.concat(names, " "))
add("DATA: " .. configNote .. " | cash " .. tostring(cash()) .. " | fuse remote " .. tostring(fuseRemote)
.. " | fireprompt " .. tostring(fireproximityprompt ~= nil))
local _, hrp = me()
local part = finishLine()
add("ME: " .. at(hrp and hrp.Position) .. " | finish " .. at(part and part.Position) .. " size " .. at(part and part.Size))
local list, seen, strong = candidates()
add("WILD: " .. #wild() .. " tagged, " .. seen .. " free, " .. strong .. " too fast, " .. #list .. " pickable"
.. (noPrompt and " | prompt missing" or ""))
local sample = list[1] and list[1].model or wild()[1]
if sample then
add("SAMPLE: " .. sample.Name .. " " .. listing(sample:GetAttributes()):sub(1, 400))
local prompt = promptOf(sample)
add("PROMPT: " .. (prompt and (tostring(prompt.ActionText) .. " hold " .. tostring(prompt.HoldDuration) .. " dist " .. tostring(prompt.MaxActivationDistance)) or "none"))
end
add("SHOPS: fuse " .. at(shopSpot("Fuse")) .. " | trail " .. at(shopSpot("Trail")))
add("COUNTS: " .. listing(count))
for name, value in pairs(replies) do add("REPLY " .. name .. ": " .. value) end
add("EVENTS: " .. listing(events))
add("RACE: " .. raceNote)
add("BASE: " .. baseNote)
add("PLAYER: " .. listing(LP:GetAttributes()):sub(1, 900))
local stats = LP:FindFirstChild("leaderstats")
for _, v in ipairs(stats and stats:GetChildren() or {}) do add("STAT " .. v.Name .. "=" .. tostring(v.Value)) end
for _, line in ipairs(logs) do add("log " .. line) end
return table.concat(lines, "\n")
end
local ready = false
local function guarded(fn, fallback)
local ok, value = pcall(fn)
if not ok then
addLog(tostring(value))
warn("[iWiseeHUB] " .. tostring(value))
return fallback
end
return value or fallback
end
local function loop(keys, steps, pause)
task.spawn(function()
while alive() do
for i, key in ipairs(keys) do
if State[key] then guarded(steps[i]) end
end
task.wait(pause)
end
end)
end
local function start()
if ready or not alive() then return end
ready = true
local event = remote("RaceEvent")
if event then connect(event.OnClientEvent, onRace) end
task.spawn(function()
while alive() do
local pause = 0.4
if State.Fuse and not racing() then guarded(fuseStep) end
if State.Trail and not racing() then guarded(trailStep) end
if State.Race then
if racing() then
guarded(drive)
else
pause = guarded(startRace, 1)
end
end
task.wait(math.max(0.1, pause))
end
end)
loop({ "Plot", "Mill" }, { plotStep, millStep }, 1)
loop({ "Equip", "Potion" }, { equipStep, potionStep }, 1)
loop({ "Index", "Playtime", "Daily" }, { indexStep, playStep, dailyStep }, 1)
end
task.spawn(function()
while alive() do
local ok, message = pcall(function()
local line = why
if not ready then
line = "Connecting to the game..."
elseif not remotes() then
line = "This is not Race a Baddie"
end
status.Text = (now() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and GREEN or SOFT
local money = cash()
counter.Text = money and ("$ " .. short(money)) or ("WINS " .. count.wins)
local speed = attr(LP, "Speed")
homeText.Text = "Races " .. count.races .. "  |  won " .. count.wins .. "  |  lost " .. count.losses
.. "\nSpeed " .. (speed and short(speed) or "--") .. "  |  " .. (money and ("Cash $" .. short(money)) or "Cash --")
raceText.Text = raceNote .. "\nWon " .. count.wins .. "  |  lost " .. count.losses .. "  |  potions tried " .. count.potions
baseText.Text = baseNote .. "\nPlot " .. count.plot .. "  |  treadmill " .. count.mill .. "  |  fused " .. count.fuses .. "  |  trails " .. count.trails
rewardText.Text = rewardNote .. "\nRewards claimed: " .. count.claims
info.Text = "Game data: " .. configNote
.. "\nPlayer: " .. LP.Name .. "  |  " .. executorName_
.. "\nFuse shop: " .. (spots.Fuse and "saved" or "auto") .. "  |  trail shop: " .. (spots.Trail and "saved" or "auto")
.. (logs[#logs] and ("\nNote: " .. tostring(logs[#logs]):sub(1, 120)) or "")
end)
if not ok then
addLog(tostring(message))
warn("[iWiseeHUB] " .. tostring(message))
end
task.wait(0.4)
end
end)
local cleanup = env.IWISEE_UNLOAD
env.IWISEE_UNLOAD = function()
for key, value in pairs(State) do
if value == true then State[key] = false end
end
cleanup()
end
task.spawn(function()
local ok, message = pcall(function()
load_()
if not folder() then
pcall(function() RS:WaitForChild("RaceABaddie", 8) end)
end
loadConfig()
start()
end)
if not ok then
problem = "[iWiseeHUB] start failed\n" .. tostring(message)
warn(problem)
say("ERROR: open Settings, tap COPY REPORT")
status.Text = why
end
end)
task.delay(12, function() if not ready then start() end end)
end
local ok, message = xpcall(features, function(err)
local trace = ""
pcall(function() trace = debug.traceback() end)
return tostring(err) .. "\n" .. trace
end)
if not ok then
problem = "[iWiseeHUB] features failed\n" .. tostring(message)
warn(problem)
status.Text = "ERROR: open Settings, tap COPY REPORT"
info.Text = "ERROR\n" .. string.sub(tostring(message), 1, 300)
end
-- END iWiseeHUB
