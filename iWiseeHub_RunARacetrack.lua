--[[
    iWiseeHUB  |  Run A Racetrack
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
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local State = {
    Join = false, Race = false, Speed = 95,
    Equip = false, Podium = false, Luck = false, Delay = 3,
    AntiAFK = true,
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
        Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 16), Text = "R U N   A   R A C E T R A C K",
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

local KART_BOX = CFrame.new(0, 1.75, 0.5)
local REST_Y = 1.83
local MPH = 0.62

-- copy of the game's track layouts, used when the executor cannot read the game module
local TRACK_DATA = {
    { name = "Grand Circuit", LAPS = 2, LEN = 4327.52109,
      SEG = {
        {0,718,0,-230,111,0,0,0,"asph","main"},
        {718,348.71678,-0.00900901,488,111,0,8.6,0,"asph","speedway"},
        {1066.71678,978,0,488,-111,-3.1415927,0,0,"asph","hills"},
        {2044.71678,113.09734,-0.02777778,-490,-111,-3.1415927,6.5,1,"dirt","berm1"},
        {2157.81412,190,0,-490,-39,-6.2831853,0,0,"dirt","dirt1"},
        {2347.81412,35.60472,-0.01666667,-300,-39,-6.2831853,3.6,1,"dirt","a"},
        {2383.41884,35.60472,0.01666667,-266.44843,-49.25775,-6.8765973,3.6,1,"dirt","a"},
        {2419.02355,108.69685,0,-232.89685,-59.51549,-6.2831853,0,0,"dirt","s"},
        {2527.72041,50.26548,0.01666667,-124.2,-59.51549,-6.2831853,4.2,1,"dirt","a"},
        {2577.98589,50.26548,-0.01666667,-79.61131,-39.66333,-5.4454273,4.2,1,"dirt","a"},
        {2628.25137,70.02262,0,-35.02262,-19.81116,-6.2831853,0,0,"dirt","s"},
        {2698.27399,50.26548,-0.01666667,35,-19.81116,-6.2831853,4.2,1,"dirt","a"},
        {2748.53947,50.26548,0.01666667,79.58869,-39.66333,-7.1209433,4.2,1,"dirt","a"},
        {2798.80496,65.8,0,124.17738,-59.51549,-6.2831853,0,0,"dirt","s"},
        {2864.60496,35.60472,0.01666667,189.97738,-59.51549,-6.2831853,3.6,1,"dirt","a"},
        {2900.20967,35.60472,-0.01666667,223.52895,-49.25775,-5.6897734,3.6,1,"dirt","a"},
        {2935.81439,64.91947,0,257.08053,-39,-6.2831853,0,0,"dirt","s"},
        {3000.73386,122.52211,0.02564103,322,-39,-6.2831853,6.5,1,"dirt","berm2"},
        {3123.25598,210,0,322,39,-3.1415927,0,0,"asph","jump"},
        {3333.25598,35.60472,-0.01666667,112,39,-3.1415927,3,0,"asph","a"},
        {3368.86069,35.60472,0.01666667,78.44843,49.25775,-3.7350046,3,0,"asph","a"},
        {3404.46541,79.89685,0,44.89685,59.51549,-3.1415927,0,0,"asph","s"},
        {3484.36226,50.26548,0.01666667,-35,59.51549,-3.1415927,3.4,0,"asph","a"},
        {3534.62774,50.26548,-0.01666667,-79.58869,39.66333,-2.3038346,3.4,0,"asph","a"},
        {3584.89323,210.8,0,-124.17738,19.81116,-3.1415927,0,0,"asph","doubles"},
        {3795.69323,34.4005,-0.01666667,-334.97738,19.81116,-3.1415927,2.4,0,"asph","a"},
        {3830.09372,34.4005,0.01666667,-367.52392,29.40558,-3.7149343,2.4,0,"asph","a"},
        {3864.49422,89.92954,0,-400.07046,39,-3.1415927,0,0,"asph","s"},
        {3954.42376,113.09734,-0.02777778,-490,39,-3.1415927,5.5,0,"asph","last"},
        {4067.52109,260,0,-490,111,-6.2831853,0,0,"asph","home"},
      },
      HILLS = {{1269.71678,135,0,100,10},{1594.71678,40,0,40,3.2},{1674.71678,40,0,40,3.2},{1754.71678,40,0,40,3.2},{2179.81412,20,0,20,1.3},{2219.81412,20,0,20,1.3},{2259.81412,20,0,20,1.3},{3151.25598,52,36,62,6.5},{3602.89323,38,0,38,3.8},{3678.89323,38,0,38,3.8}} },
    { name = "Sky Bridge", LAPS = 3, LEN = 3686.98886,
      SEG = {
        {0,640,0,-230,111,0,0,0,"asph","main"},
        {640,235.61945,-0.01333333,410,111,0,8,0,"asph","t1"},
        {875.61945,245,0,410,-39,-3.1415927,0,0,"asph","under"},
        {1120.61945,42.76057,0.01428571,165,-39,-3.1415927,3,0,"asph","e1"},
        {1163.38002,42.76057,-0.01428571,124.84965,-51.65936,-2.5307274,3,0,"asph","e1"},
        {1206.14058,99.6993,0,84.6993,-64.31871,-3.1415927,0,0,"asph","s"},
        {1305.83988,61.49522,-0.01428571,-15,-64.31871,-3.1415927,4,0,"asph","e2"},
        {1367.3351,61.49522,0.01428571,-68.8849,-39,-4.0200958,4,0,"asph","e2"},
        {1428.83033,22,0,-122.7698,-13.68129,-3.1415927,0,0,"asph","s"},
        {1450.83033,42.76057,0.01428571,-144.7698,-13.68129,-3.1415927,3,0,"asph","e3"},
        {1493.59089,42.76057,-0.01428571,-184.92015,-26.34064,-2.5307274,3,0,"asph","e3"},
        {1536.35146,154.92949,0,-225.07051,-39,-3.1415927,0,0,"asph","s"},
        {1691.28095,131.94689,-0.02380952,-380,-39,-3.1415927,6.5,0,"asph","hook"},
        {1823.22785,510,0,-380,45,-6.2831853,0,0,"asph","climb"},
        {2333.22785,245.04423,-0.01282051,130,45,-6.2831853,4.5,0,"asph","sky"},
        {2578.27207,560,0,130,-111,-9.424778,0,0,"asph","crest"},
        {3138.27207,348.71678,-0.00900901,-430,-111,-9.424778,8.6,0,"asph","bowl"},
        {3486.98886,200,0,-430,111,-12.5663706,0,0,"asph","home"},
      },
      HILLS = {{262,48,0,48,4},{358,48,0,48,4},{1901.22785,42,0,42,3.4},{1985.22785,42,0,42,3.4},{2069.22785,42,0,42,3.4},{2221.22785,112,245.04423,112,14},{2768.27207,95,0,95,8.5}} },
    { name = "Dirt Rally", LAPS = 2, LEN = 3008.44239,
      SEG = {
        {0,675,0,-230,111,0,0,0,"dirt","main"},
        {675,94.24778,-0.01666667,445,111,0,6,1,"dirt","t1"},
        {769.24778,106,0,505,51,-1.5707963,0,0,"dirt","leg1"},
        {875.24778,106.81415,-0.02941176,505,-55,-1.5707963,6,1,"dirt","h1"},
        {982.06193,59,0,437,-55,-4.712389,0,0,"dirt","leg2"},
        {1041.06193,106.81415,0.02941176,437,4,-4.712389,6,1,"dirt","h2"},
        {1147.87608,81,0,369,4,-1.5707963,0,0,"dirt","leg3"},
        {1228.87608,53.40708,-0.02941176,369,-77,-1.5707963,4.5,1,"dirt","c1"},
        {1282.28316,243,0,335,-111,-3.1415927,0,0,"dirt","whoops"},
        {1525.28316,59.69026,-0.02631579,92,-111,-3.1415927,4.5,1,"dirt","c2"},
        {1584.97342,73,0,54,-73,-4.712389,0,0,"dirt","leg4"},
        {1657.97342,169.646,0.01851852,54,-0,-4.712389,6,1,"dirt","bowl"},
        {1827.61942,73,0,-54,-0,-1.5707963,0,0,"dirt","leg5"},
        {1900.61942,59.69026,-0.02631579,-54,-73,-1.5707963,4.5,1,"dirt","c3"},
        {1960.30968,60,0,-92,-111,-3.1415927,0,0,"dirt","s"},
        {2020.30968,59.69026,-0.02631579,-152,-111,-3.1415927,4.5,1,"dirt","c4"},
        {2079.99994,75,0,-190,-73,-4.712389,0,0,"dirt","leg6"},
        {2154.99994,119.38052,0.02631579,-190,2,-4.712389,6,1,"dirt","h3"},
        {2274.38046,75,0,-266,2,-1.5707963,0,0,"dirt","leg7"},
        {2349.38046,59.69026,-0.02631579,-266,-73,-1.5707963,4.5,1,"dirt","c5"},
        {2409.07072,126,0,-304,-111,-3.1415927,0,0,"dirt","south"},
        {2535.07072,70.68583,-0.02222222,-430,-111,-3.1415927,5,1,"dirt","c6"},
        {2605.75656,132,0,-475,-66,-4.712389,0,0,"dirt","leg8"},
        {2737.75656,70.68583,-0.02222222,-475,66,-4.712389,5,1,"dirt","last"},
        {2808.44239,200,0,-430,111,-6.2831853,0,0,"dirt","home"},
      },
      HILLS = {{140,35,0,35,3},{270,60,40,60,7},{455,36,0,36,3.2},{777.24778,45,0,45,4},{1151.87608,36,0,36,2.8},{1320.28316,24.5,0,24.5,1.9},{1369.28316,24.5,0,24.5,1.9},{1418.28316,24.5,0,24.5,1.9},{1467.28316,24.5,0,24.5,1.9},{1584.97342,36,0,36,3},{1828.61942,36,0,36,3},{2080.99994,36,0,36,3},{2275.38046,36,0,36,3},{2450.07072,38,0,38,3.2},{2611.75656,42,36,42,5}} },
}

local function builtinTrack()
    local HW, TOP = 15, 0.12
    local T = {}
    local cur = TRACK_DATA[1]
    T.LEN, T.NAME, T.LAPS = cur.LEN, cur.name, cur.LAPS
    function T.use(i)
        cur = TRACK_DATA[i] or TRACK_DATA[1]
        T.LEN, T.NAME, T.LAPS = cur.LEN, cur.name, cur.LAPS
    end
    -- segment : { start, length, curvature, x, z, heading, bank, bankShape, surface, name }
    function T.seg(s)
        local d = s % cur.LEN
        local list = cur.SEG
        local lo, hi = 1, #list
        while lo < hi do
            local m = math.floor((lo + hi + 1) / 2)
            if list[m][1] <= d then lo = m else hi = m - 1 end
        end
        return list[lo], d - list[lo][1]
    end
    function T.at(s)
        local g, ds = T.seg(s)
        local k, h = g[3], g[6]
        if k == 0 then
            return g[4] + math.cos(h) * ds, g[5] + math.sin(h) * ds, h, 0
        end
        local h2 = h + k * ds
        return g[4] + (math.sin(h2) - math.sin(h)) / k, g[5] - (math.cos(h2) - math.cos(h)) / k, h2, k
    end
    local function ease(x) return 0.5 - math.cos(math.pi * math.clamp(x, 0, 1)) * 0.5 end
    function T.height(s, o)
        local d = s % cur.LEN
        local y = 0
        for _, h in ipairs(cur.HILLS) do
            local u = d - h[1]
            local rise, flat, fall = h[2], h[3], h[4]
            if u >= 0 and u <= rise + flat + fall then
                local w = 1
                if u < rise then w = ease(u / rise)
                elseif u > rise + flat then w = ease((rise + flat + fall - u) / fall) end
                y = y + h[5] * w
            end
        end
        local g, ds = T.seg(s)
        if g[3] ~= 0 then
            local edge = math.min(g[7] > 8 and 70 or 26, g[2] * 0.45)
            local side = g[3] < 0 and o or -o
            local t = math.clamp((side + HW) / (2 * HW), 0, 1.3)
            if g[8] == 1 then t = t * t end
            y = y + g[7] * ease(ds / edge) * ease((g[2] - ds) / edge) * t
        end
        return y + TOP
    end
    function T.pos(s, o, up)
        local x, z, h = T.at(s)
        return Vector3.new(x - math.sin(h) * o, T.height(s, o) + (up or 0), z + math.cos(h) * o)
    end
    function T.normal(s, o)
        local along = T.pos(s + 0.6, o) - T.pos(s - 0.6, o)
        return (T.pos(s, o + 0.6) - T.pos(s, o - 0.6)):Cross(along).Unit
    end
    function T.cf(s, o, up)
        local n = T.normal(s, o)
        local _, _, h = T.at(s)
        local f = Vector3.new(math.cos(h), 0, math.sin(h))
        local u = (f - n * f:Dot(n)).Unit
        return CFrame.fromMatrix(T.pos(s, o) + n * (up or 0), u:Cross(n), n, -u)
    end
    return T
end

local Track, trackSource = nil, "built-in copy"
do
    local ok, m = pcall(function() return require(RS:WaitForChild("KartDrive", 10):WaitForChild("Track", 5)) end)
    if ok and type(m) == "table" and m.use and m.seg and m.at and m.cf then
        Track, trackSource = m, "game module"
    else
        Track = builtinTrack()
    end
end

local function kartGo()
    local folder = RS:FindFirstChild("KartDrive")
    return folder and folder:FindFirstChild("Go")
end
local function trackRemote(name)
    local folder = RS:FindFirstChild("Racetrack")
    folder = folder and folder:FindFirstChild("Remotes")
    return folder and folder:FindFirstChild(name)
end
local function request(...)
    local r = trackRemote("Request")
    if not r then return false end
    r:FireServer(...)
    return true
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
    Position = UDim2.fromOffset(19, 28), Size = UDim2.fromOffset(220, 12), Text = "RUN A RACETRACK",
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
    Position = UDim2.new(1, -166, 1, -26), Size = UDim2.fromOffset(150, 20), Text = "RACES  0", TextSize = 11,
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
-- Race information
-- ============================================================
local gpRaw, gpData = nil, {}
local function hub() return workspace:FindFirstChild("GPHub") end

local function grandPrix()
    local h = hub()
    local raw = h and h:GetAttribute("GP") or "{}"
    if raw ~= gpRaw then
        local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
        gpRaw = raw
        gpData = (ok and type(data) == "table") and data or {}
    end
    return gpData
end

local function useTrack()
    local h = hub()
    pcall(Track.use, h and h:GetAttribute("Track") or 1)
end

-- my cart on the road (a race cart wins over a free-drive one)
local function myKart()
    local folder = workspace:FindFirstChild("DriveKarts")
    if not folder then return nil end
    local found = nil
    for _, m in ipairs(folder:GetChildren()) do
        if m:GetAttribute("Owner") == LP.UserId then
            if m:GetAttribute("Race") ~= nil and m:GetAttribute("Place") == nil then return m end
            found = found or m
        end
    end
    return found
end

local function seatedIn(model)
    local seat = model:FindFirstChild("Seat")
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    if seat and seat.Occupant == hum then return true end
    local part = hum.SeatPart
    return part ~= nil and part == seat
end

local function inRace(model, gp)
    local race = model:GetAttribute("Race")
    return race ~= nil and model:GetAttribute("Place") == nil and (gp.id == nil or race == gp.id)
end

local function started(gp)
    if gp.p == "race" then return true end
    return gp.p == "grid" and gp.e ~= nil and workspace:GetServerTimeNow() >= gp.e
end

-- ============================================================
-- Auto race : drives the cart along the racing line
-- ============================================================
local pilot = nil
local driveState = "off"
local BRAKE, ACCEL, LANE = 55, 54, 6

-- fastest speed that still gets through the corners ahead
local function speedLimit(s, top)
    local limit = top
    for x = 0, 170, 7 do
        local g = Track.seg(s + x)
        local k = math.abs(g[3])
        if k > 0 then
            local grip = (g[9] == "dirt" and 80 or 97) + g[7] * 2.6
            local corner = math.sqrt(grip / k)
            limit = math.min(limit, math.sqrt(corner * corner + 2 * BRAKE * x))
        end
    end
    return limit
end

-- lane to aim for: the inside of the corner that is coming
local function lineAt(s)
    local sum, n = 0, 0
    for x = -20, 50, 10 do
        sum = sum + Track.seg(s + x)[3]
        n = n + 1
    end
    return math.clamp(sum / n * 420, -LANE, LANE)
end

local function startPilot(model, chassis)
    local p = chassis.Position
    local s, o = Track.near(p.X, p.Z)
    local forward = chassis.AssemblyLinearVelocity:Dot(chassis.CFrame.LookVector)
    return { model = model, s = s, o = math.clamp(o, -11, 11), v = math.max(0, forward), last = p, coast = 0 }
end

-- the built-in copy has no "near", so it gets one here
if not Track.near then
    local samples, sampledLen = nil, nil
    function Track.near(x, z)
        if sampledLen ~= Track.LEN then
            samples, sampledLen = {}, Track.LEN
            for d = 0, Track.LEN, 10 do
                local px, pz = Track.at(d)
                samples[#samples + 1] = { d, px, pz }
            end
        end
        local best, s = math.huge, 0
        for _, p in ipairs(samples) do
            local d = (p[2] - x) ^ 2 + (p[3] - z) ^ 2
            if d < best then best, s = d, p[1] end
        end
        local side = 0
        for _ = 1, 4 do
            local px, pz, h, k = Track.at(s)
            local dx, dz = x - px, z - pz
            local along = dx * math.cos(h) + dz * math.sin(h)
            side = dz * math.cos(h) - dx * math.sin(h)
            s = s + math.clamp(along / math.max(1 - side * k, 0.35), -20, 20)
            if math.abs(along) < 0.01 then break end
        end
        return s % Track.LEN, side
    end
end

local function driveStep(dt)
    if not State.Race then pilot, driveState = nil, "off" return end
    local model = myKart()
    local chassis = model and model:FindFirstChild("Chassis")
    if not chassis then pilot, driveState = nil, "waiting for a race" return end
    local gp = grandPrix()
    local finishing = pilot and pilot.model == model and model:GetAttribute("Place") ~= nil
    if not finishing then
        if not inRace(model, gp) then pilot, driveState = nil, "waiting for a race" return end
        if not started(gp) then pilot, driveState = nil, "on the grid" return end
    end
    if chassis.Anchored or not seatedIn(model) then pilot, driveState = nil, "waiting for your seat" return end

    useTrack()
    dt = math.clamp(dt, 1 / 240, 1 / 10)
    if not pilot or pilot.model ~= model or (chassis.Position - pilot.last).Magnitude > 45 then
        pilot = startPilot(model, chassis)
    end

    local top = model:GetAttribute("Top") or 100
    local target = top * State.Speed / 100
    if finishing then
        -- roll to a stop after the finish line, then hand the cart back
        pilot.coast = pilot.coast + dt
        pilot.v = math.max(0, pilot.v - 45 * dt)
        if pilot.v <= 1 or pilot.coast > 3 then driveState = "finished" return end
    else
        local limit = speedLimit(pilot.s, target)
        if pilot.v < limit then
            local ratio = math.min(pilot.v / math.max(target, 1), 1)
            pilot.v = math.min(limit, pilot.v + math.max(8, ACCEL * (1 - ratio ^ 2.4)) * dt)
        else
            pilot.v = math.max(limit, pilot.v - 75 * dt)
        end
    end

    local k = Track.seg(pilot.s)[3]
    pilot.o = pilot.o + (lineAt(pilot.s) - pilot.o) * (1 - math.exp(-dt * 1.4))
    pilot.s = (pilot.s + pilot.v * dt / math.clamp(1 - pilot.o * k, 0.6, 1.4)) % Track.LEN

    local cf = Track.cf(pilot.s, pilot.o, REST_Y - KART_BOX.Y) * KART_BOX
    chassis.CFrame = cf
    chassis.AssemblyLinearVelocity = cf.LookVector * pilot.v
    chassis.AssemblyAngularVelocity = Vector3.new(0, -k * pilot.v, 0)
    pilot.last = cf.Position
    driveState = string.format("driving  %d MPH", math.floor(pilot.v * MPH + 0.5))
end

local driveError = 0
connect(RunService.Heartbeat, function(dt)
    if not alive() then return end
    local ok, err = pcall(driveStep, dt)
    if not ok then
        pilot, driveState = nil, "error (see console)"
        if os.clock() - driveError > 5 then
            driveError = os.clock()
            warn("[iWiseeHUB] drive: " .. tostring(err))
        end
    end
end)

-- ============================================================
-- Auto join, equip best, upgrades
-- ============================================================
local nextJoin, joinTries = 0, 0
local function joinStep()
    if LP:GetAttribute("RaceIn") then joinTries = 0 return end
    local model = myKart()
    if model and inRace(model, grandPrix()) then joinTries = 0 return end
    if os.clock() < nextJoin then return end
    local go = kartGo()
    if not go then
        toast("Auto Join", "Race remote not found.", "noGo", 30)
        return
    end
    nextJoin = os.clock() + 5
    joinTries = joinTries + 1
    go:FireServer("enter")
    if joinTries >= 4 then
        toast("Auto Join", "Still not in. Finish the tutorial or check your carts.", "joinFail", 40)
    end
end

local sent = { equip = 0, podium = 0, luck = 0 }
local function equipBest()
    if request("trackBest") then sent.equip = sent.equip + 1 end
end

local function upgradeStep()
    if State.Podium and request("board", "podium") then sent.podium = sent.podium + 1 end
    if State.Podium and State.Luck then task.wait(0.4) end
    if State.Luck and request("board", "luck") then sent.luck = sent.luck + 1 end
end

-- ============================================================
-- Page contents
-- ============================================================
local racePage = addTab("RACE")
local upgradePage = addTab("UPGRADES")
local settingPage = addTab("SETTINGS")

local nextEquip = 0
addToggle(racePage, "Auto Join Race", "Signs you up for every Grand Prix", "Join", function(on)
    if on then nextJoin, joinTries = 0, 0 end
end)
addToggle(racePage, "Auto Race", "Drives your cart for you once the race starts", "Race")
addStepper(racePage, "Race Speed", "Speed", 70, 110, 5, "%")
local raceInfo = addInfo(racePage, 66)
addButton(racePage, "LEAVE RACE", function()
    State.Join, State.Race = false, false
    local go = kartGo()
    if go then go:FireServer("leave") end
    for _, paint in ipairs(painters) do paint() end
    toast("Race", "Left the race. Auto Join and Auto Race are off.", "left", 2)
end)

addToggle(upgradePage, "Auto Equip Best Cart", "Puts your best carts on the track", "Equip", function(on)
    if on then nextEquip = 0 end
end)
addToggle(upgradePage, "Auto Upgrade Podium", "Buys the podium upgrade when you can", "Podium")
addToggle(upgradePage, "Auto Upgrade Luck", "Buys the luck upgrade when you can", "Luck")
addStepper(upgradePage, "Seconds between upgrades", "Delay", 1, 30, 1)
local upgradeInfo = addInfo(upgradePage, 40)

addToggle(settingPage, "Anti AFK", "Prevents the idle kick", "AntiAFK")
local settingInfo = addInfo(settingPage, 78)
settingInfo.Text = "RightShift (PC) or the round iW button (mobile) shows the hub again.\n" ..
    "Press × twice to unload everything.\nTrack data: " .. trackSource

-- ============================================================
-- Loops
-- ============================================================
local function loop(interval, fn)
    task.spawn(function()
        while alive() do
            local ok, err = pcall(fn)
            if not ok then
                warn("[iWiseeHUB] " .. tostring(err))
                task.wait(2)
            end
            task.wait(type(interval) == "function" and interval() or interval)
        end
    end)
end

loop(1, function() if State.Join then joinStep() end end)
loop(1, function()
    if State.Equip and os.clock() >= nextEquip then
        nextEquip = os.clock() + 20
        equipBest()
    end
end)
loop(function() return State.Delay end, function()
    if State.Podium or State.Luck then upgradeStep() end
end)

-- count finished races
local races, counted = 0, setmetatable({}, { __mode = "k" })
local PHASES = { wait = "Waiting for the next race", grid = "On the grid", race = "Racing", done = "Race finished" }
loop(0.3, function()
    local gp = grandPrix()
    useTrack()
    local model = myKart()
    local place = model and model:GetAttribute("Place")
    if place and not counted[model] then
        counted[model] = true
        races = races + 1
        countLabel.Text = "RACES  " .. races
        if place > 0 then toast("Race finished", "You placed #" .. place, "place" .. races, 1) end
    end
    local joined = LP:GetAttribute("RaceIn") or (model ~= nil and inRace(model, gp))
    raceInfo.Text = "Track: " .. tostring(Track.NAME or "?") .. "\n" ..
        "Status: " .. (PHASES[gp.p] or "Waiting") .. "\n" ..
        "Joined: " .. (joined and "yes" or "no") .. "\n" ..
        "Auto Race: " .. driveState
    upgradeInfo.Text = string.format("Requests sent  |  Equip %d   Podium %d   Luck %d", sent.equip, sent.podium, sent.luck)
    if State.Race and driveState ~= "off" then setStatus("Auto Race: " .. driveState)
    elseif State.Join then setStatus(joined and "Joined the race" or "Joining the race")
    else setStatus("Ready") end
end)

task.spawn(function()
    local notify
    while alive() and not notify do
        notify = trackRemote("Notify")
        if not notify then task.wait(2) end
    end
    if notify and alive() then
        connect(notify.OnClientEvent, function(kind, data)
            if kind == "gp" and type(data) == "table" and data.race and data.pack then
                toast("Race reward", data.pack == "rare" and "1x Rare Pack" or "1x Legendary Pack", "reward", 3)
            end
        end)
    end
end)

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
selectTab("RACE")
loading.set(1, "Ready")
task.wait(0.4)
loading.close()
setVisible(true)
toast("iWiseeHUB", "Loaded. Turn on what you need.", "ready", 1)
