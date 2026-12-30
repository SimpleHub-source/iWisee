-- iWiseeHUB | ANIME RIFT. Copy everything, last line: -- END iWiseeHUB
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
Equip = false, Quest = false, Playtime = false, Prestige = false, Zone = false, Potion = false,
Lucky = false, Roll = false, Coins = false, Enemy = false, Damage = false, Extra = false,
Craft = false, Raid = false, Shop = false, CraftMode = 1, RaidPick = 1,
}
local CRAFT_MODES = { "ONCE EACH", "REPEAT" }
local RAIDS = { { "HiddenLeaf", "Hidden Leaf" }, { "HeroCity", "Hero City" } }
local POTIONS = {
{ "PotionLuck", "Luck" }, { "PotionCoins", "Coins" }, { "PotionXP", "XP" }, { "PotionDrop", "Drop" },
{ "PotionRiftLuck", "Rift Luck" }, { "PotionRiftCoins", "Rift Coins" }, { "PotionRiftXP", "Rift XP" },
{ "PotionRiftDrop", "Rift Drop" }, { "PotionCocoa", "Cocoa" }, { "PotionEggnog", "Eggnog" },
}
local SHOP = {
{ "Frieren", "Frieren (1000)" }, { "RiftCapsule", "Rift Capsule (400)" }, { "TraitReroll10", "Trait Reroll (15)" },
{ "DivineStar", "Divine Star (60)" }, { "CelestialStar", "Celestial Star (300)" },
{ "PurgeEssence", "Purge Essence (250)" }, { "StarShard5", "Star Shard (30)" },
{ "PotionRiftLuck", "Rift Luck Potion (10)" }, { "PotionRiftCoins", "Rift Coins Potion (10)" },
{ "PotionRiftXP", "Rift XP Potion (10)" }, { "PotionRiftDrop", "Rift Drop Potion (10)" },
}
local RECIPES, CRAFT = {}, {}
do
local coins = { Epic = 250000, Legendary = 5000000, Mythic = 150000000, Secret = 2000000000 }
local function add(rarity, id, items)
RECIPES[id] = { rar = rarity, coins = coins[rarity], items = items }
CRAFT[#CRAFT + 1] = { id, (id:gsub("(%l)(%u)", "%1 %2")) .. " [" .. rarity:sub(1, 1) .. "]" }
end
local H, F, M, S, C, K = "BeastHide", "SharpFang", "AncientMetal", "ManaStone", "ShadowCrystal", "MonarchCore"
add("Epic", "NinjaHeadband", { { H, 10 }, { F, 6 } })
add("Epic", "ShinobiSandals", { { H, 14 }, { F, 4 } })
add("Epic", "KunaiPouch", { { H, 6 }, { F, 10 } })
add("Epic", "FighterWraps", { { H, 12 }, { F, 5 } })
add("Epic", "LuckyCatCharm", { { H, 8 }, { F, 8 } })
add("Epic", "TrainingWeights", { { H, 10 }, { M, 4 } })
add("Legendary", "OniMask", { { F, 15 }, { M, 12 }, { S, 3 } })
add("Legendary", "CaptainCoat", { { H, 25 }, { M, 12 }, { S, 3 } })
add("Legendary", "FoxMask", { { F, 20 }, { M, 8 }, { S, 4 } })
add("Legendary", "StormHaori", { { H, 20 }, { F, 10 }, { S, 6 } })
add("Legendary", "PirateHat", { { H, 20 }, { M, 14 }, { S, 3 } })
add("Legendary", "WandererCloak", { { H, 30 }, { F, 12 }, { S, 4 } })
add("Mythic", "CursedKatana", { { M, 25 }, { S, 20 }, { C, 10 } })
add("Mythic", "DemonArm", { { F, 35 }, { S, 18 }, { C, 12 } })
add("Mythic", "CursedEyepatch", { { H, 40 }, { S, 20 }, { C, 10 } })
add("Mythic", "LightningGloves", { { M, 20 }, { S, 25 }, { C, 10 } })
add("Mythic", "DragonPearlNecklace", { { F, 30 }, { S, 25 }, { C, 10 } })
add("Mythic", "SageScroll", { { H, 40 }, { S, 25 }, { C, 8 } })
for _, id in ipairs({ "MonarchCrown", "DemonKingHelm", "ShadowCloak", "CelestialHalo" }) do
add("Secret", id, { { S, 50 }, { C, 40 }, { K, 2 } })
end
end
local Picked = { Potion = { PotionLuck = true, PotionCoins = true, PotionXP = true, PotionDrop = true },
Craft = {}, Shop = {} }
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
text(header, 52, 28, 270, 12, "A N I M E   R I F T", 9, SOFT)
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
for i, name in ipairs({ "FARM", "UPGRADE", "POTION", "CRAFT", "RAID", "INFO" }) do
local b = button(tabBar, 3 + (i - 1) * 65, 3, 64, 22, name, 10, 7)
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
local function body(page)
local b = frame(pages[page], 0, 0, INNER, 216)
b.BackgroundTransparency = 1
pages[page .. "BODY"] = b
return b, page .. "BODY"
end
local function paintChoice(b, on)
b.BackgroundColor3 = on and WHITE or OFF
b.TextColor3 = on and BLACK or WHITE
end
local function count_(map)
local n = 0
for _, on in pairs(map) do
if on then n = n + 1 end
end
return n
end
local function picker(page, under, row, title, list, map)
local opener = button(under, 0, (row - 1) * 36, INNER, 33, "", 11, 9)
stroke(opener, 0.6)
local function paintOpener() opener.Text = title .. ": " .. count_(map) .. " selected   ▼" end
local sheet = frame(pages[page], 0, 0, INNER, 216, CARD, 9)
sheet.Visible = false
stroke(sheet, 0.8)
text(sheet, 12, 4, 240, 24, title .. " (tap to select)", 11)
local done = button(sheet, INNER - 84, 4, 78, 24, "DONE", 11, 7)
stroke(done, 0.5)
local scroll = new("ScrollingFrame", sheet, {
Position = UDim2.new(0, 4, 0, 32), Size = UDim2.new(0, INNER - 8, 0, 180),
BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
CanvasSize = UDim2.new(0, 0, 0, math.ceil(#list / 2) * 30 + 2),
})
for i, entry in ipairs(list) do
local b = button(scroll, 2 + (i - 1) % 2 * 190, 1 + math.floor((i - 1) / 2) * 30, 186, 27, entry[2], 10, 7)
paintChoice(b, map[entry[1]])
Act["pick" .. title .. entry[1]] = function() paintChoice(b, map[entry[1]]) end
connect(b.MouseButton1Click, function()
map[entry[1]] = not map[entry[1]] or nil
paintChoice(b, map[entry[1]])
paintOpener()
end)
end
local function open(on)
sheet.Visible = on
under.Visible = not on
paintOpener()
end
connect(opener.MouseButton1Click, function() open(true) end)
connect(done.MouseButton1Click, function() open(false) end)
paintOpener()
return paintOpener
end
toggle("FARM", 1, "Auto Equip Best", "Equips your strongest units", "Equip")
toggle("FARM", 2, "Auto Claim All Quests", "Claims every finished quest", "Quest")
toggle("FARM", 3, "Auto Claim Playtime", "Playtime rewards 1 to 6", "Playtime")
toggle("FARM", 4, "Auto Prestige", "Prestiges as soon as the game allows it", "Prestige")
toggle("FARM", 5, "Auto Buy Zone", "Unlocks and travels to the next village", "Zone")
panel("FARM", 6, 33).Text = "Anti AFK is always on."
toggle("UPGRADE", 1, "Lucky Upgrades", "Luck, secret, mythic, divine, mutation", "Lucky")
toggle("UPGRADE", 2, "Roll Upgrades", "Roll speed and extra rolls", "Roll")
toggle("UPGRADE", 3, "Coin Upgrades", "More coins (buys the needed nodes too)", "Coins")
toggle("UPGRADE", 4, "Enemy Upgrades", "Enemies, spawn rate, elite, boss", "Enemy")
toggle("UPGRADE", 5, "Damage Upgrades", "Damage, cooldown, crit, double strike", "Damage")
toggle("UPGRADE", 6, "Extra Upgrades", "Unit slots, drop rate, XP", "Extra")
toggle("POTION", 1, "Auto Use Potion", "Renews the white potions when they run out", "Potion")
for i, entry in ipairs(POTIONS) do
local id = entry[1]
local b = button(pages.POTION, (i - 1) % 2 * 200, 37 + math.floor((i - 1) / 2) * 28, 196, 25, entry[2], 11, 7)
stroke(b, 0.85)
paintChoice(b, Picked.Potion[id])
connect(b.MouseButton1Click, function()
Picked.Potion[id] = not Picked.Potion[id] or nil
paintChoice(b, Picked.Potion[id])
end)
end
local potionText = panel("POTION", 6, 33)
local craftBody, cb = body("CRAFT")
toggle(cb, 1, "Auto Craft", "Crafts the selected equipment when you have the items", "Craft")
selector(cb, 2, function() return "Craft mode: " .. CRAFT_MODES[State.CraftMode] end,
function(step) cycle("CraftMode", CRAFT_MODES, step) end)
local teachCraft = action(cb, 0, 4, INNER, "TEACH CRAFT", function() if Act.Teach then Act.Teach("craft") end end)
local craftText = panel(cb, 5, 66)
pages[cb] = nil
local paintCraft = picker("CRAFT", craftBody, 3, "Craft items", CRAFT, Picked.Craft)
local raidBody, rb = body("RAID")
toggle(rb, 1, "Auto Join Raid", "Joins the raid chosen below", "Raid")
selector(rb, 2, function() return "Raid: " .. RAIDS[State.RaidPick][2] end,
function(step) cycle("RaidPick", RAIDS, step) end)
toggle(rb, 3, "Auto Buy Raid Shop", "Buys the selected Rift Shop items", "Shop")
local teachRaid = action(rb, 0, 5, 194, "TEACH RAID", function() if Act.Teach then Act.Teach("raid") end end)
local teachShop = action(rb, 202, 5, 194, "TEACH SHOP", function() if Act.Teach then Act.Teach("shop") end end)
local raidText = panel(rb, 6, 33)
pages[rb] = nil
picker("RAID", raidBody, 4, "Shop items", SHOP, Picked.Shop)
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
local counter = text(window, WIDTH - 112, HEIGHT - 23, 100, 18, "UPGRADES  0", 10)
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
local game_ = text(card, 0, 96, 290, 12, "A N I M E   R I F T", 9, SOFT)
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
local logs, res, recorded = {}, {}, {}
local count = { upgrades = 0, quests = 0, playtime = 0, potions = 0, crafts = 0, buys = 0, zones = 0, prestiges = 0 }
local why = "Ready. Pick what to automate."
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
local function remote(folder, name)
local f = RS:FindFirstChild(folder)
return f and f:FindFirstChild(name)
end
local function send(r, ...)
if not r then return false end
local args = table.pack(...)
local ok, a = pcall(function()
if isA(r, "RemoteFunction") then
return r:InvokeServer(table.unpack(args, 1, args.n))
end
r:FireServer(table.unpack(args, 1, args.n))
return nil
end)
if not ok then
addLog(r.Name .. ": " .. tostring(a))
return false
end
return true, a
end
local function fire(folder, name, ...)
local r = remote(folder, name)
if not r then
res[folder] = folder .. "." .. name .. " not found"
return false
end
local ok, a = send(r, ...)
res[folder] = name .. " -> " .. tostring(a)
return ok, a
end
local function allRemotes()
local out = {}
local ok, list = pcall(function() return RS:GetDescendants() end)
if not ok then return out end
for _, o in ipairs(list) do
if isA(o, "RemoteEvent") or isA(o, "RemoteFunction") then
out[#out + 1] = { r = o, name = lower(o.Name), folder = lower(o.Parent and o.Parent.Name or "") }
end
end
table.sort(out, function(a, b) return a.folder .. "/" .. a.name < b.folder .. "/" .. b.name end)
return out
end
local function has(value, patterns)
for _, p in ipairs(patterns) do
if value:find(p, 1, true) then return true end
end
return false
end
local guessCache = {}
local function guess(key, folders, names)
local cached = guessCache[key]
if cached and now() - cached.at < 20 then return cached.list end
local list, all = {}, allRemotes()
for _, pattern in ipairs(names) do
local found = nil
for _, e in ipairs(all) do
if has(e.folder .. " " .. e.name, folders) then
if e.name == pattern then
found = e.r
break
end
if not found and e.name:find(pattern, 1, true) and not e.name:find("eminence", 1, true) then
found = e.r
end
end
end
if found then
local seen = false
for _, x in ipairs(list) do
if x == found then seen = true end
end
if not seen then list[#list + 1] = found end
end
end
guessCache[key] = { at = now(), list = list }
return list
end
local GUESS = {
craft = { { "craft", "forge", "equipment", "gear" }, { "craft", "forge", "make" } },
raid = { { "raid" }, { "quickjoin", "create", "join", "enter", "start" } },
shop = { { "rift", "raidshop", "raid" }, { "buy", "purchase" } },
}
local Game = {}
local function loadModules()
for _, name in ipairs({ "UpgradeDefs", "CraftDefs", "RiftShopDefs", "RaidConfig", "ChallengeDefs", "PlaytimeDefs" }) do
task.spawn(function()
local node = RS:FindFirstChild(name) or RS:WaitForChild(name, 10)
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
local UNITS = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15, qi = 1e18 }
local function number(value)
if type(value) == "number" then return value end
local text_ = lower(value):gsub("[%$,%s]", "")
local digits, unit_ = text_:match("^([%d%.]+)(%a*)")
local n = tonumber(digits)
if not n then return nil end
return n * (UNITS[unit_] or 1)
end
local function coins()
local own = attr(LP, "Coins")
if own and number(own) then return number(own) end
for _, folderName in ipairs({ "leaderstats", "Data", "Stats" }) do
local folder = LP:FindFirstChild(folderName)
local child = folder and folder:FindFirstChild("Coins")
if child then return number(child.Value) end
end
return nil
end
local function owned(id)
local items = LP:FindFirstChild("Items")
if not items then return nil end
local v = items:FindFirstChild(id)
if not v then return 0 end
return tonumber(v.Value) or 0
end
local function serverTime()
local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
if ok and type(t) == "number" then return t end
return os.time()
end
local function inRaid()
for name, value in pairs(attributes(LP)) do
local n = lower(name)
if (n == "inraid" or n == "raid" or n == "raidid" or n == "raidmap")
and (value == true or (type(value) == "string" and value ~= "")) then
return true
end
if (n == "mode" or n == "area") and lower(value) == "raid" then return true end
end
return false
end
local function equipStep()
if not State.Equip then return end
if fire("UnitRemotes", "EquipBest") then say("Equipped best units") end
end
local questList, questAt = nil, -100
local function questIds()
if questList and now() - questAt < 60 then return questList end
local set = { D_Warm = true }
local function addId(id)
if type(id) ~= "string" or #id > 30 or id:find("[^%w_]") then return end
set[id] = true
if not id:find("_") then
set["D_" .. id] = true
end
end
local seen = 0
local function walk(t, depth)
if depth > 4 or seen > 600 then return end
for k, v in pairs(t) do
seen = seen + 1
if type(v) == "table" then
if type(v.id) == "string" then addId(v.id) end
if type(k) == "string" and k:match("^%u_%w+$") then addId(k) end
walk(v, depth + 1)
elseif type(v) == "string" and v:match("^%u_%w+$") then
addId(v)
end
end
end
local ok, children = pcall(function() return RS:GetChildren() end)
for _, child in ipairs(ok and children or {}) do
if lower(child.Name):find("quest") and isA(child, "ModuleScript") then
local good, value = pcall(require, child)
if good and type(value) == "table" then walk(value, 1) end
end
end
for _, folder in ipairs(LP:GetChildren()) do
if lower(folder.Name):find("quest") then
for _, q in ipairs(folder:GetChildren()) do addId(q.Name) end
end
end
local list = {}
for id in pairs(set) do
if #list < 90 then list[#list + 1] = id end
end
table.sort(list)
questList, questAt = list, now()
return list
end
local function questStep()
if not State.Quest then return end
local all = remote("QuestRemotes", "ClaimAll")
if all then
send(all)
task.wait(0.5)
end
local ids = {}
local mine = LP:FindFirstChild("Quests")
for _, q in ipairs(mine and mine:GetChildren() or {}) do ids[#ids + 1] = q.Name end
if #ids == 0 then ids = questIds() end
for _, id in ipairs(ids) do
if not State.Quest or not alive() then return end
if not fire("QuestRemotes", "Claim", id) then return end
task.wait(0.2)
end
count.quests = count.quests + 1
say("Quests checked (" .. #ids .. ")")
end
local MINUTES = { 2, 5, 15, 30, 60, 150 }
local blindAt, playNote = -1000, "?"
local function playtimeStep()
if not State.Playtime then return end
local started, claimed = tonumber(attr(LP, "PlayStart")), tonumber(attr(LP, "PlayClaimed"))
local defs = Game.PlaytimeDefs
local blind = now() - blindAt >= 300
if blind then blindAt = now() end
local soonest, left = nil, 0
for i = 1, 6 do
if not State.Playtime or not alive() then return end
local taken = claimed and math.floor(claimed / 2 ^ (i - 1)) % 2 == 1
if not taken then
left = left + 1
local minutes = defs and defs[i] and tonumber(defs[i].m) or MINUTES[i]
local wait_ = started and (minutes * 60 - (serverTime() - started)) or 0
if wait_ > 0 and (not soonest or wait_ < soonest) then soonest = wait_ end
if wait_ <= 0 or blind then
local ok, a = fire("PlaytimeRemotes", "Claim", i)
if not ok then return end
if a == true then
count.playtime = count.playtime + 1
say("Playtime reward " .. i .. " claimed")
end
task.wait(0.4)
end
end
end
if left == 0 then
playNote = "all claimed"
elseif soonest then
playNote = "next in " .. math.ceil(soonest / 60) .. " min"
else
playNote = left .. " left"
end
say("Playtime: " .. playNote)
end
local CATEGORY = {
UpgLuck = "Lucky", UpgSecret = "Lucky", UpgMythic = "Lucky", UpgDivine = "Lucky", UpgMutation = "Lucky",
UpgEquip = "Lucky", UpgRollSpeed = "Roll", UpgRolls = "Roll", UpgCoins = "Coins",
UpgEnemies = "Enemy", UpgSpawn = "Enemy", UpgElite = "Enemy", UpgBoss = "Enemy",
UpgDamage = "Damage", UpgCooldown = "Damage", UpgCrit = "Damage", UpgCritDmg = "Damage", UpgDouble = "Damage",
UpgSlots = "Extra", UpgDrop = "Extra", UpgXP = "Extra",
}
local CHAINS = {
{ "Luck", 11, "UpgLuck", "root" }, { "Speed", 8, "UpgRollSpeed", "root" }, { "Roll", 4, "UpgRolls", "Speed2" },
{ "Slot", 6, "UpgSlots", "root" }, { "Coin", 9, "UpgCoins", "Slot2" }, { "Drop", 7, "UpgDrop", "Coin4" },
{ "Enemy", 5, "UpgEnemies", "root" }, { "Elite", 7, "UpgElite", "root" }, { "Boss", 7, "UpgBoss", "Enemy2" },
{ "Spawn", 6, "UpgSpawn", "Enemy1" }, { "Dmg", 8, "UpgDamage", "root" }, { "Cd", 8, "UpgCooldown", "Dmg2" },
{ "Crit", 5, "UpgCrit", "Dmg4" }, { "CritD", 5, "UpgCritDmg", "Dmg6" },
}
local plain = nil
local function nodes()
local defs = Game.UpgradeDefs
if defs and type(defs.nodes) == "table" then return defs.nodes, defs.defaults or {} end
if not plain then
plain = {}
for _, c in ipairs(CHAINS) do
local parent = c[4]
for i = 1, c[2] do
local id = c[1] .. i
plain[#plain + 1] = { id = id, stat = c[3], parent = parent, order = i }
parent = id
end
end
end
return plain, {}
end
local bought, tried = {}, {}
local function isOwned(node, defaults)
if bought[node.id] then return true end
local folder = LP:FindFirstChild("Upgrades")
if folder and folder:FindFirstChild(node.id) then return true end
local v = node.stat and attr(LP, node.stat)
local value = tonumber(node.value)
if type(v) == "number" and value and v ~= defaults[node.stat] then
if node.stat == "UpgSpawn" then return v <= value end
return v >= value
end
return false
end
local function candidates()
local list, defaults = nodes()
local byId = {}
for _, node in ipairs(list) do byId[node.id] = node end
local want = {}
for _, node in ipairs(list) do
local kind = CATEGORY[node.stat]
if kind and State[kind] then
local at, depth = node, 0
while at and depth < 40 do
if not isOwned(at, defaults) then want[at.id] = at end
at = byId[at.parent]
depth = depth + 1
end
end
end
local have, out, open = coins(), {}, {}
for _, node in pairs(want) do
local parent = byId[node.parent]
open[node.id] = not parent or isOwned(parent, defaults)
end
for _, node in pairs(want) do
local cost = tonumber(node.cost)
if (not cost or not have or have >= cost) and now() - (tried[node.id] or -100) >= 20 then
out[#out + 1] = node
end
end
table.sort(out, function(a, b)
if open[a.id] ~= open[b.id] then return open[a.id] end
local x, y = tonumber(a.cost) or a.order or 0, tonumber(b.cost) or b.order or 0
if x ~= y then return x < y end
return a.id < b.id
end)
return out
end
local function upgradeStep()
if not (State.Lucky or State.Roll or State.Coins or State.Enemy or State.Damage or State.Extra) then return end
local node = candidates()[1]
if not node then
say("Upgrades: waiting for coins")
return
end
tried[node.id] = now()
local ok, a = fire("UpgradeRemotes", "Buy", node.id)
if not ok then return end
if a == true then
bought[node.id] = true
count.upgrades = count.upgrades + 1
say("Upgraded " .. tostring(node.name or node.id))
else
say("Upgrades: trying " .. tostring(node.name or node.id))
end
end
local function prestigeStep()
if not State.Prestige or inRaid() then return end
local before = attr(LP, "Prestige")
local ok, a = fire("PrestigeRemotes", "Prestige")
if not ok then return end
if a == true or (before ~= nil and attr(LP, "Prestige") ~= before) then
bought, tried = {}, {}
count.prestiges = count.prestiges + 1
toast("Prestige", "done")
end
end
local function zoneStep()
if not State.Zone or inRaid() then return end
local before = attr(LP, "MaxVillage")
if not fire("VillageRemotes", "Travel") then return end
task.wait(2)
local after = attr(LP, "MaxVillage")
if after ~= before and after ~= nil then
count.zones = count.zones + 1
toast("Zone", "unlocked " .. tostring(after))
end
end
local nextUse, timerOf = {}, {}
local function timers()
local out = {}
for name, value in pairs(attributes(LP)) do
if type(value) == "number" and name:match("^Potion_%w+End$") then out[name] = value end
end
return out
end
local function timerName(id) return timerOf[id] or ("Potion_" .. id:sub(7) .. "End") end
local function remaining(id)
local ends = tonumber(attr(LP, timerName(id)))
return ends and math.max(0, ends - serverTime()) or nil
end
local function potionStep()
if not State.Potion then return end
for _, entry in ipairs(POTIONS) do
local id = entry[1]
local left = remaining(id)
if Picked.Potion[id] and now() >= (nextUse[id] or 0) and not (left and left > 3) then
local have = owned(id)
if have == nil or have > 0 then
local before = timers()
if not fire("InventoryRemotes", "UseItem", id) then return end
count.potions = count.potions + 1
say("Used " .. entry[2] .. " potion")
task.wait(1.5)
local moved = false
for name, value in pairs(timers()) do
if value > (before[name] or 0) then
timerOf[id], moved = name, true
end
end
nextUse[id] = now() + (moved and 10 or 600)
end
end
end
end
local function potionLine()
local parts = {}
for _, entry in ipairs(POTIONS) do
local left = remaining(entry[1])
if Picked.Potion[entry[1]] and #parts < 4 then
local have = owned(entry[1])
if left and left > 0 then
parts[#parts + 1] = entry[2] .. " " .. math.ceil(left / 60) .. "m"
elseif have == 0 then
parts[#parts + 1] = entry[2] .. " none"
end
end
end
return #parts > 0 and table.concat(parts, "  |  ") or "Time left shows here once a potion is running."
end
local Learned = {}
local FILE = "iWiseeHub_AnimeRift.json"
pcall(function()
local http = game:GetService("HttpService")
if isfile and isfile(FILE) then
local data = http:JSONDecode(readfile(FILE))
if type(data) == "table" then Learned = data end
end
end)
local function saveLearned()
pcall(function()
local http = game:GetService("HttpService")
writefile(FILE, http:JSONEncode(Learned))
end)
end
local function idSet(kind)
local set = {}
local list = kind == "craft" and CRAFT or (kind == "shop" and SHOP or RAIDS)
for _, entry in ipairs(list) do set[entry[1]] = true end
return set
end
local function swap(value, set, target, depth)
if type(value) == "string" and set[value] then return target end
if type(value) == "table" and depth < 4 then
local copy = {}
for k, v in pairs(value) do copy[k] = swap(v, set, target, depth + 1) end
return copy
end
return value
end
local function mentions(value, set, depth)
if type(value) == "string" then return set[value] == true end
if type(value) == "table" and depth < 4 then
for _, v in pairs(value) do
if mentions(v, set, depth + 1) then return true end
end
end
return false
end
local function resolve(path)
local node = RS
for part in string.gmatch(path, "[^/]+") do
node = node and node:FindFirstChild(part)
end
if node == RS then return nil end
return node
end
local function perform(kind, id)
local set = idSet(kind)
local taught = Learned[kind]
if taught and #taught > 0 then
local sent, answer = false, nil
for i, step in ipairs(taught) do
local r = resolve(step.path)
if r then
local args = {}
for n = 1, step.n do args[n] = swap(step.args[n], set, id, 0) end
local ok, a = send(r, table.unpack(args, 1, step.n))
sent, answer = sent or ok, a
if i < #taught then task.wait(1.5) end
end
end
return sent, answer, "taught"
end
local list = guess(kind, GUESS[kind][1], GUESS[kind][2])
if #list == 0 then return false, nil, "none" end
local sent, answer = false, nil
for i, r in ipairs(list) do
local ok, a = send(r, id)
sent, answer = sent or ok, a
if kind ~= "raid" or i >= 3 then break end
if i < #list then task.wait(1.5) end
end
return sent, answer, "found " .. list[1].Name
end
local function how(kind)
if Learned[kind] and #Learned[kind] > 0 then return "taught" end
local list = guess(kind, GUESS[kind][1], GUESS[kind][2])
if #list == 0 then return "not found, use TEACH" end
local parent = list[1].Parent
return "found " .. (parent and parent.Name or "?") .. "." .. list[1].Name
end
local function recipe(id)
local defs = Game.CraftDefs
local live = defs and defs.BY and defs.BY[id]
return live or RECIPES[id]
end
local function missing(id)
local r = recipe(id)
local lines, ready = {}, true
for _, item in ipairs(r.items) do
local have = owned(item[1])
if have and have < item[2] then ready = false end
lines[#lines + 1] = item[1] .. " " .. tostring(have or "?") .. "/" .. item[2]
end
local money = coins()
if money and r.coins and money < r.coins then
ready = false
lines[#lines + 1] = "need more coins"
end
return ready, table.concat(lines, ", ")
end
local craftTried = {}
local craftNote = "Select items with the list above."
local function craftStep()
if not State.Craft then return end
local chosen, ready = nil, nil
for _, entry in ipairs(CRAFT) do
local id = entry[1]
if Picked.Craft[id] then
local good, info_ = missing(id)
if not chosen then
chosen = entry
craftNote = entry[2] .. ": " .. info_
end
if good and now() - (craftTried[id] or -100) >= 30 then
ready = entry
craftNote = entry[2] .. ": " .. info_
break
end
end
end
if not ready then
say(chosen and "Craft: waiting for materials" or "Craft: select an item first")
return
end
local id = ready[1]
craftTried[id] = now()
local first = recipe(id).items[1][1]
local before = owned(first)
local sent, answer, way = perform("craft", id)
if not sent then
say("Craft: remote " .. (way == "none" and "not found, use TEACH CRAFT" or "failed"))
return
end
task.wait(1.5)
local after = owned(first)
if answer == true or (before and after and after < before) then
count.crafts = count.crafts + 1
toast("Crafted", ready[2])
if State.CraftMode == 1 then
Picked.Craft[id] = nil
if Act["pickCraft items" .. id] then Act["pickCraft items" .. id]() end
paintCraft()
else
craftTried[id] = -100
end
else
res.craft = way .. " " .. id .. " -> " .. tostring(answer)
say("Craft: " .. ready[2] .. " not accepted")
end
end
local raidNote = "idle"
local function raidStep()
if not State.Raid then return end
if inRaid() then
raidNote = "in a raid"
return
end
local raid = RAIDS[State.RaidPick]
local sent, answer, way = perform("raid", raid[1])
res.raid = way .. " " .. raid[1] .. " -> " .. tostring(answer)
if sent then
raidNote = "asked to join " .. raid[2]
else
raidNote = way == "none" and "remote not found, use TEACH RAID" or "could not send"
end
say("Raid: " .. raidNote)
end
local shopTried = {}
local STOCK = { Frieren = 1, RiftCapsule = 1, TraitReroll10 = 250, DivineStar = 10, CelestialStar = 5,
PurgeEssence = 2, StarShard5 = 20, PotionRiftLuck = 10, PotionRiftCoins = 10, PotionRiftXP = 10, PotionRiftDrop = 10 }
local function stockOf(id)
local defs = Game.RiftShopDefs
for _, entry in ipairs(defs and defs.items or {}) do
if entry.id == id then return tonumber(entry.stock) end
end
return STOCK[id]
end
local function shopStep()
if not State.Shop then return end
local any = false
for _, entry in ipairs(SHOP) do
local id = entry[1]
if not State.Shop or not alive() then return end
if Picked.Shop[id] then
any = true
local before = tonumber(attr(LP, "RShop_" .. id))
local stock = stockOf(id)
if before and stock and before >= stock then
say("Shop: " .. entry[2] .. " sold out this week")
elseif now() >= (shopTried[id] or 0) then
local sent, answer, way = perform("shop", id)
res.shop = way .. " " .. id .. " -> " .. tostring(answer)
if not sent then
say("Shop: " .. (way == "none" and "remote not found, use TEACH SHOP" or "could not send"))
return
end
task.wait(0.8)
local after = tonumber(attr(LP, "RShop_" .. id))
if answer == true or (before and after and after > before) then
count.buys = count.buys + 1
shopTried[id] = now() + 2
say("Bought " .. entry[2])
else
shopTried[id] = now() + ((answer == false or before) and 120 or 30)
say("Shop: " .. entry[2] .. " not bought (stock or shards)")
end
end
end
end
if not any then say("Shop: select an item first") end
end
local silenced = nil
local function quietGameAfk()
local scripts = LP:FindFirstChild("PlayerScripts")
local afk = scripts and scripts:FindFirstChild("AfkClient")
if afk and afk ~= silenced then
local ok = pcall(function() afk.Disabled = true end)
if ok then silenced = afk end
end
end
local function nudge()
pcall(function()
local user = game:GetService("VirtualUser")
user:CaptureController()
user:ClickButton2(Vector2.new(0, 0))
end)
end
local recording, teaching, queue = false, nil, {}
local hooked = false
local function ensureHook()
if hooked then return true end
if not (hookmetamethod and getnamecallmethod) then return false end
local ok = pcall(function()
local old
local wrap = newcclosure or function(f) return f end
old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
if (recording or teaching) and #queue < 60 then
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
local function pathOf(o)
local parts, node, depth = {}, o, 0
while node and node ~= RS and depth < 12 do
table.insert(parts, 1, node.Name)
node = node.Parent
depth = depth + 1
end
if node ~= RS then return "?" .. table.concat(parts, "/") end
return table.concat(parts, "/")
end
local function show(value, depth)
if type(value) == "string" then return '"' .. value:sub(1, 30) .. '"' end
if type(value) == "table" and depth < 3 then
local parts = {}
for k, v in pairs(value) do
if #parts < 6 then parts[#parts + 1] = tostring(k) .. "=" .. show(v, depth + 1) end
end
return "{" .. table.concat(parts, ",") .. "}"
end
return tostring(value):sub(1, 30)
end
local teachButtons = { craft = teachCraft, raid = teachRaid, shop = teachShop }
local function paintTeach()
for kind, b in pairs(teachButtons) do
b.Text = teaching == kind and "DONE TEACHING" or ("TEACH " .. string.upper(kind))
end
end
local RAID_WORDS = { "raid", "lobby", "gate", "party", "portal", "room", "queue", "match" }
local function learn(kind, path, method, args)
if path:sub(1, 1) == "?" then return end
local set = idSet(kind)
local named = false
for i = 1, args.n do
if mentions(args[i], set, 0) then named = true end
end
local good = named or (kind == "raid" and has(lower(path), RAID_WORDS))
if not good then return end
local step = { path = path, method = method, n = args.n, args = {} }
for i = 1, args.n do step.args[i] = args[i] end
if kind == "raid" then
Learned.raid = Learned.raid or {}
local last = Learned.raid[#Learned.raid]
if last and last.path == path and show(last.args, 0) == show(step.args, 0) then return end
if #Learned.raid < 4 then Learned.raid[#Learned.raid + 1] = step end
toast("Learned", "raid step " .. #Learned.raid)
else
Learned[kind] = { step }
teaching = nil
toast("Learned", kind .. " works now")
paintTeach()
end
craftTried, shopTried = {}, {} -- try again right away
saveLearned()
end
local function drain()
while #queue > 0 do
local call_ = table.remove(queue, 1)
local path, method, args = pathOf(call_[1]), call_[2], call_[3]
if not path:find("AfkReport") then
local parts = {}
for i = 1, math.min(args.n, 5) do parts[#parts + 1] = show(args[i], 0) end
local line = path .. ":" .. method .. "(" .. table.concat(parts, ", ") .. ")"
if recorded[#recorded] ~= line then
recorded[#recorded + 1] = line
if #recorded > 30 then table.remove(recorded, 1) end
if recording then toast("Recorded", path) end
end
if teaching then learn(teaching, path, method, args) end
end
end
end
Act.Teach = function(kind)
if teaching == kind then
teaching = nil
paintTeach()
toast("Teach", "stopped")
return
end
if not ensureHook() then
toast("Teach", "this executor cannot hook")
return
end
local key = kind == "craft" and "Craft" or (kind == "shop" and "Shop" or "Raid")
if State[key] then
State[key] = false
Act["paint" .. key]()
end
drain()
teaching = kind
if kind == "raid" then Learned.raid = nil end
paintTeach()
local what = kind == "craft" and "craft any item by hand"
or (kind == "shop" and "buy any item by hand" or "join a raid by hand, then tap DONE")
toast("Teach", "now " .. what)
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
local lines = { "[iWiseeHUB ANIME RIFT] executor " .. executor .. " | place " .. tostring(game.PlaceId) }
local function add(line) lines[#lines + 1] = line end
local loaded = {}
for name in pairs(Game) do loaded[#loaded + 1] = name end
table.sort(loaded)
add("MODULES: " .. table.concat(loaded, " ") .. " | coins " .. tostring(coins()))
local on = {}
for key, value in pairs(State) do
if value == true then on[#on + 1] = key end
end
table.sort(on)
add("ON: " .. table.concat(on, " "))
add("COUNTS: " .. listing(count))
add("RAID: " .. raidNote .. " | playtime " .. playNote)
local own = {}
local scripts = LP:FindFirstChild("PlayerScripts")
for _, s in ipairs(scripts and scripts:GetChildren() or {}) do own[#own + 1] = s.Name end
add("SCRIPTS: " .. table.concat(own, " "):sub(1, 900))
add("craft: " .. how("craft") .. " | raid: " .. how("raid") .. " | shop: " .. how("shop"))
local names = {}
for _, e in ipairs(allRemotes()) do
names[#names + 1] = (e.r.Parent and e.r.Parent.Name or "?") .. "." .. e.r.Name
end
add("REMOTES: " .. table.concat(names, ", "):sub(1, 3000))
add("PLAYER: " .. listing(attributes(LP)):sub(1, 2600))
local folders = {}
for _, f in ipairs(LP:GetChildren()) do
if f.Name ~= "PlayerGui" and f.Name ~= "PlayerScripts" then
local inner = {}
for _, c in ipairs(f:GetChildren()) do
if #inner < 14 then inner[#inner + 1] = c.Name end
end
folders[#folders + 1] = f.Name .. "[" .. table.concat(inner, " ") .. "]"
end
end
add("FOLDERS: " .. table.concat(folders, ", "):sub(1, 900))
add("QUEST IDS: " .. table.concat(questIds(), " "):sub(1, 600))
for name, value in pairs(res) do add(" " .. name .. " = " .. tostring(value)) end
add("RECORDED: " .. table.concat(recorded, " ; "))
for _, line in ipairs(logs) do add("log " .. line) end
return table.concat(lines, "\n")
end
local function loop(key, interval, fn)
local last = -1000
task.spawn(function()
local was = false
while alive() do
local on = key == nil or State[key]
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
local ready = false
local function start()
if ready or not alive() then return end
ready = true
local fail = remote("VillageRemotes", "TravelFail")
if fail then
pcall(function()
connect(fail.OnClientEvent, function(reason)
if State.Zone then
res.zone = tostring(reason)
say("Zone: " .. (type(reason) == "string" and reason or "not ready yet"))
end
end)
end)
end
loop("Equip", 20, equipStep)
loop("Quest", 45, questStep)
loop("Playtime", 20, playtimeStep)
loop("Prestige", 15, prestigeStep)
loop("Zone", 10, zoneStep)
loop("Potion", 2, potionStep)
loop(nil, 0.3, upgradeStep)
loop("Craft", 4, craftStep)
loop("Raid", 25, raidStep)
loop("Shop", 3, shopStep)
end
local drawn = 0
task.spawn(function()
while alive() do
local ok, message = pcall(function()
drain()
local line = why
if not ready then
line = "Connecting to the game..."
elseif not RS:FindFirstChild("UpgradeRemotes") then
line = "This is not Anime Rift"
end
status.Text = (now() - noticeAt < 4) and notice or line
dot.BackgroundColor3 = ready and WHITE or SOFT
counter.Text = "UPGRADES  " .. count.upgrades
if now() - drawn >= 1.5 then
drawn = now()
if not State.Craft then
craftNote = "Select items with the list above."
for _, entry in ipairs(CRAFT) do
if Picked.Craft[entry[1]] then
local _, info_ = missing(entry[1])
craftNote = entry[2] .. ": " .. info_
break
end
end
end
potionText.Text = potionLine()
craftText.Text = craftNote .. "\nCrafted " .. count.crafts
.. (ready and ("  |  remote: " .. how("craft")) or "")
raidText.Text = ready and ("Raid " .. how("raid") .. " | shop " .. how("shop")) or "..."
info.Text = "Player: " .. LP.Name .. "  |  " .. executor
.. "\nZone " .. tostring(attr(LP, "Village") or "?") .. "  |  best " .. tostring(attr(LP, "MaxVillage") or "?")
.. "  |  coins " .. tostring(coins() or "?")
.. "\nUpgrades " .. count.upgrades .. "  |  crafts " .. count.crafts .. "  |  shop " .. count.buys
.. "\nPotions " .. count.potions .. "  |  playtime " .. count.playtime .. "  |  zones " .. count.zones
.. "\nRaid: " .. raidNote
.. (logs[#logs] and ("\nNote: " .. tostring(logs[#logs]):sub(1, 90)) or "")
end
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
pcall(quietGameAfk)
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
recording, teaching = false, nil
if silenced then pcall(function() silenced.Disabled = false end) end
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
