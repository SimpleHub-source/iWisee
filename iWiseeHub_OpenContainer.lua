-- iWiseeHUB | Open Container For Pets. Copy everything, last line: -- END iWiseeHUB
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
Pull = false, Use = false, Collect = false, Bubbles = false, Equip = false, Sell = false, Fuse = false,
Buy = false, Slot = false, Potion = false, Hammer = false, Santa = false, Drop = false,
Present = false, Playtime = false, Quest = false, Pick = 0, SellTier = 1,
}
local ORDER = { "Wooden", "Stone", "Desert", "Frozen", "Jungle", "Swamp", "Crystals", "Ancient", "Shadow",
"Volcano", "Toxic", "Cursed", "Infernal", "Celestial", "Void", "Cosmic", "Abyss", "Divine",
"Eternal", "Origin", "Eclipse" }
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
text(header, 52, 28, 270, 12, "OPEN CONTAINER FOR PETS", 9, SOFT)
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
for i, name in ipairs({ "FARM", "PETS", "SHOP", "REWARD", "INFO" }) do
local b = button(tabBar, 3 + (i - 1) * 78, 3, 76, 22, name, 10, 7)
tabs[name] = b
local page = frame(window, 12, 92, INNER, 180)
page.BackgroundTransparency = 1
pages[name] = page
connect(b.MouseButton1Click, function() selectTab(name) end)
end
local function toggle(page, row, title, hint, key)
local card = button(pages[page], 0, (row - 1) * 36, INNER, 33, "", 1, 9)
stroke(card, 0.9)
text(card, 12, 3, 300, 15, title, 12)
local sub = text(card, 12, 18, 320, 12, hint, 9, SOFT)
set(sub, "Font", Enum.Font.Gotham)
local track = frame(card, INNER - 52, 7, 38, 18, OFF, 9)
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
local function selector(page, row, label, change)
local card = frame(pages[page], 0, (row - 1) * 36, INNER, 33, CARD, 9)
stroke(card, 0.9)
local shownText = text(card, 12, 0, 270, 33, "", 11)
local left = button(card, INNER - 80, 5, 32, 23, "<", 14, 6)
local right = button(card, INNER - 42, 5, 32, 23, ">", 14, 6)
stroke(left, 0.7)
stroke(right, 0.7)
local function paint() shownText.Text = label() end
paint()
connect(left.MouseButton1Click, function() change(-1) paint() end)
connect(right.MouseButton1Click, function() change(1) paint() end)
return paint
end
toggle("FARM", 1, "Auto Pull", "Pulls every closed container on your plot", "Pull")
toggle("FARM", 2, "Auto Collect Container", "Collects the pets from pulled containers", "Collect")
toggle("FARM", 3, "Auto Tap Bubble Boost", "Taps the 2x bubble while you are building", "Bubbles")
toggle("PETS", 1, "Equip Best Pets", "Puts your best pets in the pen", "Equip")
toggle("PETS", 2, "Auto Sell Pets", "Keeps locked, mutated and equipped pets", "Sell")
selector("PETS", 3, function() return "Sell pets up to: " .. tostring(ORDER[State.SellTier]) end,
function(step) State.SellTier = math.max(1, math.min(#ORDER, State.SellTier + step)) end)
toggle("PETS", 4, "Auto Fuse Pets", "Fuses duplicate plain pets", "Fuse")
toggle("SHOP", 1, "Auto Buy Container", "Orders the container chosen below", "Buy")
selector("SHOP", 2, function() return "Container: " .. (State.Pick == 0 and "BEST" or tostring(ORDER[State.Pick])) end,
function(step) State.Pick = (State.Pick + step) % (#ORDER + 1) end)
toggle("SHOP", 3, "Auto Buy Slot", "Buys the next container slot", "Slot")
toggle("SHOP", 4, "Auto Buy Potion", "Buys what your market has in stock", "Potion")
toggle("SHOP", 5, "Auto Use Potion", "Drinks one of each kind every 15 minutes", "Use")
toggle("FARM", 4, "Auto Upgrade Hammer", "Buys the next hammer when you can", "Hammer")
toggle("REWARD", 1, "Auto Santa Quest", "Accepts and claims Santa's quests", "Santa")
toggle("REWARD", 2, "Auto Santa Drop", "Sweeps the street when Santa drops presents", "Drop")
toggle("REWARD", 3, "Auto Collect Present", "Goes to any present that appears", "Present")
toggle("REWARD", 4, "Auto Claim Playtime 1-6", "Claims the playtime gifts", "Playtime")
toggle("REWARD", 5, "Auto Claim Quest Reward", "Daily and weekly quests", "Quest")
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
local counter = text(window, WIDTH - 112, HEIGHT - 23, 100, 18, "PULLED  0", 10)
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
local game_ = text(card, 0, 96, 290, 12, "OPEN CONTAINER FOR PETS", 9, SOFT)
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
local logs, res = {}, {}
local count = { pulled = 0, collected = 0, sold = 0, fused = 0, bubbles = 0, presents = 0 }
local function addLog(line)
logs[#logs + 1] = line
if #logs > 20 then table.remove(logs, 1) end
end
local RF = RS:FindFirstChild("LihFolkRemotes")
local function show(value, depth)
if type(value) == "string" then return '"' .. value .. '"' end
if type(value) ~= "table" then return tostring(value) end
if (depth or 0) >= 2 then return "{..}" end
local parts = {}
for key, item in pairs(value) do
parts[#parts + 1] = (type(key) == "number" and "" or (tostring(key) .. "=")) .. show(item, (depth or 0) + 1)
if #parts >= 8 then
parts[#parts + 1] = ".."
break
end
end
return "{" .. table.concat(parts, ",") .. "}"
end
local function argText(...)
local parts = {}
for i = 1, select("#", ...) do parts[#parts + 1] = show((select(i, ...))) end
return table.concat(parts, ",")
end
local lastCall = -1
local function call(name, ...)
local remote = name and RF and RF:FindFirstChild(name)
if not remote then return false, "missing" end
while os.clock() - lastCall < 0.12 do task.wait(0.05) end
lastCall = os.clock()
local args, count_ = { ... }, select("#", ...)
local out = nil
task.spawn(function()
out = { pcall(remote.InvokeServer, remote, table.unpack(args, 1, count_)) }
end)
local limit = os.clock() + 8
while out == nil and os.clock() < limit and alive() do task.wait(0.05) end
if out == nil then return false, "timeout" end
if not out[1] then return false, "error: " .. tostring(out[2]) end
local first, second = out[2], out[3]
local ok, code, data
if type(first) == "table" and first.ok ~= nil then
ok, code, data = first.ok == true, first.code, first.data
elseif type(first) == "boolean" then
ok = first
if type(second) == "string" then code = second else data = second end
else
ok, data = first ~= nil, first
end
code = ok and "ok" or tostring(code or "refused")
if code == "TooFast" or code == "RateLimited" or code == "Busy" then task.wait(1.2) end
return ok, code, data
end
local function try(key, name, ...)
local ok, code, data = call(name, ...)
res[key] = tostring(name) .. "(" .. argText(...) .. ") " .. code
return ok, code, data
end
local function far(code)
return code:find("Far") ~= nil or code:find("NoSite") ~= nil
end
local BANNED = { "robux", "product", "gift", "pass", "skip", "admin", "test", "santa" }
local known = {}
local function find(key, exact, words)
if known[key] then return known[key] end
if not RF then return nil end
for _, name in ipairs(exact) do
if RF:FindFirstChild(name) then
known[key] = name
return name
end
end
for _, child in ipairs(RF:GetChildren()) do
if child.ClassName == "RemoteFunction" then
local low = child.Name:lower()
local good = true
for _, word in ipairs(words) do if not low:find(word, 1, true) then good = false end end
for _, word in ipairs(BANNED) do if low:find(word, 1, true) then good = false end end
if good then
known[key] = child.Name
return child.Name
end
end
end
res[key] = "remote not found (send COPY REPORT)"
return nil
end
local function load(name)
local shared = RS:FindFirstChild("Shared")
local module = shared and shared:FindFirstChild(name)
if not module then return nil end
local ok, value = pcall(require, module)
if ok then return value end
addLog("require " .. name .. ": " .. tostring(value))
return nil
end
local GameConfig, DropConfig = nil, nil
local D = { profile = nil, santa = nil, construction = nil, source = "none" }
local function absorb(value, depth)
if type(value) ~= "table" or depth > 3 then return end
local pets = rawget(value, "Pets")
if type(pets) == "table" and type(rawget(pets, "Owned")) == "table" then
D.profile, D.source = value, "server"
end
local santa = rawget(value, "santa")
if type(santa) == "table" and rawget(santa, "state") then D.santa = santa end
if type(rawget(value, "unlocked")) == "table" and rawget(value, "hammer") then D.construction = value end
local seen = 0
for _, item in pairs(value) do
seen = seen + 1
if seen > 40 then break end
if type(item) == "table" then absorb(item, depth + 1) end
end
end
local scannedAt = -100
local function scan(maxAge)
if type(getgc) ~= "function" or os.clock() - scannedAt < (maxAge or 30) then return end
scannedAt = os.clock()
local ok, list = pcall(getgc, true)
if not ok or type(list) ~= "table" then return end
local best, size = nil, -1
for i = 1, #list do
local item = list[i]
if type(item) == "table" then
local pets = rawget(item, "Pets")
if type(pets) == "table" and type(rawget(pets, "Owned")) == "table"
and (rawget(item, "Stats") or rawget(item, "Construction") or rawget(item, "Index")) then
local owned = 0
for _ in pairs(pets.Owned) do owned = owned + 1 end
if item == D.profile then owned = owned + 100000 end
if owned > size then best, size = item, owned end
end
if type(rawget(item, "state")) == "string" and rawget(item, "index") and rawget(item, "stage") ~= nil then
D.santa = item
end
if type(rawget(item, "unlocked")) == "table" and rawget(item, "hammer") then D.construction = item end
end
if i % 30000 == 0 then task.wait() end
end
if best then D.profile, D.source = best, "memory" end
end
local function root()
local char = LP.Character
return char and char:FindFirstChild("HumanoidRootPart")
end
local function moveTo(position)
local r = root()
if not r or not position then return false end
pcall(function() r.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
r.CFrame = CFrame.new(position)
return true
end
local function flat(a, b)
local dx, dz = a.X - b.X, a.Z - b.Z
return math.sqrt(dx * dx + dz * dz)
end
local function pivot(object)
local ok, value = pcall(function()
if object:IsA("BasePart") then return object.Position end
return object:GetPivot().Position
end)
if ok then return value end
return nil
end
local mover = nil
local function grab(name)
if mover and mover ~= name then return false end
mover = name
return true
end
local function myPlot()
for _, site in ipairs(CS:GetTagged("ConstructionSite")) do
local parent = site.Parent
if parent and parent:GetAttribute("OwnerUserId") == LP.UserId then return parent, site end
end
return nil, nil
end
local function goTo(object, up)
local at = object and pivot(object)
if not at then return false end
return moveTo(at + Vector3.new(0, up or 4, 0))
end
local function ownerOf(model)
local node = model
while node and node ~= workspace do
local value = node:GetAttribute("OwnerUserId") or node:GetAttribute("Owner")
if value ~= nil then return value end
node = node.Parent
end
return nil
end
local function containers()
local list = {}
local plot, site = myPlot()
local center = site and pivot(site)
for _, model in ipairs(CS:GetTagged("Container")) do
if model:IsA("Model") and model:IsDescendantOf(workspace) then
local who = ownerOf(model)
local mine = true
if who ~= nil then
mine = who == LP.UserId or who == LP.Name
elseif plot then
local at = pivot(model)
mine = model:IsDescendantOf(plot) or (center ~= nil and at ~= nil and flat(at, center) < 90)
end
if mine then list[#list + 1] = model end
end
end
return list
end
local function firePrompts(model)
if type(fireproximityprompt) ~= "function" then return end
for _, item in ipairs(model:GetDescendants()) do
if item.ClassName == "ProximityPrompt" and item.Enabled ~= false then
local action = tostring(item.ActionText):lower()
if not (action:find("skip") or action:find("buy") or action:find("robux")) then
local r, at = root(), item.Parent and pivot(item.Parent)
if r and at and (r.Position - at).Magnitude > 12 then
if not grab("prompt") then return end
moveTo(at + Vector3.new(0, 4, 0))
task.wait(0.25)
mover = nil
end
pcall(fireproximityprompt, item)
end
end
end
end
local Rec = { on = false, hooked = false, queue = {}, list = {}, last = {} }
local function variants(model)
local attrs = model:GetAttributes()
local function pick(...)
for _, key in ipairs({ ... }) do
if attrs[key] ~= nil then return attrs[key] end
end
return nil
end
local slot = pick("Slot", "SlotIndex", "Index", "Spot", "Pad") or tonumber(tostring(model.Name):match("%d+"))
local id = pick("Id", "ID", "OrderId", "Uid", "UID", "ContainerId")
local floor = pick("Floor", "Row", "Line", "Shelf") or 1
local list = {}
if slot then list[#list + 1] = { floor, slot } end
if id then
list[#list + 1] = { floor, id }
list[#list + 1] = { id }
end
if slot then list[#list + 1] = { slot } end
return list
end
local function actOn(key, name, model)
for _, args in ipairs(variants(model)) do
local ok, code = try(key, name, table.unpack(args))
if not ok and far(code) and grab(key) then
goTo(model)
task.wait(0.3)
mover = nil
ok, code = try(key, name, table.unpack(args))
end
if ok then return true end
if code:find("Full") or code:find("NoRoom") then return false end
end
return false
end
local floors, sweptAt = {}, {}
local function sweep(key, name)
if sweptAt[key] and os.clock() - sweptAt[key] < 12 then return 0 end
sweptAt[key] = os.clock()
local floor = floors[key] or 1
local done, moved = 0, false
for slot = 1, 30 do
if not State[key] or not alive() then break end
local ok, code = try(key, name, floor, slot)
if not ok and far(code) and not moved and grab(key) then
moved = true
local _, site = myPlot()
goTo(site, 5)
task.wait(0.3)
mover = nil
ok, code = try(key, name, floor, slot)
end
if ok then done = done + 1 end
if code == "missing" or code == "timeout" or code:find("Full") then break end
end
if done == 0 then floors[key] = floor % 3 + 1 end
return done
end
local function containerStep(key, name, wanted, counter)
local list = containers()
local blind = #CS:GetTagged("Container") == 0
if name and Rec.last[name] then try(key, name, table.unpack(Rec.last[name])) end
for _, model in ipairs(list) do
if not State[key] or not alive() then return end
local state = model:GetAttribute("State")
local fits = state == nil or state == wanted
if not wanted then fits = state ~= "Open" and state ~= "Opening" and state ~= "Leaving" and state ~= "Landing" end
if fits then
firePrompts(model)
if name then
if #variants(model) == 0 then
blind = true
elseif actOn(key, name, model) then
count[counter] = count[counter] + 1
end
end
end
end
if blind and name then
count[counter] = count[counter] + sweep(key, name)
end
end
local function pullStep()
local name = find("Pull", { "PullContainer", "Pull", "StartPull", "PullStart", "PullPet", "OpenContainer" }, { "pull" })
local plot = myPlot()
if plot and type(fireproximityprompt) == "function" then
for _, item in ipairs(plot:GetDescendants()) do
if item.ClassName == "ProximityPrompt" and item.Enabled ~= false
and tostring(item.ActionText):lower():find("pull", 1, true) then
pcall(fireproximityprompt, item)
end
end
end
containerStep("Pull", name, nil, "pulled")
end
local function collectStep()
containerStep("Collect", find("Collect", { "CollectContainer" }, { "collect", "container" }), "Open", "collected")
end
local cursor, goodAt, goodTime = nil, nil, -100
local function topContainer()
local unlocked = D.construction and D.construction.unlocked
if not unlocked and D.profile and type(D.profile.Construction) == "table" then
unlocked = D.profile.Construction.Unlocked
end
if type(unlocked) == "table" then
for i = #ORDER, 1, -1 do
if unlocked[ORDER[i]] == true then return i end
end
end
return #ORDER
end
local function buyStep()
if State.Pick == 0 then scan(120) end
if State.Pick > 0 then
local _, code = try("Buy", "BuyContainer", ORDER[State.Pick])
if code == "CantAfford" then task.wait(5) end
return
end
local top = topContainer()
local at = cursor or top
if goodAt and os.clock() - goodTime < 60 then at = goodAt end
for _ = 1, 5 do
if not State.Buy or not alive() then return end
at = math.min(at, top)
local ok, code = try("Buy", "BuyContainer", ORDER[at])
if ok then
if goodAt ~= at then goodTime = os.clock() end
goodAt, cursor = at, nil
return
end
if code:find("Full") or code:find("Room") or code == "missing" then return end
goodAt = nil
at = at - 1
if at < 1 then at = top end
end
cursor = at
end
local function hammerStep()
scan(60)
local best = D.construction and tonumber(D.construction.hammer)
local hammers = D.profile and type(D.profile.Construction) == "table" and D.profile.Construction.Hammers
if type(hammers) == "table" then
for key, owned in pairs(hammers) do
if owned and (tonumber(key) or 0) > (best or 0) then best = tonumber(key) end
end
end
for tier = (best or 1) + 1, 10 do
if not State.Hammer or not alive() then return end
local ok, code = try("Hammer", "BuyHammer", tier)
if not ok and far(code) and grab("Hammer") then
local _, site = myPlot()
goTo(site, 5)
task.wait(0.3)
mover = nil
ok, code = try("Hammer", "BuyHammer", tier)
end
if ok then
toast("Hammer", "bought hammer " .. tier)
return
end
if code ~= "Owned" and code ~= "Weaker" then return end
end
end
local function replay(key, name)
local args = name and Rec.last[name]
if not args then return false end
try(key, name, table.unpack(args))
return true
end
local function slotStep()
local name = find("Slot", { "BuySlot", "BuyPlotSlot", "BuyContainerSlot", "BuyPenSlot", "BuyShelf" }, { "buy", "slot" })
if not name or replay("Slot", name) then return end
try("Slot", name)
end
local function serverNow()
local ok, value = pcall(function() return workspace:GetServerTimeNow() end)
if ok and value then return value end
return os.time()
end
local market = { shift = 0, paid = 0, bought = 0 }
local stock = { SoldOut = true, NotInStock = true, CantAfford = true, TooMany = true }
local function potionStep()
local restock = math.floor(serverNow() / 300) + market.shift
local understood = false
for slot = 1, 6 do
for _ = 1, 5 do
if not State.Potion or not alive() then return end
local ok, code = try("Potion", "BuyMarket", slot, restock, market.paid)
if ok or stock[code] then understood = true end
if not ok then break end
market.bought = market.bought + 1
end
end
if not understood then
for _, shift in ipairs({ -1, 1 }) do
local ok, code = try("Potion", "BuyMarket", 1, restock + shift, market.paid)
if ok or stock[code] then
market.shift = market.shift + shift
break
end
end
end
end
local usedAt = {}
local function useStep()
for _, kind in ipairs({ "Coins", "Luck", "Mutation" }) do
if not usedAt[kind] or os.clock() - usedAt[kind] >= 900 then
for tier = 3, 1, -1 do
if not State.Use or not alive() then return end
if try("Use", "UsePotion", kind, tier) then
usedAt[kind] = os.clock()
toast("Potion", kind .. " tier " .. tier .. " started")
break
end
end
end
end
end
local function mentionsPen(key)
local low = tostring(key):lower()
return low:find("pen", 1, true) ~= nil or low:find("equip", 1, true) ~= nil or low:find("team", 1, true) ~= nil
end
local function equippedSet(profile)
local keep = {}
local function take(value, depth)
if type(value) ~= "table" or depth > 4 then return end
for key, item in pairs(value) do
if type(item) == "table" then
take(item, depth + 1)
elseif item == true then
keep[tostring(key)] = true
else
keep[tostring(item)] = true
end
end
end
for key, value in pairs(profile) do
if key ~= "Pets" and mentionsPen(key) then take(value, 1) end
end
for key, value in pairs(profile.Pets) do
if key ~= "Owned" and mentionsPen(key) then take(value, 1) end
end
return keep
end
local function protected(pet)
for key, value in pairs(pet) do
if value == true then return true end
local low = tostring(key):lower()
local used = value ~= false and value ~= 0 and value ~= "" and value ~= "Normal" and value ~= "None"
if used and (low == "m" or low == "l" or low == "e" or low == "pen" or low:find("mut") or low:find("lock")
or low:find("fav") or low:find("equip")) then
return true
end
end
return false
end
local function freePets()
local profile = D.profile
local list = {}
if not profile or type(profile.Pets) ~= "table" or type(profile.Pets.Owned) ~= "table" then return list end
local keep = equippedSet(profile)
for key, pet in pairs(profile.Pets.Owned) do
if type(pet) == "table" then
local id = pet.Id or pet.id or pet.UID or key
if not keep[tostring(id)] and not protected(pet) then
list[#list + 1] = { id = tonumber(id) or id, species = pet.S or pet.Species, pet = pet }
end
end
end
table.sort(list, function(a, b) return tostring(a.id) < tostring(b.id) end)
return list
end
local function tierOf(species)
local info = GameConfig and GameConfig.Species and GameConfig.Species[species]
local box = info and GameConfig.Containers and GameConfig.Containers[info.container or info.Container]
return box and box.tier
end
local function equipStep()
try("Equip", "PenEquipBest")
end
local function sellStep()
scan(20)
if not D.profile or not GameConfig then
res.Sell = "pet data not readable, nothing was sold"
return
end
call("PenEquipBest") -- the best pets go to the pen first
task.wait(1)
local ids = {}
for _, item in ipairs(freePets()) do
local tier = tierOf(item.species)
if tier and tier <= State.SellTier then
ids[#ids + 1] = item.id
if #ids >= 40 then break end
end
end
if #ids == 0 then
res.Sell = "nothing to sell up to " .. tostring(ORDER[State.SellTier])
return
end
if try("Sell", "SellPets", ids) then
count.sold = count.sold + #ids
scannedAt = -100
end
end
local fuseAt = 0
local function fuseStep()
scan(20)
local list, groups = {}, {}
for _, item in ipairs(freePets()) do
if item.species then
groups[item.species] = (groups[item.species] or 0) + 1
if groups[item.species] == 3 then list[#list + 1] = item.species end
end
end
if not D.profile and GameConfig and type(GameConfig.Species) == "table" then
local all = {}
for species in pairs(GameConfig.Species) do all[#all + 1] = species end
table.sort(all)
for _ = 1, math.min(6, #all) do
fuseAt = fuseAt % #all + 1
list[#list + 1] = all[fuseAt]
end
end
if #list == 0 then
res.Fuse = D.profile and "no three equal free pets" or "pet data not readable"
return
end
for i = 1, math.min(6, #list) do
if not State.Fuse or not alive() then return end
local species = list[D.profile and ((fuseAt + i - 1) % #list + 1) or i]
if try("Fuse", "FusePets", species, "", "", 1) then
count.fused = count.fused + 1
scannedAt = -100
return
end
end
if D.profile then fuseAt = fuseAt + 6 end
end
local function playtimeStep()
local got = 0
for i = 1, 6 do
if not State.Playtime or not alive() then return end
if try("Playtime", "ClaimPlaytime", i) then got = got + 1 end
end
res.Playtime = "claimed " .. got .. " (" .. tostring(res.Playtime) .. ")"
end
local function questStep()
local name = find("Quest", { "ClaimQuest", "QuestClaim", "ClaimQuestReward", "QuestsClaim" }, { "quest", "claim" })
if not name then return end
replay("Quest", name)
for _, period in ipairs({ "Daily", "Weekly" }) do
for i = 1, 3 do
if not State.Quest or not alive() then return end
try("Quest", name, period, i)
end
try("Quest", name, period, "Bonus")
end
end
local function santaModel()
local event = workspace:FindFirstChild("ChristmasEvent")
local scene = event and event:FindFirstChild("SantaScene")
return scene and scene:FindFirstChild("Santa")
end
local function santaStep()
scan(20)
local view = D.santa
if view and view.state == "done" then
res.Santa = "all Santa quests are done"
return
end
if view and view.state == "active" then
res.Santa = "quest " .. tostring(view.index) .. ": " .. tostring(view.have or "?") .. " collected, keep playing"
return
end
if not grab("Santa") then return end
local r = root()
local back = r and r.CFrame
local santa = santaModel()
if santa then
goTo(santa, 3)
task.wait(0.4)
end
if view and view.index then
local index = view.index
if view.state == "ready" and try("Santa", "SantaClaim", index) then
task.wait(2)
try("Santa", "SantaAccept", index + 1)
elseif view.state == "offer" then
try("Santa", "SantaAccept", index)
end
scannedAt = -100
D.santa = nil
else
for i = 1, 12 do
if not State.Santa or not alive() or try("Santa", "SantaClaim", i) then break end
end
for i = 1, 12 do
if not State.Santa or not alive() or try("Santa", "SantaAccept", i) then break end
end
end
if santa and back and r.Parent then r.CFrame = back end
mover = nil
end
local STREET = "3690,49 3690,84 3690,-63 3698,-28 3706,14 3722,-77 3722,84 3722,56 3730,-42 3738,-14 3754,84 3754,28 "
.. "3754,-84 3762,-56 3770,-21 3770,56 3786,14 3794,84 3794,-63 3810,-28 3810,56 3818,7 3826,-56 3834,70 3834,-84 "
.. "3858,42 3866,84 3866,-56 3866,-7 3882,21 3898,-84 3898,63 3906,-21 3914,-56 3914,28 3930,0 3930,84 3938,-77 "
.. "3946,-35 3946,49 3962,77 3962,0 3970,-63 3978,35 3994,84 3994,-84 3994,-35 4018,35 4026,-49 4034,-84 4034,0 "
.. "4042,63 4058,-56 4066,84 4074,42 4074,7 4082,-84 4098,84 4098,-21 4106,28 4122,-84 4122,-49 4130,84 4130,56 "
.. "4146,14 4154,-28 4154,-63 4162,77 4178,-7 4186,-77 4186,28 4186,-42 4194,63 4218,84 4218,-21 4226,-49 4242,-84 "
.. "4242,63 4250,35 4274,-70 4274,84 4274,-35 4290,0 4290,49 4306,-49 4314,-84 4322,28 4322,56 4330,84 4330,-21"
local spots, presents = {}, {}
local function loadSpots()
if DropConfig and type(DropConfig.Spots) == "table" then
for i, at in ipairs(DropConfig.Spots) do spots[i] = at end
end
if #spots == 0 then
for x, z in STREET:gmatch("(%-?%d+),(%-?%d+)") do
spots[#spots + 1] = Vector3.new(tonumber(x), 1.2, tonumber(z))
end
end
end
local function consider(object)
local name = tostring(object.Name)
if (name:find("Present") or name:find("present")) and (object:IsA("Model") or object:IsA("BasePart")) then
presents[object] = 0
end
end
local function dropped(object)
local event = workspace:FindFirstChild("ChristmasEvent")
for _, folderName in ipairs({ "SantaScene", "ChristmasTree" }) do
local folder = event and event:FindFirstChild(folderName)
if folder and object:IsDescendantOf(folder) then return false end
end
local at = pivot(object)
if not at then return false end
for i = 1, #spots do
if flat(at, spots[i]) < 8 then return true end
end
return false
end
local function visit(object)
presents[object] = os.clock() + 20
goTo(object, 2.5)
task.wait(0.3)
local id = object:GetAttribute("Id") or object:GetAttribute("id") or object:GetAttribute("Present")
or object:GetAttribute("Index") or tonumber(tostring(object.Name):match("%d+"))
if id and try("Present", "CandyPresent", id) then count.presents = count.presents + 1 end
end
local function nearbyPresents()
local list = {}
for object, waitUntil in pairs(presents) do
if not object.Parent then
presents[object] = nil
elseif os.clock() >= waitUntil and dropped(object) then
list[#list + 1] = object
end
end
return list
end
local function presentStep()
local list = nearbyPresents()
if #list == 0 then
if not res.Present then res.Present = "waiting for a present" end
return
end
if not grab("Present") then return end
local r = root()
local back = r and r.CFrame
for _, object in ipairs(list) do
if not State.Present or not alive() then break end
if object.Parent then visit(object) end
end
if back and r.Parent then r.CFrame = back end
mover = nil
end
local function nextDrop(t)
local k = math.floor((t - 120) / 1500) - 1
while true do
local start = k * 1500 + 120
local m = start % 1200
if m + 150 > 900 and m - 120 < 1200 then start = start + (1200 - m + 120) end
if start > t then return start end
k = k + 1
end
end
local function dropActive()
local start = nextDrop(serverNow() - 150)
return start <= serverNow(), start
end
local function dropStep()
local active, start = dropActive()
if not active then
local wait_ = math.max(0, math.floor(start - serverNow()))
res.Drop = string.format("next drop in %d:%02d", math.floor(wait_ / 60), wait_ % 60)
return
end
if not grab("Drop") then return end
local r = root()
local back = r and r.CFrame
toast("Santa", "presents are dropping")
while r and State.Drop and alive() and dropActive() do
for i = 1, #spots do
if not State.Drop or not alive() or not dropActive() then break end
moveTo(spots[i] + Vector3.new(0, 2.5, 0))
task.wait(0.22)
res.Drop = "sweeping spot " .. i .. "/" .. #spots
if i % 6 == 0 then
for _, object in ipairs(nearbyPresents()) do
if object.Parent then visit(object) end
end
end
end
task.wait(0.2)
end
if back and r and r.Parent then r.CFrame = back end
res.Drop = "drop finished"
mover = nil
end
local tapped = {}
local function tap(id)
if tapped[id] or not State.Bubbles then return end
tapped[id] = true
task.delay(0.4, function()
if State.Bubbles and alive() and try("Bubbles", "ConstructionBubble", id) then
count.bubbles = count.bubbles + 1
end
end)
end
local function onServer(...)
local args = { ... }
for i = 1, select("#", ...) do
local value = args[i]
if type(value) == "table" then
absorb(value, 0)
if value.id ~= nil and (args[i - 1] == "bubble" or value.expiresAt ~= nil) then tap(value.id) end
end
end
end
local listening = {}
local function listen(child)
if not listening[child] and (child.ClassName == "RemoteEvent" or child.ClassName == "UnreliableRemoteEvent") then
listening[child] = true
connect(child.OnClientEvent, onServer)
end
end
Act.Record = function()
if not Rec.hooked then
if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
toast("Record", "not supported by this executor")
return false
end
local old
local ok = pcall(function()
old = hookmetamethod(game, "__namecall", function(self, ...)
if Rec.on and typeof(self) == "Instance" then
local method = getnamecallmethod()
if (method == "InvokeServer" or method == "FireServer") and self.Parent == RF then
Rec.queue[#Rec.queue + 1] = { self.Name, { ... } }
end
end
return old(self, ...)
end)
end)
if not ok then
toast("Record", "not supported by this executor")
return false
end
Rec.hooked = true
end
Rec.on = not Rec.on
if Rec.on then toast("Record", "now do the action by hand once") end
return Rec.on
end
local function drainRecords()
while #Rec.queue > 0 do
local entry = table.remove(Rec.queue, 1)
local name, args = entry[1], entry[2]
if name ~= "ConstructionBubble" then
Rec.last[name] = args
if name == "BuyMarket" and type(args[2]) == "number" then
market.shift, market.paid = args[2] - math.floor(serverNow() / 300), args[3] or 0
end
Rec.list[#Rec.list + 1] = name .. "(" .. argText(table.unpack(args)) .. ")"
if #Rec.list > 25 then table.remove(Rec.list, 1) end
toast("Recorded", name)
end
end
end
local executor = "Unknown"
pcall(function() executor = tostring((identifyexecutor or getexecutorname)()) end)
local function attributes(object)
local ok, list = pcall(function() return object:GetAttributes() end)
if not ok then return "-" end
local parts = {}
for key, value in pairs(list) do parts[#parts + 1] = key .. "=" .. tostring(value) end
table.sort(parts)
return table.concat(parts, ", ")
end
local function keysOf(value)
if type(value) ~= "table" then return "-" end
local parts = {}
for key, item in pairs(value) do
parts[#parts + 1] = tostring(key) .. ":" .. type(item)
if #parts >= 30 then break end
end
table.sort(parts)
return table.concat(parts, " ")
end
Act.Report = function()
scan(30)
local lines = { "[iWiseeHUB Open Container] executor " .. executor .. " | place " .. tostring(game.PlaceId),
"tools: getgc=" .. tostring(type(getgc) == "function") .. " prompt=" .. tostring(type(fireproximityprompt) == "function")
.. " hook=" .. tostring(type(hookmetamethod) == "function") .. " config=" .. tostring(GameConfig ~= nil) }
local function add(line) lines[#lines + 1] = line end
local names = {}
if RF then
for _, child in ipairs(RF:GetChildren()) do
names[#names + 1] = child.Name .. (child.ClassName == "RemoteFunction" and "" or "(E)")
end
end
table.sort(names)
add("REMOTES: " .. (RF and table.concat(names, " ") or "folder not found"))
add("RESULTS:")
for key, value in pairs(res) do add(" " .. key .. " = " .. value) end
add("DATA: " .. D.source .. " | " .. keysOf(D.profile))
if D.profile and type(D.profile.Pets) == "table" then
add("Pets: " .. keysOf(D.profile.Pets))
local shown_ = 0
for id, pet in pairs(D.profile.Pets.Owned or {}) do
add(" pet " .. tostring(id) .. " " .. show(pet))
shown_ = shown_ + 1
if shown_ >= 3 then break end
end
end
add("construction: " .. show(D.construction) .. " | santa: " .. show(D.santa))
local list = containers()
add("CONTAINERS mine " .. #list .. " / tagged " .. #CS:GetTagged("Container"))
for i = 1, math.min(3, #list) do
local prompts = {}
for _, item in ipairs(list[i]:GetDescendants()) do
if item.ClassName == "ProximityPrompt" then prompts[#prompts + 1] = tostring(item.ActionText) end
end
add(" " .. list[i].Name .. " {" .. attributes(list[i]) .. "} parent " .. tostring(list[i].Parent and list[i].Parent.Name)
.. " prompts " .. table.concat(prompts, "/"))
end
local found = 0
for object in pairs(presents) do
if object.Parent and found < 4 then
found = found + 1
add("present " .. object.Name .. " in " .. object.Parent.Name .. " {" .. attributes(object) .. "}")
end
end
add("RECORDED: " .. table.concat(Rec.list, "; "))
for _, line in ipairs(logs) do add("log " .. line) end
return table.concat(lines, "\n")
end
local function loop(interval, fn)
task.spawn(function()
while alive() do
local ok, message = pcall(fn)
if not ok then
mover = nil
addLog(tostring(message))
warn("[iWiseeHUB] " .. tostring(message))
task.wait(3)
end
task.wait(interval)
end
end)
end
local function every(key, gap, fn)
local nextAt = 0
loop(0.5, function()
if not State[key] then
nextAt = 0
elseif os.clock() >= nextAt then
fn()
nextAt = os.clock() + gap
end
end)
end
local ready = false
local function start()
if ready or not alive() then return end
ready = true
every("Pull", 3, pullStep)
every("Use", 30, useStep)
every("Collect", 4, collectStep)
every("Equip", 20, equipStep)
every("Sell", 30, sellStep)
every("Fuse", 8, fuseStep)
every("Buy", 3, buyStep)
every("Slot", 20, slotStep)
every("Potion", 30, potionStep)
every("Hammer", 12, hammerStep)
every("Santa", 45, santaStep)
every("Drop", 2, dropStep)
every("Present", 2, presentStep)
every("Playtime", 45, playtimeStep)
every("Quest", 60, questStep)
end
local last = "Ready. Turn on what you need."
loop(0.6, function()
drainRecords()
local active = 0
for _, value in pairs(State) do if value == true then active = active + 1 end end
last = not ready and "Connecting to the game..." or (active == 0 and "Ready. Turn on what you need." or (active .. " features running"))
status.Text = (os.clock() - noticeAt < 4) and notice or last
dot.BackgroundColor3 = ready and WHITE or SOFT
counter.Text = "PULLED  " .. count.pulled
local lines = { "Player: " .. LP.Name .. "  |  " .. executor,
"Pulled " .. count.pulled .. "  |  collected " .. count.collected .. "  |  sold " .. count.sold
.. "  |  bubbles " .. count.bubbles }
local order = { "Pull", "Use", "Collect", "Buy", "Sell", "Fuse", "Slot", "Potion", "Hammer", "Santa", "Drop", "Present",
"Playtime", "Quest", "Equip", "Bubbles" }
for _, key in ipairs(order) do
if State[key] and res[key] and #lines < 8 then lines[#lines + 1] = key .. ": " .. res[key]:sub(1, 52) end
end
info.Text = table.concat(lines, "\n")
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
task.spawn(function()
step("remotes", function()
RF = RF or RS:WaitForChild("LihFolkRemotes", 15)
if not RF then
addLog("LihFolkRemotes not found")
return
end
for _, child in ipairs(RF:GetChildren()) do listen(child) end
connect(RF.ChildAdded, listen)
end)
step("config", function()
GameConfig = load("GameConfig")
DropConfig = load("SantaDrop")
if GameConfig and type(GameConfig.ContainerOrder) == "table" and #GameConfig.ContainerOrder > 0 then
ORDER = GameConfig.ContainerOrder
end
end)
step("spots", loadSpots)
step("presents", function()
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
