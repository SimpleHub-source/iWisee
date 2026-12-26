--[[
    iWiseeHUB  |  Deep Ice Fishing
    Custom GUI (no external library), for mobile and PC executors.

    PC     : press RightShift to hide / show
    Mobile : tap "—" to hide, tap the round "iW" button to show
]]

-- ============================================================
-- Unload any previous hub
-- ============================================================
local genv = (getgenv and getgenv()) or _G
if genv.IWISEE_UNLOAD then pcall(genv.IWISEE_UNLOAD) end
local runId = (genv.IWISEE_RUN or 0) + 1
genv.IWISEE_RUN = runId
local function alive() return genv.IWISEE_RUN == runId end

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local PromptService = game:GetService("ProximityPromptService")
local LP = Players.LocalPlayer

local RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret",
    "Ancient", "Divine", "Ethereal", "Cosmic", "Eternal", "Limited" }
local LURES = { "Worm", "Iron", "Silver", "Glow", "Golden" }
local LURE_MINS = { Worm = 1, Iron = 2, Silver = 3, Glow = 4, Golden = 8 }
local ROD_PRICES = { 0, 100, 500, 2500, 10000, 45000, 220000, 1e6, 3e6, 11e6, 38e6, 140e6,
    400e6, 1e9, 4.5e9, 1e10, 2.6e10, 1e11, 2.6e11, 1.3e12, 3.4e12, 8e12, 1.5e17, 4e18 }
local ROD_NAMES = { "Wooden", "Bamboo", "Coral", "Kelp", "Iron", "Candy Cane", "Crystal", "Pirate",
    "Golden", "Lava", "Abyss", "Thunder", "Aurora", "Mushroom", "Atlantis", "Dragon", "Robot",
    "Magma", "Phoenix", "Galaxy", "Kraken", "Rainbow", "Soul Reaper", "Demon King" }
local QUEST_GOALS = { h_catch5 = 5, h_event1 = 1, h_event2 = 2, h_unc3 = 3, h_diff3 = 3, h_big = 1,
    h_deep = 1, h_train3 = 180, h_boost3 = 3, h_place = 1, h_sell3 = 3, h_snow100 = 100,
    d_catch10 = 10, d_rare = 1, d_huge = 1, d_lure5 = 5, d_events2 = 2, d_zones3 = 3, d_index = 1,
    d_play30 = 1800, d_train10 = 600, d_hourly4 = 4, d_gift = 1 }

local State = {
    Fish = false, Skip = true, Rarity = {},
    EquipBest = false,
    Gym = false, Rod = false, Train = false,
    BuyLure = false, Lure = {}, Stock = 3, LureOn = false,
    Cod = false, Santa = false,
    AntiAFK = true,
}
for _, r in ipairs(RARITIES) do State.Rarity[r] = true end

local Conns = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    Conns[#Conns + 1] = c
    return c
end

-- ============================================================
-- UI basics : pure black, white bold italic
-- ============================================================
local BLACK = Color3.fromRGB(0, 0, 0)
local WHITE = Color3.fromRGB(255, 255, 255)
local SOFT = Color3.fromRGB(10, 10, 10)

local FONTS = {}
pcall(function()
    local family = "rbxasset://fonts/families/Montserrat.json"
    FONTS.heavy = Font.new(family, Enum.FontWeight.ExtraBold, Enum.FontStyle.Italic)
    FONTS.bold = Font.new(family, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
    FONTS.soft = Font.new(family, Enum.FontWeight.SemiBold, Enum.FontStyle.Italic)
end)

local function new(class, props, children)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, child in ipairs(children or {}) do child.Parent = o end
    if parent then o.Parent = parent end
    return o
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end

local function stroke(transparency, thickness)
    return new("UIStroke", {
        Color = WHITE, Thickness = thickness or 1, Transparency = transparency,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function frame(props, children)
    props.BorderSizePixel = 0
    props.BackgroundColor3 = props.BackgroundColor3 or BLACK
    return new("Frame", props, children)
end

local function textObject(class, props, weight, children)
    props.BorderSizePixel = 0
    props.TextColor3 = props.TextColor3 or WHITE
    props.TextSize = props.TextSize or 12
    local o = new(class, props, children)
    if not (FONTS[weight] and pcall(function() o.FontFace = FONTS[weight] end)) then
        o.Font = Enum.Font.GothamBlack
    end
    return o
end

local function label(props, weight)
    props.BackgroundTransparency = 1
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return textObject("TextLabel", props, weight or "bold")
end

local function button(props, weight, children)
    props.AutoButtonColor = false
    props.Text = props.Text or ""
    props.BackgroundColor3 = props.BackgroundColor3 or BLACK
    return textObject("TextButton", props, weight or "bold", children)
end

local function tween(obj, time, props, style)
    TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end

local function guiParent()
    local ok, p = pcall(function() return gethui and gethui() end)
    if ok and typeof(p) == "Instance" then return p end
    local ok2, core = pcall(function()
        local c = game:GetService("CoreGui")
        local test = Instance.new("Folder")
        test.Parent = c
        test:Destroy()
        return c
    end)
    if ok2 then return core end
    return LP:WaitForChild("PlayerGui")
end

local Gui = new("ScreenGui", {
    Name = "iWiseeHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end
Gui.Parent = guiParent()

genv.IWISEE_UNLOAD = function()
    genv.IWISEE_RUN = (genv.IWISEE_RUN or 0) + 1
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
    pcall(function() Gui:Destroy() end)
end

local function uiScale()
    local cam = workspace.CurrentCamera
    local v = cam and cam.ViewportSize or Vector2.new(800, 450)
    return math.clamp(math.min(v.X / 600, v.Y / 390), 0.5, 1.1)
end

local function draggable(handle, target, onTap)
    local dragging, moved, input, startInput, startPos = false, false, nil, nil, nil
    connect(handle.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, input = true, false, i
            startInput, startPos = i.Position, target.Position
        end
    end)
    connect(UIS.InputChanged, function(i)
        if not dragging then return end
        if i == input or (input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - startInput
            if d.Magnitude > 8 then moved = true end
            if moved then
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    connect(UIS.InputEnded, function(i)
        if dragging and (i == input or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if not moved and onTap then onTap() end
        end
    end)
end

-- ============================================================
-- Loading screen
-- ============================================================
local function createLoading()
    local overlay = frame({ Size = UDim2.fromScale(1, 1), Active = true, ZIndex = 100, Parent = Gui })
    local box = frame({
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(340, 130), BackgroundTransparency = 1, Parent = overlay,
    })
    local scale = new("UIScale", { Scale = uiScale() * 0.92, Parent = box })
    tween(scale, 0.9, { Scale = uiScale() })
    local title = label({
        Size = UDim2.new(1, 0, 0, 48), Text = "iWiseeHUB", TextSize = 42, TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = box,
    }, "heavy")
    tween(title, 0.8, { TextTransparency = 0 })
    label({
        Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 16), Text = "D E E P   I C E   F I S H I N G",
        TextSize = 10, TextTransparency = 0.45, TextXAlignment = Enum.TextXAlignment.Center, Parent = box,
    }, "soft")
    local bar = frame({
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 92),
        Size = UDim2.fromOffset(220, 2), BackgroundColor3 = WHITE, BackgroundTransparency = 0.86, Parent = box,
    })
    local fill = frame({ Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, Parent = bar })
    local status = label({
        Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 14), Text = "Starting",
        TextSize = 10, TextTransparency = 0.5, TextXAlignment = Enum.TextXAlignment.Center, Parent = box,
    }, "soft")

    local api = {}
    function api.set(progress, text)
        status.Text = text
        tween(fill, 0.45, { Size = UDim2.fromScale(progress, 1) })
    end
    function api.close()
        for _, d in ipairs(box:GetDescendants()) do
            if d:IsA("TextLabel") then tween(d, 0.35, { TextTransparency = 1 }) end
            if d:IsA("Frame") then tween(d, 0.35, { BackgroundTransparency = 1 }) end
        end
        tween(overlay, 0.5, { BackgroundTransparency = 1 })
        task.wait(0.52)
        overlay:Destroy()
    end
    return api
end

local loading = createLoading()
loading.set(0.2, "Building interface")
task.wait(0.55)

-- ============================================================
-- Game modules and remotes
-- ============================================================
loading.set(0.5, "Reading game data")
local Remotes = RS:WaitForChild("Remotes", 10)

local function remote(name)
    Remotes = Remotes or RS:FindFirstChild("Remotes")
    return Remotes and Remotes:FindFirstChild(name)
end

local function gameModule(name)
    local ok, result = pcall(function()
        return require(RS:WaitForChild("Shared", 5):FindFirstChild(name))
    end)
    if ok and type(result) == "table" then return result end
    return nil
end

-- copy of the game's fish table, used when the executor cannot read game modules
local function builtinFish()
    -- one row per zone : rarity of each fish (hex digit = rarity number), then fish ids
    local pools = {
        { "11122233", "Minnow,Bluegill,StoneLoach,YellowPerch,BrookStickleback,RustCrayfish,RainbowTrout,SunriseKoi" },
        { "11222334", "ReedPipefish,DuckweedClam,CommonCarp,Catfish,CucumberPike,FernSeahorse,LotusBetta,LeafySeadragon" },
        { "12223344", "SnowcapSmelt,FrostScallop,IceCod,GlacierPuffer,ShardUrchin,TundraNarwhal,CrystalMarlin,IcebreakerSturgeon" },
        { "22233445", "BarnacleBlenny,CopperNautilus,CompassFlounder,SailfinTang,RudderRemora,CutlassBarracuda,DoubloonHermit,GhostLionfish" },
        { "22334455", "ClayAxolotl,PepperMantisShrimp,SulfurBarb,SteamManatee,VentWormColony,GeyserTuna,EmberOctopus,VolcanicPiranha" },
        { "23344556", "ShadowHatchetfish,InkCuttlefish,GloomEel,CandleGulper,GlassSiphonophore,TrenchIsopod,PhantomGoblinShark,AbyssalCrownStar" },
        { "34455667", "PrismFlyingfish,NorthernOrca,SkyButterflyfish,CompassJelly,VeilfinAngel,TwilightSailfish,BorealManta,AuroraIchthyosaur" },
        { "44566778", "SporeBoxfish,MossFrogfish,ButtonAnemone,MorelSeaPen,DewdropNudibranch,FairyVampireSquid,ToadstoolHorseshoeCrab,MyceliumCoelacanth" },
        { "56677889", "MarbleFilefish,MosaicPeacockBass,JadeSeaTurtle,TempleLungfish,RelicDunkleosteus,SapphireGiantClam,PalacePlesiosaur,TridentSwordfish" },
        { "6778899A", "AshChimaera,IvorySabertooth,FossilAmmonite,MossbackPlacodus,WraithFrillShark,CinderMosasaur,BoneHydra,ElderLeedsichthys" },
        { "78899AAB", "TinPineconeFish,RivetTripodfish,WireSpiderCrab,CircuitTorpedoRay,RotorHelicoprion,PulseSawfish,TitanSpermWhale,NeonHammerhead" },
        { "8899AAAB", "CoalDragonet,BasaltGrouper,MoltenClownfish,ScoriaEurypterid,ForgeLobster,ObsidianChiton,InfernoOarfish,SolarFangtooth" },
        { "899AAABB", "MoonOpah,CometThresher,MeteorMola,LunarSeaAngel,OrbitCombJelly,NovaWhaleShark,QuasarPliosaur,CosmicWhalefish" },
        { "99AAABBC", "CrystalKingCrab,PearlSeaCucumber,SirenFeatherStar,AbyssalMegalodon,DreadAngler,RiftKraken,MaelstromJormungandr,WorldEater" },
        { "AAAAAABBBBBCCCCC", "Venomspine,Carapex,Magmaw,Thundermaul,Bloodspear,Gloomcrown,Dreadfin,Coilhorror,Voidwing,Riftreaper,Frostwarden,Bastionback,Lanternwyrm,Gravehulk,Tidetyrant,Trihydra" },
        { "AAAAAABBBBBCCCCC", "RiftRaptor,PrismJavelin,Bladeveil,Ghostplume,HexConch,Longwire,Nightbell,Nullwing,Deathcoil,Hookmantle,Faultline,Deadlock,RiftBaleen,PhaseWyrm,Hollowtide,Cataclysm" },
        { "AAAAAABBBBBCCCCC", "SoulSkull,Hellpike,Chainjaw,Gravebat,ShackleCrab,SoulLantern,Hellhound,SpineSerpent,Executioner,Warhorn,SoulReaper,Hellwing,AbyssKnight,IronLeviathan,Gatekeeper,DemonKing" },
    }
    local edges = { 0, 100, 250, 450, 700, 1000, 1350, 1750, 2100, 2500, 2900, 3300, 3700, 4150, 4600, 5100, 5650, 6200 }
    local gates = { 0, 25, 750, 3000, 15000, 50000, 200000, 700000, 2.5e6, 1e7, 4.2e7, 1.75e8, 7.2e8, 3e9, 1.5e10, 7.5e10, 3.75e11 }
    local data = { Fish = {}, BIOMES = {} }
    for z = 1, #gates do data.BIOMES[z] = { from = edges[z], to = edges[z + 1], gate = gates[z] } end
    for _, pool in ipairs(pools) do
        local i = 0
        for id in pool[2]:gmatch("[^,]+") do
            i = i + 1
            data.Fish[id] = { name = id, rarity = RARITIES[tonumber(pool[1]:sub(i, i), 16)] }
        end
    end
    for _, id in ipairs({ "Grimjaw", "Nightmaw", "Doomwyrm", "Shipbreaker", "GingerbreadPike",
        "CandyCaneEel", "SantaWhale", "ReindeerFish", "Frostmaw", "GiantShadow" }) do
        data.Fish[id] = { name = id, rarity = "Limited" }
    end
    function data.studs(depth)
        local zone = 1
        for z, b in ipairs(data.BIOMES) do
            if b.gate <= depth and (z < 17 or workspace:GetAttribute("OpenTheUnderworld") == true) then zone = z end
        end
        local b = data.BIOMES[zone]
        local nextGate = data.BIOMES[zone + 1] and data.BIOMES[zone + 1].gate or gates[#gates] * 5
        local low = zone == 1 and 50 or b.from + 51
        local high = zone == #gates and 6155 or b.to - 45
        return low + (high - low) * math.clamp((depth - b.gate) / (nextGate - b.gate), 0, 1)
    end
    return data
end

local Fish = gameModule("FishConfig")
if not (Fish and Fish.Fish and Fish.BIOMES and Fish.studs) then Fish = builtinFish() end
local Captain = gameModule("CaptainConfig")
local Xmas = gameModule("ChristmasConfig")
task.wait(0.55)
loading.set(0.85, "Connecting features")
task.wait(0.55)
if not alive() then return end

local function attr(name) return LP:GetAttribute(name) end
local function cash() return attr("Cash") or 0 end

local function short(n)
    local units = { "", "K", "M", "B", "T", "Qa", "Qi" }
    local i = 1
    while n >= 1000 and i < #units do n = n / 1000 i = i + 1 end
    if i == 1 then return tostring(math.floor(n)) end
    return (string.format("%.1f", n):gsub("%.0$", "")) .. units[i]
end

local function rootPart()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function baseFrame()
    local n = attr("Base")
    if not n then return nil end
    return CFrame.Angles(0, -(n - 1) * math.pi / 3, 0)
end

local function teleport(cf)
    local root = rootPart()
    if not root then return end
    root.CFrame = cf
    pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
end

-- ============================================================
-- Window
-- ============================================================
local toastHolder
local lastToast = {}
local function toast(title, message, key, cooldown)
    if not alive() or not toastHolder then return end
    key = key or (title .. message)
    if lastToast[key] and os.clock() - lastToast[key] < (cooldown or 8) then return end
    lastToast[key] = os.clock()
    local card = frame({ Size = UDim2.fromOffset(230, 48), Parent = toastHolder }, { corner(10), stroke(0.75) })
    label({ Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -20, 0, 15), Text = title, TextSize = 12, Parent = card }, "heavy")
    label({
        Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -20, 0, 18), Text = message, TextSize = 10,
        TextTransparency = 0.35, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
    }, "soft")
    task.delay(3.5, function() pcall(function() card:Destroy() end) end)
end

local window = frame({
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(540, 340), Active = true, Visible = false, Parent = Gui,
}, { corner(14), stroke(0.78) })
local windowScale = new("UIScale", { Scale = uiScale(), Parent = window })
pcall(function()
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
        windowScale.Scale = uiScale()
    end)
end)

local top = frame({ Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true, Parent = window })
label({ Position = UDim2.fromOffset(18, 8), Size = UDim2.fromOffset(200, 20), Text = "iWiseeHUB", TextSize = 18, Parent = top }, "heavy")
label({
    Position = UDim2.fromOffset(19, 28), Size = UDim2.fromOffset(220, 12), Text = "DEEP ICE FISHING",
    TextSize = 9, TextTransparency = 0.5, Parent = top,
}, "soft")
draggable(top, window)
frame({ Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, Parent = window })

local minButton = button({
    Position = UDim2.new(1, -74, 0, 10), Size = UDim2.fromOffset(28, 26), Text = "—", Parent = top,
}, "bold", { corner(7), stroke(0.8) })
local closeButton = button({
    Position = UDim2.new(1, -40, 0, 10), Size = UDim2.fromOffset(28, 26), Text = "×", TextSize = 16, Parent = top,
}, "bold", { corner(7), stroke(0.8) })

local floating = button({
    Position = UDim2.new(0, 14, 0.4, 0), Size = UDim2.fromOffset(48, 48), Text = "iW", TextSize = 17,
    Visible = false, Parent = Gui,
}, "heavy", { corner(24), stroke(0.35, 1.5) })

local function setVisible(on)
    window.Visible = on
    floating.Visible = not on
    if on then
        windowScale.Scale = uiScale() * 0.94
        tween(windowScale, 0.35, { Scale = uiScale() })
    end
end
connect(minButton.Activated, function() setVisible(false) end)
draggable(floating, floating, function() setVisible(true) end)
connect(UIS.InputBegan, function(i, processed)
    if not processed and i.KeyCode == Enum.KeyCode.RightShift then setVisible(not window.Visible) end
end)

local closeArmed = 0
connect(closeButton.Activated, function()
    if os.clock() - closeArmed < 3 then
        genv.IWISEE_UNLOAD()
    else
        closeArmed = os.clock()
        toast("Close hub?", "Press × again to unload.", "close", 1)
    end
end)

toastHolder = frame({
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 60), Size = UDim2.fromOffset(230, 300),
    BackgroundTransparency = 1, Parent = Gui,
})
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = toastHolder })

local side = frame({ Position = UDim2.fromOffset(0, 47), Size = UDim2.new(0, 122, 1, -79), BackgroundTransparency = 1, Parent = window })
frame({ Position = UDim2.fromOffset(122, 47), Size = UDim2.new(0, 1, 1, -79), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, Parent = window })
frame({ Position = UDim2.new(0, 0, 1, -32), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, Parent = window })
local statusLabel = label({
    Position = UDim2.new(0, 18, 1, -26), Size = UDim2.new(1, -190, 0, 20), Text = "Ready", TextSize = 11,
    TextTruncate = Enum.TextTruncate.AtEnd, Parent = window,
}, "soft")
local countLabel = label({
    Position = UDim2.new(1, -166, 1, -26), Size = UDim2.fromOffset(150, 20), Text = "CAUGHT  0", TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right, Parent = window,
}, "heavy")

local function setStatus(text)
    if statusLabel.Text ~= text then statusLabel.Text = text end
end

local tabs, order = {}, 0
local function nextOrder() order = order + 1 return order end

local function selectTab(name)
    for n, t in pairs(tabs) do
        local on = n == name
        t.page.Visible = on
        t.mark.Visible = on
        t.button.TextTransparency = on and 0 or 0.55
    end
end

local tabCount = 0
local function addTab(name)
    local b = button({
        Position = UDim2.fromOffset(0, 10 + tabCount * 36), Size = UDim2.new(1, 0, 0, 30), Text = name,
        TextSize = 11, BackgroundTransparency = 1, Parent = side,
    }, "heavy")
    local mark = frame({ Position = UDim2.fromOffset(0, 7), Size = UDim2.fromOffset(2, 16), BackgroundColor3 = WHITE, Parent = b })
    local page = new("ScrollingFrame", {
        Position = UDim2.fromOffset(134, 54), Size = UDim2.new(1, -146, 1, -92), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = WHITE,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = window,
    })
    new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
    new("UIPadding", {
        PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 8), Parent = page,
    })
    tabs[name] = { button = b, mark = mark, page = page }
    tabCount = tabCount + 1
    connect(b.Activated, function() selectTab(name) end)
    return page
end

local function addCard(page, height)
    return frame({ Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = SOFT, LayoutOrder = nextOrder(), Parent = page },
        { corner(10), stroke(0.88) })
end

local function addToggle(page, title, desc, key, onChange)
    local card = addCard(page, 50)
    label({ Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -76, 0, 16), Text = title, TextSize = 12, Parent = card }, "heavy")
    label({
        Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -76, 0, 14), Text = desc, TextSize = 10,
        TextTransparency = 0.5, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
    }, "soft")
    local pill = frame({ Position = UDim2.new(1, -52, 0.5, -10), Size = UDim2.fromOffset(38, 20), Parent = card },
        { corner(10), stroke(0.6) })
    local knob = frame({ Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = WHITE, Parent = pill },
        { corner(7) })
    local hit = button({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = card })
    local function paint()
        local on = State[key]
        tween(pill, 0.18, { BackgroundColor3 = on and WHITE or BLACK })
        tween(knob, 0.18, { Position = UDim2.fromOffset(on and 21 or 3, 3), BackgroundColor3 = on and BLACK or WHITE })
    end
    connect(hit.Activated, function()
        State[key] = not State[key]
        paint()
        if onChange then onChange(State[key]) end
    end)
    paint()
end

local function addChips(page, title, items, selected)
    local rows = math.ceil(#items / 4)
    local card = addCard(page, 40 + rows * 30)
    label({ Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -130, 0, 16), Text = title, TextSize = 12, Parent = card }, "heavy")
    local holder = frame({ Position = UDim2.fromOffset(12, 34), Size = UDim2.new(1, -24, 0, rows * 30), BackgroundTransparency = 1, Parent = card })
    local paints = {}
    local width = 1 / 4
    for i, item in ipairs(items) do
        local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
        local chip = button({
            Position = UDim2.new(col * width, 2, 0, row * 30), Size = UDim2.new(width, -4, 0, 25),
            Text = item, TextSize = 10, Parent = holder,
        }, "bold", { corner(7), stroke(0.75) })
        local function paint()
            chip.BackgroundColor3 = selected[item] and WHITE or BLACK
            chip.TextColor3 = selected[item] and BLACK or WHITE
        end
        connect(chip.Activated, function()
            selected[item] = not selected[item]
            paint()
        end)
        paint()
        paints[#paints + 1] = paint
    end
    local function setAll(value)
        for _, item in ipairs(items) do selected[item] = value end
        for _, p in ipairs(paints) do p() end
    end
    local all = button({ Position = UDim2.new(1, -112, 0, 7), Size = UDim2.fromOffset(46, 20), Text = "ALL", TextSize = 9, Parent = card },
        "heavy", { corner(6), stroke(0.75) })
    local none = button({ Position = UDim2.new(1, -60, 0, 7), Size = UDim2.fromOffset(46, 20), Text = "NONE", TextSize = 9, Parent = card },
        "heavy", { corner(6), stroke(0.75) })
    connect(all.Activated, function() setAll(true) end)
    connect(none.Activated, function() setAll(false) end)
end

local function addStepper(page, title, key, min, max)
    local card = addCard(page, 38)
    label({ Position = UDim2.fromOffset(14, 11), Size = UDim2.new(1, -130, 0, 16), Text = title, TextSize = 12, Parent = card }, "heavy")
    local value = label({
        Position = UDim2.new(1, -78, 0, 11), Size = UDim2.fromOffset(34, 16), Text = tostring(State[key]), TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = card,
    }, "heavy")
    local minus = button({ Position = UDim2.new(1, -108, 0, 8), Size = UDim2.fromOffset(26, 22), Text = "-", TextSize = 14, Parent = card },
        "heavy", { corner(6), stroke(0.75) })
    local plus = button({ Position = UDim2.new(1, -40, 0, 8), Size = UDim2.fromOffset(26, 22), Text = "+", TextSize = 14, Parent = card },
        "heavy", { corner(6), stroke(0.75) })
    local function step(d)
        State[key] = math.clamp(State[key] + d, min, max)
        value.Text = tostring(State[key])
    end
    connect(minus.Activated, function() step(-1) end)
    connect(plus.Activated, function() step(1) end)
end

local function addButton(page, title, callback)
    local b = button({ Size = UDim2.new(1, 0, 0, 34), Text = title, TextSize = 11, BackgroundColor3 = SOFT,
        LayoutOrder = nextOrder(), Parent = page }, "heavy", { corner(10), stroke(0.75) })
    connect(b.Activated, callback)
    return b
end

local function addInfo(page, height)
    local card = addCard(page, height)
    return label({
        Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -24, 1, -14), Text = "", TextSize = 10,
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 0.2, Parent = card,
    }, "soft")
end

local fishingPage = addTab("FISHING")
local upgradePage = addTab("UPGRADES")
local lurePage = addTab("LURES")
local questPage = addTab("QUESTS")
local settingPage = addTab("SETTINGS")

addToggle(fishingPage, "Auto Fishing", "Casts, moves the hook and catches for you", "Fish")
addChips(fishingPage, "Target Rarity", RARITIES, State.Rarity)
addToggle(fishingPage, "Skip Animation", "Fast-forwards the reveal after a catch", "Skip")
addToggle(fishingPage, "Auto Equip Best Fish", "Puts your best fish in the base", "EquipBest")

addToggle(upgradePage, "Auto Buy Gym", "Upgrades your gym when you can afford it", "Gym")
addToggle(upgradePage, "Auto Buy Next Rod", "Buys the next rod in order", "Rod")
addToggle(upgradePage, "Auto Train Bonus", "Taps the 2x bubble while you train", "Train")
local upgradeInfo = addInfo(upgradePage, 66)

addChips(lurePage, "Lures To Buy", LURES, State.Lure)
addStepper(lurePage, "Keep in stock", "Stock", 1, 5)
addToggle(lurePage, "Auto Buy Lure", "Restocks the selected lures", "BuyLure")
addToggle(lurePage, "Auto Lure On", "Equips a lure and keeps it switched on", "LureOn")
local lureInfo = addInfo(lurePage, 48)

addToggle(questPage, "Auto Quest Captain Cod", "Accepts, targets and hands in quests", "Cod")
local codInfo = addInfo(questPage, 48)
addToggle(questPage, "Auto Event Santa", "Santa gifts, present fish, event quests", "Santa")

addToggle(settingPage, "Anti AFK", "Prevents the idle kick", "AntiAFK")
local settingInfo = addInfo(settingPage, 66)
settingInfo.Text = "RightShift (PC) or the round iW button (mobile) shows the hub again.\nPress × twice to unload everything."

-- ============================================================
-- Errands : short jobs that need the player to be idle
-- ============================================================
local session = nil
local errands, errandQueued, errandRunning = {}, {}, false

local function queueErrand(key, fn)
    if errandQueued[key] then return end
    errandQueued[key] = true
    errands[#errands + 1] = { key = key, fn = fn }
end

task.spawn(function()
    while alive() do
        if #errands > 0 and not session and not attr("Fishing") and not attr("Training") then
            local job = table.remove(errands, 1)
            errandRunning = true
            local ok, err = pcall(job.fn)
            if not ok then warn("[iWiseeHUB] " .. tostring(err)) end
            errandRunning = false
            errandQueued[job.key] = nil
        end
        task.wait(0.25)
    end
end)

-- ============================================================
-- Captain Cod
-- ============================================================
local CHAPTER_FALLBACK = {
    { need = { stat = "catch", n = 3 } }, { need = { stat = "catch", n = 3, zone = 2 } },
    { need = { stat = "rare", n = 1, zone = 3 } }, { need = { stat = "catch", n = 5, zone = 4 } },
    { need = { stat = "huge", n = 1, zone = 5 } }, { need = { stat = "event", n = 3, zone = 6 } },
    { need = { stat = "shadow", n = 1, zone = 7 } },
}
local CHAPTERS = (Captain and Captain.CHAPTERS) or CHAPTER_FALLBACK

local function codQuest()
    local chapter = attr("CodChapter") or 0
    return CHAPTERS[chapter], chapter
end

local function reach()
    local depth, cap = attr("Depth") or 0, attr("DepthCap") or 0
    if cap > 0 and cap < depth then return cap end
    return depth
end

-- the quest the hook should work on right now (nil when none)
local function activeQuest()
    if not State.Cod or (attr("Tut") or 0) ~= 0 or attr("CodAccepted") ~= true then return nil end
    local quest = codQuest()
    if not quest or (attr("CodProgress") or 0) >= quest.need.n then return nil end
    local zone = quest.need.zone
    if zone and Fish and Fish.BIOMES and Fish.BIOMES[zone] and Fish.BIOMES[zone].gate > reach() then
        return nil
    end
    return quest.need
end

local nextCod = 0
local function codStep()
    local quest, chapter = codQuest()
    if not quest then
        codInfo.Text = chapter > #CHAPTERS and "All Captain Cod chapters are finished." or "Waiting for quest data."
        return
    end
    if (attr("Tut") or 0) ~= 0 then
        codInfo.Text = "Finish the tutorial first."
        return
    end
    local progress, need = attr("CodProgress") or 0, quest.need.n
    local accepted = attr("CodAccepted") == true
    local goal = quest.goal or (quest.need.stat .. " x" .. need)
    codInfo.Text = "Chapter " .. chapter .. ": " .. goal .. "\n" ..
        (accepted and ("Progress " .. progress .. " / " .. need) or "Not accepted yet")
    if accepted and progress < need then
        if quest.need.zone and not activeQuest() then
            codInfo.Text = codInfo.Text .. "  -  train more, zone too deep"
        elseif not State.Fish then
            codInfo.Text = codInfo.Text .. "  -  turn on Auto Fishing"
        end
    end
    if os.clock() < nextCod then return end
    local captain = remote("Captain")
    if not captain then return end
    if not accepted then
        nextCod = os.clock() + 6
        captain:InvokeServer("Talk")
    elseif progress >= need then
        nextCod = os.clock() + 6
        if captain:InvokeServer("HandIn") then
            toast("Captain Cod", "Chapter " .. chapter .. " complete", "cod" .. chapter)
            task.wait(1)
            captain:InvokeServer("Talk")
        end
    end
end

-- ============================================================
-- Fishing
-- ============================================================
local HALF, MIN_STUDS, HOOK_WINDOW, HOOK_SPEED = 167, 50, 40, 150
local caught, nextCast, staleSince, patrolDown = 0, 0, nil, true
local equipRequested = false

local function fishData(id)
    return Fish and Fish.Fish and Fish.Fish[id]
end

local function rarityRank(rarity)
    for i, r in ipairs(RARITIES) do if r == rarity then return i end end
    return 0
end

local function santaMovie()
    local playerGui = LP:FindFirstChild("PlayerGui")
    return playerGui ~= nil and playerGui:FindFirstChild("SantaMovie") ~= nil
end

local function progressOf(rec, now)
    local p = (now - rec.t0) / rec.dur
    if rec.stop then p = math.min(p, rec.stop) end
    return p
end

local function fishScore(rec, quest)
    if State.Santa and rec.f == "PresentFish" then return 100 end
    local info = fishData(rec.f)
    local rarity = rec.f == "PresentFish" and "Limited" or (info and info.rarity)
    local rank = rarity and rarityRank(rarity) or 0
    if quest then
        if quest.zone and Fish and Fish.BIOMES and Fish.BIOMES[quest.zone] then
            local zone = Fish.BIOMES[quest.zone]
            if rec.y < zone.from or rec.y >= zone.to then return nil end
        end
        if quest.stat == "rare" and rank < 3 then return nil end
        return 50 + rank
    end
    if rarity and State.Rarity[rarity] then return rank end
    return nil
end

local function depthRange(quest)
    local max = session.start
    if Fish and Fish.studs then
        local ok, value = pcall(Fish.studs, reach())
        if ok and type(value) == "number" then max = math.max(max, value) end
    end
    local min = MIN_STUDS
    if quest and quest.zone and Fish and Fish.BIOMES and Fish.BIOMES[quest.zone] then
        local zone = Fish.BIOMES[quest.zone]
        min = math.max(min, zone.from + 10)
        max = math.min(max, zone.to - 10)
        if max < min then max = min end
    else
        min = math.max(min, max - 260)
    end
    return min, max
end

local function moveHook(goal, dt)
    local diff = goal - session.studs
    local step = math.min(math.abs(diff), HOOK_SPEED * dt)
    session.studs = session.studs + (diff < 0 and -step or step)
    if math.abs(session.studs - session.sent) > 0.02 then
        session.sent = session.studs
        remote("Fishing"):FireServer("Move", session.studs)
    end
end

local function pickTarget(now, quest, deepest)
    local best, bestScore
    for id, rec in pairs(session.fish) do
        local p = progressOf(rec, now)
        if p > 1.02 or (rec.stop and p >= rec.stop and rec.stop >= 1) then
            session.fish[id] = nil
        elseif (session.tries[id] or 0) < 3 and p < 0.86 and rec.y <= deepest + HOOK_WINDOW and rec.y >= MIN_STUDS - HOOK_WINDOW then
            local score = fishScore(rec, quest)
            local travel = math.max(math.abs(rec.y - session.studs) - HOOK_WINDOW, 0) / HOOK_SPEED
            if score and travel < (0.86 - p) * rec.dur then
                score = score * 100000 - math.abs(rec.y - session.studs)
                if not bestScore or score > bestScore then best, bestScore = rec, score end
            end
        end
    end
    return best
end

local skipWarned = false
local function pressSkip()
    local ok = pcall(function()
        local input = game:GetService("VirtualInputManager")
        input:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        input:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end)
    if not ok and not skipWarned then
        skipWarned = true
        toast("Skip", "Not supported on this executor.", "skip", 60)
    end
end

local function fishingStep(dt)
    local fishing = remote("Fishing")
    if not fishing then setStatus("Fishing remote not found") return end
    local now = os.clock()
    if session and now - session.born > 150 then session = nil end

    if not session then
        if attr("Training") then setStatus("Paused while you are training") return end
        if errandRunning or #errands > 0 then setStatus("Running a quick task") return end
        if santaMovie() then setStatus("Santa gift is opening") return end
        local state = attr("Fishing")
        if state then
            staleSince = staleSince or now
            setStatus("Waiting for the current cast")
            if now - staleSince > 15 and state ~= "film" and state ~= "luck" and state ~= "reel" then
                staleSince = now
                fishing:FireServer("Leave")
            end
            return
        end
        staleSince = nil
        if now < nextCast then return end
        if not attr("ProfileReady") then setStatus("Waiting for your save") return end
        local base, root = baseFrame(), rootPart()
        if not base or not root then setStatus("Waiting for your base") return end
        local hole = base * Vector3.new(0, 0.5, -98)
        local offset = root.Position - hole
        if math.sqrt(offset.X * offset.X + offset.Z * offset.Z) > 15 then
            local stand = base * Vector3.new(0, 3.2, -108.2)
            teleport(CFrame.lookAt(stand, Vector3.new(hole.X, stand.Y, hole.Z)))
            task.wait(0.5)
        end
        nextCast = os.clock() + 4
        setStatus("Casting")
        fishing:FireServer("Cast")
        return
    end

    if session.hooked then
        setStatus("Reeling in " .. session.name)
        if State.Skip and now - session.hookedAt > 1 and now >= session.nextSkip then
            session.nextSkip = now + 0.3
            pressSkip()
        end
        if now - session.hookedAt > 3 and not attr("Fishing") then session = nil end
        return
    end

    local serverNow = workspace:GetServerTimeNow()
    if serverNow < session.t0 + session.dur then setStatus("Diving") return end
    session.since = session.since or now
    local quest = activeQuest()
    local min, max = depthRange(quest)
    local target = pickTarget(serverNow, quest, math.max(max, session.start))
    if target then
        moveHook(math.clamp(target.y, MIN_STUDS, math.max(max, session.start)), dt)
        local p = progressOf(target, serverNow)
        local info = fishData(target.f)
        setStatus("Targeting " .. ((info and info.name) or target.f))
        if math.abs(target.y - session.studs) <= HOOK_WINDOW and p > 0.12 and now - session.lastHook > 0.7 then
            session.lastHook = now
            session.tries[target.id] = (session.tries[target.id] or 0) + 1
            fishing:FireServer("Hook", target.id)
        end
    else
        if session.studs >= max - 1 then patrolDown = false end
        if session.studs <= min + 1 then patrolDown = true end
        moveHook(patrolDown and max or min, dt * 0.6)
        setStatus(quest and "Searching for the quest fish" or "Searching for your rarity")
    end
    if now - session.since > 45 then
        fishing:FireServer("Leave")
        session = nil
        nextCast = now + 2.5
    end
    if session and now - session.since > 6 and not attr("Fishing") then session = nil end
end

local function onFishing(kind, data)
    if kind == "Cast" and type(data) == "table" then
        session = {
            t0 = data.t0, dur = data.dur, studs = data.studs, start = data.studs, sent = data.studs,
            fish = {}, tries = {}, lastHook = 0, nextSkip = 0, born = os.clock(),
        }
    elseif kind == "Fish" and type(data) == "table" then
        if session and not session.hooked then
            for _, rec in pairs(data) do
                if type(rec) == "table" and rec.id and rec.y and rec.t0 and rec.dur and not session.fish[rec.id] then
                    session.fish[rec.id] = rec
                end
            end
        end
    elseif kind == "Hooked" and type(data) == "table" then
        if session then
            local info = fishData(data.fish)
            session.hooked, session.hookedAt, session.fish = true, os.clock(), {}
            session.name = info and (info.name .. " (" .. tostring(info.rarity) .. ")") or tostring(data.fish)
        end
    elseif kind == "Done" or kind == "Left" then
        if session and session.hooked and kind == "Done" then
            caught = caught + 1
            countLabel.Text = "CAUGHT  " .. caught
            equipRequested = true
        end
        session = nil
        nextCast = os.clock() + 1.2
    end
end

-- ============================================================
-- Equip best, gym, rod
-- ============================================================
local function equipBest()
    local pen = remote("PenAction")
    if pen then pen:InvokeServer("equipBest") end
end

local function gymBoard()
    local found
    pcall(function()
        for _, board in ipairs(CollectionService:GetTagged("UpgradeBoard")) do
            if board:GetAttribute("Base") == attr("Base") and board:GetAttribute("Gym") then found = board end
        end
    end)
    return found
end

local gymText, rodText = "Gym: off", "Rod: off"
local nextGym, gymFails = 0, 0
local function gymStep()
    if os.clock() < nextGym then return end
    nextGym = os.clock() + 4
    local shop = remote("Shop")
    if not shop then gymText = "Gym: shop remote not found" return end
    local board = gymBoard()
    local cost = board and board:GetAttribute("Cost")
    if cost and cash() < cost then gymText = "Gym: saving for $" .. short(cost) return end
    gymText = cost and ("Gym: upgrading ($" .. short(cost) .. ")") or "Gym: trying to upgrade"
    shop:FireServer("Upgrade", "gym")
    if not cost then return end
    task.wait(0.8)
    if board:GetAttribute("Cost") ~= cost then gymFails = 0 return end
    -- unchanged: the server probably wants you next to the board
    queueErrand("gym", function()
        local root = rootPart()
        if not root or not board.Parent then return end
        local back = root.CFrame
        local before = board:GetAttribute("Cost")
        teleport(CFrame.new(board.Position + Vector3.new(0, 3, 5)))
        task.wait(0.5)
        shop:FireServer("Upgrade", "gym")
        task.wait(0.8)
        teleport(back)
        if board:GetAttribute("Cost") == before then
            gymFails = gymFails + 1
            if gymFails >= 2 then
                gymFails = 0
                nextGym = os.clock() + 60
                toast("Gym", "Server refused, retrying later.", "gym", 60)
            end
        else
            gymFails = 0
        end
    end)
end

local function highestRod()
    local mask, n = attr("Rods"), 0
    if type(mask) ~= "number" then return nil end
    while mask >= 1 do mask = math.floor(mask / 2) n = n + 1 end
    return math.max(n, 1)
end

local nextRod, rodFails = 0, 0
local function rodStep()
    if os.clock() < nextRod then return end
    nextRod = os.clock() + 4
    local owned = highestRod()
    if not owned then rodText = "Rod: waiting for data" return end
    local index = owned + 1
    if not ROD_PRICES[index] then rodText = "Rod: you own the best rod" return end
    if cash() < ROD_PRICES[index] then
        rodText = "Rod: " .. ROD_NAMES[index] .. " needs $" .. short(ROD_PRICES[index])
        return
    end
    local equip = remote("EquipRod")
    if not equip then rodText = "Rod: remote not found" return end
    rodText = "Rod: buying " .. ROD_NAMES[index]
    equip:FireServer(index)
    task.wait(1.2)
    if highestRod() == owned then
        rodFails = rodFails + 1
        if rodFails >= 2 then
            rodFails = 0
            nextRod = os.clock() + 90
            rodText = "Rod: server refused " .. ROD_NAMES[index]
            toast("Rod", "Could not buy " .. ROD_NAMES[index], "rod", 90)
        end
    else
        rodFails = 0
        toast("New rod", ROD_NAMES[index] .. " Rod", "rod" .. index)
    end
end

-- ============================================================
-- Lures
-- ============================================================
local function lureStock(id)
    local n = attr("Lure_" .. id) or 0
    if (attr("LureOpen_" .. id) or 0) > 0 or (attr("Lure") == id and (attr("LureLeft") or 0) > 0) then n = n + 1 end
    return n
end

local function lurePrice(id)
    local minutes = LURE_MINS[id]
    local base = attr("LureBase") or 0
    return math.max((Xmas and Xmas.LURE_MIN or 250) * minutes, math.floor(base * 60 * minutes))
end

local lureWait = {}
local function buyLureStep()
    local christmas = remote("Christmas")
    if not christmas then lureInfo.Text = "Lure remote not found." return end
    local any = false
    for _, id in ipairs(LURES) do
        if State.Lure[id] then
            any = true
            if lureStock(id) < State.Stock and cash() >= lurePrice(id) and os.clock() >= (lureWait[id] or 0) then
                local ok, message = christmas:InvokeServer("BuyLure", id)
                if ok then
                    lureInfo.Text = "Bought " .. id .. " Lure"
                else
                    lureWait[id] = os.clock() + 30
                    lureInfo.Text = id .. ": " .. tostring(message or "purchase refused")
                end
                return
            end
        end
    end
    if not any then lureInfo.Text = "Select at least one lure to buy." end
end

local nextLure = 0
local function lureOnStep()
    if os.clock() < nextLure then return end
    local christmas = remote("Christmas")
    if not christmas then return end
    local current = attr("Lure")
    if not current or current == "" or (attr("LureLeft") or 0) <= 0 then
        local anySelected = false
        for _, id in ipairs(LURES) do if State.Lure[id] then anySelected = true end end
        for i = #LURES, 1, -1 do
            local id = LURES[i]
            if (not anySelected or State.Lure[id]) and lureStock(id) > 0 then
                nextLure = os.clock() + 4
                christmas:InvokeServer("Equip", id)
                task.wait(0.5)
                if attr("LureOff") == true then christmas:InvokeServer("LureOn", true) end
                return
            end
        end
    elseif attr("LureOff") == true then
        nextLure = os.clock() + 4
        christmas:InvokeServer("LureOn", true)
    end
end

-- ============================================================
-- Santa event
-- ============================================================
local santaPrompt = nil
connect(PromptService.PromptShown, function(prompt)
    if prompt.Name == "OpenSanta" then santaPrompt = prompt end
end)

local function promptDistance(prompt)
    local root, holder = rootPart(), prompt and prompt.Parent
    if not root or not holder then return nil end
    local ok, position = pcall(function()
        if holder:IsA("Attachment") then return holder.WorldPosition end
        if holder:IsA("BasePart") then return holder.Position end
        return holder:GetPivot().Position
    end)
    if not ok or not position then return nil end
    return (position - root.Position).Magnitude
end

-- the gift prompt next to the player (other bases have their own prompts)
local function nearestSanta()
    local best, bestDistance = nil, 20
    local shownDistance = promptDistance(santaPrompt)
    if shownDistance and shownDistance < bestDistance then return santaPrompt end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "OpenSanta" and d:IsA("ProximityPrompt") and d.Enabled then
            local distance = promptDistance(d)
            if distance and distance < bestDistance then best, bestDistance = d, distance end
        end
    end
    return best
end

local function claimQuests()
    local christmas = remote("Christmas")
    local raw = attr("Quests")
    if not christmas or type(raw) ~= "string" then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or type(data) ~= "table" then return end
    for _, kind in ipairs({ "hourly", "daily" }) do
        local set = data[kind]
        if type(set) == "table" and type(set.ids) == "table" then
            for i, id in ipairs(set.ids) do
                local known = Xmas and Xmas.questById and Xmas.questById[id]
                local goal = (known and known.goal) or QUEST_GOALS[id]
                local done = set.done and set.done[i]
                if goal and not done and set.n and (set.n[i] or 0) >= goal then
                    if christmas:InvokeServer("Claim", kind .. "|" .. i) then
                        toast("Quest claimed", (kind == "hourly" and "Hourly" or "Daily") .. " reward", kind .. i)
                    end
                    task.wait(0.4)
                end
            end
        end
    end
end

local function openGifts()
    local root, base = rootPart(), baseFrame()
    if not root or not base then return end
    local back = root.CFrame
    for index, x in ipairs({ -6, 6 }) do
        if attr("SantaGift" .. index) and alive() then
            teleport(CFrame.new(base * Vector3.new(x, 3.2, -119)))
            task.wait(0.9)
            local prompt = nearestSanta()
            if prompt and prompt.Parent then
                if fireproximityprompt then
                    fireproximityprompt(prompt)
                else
                    pcall(function()
                        prompt:InputHoldBegin()
                        task.wait((prompt.HoldDuration or 0) + 0.1)
                        prompt:InputHoldEnd()
                    end)
                end
                task.wait(4)
                local started = os.clock()
                while santaMovie() and os.clock() - started < 20 and alive() do task.wait(0.5) end
            end
        end
    end
    teleport(back)
end

local nextGift = 0
local function santaStep()
    claimQuests()
    if (attr("SantaGift1") or attr("SantaGift2")) and os.clock() >= nextGift then
        nextGift = os.clock() + 45
        queueErrand("gift", openGifts)
    end
end

-- ============================================================
-- Train bonus
-- ============================================================
local trainSince, lateButtons, tapped, trainTaps, trainLog = nil, {}, {}, 0, {}

local function lower(s) return string.lower(tostring(s or "")) end

local function trainGui(obj)
    local node = obj
    while node do
        if node:IsA("ScreenGui") then
            local n = lower(node.Name)
            return n:find("train") ~= nil or n:find("bubble") ~= nil or n:find("boost") ~= nil, node
        end
        node = node.Parent
    end
    return false, nil
end

local function shown(obj)
    local node = obj
    while node and not node:IsA("ScreenGui") do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node = node.Parent
    end
    return node ~= nil and node.Enabled ~= false
end

local BANNED = { "buy", "shop", "pass", "robux", "leave", "stop", "exit", "close", "quit", "cancel", "back", "skip", "money", "cash", "luck" }

local function looksLikeBonus(btn, inTrainGui)
    local text = lower(btn.Name) .. " " .. lower(btn.Parent and btn.Parent.Name)
    if btn:IsA("TextButton") then text = text .. " " .. lower(btn.Text) end
    for _, d in ipairs(btn:GetDescendants()) do
        if d:IsA("TextLabel") then text = text .. " " .. lower(d.Text) end
    end
    for _, word in ipairs(BANNED) do
        if text:find(word, 1, true) then return false end
    end
    if text:find("bubble") or text:find("boost") or text:find("2x") or text:find("x2") then return true end
    return inTrainGui and lateButtons[btn] == true
end

local function tapButton(btn)
    local fired = false
    if firesignal then
        local signal = "Activated"
        if getconnections then
            signal = nil
            for _, name in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
                local ok, list = pcall(getconnections, btn[name])
                if ok and list and #list > 0 then signal = name break end
            end
        end
        if signal then fired = pcall(firesignal, btn[signal]) end
    end
    if not fired then
        pcall(function()
            local input = game:GetService("VirtualInputManager")
            local inset = game:GetService("GuiService"):GetGuiInset()
            local _, screen = trainGui(btn)
            local at = btn.AbsolutePosition + btn.AbsoluteSize / 2
            local y = at.Y + ((screen and screen.IgnoreGuiInset) and 0 or inset.Y)
            input:SendMouseButtonEvent(at.X, y, 0, true, game, 0)
            input:SendMouseButtonEvent(at.X, y, 0, false, game, 0)
        end)
    end
end

local function trainStep()
    local playerGui = LP:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local candidates = {}
    for btn in pairs(lateButtons) do
        if btn.Parent then candidates[btn] = true else lateButtons[btn] = nil tapped[btn] = nil end
    end
    for _, screen in ipairs(playerGui:GetChildren()) do
        if screen:IsA("ScreenGui") and trainGui(screen) then
            for _, d in ipairs(screen:GetDescendants()) do
                if d:IsA("GuiButton") then candidates[d] = true end
            end
        end
    end
    for btn in pairs(candidates) do
        if shown(btn) and (not tapped[btn] or os.clock() - tapped[btn] > 5) then
            local inTrain = trainGui(btn)
            if looksLikeBonus(btn, inTrain) then
                tapped[btn] = os.clock()
                trainTaps = trainTaps + 1
                tapButton(btn)
            end
        end
    end
end

local function watchPlayerGui()
    local playerGui = LP:FindFirstChild("PlayerGui")
    if not playerGui then return end
    connect(playerGui.DescendantAdded, function(d)
        if trainSince and os.clock() - trainSince > 3 and d:IsA("GuiButton") then lateButtons[d] = true end
    end)
end

local function describe(value)
    if type(value) ~= "table" then return tostring(value) end
    local parts = {}
    for k, v in pairs(value) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
    return "{" .. table.concat(parts, ",") .. "}"
end

local function onTraining(kind, value, ...)
    if #trainLog < 40 then trainLog[#trainLog + 1] = describe(kind) .. " | " .. describe(value) end
    if not State.Train then return end
    if lower(kind):find("bubble") then
        local id = type(value) == "number" and value or (type(value) == "table" and value.id)
        local training = remote("Training")
        if id and training then
            task.wait(0.4)
            trainTaps = trainTaps + 1
            training:FireServer("Boost", id)
        end
    end
end

addButton(upgradePage, "COPY TRAINING INFO", function()
    local lines = { "events:" }
    for _, l in ipairs(trainLog) do lines[#lines + 1] = l end
    lines[#lines + 1] = "buttons:"
    local playerGui = LP:FindFirstChild("PlayerGui")
    for _, d in ipairs(playerGui and playerGui:GetDescendants() or {}) do
        if d:IsA("GuiButton") and (trainGui(d) or lateButtons[d]) then
            local path, node = d.Name, d.Parent
            while node and node ~= playerGui do path = node.Name .. "." .. path node = node.Parent end
            lines[#lines + 1] = path .. (shown(d) and " (visible)" or "")
        end
    end
    local copy = setclipboard or toclipboard
    if copy then
        copy(table.concat(lines, "\n"))
        toast("Copied", "Paste it to your scripter.", "copy", 2)
    else
        toast("Copy", "Clipboard is not supported.", "copy", 2)
    end
end)

-- ============================================================
-- Loops
-- ============================================================
local function loop(interval, fn)
    task.spawn(function()
        while alive() do
            local ok, err = pcall(fn, interval)
            if not ok then
                warn("[iWiseeHUB] " .. tostring(err))
                task.wait(2)
            end
            task.wait(interval)
        end
    end)
end

local function connectRemote(name, fn)
    task.spawn(function()
        local r
        while alive() and not r do
            r = remote(name)
            if not r then task.wait(2) end
        end
        if r and alive() then connect(r.OnClientEvent, fn) end
    end)
end
connectRemote("Fishing", onFishing)
connectRemote("Training", onTraining)
watchPlayerGui()

local wasFishing = false
loop(0.1, function(dt)
    if State.Fish then
        wasFishing = true
        fishingStep(dt)
    elseif wasFishing then
        wasFishing = false
        local fishing = remote("Fishing")
        if session and not session.hooked and fishing then fishing:FireServer("Leave") end
        setStatus("Auto Fishing stopped")
    end
end)

loop(0.25, function()
    if attr("Training") then
        if not trainSince then trainSince = os.clock() end
        if State.Train then trainStep() end
    else
        trainSince, lateButtons, tapped = nil, {}, {}
    end
end)

local nextEquip = 0
loop(1, function()
    if State.EquipBest and (os.clock() >= nextEquip or (equipRequested and os.clock() >= nextEquip - 27)) then
        nextEquip = os.clock() + 30
        equipRequested = false
        equipBest()
    end
end)
loop(1, function() if State.Gym then gymStep() else gymText = "Gym: off" end end)
loop(1, function() if State.Rod then rodStep() else rodText = "Rod: off" end end)
loop(1, function()
    upgradeInfo.Text = gymText .. "\n" .. rodText .. "\nTrain bonus taps: " .. trainTaps ..
        (State.Train and not attr("Training") and "  (start training first)" or "")
end)
loop(1.5, function() if State.BuyLure then buyLureStep() end end)
loop(1, function() if State.LureOn then lureOnStep() end end)
loop(1, function() if State.Cod then codStep() end end)
loop(3, function() if State.Santa then santaStep() end end)

-- ============================================================
-- Anti AFK
-- ============================================================
local function nudge()
    if not State.AntiAFK then return end
    pcall(function()
        local user = game:GetService("VirtualUser")
        user:CaptureController()
        user:ClickButton2(Vector2.new(0, 0))
    end)
end
connect(LP.Idled, nudge)
loop(240, nudge)

-- ============================================================
-- Ready
-- ============================================================
selectTab("FISHING")
loading.set(1, "Ready")
task.wait(0.4)
loading.close()
setVisible(true)
toast("iWiseeHUB", "Loaded. Turn on what you need.", "ready", 1)
