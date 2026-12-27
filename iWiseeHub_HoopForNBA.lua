--[[
    iWiseeHUB  |  Hoop For NBA Stars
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

local State = {
    Shot = false, Release = 350, Aim = 0, Pause = 3,
    Index = false, PerWorld = 20, ClaimIndex = false, Train = false,
    Equip = false, Hoop = false, Ball = false, Court = false, Winter = false,
    AntiAFK = true, Lag = false, AutoExec = false,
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
        Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 16), Text = "H O O P   F O R   N B A   S T A R S",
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
-- Game data and remotes
-- ============================================================
loading.set(0.5, "Reading game data")

local G = {}

function G.lower(s) return string.lower(tostring(s or "")) end

local core = RS:FindFirstChild("HoopCore") or RS:WaitForChild("HoopCore", 15)

function G.module(folderName, moduleName)
    local ok, result = pcall(function() return require(core:FindFirstChild(folderName):FindFirstChild(moduleName)) end)
    if ok and type(result) == "table" then return result end
    return nil
end

function G.remotes() return core and core:FindFirstChild("RemoteObjects") end

function G.remote(name)
    local folder = G.remotes()
    return folder and folder:FindFirstChild(name)
end

-- call a RemoteFunction (or fire a RemoteEvent) and keep every returned value
function G.call(name, ...)
    local r = G.remote(name)
    if not r then return nil end
    if r:IsA("RemoteEvent") then
        r:FireServer(...)
        return table.pack(true)
    end
    return table.pack(r:InvokeServer(...))
end

function G.describe(value, depth)
    if type(value) == "string" then return '"' .. value .. '"' end
    if type(value) ~= "table" then return tostring(value) end
    if (depth or 0) >= 3 then return "{...}" end
    local parts = {}
    for k, v in pairs(value) do
        parts[#parts + 1] = tostring(k) .. "=" .. G.describe(v, (depth or 0) + 1)
        if #parts >= 14 then parts[#parts + 1] = "..." break end
    end
    return "{" .. table.concat(parts, ", ") .. "}"
end

function G.describePacked(packed)
    if not packed then return "remote not found" end
    local parts = {}
    for i = 1, packed.n do parts[#parts + 1] = G.describe(packed[i]) end
    return #parts > 0 and table.concat(parts, ", ") or "(nothing)"
end

-- did the server accept this request ?
function G.accepted(packed)
    if not packed then return false end
    local a = packed[1]
    if type(a) == "table" then
        for _, key in ipairs({ "ok", "Ok", "success", "Success" }) do
            if a[key] ~= nil then return a[key] == true end
        end
        return a.error == nil and a.Error == nil
    end
    return a == true or type(a) == "number"
end

function G.short(n)
    if type(n) ~= "number" then return "?" end
    local units = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
    local i = 1
    while math.abs(n) >= 1000 and i < #units do n, i = n / 1000, i + 1 end
    if i == 1 then return tostring(math.floor(n)) end
    return string.format("%.2f%s", n, units[i])
end

function G.cash()
    for _, key in ipairs({ "Cash", "Money", "Coins" }) do
        local v = LP:GetAttribute(key)
        if type(v) == "number" then return v end
    end
    local stats = LP:FindFirstChild("leaderstats")
    if stats then
        for _, item in ipairs(stats:GetChildren()) do
            local n = G.lower(item.Name)
            if (n:find("cash") or n:find("money") or n:find("coin") or n:find("%$")) and type(item.Value) == "number" then
                return item.Value
            end
        end
    end
    return nil
end

-- ---------------- worlds ----------------
local WORLD_FALLBACK = {
    { "World 1", 0 }, { "Retro World", -12000 }, { "All-Star World", -24000 }, { "Streetball World", 12000 },
    { "Finals World", 24000 }, { "Beach World", 36000 }, { "Jungle World", 48000 }, { "Queens World", 56000 },
    { "Global World", 64000 }, { "College World", -36000 },
}
local worldModule = G.module("Config", "Worlds")

function G.worlds()
    local list = {}
    if worldModule and worldModule.List then
        for i = 1, (worldModule.Count or #worldModule.List) do
            local w = worldModule.List[i]
            if w then list[#list + 1] = { id = i, name = w.Name, dz = w.DZ } end
        end
    end
    if #list > 0 then return list end
    for i, w in ipairs(WORLD_FALLBACK) do
        if i == 1 or (i == 2 and RS:GetAttribute("W2Off") ~= true) or (i > 2 and RS:GetAttribute("W" .. i .. "On") == true) then
            list[#list + 1] = { id = i, name = w[1], dz = w[2] }
        end
    end
    return list
end

function G.world()
    local v = LP:GetAttribute("World")
    if v == true then return 2 end
    v = math.floor(tonumber(v) or 1)
    return math.clamp(v, 1, #WORLD_FALLBACK)
end

function G.dz(id) return WORLD_FALLBACK[id] and WORLD_FALLBACK[id][2] or 0 end

function G.unlocked(id)
    return id == 1 or LP:GetAttribute("W" .. id .. "Unlocked") == true
end

function G.root()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

function G.moveTo(position)
    local root = G.root()
    if not root then return false end
    pcall(function() LP:RequestStreamAroundAsync(position) end)
    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    root.CFrame = CFrame.new(position, position + Vector3.new(0, 0, -1))
    return true
end

-- the shooting pad of a world (game config: floor 2.5, lane start z -45)
function G.padPosition(world) return Vector3.new(0, 5.6, -45 + G.dz(world)) end

function G.onPad(world)
    local root = G.root()
    if not root then return false end
    local p = root.Position
    local z = p.Z - G.dz(world)
    return math.abs(p.X) <= 40.5 and z >= -50.5 and z <= -39.5 and p.Y >= 1.5 and p.Y <= 10.5
end

function G.travelRemote()
    local folder = G.remotes()
    if not folder then return nil end
    for _, r in ipairs(folder:GetChildren()) do
        local n = G.lower(r.Name)
        local looks = n:find("travel") or n:find("teleport") or n:find("portal")
        local risky = n:find("buy") or n:find("ticket") or n:find("unlock") or n:find("ready") or n:find("welcome")
        if looks and not risky and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then return r end
    end
    return nil
end

-- returns true when the game really counts you in that world
function G.travel(id)
    local r = G.travelRemote()
    if r then
        pcall(function()
            if r:IsA("RemoteEvent") then r:FireServer(id) else r:InvokeServer(id) end
        end)
        local limit = os.clock() + 2.5
        while G.world() ~= id and os.clock() < limit do task.wait(0.2) end
    end
    -- the game may also pick the world from where you stand
    G.moveTo(G.padPosition(id))
    local settle = os.clock() + 2
    repeat task.wait(0.25) until G.world() == id or os.clock() > settle
    return G.world() == id
end

-- ---------------- shot timing ----------------
local shotMath = G.module("Shared", "ShotMath")
local economy = G.module("Config", "Economy")
G.timingSource = (shotMath and shotMath.MeterHalfPeriod) and "game module" or "built-in estimate"

-- the meter is at its peak (PERFECT) at half of its period
function G.meterTarget()
    local target = 1.245
    if shotMath and type(shotMath.MeterHalfPeriod) == "number" then
        target = shotMath.MeterHalfPeriod
        local cycle = shotMath.MeterCycle or target * 2
        local after = economy and economy.Meter and economy.Meter.AcceptAfter or 0
        local guard = 0
        while target < after and guard < 10 do
            target, guard = target + cycle, guard + 1
        end
    end
    return target
end

function G.shotId(packed)
    if not packed then return nil end
    local a, b = packed[1], packed[2]
    if type(a) == "number" then return a end
    if a == true and type(b) == "number" then return b end
    local function read(t)
        if type(t) ~= "table" then return nil end
        for _, key in ipairs({ "Id", "id", "ShotId", "shotId", "Shot", "shot", "Seq", "seq" }) do
            if type(t[key]) == "number" then return t[key] end
        end
        for _, v in pairs(t) do
            if type(v) == "table" then
                for _, key in ipairs({ "Id", "id", "ShotId", "shotId" }) do
                    if type(v[key]) == "number" then return v[key] end
                end
            end
        end
        return nil
    end
    if type(a) == "table" then
        if a.ok == false or a.success == false then return nil end
        return read(a)
    end
    if a == true then return read(b) end
    return nil
end

-- look for something inside a server answer
function G.search(value, test, depth)
    if type(value) ~= "table" or (depth or 0) > 4 then return nil end
    for k, v in pairs(value) do
        local found = test(k, v)
        if found ~= nil then return found end
        found = G.search(v, test, (depth or 0) + 1)
        if found ~= nil then return found end
    end
    return nil
end

local RATINGS = { ["PERFECT!"] = true, ["GREAT!"] = true, ["GOOD"] = true, ["BAD"] = true }
function G.rating(packed)
    return G.search(packed, function(_, v) if type(v) == "string" and RATINGS[v] then return v end end)
end

function G.isNew(packed)
    return G.search(packed, function(k, v)
        local n = G.lower(k)
        if v == true and (n == "new" or n == "isnew" or n == "newballer" or n == "firsttime" or n == "isfirst") then return true end
    end) == true
end

function G.numberField(packed, names)
    return G.search(packed, function(k, v)
        if type(v) == "number" and names[G.lower(k)] then return v end
    end)
end

-- ---------------- balls ----------------
local ballModule = G.module("Config", "Balls")
local BALL_PRICES = {
    0, 460, 3000, 20000, 140000, 930000, 6400000, 45000000, 310000000, 2100000000,
    15000000000, 110000000000, 750000000000, 5500000000000, 92000000000000, 520000000000000,
    2500000000000000, 3.4e16, 1.8e17, 8.5e17, 5.4e18, 7.3e19, 4.7e20, 3.4e21, 1.9e22, 1.9e23, 1.5e24, 4.5e24, 5.2e25, 5e26,
}
function G.ballPrice(i)
    local item = ballModule and ballModule.List and ballModule.List[i]
    if item then return item.Price end
    return BALL_PRICES[i]
end

-- ============================================================
-- Config (save / load)
-- ============================================================
local CONFIG_FILE = "iWiseeHub_HoopStars.json"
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
    Position = UDim2.fromOffset(19, 28), Size = UDim2.fromOffset(220, 12), Text = "HOOP FOR NBA STARS",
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
    Position = UDim2.new(1, -166, 1, -26), Size = UDim2.fromOffset(150, 20), Text = "SHOTS  0", TextSize = 11,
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
local S = { shots = 0, perfect = 0, new = 0, rating = "-", status = "off", offset = 1, sinceNew = 0,
    startReply = "-", releaseReply = "-", log = {}, bought = { hoop = 0, ball = 0, court = 0 } }

local function addLog(text)
    S.log[#S.log + 1] = text
    if #S.log > 40 then table.remove(S.log, 1) end
end

-- ---------------- perfect shot ----------------
local OFFSETS = { 0, 150, -150, 300, -300, 450 }
local function releaseDelay()
    return math.clamp(State.Release + OFFSETS[S.offset], 0, 1500) / 1000
end

-- without the game module the meter time is only an estimate, so it is searched too
local AIMS = { 0, -100, 100, -200, 200, -300, 300, -400, 400, -500, 500 }
local aimIndex, misses = 1, 0
local function aimSearch()
    if G.timingSource == "game module" then return 0 end
    return AIMS[aimIndex]
end

local startFails = 0
local function shooting() return State.Shot or State.Index end

local function waitUntil(t)
    while alive() and os.clock() < t do
        local left = t - os.clock()
        task.wait(left > 0.06 and left - 0.04 or 0)
    end
end

local travelPaused = 0
local function nextWorld()
    if os.clock() < travelPaused then return end
    local open = {}
    for _, w in ipairs(G.worlds()) do
        if G.unlocked(w.id) then open[#open + 1] = w end
    end
    if #open < 2 then return end
    local current, pick = G.world(), open[1]
    for _, w in ipairs(open) do
        if w.id > current then pick = w break end
    end
    if G.travel(pick.id) then
        toast("Auto Index", "Hunting in " .. pick.name, "indexWorld", 3)
    else
        travelPaused = os.clock() + 300
        toast("Auto Index", "Could not switch world. Use the portal once.", "indexFail", 60)
    end
end

local function shootOnce()
    if not (G.remote("ShotStart") and G.remote("ShotRelease") and G.remote("ShotDone")) then
        S.status = "shot remotes not found"
        return 3
    end
    local world = G.world()
    if not G.onPad(world) then
        S.status = "moving to the shot pad"
        if not G.moveTo(G.padPosition(world)) then
            S.status = "waiting for your character"
            return 1
        end
        task.wait(0.7)
    end
    local target = math.max(0.05, G.meterTarget() + (State.Aim + aimSearch()) / 1000)
    local delay = releaseDelay()
    S.status = "starting a shot"
    local t0 = os.clock()
    local reply = G.call("ShotStart")
    S.startReply = G.describePacked(reply)
    local id = G.shotId(reply)
    if id == nil then
        startFails = startFails + 1
        S.status = "shot refused, retrying"
        if startFails == 6 then
            toast("Auto Shot", "The game keeps refusing. Stand in the shot lane, or copy game info.", "refused", 60)
        end
        return math.min(1 + startFails * 0.5, 4)
    end
    startFails = 0
    S.status = "aiming"
    waitUntil(t0 + target + delay)
    if not alive() then return end
    local result = G.call("ShotRelease", id, target, false)
    S.releaseReply = G.describePacked(result)
    S.shots = S.shots + 1
    countLabel.Text = "SHOTS  " .. S.shots

    local rating = G.rating(result)
    S.rating = rating or "not reported"
    if rating == "PERFECT!" then
        S.perfect = S.perfect + 1
        misses = 0
    elseif rating then
        misses = misses + 1
        if G.timingSource ~= "game module" and misses % 3 == 0 then aimIndex = aimIndex % #AIMS + 1 end
        S.offset = S.offset % #OFFSETS + 1
        addLog("rating " .. rating .. " at delay " .. math.floor(delay * 1000) .. " ms")
    end

    local new = G.isNew(result)
    if new then S.new, S.sinceNew = S.new + 1, 0 else S.sinceNew = S.sinceNew + 1 end

    local hold = State.Pause
    local distance = G.numberField(result, { distance = true, dl = true })
    if distance and shotMath and shotMath.FlightTime then
        local ok, flight = pcall(shotMath.FlightTime, distance, world)
        if ok and type(flight) == "number" then hold = math.max(hold, flight + 0.6) end
    end
    if new then hold = hold + 4.5 end
    S.status = "ball in the air"
    waitUntil(os.clock() + math.min(hold, 20))
    if not alive() then return end
    G.call("ShotDone", id)

    if State.Index and S.sinceNew >= State.PerWorld then
        S.sinceNew = 0
        S.status = "switching world"
        nextWorld()
    end
    return 0.4
end

-- ---------------- shop ----------------
local ownedBall = {}
local function buyBall()
    if not G.remote("BallBuy") then return end
    local world = G.world()
    local first, last = (world - 1) * 30 + 1, world * 30
    local best = LP:GetAttribute("ArenaBest")
    if type(best) == "number" then
        local firstArena = (world - 1) * 15 + 1
        last = math.min(last, math.max(firstArena, best + 1) * 2)
    end
    for i = last, math.max(first, (ownedBall[world] or 0) + 1), -1 do
        if not (alive() and State.Ball) then return end
        local money, price = G.cash(), G.ballPrice(i)
        if not (money and price) or price <= money then
            local reply = G.call("BallBuy", i)
            local after = G.cash()
            if G.accepted(reply) or (money and after and after < money) then
                ownedBall[world] = i
                S.bought.ball = S.bought.ball + 1
                addLog("ball " .. i .. " -> " .. G.describePacked(reply))
                return
            end
            task.wait(0.35)
        end
    end
end

local function buySimple(remoteName, key)
    local reply = G.call(remoteName)
    if G.accepted(reply) then S.bought[key] = S.bought[key] + 1 end
    return reply
end

-- ---------------- train bonus ----------------
local claimed, trainTaps, lateButtons, tapped = {}, 0, {}, setmetatable({}, { __mode = "k" })

local function readId(v)
    if type(v) == "number" then return v end
    if type(v) == "table" then
        for _, key in ipairs({ "id", "Id", "bubble", "Bubble", "BubbleId", "bubbleId" }) do
            if type(v[key]) == "number" then return v[key] end
            if type(v[key]) == "table" then return readId(v[key]) end
        end
    end
    return nil
end

local function bubbleFrom(remoteName, ...)
    local name = G.lower(remoteName)
    local args = table.pack(...)
    if name:find("bubble") then
        for i = 1, args.n do
            local id = readId(args[i])
            if id then return id end
        end
        return nil
    end
    if not name:find("train") then return nil end
    local said = false
    for i = 1, args.n do
        local v = args[i]
        if type(v) == "string" and G.lower(v):find("bubble") then
            said = true
        elseif type(v) == "table" then
            for key, inner in pairs(v) do
                if G.lower(key):find("bubble") then
                    local id = readId(inner)
                    if id then return id end
                    said = true
                end
                if type(inner) == "string" and G.lower(inner):find("bubble") then said = true end
            end
        end
    end
    if said then
        for i = 1, args.n do
            local id = readId(args[i])
            if id then return id end
        end
    end
    return nil
end

local function onRemoteEvent(remoteName, ...)
    local args = table.pack(...)
    local lname = G.lower(remoteName)
    if lname:find("bubble") or lname:find("train") or lname:find("index") or lname:find("shot") then
        addLog("event " .. remoteName .. " : " .. G.describePacked(args))
    end
    if not State.Train then return end
    local id = bubbleFrom(remoteName, ...)
    if id and not claimed[id] then
        claimed[id] = true
        task.wait(0.35)
        if alive() and State.Train then
            G.call("TrainingClaim", id)
            trainTaps = trainTaps + 1
        end
    end
end

local function hookRemote(r)
    if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
        connect(r.OnClientEvent, function(...)
            if alive() then onRemoteEvent(r.Name, ...) end
        end)
    end
end

-- backup: tap a bubble button on screen
local BANNED = { "buy", "shop", "pass", "robux", "leave", "stop", "exit", "close", "quit", "cancel", "back", "skip", "product" }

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

local function bubbleButton(btn)
    local text = G.lower(btn.Name) .. " " .. G.lower(btn.Parent and btn.Parent.Name)
    local layer = layerOf(btn)
    text = text .. " " .. G.lower(layer and layer.Name)
    if btn:IsA("TextButton") then text = text .. " " .. G.lower(btn.Text) end
    for _, word in ipairs(BANNED) do
        if text:find(word, 1, true) then return false end
    end
    return text:find("bubble", 1, true) ~= nil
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
            local input = game:GetService("VirtualInputManager")
            local inset = game:GetService("GuiService"):GetGuiInset()
            local screen = layerOf(btn)
            local at = btn.AbsolutePosition + btn.AbsoluteSize / 2
            local y = at.Y + ((screen and screen:IsA("ScreenGui") and screen.IgnoreGuiInset) and 0 or inset.Y)
            input:SendMouseButtonEvent(at.X, y, 0, true, game, 0)
            input:SendMouseButtonEvent(at.X, y, 0, false, game, 0)
        end)
    end
end

local function considerButton(d)
    if d:IsA("GuiButton") and bubbleButton(d) then lateButtons[d] = true end
end

local function tapStep()
    for btn in pairs(lateButtons) do
        if not btn.Parent then
            lateButtons[btn] = nil
        elseif shown(btn) and (not tapped[btn] or os.clock() - tapped[btn] > 5) then
            tapped[btn] = os.clock()
            trainTaps = trainTaps + 1
            tapButton(btn)
        end
    end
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

local function reduceLag(on)
    local Lighting = game:GetService("Lighting")
    if on then
        if lag.conn then return end
        lag.shadows = Lighting.GlobalShadows
        Lighting.GlobalShadows = false
        lag.conn = connect(workspace.DescendantAdded, function(d)
            if State.Lag then pcall(lagItem, d) end
        end)
        task.spawn(function()
            for _, holder in ipairs({ Lighting, workspace }) do
                for index, d in ipairs(holder:GetDescendants()) do
                    if not (alive() and State.Lag) then return end
                    pcall(lagItem, d)
                    if index % 1500 == 0 then task.wait() end
                end
            end
        end)
    else
        if not lag.conn then return end
        lag.conn:Disconnect()
        lag.conn = nil
        for d in pairs(lag.saved) do pcall(function() d.Enabled = true end) end
        lag.saved = {}
        if lag.shadows ~= nil then Lighting.GlobalShadows = lag.shadows end
    end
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

-- ============================================================
-- Page contents
-- ============================================================
local homePage = addTab("HOME")
local shotPage = addTab("SHOOT")
local shopPage = addTab("SHOP")
local worldPage = addTab("WORLD")
local serverPage = addTab("SERVER")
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
local sessionInfo = addInfo(homePage, 96)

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
        "World:  " .. G.world() .. "   |   Best arena:  " .. tostring(LP:GetAttribute("ArenaBest") or "?") .. "\n" ..
        "Cash:  " .. G.short(G.cash())
end

addButton(homePage, "COPY PLAYER INFO", function()
    homeText()
    copyText(LP.DisplayName .. " (@" .. LP.Name .. ") ID " .. LP.UserId .. "\n" .. playerInfo.Text .. "\n" ..
        executorInfo.Text .. "\n" .. sessionInfo.Text)
end)

-- SHOOT
addToggle(shotPage, "Auto Perfect Shot", "Shoots and releases at the meter peak", "Shot", function() startFails = 0 end)
local shotInfo = addInfo(shotPage, 54)
addStepper(shotPage, "Release Delay", "Release", 0, 1500, 50, "ms")
addStepper(shotPage, "Aim Adjust", "Aim", -600, 600, 50, "ms")
addStepper(shotPage, "Pause after shot", "Pause", 1, 15, 1, "s")
addToggle(shotPage, "Auto Index", "Keeps shooting and rotates worlds for new ballers", "Index", function() S.sinceNew, startFails = 0, 0 end)
addStepper(shotPage, "Shots before switching", "PerWorld", 5, 100, 5)
addToggle(shotPage, "Auto Claim Index", "Claims the index rewards", "ClaimIndex")
addToggle(shotPage, "Auto Tap Train Bonus", "Grabs the training bubbles", "Train")

-- SHOP
addToggle(shopPage, "Auto Equip Best", "Equips your best ballers on the court", "Equip")
addToggle(shopPage, "Auto Buy Hoop", "Buys the next hoop when you can", "Hoop")
addToggle(shopPage, "Auto Buy Ball", "Buys the best ball you can afford", "Ball")
addToggle(shopPage, "Auto Buy Court", "Upgrades the court when you can", "Court")
addToggle(shopPage, "Auto Claim Winter", "Claims winter event rewards", "Winter")
local shopInfo = addInfo(shopPage, 40)

-- WORLD
local worldInfo = addInfo(worldPage, 40)
local worldButtons, worldBusy = {}, false
for _, w in ipairs(G.worlds()) do
    worldButtons[w.id] = { name = w.name, button = addButton(worldPage, "TP  " .. string.upper(w.name), function()
        if worldBusy then return end
        if not G.unlocked(w.id) then
            toast("Locked", w.name .. " is not unlocked yet.", "locked" .. w.id, 2)
            return
        end
        worldBusy = true
        task.spawn(function()
            local ok, arrived = pcall(G.travel, w.id)
            worldBusy = false
            if ok and arrived then
                toast("Teleport", "Now in " .. w.name, "tp" .. w.id, 1)
            else
                toast("Teleport", "Moved there, but the game still counts another world. Use the portal once.", "tpw", 3)
            end
        end)
    end) }
end

-- SERVER
addButton(serverPage, "REJOIN", rejoin)
addButton(serverPage, "SERVER HOP", function() changeServer(false) end)
addButton(serverPage, "SMALL SERVER", function() changeServer(true) end)
addToggle(serverPage, "Auto Execute on Rejoin", "Loads this hub again after a teleport", "AutoExec", function(on)
    if on and not (queueTeleport and type(SOURCE) == "string") then
        toast("Auto Execute", "This executor does not support it.", "noQueue", 3)
    elseif on then
        saveConfig()
    end
end)
local serverInfo = addInfo(serverPage, 54)

-- SETTINGS
addToggle(settingPage, "Anti AFK", "Prevents the idle kick", "AntiAFK")
addToggle(settingPage, "Reduce Lag", "Turns off particles, trails and shadows", "Lag", reduceLag)

local function applyState()
    for _, paint in ipairs(painters) do paint() end
    reduceLag(State.Lag)
    S.offset, aimIndex, misses = 1, 1, 0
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
addButton(settingPage, "COPY GAME INFO", function()
    local lines = { "[iWiseeHUB Hoop] executor " .. executor .. " | timing " .. G.timingSource .. " | target " .. G.meterTarget(),
        "ShotStart: " .. S.startReply, "ShotRelease: " .. S.releaseReply, "remotes:" }
    local folder = G.remotes()
    for _, r in ipairs(folder and folder:GetChildren() or {}) do
        lines[#lines + 1] = "  " .. r.Name .. " (" .. r.ClassName .. ")"
    end
    lines[#lines + 1] = "attributes: " .. G.describe(LP:GetAttributes())
    lines[#lines + 1] = "log:"
    for _, l in ipairs(S.log) do lines[#lines + 1] = "  " .. l end
    lines[#lines + 1] = "train buttons:"
    local playerGui = LP:FindFirstChild("PlayerGui")
    for _, d in ipairs(playerGui and playerGui:GetDescendants() or {}) do
        if d:IsA("GuiButton") then
            local path, node = d.Name, d.Parent
            while node and node ~= playerGui do path = node.Name .. "." .. path node = node.Parent end
            local p = G.lower(path)
            if p:find("train") or p:find("bubble") or p:find("index") then lines[#lines + 1] = "  " .. path end
        end
    end
    copyText(table.concat(lines, "\n"))
end)
local settingInfo = addInfo(settingPage, 66)
settingInfo.Text = "RightShift (PC) or the round iW button (mobile) shows the hub again.\n" ..
    "Press × twice to unload everything.\nShot timing: " .. G.timingSource

-- ============================================================
-- Loops
-- ============================================================
local function loop(interval, fn)
    task.spawn(function()
        while alive() do
            local ok, result = pcall(fn)
            if not ok then
                warn("[iWiseeHUB] " .. tostring(result))
                task.wait(2)
                result = nil
            end
            task.wait(type(result) == "number" and result or interval)
        end
    end)
end

loop(0.5, function()
    if shooting() then return shootOnce() end
    S.status = "off"
end)

local nextEquip, nextClaim = 0, 0
loop(1, function()
    if State.Equip and os.clock() >= nextEquip then
        nextEquip = os.clock() + 20
        G.call("CourtEquipBest")
    end
    if not State.Equip then nextEquip = 0 end
end)
loop(1, function()
    if (State.ClaimIndex or State.Winter) and os.clock() >= nextClaim then
        nextClaim = os.clock() + 20
        if State.ClaimIndex then G.call("IndexClaim") end
        if State.Winter then G.call("WinterClaim") end
    end
    if not (State.ClaimIndex or State.Winter) then nextClaim = 0 end
end)
loop(3, function() if State.Hoop then buySimple("HoopBuy", "hoop") end end)
loop(3, function() if State.Court then buySimple("CourtUpgrade", "court") end end)
loop(2, function()
    if State.Ball then
        buyBall()
        return 15
    end
end)
loop(0.3, function() if State.Train then tapStep() end end)

loop(0.5, function()
    homeText()
    shotInfo.Text = string.format("Status: %s\nShots %d   |   Perfect %d   |   New ballers %d\nLast rating: %s   |   release %d ms",
        S.status, S.shots, S.perfect, S.new, S.rating, math.floor(releaseDelay() * 1000))
    shopInfo.Text = string.format("Bought  |  Hoop %d   Ball %d   Court %d\nTrain bubbles grabbed: %d",
        S.bought.hoop, S.bought.ball, S.bought.court, trainTaps)
    local world = G.world()
    worldInfo.Text = "You are in world " .. world .. "\nLocked worlds must be bought in the game first."
    for id, entry in pairs(worldButtons) do
        entry.button.Text = (id == world and "HERE  " or (G.unlocked(id) and "TP  " or "LOCKED  ")) .. string.upper(entry.name)
        entry.button.TextTransparency = G.unlocked(id) and 0 or 0.55
    end
    serverInfo.Text = "Players: " .. #Players:GetPlayers() .. "\nServer ID: " .. (game.JobId ~= "" and game.JobId or "-") ..
        "\nAuto execute: " .. (queueTeleport and (State.AutoExec and "on" or "ready") or "not supported")
    if shooting() then setStatus((State.Index and "Auto Index: " or "Auto Shot: ") .. S.status)
    else setStatus("Ready") end
end)

-- remote events and bubble buttons
task.spawn(function()
    local folder = G.remotes() or (core and core:WaitForChild("RemoteObjects", 20))
    if folder and alive() then
        for _, r in ipairs(folder:GetDescendants()) do hookRemote(r) end
        connect(folder.DescendantAdded, hookRemote)
    end
    local playerGui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 20)
    if playerGui and alive() then
        for _, d in ipairs(playerGui:GetDescendants()) do considerButton(d) end
        connect(playerGui.DescendantAdded, considerButton)
    end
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
    unload()
end

local restored = readConfig()
if restored then applyState() end

selectTab("HOME")
homeText()
loading.set(1, "Ready")
task.wait(0.4)
loading.close()
setVisible(true)
toast("iWiseeHUB", restored and "Loaded with your saved config." or "Loaded. Turn on what you need.", "ready", 1)
]==]

local run = loadstring or load
local chunk, problem = run(source, "iWiseeHUB")
if not chunk then error("iWiseeHUB could not load: " .. tostring(problem)) end
chunk(source)
