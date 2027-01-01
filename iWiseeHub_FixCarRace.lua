-- iWiseeHUB | FIX CAR RACE. Copy everything, last line: -- END iWiseeHUB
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
Pit = false, PitPick = 2, Boost = false, BoostPick = 1, Repair = false, Wash = true, Dent = true, Polish = true,
Tune = false, Pads = false, Daily = false, Index = false, AFK = true, Lag = false,
}
local SPEEDS = { { "Fast", { 0.47, 0.06, 0.06, 0.47 } }, { "Normal", { 0.55, 0.22, 0.22, 0.55 } }, { "Legit", { 0.8, 0.45, 0.45, 0.8 } } }
local BUBBLES = { { "all", "Everyone" }, { "mine", "Only me" } }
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
local ver = text(side, 14, 32, 126, 12, "v1.0  |  Fix Car Race", 9, SOFT)
set(ver, "Font", Enum.Font.Gotham)
draggable(side, window)
local who = frame(side, 10, HEIGHT - 44, 130, 34)
who.BackgroundTransparency = 1
face(who, 0, 1, 32, 16, "AvatarHeadShot")
local whoName = text(who, 40, 2, 92, 15, me_, 11)
set(whoName, "TextTruncate", Enum.TextTruncate.AtEnd)
local whoGame = text(who, 40, 18, 92, 12, "Fix Car Race", 9, SOFT)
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
for i, entry in ipairs({ { "Home", "H" }, { "Pit", "P" }, { "Garage", "G" }, { "Rewards", "R" }, { "Settings", "S" } }) do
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
toggle("Pit", 1, "Auto Pit Stop", "Changes all 4 wheels when your car is in the box", "Pit")
selector("Pit", 2, function() return "Pit speed: " .. SPEEDS[State.PitPick][1] end,
function(step) cycle("PitPick", SPEEDS, step) end)
toggle("Pit", 3, "Auto Tap Bubble Boost", "Taps the 2x cash bubble", "Boost")
selector("Pit", 4, function() return "Bubbles: " .. BUBBLES[State.BoostPick][2] end,
function(step) cycle("BoostPick", BUBBLES, step) end)
local pitText = panel("Pit", 5, 112)
toggle("Garage", 1, "Auto Repair", "Goes to your broken cars and fixes them", "Repair")
toggle("Garage", 2, "Repair: Wash", "Mud spots", "Wash")
toggle("Garage", 3, "Repair: Dent", "Dent spots", "Dent")
toggle("Garage", 4, "Repair: Polish", "Polish spots", "Polish")
toggle("Garage", 5, "Auto Tune", "Fits parts, fuels and starts the dyno", "Tune")
local garageText = panel("Garage", 6, 76)
toggle("Rewards", 1, "Auto Buy Pads", "Steps on buy pads in your plot", "Pads")
toggle("Rewards", 2, "Auto Claim Daily", "Daily and time rewards", "Daily")
toggle("Rewards", 3, "Auto Claim Index", "Index rewards", "Index")
local rewardText = panel("Rewards", 4, 148)
local infoCard = frame(pages.Settings, 0, 72, INNER, 150, CARD, 9)
stroke(infoCard, 0.92)
local info = text(infoCard, 12, 6, INNER - 24, 138, "Loading...", 9)
set(info, "Font", Enum.Font.Gotham)
set(info, "TextYAlignment", Enum.TextYAlignment.Top)
set(info, "TextWrapped", true)
local forgetButton = button(pages.Settings, 0, 228, 193, 30, "STOP ALL", 10, 9)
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
local game_ = text(card, 0, 96, 290, 12, "F I X   C A R   R A C E", 9, SOFT)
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
local count = { stops = 0, wheels = 0, repaired = 0, spots = 0, tuned = 0, taps = 0, pads = 0, claims = 0 }
local logs, replies = {}, {}
local why = "Ready. Pick what to automate."
local pitNote, garageNote, rewardNote = "Turn on Auto Pit Stop to start.", "Nothing fixed yet.", "Nothing claimed yet."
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
local function money(textValue)
local number, unit = tostring(textValue):gsub("[%$,%s]", ""):match("^([%d%.]+)(%a*)$")
if not (number and tonumber(number)) then return nil end
for p, u in ipairs(UNITS) do
if lower(u) == lower(unit) then return tonumber(number) * 1000 ^ (p - 1) end
end
return nil
end
local function cash()
local list = {}
local stats = LP:FindFirstChild("leaderstats")
for _, v in ipairs(stats and stats:GetChildren() or {}) do
local name = lower(v.Name)
if name:find("cash") or name:find("money") then list[#list + 1] = v.Value end
end
local a, b = attr(LP, "Cash"), attr(LP, "Money")
if a ~= nil then list[#list + 1] = a end
if b ~= nil then list[#list + 1] = b end
for _, value in ipairs(list) do
if type(value) == "number" then return value end
local parsed = money(value)
if parsed then return parsed end
end
return nil
end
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
local function go(position, settle)
local _, hrp, hum = me()
if not hrp then return false end
local delta = hrp.Position - position
if delta.Magnitude > 2.5 then
pcall(function() hum.Sit = false end)
pcall(function()
hrp.CFrame = CFrame.new(position)
hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
end)
task.wait(settle or 0.25)
end
return true
end
local function pivot(o)
local ok, cf = pcall(function()
if o:IsA("BasePart") then return o.CFrame end
return o:GetPivot()
end)
if ok then return cf end
return nil
end
local function hasPart(o)
if not o then return false end
if o:IsA("BasePart") then return true end
return o:FindFirstChildWhichIsA("BasePart", true) ~= nil
end
local function pitFolder() return RS:FindFirstChild("PitStop") end
local function remote(name)
local f = pitFolder()
local r = f and f:FindFirstChild("Remotes")
return r and r:FindFirstChild(name)
end
local function fire(name, ...)
local target = remote(name)
if not target then
replies[name] = "remote not found"
return false
end
local ok, err = pcall(target.FireServer, target, ...)
if not ok then addLog(name .. ": " .. tostring(err)) end
return ok
end
local configs, configNote = {}, {}
local function loadModule(name)
if configs[name] ~= nil then return configs[name] or nil end
local f = pitFolder()
local module = f and f:FindFirstChild(name)
if not module then return nil end
local done, value = false, nil
task.spawn(function()
local ok, result = pcall(require, module)
if ok then value = result else addLog(name .. ": " .. tostring(result)) end
done = true
end)
local t = now()
while not done and now() - t < 4 do task.wait(0.1) end
configs[name] = type(value) == "table" and value or false
configNote[name] = type(value) == "table" and "ok" or "no"
return configs[name] or nil
end
local function plotFolder(p)
local lane = workspace:FindFirstChild("PitLane")
local plots = lane and lane:FindFirstChild("Plots")
return plots and plots:FindFirstChild("Plot" .. tostring(p))
end
local function myPlot()
local p = attr(LP, "Plot")
if type(p) == "number" and p > 0 then return p end
local lane = workspace:FindFirstChild("PitLane")
local plots = lane and lane:FindFirstChild("Plots")
for _, plot in ipairs(plots and plots:GetChildren() or {}) do
local owner = attr(plot, "Owner") or attr(plot, "OwnerId") or attr(plot, "UserId")
if owner == LP.UserId or owner == LP.Name or owner == tostring(LP.UserId) then
return tonumber(plot.Name:match("(%d+)$"))
end
end
return nil
end
local function numbers(car)
local a, b = tostring(car.Name):match("(%d+)_(%d+)$")
return tonumber(attr(car, "Plot")) or tonumber(a), tonumber(b)
end
local function isMine(car)
local owner = attr(car, "Owner") or attr(car, "OwnerId") or attr(car, "UserId")
if owner ~= nil then return owner == LP.UserId or owner == LP.Name or owner == tostring(LP.UserId) end
local mine, theirs = myPlot(), numbers(car)
if mine and theirs then return mine == theirs end
local _, hrp = me()
local cf = hasPart(car) and pivot(car)
return hrp ~= nil and cf and (cf.Position - hrp.Position).Magnitude < 120 or false
end
local function cars(folderName)
local f = workspace:FindFirstChild(folderName)
return f and f:GetChildren() or {}
end
local WHEEL_ORDER = { "FL", "FR", "RL", "RR" }
local WHEELS = {
FL = Vector3.new(-3.9, 1.6, -4.9), FR = Vector3.new(3.9, 1.6, -4.9),
RL = Vector3.new(-3.9, 1.6, 4.5), RR = Vector3.new(3.9, 1.6, 4.5),
}
local BOX_POS = Vector3.new(0, 1.6, -1.2)
local pitTries = {}
local function pitWaiting()
if not State.Pit then return nil end
for _, car in ipairs(cars("PitCars")) do
if attr(car, "Phase") == "service" and isMine(car) then
local t = pitTries[car]
if not t or now() >= t.after then return car end
end
end
return nil
end
local function carFrame(car)
local box = car:FindFirstChild("Hitbox")
if box and box:IsA("BasePart") then return box.CFrame * CFrame.new(-BOX_POS.X, -BOX_POS.Y, -BOX_POS.Z) end
return pivot(car)
end
local function pitStop(car)
local waits = SPEEDS[State.PitPick][2]
local frameCf = carFrame(car)
if not frameCf then return end
local t = pitTries[car] or { n = 0, after = 0 }
pitTries[car] = t
local started = now()
for _, wheel in ipairs(WHEEL_ORDER) do
if not State.Pit or not alive() or attr(car, "Phase") ~= "service" then break end
local p = WHEELS[wheel]
local side = p.X < 0 and -2.4 or 2.4
if not go(frameCf * Vector3.new(p.X + side, 2, p.Z)) then return end
pitNote = "Changing wheel " .. wheel .. " on " .. car.Name
for step = 1, 4 do
task.wait(waits[step])
fire("StepRequest", car, wheel, step, serverNow())
end
count.wheels = count.wheels + 1
task.wait(0.15)
end
if not State.Pit then return end
task.wait(0.6)
if attr(car, "Phase") ~= "service" then
count.stops = count.stops + 1
pitTries[car] = nil
pitNote = "Pit stop done in " .. string.format("%.1f", now() - started) .. "s"
else
t.n = t.n + 1
t.after = now() + (t.n >= 3 and 12 or 0.5)
pitNote = t.n >= 3 and "Car still waiting. Tap COPY REPORT." or "Doing the wheels again"
end
end
local JOBS = { wash = { "mud", "Mud", "Wash" }, dent = { "dent", "Dent", "Dent" }, polish = { "polish", "Polish", "Polish" } }
local LANE_U = { -52, 0, 52 }
local repairTries = {}
local function slotFrame(plot, lane, slot)
local cfg = loadModule("RepairConfig")
if not (cfg and plot and lane) then return nil end
local ok, cf = pcall(cfg.slotCF, plot, lane, slot)
if ok and typeof(cf) == "CFrame" then return cf end
return nil
end
local function laneOf(car, slot)
local lane = attr(car, "Lane")
if type(lane) == "number" then return lane end
local plot, n = numbers(car)
local cf = hasPart(car) and pivot(car)
if cf then
local best, dist = nil, 20
for i = 1, #LANE_U do
local s = slotFrame(plot, i, slot)
if s and (s.Position - cf.Position).Magnitude < dist then best, dist = i, (s.Position - cf.Position).Magnitude end
end
if best then return best end
end
if n and n >= 1 and n <= 3 then return n end
return 1
end
local function left(car, key)
local bits = attr(car, key)
if type(bits) ~= "string" then return 0 end
local _, n = bits:gsub("1", "1")
return n
end
local function repairJob()
if not State.Repair then return nil end
for _, car in ipairs(cars("RepairCars")) do
local slot = attr(car, "Slot")
local job = JOBS[slot]
if job and State[job[3]] and attr(car, "Parked") ~= false and left(car, job[2]) > 0 and isMine(car) then
local t = repairTries[car]
if not t or t.slot ~= slot or now() >= t.after then return car, slot, job end
end
end
return nil
end
local function repair(car, slot, job)
local plot = numbers(car) or myPlot()
local lane = laneOf(car, slot)
local spot = slotFrame(plot, lane, slot)
if spot then
if not go(spot * Vector3.new(0, 3, 9), 0.35) then return end
elseif hasPart(car) and pivot(car) then
if not go(pivot(car).Position + Vector3.new(9, 3, 0), 0.35) then return end
end
local t = repairTries[car]
if not t or t.slot ~= slot then t = { n = 0, after = 0, slot = slot } end
repairTries[car] = t
local before = left(car, job[2])
garageNote = job[3] .. ": " .. car.Name .. " (" .. before .. " spots)"
fire("RepairEvent", "Hold", lane, slot)
task.wait(0.3)
local bits = attr(car, job[2]) or ""
for i = 1, #bits do
if not State.Repair or not alive() or not car.Parent or pitWaiting() then break end
if (attr(car, job[2]) or ""):sub(i, i) == "1" then
fire("RepairEvent", "Fix", car, job[1], i)
task.wait(0.4)
end
end
task.wait(0.5)
fire("RepairEvent", "Let")
local after = (car.Parent and attr(car, "Slot") == slot) and left(car, job[2]) or 0
count.spots = count.spots + math.max(0, before - after)
if after == 0 then
count.repaired = count.repaired + 1
repairTries[car] = nil
garageNote = job[3] .. " finished on " .. car.Name
elseif not pitWaiting() and State.Repair then
t.n = t.n + 1
t.after = now() + (t.n >= 3 and 15 or 1.5)
if t.n >= 3 then garageNote = job[3] .. " not counted yet. Tap COPY REPORT." end
end
end
local FLOOR = { FRONT = Vector3.new(9.8, 0, -6), REAR = Vector3.new(9.8, 0, 5) }
local SLOTS = { FRONT = Vector3.new(0, 1, -8.6), REAR = Vector3.new(0, 3.2, 6.2) }
local CONSOLE = Vector3.new(-9.5, 0, -5.5)
local tuneTries = {}
local function bayOf(jet)
local b = tonumber(attr(jet, "Bay") or attr(jet, "TuneBay"))
local plot, n = numbers(jet)
return plot or myPlot(), b or n or tonumber(tostring(jet.Name):match("(%d+)$")) or attr(LP, "TuneBay") or 1
end
local function dynoFrame(jet, plot, bay)
local cfg = loadModule("TuningConfig")
if cfg and plot then
local ok, cf = pcall(cfg.dynoCF, plot, bay)
if ok and typeof(cf) == "CFrame" then return cf end
end
return hasPart(jet) and pivot(jet) or nil
end
local function needs(jet)
local list = {}
for kind in tostring(attr(jet, "Needs") or ""):gmatch("[^,%s]+") do list[#list + 1] = kind end
return list
end
local function done(jet, kind)
if kind == "FUEL" then return attr(jet, "Fuelled") ~= nil end
return attr(jet, "Fit_" .. kind) ~= nil or attr(jet, "Bolt_" .. kind) ~= nil
end
local function fuelStation(plot, bay)
local folder = plotFolder(plot)
local first = nil
for _, d in ipairs(folder and folder:GetDescendants() or {}) do
if d.Name == "Station" and d:IsA("BasePart") and attr(d, "Kind") == "FUEL" then
first = first or d
local parent = d.Parent and d.Parent.Name or ""
if parent == "Hangar" .. bay or parent:match("^Up_%w+_" .. bay .. "$") then return d end
end
end
return first
end
local function yourTurn(jet)
local run = attr(jet, "RunState")
return run == "wait" or (run == "work" and attr(jet, "RunBy") == "player")
end
local function tuneJob()
if not State.Tune then return nil end
for _, jet in ipairs(cars("TuningJets")) do
if attr(jet, "Stage") == "dyno" and yourTurn(jet) and isMine(jet) then
local t = tuneTries[jet]
if not t or now() >= t.after then return jet end
end
end
return nil
end
local function carrying() return attr(LP, "TuneCarry") end
local function waitFor(seconds, fn)
local t = now()
while now() - t < seconds do
if fn() then return true end
task.wait(0.1)
end
return fn() and true or false
end
local function part(jet, plot, bay, frameCf, kind)
if carrying() ~= kind then
if type(carrying()) == "string" and carrying() ~= "" then
fire("TuningEvent", "Drop", bay, carrying())
task.wait(0.4)
end
if not go(frameCf * (FLOOR[kind] + Vector3.new(2, 3, 0)), 0.35) then return end
garageNote = "Picking up the " .. lower(kind) .. " part"
fire("TuningEvent", "Grab", bay, kind)
waitFor(1, function() return carrying() == kind end)
end
if not go(frameCf * (SLOTS[kind] + Vector3.new(5, 2, 0)), 0.35) then return end
garageNote = "Fitting the " .. lower(kind) .. " part"
for _ = 1, 3 do
fire("TuningHold", bay, kind, CFrame.new(SLOTS[kind]))
task.wait(0.2)
end
fire("TuningEvent", "Fit", bay, kind, 0.1)
waitFor(1.5, function() return done(jet, kind) end)
end
local function fuel(jet, plot, bay, frameCf)
if attr(jet, "FuelAt") == nil then
if carrying() ~= "FUEL" then
if type(carrying()) == "string" and carrying() ~= "" then
fire("TuningEvent", "Drop", bay, carrying())
task.wait(0.4)
end
local station = fuelStation(plot, bay)
local spot = station and (station.Position + Vector3.new(0, 3, -3)) or (frameCf * Vector3.new(10.5, 3, 4))
if not go(spot, 0.35) then return end
garageNote = "Grabbing the fuel hose"
fire("TuningEvent", "Grab", bay, "FUEL")
waitFor(1, function() return carrying() == "FUEL" end)
end
if not go(frameCf * Vector3.new(-6, 3, 2), 0.35) then return end
garageNote = "Fuelling the car"
fire("TuningEvent", "Fuel", bay)
end
local limit = (tonumber(attr(jet, "FuelDur")) or 4) + 2.5
waitFor(limit, function() return done(jet, "FUEL") or not State.Tune or pitWaiting() ~= nil end)
end
local function tune(jet)
local plot, bay = bayOf(jet)
local frameCf = dynoFrame(jet, plot, bay)
if not frameCf then
garageNote = "Tune bay not found. Tap COPY REPORT."
return
end
local t = tuneTries[jet] or { n = 0, after = 0 }
tuneTries[jet] = t
local list, progressed = needs(jet), false
for _, kind in ipairs(list) do
if not State.Tune or not alive() or pitWaiting() then return end
if not done(jet, kind) then
if kind == "FUEL" then fuel(jet, plot, bay, frameCf) elseif SLOTS[kind] then part(jet, plot, bay, frameCf, kind) end
if done(jet, kind) then progressed = true end
end
end
local all = true
for _, kind in ipairs(list) do
if not done(jet, kind) then all = false end
end
if all and yourTurn(jet) then
if not go(frameCf * (CONSOLE + Vector3.new(0, 3, -2)), 0.35) then return end
garageNote = "Starting the dyno"
fire("TuningEvent", "Start", bay)
if waitFor(1.5, function() return not yourTurn(jet) end) then
count.tuned = count.tuned + 1
garageNote = "Dyno started on " .. jet.Name
tuneTries[jet] = nil
return
end
end
if pitWaiting() or not State.Tune then return end
t.n = progressed and 0 or (t.n + 1)
t.after = now() + (t.n >= 3 and 15 or 2)
if t.n >= 3 then garageNote = "Tuning stuck. Tap COPY REPORT." end
end
local padWait, padFails, lastScan, padList = {}, {}, -100, {}
local function padPrice(o)
for _, name in ipairs({ "Price", "Cost", "price" }) do
local v = attr(o, name)
if type(v) == "number" then return v end
end
for _, d in ipairs(o:GetDescendants()) do
if d:IsA("TextLabel") and tostring(d.Text):find("%$") then
local v = money(tostring(d.Text):match("%$%s*[%d%.,]+%a*") or "")
if v then return v end
end
end
return nil
end
local function looksLikePad(d)
local name = lower(d.Name)
if name:find("paddle") or name:find("padding") or name:find("padlock") then return false end
if attr(d, "Price") ~= nil or attr(d, "Cost") ~= nil then return true end
if name:find("pad") or name:find("buy") or name:find("unlock") then return true end
local parent = d.Parent
return parent ~= nil and parent:IsA("Folder") and (lower(parent.Name):find("pads") ~= nil or lower(parent.Name):find("buttons") ~= nil)
end
local function scanPads()
local found, taken = {}, {}
local function inside(d)
local p = d.Parent
while p and p ~= workspace do
if taken[p] then return true end
p = p.Parent
end
return false
end
local function consider(d)
if #found >= 60 or taken[d] then return end
if (d:IsA("Model") or d:IsA("BasePart")) and looksLikePad(d) and hasPart(d) and not inside(d) then
taken[d] = true
found[#found + 1] = d
end
end
local plot = myPlot()
local roots = {}
if plot and plotFolder(plot) then roots[#roots + 1] = plotFolder(plot) end
for _, o in ipairs(workspace:GetChildren()) do
if lower(o.Name):find("pads") or lower(o.Name):find("buttons") then roots[#roots + 1] = o end
end
for _, root in ipairs(roots) do
local list = root:GetDescendants()
for i, d in ipairs(list) do
consider(d)
if i % 800 == 0 then task.wait() end
end
end
return found
end
local function padStep()
if now() - lastScan > 8 then
lastScan = now()
padList = scanPads()
end
local wallet = cash()
local _, hrp = me()
if not hrp then return end
local best, bestPrice = nil, nil
for _, pad in ipairs(padList) do
if pad.Parent and (padWait[pad] or 0) <= now() then
local price = padPrice(pad)
if not (price and wallet and price > wallet) then
local rank = price or math.huge
if not best or rank < bestPrice then best, bestPrice = pad, rank end
end
end
end
if not best then
if #padList == 0 then rewardNote = "No buy pad found. Walk to one, then COPY REPORT." end
return
end
local cf = pivot(best)
if not cf then return end
if not go(cf.Position + Vector3.new(0, 3.2, 0), 0.3) then return end
fire("StepOn", best)
rewardNote = "Stepped on " .. best.Name
task.wait(0.8)
if not best.Parent then
count.pads = count.pads + 1
rewardNote = "Bought " .. best.Name
lastScan = -100
else
padFails[best] = (padFails[best] or 0) + 1
padWait[best] = now() + math.min(900, 40 * 3 ^ (padFails[best] - 1))
end
end
local function tapStep()
local tap = RS:FindFirstChild("TapBoost")
if not tap then
replies.TapBoost = "remote not found"
return
end
local ids = { tostring(LP.UserId) }
if BUBBLES[State.BoostPick][1] == "all" then
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LP and p.UserId then ids[#ids + 1] = tostring(p.UserId) end
end
end
for _, id in ipairs(ids) do
if not State.Boost or not alive() then return end
if pcall(tap.FireServer, tap, "Tap", id) then count.taps = count.taps + 1 end
task.wait(0.12)
end
end
local function boostLeft()
local till = attr(LP, "BoostUntil")
if type(till) ~= "number" then return 0 end
return math.max(0, math.floor(till - serverNow()))
end
local function ask(kind, index)
local target = RS:FindFirstChild("HUDRequest")
local label = kind .. " " .. index
if not target then
replies[kind] = "remote not found"
return false
end
local result, finished = nil, false
task.spawn(function()
result = table.pack(pcall(target.InvokeServer, target, "Claim", { Index = index, Kind = kind }))
finished = true
end)
local t = now()
while not finished and now() - t < 5 do task.wait(0.05) end
if not finished then
replies[label] = "no answer"
return false
end
local parts = {}
for i = 2, math.min(result.n, 4) do parts[#parts + 1] = show(result[i], 1) end
local reply = (result[1] and "" or "error ") .. table.concat(parts, ", "):sub(1, 90)
local value = result[2]
local yes = result[1] and (value == true or (type(value) == "table" and (value.ok == true or value.success == true or value.Success == true)))
if index <= 2 or yes then replies[label] = reply end
if yes then count.claims = count.claims + 1 end
return yes
end
local function pressClaims(words)
local gui = LP:FindFirstChild("PlayerGui")
local pressed = 0
for _, b in ipairs(gui and gui:GetDescendants() or {}) do
if b:IsA("GuiButton") and pressed < 40 then
local label = lower(b:IsA("TextButton") and b.Text or "")
local child = b:FindFirstChildWhichIsA("TextLabel", true)
if child then label = label .. " " .. lower(child.Text) end
label = label .. " " .. lower(b.Name)
if label:find("claim") and not label:find("r%$") and not label:find("skip") and not label:find("buy") then
local path, p = "", b.Parent
while p and p ~= gui do
path = path .. "/" .. lower(p.Name)
p = p.Parent
end
local match = false
for _, w in ipairs(words) do
if path:find(w) or lower(b.Name):find(w) then match = true end
end
if match and not path:find("iwisee") then
pressed = pressed + 1
for _, signal in ipairs({ "Activated", "MouseButton1Click" }) do
if firesignal then
pcall(firesignal, b[signal])
elseif getconnections then
pcall(function()
for _, c in ipairs(getconnections(b[signal])) do c:Fire() end
end)
end
end
task.wait(0.2)
end
end
end
end
return pressed
end
local dailyWait, indexWait = 0, 0
local function dailyStep()
if now() < dailyWait then return end
dailyWait = now() + 60
rewardNote = "Checking daily and time rewards"
local got = 0
for i = 1, 12 do
if not State.Daily or not alive() then return end
if ask("Time", i) then got = got + 1 end
if i <= 7 and ask("Daily", i) then got = got + 1 end
task.wait(0.15)
end
local pressed = pressClaims({ "daily", "login", "time", "gift", "playtime" })
rewardNote = "Daily checked: " .. got .. " claimed, " .. pressed .. " buttons pressed"
end
local function indexStep()
if now() < indexWait then return end
indexWait = now() + 90
rewardNote = "Checking index rewards"
local got = 0
for i = 1, 30 do
if not State.Index or not alive() then return end
if ask("Index", i) then got = got + 1 end
task.wait(0.15)
end
local pressed = pressClaims({ "index", "collection" })
rewardNote = "Index checked: " .. got .. " claimed, " .. pressed .. " buttons pressed"
end
Act.Pit = function(on)
if on then pitTries = {} else pitNote = "Auto Pit Stop is off." end
end
Act.Repair = function(on) if on then repairTries = {} end end
Act.Tune = function(on) if on then tuneTries = {} end end
Act.Pads = function(on) if on then padWait, padFails, lastScan = {}, {}, -100 end end
Act.Daily = function(on) if on then dailyWait = 0 end end
Act.Index = function(on) if on then indexWait = 0 end end
Act.Forget = function()
for _, key in ipairs({ "Pit", "Boost", "Repair", "Tune", "Pads", "Daily", "Index" }) do
if State[key] then
State[key] = false
if Act["paint" .. key] then Act["paint" .. key]() end
end
end
toast("Stop", "every feature is off")
end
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
local function pathOf(o)
local parts, p = {}, o
while p and p ~= workspace and p ~= game and #parts < 7 do
table.insert(parts, 1, p.Name)
p = p.Parent
end
return table.concat(parts, ".")
end
local executorName_ = "Unknown"
pcall(function() executorName_ = tostring((identifyexecutor or getexecutorname)()) end)
Act.Report = function()
local lines = { "[iWiseeHUB FIX CAR RACE] executor " .. executorName_ .. " | place " .. tostring(game.PlaceId) }
local function add(line) lines[#lines + 1] = line end
local _, hrp = me()
add("ME: " .. LP.UserId .. " plot " .. tostring(myPlot()) .. " at " .. at(hrp and hrp.Position) .. " cash " .. tostring(cash())
.. " | RepairConfig " .. tostring(configNote.RepairConfig) .. " TuningConfig " .. tostring(configNote.TuningConfig))
add("PLAYER: " .. listing(LP:GetAttributes()):sub(1, 700))
for _, folderName in ipairs({ "PitCars", "RepairCars", "TuningJets" }) do
local list = cars(folderName)
add(folderName .. ": " .. #list)
local shown = 0
for _, car in ipairs(list) do
if shown < 2 and isMine(car) then
shown = shown + 1
local cf = hasPart(car) and pivot(car)
add("  " .. car.Name .. " at " .. at(cf and cf.Position) .. " " .. listing(car:GetAttributes()):sub(1, 420))
end
end
end
local pads = scanPads()
add("PADS: " .. #pads)
for i = 1, math.min(#pads, 12) do
add("  " .. pathOf(pads[i]) .. " price " .. tostring(padPrice(pads[i])))
end
add("COUNTS: " .. listing(count))
for name, value in pairs(replies) do add("REPLY " .. name .. ": " .. value) end
add("PIT: " .. pitNote)
add("GARAGE: " .. garageNote)
add("REWARDS: " .. rewardNote)
local gui = LP:FindFirstChild("PlayerGui")
local screens = {}
for _, o in ipairs(gui and gui:GetChildren() or {}) do
if #screens < 30 then screens[#screens + 1] = o.Name end
end
add("GUIS: " .. table.concat(screens, " "))
for _, line in ipairs(logs) do add("log " .. line) end
return table.concat(lines, "\n")
end
local ready = false
local function guarded(fn)
local ok, value = pcall(fn)
if not ok then
addLog(tostring(value))
warn("[iWiseeHUB] " .. tostring(value))
end
end
local function loop(key, step, pause)
task.spawn(function()
while alive() do
if State[key] then guarded(step) end
task.wait(pause)
end
end)
end
local function start()
if ready or not alive() then return end
ready = true
task.spawn(function()
while alive() do
guarded(function()
local car = pitWaiting()
if car then return pitStop(car) end
local jet = tuneJob()
local wreck, slot, job = repairJob()
if wreck then return repair(wreck, slot, job) end
if jet then return tune(jet) end
if State.Pads then padStep() end
end)
task.wait(0.35)
end
end)
loop("Boost", tapStep, 0.6)
loop("Daily", dailyStep, 1)
loop("Index", indexStep, 1)
end
task.spawn(function()
while alive() do
local ok, message = pcall(function()
local line = why
if not ready then
line = "Connecting to the game..."
elseif not pitFolder() then
line = "This is not Fix Car Race"
end
status.Text = (now() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and GREEN or SOFT
local wallet = cash()
counter.Text = wallet and ("$ " .. short(wallet)) or ("STOPS " .. count.stops)
local boost = boostLeft()
local boostText = boost > 0 and (math.floor(boost / 60) .. "m " .. (boost % 60) .. "s") or "off"
homeText.Text = "Pit stops " .. count.stops .. "  |  repaired " .. count.repaired .. "  |  tuned " .. count.tuned
.. "\n2x cash " .. boostText .. "  |  plot " .. tostring(myPlot() or "--")
pitText.Text = pitNote .. "\nStops " .. count.stops .. "  |  wheels " .. count.wheels
.. "\n2x cash boost: " .. boostText .. "  |  taps " .. count.taps
garageText.Text = garageNote .. "\nRepairs " .. count.repaired .. "  |  spots " .. count.spots .. "  |  dyno starts " .. count.tuned
rewardText.Text = rewardNote .. "\nPads bought " .. count.pads .. "  |  rewards claimed " .. count.claims
info.Text = "Player: " .. LP.Name .. "  |  " .. executorName_
.. "\nPlot: " .. tostring(myPlot() or "not found") .. "  |  game folder: " .. (pitFolder() and "ok" or "missing")
.. "\nRepair data: " .. tostring(configNote.RepairConfig or "-") .. "  |  tuning data: " .. tostring(configNote.TuningConfig or "-")
.. "\nSomething not working? Turn it on, wait 20s, then tap COPY REPORT and send it."
.. (logs[#logs] and ("\nNote: " .. tostring(logs[#logs]):sub(1, 140)) or "")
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
if not pitFolder() then
pcall(function() RS:WaitForChild("PitStop", 8) end)
end
start()
task.spawn(function()
loadModule("RepairConfig")
loadModule("TuningConfig")
end)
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
