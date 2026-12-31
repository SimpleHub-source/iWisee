-- iWiseeHUB | FIGHT CHICKENS. Copy everything, last line: -- END iWiseeHUB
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
Hit = false, Gate = false, Safe = true, Roll = false, Equip = false, Rebirth = false, Tree = false,
Best = false, Potion = false, Collect = false, StylePick = 1, ZonePick = 1, StagePick = 1,
}
local STYLES = { { "close", "Stay close" }, { "circle", "Circle around (dodge)" } }
local ZONES = { "Farm Land", "Muddy", "Town", "Dunes", "Haunted", "Shipwreck", "Frozen Peak", "Scrapland", "Dragon Lair", "The Star", "Moonfang", "Gale Shrine", "Labyrinth", "Spearfall", "Bladefield", "Starry Maze", "Eclipse", "Crimson Hour", "Heaven's Storm", "Severed Heaven", "Tower of Ares", "Tower of Athena", "Tower of Poseidon", "Tower of Hades", "Tower of Zeus", "Tower of Azathoth", "Tower of Yog-Sothoth", "Tower of Nyarlathotep", "Tower of Shub-Niggurath", "Tower of Yaldabaoth" }
local STAGES = { "I", "II", "III", "IV", "Boss" }
local TYPES = { "Luck", "Coins", "Exp", "Damage", "Trait" }
local Wanted = { Luck = true, Coins = true, Exp = true, Damage = true, Trait = false }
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
local WIDTH, HEIGHT, INNER = 420, 338, 396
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
text(header, 52, 28, 270, 12, "F I G H T   C H I C K E N S", 9, SOFT)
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
for i, name in ipairs({ "FARM", "ROLL", "ZONE", "POTION", "SETUP" }) do
local b = button(tabBar, 3 + (i - 1) * 78, 3, 76, 22, name, 10, 7)
tabs[name] = b
local page = frame(window, 12, 92, INNER, 216)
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
toggle("FARM", 1, "Smart Auto Farm", "Walks to the best group, attacks, keeps best sword", "Hit")
selector("FARM", 2, function() return "Style: " .. STYLES[State.StylePick][2] end,
function(step) cycle("StylePick", STYLES, step) end)
toggle("FARM", 3, "Back Off On Low HP", "Walks away under 35% HP, returns at 70%", "Safe")
toggle("FARM", 4, "Auto Hit Gate", "Walks into the gate circle, then goes back to farming", "Gate")
local farmText = panel("FARM", 5, 69)
toggle("ROLL", 1, "Auto Roll", "Rolls for new swords", "Roll")
toggle("ROLL", 2, "Auto Equip Best Sword", "Keeps your strongest swords equipped", "Equip")
toggle("ROLL", 3, "Auto Rebirth", "Rebirths when the game allows it", "Rebirth")
toggle("ROLL", 4, "Auto Upgrade Tree", "Buys upgrade tree nodes", "Tree")
local rollText = panel("ROLL", 5, 69)
local paintStage
selector("ZONE", 1, function() return "Zone: " .. State.ZonePick .. ". " .. ZONES[State.ZonePick] end,
function(step) cycle("ZonePick", ZONES, step) end)
paintStage = selector("ZONE", 2, function() return "Stage: " .. STAGES[State.StagePick] end,
function(step) cycle("StagePick", STAGES, step) end)
action("ZONE", 0, 3, INNER, "TELEPORT NOW", function() if Act.Teleport then task.spawn(Act.Teleport) end end)
toggle("ZONE", 4, "Auto Best Unlocked Zone", "Finds your highest zone and goes there", "Best")
local zoneText = panel("ZONE", 5, 69)
toggle("POTION", 1, "Auto Use Potion", "Uses the chosen potion types", "Potion")
for i, kind in ipairs(TYPES) do
local chip = button(pages.POTION, (i - 1) * 80, 36, 76, 33, kind, 11, 9)
stroke(chip, 0.8)
local function paint()
chip.BackgroundColor3 = Wanted[kind] and WHITE or CARD
chip.TextColor3 = Wanted[kind] and BLACK or SOFT
end
paint()
connect(chip.MouseButton1Click, function()
Wanted[kind] = not Wanted[kind]
paint()
end)
end
toggle("POTION", 3, "Auto Collect Potion", "Picks up potions lying in the map", "Collect")
local potionText = panel("POTION", 4, 105)
local infoCard = frame(pages.SETUP, 0, 0, INNER, 170, CARD, 9)
stroke(infoCard, 0.9)
local info = text(infoCard, 12, 8, INNER - 24, 154, "Loading...", 10)
set(info, "Font", Enum.Font.Gotham)
set(info, "TextYAlignment", Enum.TextYAlignment.Top)
set(info, "TextWrapped", true)
local recordButton = button(pages.SETUP, 0, 180, 140, 32, "RECORD: OFF", 10, 9)
stroke(recordButton, 0.85)
connect(recordButton.MouseButton1Click, function()
local on = Act.Record and Act.Record()
recordButton.Text = on and "RECORD: ON" or "RECORD: OFF"
end)
local forgetButton = button(pages.SETUP, 148, 180, 100, 32, "FORGET", 10, 9)
stroke(forgetButton, 0.85)
connect(forgetButton.MouseButton1Click, function() if Act.Forget then Act.Forget() end end)
local copyButton = button(pages.SETUP, 256, 180, 140, 32, "COPY REPORT", 11, 9)
stroke(copyButton, 0.6)
local dot = frame(window, 14, HEIGHT - 17, 6, 6, SOFT, 3)
local status = text(window, 26, HEIGHT - 23, 270, 18, "Starting...", 10, SOFT)
set(status, "Font", Enum.Font.Gotham)
set(status, "TextTruncate", Enum.TextTruncate.AtEnd)
local counter = text(window, WIDTH - 112, HEIGHT - 23, 100, 18, "ROLLS SENT  0", 10)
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
local game_ = text(card, 0, 96, 290, 12, "F I G H T   C H I C K E N S", 9, SOFT)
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
local function features()
local RunService = game:GetService("RunService")
local Http = game:GetService("HttpService")
local SAVE = "iWisee_FightChickens_v2.json"
local logs, recorded, data = {}, {}, {}
local count = { rolls = 0, equips = 0, rebirths = 0, targets = 0, gates = 0, potions = 0, picked = 0, tree = 0 }
local why = "Ready. Pick what to automate."
local farmNote, zoneNote, potionNote = "Turn on Smart Auto Farm to start.", "Pick a zone, then TELEPORT NOW.", ""
local function addLog(line)
line = tostring(line)
if logs[#logs] == line then return end
logs[#logs + 1] = line
if #logs > 20 then table.remove(logs, 1) end
end
local function say(line) why = line end
local function now() return os.clock() end
local function lower(value) return string.lower(tostring(value)) end
local function attr(o, name)
local ok, value = pcall(function() return o:GetAttribute(name) end)
if ok then return value end
return nil
end
local function attributes(o)
local ok, all = pcall(function() return o:GetAttributes() end)
return ok and all or {}
end
local function isA(o, class)
local ok, value = pcall(function() return o:IsA(class) end)
return ok and value
end
local function show(value, depth)
if type(value) == "string" then return '"' .. value:sub(1, 40) .. '"' end
if type(value) == "table" and depth < 3 then
local parts = {}
for k, v in pairs(value) do
if #parts < 10 then parts[#parts + 1] = tostring(k) .. "=" .. show(v, depth + 1) end
end
return "{" .. table.concat(parts, ",") .. "}"
end
return tostring(value):sub(1, 30)
end
local function me()
local char = LP.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (hrp and hum) or hum.Health <= 0 then return nil end
return char, hrp, hum
end
local function place(cf)
local char, hrp = me()
if not char or not cf then return false end
local ok = pcall(function() char:PivotTo(cf) end)
if not ok then pcall(function() hrp.CFrame = cf end) end
pcall(function()
hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
end)
return true
end
local function pivotOf(o)
local ok, cf = pcall(function() return o:GetPivot() end)
if ok and cf then return cf end
ok, cf = pcall(function() return o.CFrame end)
if ok then return cf end
return nil
end
local function inWorld(o)
local ok, yes = pcall(function() return o.Parent ~= nil and o:IsDescendantOf(workspace) end)
return ok and yes
end
local function isCharacterPart(o)
for _, player in ipairs(Players:GetPlayers()) do
local char = player.Character
if char and (o == char or o:IsDescendantOf(char)) then return true end
end
return false
end
local function remotesRoot()
local node = RS:FindFirstChild("Packages")
node = node and node:FindFirstChild("Networker")
return node and node:FindFirstChild("_remotes")
end
local function serviceNames()
local names = {}
local root = remotesRoot()
for _, folder in ipairs(root and root:GetChildren() or {}) do names[#names + 1] = folder.Name end
table.sort(names)
return names
end
local ours = false
local function fire(tag, kind, method, args)
local root = remotesRoot()
local folder = root and root:FindFirstChild(tag)
if not folder then return false, "no service " .. tag end
local class = kind == "func" and "RemoteFunction" or "RemoteEvent"
local remote = folder:FindFirstChildOfClass(class)
if not remote then return false, "no " .. class .. " in " .. tag end
local reply = nil
ours = true
local ok, message = pcall(function()
if kind == "func" then
reply = remote:InvokeServer(method, table.unpack(args))
else
remote:FireServer(method, table.unpack(args))
end
end)
ours = false
if not ok then
addLog(tag .. "." .. method .. ": " .. tostring(message))
return false, message
end
return true, reply
end
local learned, potionIds, treeIds = {}, {}, {}
local attackOn, attackCalls = nil, 0
local KNOWN = {
roll = { tag = "Roll", kind = "func", method = "Roll", args = { true, 0 } },
equip = { tag = "Inventory", kind = "event", method = "EquipBest", args = {} },
tree = { tag = "UpgradeTree", kind = "event", method = "Buy", args = { "Main", "MoreWeaponsI" } },
potion = { tag = "Inventory", kind = "event", method = "UseItem", args = { "LuckPotion1" }, slot = 1 },
}
local GUESS = {
rebirth = { { "rebirth" }, { "Rebirth" } },
}
local function guesses(action)
local rule = GUESS[action]
local found = {}
if not rule then return found end
for _, name in ipairs(serviceNames()) do
for _, word in ipairs(rule[1]) do
if lower(name):find(word, 1, true) then
for _, method in ipairs(rule[2]) do found[#found + 1] = { tag = name, kind = "event", method = method, args = {} } end
break
end
end
end
return found
end
local function source(action)
if learned[action] then return "learned" end
if KNOWN[action] then return "ready" end
if #guesses(action) > 0 then return "guess" end
return "teach me"
end
local function run(action, extra)
local known = learned[action] or KNOWN[action]
if known then
local args = {}
for i, v in ipairs(known.args) do args[i] = v end
if action == "tree" then
args = { extra.tree, extra.id }
elseif extra then
if known.slot then args[known.slot] = extra else args[1] = extra end
end
return fire(known.tag, known.kind, known.method, args)
end
local any = false
for _, g in ipairs(guesses(action)) do
if fire(g.tag, g.kind, g.method, extra and { extra } or {}) then any = true end
end
return any
end
local function save()
if not writefile then return end
pcall(function() writefile(SAVE, Http:JSONEncode({ learned = learned, potions = potionIds, nodes = treeIds })) end)
end
local function load_()
if not (isfile and readfile) then return end
pcall(function()
if not isfile(SAVE) then return end
local old = Http:JSONDecode(readfile(SAVE))
learned = old.learned or learned
learned.attack = nil
potionIds = old.potions or potionIds
treeIds = old.nodes or treeIds
end)
end
local function classify(tag, method, args)
local m, t = lower(method), lower(tag)
local potionSlot, textSlot = nil, nil
for i, v in ipairs(args) do
if type(v) == "string" then
textSlot = textSlot or i
if lower(v):find("potion") then potionSlot = i end
end
end
if potionSlot and (m:find("use") or m:find("drink") or m:find("consume") or m:find("activate")) then return "potion", potionSlot end
if m:find("rebirth") or (t:find("rebirth") and not m:find("get")) then return "rebirth", nil end
if m:find("equipbest") or (m:find("equip") and m:find("best")) then return "equip", nil end
if m:find("roll") and not (m:find("auto") or m:find("set") or m:find("toggle") or m:find("result") or m:find("done") or m:find("finish")) then return "roll", nil end
if m:find("zone") or t == "zone" then return nil, nil end
if t == "upgradetree" and m == "buy" and type(args[2]) == "string" then return "tree", 2 end
if m:find("wall") or m:find("gate") or m:find("barrier") or m:find("break") then return "gate", nil end
return nil, nil
end
local function learn(tag, kind, method, args)
local action, slot = classify(tag, method, args)
if not action then return end
local first = not learned[action]
learned[action] = { tag = tag, kind = kind, method = method, args = args, slot = slot }
if action == "potion" then
local id = args[slot]
for _, kindName in ipairs(TYPES) do
if lower(id):find(lower(kindName == "Coins" and "coin" or kindName), 1, true) == 1 then potionIds[kindName] = id end
end
if lower(id):find("trait") then potionIds.Trait = id end
elseif action == "tree" then
local id = args[slot]
local seen = false
for _, old in ipairs(treeIds) do if old.id == id then seen = true end end
if not seen then treeIds[#treeIds + 1] = { tree = args[1], id = id } end
end
save()
if first then toast("Learned", action) end
end
local recording, queue, hooked = false, {}, false
local function ensureHook()
if hooked then return true end
if not (hookmetamethod and getnamecallmethod) then return false end
local ok = pcall(function()
local old
local wrap = newcclosure or function(f) return f end
old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
if not ours then
local first, value = ...
if first == "AutoAttack" and type(value) == "boolean" and getnamecallmethod() == "FireServer" then
attackOn, attackCalls = value, attackCalls + 1
end
end
if recording and not ours and #queue < 60 then
local method = getnamecallmethod()
if method == "FireServer" or method == "InvokeServer" then
queue[#queue + 1] = { self, method, table.pack(...) }
end
end
return old(self, ...)
end))
end)
hooked = ok
return ok
end
local function drain()
while #queue > 0 do
local call_ = table.remove(queue, 1)
local target, method, args = call_[1], call_[2], call_[3]
pcall(function()
local parent = target.Parent
local networker = parent and parent.Parent and parent.Parent.Name == "_remotes"
local parts = {}
for i = 1, math.min(args.n, 5) do parts[#parts + 1] = show(args[i], 0):sub(1, 60) end
local line = (networker and parent.Name or tostring(target.Name)) .. ":" .. method .. "(" .. table.concat(parts, ", ") .. ")"
if recorded[#recorded] ~= line then
recorded[#recorded + 1] = line
if #recorded > 30 then table.remove(recorded, 1) end
end
if networker and type(args[1]) == "string" then
local rest = {}
for i = 2, args.n do rest[i - 1] = args[i] end
learn(parent.Name, method == "InvokeServer" and "func" or "event", args[1], rest)
end
end)
end
end
Act.Record = function()
if not ensureHook() then
toast("Record", "this executor cannot hook")
return false
end
recording = not recording
if recording then toast("Record", "now tap Roll, Equip Best, etc. in the game") end
return recording
end
Act.Forget = function()
learned, potionIds, treeIds = {}, {}, {}
save()
toast("Setup", "learned actions cleared")
end
local inventory = {}
local function isPotionKey(key)
return type(key) == "string" and key:find("Potion") ~= nil and not key:find(" ")
end
local function sniff(value, depth)
if type(value) ~= "table" or depth > 4 then return end
for k, v in pairs(value) do
if isPotionKey(k) and type(v) == "number" then
inventory[k] = v
else
sniff(v, depth + 1)
end
end
end
local listening = {}
local function listen(folder)
local remote = folder:FindFirstChildOfClass("RemoteEvent")
if not remote or listening[remote] then return end
listening[remote] = true
local tag = folder.Name
connect(remote.OnClientEvent, function(...)
local args = table.pack(...)
local parts = {}
for i = 1, math.min(args.n, 4) do
parts[#parts + 1] = show(args[i], 0):sub(1, 140)
sniff(args[i], 0)
if isPotionKey(args[i]) and type(args[i + 1]) == "number" then inventory[args[i]] = args[i + 1] end
end
local key = tag
for i = 1, math.min(args.n, 2) do
if type(args[i]) == "string" then key = key .. "." .. args[i]:sub(1, 24) end
end
data[key] = table.concat(parts, ", "):sub(1, 220)
end)
end
local enemyNames, bossNames = {}, {}
local drops = {}
local function index(o)
if (isA(o, "Model") or isA(o, "BasePart")) and o.Name:find("Potion") then drops[o] = true end
end
local function scanWorld()
local n = 0
for _, o in ipairs(workspace:GetDescendants()) do
index(o)
n = n + 1
if n % 1500 == 0 then task.wait() end
end
end
local function isEnemy(o)
if not isA(o, "Model") then return false end
local n = o.Name
if n == "Training Dummy" then return false end
if enemyNames[n] then return true end
return n:find("Chick") ~= nil or n:find("Rooster") ~= nil or n:find("Hen$") ~= nil
end
local function enemyList()
local list = {}
local horde = workspace:FindFirstChild("Horde")
if not horde then return list end
for _, o in ipairs(horde:GetChildren()) do
if isEnemy(o) then list[#list + 1] = o end
end
return list
end
local function hidden(o)
local seen = 0
for _, part in ipairs(o:GetDescendants()) do
if isA(part, "BasePart") then
if part.Transparency == nil or part.Transparency < 0.95 then return false end
seen = seen + 1
if seen >= 8 then break end
end
end
return seen > 0
end
local function dead(o)
if not inWorld(o) then return true end
local hum = o:FindFirstChildOfClass("Humanoid")
if hum and hum.Health <= 0 then return true end
local health = attr(o, "Health")
if type(health) == "number" and health <= 0 then return true end
return attr(o, "Dead") == true
end
local skip = setmetatable({}, { __mode = "k" })
local function nearestEnemy(from)
local best, bestDistance = nil, 260
for _, o in ipairs(enemyList()) do
if not dead(o) and (not skip[o] or now() > skip[o]) then
local cf = pivotOf(o)
if cf and math.abs(cf.Position.Y - from.Y) < 60 then
local d = (cf.Position - from).Magnitude
if d < bestDistance and not hidden(o) then best, bestDistance = o, d end
end
end
end
return best
end
local atGate, going, fetching, retreating = false, false, false, false
local busyUntil = 0
local function reach()
local r = tonumber(attr(LP, "WeaponRange")) or 10
return math.max(6, r)
end
local function flat(a, b)
local dx, dz = a.X - b.X, a.Z - b.Z
return math.sqrt(dx * dx + dz * dz)
end
local moveGoal, moveAt = nil, 0
local function walk(point)
local char, _, hum = me()
if not char then return end
if not moveGoal or flat(point, moveGoal) > 1.5 or now() - moveAt > 1 then
moveGoal, moveAt = point, now()
pcall(function() hum:MoveTo(point) end)
end
end
local function stopWalk()
local char, hrp, hum = me()
if char and moveGoal then pcall(function() hum:MoveTo(hrp.Position) end) end
moveGoal = nil
end
local lastSpot, lastMoved = nil, 0
local function stuckFor(position)
if not lastSpot or flat(position, lastSpot) > 2 then lastSpot, lastMoved = position, now() end
return now() - lastMoved
end
local function jump()
local _, _, hum = me()
if hum then pcall(function() hum.Jump = true end) end
end
local function travel(goal, arrive, limit, key)
local started = now()
lastSpot = nil
while alive() and State[key] and not going and now() - started < limit do
local _, root = me()
if not root then return false end
if flat(root.Position, goal) <= arrive then
stopWalk()
return true
end
walk(Vector3.new(goal.X, root.Position.Y, goal.Z))
if stuckFor(root.Position) > 1.2 then jump() end
task.wait(0.2)
end
stopWalk()
return false
end
local function blocked(x, y)
local gui = LP:FindFirstChild("PlayerGui")
if not gui then return false end
local ok, list = pcall(function() return gui:GetGuiObjectsAtPosition(x, y) end)
if not ok then return false end
for _, o in ipairs(list) do
if isA(o, "GuiButton") then return true end
local mine = false
pcall(function() mine = o:FindFirstAncestor("iWiseeHub") ~= nil end)
if mine and o.BackgroundTransparency < 1 then return true end
end
return false
end
local TAP_POINTS = { { 0.72, 0.42 }, { 0.82, 0.3 }, { 0.3, 0.3 }, { 0.6, 0.18 }, { 0.9, 0.55 }, { 0.2, 0.45 } }
local attackNote = "not started"
local attackButton, buttonLooked = nil, -100
local function findAttackButton()
if attackButton and attackButton.Parent then return attackButton end
if now() - buttonLooked < 10 then return nil end
buttonLooked = now()
attackButton = nil
local gui = LP:FindFirstChild("PlayerGui")
for _, o in ipairs(gui and gui:GetDescendants() or {}) do
local n = lower(o.Name)
if isA(o, "GuiButton") and n:find("autoattack") then
attackButton = o
break
end
local other = n:find("pattern") or n:find("speed") or n:find("upgrade") or n:find("class")
if isA(o, "GuiButton") and not other and n:find("attack") then attackButton = o end
end
return attackButton
end
local function shownState(o)
local list = o:GetDescendants()
list[#list + 1] = o
local words = " "
for _, d in ipairs(list) do
local ok, value = pcall(function() return d.Text end)
if ok and type(value) == "string" then words = words .. lower(value):gsub("[^%a]", " ") .. " " end
end
if words:find(" off ") then return false end
if words:find(" on ") then return true end
return nil
end
local function tapButton(o)
local ok = pcall(function()
local corner_, size = o.AbsolutePosition, o.AbsoluteSize
local x, y = corner_.X + size.X / 2, corner_.Y + size.Y / 2
local top = LP.PlayerGui:GetGuiObjectsAtPosition(x, y)[1]
assert(not top or top == o or top:IsDescendantOf(o), "covered")
local inset = 0
pcall(function() inset = game:GetService("GuiService"):GetGuiInset().Y end)
local input = game:GetService("VirtualInputManager")
input:SendMouseButtonEvent(x, y + inset, 0, true, game, 0)
task.wait(0.05)
input:SendMouseButtonEvent(x, y + inset, 0, false, game, 0)
end)
return ok
end
local SIGNALS = { "Activated", "MouseButton1Click", "MouseButton1Down" }
local signalAt = 1
local function pressOnce(o)
for step = 0, #SIGNALS - 1 do
local name = SIGNALS[(signalAt - 1 + step) % #SIGNALS + 1]
local done = false
pcall(function()
if getconnections then
for _, c in ipairs(getconnections(o[name])) do
local ok = pcall(function() c:Fire() end)
if not ok then c.Function() end
done = true
end
elseif firesignal then
firesignal(o[name])
done = true
end
end)
if done then return true end
end
return tapButton(o)
end
local function tapScreen()
local char = me()
local tool = char and char:FindFirstChildOfClass("Tool")
if tool then pcall(function() tool:Activate() end) end
local view = workspace.CurrentCamera.ViewportSize
for _, p in ipairs(TAP_POINTS) do
local x, y = view.X * p[1], view.Y * p[2]
if not blocked(x, y) then
local ok = pcall(function()
local input = game:GetService("VirtualInputManager")
input:SendMouseButtonEvent(x, y, 0, true, game, 0)
task.wait(0.05)
input:SendMouseButtonEvent(x, y, 0, false, game, 0)
end)
attackNote = ok and "screen tap" or "this executor cannot tap"
return
end
end
end
local pressed, pressAt, tries, wasOn, callsBefore, stateBefore = false, -100, 0, false, 0, nil
local function ensureAttack()
local button_ = findAttackButton()
if not button_ then
tapScreen()
return
end
local shown = shownState(button_)
if shown ~= nil then attackOn = shown end
if pressed and stateBefore == nil and attackOn == false and tries == 1 then wasOn = true end
if attackOn == true then
attackNote = "game Auto Attack ON"
tries = 0
return
end
if now() - pressAt < 2 then return end
if attackOn == nil and pressed then
if hooked and attackCalls == callsBefore and tries < 3 then
signalAt = signalAt % #SIGNALS + 1
else
attackNote = "pressed Auto Attack once (turn it on by hand if it is off)"
return
end
end
if tries >= 4 then
attackNote = "could not turn Auto Attack on, tap it by hand"
return
end
pressAt, tries, callsBefore, stateBefore = now(), tries + 1, attackCalls, attackOn
if pressOnce(button_) then
pressed = true
attackNote = "turning Auto Attack on"
else
attackNote = "turn Auto Attack on by hand"
end
end
local function releaseAttack()
local button_ = findAttackButton()
if button_ and pressed and attackOn == true and not wasOn then pressOnce(button_) end
if attackOn ~= nil then pressed = false end
tries, wasOn = 0, false
end
local skip = setmetatable({}, { __mode = "k" })
local function around(from, radius)
local list = {}
for _, o in ipairs(enemyList()) do
if not dead(o) and (not skip[o] or now() > skip[o]) then
local cf = pivotOf(o)
if cf and math.abs(cf.Position.Y - from.Y) < 40 and flat(cf.Position, from) < radius and not hidden(o) then
list[#list + 1] = { model = o, at = cf.Position, d = flat(cf.Position, from) }
end
end
end
table.sort(list, function(a, b) return a.d < b.d end)
return list
end
local function choose(from, current)
local list = around(from, 220)
local best, bestScore, bestSize = nil, 0, 0
local currentScore, currentSize = 0, 0
local radius = reach()
for i = 1, math.min(#list, 60) do
local a, size = list[i], 0
for j = 1, math.min(#list, 60) do
if flat(a.at, list[j].at) <= radius then size = size + 1 end
end
local score = (1 + math.min(size, 8) * 0.6) / (a.d + 10)
if a.model == current then currentScore, currentSize = score, size end
if score > bestScore then best, bestScore, bestSize = a.model, score, size end
end
if current and currentScore > 0 and bestScore < currentScore * 1.8 then return current, currentSize end
return best, bestSize
end
local function health()
local h, m = tonumber(attr(LP, "Health")), tonumber(attr(LP, "MaxHealth"))
if not (h and m) then
local _, _, hum = me()
if hum then h, m = tonumber(hum.Health), tonumber(hum.MaxHealth) end
end
if h and m and m > 0 then return h / m end
return 1
end
local target, engaged, chosenAt, group, lastEquip, travelSince = nil, nil, -100, 0, -100, 0
local function hitStep()
if not State.Hit or atGate or going or fetching or now() < busyUntil then return end
local char, hrp = me()
if not char then
farmNote = "Waiting for your character"
target = nil
return
end
ensureAttack()
if not State.Equip and now() - lastEquip >= 20 then
lastEquip = now()
if run("equip") then count.equips = count.equips + 1 end
end
local from = hrp.Position
local hp = health()
if State.Safe and hp < 0.35 then
retreating = true
elseif hp > 0.7 or not State.Safe then
retreating = false
end
if retreating then
local x, z = 0, 0
for _, c in ipairs(around(from, 40)) do
local dx, dz = from.X - c.at.X, from.Z - c.at.Z
local length = math.max(1, math.sqrt(dx * dx + dz * dz))
x, z = x + dx / length * (41 - length), z + dz / length * (41 - length)
end
local length = math.sqrt(x * x + z * z)
if length > 0.1 then
if stuckFor(from) > 1 then
x, z = -z, x
jump()
end
walk(Vector3.new(from.X + x / length * 18, from.Y, from.Z + z / length * 18))
else
stopWalk()
end
farmNote = "HP " .. math.floor(hp * 100) .. "%: backing off to recover"
engaged, travelSince = nil, now()
return
end
if target and (dead(target) or hidden(target)) then target = nil end
if not target or now() - chosenAt >= 1 then
chosenAt = now()
local pick, size = choose(from, target)
if not pick then
for o in pairs(skip) do skip[o] = nil end
pick, size = choose(from, nil)
end
if pick ~= target then
target, engaged, travelSince, lastSpot = pick, nil, now(), nil
if target then count.targets = count.targets + 1 end
end
group = size
end
if not target then
stopWalk()
farmNote = "No chicken near you. Walk or teleport into a zone."
return
end
local cf = pivotOf(target)
if not cf then return end
local at = cf.Position
local d = flat(from, at)
local weapon = reach()
if d <= weapon then
engaged = engaged or now()
travelSince = now()
local limit = bossNames[target.Name] and 120 or 15
if now() - engaged > limit then
skip[target] = now() + 20
target = nil
return
end
else
engaged = nil
local still = stuckFor(from)
if still > 1.2 then jump() end
if still > 3.5 or now() - travelSince > 25 then
skip[target] = now() + 20
target, lastSpot = nil, nil
return
end
end
local stop = math.max(3, weapon * 0.55)
if STYLES[State.StylePick][1] == "circle" and d <= weapon then
local radius = math.max(4, weapon * 0.7)
local angle = math.atan2(from.Z - at.Z, from.X - at.X) + 0.7
walk(Vector3.new(at.X + math.cos(angle) * radius, from.Y, at.Z + math.sin(angle) * radius))
elseif d > stop + 1.5 then
walk(Vector3.new(at.X + (from.X - at.X) / d * stop, from.Y, at.Z + (from.Z - at.Z) / d * stop))
else
stopWalk()
end
farmNote = (d <= weapon and "Fighting " or "Walking to ") .. target.Name .. "  |  group of " .. group
.. "  |  HP " .. math.floor(hp * 100) .. "%"
.. "\n" .. attackNote
end
local function tagged(name)
local list = {}
pcall(function()
for _, o in ipairs(game:GetService("CollectionService"):GetTagged(name)) do
if inWorld(o) then list[#list + 1] = o end
end
end)
return list
end
local function gates()
local list = tagged("AreaGate")
if #list == 0 then list = tagged("NextZoneBarrier") end
return list
end
local function nearestGate(from)
local best, bestDistance = nil, 300
for _, gate in ipairs(gates()) do
local cf = pivotOf(gate)
if cf then
local d = flat(cf.Position, from)
if d < bestDistance then best, bestDistance = gate, d end
end
end
return best
end
local function solid(o)
local ok, value = pcall(function() return o.CanCollide end)
return ok and value == true
end
local function circleCentre(near)
local folder = workspace:FindFirstChild("WallBreakCircle")
if not folder then return nil end
local x, y, z, n = 0, 0, 0, 0
for _, o in ipairs(folder:GetDescendants()) do
if isA(o, "BasePart") then
local p = o.Position or (o.CFrame and o.CFrame.Position)
if p then x, y, z, n = x + p.X, y + p.Y, z + p.Z, n + 1 end
end
end
if n == 0 then return nil end
local centre = Vector3.new(x / n, y / n, z / n)
if flat(centre, near) < 60 then return centre end
return nil
end
local function gateSpot(gate, from)
for _, o in ipairs(gate:GetDescendants()) do
if lower(o.Name):find("circle") then
local cf = pivotOf(o)
if cf then return cf.Position end
end
end
local cf = pivotOf(gate)
if not cf then return nil end
local wall = tonumber(attr(gate, "WallX"))
if wall then
local side = from.X >= wall and 1 or -1
return Vector3.new(wall + side * 12, from.Y, cf.Position.Z)
end
local dx, dz = from.X - cf.Position.X, from.Z - cf.Position.Z
local length = math.sqrt(dx * dx + dz * dz)
if length < 1 then dx, dz, length = 0, 1, 1 end
return Vector3.new(cf.Position.X + dx / length * 10, from.Y, cf.Position.Z + dz / length * 10)
end
local gateNext = 0
local function gateStep()
if not State.Gate or going or fetching or retreating or now() < gateNext then return end
local char, hrp = me()
if not char then return end
local gate = nearestGate(hrp.Position)
if not gate then
if not State.Hit then farmNote = "No gate close to you" end
return
end
local spot = gateSpot(gate, hrp.Position)
if not spot then return end
atGate = true
local wasSolid = solid(gate)
local function up() return inWorld(gate) and not (wasSolid and not solid(gate)) end
local started, arrived = now(), nil
lastSpot = nil
while State.Gate and alive() and not going and up() and now() - started < 40 do
local _, root = me()
if not root then break end
local cf = pivotOf(gate)
local goal = (cf and circleCentre(cf.Position)) or spot
if flat(root.Position, goal) > 4 then
walk(Vector3.new(goal.X, root.Position.Y, goal.Z))
if stuckFor(root.Position) > 1.2 then jump() end
farmNote = "Walking to the gate"
else
stopWalk()
arrived = arrived or now()
end
if arrived then
if learned.gate then run("gate") end
farmNote = "Breaking the gate: " .. math.max(0, math.floor(13 - (now() - arrived))) .. "s"
if now() - arrived > 13 then break end
end
task.wait(0.3)
end
if not up() then
count.gates = count.gates + 1
say("Gate broken")
gateNext = now() + 5
elseif State.Gate then
farmNote = arrived and "Gate still standing, farming until you are stronger" or "Could not walk to the gate"
gateNext = now() + 90
end
stopWalk()
atGate = false
end
local function rollStep()
if State.Roll and run("roll") then count.rolls = count.rolls + 1 end
end
local function equipStep()
if State.Equip and run("equip") then
count.equips = count.equips + 1
end
end
local function rebirthStep()
if State.Rebirth and run("rebirth") then count.rebirths = count.rebirths + 1 end
end
local nodes, nodeAt, seenNode = {}, 0, {}
local ANCHORS = { "MoreWeaponsI", "UnlockAutoRoll" }
local TREES = { Main = true, Player = true, GoldenEggs = true, VoidEggs = true, GodlyEggs = true }
local function addNode(tree, id)
local key = tree .. "/" .. id
if seenNode[key] or id == "LongerReach" then return end
seenNode[key] = true
nodes[#nodes + 1] = { tree = tree, id = id }
end
local function isAnchor(value)
for _, a in ipairs(ANCHORS) do
if value == a then return true end
end
return false
end
local function dig(value, depth, seen, tree)
if type(value) ~= "table" or depth > 5 or seen[value] then return end
seen[value] = true
local hit = false
for k, v in pairs(value) do
if type(v) == "table" and (isAnchor(k) or isAnchor(v.Id) or isAnchor(v.Key) or isAnchor(v.Name)) then hit = true end
end
for k, v in pairs(value) do
if type(v) == "table" then
if hit then
local id = v.Id or v.Key or (type(k) == "string" and k) or v.Name
if type(id) == "string" then addNode(tree, id) end
end
dig(v, depth + 1, seen, (type(k) == "string" and TREES[k]) and k or tree)
end
end
end
local function findNodes()
for _, a in ipairs(treeIds) do
if not isAnchor(a.id) then ANCHORS[#ANCHORS + 1] = a.id end
end
local modules = RS:FindFirstChild("Modules")
local seen = {}
local tried = 0
for _, m in ipairs(modules and modules:GetDescendants() or {}) do
local n = lower(m.Name)
if isA(m, "ModuleScript") and (n:find("config") or n:find("tree") or n:find("upgrade") or n:find("node")) then
local ok, value = pcall(require, m)
if ok then dig(value, 0, seen, "Main") end
tried = tried + 1
if tried % 10 == 0 then task.wait() end
end
end
local gui = LP:FindFirstChild("PlayerGui")
for _, o in ipairs(gui and gui:GetDescendants() or {}) do
if isAnchor(o.Name) and o.Parent then
for _, sibling in ipairs(o.Parent:GetChildren()) do
if not isA(sibling, "UILayout") and #sibling.Name > 3 and sibling.ClassName == o.ClassName then addNode("Main", sibling.Name) end
end
end
end
addNode("Main", "MoreWeaponsI")
addNode("Main", "UnlockAutoRoll")
end
local treeRest = 0
local function treeStep()
if not State.Tree or now() < treeRest then return end
for _, a in ipairs(treeIds) do addNode(a.tree, a.id) end
if #nodes == 0 then return end
nodeAt = nodeAt % #nodes + 1
if run("tree", nodes[nodeAt]) then count.tree = count.tree + 1 end
if nodeAt == #nodes then treeRest = now() + 6 end
end
local function enter(zone, stage)
return fire("Zone", "event", "EnterZone", { zone, stage })
end
local function zonePart(zone, stage)
for _, o in ipairs(tagged("Zone")) do
if tonumber(attr(o, "Level")) == zone and tonumber(attr(o, "Area")) == stage then return o end
end
return nil
end
local function landing(part)
local cf = pivotOf(part)
if not cf then return nil end
local point = cf.Position + Vector3.new(0, 4, 0)
pcall(function()
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local ignore = { part }
if LP.Character then ignore[#ignore + 1] = LP.Character end
if workspace:FindFirstChild("Horde") then ignore[#ignore + 1] = workspace.Horde end
params.FilterDescendantsInstances = ignore
params.RespectCanCollide = true
local hit = workspace:Raycast(cf.Position + Vector3.new(0, 60, 0), Vector3.new(0, -400, 0), params)
if hit then point = hit.Position + Vector3.new(0, 4, 0) end
end)
return CFrame.new(point)
end
local function goTo(zone, stage, strict)
local char, hrp = me()
if not char then return false end
stopWalk()
local from = hrp.Position
local part = zonePart(zone, stage)
local ok = enter(zone, stage)
if not ok then return false end
local t = now()
while now() - t < 1 do
task.wait(0.1)
local _, root = me()
if root and (root.Position - from).Magnitude > 25 then return true end
end
if part and not strict then
local cf = landing(part)
if cf then
place(cf)
enter(zone, stage)
return true
end
end
return false
end
Act.Teleport = function()
if going then return end
going, target = true, nil
local zone, stage = State.ZonePick, State.StagePick
local moved = goTo(zone, stage)
going = false
busyUntil = now() + 1
zoneNote = moved and ("Now at " .. ZONES[zone] .. " " .. STAGES[stage])
or ("The game did not move you to " .. ZONES[zone] .. " " .. STAGES[stage] .. ". Locked, or send COPY REPORT.")
say(zoneNote)
end
local lastClimb, topZone, topStage = -1000, 1, 1
local function bestStep()
if not State.Best or going or atGate or now() - lastClimb < 180 then return end
lastClimb = now()
going, target = true, nil
local moves = 0
goTo(topZone, topStage, true)
for zone = topZone + 1, #ZONES do
if not State.Best or not alive() then break end
zoneNote = "Trying " .. ZONES[zone]
if not goTo(zone, 1, true) then break end
topZone, topStage, moves = zone, 1, moves + 1
end
if topZone <= 20 then
for stage = topStage + 1, 4 do
if not State.Best or not alive() then break end
zoneNote = "Trying " .. ZONES[topZone] .. " " .. STAGES[stage]
if not goTo(topZone, stage, true) then break end
topStage, moves = stage, moves + 1
end
end
if moves == 0 and topZone == 1 and topStage == 1 then
zoneNote = "The game did not move you. Unlock a new area, or send me COPY REPORT."
else
if moves == 0 then goTo(topZone, topStage, true) end
State.ZonePick, State.StagePick = topZone, topStage
zoneNote = "Highest reached: " .. ZONES[topZone] .. " " .. STAGES[topStage]
say(zoneNote)
end
going = false
busyUntil = now() + 1
end
local KINDS = {
Luck = { prefix = "LuckPotion", ids = { { "LuckPotion7", 60 }, { "LuckPotion6", 60 }, { "LuckPotion5", 60 }, { "LuckPotion4", 30 }, { "LuckPotion3", 20 }, { "LuckPotion2", 30 }, { "LuckPotion_x3_10", 30 }, { "LuckPotion1", 30 } } },
Coins = { prefix = "CoinPotion", ids = { { "CoinPotion7", 60 }, { "CoinPotion6", 60 }, { "CoinPotion5", 60 }, { "CoinPotion4", 30 }, { "CoinPotion3", 20 }, { "CoinPotion2", 30 }, { "CoinPotion1", 30 } } },
Exp = { prefix = "ExpPotion", ids = { { "ExpPotion7", 60 }, { "ExpPotion6", 60 }, { "ExpPotion5", 60 }, { "ExpPotion4", 30 }, { "ExpPotion3", 20 }, { "ExpPotion2", 30 }, { "ExpPotion1", 30 } } },
Damage = { prefix = "DamagePotion", ids = { { "DamagePotion5", 60 }, { "DamagePotion4", 30 }, { "DamagePotion_x6_20", 20 }, { "DamagePotion_x4_30", 30 }, { "DamagePotion2", 30 }, { "DamagePotion1", 30 } } },
Trait = { prefix = "TraitLuckPotion", ids = { { "TraitLuckPotion", 30 } } },
}
local function owned(id)
if inventory[id] then return inventory[id] end
local value = attr(LP, id)
if type(value) == "number" then return value end
return nil
end
local potionUntil = {}
local function choosePotion(kind)
local known = false
for _, entry in ipairs(KINDS[kind].ids) do
local n = owned(entry[1])
if n then known = true end
if n and n > 0 then return entry[1], entry[2] end
end
if known then return nil end
local id = potionIds[kind]
if not id then return nil end
for _, entry in ipairs(KINDS[kind].ids) do
if entry[1] == id then return id, entry[2] end
end
return id, 30
end
local function potionStep()
if not State.Potion then return end
local lines = {}
for _, kind in ipairs(TYPES) do
if Wanted[kind] then
local left = (potionUntil[kind] or 0) - now()
if left > 0 then
lines[#lines + 1] = kind .. " " .. math.ceil(left / 60) .. "m"
else
local id, minutes = choosePotion(kind)
if id and run("potion", id) then
potionUntil[kind] = now() + minutes * 60
count.potions = count.potions + 1
if inventory[id] then inventory[id] = inventory[id] - 1 end
lines[#lines + 1] = kind .. " used"
say("Used " .. id)
task.wait(0.4)
else
lines[#lines + 1] = kind .. (learned.potion and " none" or " needs teaching")
end
end
end
end
potionNote = table.concat(lines, "  |  ")
end
local visits = {}
local function collectStep()
if not State.Collect or atGate or going or retreating then return end
local char, hrp = me()
if not char then return end
local best, bestAt, bestDistance = nil, nil, 150
for o in pairs(drops) do
if not inWorld(o) then
drops[o] = nil
elseif not isCharacterPart(o) and (visits[o] or 0) < 2 then
local cf = pivotOf(o)
if cf and math.abs(cf.Position.Y - hrp.Position.Y) < 30 and flat(cf.Position, hrp.Position) < bestDistance then
best, bestAt, bestDistance = o, cf.Position, flat(cf.Position, hrp.Position)
end
end
end
if not best then return end
visits[best] = (visits[best] or 0) + 1
fetching = true
local back = hrp.Position
travel(bestAt, 3, 12, "Collect")
local _, root = me()
if root and inWorld(best) then
local parts = best:GetDescendants()
parts[#parts + 1] = best
for _, part in ipairs(parts) do
if firetouchinterest and isA(part, "BasePart") then
pcall(function()
firetouchinterest(root, part, 0)
firetouchinterest(root, part, 1)
end)
elseif fireproximityprompt and isA(part, "ProximityPrompt") then
pcall(fireproximityprompt, part)
end
end
end
task.wait(0.4)
if not inWorld(best) then
count.picked = count.picked + 1
say("Picked up a potion")
end
if not State.Hit then travel(back, 3, 12, "Collect") end
fetching = false
end
local function nudge()
pcall(function()
local user = game:GetService("VirtualUser")
user:CaptureController()
user:ClickButton2(Vector2.new(0, 0))
end)
end
local executor = "Unknown"
pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
local function listing(map)
local parts = {}
for name, value in pairs(map) do parts[#parts + 1] = tostring(name) .. "=" .. tostring(value):sub(1, 24) end
table.sort(parts)
return table.concat(parts, ", ")
end
local ACTIONS = { "roll", "equip", "rebirth", "potion", "tree", "gate" }
local function describe(action)
local k = learned[action] or KNOWN[action]
if not k and action == "gate" then return "optional, not recorded" end
if not k then return source(action) end
local parts = {}
for i, v in ipairs(k.args) do parts[i] = show(v, 0) end
return k.tag .. "." .. k.method .. "(" .. table.concat(parts, ",") .. ")"
end
local function describeTag(name)
local list = tagged(name)
local parts = {}
local _, hrp = me()
for i, o in ipairs(list) do
if i > 6 then break end
local cf = pivotOf(o)
local d = (cf and hrp) and math.floor((cf.Position - hrp.Position).Magnitude) or "?"
parts[#parts + 1] = (o.Parent and o.Parent.Name or "?") .. "/" .. o.Name .. " d" .. tostring(d) .. " {" .. listing(attributes(o)):sub(1, 90) .. "}"
end
return name .. " " .. #list .. ": " .. table.concat(parts, " ; ")
end
local function topLevel()
local parts = {}
for _, o in ipairs(workspace:GetChildren()) do
if #parts < 40 then parts[#parts + 1] = o.Name .. "(" .. #o:GetChildren() .. ")" end
end
return table.concat(parts, " ")
end
local function nearby()
local _, hrp = me()
if not hrp then return "" end
local seen, parts = {}, {}
local n = 0
for _, o in ipairs(workspace:GetDescendants()) do
if isA(o, "Model") and not isCharacterPart(o) then
local cf = pivotOf(o)
if cf and (cf.Position - hrp.Position).Magnitude < 80 then
local key = (o.Parent and o.Parent.Name or "?") .. "/" .. o.Name
if not seen[key] then
seen[key] = true
parts[#parts + 1] = key
n = n + 1
if n >= 30 then break end
end
end
end
end
return table.concat(parts, " ; ")
end
Act.Report = function()
local lines = { "[iWiseeHUB FIGHT CHICKENS] executor " .. executor .. " | place " .. tostring(game.PlaceId) }
local function add(line) lines[#lines + 1] = line end
add("SERVICES: " .. table.concat(serviceNames(), " "):sub(1, 1200))
for _, action in ipairs(ACTIONS) do add("ACTION " .. action .. ": " .. describe(action)) end
add("RECORDED: " .. table.concat(recorded, " ; "):sub(1, 2000))
add("COUNTS: " .. listing(count))
add("ENEMIES: " .. #enemyList() .. " | gates " .. #gates() .. " | tree nodes " .. #nodes .. " | hook " .. tostring(hooked))
local sample = enemyList()[1]
if sample then add("ENEMY SAMPLE: " .. sample.Name .. " {" .. listing(attributes(sample)):sub(1, 160) .. "}") end
local button_ = findAttackButton()
add("ATTACK: " .. attackNote .. " | state " .. tostring(attackOn) .. " | calls " .. attackCalls .. " | button " .. (button_ and button_.Name or "none")
.. " | says " .. tostring(button_ and shownState(button_)))
add("HEALTH: " .. math.floor(health() * 100) .. "%")
local circle = workspace:FindFirstChild("WallBreakCircle")
local _, root = me()
local centre = root and circleCentre(root.Position)
add("CIRCLE: " .. (circle and #circle:GetDescendants() or 0) .. " parts, " .. (centre and ("d" .. math.floor(flat(centre, root.Position))) or "not near"))
add("MAP: " .. topLevel():sub(1, 700))
for _, name in ipairs({ "Zone", "AreaGate", "NextZoneBarrier" }) do add("TAG " .. describeTag(name):sub(1, 600)) end
local some = {}
for i = 1, math.min(12, #nodes) do some[i] = nodes[i].id end
add("NODES: " .. table.concat(some, " "))
add("FARM: " .. farmNote)
add("ZONE: " .. zoneNote)
add("NEAR: " .. nearby():sub(1, 900))
add("INVENTORY: " .. listing(inventory))
local seen = 0
for key, value in pairs(data) do
if seen < 16 then add("DATA " .. key .. ": " .. value) end
seen = seen + 1
end
add("PLAYER: " .. listing(attributes(LP)):sub(1, 900))
local stats = LP:FindFirstChild("leaderstats")
for _, v in ipairs(stats and stats:GetChildren() or {}) do add("STAT " .. v.Name .. "=" .. tostring(v.Value)) end
for _, line in ipairs(logs) do add("log " .. line) end
return table.concat(lines, "\n")
end
local function loop(key, interval, fn)
local last = -1000
task.spawn(function()
local was = false
while alive() do
local on = State[key]
if on and (not was or now() - last >= interval) then
last = now()
local ok, message = pcall(fn)
if not ok then
addLog(tostring(message))
warn("[iWiseeHUB] " .. tostring(message))
atGate, going, fetching = false, false, false
end
end
was = on
task.wait(math.min(0.2, interval))
end
end)
end
Act.Gate = function(on)
if on then gateNext = 0 else stopWalk() end
end
Act.Hit = function(on)
target, engaged, retreating, chosenAt = nil, nil, false, -100
if on then
ensureHook()
pressAt, tries = -100, 0
else
stopWalk()
releaseAttack()
end
end
Act.Best = function(on)
if on then lastClimb = -1000 end
end
local ready = false
local function start()
if ready or not alive() then return end
ready = true
load_()
local root = remotesRoot()
if root then
for _, folder in ipairs(root:GetChildren()) do pcall(listen, folder) end
pcall(function()
connect(root.ChildAdded, function(folder)
task.wait(1)
pcall(listen, folder)
end)
end)
end
connect(workspace.DescendantAdded, function(o) pcall(index, o) end)
task.spawn(function()
while alive() do
local ok, message = pcall(scanWorld)
if not ok then addLog("scan: " .. tostring(message)) end
task.wait(15)
end
end)
loop("Hit", 0.2, hitStep)
loop("Gate", 3, gateStep)
loop("Roll", 1.5, rollStep)
loop("Equip", 15, equipStep)
loop("Rebirth", 10, rebirthStep)
loop("Tree", 0.4, treeStep)
loop("Best", 5, bestStep)
loop("Potion", 5, potionStep)
loop("Collect", 3, collectStep)
end
task.spawn(function()
while alive() do
local ok, message = pcall(function()
drain()
local line = why
if not ready then
line = "Connecting to the game..."
elseif not remotesRoot() then
line = "This is not Fight Chickens"
end
status.Text = (now() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and WHITE or SOFT
local board = LP:FindFirstChild("leaderstats")
local rolls = board and board:FindFirstChild("Rolls")
counter.Text = "ROLLS  " .. tostring(rolls and rolls.Value or count.rolls)
farmText.Text = farmNote
rollText.Text = "Roll: " .. source("roll") .. "  |  Equip: " .. source("equip")
.. "\nRebirth: " .. source("rebirth") .. "  |  Tree: " .. source("tree") .. " (" .. #nodes .. " nodes)"
.. "\nRebirth needs coins and stage 6 first."
.. "\nSETUP > RECORD to teach a button."
zoneText.Text = zoneNote
potionText.Text = potionNote
.. "\nPotion action: " .. source("potion")
.. "\nPicked up " .. count.picked .. "  |  used " .. count.potions
.. "\nFirst time: SETUP > RECORD, then use one potion by hand."
local rows = {}
for _, action in ipairs(ACTIONS) do rows[#rows + 1] = action .. ": " .. describe(action):sub(1, 56) end
info.Text = table.concat(rows, "\n")
.. "\nPlayer: " .. LP.Name .. "  |  " .. executor
.. "\nAnti AFK is always on."
.. (logs[#logs] and ("\nNote: " .. tostring(logs[#logs]):sub(1, 80)) or "")
end)
if not ok then
addLog(tostring(message))
warn("[iWiseeHUB] " .. tostring(message))
end
task.wait(0.3)
end
end)
connect(LP.Idled, nudge)
task.spawn(function()
local last = now()
while alive() do
if now() - last >= 240 then
last = now()
nudge()
end
task.wait(10)
end
end)
local cleanup = env.IWISEE_UNLOAD
env.IWISEE_UNLOAD = function()
for key, value in pairs(State) do
if value == true then State[key] = false end
end
recording, atGate, going, fetching = false, false, false, false
stopWalk()
cleanup()
end
task.spawn(function()
local ok, message = pcall(function()
local modules = RS:FindFirstChild("Modules") or RS:WaitForChild("Modules", 10)
local game_ = modules and modules:FindFirstChild("Game")
local enemyModule = game_ and game_:FindFirstChild("EnemyConfig")
if enemyModule then
local good, value = pcall(require, enemyModule)
if good and type(value) == "table" then
for name, def in pairs(value) do
if not (def.Prop or def.Dummy) then enemyNames[name] = true end
if def.Boss then bossNames[name] = true end
end
end
end
findNodes()
end)
if not ok then addLog("modules: " .. tostring(message)) end
task.wait(1)
start()
end)
task.delay(15, start)
end
local ok, message = xpcall(features, function(err)
local trace = ""
pcall(function() trace = debug.traceback() end)
return tostring(err) .. "\n" .. trace
end)
if not ok then
problem = "[iWiseeHUB] features failed\n" .. tostring(message)
warn(problem)
status.Text = "ERROR: open SETUP, tap COPY REPORT"
info.Text = "ERROR\n" .. string.sub(tostring(message), 1, 300)
end
-- END iWiseeHUB
