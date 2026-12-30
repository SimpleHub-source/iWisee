-- iWiseeHUB | CHOP A TREE MONEY. Copy everything, last line: -- END iWiseeHUB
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
Chop = false, Hire = false, Pad = false, Player = false, Worker = false, Tree = false, Machine = false,
Roll = false, Target = 1, Speed = 1, StopAt = 5, RollPacket = 1,
}
local TARGETS = { "NEAREST", "RAREST FIRST" }
local SPEEDS = { { "NORMAL", 0.45 }, { "FAST", 0.22 }, { "SLOW", 1.5 } }
local TIERS = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Cosmic", "Secret" }
local ROLL_PACKETS = { { "AUTO" }, { "#33", 33 }, { "#37", 37 } }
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
text(header, 52, 28, 270, 12, "C H O P   A   T R E E   M O N E Y", 9, SOFT)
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
for i, name in ipairs({ "FARM", "UPGRADE", "AXE", "INFO" }) do
local b = button(tabBar, 3 + (i - 1) * 98, 3, 96, 22, name, 10, 7)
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
toggle("FARM", 1, "Auto Chop", "Chops the trees on your plot and drops the logs off", "Chop")
selector("FARM", 2, function() return "Chop first: " .. TARGETS[State.Target] end,
function(step) cycle("Target", TARGETS, step) end)
toggle("FARM", 3, "Auto Hire Worker", "Hires the next worker whenever the game allows it", "Hire")
toggle("FARM", 4, "Auto Buy Pad", "Teleports onto pads you can afford (never rebirth)", "Pad")
action("FARM", 0, 5, 194, "SAVE LOG DROP SPOT", function() if Act.SaveDrop then Act.SaveDrop() end end)
action("FARM", 202, 5, 194, "FORGET DROP SPOT", function() if Act.ForgetDrop then Act.ForgetDrop() end end)
toggle("UPGRADE", 1, "Player Upgrades", "Walk speed, carry capacity, axe power", "Player")
toggle("UPGRADE", 2, "Worker Upgrades", "Worker speed, carry, damage", "Worker")
toggle("UPGRADE", 3, "Tree Upgrades", "Tree luck, regrowth, bigger trees, lucky chop", "Tree")
toggle("UPGRADE", 4, "Machine Upgrades", "Speed, batch size and lucky output of your machines", "Machine")
selector("UPGRADE", 5, function() return "Buying speed: " .. SPEEDS[State.Speed][1] end,
function(step) cycle("Speed", SPEEDS, step) end)
toggle("AXE", 1, "Auto Roll Axe", "Rolls until you get the rarity below or better", "Roll")
local stopButton = button(pages.AXE, 0, 36, INNER, 33, "", 11, 9)
stroke(stopButton, 0.6)
local under = frame(pages.AXE, 0, 72, INNER, 108)
under.BackgroundTransparency = 1
pages.UNDER = under
selector("UNDER", 1, function() return "Roll packet: " .. ROLL_PACKETS[State.RollPacket][1] end,
function(step) cycle("RollPacket", ROLL_PACKETS, step) end)
action("UNDER", 0, 2, INNER, "SAVE ROLL STATION SPOT", function() if Act.SaveRoll then Act.SaveRoll() end end)
local axeText = panel("UNDER", 3, 36)
pages.UNDER = nil
local list = frame(pages.AXE, 0, 72, INNER, 108, CARD, 9)
list.Visible = false
stroke(list, 0.8)
local function paintStop()
stopButton.Text = "Stop at: " .. TIERS[State.StopAt] .. (list.Visible and "   ▲" or "   ▼")
end
local function openList(open)
list.Visible = open
under.Visible = not open
paintStop()
end
for i, tier in ipairs(TIERS) do
local b = button(list, 5 + (i - 1) % 3 * 129, 5 + math.floor((i - 1) / 3) * 34, 126, 30, tier, 10, 7)
b.BackgroundColor3 = OFF
connect(b.MouseButton1Click, function()
State.StopAt = i
openList(false)
end)
end
connect(stopButton.MouseButton1Click, function() openList(not list.Visible) end)
paintStop()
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
local counter = text(window, WIDTH - 112, HEIGHT - 23, 100, 18, "CHOPPED  0", 10)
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
local game_ = text(card, 0, 96, 290, 12, "C H O P   A   T R E E   M O N E Y", 9, SOFT)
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
local logs, res, recorded = {}, {}, {}
local count = { chopped = 0, pads = 0, hires = 0, upgrades = 0, rolls = 0 }
local function addLog(line)
line = tostring(line)
if logs[#logs] == line then return end
logs[#logs + 1] = line
if #logs > 20 then table.remove(logs, 1) end
end
local function now() return os.clock() end
local function attr(o, name)
local ok, value = pcall(function() return o:GetAttribute(name) end)
if ok then return value end
return nil
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function unit(v, fallback)
if v.Magnitude > 0.05 then return v.Unit end
return fallback or Vector3.new(0, 0, 1)
end
local function lower(value) return string.lower(tostring(value)) end
local function root()
local c = LP.Character
return c and c:FindFirstChild("HumanoidRootPart")
end
local function place(position, look)
local r = root()
if not r then return false end
local ok = pcall(function()
if look and flat(look - position).Magnitude > 0.2 then
r.CFrame = CFrame.lookAt(position, Vector3.new(look.X, position.Y, look.Z))
else
r.CFrame = CFrame.new(position)
end
end)
pcall(function() r.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
return ok
end
local function face(position)
local r = root()
if not r then return end
pcall(function()
if flat(position - r.Position).Magnitude > 0.5 then
r.CFrame = CFrame.lookAt(r.Position, Vector3.new(position.X, r.Position.Y, position.Z))
end
end)
end
local function carrying() return tonumber(attr(LP, "Carrying")) or 0 end
local function packetRemote()
local utils = RS:FindFirstChild("Utils")
local packet = utils and utils:FindFirstChild("Packet")
return packet and packet:FindFirstChild("RemoteEvent")
end
local FALLBACK_ID = { Swing = 23, Upgrade = 28, Hire = 30 }
local PATTERNS = { Swing = { "swing" }, Upgrade = { "upgrade" }, Hire = { "hire", "buyworker" },
Roll = { "rollaxe", "axeroll", "roll", "spin" } }
local AVOID = { Swing = { "worker" }, Upgrade = { "robux", "product" }, Hire = { "upgrade", "robux" },
Roll = { "skip", "robux", "rebirth", "scroll", "enroll", "troll", "setting", "toggle" } }
local function packetNames()
local remote = packetRemote()
if not remote then return {} end
local ok, all = pcall(function() return remote:GetAttributes() end)
return ok and all or {}
end
local function packetId(kind)
local names = packetNames()
local sorted = {}
for name, id in pairs(names) do
if type(id) == "number" then sorted[#sorted + 1] = { name = tostring(name), id = id } end
end
table.sort(sorted, function(a, b) return a.name < b.name end)
for _, pattern in ipairs(PATTERNS[kind]) do
local found = nil
for _, entry in ipairs(sorted) do
local name = lower(entry.name)
local good = name:find(pattern, 1, true) ~= nil
for _, bad in ipairs(AVOID[kind]) do
if name:find(bad, 1, true) then good = false end
end
if good and (not found or entry.id == FALLBACK_ID[kind]) then found = entry end
end
if found then return found.id, found.name end
end
return FALLBACK_ID[kind], nil
end
local thread = 99
local function send(id, payload, wantsAnswer, instances)
local remote = packetRemote()
if not remote or not id then return false end
local bytes, used = string.char(id), nil
if wantsAnswer then
thread = thread >= 126 and 100 or thread + 1
used = thread
bytes = bytes .. string.char(thread)
end
bytes = bytes .. (payload or "")
local ok, message = pcall(function()
if instances then
remote:FireServer(buffer.fromstring(bytes), instances)
else
remote:FireServer(buffer.fromstring(bytes))
end
end)
if not ok then addLog("packet: " .. tostring(message)) end
return ok, used
end
local function short(text_) return string.char(#text_) .. text_ end
local Game = {}
local function loadModules()
local function want(key, path)
task.spawn(function()
local node = RS
for _, name in ipairs(path) do
node = node and (node:FindFirstChild(name) or node:WaitForChild(name, 10))
end
if not node then return end
local ok, value = pcall(require, node)
if ok and type(value) == "table" then
Game[key] = value
else
addLog("require " .. key .. ": " .. tostring(value))
end
end)
end
want("Data", { "Client", "Data" })
want("Config", { "Shared", "Configs", "GameConfig" })
end
local function raw()
if not (Game.Data and Game.Data.Raw) then return nil end
local ok, value = pcall(Game.Data.Raw)
if ok and type(value) == "table" then return value end
return nil
end
local UNITS = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15, qi = 1e18 }
local function number(value)
if type(value) == "number" then return value end
local text_ = lower(value):gsub("[%$,%s]", "")
local digits, unit_ = text_:match("^([%d%.]+)(%a*)")
local n = tonumber(digits)
if not n then return nil end
return n * (UNITS[unit_] or 1)
end
local function cash()
local data = raw()
if data and tonumber(data.Cash) then return tonumber(data.Cash) end
local stats = LP:FindFirstChild("leaderstats")
if stats then
for _, child in ipairs(stats:GetChildren()) do
local name = lower(child.Name)
if name:find("cash") or name:find("money") then return number(child.Value) end
end
end
local own = attr(LP, "Cash")
return own and number(own) or nil
end
local plotCache = nil
local function myPlot()
if plotCache and plotCache.Parent and attr(plotCache, "Owner") == LP.UserId then return plotCache end
local plots = workspace:FindFirstChild("Plots")
if not plots then return nil end
for _, plot in ipairs(plots:GetChildren()) do
if attr(plot, "Owner") == LP.UserId then
plotCache = plot
return plot
end
end
return nil
end
local inside = { at = -100, list = {}, plot = nil }
local function plotParts()
local plot = myPlot()
if not plot then return {} end
if inside.plot ~= plot or now() - inside.at > 3 then
inside.plot, inside.at = plot, now()
inside.list = plot:GetDescendants()
end
return inside.list
end
local function positionOf(o)
local ok, position = pcall(function()
if o:IsA("BasePart") then return o.Position end
if o:IsA("Attachment") then return o.WorldPosition end
return o:GetPivot().Position
end)
return ok and position or nil
end
local skip = {}
local function skipped(o) return (skip[o] or 0) > now() end
local Drop = { saved = nil, learned = nil, part = nil, note = "not known yet" }
local delivering, lastCarry = false, 0
local function dropScore(part, plot)
local name = lower(part.Name)
if name:find("padcap") or name == "pad" or name:find("output") or name:find("drops")
or name:find("dropped") then
return 0
end
local chain, node, depth = name, part.Parent, 0
while node and node ~= plot and depth < 4 do
chain = chain .. "/" .. lower(node.Name)
node, depth = node.Parent, depth + 1
end
if chain:find("output") or chain:find("/trees") or chain:find("/felling") then return 0 end
local taker = name:find("input") or name:find("deposit") or name:find("intake") or name:find("hopper")
or name:find("feed") or name:find("drop") or name == "in" or name == "inzone"
local zone = name:find("zone")
if chain:find("peeler") then
if taker then return 100 end
if zone then return 80 end
return 0
end
if taker then return 60 end
if zone and (chain:find("truck") or chain:find("van") or chain:find("sell")) then return 30 end
return 0
end
local function dropCandidates()
local plot = myPlot()
local list = {}
if not plot then return list end
for _, o in ipairs(plotParts()) do
if o:IsA("BasePart") and not skipped(o) then
local score = dropScore(o, plot)
if score > 0 then list[#list + 1] = { part = o, score = score } end
end
end
table.sort(list, function(a, b) return a.score > b.score end)
return list
end
local function dropSpot()
if Drop.saved then
Drop.note = "saved by you"
return Drop.saved, nil
end
if Drop.learned then
Drop.note = "learned from you"
return Drop.learned, nil
end
if Drop.part and Drop.part.Parent then
Drop.note = Drop.part.Name
return Drop.part.Position, Drop.part
end
local best = dropCandidates()[1]
if best then
Drop.note = "trying " .. best.part.Name
return best.part.Position, best.part
end
Drop.note = "not found: save it"
return nil, nil
end
local function unload(before)
local limit = now() + 1.6
local last = carrying()
while now() < limit and alive() and carrying() > 0 do
task.wait(0.1)
if carrying() < last then
last = carrying()
limit = now() + 1.6
end
end
return carrying() < before
end
local function deliver()
local spot, part = dropSpot()
if not spot then
res.chop = "Stand where logs go, then SAVE LOG DROP SPOT"
return false
end
local before = carrying()
res.chop = "dropping " .. before .. " logs"
delivering = true
place(spot + Vector3.new(0, 3, 0))
local worked = unload(before)
if worked then
if part then Drop.part = part end
else
place(spot + Vector3.new(9, 3, 0))
task.wait(0.3)
place(spot + Vector3.new(0, 3, 0))
worked = unload(before)
if worked then
if part then Drop.part = part end
elseif part then
skip[part] = now() + 120
if Drop.part == part then Drop.part = nil end
addLog("logs not taken at " .. part.Name)
else
Drop.learned = nil
res.chop = "logs not taken at your saved spot"
task.wait(2)
end
end
lastCarry = carrying()
delivering = false
return worked
end
local function learnDrop()
local have = carrying()
local r = root()
if r and not delivering and have < lastCarry and not Drop.saved then
Drop.learned = r.Position - Vector3.new(0, 3, 0)
res.drop = "learned the drop spot from you"
end
lastCarry = have
end
Act.SaveDrop = function()
local r = root()
if not r then return end
Drop.saved, Drop.note = r.Position - Vector3.new(0, 3, 0), "saved by you"
toast("Logs", "drop spot saved")
end
Act.ForgetDrop = function()
Drop.saved, Drop.learned, Drop.part, Drop.note = nil, nil, nil, "not known yet"
toast("Logs", "drop spot forgotten")
end
local Chop = { tree = nil, nextSwing = 0, swings = 0, since = 0 }
local function treeFolder()
local plot = myPlot()
return plot and plot:FindFirstChild("Trees")
end
local function treeChance(model)
local config = Game.Config
local key = attr(model, "Key") or attr(model, "Tree") or model.Name
local data = config and config.TreeByKey and config.TreeByKey[key]
return data and tonumber(data.Chance) or 0
end
local function pickTree()
local folder = treeFolder()
local r = root()
if not (folder and r) then return nil end
local best, bestRank, bestDist = nil, -1, 1e9
for _, model in ipairs(folder:GetChildren()) do
if model:IsA("Model") and not attr(model, "Locked") and not skipped(model) then
local position = positionOf(model)
if position then
local rank = State.Target == 2 and treeChance(model) or 0
local distance = flat(position - r.Position).Magnitude
if rank > bestRank or (rank == bestRank and distance < bestDist) then
best, bestRank, bestDist = model, rank, distance
end
end
end
end
return best
end
local function swingWait()
local speed = tonumber(attr(LP, "AxeSpeed")) or 1
return 0.45 / math.max(0.1, speed) + 0.03
end
local function chopStep()
if carrying() > 0 then
Chop.tree = nil
deliver()
return
end
local folder = treeFolder()
if not folder then
res.chop = "your plot was not found"
return
end
local tree = Chop.tree
if tree and tree.Parent ~= folder then
count.chopped = count.chopped + 1
Chop.tree = nil
local limit = now() + 1.3
while now() < limit and alive() and State.Chop and carrying() == 0 do task.wait(0.1) end
return
end
if not tree or attr(tree, "Locked") then
tree = pickTree()
Chop.tree, Chop.swings, Chop.since = tree, 0, now()
if not tree then
res.chop = "waiting for trees to grow"
return
end
end
local r = root()
local position = positionOf(tree)
if not (r and position) then
Chop.tree = nil
return
end
local gap = flat(r.Position - position)
if gap.Magnitude > 9 or gap.Magnitude < 1.5 or math.abs(r.Position.Y - position.Y) > 25 then
local side = unit(gap)
local y = r.Position.Y
if math.abs(y - position.Y) > 25 then y = position.Y end
place(Vector3.new(position.X + side.X * 5, y, position.Z + side.Z * 5), position)
task.wait(0.12)
end
if now() >= Chop.nextSwing then
Chop.nextSwing = now() + swingWait()
face(position)
send(packetId("Swing"), nil, false, { tree })
Chop.swings = Chop.swings + 1
res.chop = "chopping " .. tree.Name
end
if Chop.swings > 80 or now() - Chop.since > 60 then
skip[tree] = now() + 45
Chop.tree = nil
addLog("tree did not fall, choosing another")
end
end
local Pad = { fails = {}, seen = 0 }
local ROBUX = "\238\128\130"
local function padBlocked(pad)
local words = lower(pad.Name) .. " " .. lower(pad.Parent and pad.Parent.Name or "")
for _, o in ipairs(pad:GetDescendants()) do
words = words .. " " .. lower(o.Name)
if o:IsA("TextLabel") then words = words .. " " .. lower(o.Text) end
end
return words:find("rebirth") ~= nil or words:find("robux") ~= nil or words:find("r%$") ~= nil
or words:find(ROBUX) ~= nil
end
local function padList()
local list = {}
for _, o in ipairs(plotParts()) do
if o.Name == "PadCap" and o.Parent and o:IsA("BasePart") and o.Parent:IsA("BasePart") then
list[#list + 1] = { cap = o, pad = o.Parent }
end
end
return list
end
local function affordable(entry, money)
local pad, cap = entry.pad, entry.cap
local cost = tonumber(attr(pad, "Cost"))
if not cost or attr(pad, "Locked") ~= nil or cap.Transparency >= 1 then return false end
if money then return cost <= money end
if cost <= 0 then return true end
local red = pad:FindFirstChild("PadCapRed")
return red ~= nil and red.Transparency >= 1
end
local function nextPad()
local money = cash()
local best, bestCost = nil, 1e18
for _, entry in ipairs(padList()) do
if not skipped(entry.pad) and affordable(entry, money) then
local cost = tonumber(attr(entry.pad, "Cost"))
if cost < bestCost then
if padBlocked(entry.pad) then
skip[entry.pad] = now() + 600
else
best, bestCost = entry, cost
end
end
end
end
return best, bestCost
end
local function buyPad(entry, cost)
local pad, cap = entry.pad, entry.cap
local r = root()
if not r then return end
local back = r.Position
local money = cash()
res.pad = "buying " .. pad.Name .. " $" .. math.floor(cost)
local top = pad.Position + Vector3.new(0, pad.Size.Y / 2 + 3.2, 0)
place(top + Vector3.new(0, 1, 0))
local function bought()
if not pad.Parent or not cap.Parent or cap.Transparency >= 1 then return true end
if tonumber(attr(pad, "Cost")) ~= cost or attr(pad, "Locked") ~= nil then return true end
local left = cash()
return money ~= nil and left ~= nil and cost > 0 and left <= money - cost * 0.9
end
local limit = now() + 1
while now() < limit and alive() and not bought() do task.wait(0.1) end
if not bought() then
local click = cap:FindFirstChild("Click")
if click and fireclickdetector then pcall(fireclickdetector, click) end
place(top)
task.wait(0.6)
end
if bought() then
count.pads = count.pads + 1
Pad.fails[pad] = 0
skip[pad] = now() + 1.5
else
Pad.fails[pad] = (Pad.fails[pad] or 0) + 1
skip[pad] = now() + (Pad.fails[pad] >= 2 and 90 or 5)
addLog("pad not bought: " .. pad.Name)
end
if not State.Chop then place(back) end
end
local AXE_TIERS = {
"Old Rusty Wood Stone Camp Iron",
"Leaf Moss Copper Bronze Sharp Steel Jungle Mint Lucky",
"Ocean Frost Silver Twin Sky Ice Storm BlueMoon",
"Grape Candy Night Amethyst BigChop Moon Magic Bubble",
"Gold Coin Cash Sun Lava Ruby Crystal Bank",
"Fire Dragon King RedMoon Phoenix Toxic Volcano",
"Angel Light Royal Thunder Heaven Star",
"Comet Galaxy Nebula Planet Space Cosmic",
"Shadow Void Glitch Rainbow Infinity",
}
local AXES, rank = {}, 0
for tier, line in ipairs(AXE_TIERS) do
for id in line:gmatch("%S+") do
rank = rank + 1
AXES[id] = { tier = tier, rank = rank }
end
end
local Roll = { saved = nil, station = nil, lookedAt = -100, nextAt = 0, pending = nil, got = nil, answered = false,
unread = 0, last = "-", best = nil, hex = "-", note = "not found" }
local function readAnswer(bytes)
local wait_ = Roll.pending
if not wait_ then return end
local at = bytes:find(string.char(wait_.id, wait_.thread + 128), 1, true)
if not at then return end
Roll.answered = true
local body_ = bytes:sub(at + 2, at + 600)
local hex = {}
for i = 1, math.min(#body_, 48) do hex[#hex + 1] = string.format("%02x", body_:byte(i)) end
Roll.hex = table.concat(hex, " ")
for id, info_ in pairs(AXES) do
local from = 1
while true do
local found = body_:find(id, from, true)
if not found then break end
local one = found > 1 and body_:byte(found - 1) == #id
local two = found > 2 and body_:byte(found - 1) == 0 and body_:byte(found - 2) == #id
if (one or two) and (not Roll.got or info_.rank > AXES[Roll.got].rank) then Roll.got = id end
from = found + 1
end
end
end
local listening = false
local function listen()
if listening then return end
local remote = packetRemote()
if not remote then return end
listening = true
connect(remote.OnClientEvent, function(data)
if not Roll.pending then return end
local ok, bytes = pcall(buffer.tostring, data)
if ok then readAnswer(bytes) end
end)
end
local function heldAxes()
local found = {}
local ok, all = pcall(function() return LP:GetAttributes() end)
if ok then
for name, value in pairs(all) do
if type(value) == "string" and AXES[value] and lower(name):find("axe") then found["a:" .. name] = value end
end
end
local data = raw()
if data then
for name, value in pairs(data) do
if type(value) == "string" and AXES[value] and lower(name):find("axe") then found["d:" .. name] = value end
end
end
return found
end
local function findStation()
if now() - Roll.lookedAt < 8 then return Roll.station end
Roll.lookedAt = now()
local best, bestScore = nil, 0
local function consider(o, score)
if score > bestScore and positionOf(o) then best, bestScore = o, score end
end
local function look(list)
for _, o in ipairs(list) do
local name = lower(o.Name)
if o:IsA("ProximityPrompt") then
local words = lower(o.ActionText) .. " " .. lower(o.ObjectText)
if words:find("roll") and o.Parent then consider(o.Parent, 100) end
elseif name:find("axeroll") or name:find("rollaxe") or name:find("axestation") or name:find("rollstation") then
consider(o, 90)
elseif name:find("axe") and (name:find("stand") or name:find("shop") or name:find("station") or name:find("altar")) then
consider(o, 70)
end
end
end
look(plotParts())
if not best then
for _, child in ipairs(workspace:GetChildren()) do
if child.Name ~= "Plots" then
look({ child })
pcall(function() look(child:GetChildren()) end)
end
end
end
Roll.station = best
return best
end
local function goStation()
local spot = Roll.saved
Roll.note = "saved by you"
if not spot then
local station = findStation()
spot = station and positionOf(station)
Roll.note = station and station.Name or "not found, rolling where you stand"
end
local r = root()
if spot and r and (r.Position - spot).Magnitude > 10 then
local side = unit(flat(r.Position - spot))
place(spot + side * 6 + Vector3.new(0, 1.5, 0), spot)
task.wait(0.35)
end
end
Act.SaveRoll = function()
local r = root()
if not r then return end
Roll.saved, Roll.note = r.Position, "saved by you"
toast("Axe", "roll station spot saved")
end
local function rollId()
local forced = ROLL_PACKETS[State.RollPacket][2]
if forced then return forced, "#" .. forced end
return packetId("Roll")
end
local function stopRoll(message)
State.Roll = false
if Act.paintRoll then Act.paintRoll() end
res.roll = message
toast("Axe", message)
end
Act.Roll = function()
Roll.nextAt, Roll.unread = 0, 0
end
local function rollStep()
listen()
local id, name = rollId()
if not id then
stopRoll("roll packet not found, try #33 or #37")
return
end
goStation()
if not State.Roll then return end
local money, before = cash(), heldAxes()
Roll.got, Roll.answered = nil, false
local bytes = string.char(1)
local nextThread = thread >= 126 and 100 or thread + 1
Roll.pending = { id = id, thread = nextThread }
if not send(id, bytes, true) then
Roll.pending = nil
return
end
local limit = now() + 2.5
while now() < limit and alive() and not Roll.got do
task.wait(0.1)
for key, value in pairs(heldAxes()) do
if before[key] ~= value then Roll.got = value end
end
if Roll.answered and not Roll.got and now() > limit - 1.8 then break end
end
Roll.pending = nil
local got = Roll.got
if got then
count.rolls = count.rolls + 1
Roll.unread = 0
local info_ = AXES[got]
Roll.last = got .. " (" .. TIERS[info_.tier] .. ")"
if not Roll.best or info_.rank > AXES[Roll.best].rank then Roll.best = got end
res.roll = "rolled " .. Roll.last .. " with " .. tostring(name or id)
if info_.tier >= State.StopAt then
stopRoll("got " .. got .. " (" .. TIERS[info_.tier] .. "), stopped")
end
Roll.nextAt = now() + 0.35
return
end
local left = cash()
local paid = money ~= nil and left ~= nil and left < money
if paid or (money == nil and Roll.answered) then
Roll.unread = Roll.unread + 1
if Roll.unread >= 3 then
stopRoll("cannot read the result, send me COPY REPORT")
return
end
Roll.nextAt = now() + 1
else
res.roll = Roll.answered and "roll refused (cash or too far), waiting" or "no answer to the roll, waiting"
Roll.nextAt = now() + 8
end
end
local MACHINES = { "Peeler", "Cutter", "Press", "Bundler", "Smelter", "DiamondPress", "Forge", "Packer", "TrophyMaker" }
local GROUPS = {
Player = { "WalkSpeed", "Carry", "Axe" },
Worker = { "WorkerSpeed", "WorkerCarry", "WorkerAxe" },
Tree = { "TreeLuck", "Regrowth", "TreeYield", "LuckyChop" },
}
local function ownedMachines()
local seen = {}
for _, o in ipairs(plotParts()) do
if o:IsA("Model") then seen[o.Name] = true end
end
local list = {}
for _, key in ipairs(MACHINES) do
if seen[key] then list[#list + 1] = key end
end
if #list == 0 then return MACHINES end
return list
end
local turn = 0
local function upgradeStep()
local list = {}
for _, group in ipairs({ "Player", "Worker", "Tree" }) do
if State[group] then
for _, key in ipairs(GROUPS[group]) do list[#list + 1] = key end
end
end
if State.Machine then
for _, key in ipairs(ownedMachines()) do
for _, part in ipairs({ "Speed", "Batch", "Lucky" }) do
list[#list + 1] = "M:" .. key .. ":" .. part
end
end
end
if #list == 0 then return end
turn = turn % #list + 1
if send((packetId("Upgrade")), short(list[turn]), true) then
count.upgrades = count.upgrades + 1
res.upgrade = "asked for " .. list[turn]
end
end
local function hireStep()
if not State.Hire then return end
if send((packetId("Hire")), nil, true) then
count.hires = count.hires + 1
res.hire = "asked for a worker"
end
end
local Brain = { why = "IDLE" }
local function brainStep()
if not (State.Chop or State.Pad or State.Roll) or not root() then
Brain.why = "IDLE"
return
end
if State.Roll and now() >= Roll.nextAt then
Brain.why = "ROLLING AXE"
rollStep()
return
end
if State.Pad then
local entry, cost = nextPad()
if entry then
Brain.why = "BUYING A PAD"
buyPad(entry, cost)
return
end
Brain.why = "WAITING FOR A PAD YOU CAN AFFORD"
end
if State.Chop then
chopStep()
Brain.why = res.chop or "CHOPPING"
elseif State.Roll then
Brain.why = res.roll or "WAITING TO ROLL"
end
end
local hooked, hookTried, recording = false, false, false
local queue = {}
local function ensureHook()
if hookTried then return hooked end
hookTried = true
if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return false end
local target = packetRemote()
local old = nil
local function handler(self, ...)
if running and recording and self == target and getnamecallmethod() == "FireServer" then
local mine = type(checkcaller) == "function" and checkcaller()
if not mine and #queue < 40 then queue[#queue + 1] = { ... } end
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
local function drainRecords()
while #queue > 0 do
local args = table.remove(queue, 1)
local ok, bytes = pcall(buffer.tostring, args[1])
if ok then
local shown_ = {}
for i = 1, math.min(#bytes, 24) do
local b = bytes:byte(i)
if b >= 32 and b < 127 and i > 2 then
shown_[#shown_ + 1] = string.char(b)
else
shown_[#shown_ + 1] = "\\" .. b
end
end
local line = table.concat(shown_)
if bytes:byte(1) ~= packetId("Swing") and recorded[#recorded] ~= line then
recorded[#recorded + 1] = line
if #recorded > 25 then table.remove(recorded, 1) end
toast("Recorded", "packet " .. tostring(bytes:byte(1)))
end
end
end
end
Act.Record = function()
if not ensureHook() then
toast("Record", "this executor cannot hook")
return false
end
recording = not recording
if recording then toast("Record", "now roll an axe by hand") end
return recording
end
local executor = "Unknown"
pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
local function listing(map)
local parts = {}
for name, value in pairs(map) do parts[#parts + 1] = tostring(name) .. "=" .. tostring(value):sub(1, 24) end
table.sort(parts)
return table.concat(parts, ", ")
end
local function attributesOf(o)
local ok, all = pcall(function() return o:GetAttributes() end)
return ok and listing(all) or "?"
end
Act.Report = function()
local lines = { "[iWiseeHUB CHOP A TREE] executor " .. executor .. " | place " .. tostring(game.PlaceId) }
local function add(line) lines[#lines + 1] = line end
local loaded = {}
for name in pairs(Game) do loaded[#loaded + 1] = name end
table.sort(loaded)
add("MODULES: " .. table.concat(loaded, " ") .. " | cash " .. tostring(cash()))
add("PACKETS: " .. listing(packetNames()))
local plot = myPlot()
add("PLOT: " .. (plot and plot.Name or "not found"))
if plot then
local names = {}
for _, child in ipairs(plot:GetChildren()) do names[#names + 1] = child.Name end
add(" children: " .. table.concat(names, ", "):sub(1, 300))
local folder = treeFolder()
local first = folder and folder:GetChildren()[1]
add(" trees: " .. (folder and #folder:GetChildren() or 0) .. (first and (" | " .. first.Name .. " {" .. attributesOf(first) .. "}") or ""))
local shown_ = 0
for _, entry in ipairs(padList()) do
if shown_ >= 10 then break end
if entry.cap.Transparency < 1 then
shown_ = shown_ + 1
add(" pad " .. entry.pad.Name .. " cost=" .. tostring(attr(entry.pad, "Cost")) .. " locked=" .. tostring(attr(entry.pad, "Locked")))
end
end
local zones = {}
for _, o in ipairs(plotParts()) do
local name = lower(o.Name)
if #zones < 14 and o:IsA("BasePart") and (name:find("zone") or name:find("input") or name:find("drop")
or name:find("deposit")) then
zones[#zones + 1] = (o.Parent and o.Parent.Name or "?") .. "/" .. o.Name
end
end
add(" zones: " .. table.concat(zones, ", "))
end
dropSpot()
add("drop: " .. Drop.note .. " | carrying " .. carrying())
add("station: " .. Roll.note .. " | last " .. Roll.last .. " | answer " .. Roll.hex)
add("PLAYER: " .. attributesOf(LP))
local data = raw()
if data then
local keys_ = {}
for key, value in pairs(data) do
keys_[#keys_ + 1] = tostring(key) .. "=" .. (type(value) == "table" and "{}" or tostring(value):sub(1, 16))
end
table.sort(keys_)
add("DATA: " .. table.concat(keys_, ", "):sub(1, 700))
end
for name, value in pairs(res) do add(" " .. name .. " = " .. tostring(value)) end
add("RECORDED: " .. table.concat(recorded, " ; "))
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
task.wait(2)
end
task.wait(type(interval) == "function" and interval() or interval)
end
end)
end
local ready = false
local function start()
if ready or not alive() then return end
ready = true
loop(0.08, brainStep)
loop(function() return SPEEDS[State.Speed][2] end, upgradeStep)
loop(3, hireStep)
loop(0.15, learnDrop)
end
local rollWas = false
loop(0.3, function()
drainRecords()
local line = "Ready. Pick what to automate."
if not ready then
line = "Connecting to the game..."
elseif not packetRemote() then
line = "This is not Chop A Tree Money"
elseif State.Chop or State.Pad or State.Roll then
line = Brain.why
elseif State.Hire or State.Player or State.Worker or State.Tree or State.Machine then
line = "Buying: " .. tostring(res.upgrade or res.hire or "...")
end
status.Text = (now() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and WHITE or SOFT
counter.Text = "CHOPPED  " .. count.chopped
axeText.Text = "Rolls " .. count.rolls .. "  |  last " .. Roll.last .. "\nbest " .. tostring(Roll.best or "-")
info.Text = "Player: " .. LP.Name .. "  |  " .. executor
.. "\nChopped " .. count.chopped .. "  |  pads " .. count.pads .. "  |  cash " .. tostring(cash() or "?")
.. "\nLog drop: " .. Drop.note
.. "\nRoll station: " .. Roll.note
.. "\n" .. tostring(res.roll or "Anti AFK is always on.")
.. (logs[#logs] and ("\nNote: " .. tostring(logs[#logs]):sub(1, 90)) or "")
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
local cleanup = env.IWISEE_UNLOAD
env.IWISEE_UNLOAD = function()
for key, value in pairs(State) do
if value == true then State[key] = false end
end
cleanup()
end
task.spawn(function()
local ok, message = pcall(loadModules)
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
status.Text = "ERROR: open INFO, tap COPY REPORT"
info.Text = "ERROR\n" .. string.sub(tostring(message), 1, 300)
end
-- END iWiseeHUB
