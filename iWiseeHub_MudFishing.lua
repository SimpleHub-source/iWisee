-- iWiseeHUB | Mud Fishing. Copy everything, last line: -- END iWiseeHUB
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
Fish = false, Bubbles = true, GoZone = true, Walk = true, Equip = false, Sell = false, SellEvery = 60,
Collect = false, CollectEvery = 15, Upgrade = false, Aquarium = true,
Drink = false, Basket = false, Zone = false, Daily = false, Index = false, AntiAFK = true,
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
text(header, 52, 28, 220, 12, "M U D   F I S H I N G", 9, SOFT)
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
for i, name in ipairs({ "FARM", "SHOP", "COLLECT", "INFO" }) do
local b = button(tabBar, 3 + (i - 1) * 98, 3, 96, 22, name, 10, 7)
tabs[name] = b
local page = frame(window, 12, 92, INNER, 180)
page.BackgroundTransparency = 1
pages[name] = page
connect(b.MouseButton1Click, function() selectTab(name) end)
end
local function toggle(page, row, title, hint, key)
local card = button(pages[page], 0, (row - 1) * 45, INNER, 40, "", 1, 9)
stroke(card, 0.9)
text(card, 12, 6, 300, 15, title, 12)
local sub = text(card, 12, 22, 300, 12, hint, 9, SOFT)
set(sub, "Font", Enum.Font.Gotham)
local track = frame(card, INNER - 52, 11, 38, 18, OFF, 9)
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
connect(card.MouseButton1Click, function()
State[key] = not State[key]
paint()
if Act[key] then Act[key](State[key]) end
end)
end
toggle("FARM", 1, "Auto Fishing", "Casts by itself and follows bubbles", "Fish")
toggle("FARM", 2, "Auto Equip Best Fish", "Puts your best fish on the plot", "Equip")
toggle("FARM", 3, "Auto Sell All", "Sells your backpack on a timer", "Sell")
toggle("SHOP", 1, "Auto Buy Drink", "Buys a luckier drink when you can", "Drink")
toggle("SHOP", 2, "Auto Buy Basket", "Buys a bigger basket when you can", "Basket")
toggle("SHOP", 3, "Auto Buy Zone", "Unlocks the next zone and teleports there", "Zone")
toggle("SHOP", 4, "Auto Upgrade Plot", "Buys the upgrade on your board", "Upgrade")
toggle("COLLECT", 1, "Auto Collect Cash", "Picks up the money on your pads", "Collect")
toggle("COLLECT", 2, "Auto Claim Daily Reward", "Claims the daily gift", "Daily")
toggle("COLLECT", 3, "Auto Claim Index", "Claims every index reward", "Index")
local sellCard = frame(pages.FARM, 0, 135, INNER, 44, CARD, 9)
stroke(sellCard, 0.9)
local sellText = text(sellCard, 12, 4, 220, 16, "", 11)
local sellNow = button(sellCard, INNER - 90, 3, 80, 17, "SELL NOW", 9, 6)
stroke(sellNow, 0.7)
local minus = button(sellCard, 10, 22, 30, 18, "-", 15, 6)
local plus = button(sellCard, INNER - 40, 22, 30, 18, "+", 15, 6)
stroke(minus, 0.7)
stroke(plus, 0.7)
local barWidth = INNER - 96
local bar = button(sellCard, 48, 22, barWidth, 18, "", 1, 6)
bar.BackgroundTransparency = 1
local rail = frame(bar, 0, 7, barWidth, 4, OFF, 2)
local fill = frame(rail, 0, 0, 0, 4, WHITE, 2)
local knob = frame(rail, 0, -4, 12, 12, WHITE, 6)
local function timeText(seconds)
if seconds <= 0 then return "0s (each catch)" end
if seconds < 60 then return seconds .. "s" end
return string.format("%dm %02ds", math.floor(seconds / 60), seconds % 60)
end
local function setSell(value)
value = math.floor(value / 10 + 0.5) * 10
State.SellEvery = math.max(0, math.min(120, value))
local part = State.SellEvery / 120
sellText.Text = "Sell every: " .. timeText(State.SellEvery)
fill.Size = UDim2.new(part, 0, 0, 4)
knob.Position = UDim2.new(part, -6, 0, -4)
end
setSell(State.SellEvery)
connect(minus.MouseButton1Click, function() setSell(State.SellEvery - 10) end)
connect(plus.MouseButton1Click, function() setSell(State.SellEvery + 10) end)
connect(sellNow.MouseButton1Click, function() if Act.SellNow then Act.SellNow() end end)
local sliding = nil
local function follow(x)
local width = bar.AbsoluteSize.X
if width > 0 then setSell((x - bar.AbsolutePosition.X) / width * 120) end
end
connect(bar.InputBegan, function(i)
if isPress(i) then
sliding = i
follow(i.Position.X)
end
end)
connect(UIS.InputChanged, function(i)
if sliding and (i == sliding or (sliding.UserInputType == Enum.UserInputType.MouseButton1
and i.UserInputType == Enum.UserInputType.MouseMovement)) then
follow(i.Position.X)
end
end)
connect(UIS.InputEnded, function(i)
if sliding and (i == sliding or i.UserInputType == Enum.UserInputType.MouseButton1) then sliding = nil end
end)
local infoCard = frame(pages.INFO, 0, 0, INNER, 134, CARD, 9)
stroke(infoCard, 0.9)
local info = text(infoCard, 12, 8, INNER - 24, 118, "Loading...", 11)
set(info, "Font", Enum.Font.Gotham)
set(info, "TextYAlignment", Enum.TextYAlignment.Top)
set(info, "TextWrapped", true)
local copyButton = button(pages.INFO, 0, 142, INNER, 32, "COPY REPORT", 11, 9)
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
local game_ = text(card, 0, 96, 290, 12, "M U D   F I S H I N G", 9, SOFT)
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
local CollectionService = game:GetService("CollectionService")
local G = {}
function G.lower(s) return string.lower(tostring(s or "")) end
function G.call(fn, ...)
local result = nil
local args = table.pack(...)
task.spawn(function()
local ok, value = pcall(fn, table.unpack(args, 1, args.n))
if ok then result = value end
end)
return result
end
function G.require(node)
if not node then return nil end
local done, result = false, nil
task.spawn(function()
local ok, value = pcall(require, node)
if ok and type(value) == "table" then result = value end
done = true
end)
local limit = os.clock() + 3
while not done and os.clock() < limit do task.wait(0.05) end
return result
end
function G.path(root, ...)
local node = root
for _, name in ipairs({ ... }) do
node = node and node:FindFirstChild(name)
end
return node
end
function G.now()
local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
return ok and t or os.time()
end
function G.root()
local char = LP.Character
return char and char:FindFirstChild("HumanoidRootPart")
end
function G.humanoid()
local char = LP.Character
return char and char:FindFirstChildOfClass("Humanoid")
end
local UNITS = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
function G.short(n)
if type(n) ~= "number" then return "?" end
local i = 1
while math.abs(n) >= 1000 and i < #UNITS do n, i = n / 1000, i + 1 end
if i == 1 then return tostring(math.floor(n)) end
return string.format("%.2f%s", n, UNITS[i])
end
function G.parse(text)
if type(text) == "number" then return text end
if type(text) ~= "string" then return nil end
local number, unit = string.match((string.gsub(text, "[%$,%s]", "")), "^([%d%.]+)(%a*)$")
number = tonumber(number)
if not number then return nil end
if unit == "" then return number end
for i, name in ipairs(UNITS) do
if G.lower(name) == G.lower(unit) then return number * 1000 ^ (i - 1) end
end
return nil
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function flatDistance(a, b) return flat(a - b).Magnitude end
local function positionOf(object)
if not object then return nil end
local ok, value = pcall(function()
if object:IsA("BasePart") then return object.Position end
if object:IsA("Attachment") then return object.WorldPosition end
return object:GetPivot().Position
end)
return ok and value or nil
end
local Net = {}
function Net.get(kind, name)
return G.path(RS, "Remote", kind, name)
end
function Net.invoke(name, ...)
local remote = Net.get("Functions", name)
if not remote then return false end
local args = table.pack(...)
local done, result = false, nil
task.spawn(function()
result = table.pack(pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end))
done = true
end)
local limit = os.clock() + 8
while not done and os.clock() < limit do task.wait(0.05) end
if not done or not result[1] then return false end
return true, result[2], result[3]
end
function Net.fire(name, ...)
local remote = Net.get("Events", name)
if not remote then return false end
local args = table.pack(...)
return (pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end))
end
local Data = { value = nil, source = "none" }
function Data.connect()
local client = G.require(G.path(RS, "Modules", "Packages", "ReplicaClient"))
if not (client and client.OnNew) then return end
task.spawn(function()
pcall(function()
client.OnNew("PlayerData", function(replica)
if replica.Tags.UserId == LP.UserId then
Data.value, Data.source = replica.Data, "game data"
end
end)
if client.RequestData then client.RequestData() end
end)
end)
end
function Data.scan()
if Data.value or type(getgc) ~= "function" then return end
pcall(function()
for index, item in ipairs(getgc(true)) do
if type(item) == "table" and type(rawget(item, "Cash")) == "number"
and (type(rawget(item, "UnlockedZones")) == "table" or type(rawget(item, "FishIndex")) == "table") then
Data.value, Data.source = item, "memory"
return
end
if index % 25000 == 0 then task.wait() end
end
end)
end
function Data.cash()
local data = Data.value
if data and type(data.Cash) == "number" then return data.Cash end
local stats = LP:FindFirstChild("leaderstats")
for _, name in ipairs({ "Cash", "Money", "Coins" }) do
local item = stats and stats:FindFirstChild(name)
local value = item and G.parse(item.Value)
if value then return value end
end
local value = LP:GetAttribute("Cash")
return type(value) == "number" and value or nil
end
function Data.owned(names)
local out = {}
if not Data.value then return out, false end
local wanted = {}
for _, name in ipairs(names) do wanted[name] = true end
local found = false
for _, value in pairs(Data.value) do
if type(value) == "table" then
for key, item in pairs(value) do
if wanted[key] and item then out[key], found = true, true end
if type(key) == "number" and wanted[item] then out[item], found = true, true end
end
end
end
return out, found
end
function G.zonesFolder()
return G.path(workspace, "MapStructure", "Zones") or G.path(workspace, "MapStructure", "Areas")
end
function G.price(zone)
local value = zone and zone:GetAttribute("UnlockPrice")
return (type(value) == "number" and value > 0) and value or 0
end
function G.zones()
local folder = G.zonesFolder()
local out = {}
for _, zone in ipairs(folder and folder:GetChildren() or {}) do
if zone:IsA("Folder") or zone:IsA("Model") then out[#out + 1] = zone end
end
table.sort(out, function(a, b)
local pa, pb = G.price(a), G.price(b)
if pa == pb then return a.Name < b.Name end
return pa < pb
end)
return out
end
function G.gate(zone)
for _, part in ipairs(CollectionService:GetTagged("ZoneGate")) do
if part:GetAttribute("GateZone") == zone.Name then return part end
end
return nil
end
local bought = {} -- zones the server confirmed while this hub is running
function G.markOwned(zone) bought[zone.Name] = true end
function G.owns(zone)
if G.price(zone) <= 0 or bought[zone.Name] then return true end
local unlocked = Data.value and Data.value.UnlockedZones
if type(unlocked) == "table" then return unlocked[zone.Name] == true end
if Data.value then return false end
local gate = G.gate(zone)
if gate and gate.Transparency >= 0.99 then return true end
return false
end
function G.bestZone()
local best = nil
for _, zone in ipairs(G.zones()) do
if G.owns(zone) and zone:FindFirstChild("Zone") then best = zone end
end
return best
end
function G.zoneOf(part)
local folder = G.zonesFolder()
while folder and part and part ~= workspace do
local parent = part.Parent
if part.Name == "Zone" and parent and parent.Parent == folder then return parent end
part = parent
end
return nil
end
local function rayDown(from, length)
local ok, result = pcall(function()
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { LP.Character }
params.RespectCanCollide = true
return workspace:Raycast(from, Vector3.new(0, -length, 0), params)
end)
return ok and result or nil
end
function G.mudAt(position, above, depth)
local hit = rayDown(position + Vector3.new(0, above or 0, 0), depth or 12)
if not hit then return nil end
local zone = G.zoneOf(hit.Instance)
if not zone then return nil end
return zone, hit.Position
end
function G.mudParts(zone)
local out = {}
for _, child in ipairs(zone:GetChildren()) do
if child.Name == "Zone" then
if child:IsA("BasePart") then out[#out + 1] = child end
for _, d in ipairs(child:GetDescendants()) do
if d:IsA("BasePart") then out[#out + 1] = d end
end
end
end
return out
end
function G.myPlot()
local plots = G.path(workspace, "MapStructure", "Plots")
for _, plot in ipairs(plots and plots:GetChildren() or {}) do
if plot:GetAttribute("Owner") == LP.UserId then return plot end
end
return nil
end
function G.pads()
local plot = G.myPlot()
local out = {}
for _, d in ipairs(plot and plot:GetDescendants() or {}) do
if typeof(d:GetAttribute("CollectPosition")) == "Vector3" then out[#out + 1] = d end
end
return out
end
function G.board()
for _, board in ipairs(CollectionService:GetTagged("PlotUpgradeBoard")) do
local plot = board.Parent and board.Parent.Parent
if plot and plot:GetAttribute("Owner") == LP.UserId then return board end
end
return nil
end
function G.tools()
local out = {}
for _, container in ipairs({ LP.Character, LP:FindFirstChildOfClass("Backpack") }) do
if container then
for _, child in ipairs(container:GetChildren()) do
if child:IsA("Tool") then out[#out + 1] = child end
end
end
end
return out
end
local DRINKS = {
{ "Sparkling Water", 1, 500 }, { "Classic Cola", 1.5, 150 }, { "Orange Fizz", 2, 40000 },
{ "Lemon Lime", 3, 120000 }, { "Grape Burst", 4, 400000 }, { "Hot Chocolate", 5, 1.5e6 },
{ "Cherry Soda", 7, 6e6 }, { "Tropical Sunset", 10, 2.5e7 }, { "Toxic Sludge", 15, 7.5e7 },
{ "Frost Bite", 20, 5e8 }, { "Galaxy Nova", 30, 1.5e9 }, { "Magma Blast", 40, 6e9 },
{ "Royal Gold", 60, 2.5e10 }, { "Hydra Inferno", 100, 1.5e11 }, { "Olympus Nectar", 150, 1e12 },
}
local Shop = { drinks = {}, baskets = {} }
for _, d in ipairs(DRINKS) do
Shop.drinks[#Shop.drinks + 1] = { name = d[1], luck = d[2], price = d[3] }
end
function Shop.load()
local drinks = G.require(G.path(RS, "Modules", "SharedData", "DrinksData"))
if drinks and type(drinks.List) == "table" then
local out = {}
for _, item in ipairs(drinks.List) do
if type(item.Name) == "string" then
out[#out + 1] = { name = item.Name, luck = item.Luck or 1, price = item.Price or 0 }
end
end
if #out > 0 then Shop.drinks = out end
end
local models = G.path(RS, "Assets", "Models", "Baskets")
local names = {}
for _, child in ipairs(models and models:GetChildren() or {}) do names[child.Name] = true end
local found, seen = {}, {}
local function walk(node, depth)
if type(node) ~= "table" or depth > 4 then return end
local name, price = rawget(node, "Name"), rawget(node, "Price") or rawget(node, "Cost")
if type(name) == "string" and type(price) == "number" and (names[name] or name:find("Basket")) then
if not seen[name] then
seen[name] = true
found[#found + 1] = { name = name, price = price }
end
return
end
for key, value in pairs(node) do
if type(value) == "table" then
if type(key) == "string" and names[key] and type(value.Price) == "number" and not seen[key] then
seen[key] = true
found[#found + 1] = { name = key, price = value.Price }
else
walk(value, depth + 1)
end
end
end
end
local shared = G.path(RS, "Modules", "SharedData")
for _, module in ipairs(shared and shared:GetChildren() or {}) do
local n = G.lower(module.Name)
if n:find("basket") or n:find("backpack") or n:find("shop") then
pcall(walk, G.require(module), 0)
end
end
for name in pairs(names) do
if not seen[name] then found[#found + 1] = { name = name } end
end
if #found == 0 then found[1] = { name = "Reinforced Wicker Basket" } end
table.sort(found, function(a, b)
local pa, pb = a.price or math.huge, b.price or math.huge
if pa == pb then return a.name < b.name end
return pa < pb
end)
Shop.baskets = found
end
local S = {
status = "off", casts = 0, caught = 0, empty = 0, sold = 0, collected = 0, upgrades = 0,
drinks = 0, baskets = 0, zones = 0, daily = 0, index = 0, ready = false, log = {},
sellNote = "-", plotNote = "-", shopNote = "-", zoneNote = "-",
}
local Move = { owner = nil, waiting = 0 }
local F = {
phase = nil, since = 0, denied = nil, spot = nil, anchor = nil, misses = 0, used = {},
bubbles = nil, bubblesUntil = 0, dirty = false, fullAt = -100, busySince = nil,
touchFailed = false, lastSell = os.clock(), backpack = nil,
}
pcall(function() CollectionService:AddTag(Gui, "KeepVisible") end) -- the game hides other menus while fishing
pcall(function()
connect(Gui:GetPropertyChangedSignal("Enabled"), function()
if not Gui.Enabled then
task.defer(function()
if alive() then Gui.Enabled = true end
end)
end
end)
end)
local function addLog(text)
S.log[#S.log + 1] = text
if #S.log > 40 then table.remove(S.log, 1) end
end
local function busyScene()
local char = LP.Character
if not char then return false end
local busy = char:GetAttribute("MudFishing") ~= nil
if not busy then
local ok, tagged = pcall(function() return CollectionService:HasTag(char, "MudFishingActive") end)
busy = ok and tagged == true
end
if not busy then
local root = G.root()
busy = root ~= nil and root.Anchored == true
end
if not busy then
F.busySince = nil
return false
end
F.busySince = F.busySince or os.clock()
return os.clock() - F.busySince < 40 -- never stay stuck on a leftover flag
end
local function lockMove(name)
Move.waiting = Move.waiting + 1
local limit = os.clock() + 30
while alive() and (Move.owner or F.phase == "fishing" or busyScene()) and os.clock() < limit do
task.wait(0.2)
end
Move.waiting = Move.waiting - 1
if not alive() or Move.owner or F.phase == "fishing" then return false end
Move.owner = name
return true
end
local function setRoot(position, look)
local root = G.root()
if not root then return false end
root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
if look and flatDistance(position, look) > 0.5 then
root.CFrame = CFrame.new(position, Vector3.new(look.X, position.Y, look.Z))
else
root.CFrame = CFrame.new(position)
end
return true
end
local function standAt(ground)
local hum, root = G.humanoid(), G.root()
local height = 3
if hum and root then height = hum.HipHeight + root.Size.Y / 2 + 0.1 end
return ground + Vector3.new(0, height, 0)
end
local function markUsed(position)
if position then F.used[#F.used + 1] = { pos = position, at = os.clock() } end
end
local function spotUsed(position)
for i = #F.used, 1, -1 do
local used = F.used[i]
if os.clock() - used.at > 30 then
table.remove(F.used, i)
elseif flatDistance(used.pos, position) < 6 then
return true
end
end
return false
end
local function allowed(zone)
return Data.value == nil or G.owns(zone)
end
local function findSpot(zone, around)
if around then
for i = 1, 40 do
local angle = math.random() * math.pi * 2
local radius = 6 + math.random() * (6 + i * 0.7)
local at = around + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
local found, ground = G.mudAt(at, 6, 30)
if found == zone and not spotUsed(ground) then return ground end
end
end
local parts = G.mudParts(zone)
if #parts == 0 then return nil end
for _ = 1, 40 do
local part = parts[math.random(#parts)]
local size = part.Size
local at = part.Position + Vector3.new((math.random() - 0.5) * size.X * 0.8, size.Y / 2,
(math.random() - 0.5) * size.Z * 0.8)
local found, ground = G.mudAt(at, 6, 40)
if found == zone and not spotUsed(ground) then return ground end
end
return nil
end
local function teleportPoint(zone)
local point = zone:FindFirstChild("TeleportPoint", true)
if point then return positionOf(point) end
local parts = G.mudParts(zone)
return parts[1] and parts[1].Position
end
local function pickSpot()
local root = G.root()
if not root then return nil end
if State.Bubbles and F.bubbles and F.bubblesUntil > G.now() + 1.5 then
local zone, ground = G.mudAt(F.bubbles, 6, 20)
if zone and allowed(zone) then
local delta = flat(ground - root.Position)
local direction = delta.Magnitude > 0.5 and delta.Unit or Vector3.new(0, 0, 1)
local backZone, back = G.mudAt(ground - direction * 3, 6, 20)
return backZone == zone and back or ground, ground + direction * 4, zone
end
end
local here, ground = G.mudAt(root.Position, 0, 9)
if here and allowed(here) then
if not spotUsed(ground) then return ground, nil, here end
local spot = findSpot(here, ground)
if spot then return spot, nil, here end
end
if not State.GoZone then return nil end
local zone = (F.anchor and F.anchor.zone and F.anchor.zone.Parent and F.anchor.zone) or G.bestZone()
if not zone then return nil end
local around = (F.anchor and F.anchor.zone == zone and F.anchor.pos) or teleportPoint(zone)
local spot = findSpot(zone, around)
return spot, nil, zone
end
local function goTo(ground, look)
local root, hum = G.root(), G.humanoid()
if not (root and hum) then return false end
local target = standAt(ground)
local arrived = flatDistance(root.Position, target) < 2.5 and math.abs(root.Position.Y - target.Y) < 6
if not arrived and State.Walk and flatDistance(root.Position, target) <= 45 and math.abs(root.Position.Y - target.Y) < 10 then
hum:MoveTo(target)
local limit = os.clock() + 5
while alive() and State.Fish and os.clock() < limit do
task.wait(0.1)
root = G.root()
if not root then return false end
if flatDistance(root.Position, target) < 2.5 then
arrived = true
break
end
end
hum:MoveTo(root.Position)
end
if not State.Fish then return false end
if not arrived then
setRoot(target, look)
task.wait(0.45)
elseif look then
setRoot(root.Position, look)
task.wait(0.1)
else
task.wait(0.15)
end
return true
end
local function openPanel()
local panels = LP:FindFirstChildOfClass("PlayerGui")
local name = panels and panels:GetAttribute("OpenPanel")
return type(name) == "string" and name ~= ""
end
local function doSell()
if State.Equip then
Net.invoke("FishAction", "EquipBest")
task.wait(0.3)
end
local ok, result = Net.invoke("FishAction", "SellAll")
F.lastSell, F.dirty, F.fullAt = os.clock(), false, -100
if ok and result ~= false then
S.sold = S.sold + 1
S.sellNote = "sold"
else
S.sellNote = "the server did not sell"
end
end
local function sellStep()
if not (State.Sell and S.ready) then
S.sellNote = "off"
return
end
if State.SellEvery <= 0 then
S.sellNote = "after each catch"
if F.dirty and (not State.Fish or os.clock() - F.dirtyAt > 8) then
task.wait(0.4)
doSell()
end
elseif os.clock() - F.lastSell >= State.SellEvery then
doSell()
else
S.sellNote = "next in " .. math.ceil(State.SellEvery - (os.clock() - F.lastSell)) .. "s"
end
end
local function backpackFull()
if os.clock() - F.fullAt < 8 then return true end
if F.backpack and F.backpack.IsFull then
return G.call(F.backpack.IsFull, LP) == true
end
return false
end
local function luckOf(liquid)
for _, drink in ipairs(Shop.drinks) do
if drink.name == liquid then return drink.luck end
end
return 1
end
local function bestDrink()
local best, bestLuck = nil, -1
for _, tool in ipairs(G.tools()) do
local liquid = tool:GetAttribute("MudFishingLiquid")
if type(liquid) == "string" and luckOf(liquid) > bestLuck then
best, bestLuck = tool, luckOf(liquid)
end
end
return best
end
local function onFish(kind, payload)
if not alive() then return end
if kind == "Begin" then
F.phase, F.since, F.denied, F.bubbles = "fishing", os.clock(), nil, nil
S.casts = S.casts + 1
elseif kind == "Denied" then
F.phase, F.denied = nil, tostring(payload)
elseif kind == "Caught" then
F.phase, F.dirty, F.dirtyAt = nil, true, os.clock()
S.caught = S.caught + 1
elseif kind == "Empty" then
F.phase = nil
S.empty = S.empty + 1
markUsed(F.spot)
local bubbles = type(payload) == "table" and payload.Bubbles
if type(bubbles) == "table" and typeof(bubbles.Position) == "Vector3" and type(bubbles.Until) == "number" then
F.bubbles, F.bubblesUntil = bubbles.Position, bubbles.Until
end
elseif kind == "Ended" then
F.phase = nil
elseif kind == "Bubbles" then
F.bubbles = nil
end
end
local function handleDenied(reason)
addLog("denied: " .. reason)
if reason == "Fished" or reason == "NoFish" or reason == "Occupied" or reason == "NoRoom" or reason == "NotOnMud" then
markUsed(F.spot)
elseif reason == "NoLiquid" then
local hum = G.humanoid()
if hum then hum:UnequipTools() end
elseif reason == "Full" then
F.fullAt = os.clock()
elseif reason == "Locked" then
markUsed(F.spot)
F.anchor = nil
end
S.status = "server: " .. reason
end
local function castOnce(tool)
local hum = G.humanoid()
if tool.Parent ~= LP.Character then
hum:EquipTool(tool)
task.wait(0.35)
end
local ground, look, zone = pickSpot()
if not ground then
S.status = "no mud found, stand on mud in your zone"
return 2
end
S.status = "moving to a spot"
if not goTo(ground, look) then return 0.5 end
F.spot, F.denied = ground, nil
local casts = S.casts
tool:Activate() -- the game itself starts the cast, exactly like a tap
local limit = os.clock() + 5
while alive() and os.clock() < limit and S.casts == casts and not F.denied do task.wait(0.1) end
if S.casts > casts then
F.misses = 0
F.anchor = { zone = zone, pos = ground }
S.status = "fishing in " .. zone.Name
return 0.3
end
if F.denied then
handleDenied(F.denied)
return 0.8
end
F.misses = F.misses + 1
S.status = "cast did not start, trying again"
if F.misses >= 3 then
F.misses = 0
markUsed(ground)
hum:UnequipTools()
task.wait(0.3)
if State.Sell then doSell() end
end
return 0.7
end
local function fishStep()
if F.phase == "fishing" and os.clock() - F.since > 30 then F.phase = nil end -- a missed end message
if not State.Fish then
S.status, F.anchor = "off", nil
return
end
if not S.ready then
S.status = "connecting to the game"
return 0.5
end
if F.phase == "fishing" then return end
if Move.owner or Move.waiting > 0 then return end
if busyScene() then
S.status = "finishing the cast"
return
end
local root, hum = G.root(), G.humanoid()
if not (root and hum and hum.Health > 0) then
S.status = "waiting for your character"
return 1
end
if openPanel() then
S.status = "close the open game menu"
return 1
end
if State.Sell and State.SellEvery <= 0 and F.dirty then
task.wait(0.3)
doSell()
return 0.2
end
if backpackFull() then
if State.Sell then
S.status = "backpack full, selling"
doSell()
return 1.5
end
S.status = "backpack full, turn on Auto Sell All"
return 2
end
local tool = bestDrink()
if not tool then
S.status = "no drink found, buy or hold a drink"
return 2
end
Move.owner = "fish"
local pause = castOnce(tool)
Move.owner = nil
return pause
end
local function padCash(pads)
local total = 0
for _, pad in ipairs(pads) do total = total + (tonumber(pad:GetAttribute("Cash")) or 0) end
return total
end
local function collectStep()
if not S.ready then return end
local pads = {}
for _, pad in ipairs(G.pads()) do
if (tonumber(pad:GetAttribute("Cash")) or 0) >= 1 then pads[#pads + 1] = pad end
end
if #pads == 0 then return end
local root = G.root()
if not root then return end
if type(firetouchinterest) == "function" and not F.touchFailed then
local before = padCash(pads)
local plot = G.myPlot()
for _, part in ipairs(plot and plot:GetDescendants() or {}) do
if part.Name == "CollectPart" and part:IsA("BasePart") then
pcall(function()
firetouchinterest(root, part, 0)
firetouchinterest(root, part, 1)
end)
end
end
task.wait(0.8)
if padCash(pads) < before * 0.5 then
S.collected = S.collected + 1
return
end
F.touchFailed = true -- this game wants you to really stand there
end
if not lockMove("collect") then return end
root = G.root()
if root then
local back = root.CFrame
for _, pad in ipairs(pads) do
if not (alive() and State.Collect) then break end
local at = pad:GetAttribute("CollectPosition")
if typeof(at) == "Vector3" then
setRoot(at + Vector3.new(0, 3, 0))
task.wait(0.3)
end
end
root = G.root()
if root then
root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
root.CFrame = back
end
S.collected = S.collected + 1
task.wait(0.3)
end
Move.owner = nil
end
local upgradeAfter = 0
local function upgradeStep()
if not S.ready or os.clock() < upgradeAfter then return end
local board = G.board()
if not board then
S.plotNote = "your plot is not found yet"
return
end
local offer = board:GetAttribute("Offer") or "Upgrade"
local cost = tonumber(board:GetAttribute("OfferCost")) or 0
local key = offer == "Level" and "AquariumLevel" or "Level"
local level = board:GetAttribute(key)
if cost <= 0 then
S.plotNote = "plot is maxed"
return
end
if offer == "Level" and not State.Aquarium then
S.plotNote = "next is an aquarium level (turned off)"
return
end
local cash = Data.cash()
if cash and cash < cost then
S.plotNote = "saving for " .. G.short(cost)
return
end
local function changed()
return board:GetAttribute(key) ~= level or board:GetAttribute("OfferCost") ~= cost
end
local function send()
Net.fire("PlotUpgrade", offer, level)
local limit = os.clock() + 1.5
while os.clock() < limit and not changed() do task.wait(0.1) end
end
send()
if not changed() and lockMove("upgrade") then
local root = G.root()
if root then
local back = root.CFrame
setRoot(board.Position + Vector3.new(0, 3, 0) + board.CFrame.LookVector * 5, board.Position)
task.wait(0.4)
send()
root = G.root()
if root then root.CFrame = back end
end
Move.owner = nil
end
if changed() then
S.upgrades = S.upgrades + 1
S.plotNote = "upgraded"
upgradeAfter = os.clock() + 0.6
else
S.plotNote = "the server refused, retrying later"
upgradeAfter = os.clock() + (cash and 25 or 60)
end
end
local refusedAt, got, waitUntil = {}, {}, {}
local function recently(name)
return refusedAt[name] ~= nil and os.clock() - refusedAt[name] < 90
end
local function ownedDrinks()
local names = {}
for _, drink in ipairs(Shop.drinks) do names[#names + 1] = drink.name end
local owned = Data.owned(names)
owned["Sparkling Water"] = true
for _, tool in ipairs(G.tools()) do
local liquid = tool:GetAttribute("MudFishingLiquid")
if type(liquid) == "string" then owned[liquid] = true end
end
for name in pairs(got) do owned[name] = true end
return owned
end
local function buy(kind, item)
local before = Data.cash()
local ok, result, reason = Net.invoke("BuyItem", kind, item.name)
if not ok then
refusedAt[item.name] = os.clock()
return false
end
if result == "Owned" or reason == "Owned" then
got[item.name] = true
return false
end
local success = result == true or type(result) == "table"
if not success and result ~= false and before and item.price and item.price > 0 then
task.wait(0.6)
local after = Data.cash()
success = after ~= nil and before - after >= item.price * 0.9
end
if success then
got[item.name] = true
addLog("bought " .. item.name)
toast("Bought", item.name, "buy" .. item.name, 1)
else
refusedAt[item.name] = os.clock()
if not before then waitUntil[kind] = os.clock() + 60 end
addLog("refused " .. item.name .. " (" .. tostring(result) .. " " .. tostring(reason) .. ")")
end
return success
end
local function drinkStep()
if not S.ready or os.clock() < (waitUntil.Drink or 0) then return end
local owned, best = ownedDrinks(), 0
for _, drink in ipairs(Shop.drinks) do
if owned[drink.name] and drink.luck > best then best = drink.luck end
end
local cash, pick = Data.cash(), nil
for _, drink in ipairs(Shop.drinks) do
if not owned[drink.name] and drink.luck > best and not recently(drink.name) then
if cash then
if drink.price <= cash and (not pick or drink.luck > pick.luck) then pick = drink end
elseif not pick or drink.luck < pick.luck then
pick = drink
end
end
end
if not pick then
S.shopNote = "no better drink to buy right now"
return
end
S.shopNote = "buying " .. pick.name
if buy("Drink", pick) then S.drinks = S.drinks + 1 end
end
local function basketStep()
if not S.ready or #Shop.baskets == 0 or os.clock() < (waitUntil.Basket or 0) then return end
local names = {}
for _, basket in ipairs(Shop.baskets) do names[#names + 1] = basket.name end
local owned = Data.owned(names)
for name in pairs(got) do owned[name] = true end
local highest = 0
for i, basket in ipairs(Shop.baskets) do
if owned[basket.name] then highest = i end
end
local cash, pick = Data.cash(), nil
for i = highest + 1, #Shop.baskets do
local basket = Shop.baskets[i]
if not owned[basket.name] and not recently(basket.name) then
if cash and basket.price then
if basket.price <= cash then pick = basket end
else
pick = basket
break
end
end
end
if pick and buy("Basket", pick) then S.baskets = S.baskets + 1 end
end
local function tpZone(zone)
if not lockMove("teleport") then return false end
local target = teleportPoint(zone)
pcall(function() G.call(LP.RequestStreamAroundAsync, LP, target) end)
if Net.get("Functions", "ZoneTeleport") then
Net.invoke("ZoneTeleport", zone.Name)
else
Net.fire("ZoneTeleport", zone.Name)
end
task.wait(1.2)
local root = G.root()
if root and target and flatDistance(root.Position, target) > 60 then
setRoot(target + Vector3.new(0, 5, 0))
task.wait(1)
end
local ground = findSpot(zone, target)
if ground then setRoot(standAt(ground)) end
F.anchor = { zone = zone, pos = ground or target }
Move.owner = nil
return true
end
local function nextZone()
for _, zone in ipairs(G.zones()) do
if not G.owns(zone) then return zone end
end
return nil
end
local zoneAfter = 0
local function zoneStep()
if not S.ready or os.clock() < zoneAfter then return end
local zone = nextZone()
if not zone then
S.zoneNote = "every zone is unlocked"
return
end
if zone:GetAttribute("Gated") ~= true then
S.zoneNote = zone.Name .. " is coming soon"
return
end
local price, cash = G.price(zone), Data.cash()
if cash and cash < price then
S.zoneNote = "saving for " .. zone.Name .. " (" .. G.short(price) .. ")"
return
end
local gate, root = G.gate(zone), G.root()
local back = nil
if gate and root and flatDistance(root.Position, gate.Position) > 200 then
if not lockMove("zone") then return end
root = G.root()
local normal = gate:GetAttribute("GateNormal")
if typeof(normal) ~= "Vector3" then normal = Vector3.new(0, 0, 1) end
back = root.CFrame
setRoot(gate.Position - normal.Unit * 12 + Vector3.new(0, 6 - gate.Size.Y / 2, 0), gate.Position)
task.wait(0.8)
end
local ok, result, reason = Net.invoke("ZoneUnlock", zone.Name)
local success = ok and result == true
if back then
root = G.root()
if root and not success then root.CFrame = back end
Move.owner = nil
end
if success then
G.markOwned(zone)
S.zones = S.zones + 1
S.zoneNote = "unlocked " .. zone.Name
toast("New zone", zone.Name, "zone" .. zone.Name, 1)
addLog("unlocked " .. zone.Name)
task.wait(0.8)
tpZone(zone)
zoneAfter = os.clock() + 3
elseif reason == "Owned" then
G.markOwned(zone)
zoneAfter = os.clock() + 1
else
S.zoneNote = zone.Name .. ": " .. tostring(reason or "no answer")
zoneAfter = os.clock() + 20
end
end
local function claimDaily()
local ok, result = Net.invoke("ClaimDailyReward")
if ok and result ~= false and result ~= nil then S.daily = S.daily + 1 end
end
local function claimIndex()
local ok, result = Net.invoke("ClaimIndexReward", "*")
if ok and result ~= false and result ~= nil then S.index = S.index + 1 end
end
local function attributes(obj)
local ok, list = pcall(function() return obj:GetAttributes() end)
if not ok or type(list) ~= "table" then return "-" end
local parts = {}
for key, value in pairs(list) do
parts[#parts + 1] = key .. "=" .. tostring(value)
if #parts >= 30 then break end
end
table.sort(parts)
return table.concat(parts, ", ")
end
local executor = "Unknown"
pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
local function report()
local lines = {
"[iWiseeHUB Mud Fishing v3] executor " .. executor .. " | place " .. tostring(game.PlaceId),
"data: " .. Data.source .. " | cash: " .. tostring(Data.cash()) .. " | status: " .. S.status,
}
local remotes = {}
for _, name in ipairs({ "FishAction", "ClaimDailyReward", "ClaimIndexReward", "BuyItem", "ZoneUnlock", "ZoneTeleport" }) do
remotes[#remotes + 1] = "F." .. name .. "=" .. (Net.get("Functions", name) and "ok" or "missing")
end
for _, name in ipairs({ "MudFishing", "PlotUpgrade", "ZoneTeleport" }) do
remotes[#remotes + 1] = "E." .. name .. "=" .. (Net.get("Events", name) and "ok" or "missing")
end
lines[#lines + 1] = table.concat(remotes, " ")
for _, zone in ipairs(G.zones()) do
lines[#lines + 1] = "zone " .. zone.Name .. " price " .. G.short(G.price(zone)) .. " owned " ..
tostring(G.owns(zone)) .. " mud " .. #G.mudParts(zone) .. " gate " .. tostring(G.gate(zone) ~= nil)
end
local plot, pads, board = G.myPlot(), G.pads(), G.board()
lines[#lines + 1] = "plot " .. tostring(plot and plot.Name) .. " pads " .. #pads .. " cash on pads " .. padCash(pads)
lines[#lines + 1] = "board: " .. (board and attributes(board) or "not found")
for _, tool in ipairs(G.tools()) do
lines[#lines + 1] = "tool " .. tool.Name .. ": " .. attributes(tool)
end
local baskets = {}
for _, basket in ipairs(Shop.baskets) do
baskets[#baskets + 1] = basket.name .. "=" .. tostring(basket.price)
end
lines[#lines + 1] = "baskets: " .. table.concat(baskets, ", ")
local keys = {}
for key, value in pairs(Data.value or {}) do
local text = tostring(key) .. ":" .. type(value)
if type(value) == "table" then
local inner = {}
for k, v in pairs(value) do
inner[#inner + 1] = tostring(k) .. (type(v) == "string" and ("=" .. v) or "")
if #inner >= 6 then break end
end
text = text .. "{" .. table.concat(inner, " ") .. "}"
end
keys[#keys + 1] = text
end
table.sort(keys)
lines[#lines + 1] = "data keys: " .. table.concat(keys, ", ")
lines[#lines + 1] = "player: " .. attributes(LP)
lines[#lines + 1] = "log:"
for _, l in ipairs(S.log) do lines[#lines + 1] = "  " .. l end
return table.concat(lines, "\n")
end
Act.Report = report
Act.SellNow = function() if S.ready then task.spawn(doSell) end end
Act.Fish = function() F.misses, F.used = 0, {} end
Act.Sell = function() F.lastSell = os.clock() end
Act.Collect = function() F.touchFailed = false end
Act.Upgrade = function() upgradeAfter = 0 end
Act.Zone = function() zoneAfter = 0 end
local function loop(interval, fn)
task.spawn(function()
while alive() do
local ok, result = pcall(fn)
if not ok then
Move.owner = nil
warn("[iWiseeHUB] " .. tostring(result))
addLog("error: " .. tostring(result))
task.wait(2)
result = nil
end
task.wait(type(result) == "number" and result or interval)
end
end)
end
local function every(key, gap, fn)
local nextAt = 0
loop(0.5, function()
if not State[key] or not S.ready then
nextAt = 0
elseif os.clock() >= nextAt then
fn()
nextAt = os.clock() + (type(gap) == "function" and gap() or gap)
end
end)
end
loop(0.3, fishStep)
loop(0.5, sellStep)
every("Collect", function() return State.CollectEvery end, collectStep)
every("Upgrade", 3, upgradeStep)
every("Equip", 20, function() Net.invoke("FishAction", "EquipBest") end)
every("Drink", 6, drinkStep)
every("Basket", 8, basketStep)
every("Zone", 4, zoneStep)
every("Daily", 600, claimDaily)
every("Index", 30, claimIndex)
loop(0.6, function()
local main = State.Fish and (S.status:sub(1, 1):upper() .. S.status:sub(2)) or (S.ready and "Ready. Turn on what you need." or "Connecting to the game...")
status.Text = (os.clock() - noticeAt < 4) and notice or main
dot.BackgroundColor3 = S.ready and WHITE or SOFT
counter.Text = "CAUGHT  " .. S.caught
local cash = Data.cash()
info.Text = "Player: " .. LP.Name .. "  |  Executor: " .. executor
.. "\nCash: " .. (cash and G.short(cash) or "unknown")
.. "\nCaught " .. S.caught .. "  |  empty " .. S.empty .. "  |  sold " .. S.sold
.. "\nSell: " .. S.sellNote
.. "\nPlot: " .. S.plotNote
.. "\nDrink: " .. S.shopNote
.. "\nZone: " .. S.zoneNote
.. "\nHide: round iW button or RightShift. Anti AFK on."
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
local function ready()
if S.ready or not alive() then return end
F.lastSell = os.clock()
S.ready = true
end
local function step(name, fn)
local ok, message = pcall(fn)
if not ok then addLog(name .. ": " .. tostring(message)) end
end
task.spawn(function()
step("remotes", function()
local remotes = RS:WaitForChild("Remote", 15)
local events = remotes and remotes:WaitForChild("Events", 10)
local fishing = events and events:WaitForChild("MudFishing", 10)
if fishing then
connect(fishing.OnClientEvent, onFish)
else
addLog("MudFishing remote not found")
end
end)
step("player data", Data.connect)
step("shop lists", Shop.load)
step("backpack", function()
F.backpack = G.require(G.path(RS, "Modules", "SharedData", "BackpackData"))
end)
task.wait(1)
step("memory", Data.scan)
ready()
end)
task.delay(20, ready)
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
