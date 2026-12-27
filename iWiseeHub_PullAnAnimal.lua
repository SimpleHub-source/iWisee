--[[
    iWiseeHUB  |  Pull An Animal
    Custom GUI (no external library), for mobile and PC executors.

    PC     : press RightShift to hide / show
    Mobile : tap "—" to hide, tap the round "iW" button to show

    Copy the WHOLE file, from the first line to the last line.
]]

local source = [==[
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
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

-- the whole hub source, used to run it again after a teleport
local SOURCE = ...

-- the whole hub source, used to run it again after a teleport
local SOURCE = ...

local State = {
    Pull = false, Limit = 100, Dist = 18, ByValue = true, Roam = false, Glide = true, Speed = 70,
    Presents = false, Open = false, Tree = false,
    AntiRag = true, Equip = false, Ride = false, Train = false,
    Playtime = false, Index = false, Trail = false,
    AntiAFK = true, Lag = false, LowGfx = false, AutoExec = false,
    Home = {}, Learned = {},
}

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
        Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 16), Text = "P U L L   A N   A N I M A L",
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
-- Game data
-- ============================================================
loading.set(0.5, "Reading game data")

local G = {}

function G.lower(s) return string.lower(tostring(s or "")) end

local function truthy(v) return v ~= nil and v ~= false and v ~= "" end

-- require a game module, never waiting forever for it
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

local Config = G.require(G.path(RS, "Configs", "GameConfig")) or {}
local Stats = G.require(G.path(RS, "Modules", "AnimalStats"))
local PlayModule = G.require(G.path(RS, "Modules", "PlaytimeRewards"))

-- read Config.a.b.c, or the fallback
function G.cfg(fallback, ...)
    local node = Config
    for _, key in ipairs({ ... }) do
        if type(node) ~= "table" then return fallback end
        node = node[key]
    end
    if node == nil then return fallback end
    return node
end

function G.now()
    local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
    return ok and t or os.time()
end

function G.char() return LP.Character end
function G.root()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end
function G.humanoid()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

function G.short(n)
    if type(n) ~= "number" then return "?" end
    local units = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
    local i = 1
    while math.abs(n) >= 1000 and i < #units do n, i = n / 1000, i + 1 end
    if i == 1 then return tostring(math.floor(n)) end
    return string.format("%.2f%s", n, units[i])
end

local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function flatDistance(a, b) return flat(a - b).Magnitude end
local function flatUnit(v, fallback)
    local f = flat(v)
    if f.Magnitude < 0.05 then return fallback or Vector3.new(0, 0, 1) end
    return f.Unit
end

-- ---------------- player data ----------------
local Data = { value = nil, source = "none" }
local stateController = nil
function Data.refresh()
    if not stateController then
        stateController = G.require(G.path(LP, "PlayerScripts", "Controllers", "StateController"))
    end
    if not (stateController and stateController.GetState) then return end
    pcall(function()
        local promise = stateController.GetState()
        if type(promise) == "table" and promise.andThen then
            promise:andThen(function(state)
                if type(state) == "table" then Data.value, Data.source = state, "game state" end
            end)
        end
    end)
end

-- ---------------- strength ----------------
function G.power()
    if Stats and Stats.PullStrength then
        local ok, value = pcall(Stats.PullStrength, LP)
        if ok and type(value) == "number" and value > 0 then return value end
    end
    local name = G.cfg("Strength", "Wallet", "Attributes", "Strength")
    local value = LP:GetAttribute(name)
    if type(value) ~= "number" then
        local stats = LP:FindFirstChild("leaderstats")
        local item = stats and stats:FindFirstChild("Strength")
        value = item and item.Value
    end
    if type(value) ~= "number" then return nil end
    local onFoot = G.cfg(0, "Pull", "OnFootStrength")
    local times = LP:GetAttribute(G.cfg("TitanStrength", "Admin", "Titan", "StrengthAttribute"))
    return math.max(value, onFoot) * ((type(times) == "number" and times > 0) and times or 1)
end

local function animalData(model, extra)
    local data = {
        Species = model:GetAttribute("Species"),
        Mutation = model:GetAttribute("Mutation") or "",
        Level = model:GetAttribute("Level") or 1,
        Size = model:GetAttribute("Size"),
        Weather = model:GetAttribute("Weather"),
        Roll = model:GetAttribute("Roll"),
        MoneyRoll = model:GetAttribute("MoneyRoll"),
        Base = model:GetAttribute("Base"),
        Earn = model:GetAttribute("Earn"),
    }
    for k, v in pairs(extra or {}) do data[k] = v end
    return data
end

local function statsNumber(fn, data)
    if not (Stats and Stats[fn]) then return nil end
    local ok, value = pcall(Stats[fn], data)
    if ok and type(value) == "number" then return value end
    return nil
end

function G.needed(model)
    local value = model:GetAttribute("Strength")
    if type(value) == "number" then return value end
    return statsNumber("Strength", animalData(model)) or 0
end

function G.value(model)
    local income = statsNumber("Income", animalData(model))
    if income and income > 0 then return income end
    local earn = model:GetAttribute("Earn")
    if type(earn) == "number" and earn > 0 then return earn end
    return G.needed(model)
end

-- ---------------- wild animals and presents ----------------
local Wild = { folders = {}, scanned = 0, spots = {} }

local function looksWild(model)
    if not model:IsA("Model") then return false end
    if model:GetAttribute("PlotPresent") ~= nil then return false end
    if model:GetAttribute("Species") == nil and model:GetAttribute("Present") == nil then return false end
    return model:GetAttribute("Pull") == true or type(model:GetAttribute("PullId")) == "string"
end

function Wild.scan()
    local found = {}
    local function consider(folder)
        if not folder then return end
        for _, child in ipairs(folder:GetChildren()) do
            if looksWild(child) then found[folder] = true return end
        end
    end
    consider(workspace:FindFirstChild(G.cfg("WildAnimals", "Pull", "Folder")))
    consider(workspace:FindFirstChild(G.cfg("Christmas", "Christmas", "Folder")))
    for _, a in ipairs(workspace:GetChildren()) do
        if a:IsA("Folder") or a:IsA("Model") then
            consider(a)
            for _, b in ipairs(a:GetChildren()) do
                if b:IsA("Folder") then consider(b) end
            end
        end
    end
    Wild.folders = found
    Wild.scanned = os.clock()
end

function Wild.list()
    if os.clock() - Wild.scanned > (next(Wild.folders) and 15 or 4) then Wild.scan() end
    local out = {}
    for folder in pairs(Wild.folders) do
        for _, child in ipairs(folder:GetChildren()) do
            if looksWild(child) then
                out[#out + 1] = child
                local ok, pivot = pcall(function() return child:GetPivot().Position end)
                if ok then
                    Wild.spots[math.floor(pivot.X / 220) .. ":" .. math.floor(pivot.Z / 220)] = pivot
                end
            end
        end
    end
    return out
end

-- ---------------- own base and pen ----------------
function G.bases()
    return G.path(workspace, "World", "Bases")
end

function G.myBase()
    local bases = G.bases()
    for _, base in ipairs(bases and bases:GetChildren() or {}) do
        if base:GetAttribute("OwnerUserId") == LP.UserId then return base end
    end
    return nil
end

function G.penAnimals()
    local base = G.myBase()
    local out = {}
    for _, d in ipairs(base and base:GetDescendants() or {}) do
        if d:IsA("Model") and d:GetAttribute("Role") == "Pen" and d:GetAttribute("Species") ~= nil then
            out[#out + 1] = d
        end
    end
    return out
end

function G.speedOf(model)
    local data = Data.value and Data.value.Animals and Data.value.Animals[model.Name]
    data = data or animalData(model)
    local speed = statsNumber("Speed", data)
    if speed then return speed end
    local species = G.cfg(nil, "Animals", "Species", data.Species)
    if type(species) == "table" then
        return (species.RunSpeed or species.WalkSpeed or 0) * (model:GetAttribute("Scale") or 1)
    end
    -- unknown: a stronger animal comes from a later zone, so it is usually faster
    return model:GetAttribute("Strength") or model:GetAttribute("Scale") or 1
end

function G.fastest()
    local best, bestSpeed = nil, -1
    for _, model in ipairs(G.penAnimals()) do
        local speed = G.speedOf(model)
        if speed > bestSpeed then best, bestSpeed = model, speed end
    end
    return best, bestSpeed
end

-- ============================================================
-- Remotes (the game uses the Warp library)
-- ============================================================
local Net = { registry = {}, names = {}, count = 0, last = {}, warp = nil, warpTried = false }

function Net.find()
    local event
    local index = G.path(RS, "Packages", "_Index")
    for _, child in ipairs(index and index:GetChildren() or {}) do
        if G.lower(child.Name):find("imezx_warp", 1, true) then
            event = G.path(child, "warp", "Index", "Event")
            if event then
                Net.package = child
                break
            end
        end
    end
    if not event then return false end
    Net.request = event:FindFirstChild("Request") or event:WaitForChild("Request", 10)
    Net.reliable = event:FindFirstChild("Reliable")
    return Net.request ~= nil
end

local function toId(value)
    local kind = typeof(value)
    if kind == "string" and #value >= 1 and #value <= 3 then return value end
    if kind == "number" and value >= 0 and value <= 255 then return string.char(value) end
    if kind == "buffer" then
        local ok, s = pcall(buffer.tostring, value)
        if ok and #s <= 3 then return s end
    end
    return nil
end

-- Warp keeps a list of remote names; look for it next to names we know for sure
function Net.scanNames()
    local known = { "RideStart", "RideStop", "PresentOpen", "TreeGive", "BenchRep", "TreeGiven" }
    local function read(node)
        local ok, attributes = pcall(function() return node:GetAttributes() end)
        if not ok or type(attributes) ~= "table" then return end
        local hit = false
        for _, name in ipairs(known) do
            if attributes[name] ~= nil then hit = true break end
        end
        if hit then
            for name, value in pairs(attributes) do
                local id = toId(value)
                if id and not Net.registry[name] then
                    Net.registry[name] = id
                    Net.names[id] = name
                    Net.count = Net.count + 1
                end
            end
        end
        for _, name in ipairs(known) do
            if node.Name == name and node.Parent then
                for _, sibling in ipairs(node.Parent:GetChildren()) do
                    local okValue, value = pcall(function() return sibling.Value end)
                    local id = okValue and toId(value)
                    if id and not Net.registry[sibling.Name] then
                        Net.registry[sibling.Name] = id
                        Net.names[id] = sibling.Name
                        Net.count = Net.count + 1
                    end
                end
            end
        end
    end
    read(RS)
    for index, node in ipairs(RS:GetDescendants()) do
        read(node)
        if index % 3000 == 0 then task.wait() end
    end
end

-- what each feature needs: name patterns first, then the id recorded from the game
local ACTIONS = {
    pull     = { label = "Pull throw",    raw = "#",    patterns = { { "pull", "start" }, { "lasso", "throw" }, { "pullthrow" }, { "throwlasso" }, { "lasso" }, { "throw" } } },
    clash    = { label = "Clash tap",     raw = ")",    fire = true, patterns = { { "clash" }, { "pull", "tap" }, { "tug", "tap" }, { "pull", "mash" } } },
    equip    = { label = "Equip best",    raw = "\003", patterns = { { "equip", "best" } } },
    ride     = { label = "Ride animal",   raw = "\015", patterns = { { "ridestart" }, { "ride", "start" } } },
    playtime = { label = "Playtime claim", raw = "\023", patterns = { { "playtime" }, { "playreward" }, { "play", "claim" } } },
    index    = { label = "Index claim all", raw = " ",  patterns = { { "index", "claim", "all" }, { "claim", "all", "index" }, { "index", "claim" }, { "claim", "index" } } },
    book     = { label = "Index page claim", patterns = { { "book", "claim" }, { "claim", "book" } } },
    trail    = { label = "Buy trail",     raw = "K",    patterns = { { "trail", "buy" }, { "buy", "trail" }, { "trail", "purchase" } } },
    boost    = { label = "Train bonus",   patterns = { { "boost", "claim" }, { "train", "boost" }, { "train", "bonus" }, { "bonus", "claim" } } },
    tree     = { label = "Give to tree",  known = "TreeGive", patterns = { { "treegive" } } },
    open     = { label = "Open present",  known = "PresentOpen", patterns = { { "presentopen" } } },
}
local ACTION_ORDER = { "pull", "clash", "equip", "ride", "playtime", "index", "book", "trail", "boost", "tree", "open" }

local RISKY = { "rebirth", "sell", "reset", "delete", "release", "cancel", "stop", "robux", "product", "gift", "trade", "wipe", "admin" }
local function risky(name)
    local n = G.lower(name)
    for _, word in ipairs(RISKY) do
        if n:find(word, 1, true) then return true end
    end
    return false
end

local function byPattern(patterns)
    local names = {}
    for name in pairs(Net.registry) do names[#names + 1] = name end
    table.sort(names, function(a, b)
        if #a ~= #b then return #a < #b end
        return a < b
    end)
    for _, words in ipairs(patterns) do
        for _, name in ipairs(names) do
            local n, all = G.lower(name), true
            for _, word in ipairs(words) do
                if not n:find(word, 1, true) then all = false break end
            end
            -- "claimed", "given" and friends are messages from the server, not requests
            if all and not n:find("claimed$") and not n:find("given$") and not n:find("opened$")
                and not n:find("notice") and not n:find("admin") then
                return name
            end
        end
    end
    return nil
end

-- returns id, source, name
function Net.resolve(key)
    local action = ACTIONS[key]
    local taught = State.Learned[key]
    if type(taught) == "table" and type(taught.bytes) == "table" then
        return string.char(table.unpack(taught.bytes)), "taught", Net.names[string.char(table.unpack(taught.bytes))]
    end
    local name = byPattern(action.patterns)
    if name then return Net.registry[name], "found", name end
    if action.raw then
        local other = Net.names[action.raw]
        if other then
            if risky(other) then return nil, "none" end
            local n = G.lower(other)
            if key ~= "trail" and (n:find("buy") or n:find("upgrade") or n:find("purchase")) then return nil, "none" end
        end
        return action.raw, "recorded", other
    end
    return nil, "none"
end

local function newRequestId() return tostring(math.random(100000, 999999)) end

-- send one request. returns true when something was sent
function Net.invoke(key, ...)
    local action = ACTIONS[key]
    local id = Net.resolve(key)
    local args = table.pack(...)
    if id and Net.request then
        genv.IWISEE_SENDING = true
        local ok = pcall(function()
            Net.request:FireServer(buffer.fromstring(id), "\001", { { newRequestId(), { table.unpack(args, 1, args.n) } } })
        end)
        genv.IWISEE_SENDING = false
        Net.last[key] = os.clock()
        return ok
    end
    -- no id: names we know for sure can go through the game's own Warp client
    if action.known then
        if not Net.warpTried then
            Net.warpTried = true
            Net.warp = G.require(G.path(RS, "Packages", "Warp"))
        end
        if Net.warp and Net.warp.Client then
            task.spawn(function()
                pcall(function() Net.warp.Client(action.known):Invoke(8, table.unpack(args, 1, args.n)) end)
            end)
            Net.last[key] = os.clock()
            return true
        end
    end
    return false
end

function Net.fire(key)
    local id = Net.resolve(key)
    if not (id and Net.reliable) then return false end
    genv.IWISEE_SENDING = true
    local ok = pcall(function()
        Net.reliable:FireServer(buffer.fromstring(id), buffer.fromstring("\254\000\000"))
    end)
    genv.IWISEE_SENDING = false
    return ok
end

function Net.sourceText(key)
    local _, source, name = Net.resolve(key)
    if source == "found" then return "found (" .. tostring(name) .. ")" end
    if source == "taught" then return "taught by you" end
    if source == "recorded" then return "recorded" .. (name and (" (" .. name .. ")") or "") end
    if ACTIONS[key].known then return "by name" end
    return "not found"
end

-- ============================================================
-- Config (save / load)
-- ============================================================
local CONFIG_FILE = "iWiseeHub_PullAnAnimal.json"
local Limits = {}

local function saveConfig()
    if not writefile then return false, "This executor cannot write files." end
    local ok = pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(State)) end)
    return ok, ok and "Config saved." or "Saving failed."
end

local function readConfig()
    if not (readfile and isfile) then return false, "This executor cannot read files." end
    local ok, data = pcall(function()
        if not isfile(CONFIG_FILE) then return nil end
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if not ok then return false, "The config file is broken." end
    if type(data) ~= "table" then return false, "No saved config yet." end
    for key, value in pairs(data) do
        if type(State[key]) == type(value) then
            local range = Limits[key]
            if range then value = math.clamp(value, range[1], range[2]) end
            State[key] = value
        end
    end
    return true, "Config loaded."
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
    Position = UDim2.fromOffset(19, 28), Size = UDim2.fromOffset(220, 12), Text = "PULL AN ANIMAL",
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
    Position = UDim2.new(1, -166, 1, -26), Size = UDim2.fromOffset(150, 20), Text = "PULLED  0", TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right, Parent = window,
}, "heavy")

local function setStatus(text)
    if statusLabel.Text ~= text then statusLabel.Text = text end
end

local tabs, order, painters = {}, 0, {}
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
    painters[#painters + 1] = paint
    connect(hit.Activated, function()
        State[key] = not State[key]
        paint()
        if onChange then onChange(State[key]) end
    end)
    paint()
end

local function addStepper(page, title, key, min, max, amount, suffix)
    local card = addCard(page, 38)
    label({ Position = UDim2.fromOffset(14, 11), Size = UDim2.new(1, -130, 0, 16), Text = title, TextSize = 12, Parent = card }, "heavy")
    amount, suffix = amount or 1, suffix or ""
    Limits[key] = { min, max }
    local value = label({
        Position = UDim2.new(1, -82, 0, 11), Size = UDim2.fromOffset(42, 16), Text = State[key] .. suffix, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = card,
    }, "heavy")
    local minus = button({ Position = UDim2.new(1, -108, 0, 8), Size = UDim2.fromOffset(26, 22), Text = "-", TextSize = 14, Parent = card },
        "heavy", { corner(6), stroke(0.75) })
    local plus = button({ Position = UDim2.new(1, -40, 0, 8), Size = UDim2.fromOffset(26, 22), Text = "+", TextSize = 14, Parent = card },
        "heavy", { corner(6), stroke(0.75) })
    local function step(d)
        State[key] = math.clamp(State[key] + d * amount, min, max)
        value.Text = State[key] .. suffix
    end
    painters[#painters + 1] = function() value.Text = State[key] .. suffix end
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

-- ============================================================
-- Feature logic
-- ============================================================
local S = {
    status = "off", target = "-", pulled = 0, failed = 0, presents = 0, fails = 0,
    playtime = 0, trails = 0, taps = 0, opened = 0, ride = "off", strong = 0, seen = 0, log = {},
}
local blacklist = setmetatable({}, { __mode = "k" })
local Move = { owner = nil }
local window_ = window

local function addLog(text)
    S.log[#S.log + 1] = text
    if #S.log > 40 then table.remove(S.log, 1) end
end

local spawnAt = G.root() and G.root().Position

local function positionOf(model)
    local ok, value = pcall(function() return model:GetPivot().Position end)
    return ok and value or nil
end

local function describe(model)
    if not model then return "-" end
    local tier = model:GetAttribute("Present")
    if tier ~= nil then return "Present " .. tostring(tier) end
    local species = model:GetAttribute("Species")
    local info = G.cfg(nil, "Animals", "Species", species)
    local name = type(info) == "table" and info.Name or tostring(species or model.Name)
    local mutation = model:GetAttribute("Mutation")
    if type(mutation) == "string" and mutation ~= "" then name = mutation .. " " .. name end
    return name
end

-- ---------------- places ----------------
local function homePoint()
    local saved = State.Home
    if type(saved) == "table" and saved.x and saved.place == game.PlaceId then
        return Vector3.new(saved.x, saved.y, saved.z), "your return point"
    end
    local base = G.myBase()
    local at = base and positionOf(base)
    if at then return at + Vector3.new(0, 4, 0), "your base" end
    return spawnAt or Vector3.new(0, 5, 0), "spawn"
end

local function treePoint()
    local tree = G.path(workspace, "World", "ChristmasTree")
    if not tree then return nil end
    local give = tree:FindFirstChild("Give")
    local at = give and give.Position
    if not at then
        local pivot = positionOf(tree)
        at = pivot and (pivot + Vector3.new(14, 0, 0))
    end
    return at and (at + Vector3.new(0, 3, 0))
end

local function floorAt(position, ignore)
    local ok, hit = pcall(function()
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local list = { LP.Character }
        if ignore then list[#list + 1] = ignore end
        params.FilterDescendantsInstances = list
        local result = workspace:Raycast(position + Vector3.new(0, 25, 0), Vector3.new(0, -200, 0), params)
        return result and result.Position
    end)
    if ok then return hit end
    return nil
end

local function place(position, look)
    local root = G.root()
    if not root then return false end
    pcall(function() LP:RequestStreamAroundAsync(position) end)
    root = G.root()
    if not root then return false end
    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    if look and flatDistance(position, look) > 0.5 then
        root.CFrame = CFrame.new(position, Vector3.new(look.X, position.Y, look.Z))
    else
        root.CFrame = CFrame.new(position)
    end
    return true
end

local function glide(target, dt)
    local root, hum = G.root(), G.humanoid()
    if not (root and hum) then return end
    if not State.Glide then
        hum:MoveTo(target)
        return
    end
    local delta = target - root.Position
    local distance = delta.Magnitude
    if distance < 0.05 then return end
    local step = math.min(distance, State.Speed * dt)
    local nextAt = root.Position + delta.Unit * step
    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    if flatDistance(nextAt, target) > 0.5 then
        root.CFrame = CFrame.new(nextAt, Vector3.new(target.X, nextAt.Y, target.Z))
    else
        root.CFrame = CFrame.new(nextAt)
    end
end

-- ---------------- screen tap backup ----------------
-- only used when the tap would not land on this hub
local function tapScreen(x, y)
    if window_.Visible then
        local at, size = window_.AbsolutePosition, window_.AbsoluteSize
        if at and size and x >= at.X and x <= at.X + size.X and y >= at.Y and y <= at.Y + size.Y then
            return false
        end
    end
    return pcall(function()
        local input = game:GetService("VirtualInputManager")
        input:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.03)
        input:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
end

local function tapModel(model)
    local camera = workspace.CurrentCamera
    local at = positionOf(model)
    if not (camera and at) then return end
    pcall(function()
        local point, visible = camera:WorldToViewportPoint(at)
        if visible then tapScreen(point.X, point.Y) end
    end)
end

-- ---------------- auto pull ----------------
local function carrying()
    return truthy(LP:GetAttribute("Pulling")) or truthy(LP:GetAttribute("Leading"))
end

local function mine(model)
    if not (model and model.Parent) then return false end
    return model:GetAttribute("DraggedBy") == LP.UserId or model:GetAttribute("LedBy") == LP.UserId
end

local function myDrag()
    for _, model in ipairs(Wild.list()) do
        if mine(model) then return model end
    end
    return nil
end

local function usable(model, power, now)
    if not model.Parent or (blacklist[model] or 0) > os.clock() then return false end
    if model:GetAttribute("DraggedBy") or model:GetAttribute("LedBy") or model:GetAttribute("GoneAt") then return false end
    local owner = model:GetAttribute("ForUserId")
    if owner and owner ~= LP.UserId then return false end
    local dies = model:GetAttribute("DiesAt")
    if type(dies) == "number" and dies < now + 6 then return false end
    if power and G.needed(model) > power * State.Limit / 100 then return false, true end
    return true
end

local function candidates()
    local power, now, root = G.power(), G.now(), G.root()
    local out, strong, seen = {}, 0, 0
    for _, model in ipairs(Wild.list()) do
        local present = model:GetAttribute("Present") ~= nil
        if (present and State.Presents) or (not present and State.Pull) then
            seen = seen + 1
            local ok, tooStrong = usable(model, power, now)
            local at = ok and positionOf(model)
            if at then
                local distance = root and (at - root.Position).Magnitude or 0
                local score = -distance
                if State.ByValue and not present then score = G.value(model) * 1000 - distance / 1000 end
                out[#out + 1] = { model = model, score = score, present = present }
            elseif tooStrong then
                strong = strong + 1
            end
        end
    end
    table.sort(out, function(a, b)
        if a.present ~= b.present then return a.present end
        return a.score > b.score
    end)
    S.strong, S.seen = strong, seen
    return out
end

local function engaged(model)
    return mine(model) or truthy(LP:GetAttribute("Pulling"))
end

local throwVariant = 1
local function doPull(model)
    local animalAt = positionOf(model)
    if not animalAt then return false end
    local direction = flatUnit(homePoint() - animalAt)
    local stand = animalAt + direction * State.Dist
    pcall(function() LP:RequestStreamAroundAsync(stand) end)
    local ground = floorAt(stand, model)
    stand = Vector3.new(stand.X, (ground and ground.Y or animalAt.Y) + 3.2, stand.Z)
    if not place(stand, animalAt) then return false end
    task.wait(0.4)
    local hum = G.humanoid()
    if hum then pcall(function() hum:UnequipTools() end) end

    for attempt = 1, 3 do
        if not (alive() and (State.Pull or State.Presents) and model.Parent) then return false end
        if engaged(model) then return true end
        if model:GetAttribute("DraggedBy") or model:GetAttribute("GoneAt") then return false end
        local root = G.root()
        animalAt = positionOf(model)
        if not (root and animalAt) then return false end
        local floor = floorAt(animalAt, model)
        local point = Vector3.new(animalAt.X, floor and floor.Y or animalAt.Y, animalAt.Z)
        local variant = (throwVariant + attempt - 2) % 2 + 1
        local number = variant == 1 and flatDistance(root.Position, point) or (root.Position - point).Magnitude
        S.status = "throwing the lasso (" .. attempt .. "/3)"
        local sent = Net.invoke("pull", tostring(model:GetAttribute("PullId") or model.Name), number, point)
        if attempt == 3 or not sent then tapModel(model) end
        local limit = os.clock() + 2.2
        while alive() and os.clock() < limit do
            if engaged(model) then
                throwVariant = variant
                return true
            end
            task.wait(0.1)
        end
    end
    return false
end

-- the tug of war, then bring it home
local function dragLoop(model)
    Move.owner = "pull"
    local started, last = os.clock(), os.clock()
    local led, arrived, lastGive = false, nil, 0
    local present = (model and model:GetAttribute("Present") ~= nil)
        or G.lower(LP:GetAttribute("Leading")):find("present:", 1, true) == 1

    while alive() and (State.Pull or State.Presents) and os.clock() - started < 120 do
        local root, hum = G.root(), G.humanoid()
        if not (root and hum and hum.Health > 0) then break end
        if not (mine(model) or carrying()) then break end
        if not mine(model) then model = myDrag() or model end

        local now = os.clock()
        local dt = math.min(now - last, 0.3)
        last = now
        local alive_ = model and model.Parent
        local phase = alive_ and model:GetAttribute("PullPhase")
        local following = (alive_ and model:GetAttribute("LedBy") == LP.UserId) or phase == "run"
            or truthy(LP:GetAttribute("Leading"))

        if following then
            led = true
            local target, place_ = homePoint()
            if present and State.Tree then
                local tree = treePoint()
                if tree then target, place_ = tree, "the Christmas tree" end
            end
            S.status = "bringing it to " .. place_
            if flatDistance(root.Position, target) > 4 then
                arrived = nil
                glide(target, dt)
            else
                arrived = arrived or now
                if present and State.Tree and now - lastGive > 1.5 then
                    lastGive = now
                    Net.invoke("tree")
                end
                -- small steps so the game notices you arrived
                local side = math.floor(now * 2) % 2 == 0 and 3 or -3
                hum:MoveTo(target + Vector3.new(side, 0, 0))
                if now - arrived > 12 then
                    toast("Auto Pull", "Not secured here. Use SET RETURN POINT in your base.", "home", 30)
                    break
                end
            end
        elseif phase == "clash" then
            S.status = "clash! tapping"
            Net.fire("clash")
            local camera = workspace.CurrentCamera
            if camera and not window_.Visible then
                local view = camera.ViewportSize
                tapScreen(view.X * 0.75, view.Y * 0.45)
            end
        else
            S.status = "tug of war"
            local animalAt = alive_ and positionOf(model)
            if animalAt then
                local away = flatUnit(root.Position - animalAt)
                local toHome = flatUnit(homePoint() - root.Position, away)
                hum:MoveTo(root.Position + flatUnit(away + toHome * 0.6, away) * 25)
            end
        end
        task.wait(0.1)
    end

    local hum = G.humanoid()
    local root = G.root()
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
    Move.owner = nil
    return led, present
end

local function finish(model, led, present)
    if led and not carrying() then
        if present then S.presents = S.presents + 1 else S.pulled = S.pulled + 1 end
        S.fails = 0
        countLabel.Text = "PULLED  " .. (S.pulled + S.presents)
        addLog("secured " .. describe(model))
    elseif not led then
        S.failed = S.failed + 1
        addLog("lost " .. describe(model))
    end
    if model then blacklist[model] = os.clock() + (led and 8 or 20) end
end

-- walk around the places where animals were seen before
local roamIndex, roamAt = 0, 0
local function roam()
    if not State.Roam or os.clock() < roamAt then return end
    roamAt = os.clock() + 4
    local keys = {}
    for key in pairs(Wild.spots) do keys[#keys + 1] = key end
    if #keys == 0 then return end
    table.sort(keys)
    roamIndex = roamIndex % #keys + 1
    S.status = "looking for animals"
    Move.owner = "pull"
    place(Wild.spots[keys[roamIndex]] + Vector3.new(0, 6, 0))
    Wild.scanned = 0
    Move.owner = nil
end

local function pullStep()
    if not (State.Pull or State.Presents) then
        S.status, S.target = "off", "-"
        return
    end
    if Move.owner then return end
    local root, hum = G.root(), G.humanoid()
    if not (root and hum and hum.Health > 0) then
        S.status = "waiting for your character"
        return 1
    end
    if carrying() or myDrag() then
        local model = myDrag()
        local led, present = dragLoop(model)
        finish(model, led, present)
        return 0.6
    end
    local list = candidates()
    if #list == 0 then
        S.target = "-"
        if S.seen == 0 then
            S.status = "no target nearby, go into the wild once"
        else
            S.status = "waiting, " .. S.strong .. " too strong for you"
        end
        roam()
        return 1
    end
    local model = list[1].model
    S.target = describe(model) .. "  (needs " .. G.short(G.needed(model)) .. ")"
    Move.owner = "pull"
    local ok, hooked = pcall(doPull, model)
    Move.owner = nil
    if not ok then error(hooked) end
    if hooked then
        local led, present = dragLoop(model)
        finish(model, led, present)
    else
        if not (State.Pull or State.Presents) then return end
        blacklist[model] = os.clock() + 45
        S.failed, S.fails = S.failed + 1, S.fails + 1
        addLog("throw refused on " .. describe(model) .. " (" .. Net.sourceText("pull") .. ")")
        if S.fails >= 4 then
            toast("Auto Pull", "Throw refused. Open REMOTE and teach Pull throw.", "teachPull", 40)
        end
    end
    return 0.6
end

-- ---------------- anti ragdoll ----------------
local function setRagdollStates(hum, enabled)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled)
    end)
end

local function antiRagdoll()
    local char, hum, root = G.char(), G.humanoid(), G.root()
    if not (char and hum) then return end
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") then
            for _, joint in ipairs(part:GetChildren()) do
                if joint:IsA("AnimationConstraint") and joint.Name ~= "Root" and not joint.Enabled then
                    joint.Enabled = true
                end
            end
        end
    end
    setRagdollStates(hum, false)
    pcall(function()
        local now = hum:GetState()
        if now == Enum.HumanoidStateType.Ragdoll or now == Enum.HumanoidStateType.FallingDown
            or now == Enum.HumanoidStateType.Physics then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
    if hum.PlatformStand then hum.PlatformStand = false end
    local hitUntil = LP:GetAttribute(G.cfg("RagdollUntil", "Bats", "Ragdoll", "Attribute"))
    if root and type(hitUntil) == "number" and hitUntil > G.now() then
        local speed = root.AssemblyLinearVelocity
        if speed and speed.Magnitude > 60 then root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
    end
end

-- ---------------- pen: equip and ride ----------------
local nextRideMove = 0
local function rideStep()
    if not State.Ride then
        S.ride = "off"
        return
    end
    if Move.owner or carrying() then return end
    local best, speed = G.fastest()
    if not best then
        S.ride = "no animal found in your pen"
        return
    end
    local attribute = G.cfg("Riding", "Riding", "Attribute")
    local function riding() return LP:GetAttribute(attribute) == best.Name end
    local text = describe(best) .. "  (speed " .. G.short(speed) .. ")"
    if riding() then
        S.ride = "riding " .. text
        return
    end
    S.ride = "mounting " .. text
    Net.invoke("ride", best.Name)
    task.wait(1.2)
    if riding() or Move.owner or carrying() or os.clock() < nextRideMove or not State.Ride then return end
    -- the game may want you next to the animal
    local at, root = positionOf(best), G.root()
    if not (at and root) then return end
    nextRideMove = os.clock() + 30
    Move.owner = "ride"
    local back = root.Position
    place(at + Vector3.new(0, 4, 5), at)
    task.wait(0.5)
    Net.invoke("ride", best.Name)
    task.wait(1.2)
    if not State.Pull then place(back) end
    Move.owner = nil
end

-- ---------------- rewards ----------------
local function claimPlaytime()
    local data = Data.value
    local rewards = G.cfg(nil, "PlaytimeRewards", "Rewards")
    local seconds
    if PlayModule and PlayModule.Seconds then
        local ok, value = pcall(PlayModule.Seconds, LP)
        if ok and type(value) == "number" and value > 0 then seconds = value end
    end
    for i = 1, (type(rewards) == "table" and #rewards or 12) do
        if not (alive() and State.Playtime) then return end
        local skip = false
        local reward = rewards and rewards[i]
        if seconds and reward and reward.At and reward.At * 60 > seconds then skip = true end
        if not skip and data and PlayModule and PlayModule.Claimed then
            local ok, done = pcall(PlayModule.Claimed, data, i)
            if ok and done then skip = true end
        end
        if not skip then
            if Net.invoke("playtime", i) then S.playtime = S.playtime + 1 end
            task.wait(0.6)
        end
    end
end

local function claimIndex()
    local data = Data.value
    local _, source, name = Net.resolve("index")
    local single = source == "found" and name and not G.lower(name):find("all", 1, true)
    local species = G.cfg(nil, "Animals", "Species")
    local variants = G.cfg(nil, "Index", "Variants")
    if single and data and Stats and Stats.CanClaimEntry and species and variants then
        local sent = 0
        for key in pairs(species) do
            for _, variant in ipairs(variants) do
                if not (alive() and State.Index) or sent >= 10 then break end
                local ok, can = pcall(Stats.CanClaimEntry, data, key, variant.Key)
                if ok and can then
                    Net.invoke("index", key, variant.Key)
                    sent = sent + 1
                    task.wait(0.5)
                end
            end
        end
    else
        Net.invoke("index")
    end
    -- finished index pages
    if data and Net.resolve("book") and Stats and Stats.BookPages then
        local ok, pages = pcall(Stats.BookPages)
        for _, entry in ipairs(ok and pages or {}) do
            if not (alive() and State.Index) then return end
            local okDone, done = pcall(Stats.PageDone, data, entry.page, entry.variant)
            local okClaimed, claimedPage = pcall(Stats.PageClaimed, data, entry.page, entry.variant)
            if okDone and done and okClaimed and not claimedPage then
                Net.invoke("book", entry.page, entry.variant)
                task.wait(0.5)
            end
        end
    end
end

local function buyTrails()
    local trails = G.cfg(nil, "Trails")
    local list = type(trails) == "table" and (trails.List or trails.Items or trails.Shop or (trails[1] and trails))
    local count = type(list) == "table" and #list or 0
    if count == 0 then count = 12 end
    local owned = Data.value and (Data.value.Trails or Data.value.OwnedTrails)
    for i = 1, count do
        if not (alive() and State.Trail) then return end
        local have = type(owned) == "table" and (owned[i] or owned[tostring(i)])
        if not have then
            if Net.invoke("trail", i) then S.trails = S.trails + 1 end
            task.wait(0.7)
        end
    end
end

-- ---------------- train bonus ----------------
local BANNED = { "buy", "shop", "pass", "robux", "product", "gift", "advert", "adboost", "watch", "leave", "stop",
    "exit", "close", "quit", "cancel", "skip", "auto", "trade", "sell", "rebirth" }
local bonusButtons, tappedAt = {}, setmetatable({}, { __mode = "k" })

local function layerOf(obj)
    local node = obj
    while node do
        if node:IsA("ScreenGui") or node:IsA("BillboardGui") then return node end
        node = node.Parent
    end
    return nil
end

local function shown(obj)
    local node = obj
    while node and not (node:IsA("ScreenGui") or node:IsA("BillboardGui")) do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node = node.Parent
    end
    return node ~= nil and node.Enabled ~= false
end

local function isBonus(btn)
    local parent = btn.Parent
    local layer = layerOf(btn)
    local text = G.lower(btn.Name) .. " " .. G.lower(parent and parent.Name) .. " " .. G.lower(layer and layer.Name)
    if btn:IsA("TextButton") then text = text .. " " .. G.lower(btn.Text) end
    for _, d in ipairs(btn:GetDescendants()) do
        if d:IsA("TextLabel") then text = text .. " " .. G.lower(d.Text) end
    end
    for _, word in ipairs(BANNED) do
        if text:find(word, 1, true) then return false end
    end
    for _, word in ipairs({ "bonus", "boost", "bubble", "giga", "mega", "2x", "x2" }) do
        if text:find(word, 1, true) then return true end
    end
    return false
end

local function findBonusButtons()
    local playerGui = LP:FindFirstChild("PlayerGui")
    bonusButtons = {}
    for _, d in ipairs(playerGui and playerGui:GetDescendants() or {}) do
        if d:IsA("GuiButton") and isBonus(d) then bonusButtons[#bonusButtons + 1] = d end
    end
end

local function tapButton(btn)
    local fired = false
    if firesignal then
        local signal = "Activated"
        if getconnections then
            signal = nil
            for _, name in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
                local ok, list = pcall(function() return getconnections(btn[name]) end)
                if ok and list and #list > 0 then signal = name break end
            end
        end
        if signal then fired = pcall(function() firesignal(btn[signal]) end) end
    end
    if not fired then
        pcall(function()
            local screen = layerOf(btn)
            local inset = game:GetService("GuiService"):GetGuiInset()
            local at = btn.AbsolutePosition + btn.AbsoluteSize / 2
            local y = at.Y + ((screen and screen:IsA("ScreenGui") and screen.IgnoreGuiInset) and 0 or inset.Y)
            tapScreen(at.X, y)
        end)
    end
end

local function tapStep()
    for _, btn in ipairs(bonusButtons) do
        if btn.Parent and shown(btn) and os.clock() - (tappedAt[btn] or -10) > 0.8 then
            tappedAt[btn] = os.clock()
            S.taps = S.taps + 1
            tapButton(btn)
        end
    end
end

-- ---------------- christmas ----------------
local opening = setmetatable({}, { __mode = "k" })
local function openPresents()
    local folder = workspace:FindFirstChild(G.cfg("Christmas", "Christmas", "Folder"))
    for _, present in ipairs(folder and folder:GetChildren() or {}) do
        if not (alive() and State.Open) then return end
        local slot = present:GetAttribute("PlotPresent")
        local ready = present:GetAttribute("Ready")
        if slot ~= nil and present:GetAttribute("OwnerUserId") == LP.UserId
            and (type(ready) ~= "number" or ready <= G.now()) and os.clock() - (opening[present] or -60) > 10 then
            opening[present] = os.clock()
            if Net.invoke("open", slot) then S.opened = S.opened + 1 end
            task.wait(1)
        end
    end
end

local function santaText()
    local at = workspace:GetAttribute(G.cfg("SantaAt", "Christmas", "Santa", "Attribute"))
    if type(at) ~= "number" then return "no announcement" end
    local left = at - G.now()
    if left <= -30 then return "not coming right now" end
    if left <= 0 then return "HERE NOW, presents are falling" end
    return "arrives in " .. math.ceil(left) .. "s"
end

-- ---------------- reduce lag ----------------
local lag = { saved = {}, conn = nil, shadows = nil }
local LAG_CLASSES = { "ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles", "PostEffect" }

local function lagItem(d)
    for _, class in ipairs(LAG_CLASSES) do
        if d:IsA(class) then
            if d.Enabled then
                lag.saved[d] = true
                d.Enabled = false
            end
            return
        end
    end
end

local function sweep(holders, key, each)
    task.spawn(function()
        for _, holder in ipairs(holders) do
            for index, d in ipairs(holder:GetDescendants()) do
                if not (alive() and State[key]) then return end
                pcall(each, d)
                if index % 1500 == 0 then task.wait() end
            end
        end
    end)
end

local function reduceLag(on)
    local Lighting = game:GetService("Lighting")
    if on then
        if lag.conn then return end
        lag.shadows = Lighting.GlobalShadows
        Lighting.GlobalShadows = false
        lag.conn = connect(workspace.DescendantAdded, function(d)
            if State.Lag then pcall(lagItem, d) end
        end)
        sweep({ Lighting, workspace }, "Lag", lagItem)
    else
        if not lag.conn then return end
        lag.conn:Disconnect()
        lag.conn = nil
        for d in pairs(lag.saved) do pcall(function() d.Enabled = true end) end
        lag.saved = {}
        if lag.shadows ~= nil then Lighting.GlobalShadows = lag.shadows end
    end
end

local gfx = { saved = {}, conn = nil, water = nil }
local function gfxItem(d)
    if gfx.saved[d] then return end
    if LP.Character and d:IsDescendantOf(LP.Character) then return end
    if d:IsA("Decal") or d:IsA("Texture") then
        gfx.saved[d] = { Transparency = d.Transparency }
        d.Transparency = 1
    elseif d:IsA("BasePart") then
        gfx.saved[d] = { Material = d.Material, CastShadow = d.CastShadow }
        d.Material = Enum.Material.SmoothPlastic
        d.CastShadow = false
    end
end

local function lowGraphics(on)
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if on then
        if gfx.conn then return end
        if terrain then
            pcall(function()
                gfx.water = { terrain.WaterWaveSize, terrain.WaterReflectance }
                terrain.WaterWaveSize, terrain.WaterReflectance = 0, 0
            end)
        end
        gfx.conn = connect(workspace.DescendantAdded, function(d)
            if State.LowGfx then pcall(gfxItem, d) end
        end)
        sweep({ workspace }, "LowGfx", gfxItem)
    else
        if not gfx.conn then return end
        gfx.conn:Disconnect()
        gfx.conn = nil
        for d, props in pairs(gfx.saved) do
            pcall(function()
                for name, value in pairs(props) do d[name] = value end
            end)
        end
        gfx.saved = {}
        if terrain and gfx.water then
            pcall(function() terrain.WaterWaveSize, terrain.WaterReflectance = gfx.water[1], gfx.water[2] end)
        end
    end
end

-- ---------------- teach a remote ----------------
local Teach = { key = nil, at = 0 }
local TEACHABLE = { "pull", "clash", "equip", "ride", "playtime", "index", "book", "trail", "boost", "tree", "open" }

local function canSpy()
    return type(hookmetamethod) == "function" and type(getnamecallmethod) == "function"
end

local function matches(key, a)
    local n = #a
    if key == "pull" then
        return type(a[1]) == "string" and type(a[2]) == "number" and a[3] ~= nil and type(a[3]) ~= "number"
    elseif key == "ride" then
        return n == 1 and type(a[1]) == "string"
    elseif key == "playtime" or key == "trail" then
        return n == 1 and type(a[1]) == "number"
    elseif key == "equip" or key == "index" or key == "tree" then
        return n == 0
    elseif key == "book" then
        return n == 2 and type(a[1]) == "string" and type(a[2]) == "string"
    elseif key == "open" then
        return n == 1
    end
    return n <= 1
end

local function learn(key, id)
    State.Learned[key] = { bytes = { id:byte(1, -1) } }
    Teach.key = nil
    saveConfig()
    addLog("taught " .. key .. " = " .. table.concat(State.Learned[key].bytes, "."))
    toast("Remote learned", ACTIONS[key].label .. " is now set.", "learned" .. key, 1)
end

local function onSpy(kind, args)
    local key = Teach.key
    if not (alive() and key) or os.clock() - Teach.at > 40 then return end
    local id = toId(args[1])
    if not id then return end
    if kind == "request" then
        if key == "clash" or type(args[3]) ~= "table" then return end
        for _, item in pairs(args[3]) do
            if type(item) == "table" and type(item[2]) == "table" and matches(key, item[2]) then
                learn(key, id)
                return
            end
        end
    elseif key == "clash" then
        local ok, payload = pcall(function()
            return type(args[2]) == "string" and args[2] or buffer.tostring(args[2])
        end)
        if ok and payload == "\254\000\000" then learn(key, id) end
    end
end

local function installSpy()
    if not canSpy() then return false end
    genv.IWISEE_SPY = onSpy
    genv.IWISEE_REQ, genv.IWISEE_REL = Net.request, Net.reliable
    if genv.IWISEE_SPY_ON then return true end
    local ok = pcall(function()
        local old
        local function hook(self, ...)
            local request = genv.IWISEE_REQ
            local handler = genv.IWISEE_SPY
            if handler and request and (self == request or self == genv.IWISEE_REL)
                and getnamecallmethod() == "FireServer" and not genv.IWISEE_SENDING
                and not (checkcaller and checkcaller()) then
                task.defer(handler, self == request and "request" or "reliable", table.pack(...))
            end
            return old(self, ...)
        end
        old = hookmetamethod(game, "__namecall", newcclosure and newcclosure(hook) or hook)
    end)
    genv.IWISEE_SPY_ON = ok
    return ok
end

local function teach(key)
    if not installSpy() then
        toast("Teach", "This executor cannot read remotes.", "noSpy", 3)
        return
    end
    Teach.key, Teach.at = key, os.clock()
    toast("Teach " .. ACTIONS[key].label, "Do it by hand in the game now (40s).", "teach" .. key, 1)
end

-- ---------------- servers and auto execute ----------------
local queueTeleport = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
local queued = false

local function queueSelf()
    if queued or not State.AutoExec or not queueTeleport or type(SOURCE) ~= "string" then return end
    local eq = string.rep("=", 2)
    local code = "local src = [" .. eq .. "[\n" .. SOURCE .. "]" .. eq .. "]\n"
        .. "local run = loadstring or load\nrun(src, 'iWiseeHUB')(src)"
    saveConfig()
    queued = pcall(queueTeleport, code)
end

local function teleport(placeId, jobId)
    local service = game:GetService("TeleportService")
    queueSelf()
    local ok = pcall(function()
        if jobId then
            service:TeleportToPlaceInstance(placeId, jobId, LP)
        else
            service:Teleport(placeId, LP)
        end
    end)
    if not ok then toast("Server", "Teleport failed. Try again.", "tpFail", 3) end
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

local serverBusy = false
local function changeServer(smallest)
    if serverBusy then return end
    serverBusy = true
    toast("Server", "Searching for a server...", "search", 1)
    task.spawn(function()
        local ok, err = pcall(function()
            local body = httpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
            local data = body and HttpService:JSONDecode(body)
            local list = {}
            for _, s in ipairs(data and data.data or {}) do
                if s.id ~= game.JobId and type(s.playing) == "number" and s.playing < (s.maxPlayers or 0) then
                    list[#list + 1] = s
                end
            end
            if #list == 0 then
                toast("Server", "No other server found. Wait a moment and retry.", "none", 3)
                return
            end
            table.sort(list, function(a, b) return a.playing < b.playing end)
            local pick = smallest and list[1] or list[math.random(1, #list)]
            toast("Server", "Joining a server with " .. pick.playing .. " players", "join", 1)
            teleport(game.PlaceId, pick.id)
        end)
        if not ok then
            toast("Server", "Could not read the server list.", "listFail", 3)
            warn("[iWiseeHUB] servers: " .. tostring(err))
        end
        serverBusy = false
    end)
end

local function rejoin()
    toast("Server", "Rejoining...", "rejoin", 1)
    if #Players:GetPlayers() > 1 and game.JobId ~= "" then
        teleport(game.PlaceId, game.JobId)
    else
        teleport(game.PlaceId)
    end
end

-- ============================================================
-- Player information
-- ============================================================
local function executorName()
    local ok, name, version = pcall(function()
        local f = identifyexecutor or getexecutorname
        return f()
    end)
    if ok and name then return tostring(name), version and tostring(version) or "-" end
    return "Unknown", "-"
end
local executor, executorVersion = executorName()

local function deviceName()
    if UIS.TouchEnabled and not UIS.KeyboardEnabled then return "Mobile / Tablet" end
    if UIS.GamepadEnabled and not UIS.KeyboardEnabled then return "Console" end
    return "PC"
end

local country = "..."
task.spawn(function()
    local ok, code = pcall(function() return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(LP) end)
    country = ok and tostring(code) or "unknown"
end)

local fps, frames, fpsAt = 0, 0, os.clock()
connect(RunService.Heartbeat, function()
    frames = frames + 1
    local now = os.clock()
    if now - fpsAt >= 1 then
        fps, frames, fpsAt = math.floor(frames / (now - fpsAt) + 0.5), 0, now
    end
end)

local function ping()
    local ok, value = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if not ok then ok, value = pcall(function() return LP:GetNetworkPing() * 2000 end) end
    return ok and math.floor(value) or "?"
end

local startedAt = os.clock()
local function uptime()
    local t = math.floor(os.clock() - startedAt)
    return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60)
end

local function membership()
    local ok, premium = pcall(function() return LP.MembershipType == Enum.MembershipType.Premium end)
    return (ok and premium) and "Premium" or "Standard"
end

local function copyText(text)
    local copy = setclipboard or toclipboard
    if copy and pcall(copy, text) then
        toast("Copied", "Ready to paste.", "copy", 1)
    else
        toast("Copy", "Clipboard is not supported here.", "copy", 1)
    end
end

local function attributeText(obj)
    local ok, attributes = pcall(function() return obj:GetAttributes() end)
    if not ok or type(attributes) ~= "table" then return "-" end
    local parts = {}
    for key, value in pairs(attributes) do
        parts[#parts + 1] = key .. "=" .. tostring(value)
        if #parts >= 30 then break end
    end
    table.sort(parts)
    return table.concat(parts, ", ")
end

local function report()
    local lines = {
        "[iWiseeHUB Pull An Animal] executor " .. executor .. " | place " .. tostring(game.PlaceId),
        "warp: " .. (Net.request and "found" or "NOT found") .. " | names: " .. Net.count ..
            " | data: " .. Data.source .. " | strength: " .. tostring(G.power()),
    }
    for _, key in ipairs(ACTION_ORDER) do
        local id = Net.resolve(key)
        lines[#lines + 1] = "  " .. key .. ": " .. Net.sourceText(key) .. (id and (" id " .. table.concat({ id:byte(1, -1) }, ".")) or "")
    end
    local names = {}
    for name, id in pairs(Net.registry) do names[#names + 1] = name .. "=" .. table.concat({ id:byte(1, -1) }, ".") end
    table.sort(names)
    lines[#lines + 1] = "remote names: " .. table.concat(names, " ")
    lines[#lines + 1] = "player: " .. attributeText(LP)
    local wild = Wild.list()
    lines[#lines + 1] = "wild models: " .. #wild
    for i = 1, math.min(2, #wild) do lines[#lines + 1] = "  " .. wild[i].Name .. ": " .. attributeText(wild[i]) end
    local pen = G.penAnimals()
    lines[#lines + 1] = "pen animals: " .. #pen
    if pen[1] then lines[#lines + 1] = "  " .. pen[1].Name .. ": " .. attributeText(pen[1]) end
    findBonusButtons()
    lines[#lines + 1] = "bonus buttons: " .. #bonusButtons
    for i = 1, math.min(6, #bonusButtons) do
        lines[#lines + 1] = "  " .. tostring(bonusButtons[i].Parent and bonusButtons[i].Parent.Name) .. "." .. bonusButtons[i].Name
    end
    lines[#lines + 1] = "log:"
    for _, l in ipairs(S.log) do lines[#lines + 1] = "  " .. l end
    return table.concat(lines, "\n")
end

-- ============================================================
-- Page contents
-- ============================================================
-- (its own function: keeps the main part under the local variable limit)
local function start()

local homePage = addTab("HOME")
local pullPage = addTab("PULL")
local animalPage = addTab("ANIMAL")
local rewardPage = addTab("REWARDS")
local eventPage = addTab("EVENT")
local remotePage = addTab("REMOTE")
local settingPage = addTab("SETTINGS")

-- HOME
local profile = addCard(homePage, 72)
local avatar = new("ImageLabel", {
    Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = BLACK,
    BorderSizePixel = 0, Parent = profile,
}, { corner(26), stroke(0.6) })
label({ Position = UDim2.fromOffset(76, 12), Size = UDim2.new(1, -84, 0, 18), Text = tostring(LP.DisplayName), TextSize = 15,
    TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile }, "heavy")
label({ Position = UDim2.fromOffset(76, 31), Size = UDim2.new(1, -84, 0, 14), Text = "@" .. tostring(LP.Name), TextSize = 11,
    TextTransparency = 0.35, TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile }, "soft")
label({ Position = UDim2.fromOffset(76, 47), Size = UDim2.new(1, -84, 0, 14), Text = "ID  " .. tostring(LP.UserId), TextSize = 10,
    TextTransparency = 0.55, Parent = profile }, "soft")
task.spawn(function()
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if ok and alive() then avatar.Image = image end
end)

local playerInfo = addInfo(homePage, 68)
local executorInfo = addInfo(homePage, 68)
local sessionInfo = addInfo(homePage, 82)

local function yes(v) return v and "yes" or "no" end

local function homeText()
    playerInfo.Text = "PLAYER\n" ..
        "Account age:  " .. tostring(LP.AccountAge) .. " days\n" ..
        "Membership:  " .. membership() .. "   |   Country:  " .. country .. "\n" ..
        "Device:  " .. deviceName()
    executorInfo.Text = "EXECUTOR\n" ..
        "Name:  " .. executor .. "\n" ..
        "Version:  " .. executorVersion .. "\n" ..
        "Save config:  " .. yes(writefile and readfile) .. "   |   Auto execute:  " .. yes(queueTeleport)
    sessionInfo.Text = "SESSION\n" ..
        "Ping:  " .. tostring(ping()) .. " ms   |   FPS:  " .. fps .. "\n" ..
        "Players in server:  " .. #Players:GetPlayers() .. "\n" ..
        "Hub running:  " .. uptime() .. "\n" ..
        "Strength:  " .. G.short(G.power())
end

addButton(homePage, "COPY PLAYER INFO", function()
    homeText()
    copyText(LP.DisplayName .. " (@" .. LP.Name .. ") ID " .. LP.UserId .. "\n" .. playerInfo.Text .. "\n" ..
        executorInfo.Text .. "\n" .. sessionInfo.Text)
end)

-- PULL
addToggle(pullPage, "Smart Auto Pull", "Only animals your strength can handle", "Pull", function()
    S.fails = 0
    for model in pairs(blacklist) do blacklist[model] = nil end
end)
local pullInfo = addInfo(pullPage, 68)
addStepper(pullPage, "Strength limit", "Limit", 50, 100, 5, "%")
addToggle(pullPage, "Best value first", "Off = pull the nearest one", "ByValue")
addToggle(pullPage, "Roam", "Visit other spots when nothing is nearby", "Roam")
addStepper(pullPage, "Throw distance", "Dist", 8, 30, 2)
addToggle(pullPage, "Smooth carry", "Glide home. Off = walk", "Glide")
addStepper(pullPage, "Glide speed", "Speed", 30, 150, 10)
addButton(pullPage, "SET RETURN POINT HERE", function()
    local root = G.root()
    if not root then return end
    local p = root.Position
    State.Home = { x = p.X, y = p.Y, z = p.Z, place = game.PlaceId }
    saveConfig()
    toast("Return point", "Pulled animals will be brought here.", "homeSet", 1)
end)
addButton(pullPage, "RESET RETURN POINT (MY BASE)", function()
    State.Home = {}
    saveConfig()
    toast("Return point", "Back to your base.", "homeReset", 1)
end)

-- ANIMAL
addToggle(animalPage, "Auto Equip Best", "Equips your best animals", "Equip")
addToggle(animalPage, "Auto Ride Fastest", "Rides the fastest animal in your pen", "Ride")
local animalInfo = addInfo(animalPage, 54)
addToggle(animalPage, "Anti Ragdoll", "Get up at once when something hits you", "AntiRag", function(on)
    local hum = G.humanoid()
    if not on and hum then setRagdollStates(hum, true) end
end)
addToggle(animalPage, "Auto Tap Train Bonus", "Taps the bonus button while training", "Train", function() findBonusButtons() end)

-- REWARDS
addToggle(rewardPage, "Auto Claim Playtime", "Claims the playtime gifts", "Playtime")
addToggle(rewardPage, "Auto Claim All Index", "Claims the index rewards", "Index")
addToggle(rewardPage, "Auto Buy Trail", "Spends money on trails you can afford", "Trail")
local rewardInfo = addInfo(rewardPage, 54)

-- EVENT
local eventInfo = addInfo(eventPage, 54)
addToggle(eventPage, "Auto Pull Presents", "Christmas presents first", "Presents", function() S.fails = 0 end)
addToggle(eventPage, "Give to Tree", "On = tree, off = bring to your base", "Tree")
addToggle(eventPage, "Auto Open Presents", "Opens ready presents on your plot", "Open")
addButton(eventPage, "TP TO CHRISTMAS TREE", function()
    local at = treePoint()
    if not at then
        toast("Christmas", "Tree not found. Get closer to it once.", "tree", 3)
        return
    end
    if not Move.owner then place(at) end
end)

-- REMOTE
local remoteInfo = addInfo(remotePage, 166)
local help = addInfo(remotePage, 54)
help.Text = "Only needed when a feature does nothing: press TEACH, then do that action yourself in the game."
for _, key in ipairs(TEACHABLE) do
    addButton(remotePage, "TEACH  " .. string.upper(ACTIONS[key].label), function() teach(key) end)
end
addButton(remotePage, "FORGET TAUGHT REMOTES", function()
    State.Learned = {}
    saveConfig()
    toast("Remote", "Taught remotes cleared.", "forget", 1)
end)
addButton(remotePage, "COPY REMOTE REPORT", function() copyText(report()) end)

-- SETTINGS
addToggle(settingPage, "Anti AFK", "Prevents the idle kick", "AntiAFK")
addToggle(settingPage, "Reduce Lag", "Turns off particles, trails and shadows", "Lag", reduceLag)
addToggle(settingPage, "Low Graphics", "Flat materials, no textures (more FPS)", "LowGfx", lowGraphics)
addButton(settingPage, "REJOIN", rejoin)
addButton(settingPage, "SERVER HOP", function() changeServer(false) end)
addButton(settingPage, "SMALL SERVER", function() changeServer(true) end)
addToggle(settingPage, "Auto Execute on Rejoin", "Loads this hub again after a teleport", "AutoExec", function(on)
    if on and not (queueTeleport and type(SOURCE) == "string") then
        toast("Auto Execute", "This executor does not support it.", "noQueue", 3)
    elseif on then
        saveConfig()
    end
end)

local function applyState()
    for _, paint in ipairs(painters) do paint() end
    reduceLag(State.Lag)
    lowGraphics(State.LowGfx)
    if State.Train then findBonusButtons() end
end

addButton(settingPage, "SAVE CONFIG", function()
    local _, message = saveConfig()
    toast("Config", message, "save", 1)
end)
addButton(settingPage, "LOAD CONFIG", function()
    local ok, message = readConfig()
    if ok then applyState() end
    toast("Config", message, "load", 1)
end)
local settingInfo = addInfo(settingPage, 40)
settingInfo.Text = "RightShift (PC) or the round iW button (mobile) shows the hub again.\nPress × twice to unload everything."

-- ============================================================
-- Loops
-- ============================================================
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

-- run fn every "gap" seconds while its switch is on, at once when switched on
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

loop(0.4, pullStep)
loop(0.1, function() if State.AntiRag then antiRagdoll() end end)
loop(6, rideStep)
every("Equip", 20, function() Net.invoke("equip") end)
every("Playtime", 30, claimPlaytime)
every("Index", 25, claimIndex)
every("Trail", 45, buyTrails)
every("Open", 5, openPresents)
loop(0.3, function() if State.Train then tapStep() end end)
loop(8, function()
    if State.Train then
        findBonusButtons()
        if Net.resolve("boost") then Net.invoke("boost") end
    end
end)
loop(5, function()
    if State.Playtime or State.Index or State.Trail or State.Ride then Data.refresh() end
end)

local santaSeen = 0
loop(0.6, function()
    homeText()
    local power = G.power()
    local home, homeName = homePoint()
    pullInfo.Text = string.format("Strength %s   |   limit %s\nStatus: %s\nTarget: %s\nPulled %d   Lost %d   |   carry to %s",
        G.short(power), power and G.short(power * State.Limit / 100) or "unknown", S.status, S.target,
        S.pulled, S.failed, homeName)
    animalInfo.Text = "Ride: " .. S.ride .. "\nAnimals in pen: " .. #G.penAnimals() .. "\nBonus taps: " .. S.taps
    rewardInfo.Text = string.format("Playtime claims sent: %d\nTrail buys sent: %d\nPlayer data: %s",
        S.playtime, S.trails, Data.source)
    eventInfo.Text = string.format("Santa: %s\nPresents brought: %d   |   opened: %d", santaText(), S.presents, S.opened)
    local lines = { "Remote names found: " .. Net.count .. (Net.request and "" or "   |   Warp NOT found") }
    for _, key in ipairs(ACTION_ORDER) do
        lines[#lines + 1] = ACTIONS[key].label .. ":  " .. Net.sourceText(key)
    end
    remoteInfo.Text = table.concat(lines, "\n")

    local at = workspace:GetAttribute(G.cfg("SantaAt", "Christmas", "Santa", "Attribute"))
    if type(at) == "number" and at ~= santaSeen and at > G.now() then
        santaSeen = at
        toast("Santa", "Santa is coming. Turn on Auto Pull Presents.", "santa", 10)
    end

    if State.Pull or State.Presents then setStatus("Auto Pull: " .. S.status)
    else setStatus("Ready") end
end)

connect(LP.OnTeleport, function() if alive() then queueSelf() end end)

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
local unload = genv.IWISEE_UNLOAD
genv.IWISEE_UNLOAD = function()
    pcall(reduceLag, false)
    pcall(lowGraphics, false)
    local hum = G.humanoid()
    if hum then setRagdollStates(hum, true) end
    genv.IWISEE_SPY = nil
    unload()
end

local restored = readConfig()
if restored then applyState() end

loading.set(0.75, "Connecting to the game")
if not Net.find() then addLog("Warp remotes not found") end
pcall(Net.scanNames)
Data.refresh()
if canSpy() then genv.IWISEE_REQ, genv.IWISEE_REL = Net.request, Net.reliable end

selectTab("HOME")
homeText()
loading.set(1, "Ready")
task.wait(0.4)
loading.close()
setVisible(true)
toast("iWiseeHUB", restored and "Loaded with your saved config." or "Loaded. Turn on what you need.", "ready", 1)

end
start()
]==]

local run = loadstring or load
local chunk, problem = run(source, "iWiseeHUB")
if not chunk then error("iWiseeHUB could not load: " .. tostring(problem)) end
chunk(source)
