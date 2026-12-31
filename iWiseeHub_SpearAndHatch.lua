-- iWiseeHUB | SPEAR AND HATCH. Copy everything, last line: -- END iWiseeHUB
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
Throw = false, Best = false, Skip = false, Equip = false, Spear = false, Plot = false, Gym = false,
Index = false, Reward = false, Bubble = false, Giant = false, ReturnPick = 1, TargetPick = 1,
}
local RETURNS = {
{ "line", "Stay on line, throw again" },
{ "plot", "Go to plot, then throw again" },
{ "stop", "Go to plot and stop" },
}
local ZONES = {
"Meadow", "Forest", "Desert", "Volcano", "Savanna", "Jungle", "Lagoon", "Frostpeak", "Primeval", "Abyss",
"JadeRuins", "Paradise", "Umbral", "Wasteland", "Celestial", "ShatteredReality",
}
local TARGETS = { "Best (farthest)" }
for _, zone in ipairs(ZONES) do TARGETS[#TARGETS + 1] = zone end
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
text(header, 52, 28, 270, 12, "S P E A R   A N D   H A T C H", 9, SOFT)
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
for i, name in ipairs({ "THROW", "FARM", "EVENT", "INFO" }) do
local b = button(tabBar, 3 + (i - 1) * 98, 3, 96, 22, name, 10, 7)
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
toggle("THROW", 1, "Auto Perfect Throw", "Full power meter, again and again", "Throw")
selector("THROW", 2, function() return "After: " .. RETURNS[State.ReturnPick][2] end,
function(step) cycle("ReturnPick", RETURNS, step) end)
toggle("THROW", 3, "Auto Find Best Eggs", "Aims at the target and picks the rarest egg", "Best")
selector("THROW", 4, function() return "Target: " .. TARGETS[State.TargetPick] end,
function(step) cycle("TargetPick", TARGETS, step) end)
toggle("THROW", 5, "Auto Skip Cutscene", "Skips hatch and reveal scenes", "Skip")
local throwText = panel("THROW", 6, 33)
toggle("FARM", 1, "Auto Equip Best Pet", "Keeps your best animals equipped", "Equip")
toggle("FARM", 2, "Auto Buy Best Spear", "Buys the best spear you can pay for", "Spear")
toggle("FARM", 3, "Auto Upgrade Plot", "More animal slots when you have the money", "Plot")
toggle("FARM", 4, "Auto Upgrade Gym", "Upgrades the training machine", "Gym")
toggle("FARM", 5, "Auto Claim Index", "Claims finished index rewards", "Index")
toggle("FARM", 6, "Auto Claim Time Reward", "Play time rewards", "Reward")
toggle("EVENT", 1, "Auto Tap Train Bubble", "Takes the free bubbles while you train", "Bubble")
toggle("EVENT", 2, "Auto Giant Egg", "Joins the giant egg and hits it", "Giant")
local eventText = panel("EVENT", 3, 105)
panel("EVENT", 6, 33).Text = "Anti AFK is always on."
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
local counter = text(window, WIDTH - 112, HEIGHT - 23, 100, 18, "THROWS  0", 10)
set(counter, "TextXAlignment", Enum.TextXAlignment.Right)
selectTab("THROW")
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
local game_ = text(card, 0, 96, 290, 12, "S P E A R   A N D   H A T C H", 9, SOFT)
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
local logs, res, recorded, shapes = {}, {}, {}, {}
local count = { throws = 0, picks = 0, skips = 0, bubbles = 0, spears = 0, plot = 0, gym = 0, rewards = 0, joins = 0, hits = 0 }
local why = "Ready. Pick what to automate."
local throwNote, giantNote = "Turn on Auto Perfect Throw to start.", "Giant egg: waiting"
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
local function serverTime()
local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
if ok and type(t) == "number" then return t end
return os.time()
end
local function show(value, depth)
if type(value) == "string" then return '"' .. value:sub(1, 40) .. '"' end
if type(value) == "table" and depth < 4 then
local parts = {}
for k, v in pairs(value) do
if #parts < 12 then parts[#parts + 1] = tostring(k) .. "=" .. show(v, depth + 1) end
end
return "{" .. table.concat(parts, ",") .. "}"
end
return tostring(value):sub(1, 30)
end
local function R(name)
local folder = RS:FindFirstChild("Remotes")
return folder and folder:FindFirstChild(name)
end
local function send(name, ...)
local r = R(name)
if not r then
res[name] = "not found"
return false
end
local args = table.pack(...)
local asks = isA(r, "RemoteFunction")
local ok, a = pcall(function()
if asks then return r:InvokeServer(table.unpack(args, 1, args.n)) end
r:FireServer(table.unpack(args, 1, args.n))
return nil
end)
if not ok then
res[name] = "error " .. tostring(a):sub(1, 60)
addLog(name .. ": " .. tostring(a))
return false
end
if asks then res[name] = show(a, 1):sub(1, 90) end
return true, a
end
local function success(a)
return a == true or (type(a) == "table" and (a.ok == true or a.Ok == true or a.success == true or a.Success == true))
end
local Game = {}
local function loadModules()
local shared = RS:FindFirstChild("Shared") or RS:WaitForChild("Shared", 10)
if not shared then return end
for _, name in ipairs({ "ThrowConfig", "ThrowSlotSpot", "ThrowReturnSpot", "PlotSpot", "MapConfig", "PetConfig", "PlotConfig", "GiantEggConfig" }) do
task.spawn(function()
local node = shared:FindFirstChild(name) or shared:WaitForChild(name, 10)
if not node then return end
local ok, value = pcall(require, node)
if ok and type(value) == "table" then
Game[name] = value
else
addLog("require " .. name .. ": " .. tostring(value))
end
end)
end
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
local function throwZone()
local node = workspace:FindFirstChild("Map")
for _, name in ipairs({ "Field", "ThrowLine", "ThrowZone" }) do
node = node and node:FindFirstChild(name)
end
return node
end
local function insideZone(position, extra)
local zone = throwZone()
if not zone then return false end
local ok, inside = pcall(function()
local p = zone.CFrame:PointToObjectSpace(position)
local half = zone.Size * 0.5
return math.abs(p.X) <= half.X + extra and math.abs(p.Y) <= half.Y + extra and math.abs(p.Z) <= half.Z + extra
end)
return ok and inside
end
local function lineSpot(slot, char)
if Game.ThrowSlotSpot and type(slot) == "number" then
local ok, cf = pcall(Game.ThrowSlotSpot.Compute, slot, char)
if ok and cf then return cf end
end
local zone = throwZone()
if not zone then return nil end
local ok, cf = pcall(function()
local half = zone.Size.X / 2
local x = math.clamp(tonumber(slot) or 0, -half, half)
local pos = zone.CFrame:PointToWorldSpace(Vector3.new(x, 0, 0))
local facing = (Game.MapConfig and Game.MapConfig.FieldDirection) or zone.CFrame.LookVector
return CFrame.lookAt(pos, pos + facing)
end)
return ok and cf or nil
end
local cancelNode = nil
local function cancelAim()
if not (cancelNode and cancelNode.Parent) then
local scripts = LP:FindFirstChild("PlayerScripts")
for _, o in ipairs(scripts and scripts:GetDescendants() or {}) do
if o.Name == "CancelAim" and isA(o, "BindableFunction") then cancelNode = o end
end
end
if not cancelNode then return false end
local ok, value = pcall(function() return cancelNode:Invoke() end)
return ok and value == true
end
local HOLD = "iWisee"
local function hold(on)
local current = attr(LP, "GiantEggFight")
if on and current == nil then
pcall(function() LP:SetAttribute("GiantEggFight", HOLD) end)
elseif not on and current == HOLD then
pcall(function() LP:SetAttribute("GiantEggFight", nil) end)
end
end
local function stopTraining()
if attr(LP, "IsTraining") ~= true then return end
send("TrainingStop")
local t = now()
while attr(LP, "IsTraining") == true and now() - t < 2 do task.wait(0.1) end
task.wait(0.2)
end
local throwing, giantBusy, ownThrow = false, false, false
local started, rejected, slotHeld = nil, nil, nil
local function behindLine(char, hrp)
if Game.ThrowReturnSpot then
local ok, cf = pcall(Game.ThrowReturnSpot.Compute, char)
if ok and cf then return cf end
end
local zone = throwZone()
local ok, cf = pcall(function()
local facing = (Game.MapConfig and Game.MapConfig.FieldDirection) or zone.CFrame.LookVector
local depth = math.min(zone.Size.X, zone.Size.Z)
local pos = hrp.Position - facing * (depth + 8)
return CFrame.lookAt(pos, pos + facing)
end)
return ok and cf or nil
end
local function leaveLine()
if slotHeld then
slotHeld = nil
send("ThrowSlot", "Release")
end
local char, hrp = me()
if attr(LP, "GiantEggFight") == HOLD and char and insideZone(hrp.Position, 3) then
place(behindLine(char, hrp))
task.wait(0.5)
end
hold(false)
end
local function goPlot()
local cf = nil
if Game.PlotSpot then
pcall(function()
local plot = Game.PlotSpot.PlotOf(LP.UserId)
cf = plot and Game.PlotSpot.Return(plot)
end)
end
if not cf then
local plots = workspace:FindFirstChild("PetPlots")
for _, plot in ipairs(plots and plots:GetChildren() or {}) do
if attr(plot, "OwnerUserId") == LP.UserId then
pcall(function() cf = plot:GetPivot() + Vector3.new(0, 6, 0) end)
end
end
end
if cf then place(cf) end
end
local function backpack()
local cap = tonumber(attr(LP, "BackpackCap")) or 0
local bag = LP:FindFirstChild("PetInventory")
return bag and #bag:GetChildren() or 0, cap
end
local function setTarget()
if not State.Best then return end
local want = State.TargetPick - 1
if (tonumber(attr(LP, "ThrowTarget")) or 0) ~= want then
pcall(function() LP:SetAttribute("ThrowTarget", want) end)
send("SetSetting", "ThrowTarget", want)
task.wait(0.2)
end
end
local function landingTime(info)
local release = tonumber(info.ReleaseAt) or serverTime()
local landAt = release + (tonumber(info.Duration) or 6)
return math.min(math.max(0, landAt - serverTime()), 30)
end
local function skipScene()
send("HatchSkip")
count.skips = count.skips + 1
end
local function finishThrow(info)
task.wait(landingTime(info) + 0.4)
local choice = RETURNS[State.ReturnPick][1]
local where = choice == "line" and "line" or "plot"
if State.Skip then
skipScene()
task.wait(0.8)
send("HatchSkip")
task.wait(0.6)
else
local hold_ = (tonumber(info.HoldTime) or 5.9) + (tonumber(info.ReturnTime) or 1)
task.wait(math.min(hold_, 15))
end
send("ThrowReturn", where)
local t = now()
while attr(LP, "IsThrowing") == true and now() - t < 60 and alive() do
task.wait(0.5)
send("ThrowReturn", where)
end
if where == "plot" then
goPlot()
if choice == "stop" and State.Throw then
State.Throw = false
Act.paintThrow()
leaveLine()
throwNote = "Back on your plot. Auto throw is off."
else
task.wait(1.5)
end
end
end
local function throwOnce()
local char, hrp = me()
if not char then
throwNote = "Waiting for your character"
return
end
if attr(LP, "IsThrowing") == true then
send("ThrowReturn", "line")
throwNote = "Waiting for the last throw to end"
task.wait(1)
return
end
if RS:GetAttribute("EventThrowLock") == true then
throwNote = "Throwing is closed for a live event"
task.wait(3)
return
end
local pets, cap = backpack()
if cap > 0 and pets >= cap then
throwNote = "Backpack full " .. pets .. "/" .. cap .. ": sell some animals"
say(throwNote)
task.wait(5)
return
end
local zone = throwZone()
if not zone then
throwNote = "Throw line not found"
task.wait(3)
return
end
stopTraining()
hold(true)
if attr(LP, "ThrowMode") == "aiming" then
cancelAim()
task.wait(0.5)
end
local mode = attr(LP, "ThrowMode")
if mode == "entering" or mode == "aiming" or mode == "throwing" then
throwNote = "Close the game's throw screen once, then it continues"
task.wait(1)
return
end
setTarget()
local carried = attr(LP, "CarriedPetUid")
if type(carried) == "string" and carried ~= "" then
send("CarryPet", nil)
task.wait(0.2)
end
char, hrp = me()
if not char then return end
local offset = 0
pcall(function()
if insideZone(hrp.Position, 1) then offset = zone.CFrame:PointToObjectSpace(hrp.Position).X end
end)
if not (slotHeld and insideZone(hrp.Position, 1)) then
local _, slot = send("ThrowSlot", "Claim", offset)
slotHeld = type(slot) == "number" and slot or nil
place(lineSpot(slotHeld or offset, char))
task.wait(0.35)
end
if attr(char, "SpearDrawn") ~= true then
send("SpearHandling", "Draw")
task.wait(0.6)
end
if not State.Throw then return end
local half = (Game.ThrowConfig and tonumber(Game.ThrowConfig.MeterHalfPeriod)) or 1.05
local full = (Game.ThrowConfig and tonumber(Game.ThrowConfig.MeterMax)) or 20
started, rejected, ownThrow = nil, nil, true
if not send("MeterStart") then
ownThrow = false
throwNote = "Meter remote not found"
task.wait(3)
return
end
local goal = now() + half
while now() < goal - 0.012 do task.wait() end
send("ThrowRequest", full)
local t = now()
while not started and not rejected and now() - t < 6 do task.wait(0.1) end
ownThrow = false
if rejected then
throwNote = "Throw refused: " .. rejected
say(throwNote)
slotHeld = nil
task.wait(2)
return
end
if not started then
throwNote = "The server did not answer the throw"
slotHeld = nil
task.wait(2)
return
end
local info = started
count.throws = count.throws + 1
throwNote = "Throw " .. count.throws
if tonumber(info.Distance) then throwNote = throwNote .. "  |  " .. math.floor(info.Distance) .. " studs" end
say(throwNote)
finishThrow(info)
end
local function throwStep()
if not State.Throw or giantBusy or throwing then return end
throwing = true
local ok, message = pcall(throwOnce)
throwing, ownThrow = false, false
if not State.Throw then leaveLine() end
if not ok then error(message, 0) end
end
Act.Throw = function(on)
if not on and not throwing then task.spawn(leaveLine) end
end
local RANK = { common = 1, rare = 2, epic = 3, legendary = 4, mythic = 5, secret = 6, divine = 7, cosmic = 8 }
local SIZE = { huge = 1, colossal = 2, titan = 3 }
local function petRank(id)
if type(id) ~= "string" or not (Game.PetConfig and Game.PetConfig.Get) then return nil end
local ok, pet = pcall(Game.PetConfig.Get, id)
if ok and type(pet) == "table" then return RANK[lower(pet.Tier or pet.Rarity)] end
return nil
end
local function score(option)
if type(option) == "string" then return petRank(option) or RANK[lower(option)] end
if type(option) ~= "table" then return nil end
local rank, size, extra = nil, 0, 0
for k, v in pairs(option) do
local key = lower(k)
if type(v) == "string" then
local r = RANK[lower(v)] or petRank(v)
if r and (not rank or r > rank) then rank = r end
size = math.max(size, SIZE[lower(v)] or 0)
elseif type(v) == "number" and (key == "luck" or key == "value" or key == "mult" or key == "income" or key == "money") then
extra = math.max(extra, v)
end
end
if not rank and size == 0 and extra == 0 then return nil end
return (rank or 0) * 1e9 + size * 1e7 + math.min(extra, 1e6)
end
local function isId(value)
return type(value) == "string" and value:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-") ~= nil
end
local ID_KEYS = { "id", "Id", "ID", "Token", "token", "EncounterId", "encounterId", "Encounter", "Key" }
local function findChoice(value, depth, outerId)
if type(value) ~= "table" or depth > 5 then return nil end
local id = outerId
for _, key in ipairs(ID_KEYS) do
if isId(value[key]) then id = value[key] end
end
if id and #value >= 2 then
local best, bestScore = nil, nil
for i, option in ipairs(value) do
local s = score(option)
if s and (not bestScore or s > bestScore) then best, bestScore = i, s end
end
if best then return id, best end
end
for _, v in pairs(value) do
local foundId, index = findChoice(v, depth + 1, id)
if foundId then return foundId, index end
end
return nil
end
local pickedIds = {}
local function onEggData(source, ...)
local args = table.pack(...)
local outer = nil
for i = 1, args.n do
if isId(args[i]) then outer = args[i] end
end
for i = 1, args.n do
local id, index = findChoice(args[i], 0, outer)
if id then
shapes.encounter = source .. " " .. show(args[i], 0):sub(1, 700)
if State.Best and not pickedIds[id] then
pickedIds[id] = true
task.delay(0.6, function()
local ok, a = send("EggEncounterPick", id, index)
if ok then
count.picks = count.picks + 1
say("Picked egg " .. index .. " (" .. show(a, 2):sub(1, 40) .. ")")
end
end)
end
return
end
end
end
local pills, seenSkip = {}, {}
local function watchPill(o)
if o.Name == "Pill" and #pills < 40 then pills[#pills + 1] = o end
end
local function visible(o)
local node, depth = o, 0
while node and depth < 15 do
if isA(node, "GuiObject") and node.Visible == false then return false end
if isA(node, "ScreenGui") then return node.Enabled ~= false end
node = node.Parent
depth = depth + 1
end
return false
end
local function press(button_)
local done = false
for _, name in ipairs({ "Activated", "MouseButton1Click" }) do
if not done then
pcall(function()
if firesignal then
firesignal(button_[name])
done = true
elseif getconnections then
for _, c in ipairs(getconnections(button_[name])) do
c:Fire()
done = true
end
end
end)
end
end
return done
end
local function skipStep()
if not State.Skip then return end
for i = #pills, 1, -1 do
local pill = pills[i]
local button_ = pill.Parent
if not button_ then
table.remove(pills, i)
else
local label = pill:FindFirstChild("Label")
local isSkip = label and tostring(label.Text):upper():find("SKIP") ~= nil
if isSkip and visible(button_) then
if not seenSkip[button_] then
seenSkip[button_] = now()
elseif now() - seenSkip[button_] >= 0.9 then
seenSkip[button_] = now()
if press(button_) then count.skips = count.skips + 1 end
end
else
seenSkip[button_] = nil
end
end
end
end
local function equipStep()
if not State.Equip then return end
if send("PetInventory", "EquipBest", nil, false) then say("Equipped best animals") end
end
local function spearStep()
if not State.Spear then return end
local ok, a = send("SpearShop", "BuyBest")
if ok and success(a) then
count.spears = count.spears + 1
say("Bought a better spear")
end
end
local PLOT_COSTS = { 0, 170000000, 180000000000, 6.4e16, 5.4e22, 1.5e29 }
local plotNote = "?"
local function plotStep()
if not State.Plot then return end
local level = math.floor(tonumber(attr(LP, "PlotLevel")) or 1)
local defs = Game.PlotConfig and Game.PlotConfig.Upgrades
local top = defs and #defs or 6
if level >= top then
plotNote = "max"
return
end
local cost = (defs and defs[level + 1] and tonumber(defs[level + 1].Cost)) or PLOT_COSTS[level + 1]
local money = tonumber(attr(LP, "Money"))
if money and cost and money < cost then
plotNote = "saving for level " .. (level + 1)
return
end
if send("PlotUpgrade", "buy", level, "notice") then
plotNote = "asked level " .. (level + 1)
count.plot = count.plot + 1
say("Plot upgrade requested")
end
end
local function gymStep()
if not State.Gym then return end
local ok, a = send("MachineUpgrade", "Buy")
if ok and success(a) then
count.gym = count.gym + 1
say("Gym upgraded")
end
end
local function indexStep()
if not State.Index then return end
if send("IndexClaim", "*") then say("Index rewards checked") end
end
local function dayNumber(state)
local today = math.floor(serverTime() / 86400)
local found = nil
local function walk(value, depth)
if type(value) == "number" then
if math.abs(value - today) <= 2 and value == math.floor(value) then found = value end
elseif type(value) == "table" and depth < 3 then
for _, v in pairs(value) do walk(v, depth + 1) end
end
end
walk(state, 0)
return found or today
end
local function rewardStep()
if not State.Reward then return end
local ok, state = send("TimeRewards", "State")
if not ok then return end
shapes.time = show(state, 0):sub(1, 600)
local day = dayNumber(state)
for i = 1, 12 do
if not State.Reward or not alive() then return end
local sent, a = send("TimeRewards", "Claim", i, day)
if not sent then return end
if success(a) then
count.rewards = count.rewards + 1
say("Time reward " .. i .. " claimed")
end
task.wait(0.3)
end
end
local claimed = {}
local function onBubble(...)
local args = table.pack(...)
local id, paid, over = nil, false, false
local function walk(value, depth)
if type(value) == "string" then
local v = lower(value)
if isId(value) then
id = id or value
elseif v:find("rainbow") or v:find("paid") then
paid = true
elseif v == "claimed" or v == "expire" or v == "expired" or v == "gone" or v == "result" or v == "ok" or v == "fail" then
over = true
end
elseif type(value) == "table" and depth < 3 then
for _, v in pairs(value) do walk(v, depth + 1) end
end
end
local parts = {}
for i = 1, args.n do
walk(args[i], 0)
parts[#parts + 1] = show(args[i], 0)
end
shapes.bubble = table.concat(parts, ", "):sub(1, 300)
if not State.Bubble or not id or paid or over or claimed[id] then return end
claimed[id] = true
task.delay(0.3, function()
if State.Bubble and send("TrainingBubble", "claim", id) then
count.bubbles = count.bubbles + 1
say("Train bubble taken")
end
end)
end
local function giantEgg()
local raw = RS:GetAttribute("GiantEgg")
if type(raw) ~= "string" or raw == "" then return nil end
local ok, value = pcall(function() return Http:JSONDecode(raw) end)
if ok and type(value) == "table" then return value end
return nil
end
local function nextGiant()
local period = (Game.GiantEggConfig and tonumber(Game.GiantEggConfig.Period)) or 1200
local left = math.floor(period - serverTime() % period)
return string.format("%d:%02d", math.floor(left / 60), left % 60)
end
local function joinSpot(at)
local cf = nil
pcall(function()
local position = at.Position or at
local centre = (Game.GiantEggConfig and Game.GiantEggConfig.Center) or Vector3.new(0, 5.9, -38)
local flat = Vector3.new(centre.X, position.Y + 3, centre.Z)
cf = CFrame.lookAt(position + Vector3.new(0, 3, 0), flat)
end)
return cf
end
local function fighting(id)
local egg = giantEgg()
return egg and egg.phase == "fight" and egg.id == id
end
local function swing(kind)
if send("GiantEggAct", "hit", kind) then count.hits = count.hits + 1 end
end
local finished, refused, refusedId = nil, 0, nil
local function giantStep()
if not State.Giant then return end
local egg = giantEgg()
if not egg then
giantNote = "Giant egg: next in about " .. nextGiant()
return
end
if egg.phase ~= "fight" or egg.id == finished then
giantNote = "Giant egg: " .. tostring(egg.phase or "?")
return
end
if attr(LP, "IsThrowing") == true or throwing then
giantNote = "Giant egg is up, finishing the throw first"
giantBusy = true
return
end
giantBusy = true
stopTraining()
if attr(LP, "ThrowMode") == "aiming" then
cancelAim()
task.wait(0.3)
end
leaveLine()
local ok, reply = send("GiantEggJoin")
shapes.join = show(reply, 0):sub(1, 300)
if not ok or type(reply) ~= "table" or not success(reply) then
giantNote = "Giant egg: " .. tostring(type(reply) == "table" and reply.why or "join refused")
if refusedId ~= egg.id then refusedId, refused = egg.id, 0 end
refused = refused + 1
if refused >= 3 then finished = egg.id end
task.wait(3)
return
end
count.joins = count.joins + 1
say("Joined the giant egg")
local spot = reply.at and joinSpot(reply.at)
if spot then place(spot) end
task.wait(0.6)
local n = 0
while State.Giant and alive() and fighting(egg.id) do
swing((n % 4 == 3) and "a" or "s")
n = n + 1
if n % 12 == 0 then
task.wait(0.35)
swing("rush")
for _ = 1, 6 do
task.wait(0.2)
swing("r")
end
task.wait(0.3)
swing("f")
end
giantNote = "Giant egg: hitting, " .. count.hits .. " hits"
local _, hrp = me()
if hrp and spot then
local ok2, far = pcall(function() return (hrp.Position - spot.Position).Magnitude > 30 end)
if ok2 and far then place(spot) end
end
task.wait(0.34)
end
if not State.Giant then send("GiantEggAct", "leave") end
finished = egg.id
giantNote = "Giant egg: done (" .. n .. " swings)"
task.wait(2)
end
local function giantLoopStep()
local ok, message = pcall(giantStep)
local egg = giantEgg()
if not (State.Giant and egg and egg.phase == "fight" and egg.id ~= finished) then giantBusy = false end
if not ok then
giantBusy = false
error(message, 0)
end
end
Act.Giant = function(on)
if not on then giantBusy = false end
end
local function nudge()
pcall(function()
local user = game:GetService("VirtualUser")
user:CaptureController()
user:ClickButton2(Vector2.new(0, 0))
end)
end
local recording, queue = false, {}
local hooked = false
local function ensureHook()
if hooked then return true end
if not (hookmetamethod and getnamecallmethod) then return false end
local ok = pcall(function()
local old
local wrap = newcclosure or function(f) return f end
old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
if recording and #queue < 60 then
local method = getnamecallmethod()
if (method == "FireServer" or method == "InvokeServer") and not (checkcaller and checkcaller()) then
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
local parts = {}
for i = 1, math.min(args.n, 5) do parts[#parts + 1] = show(args[i], 0):sub(1, 80) end
local line = tostring(target.Name) .. ":" .. method .. "(" .. table.concat(parts, ", ") .. ")"
if recorded[#recorded] ~= line then
recorded[#recorded + 1] = line
if #recorded > 30 then table.remove(recorded, 1) end
if recording then toast("Recorded", tostring(target.Name)) end
end
end
end
Act.Record = function()
if not ensureHook() then
toast("Record", "this executor cannot hook")
return false
end
recording = not recording
if recording then toast("Record", "now do it by hand") end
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
Act.Report = function()
local lines = { "[iWiseeHUB SPEAR AND HATCH] executor " .. executor .. " | place " .. tostring(game.PlaceId) }
local function add(line) lines[#lines + 1] = line end
local loaded = {}
for name in pairs(Game) do loaded[#loaded + 1] = name end
table.sort(loaded)
add("MODULES: " .. table.concat(loaded, " "))
local on = {}
for key, value in pairs(State) do
if value == true then on[#on + 1] = key end
end
table.sort(on)
add("ON: " .. table.concat(on, " "))
add("COUNTS: " .. listing(count))
add("THROW: " .. throwNote)
add("GIANT: " .. giantNote .. " | attr " .. tostring(RS:GetAttribute("GiantEgg")):sub(1, 200))
add("PLOT: " .. plotNote .. " | zone " .. tostring(throwZone() ~= nil) .. " | cancel " .. tostring(cancelNode ~= nil))
for name, value in pairs(shapes) do add("DATA " .. name .. ": " .. value) end
for name, value in pairs(res) do add(" " .. name .. " = " .. tostring(value)) end
add("RECORDED: " .. table.concat(recorded, " ; "))
add("PLAYER: " .. listing(attributes(LP)):sub(1, 2200))
local names = {}
local folder = RS:FindFirstChild("Remotes")
for _, r in ipairs(folder and folder:GetChildren() or {}) do names[#names + 1] = r.Name end
table.sort(names)
add("REMOTES: " .. table.concat(names, " "):sub(1, 2500))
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
end
end
was = on
task.wait(0.3)
end
end)
end
local listening = {}
local function listen(r)
if listening[r] or not isA(r, "RemoteEvent") then return end
local name = lower(r.Name)
local handler = nil
if r.Name == "ThrowStarted" then
handler = function(info)
if type(info) ~= "table" or info.UserId ~= LP.UserId then return end
shapes.throw = show(info, 0):sub(1, 900)
onEggData(r.Name, info)
if ownThrow then
started = info
elseif State.Skip and not throwing then
task.delay(landingTime(info) + 0.4, skipScene)
end
end
elseif r.Name == "ThrowRejected" then
handler = function(reason)
if ownThrow then rejected = tostring(reason) end
end
elseif r.Name == "TrainingBubble" then
handler = onBubble
elseif (name:find("egg") or name:find("encounter") or name:find("hatch")) and not name:find("giant") then
handler = function(...) onEggData(r.Name, ...) end
end
if handler then
listening[r] = true
connect(r.OnClientEvent, handler)
end
end
local ready = false
local function start()
if ready or not alive() then return end
ready = true
local folder = RS:FindFirstChild("Remotes") or RS:WaitForChild("Remotes", 10)
if folder then
for _, r in ipairs(folder:GetChildren()) do pcall(listen, r) end
pcall(function() connect(folder.ChildAdded, function(r) pcall(listen, r) end) end)
end
local gui = LP:FindFirstChild("PlayerGui")
if gui then
for _, o in ipairs(gui:GetDescendants()) do watchPill(o) end
connect(gui.DescendantAdded, watchPill)
end
loop("Throw", 0.8, throwStep)
loop("Skip", 0.3, skipStep)
loop("Equip", 20, equipStep)
loop("Spear", 8, spearStep)
loop("Plot", 6, plotStep)
loop("Gym", 8, gymStep)
loop("Index", 40, indexStep)
loop("Reward", 45, rewardStep)
loop("Giant", 1, giantLoopStep)
end
task.spawn(function()
while alive() do
local ok, message = pcall(function()
drain()
local line = why
if not ready then
line = "Connecting to the game..."
elseif not R("ThrowRequest") then
line = "This is not Spear and Hatch"
end
status.Text = (now() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and WHITE or SOFT
counter.Text = "THROWS  " .. count.throws
if State.Throw and not giantBusy then hold(true) end
throwText.Text = throwNote
local pets, cap = backpack()
eventText.Text = giantNote
.. "\nJoined " .. count.joins .. "  |  hits " .. count.hits
.. "\nTrain bubbles " .. count.bubbles
.. "\nBubbles only appear while you are training. Turn Auto Perfect Throw off to train."
info.Text = "Player: " .. LP.Name .. "  |  " .. executor
.. "\nBackpack " .. pets .. "/" .. cap .. "  |  plot " .. tostring(attr(LP, "PlotLevel") or "?")
.. "\nThrows " .. count.throws .. "  |  egg picks " .. count.picks .. "  |  skips " .. count.skips
.. "\nSpears " .. count.spears .. "  |  gym " .. count.gym .. "  |  rewards " .. count.rewards
.. "\nGiant joins " .. count.joins .. "  |  bubbles " .. count.bubbles
.. (logs[#logs] and ("\nNote: " .. tostring(logs[#logs]):sub(1, 90)) or "")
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
recording, giantBusy = false, false
if not throwing then task.spawn(leaveLine) end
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
