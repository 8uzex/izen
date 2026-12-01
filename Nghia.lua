-- UzexUI nhúng sẵn (không cần readfile)
local UzexUI = (function()
-- UzexUI: thư viện UI đơn giản, mượt (tween, kéo thả, ẩn/hiện bằng RightShift)
-- API: Library:CreateWindow({Name}) -> win:CreateTab(name) -> tab:CreateSection / CreateToggle / CreateButton
--      Library:Notify({Title, Content, Duration})

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Library = { Flags = {} }

local T = {
    Bg = Color3.fromRGB(20, 20, 26),
    Side = Color3.fromRGB(26, 26, 34),
    Item = Color3.fromRGB(34, 34, 44),
    ItemHover = Color3.fromRGB(42, 42, 54),
    Accent = Color3.fromRGB(108, 120, 255),
    Off = Color3.fromRGB(62, 62, 78),
    Text = Color3.fromRGB(236, 236, 246),
    Sub = Color3.fromRGB(140, 140, 162),
}

local function tween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = o end
    return o
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function pad(p) return new("UIPadding", {
    PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p),
    PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p),
}) end

local function getParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local gui = new("ScreenGui", {
    Name = "UzexUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
gui.Parent = getParent()

-- Thông báo ---------------------------------------------------------------
local notifyHolder = new("Frame", {
    Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 220, 1, -32),
}, {
    new("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
    }),
})

function Library:Notify(opts)
    opts = opts or {}
    local slot = new("Frame", { Parent = notifyHolder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62) })
    local card = new("Frame", {
        Parent = slot, BackgroundColor3 = T.Side, Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(1, 280, 0, 0),
    }, {
        corner(10), pad(10),
        new("UIStroke", { Color = T.Accent, Transparency = 0.5, Thickness = 1 }),
        new("TextLabel", {
            Name = "Title", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.Text,
            TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Title or "Thông báo",
        }),
        new("TextLabel", {
            Name = "Body", BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 20),
            Size = UDim2.new(1, 0, 1, -20), Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Text = opts.Content or "",
        }),
    })
    tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.3)
    task.delay(opts.Duration or 4, function()
        tween(card, { Position = UDim2.new(1, 280, 0, 0) }, 0.3)
        task.wait(0.35)
        slot:Destroy()
    end)
end

-- Cửa sổ ------------------------------------------------------------------
function Library:CreateWindow(opts)
    opts = opts or {}
    local win = {}
    local tabs, activeTab = {}, nil

    local main = new("Frame", {
        Parent = gui, BackgroundColor3 = T.Bg, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 400, 0, 250),
        ClipsDescendants = true,
    }, {
        corner(12),
        new("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.92 }),
    })
    local scale = new("UIScale", { Parent = main, Scale = 0.85 })
    tween(scale, { Scale = 1 }, 0.3)

    local bar = new("Frame", { Parent = main, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40) }, {
        new("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 0), Size = UDim2.new(1, -32, 1, 0),
            Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = T.Text,
            TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Name or "Uzex Hub",
        }),
    })

    local side = new("Frame", {
        Parent = main, BackgroundColor3 = T.Side, Position = UDim2.new(0, 8, 0, 44),
        Size = UDim2.new(0, 92, 1, -52),
    }, {
        corner(10), pad(6),
        new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    })

    local pages = new("Frame", {
        Parent = main, BackgroundTransparency = 1, Position = UDim2.new(0, 108, 0, 44),
        Size = UDim2.new(1, -116, 1, -52),
    })

    -- Kéo thả
    local dragging, dragStart, startPos
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, main.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    -- Ẩn/hiện: nút tròn nổi (điện thoại) + RightShift (PC)
    local shown = true
    local function setShown(v)
        shown = v
        if shown then
            main.Visible = true
            tween(scale, { Scale = 1 }, 0.25)
        else
            tween(scale, { Scale = 0.85 }, 0.2)
            task.delay(0.2, function() if not shown then main.Visible = false end end)
        end
    end
    UserInputService.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.RightShift then setShown(not shown) end
    end)
    local fab = new("TextButton", {
        Parent = gui, BackgroundColor3 = T.Accent, Size = UDim2.new(0, 44, 0, 44),
        Position = UDim2.new(0, 12, 0.5, -22), AutoButtonColor = false,
        Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), Text = "U",
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    fab.MouseButton1Click:Connect(function() setShown(not shown) end)

    local function selectTab(tab)
        if activeTab == tab then return end
        if activeTab then
            activeTab.page.Visible = false
            tween(activeTab.btn, { BackgroundTransparency = 1, TextColor3 = T.Sub })
        end
        activeTab = tab
        tab.page.Visible = true
        tween(tab.btn, { BackgroundTransparency = 0, TextColor3 = T.Text })
    end

    function win:CreateTab(name)
        local tab = {}
        local btn = new("TextButton", {
            Parent = side, BackgroundColor3 = T.Item, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 36), AutoButtonColor = false, Font = Enum.Font.GothamMedium,
            TextSize = 12, TextColor3 = T.Sub, Text = name, LayoutOrder = #tabs + 1,
        }, { corner(8) })
        local page = new("ScrollingFrame", {
            Parent = pages, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Visible = false,
            BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
        }, {
            new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
            new("UIPadding", { PaddingRight = UDim.new(0, 6) }),
        })
        tab.btn, tab.page = btn, page
        tabs[#tabs + 1] = tab
        btn.MouseButton1Click:Connect(function() selectTab(tab) end)
        if #tabs == 1 then selectTab(tab) end

        local order = 0
        local function nextOrder() order += 1 return order end

        function tab:CreateSection(text)
            new("TextLabel", {
                Parent = page, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22),
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Sub,
                TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text or ""),
                LayoutOrder = nextOrder(),
            })
        end

        local function row(height)
            local r = new("TextButton", {
                Parent = page, BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, height or 44),
                AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(),
            }, { corner(8) })
            r.MouseEnter:Connect(function() tween(r, { BackgroundColor3 = T.ItemHover }, 0.12) end)
            r.MouseLeave:Connect(function() tween(r, { BackgroundColor3 = T.Item }, 0.12) end)
            return r
        end

        local function label(parent, text)
            return new("TextLabel", {
                Parent = parent, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -70, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 13,
                TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text or "",
            })
        end

        function tab:CreateToggle(o)
            local r = row(44)
            label(r, o.Name)
            local track = new("Frame", {
                Parent = r, BackgroundColor3 = T.Off, AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 40, 0, 22),
            }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
            local knob = new("Frame", {
                Parent = track, BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.new(0, 16, 0, 16),
            }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

            local api = { Value = o.CurrentValue == true }
            local function render(animate)
                local t = animate and 0.18 or 0
                tween(track, { BackgroundColor3 = api.Value and T.Accent or T.Off }, t)
                tween(knob, { Position = api.Value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, t)
            end
            function api:Set(v, silent)
                api.Value = v and true or false
                if o.Flag then Library.Flags[o.Flag] = api.Value end
                render(true)
                if not silent and o.Callback then task.spawn(pcall, o.Callback, api.Value) end
            end
            if o.Flag then Library.Flags[o.Flag] = api.Value end
            render(false)
            r.MouseButton1Click:Connect(function() api:Set(not api.Value) end)
            return api
        end

        function tab:CreateButton(o)
            local r = row(44)
            label(r, o.Name)
            r.MouseButton1Click:Connect(function()
                tween(r, { BackgroundColor3 = T.Accent }, 0.08)
                task.delay(0.12, function() tween(r, { BackgroundColor3 = T.ItemHover }, 0.2) end)
                if o.Callback then task.spawn(pcall, o.Callback) end
            end)
        end

        return tab
    end

    function win:Destroy() gui:Destroy() end
    return win
end

return Library

end)()

-- UZEX Hub: Features.lua (gộp Auto Execute + Khóa thanh bắt cá + ESP skill)
-- Trả về bảng { AutoExecute = fn, LockBar = fn, EspSkill = fn }, mỗi fn nhận ctx và trả về api.
-------------------------------------------------------------------------------
-- AutoExecute
-------------------------------------------------------------------------------
-- UZEX Hub module: Auto Execute (tự chạy script sau khi teleport / rejoin)
-- Dùng: local api = loadstring(readfile("UZEXHub/modules/AutoExecute.lua"))()({Config=..., Library=..., LocalPlayer=..., SaveConfig=...})
-- api.Queue(force, ignoreSetting)  api.CreateUI(tab)
local function AutoExecute(ctx)
    local Config, Library, LocalPlayer, SaveConfig = ctx.Config, ctx.Library, ctx.LocalPlayer, ctx.SaveConfig

local queueTeleport = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport) or queueonteleport
local autoExecQueued = false
-- The script that Auto Execute / Auto Rejoin start again after a teleport.
-- Put the link where THIS script is hosted (the same raw link you use to run it).
local autoExecPayload = [[
task.spawn(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local lp = Players.LocalPlayer
    while not lp do
        task.wait(0.2)
        lp = Players.LocalPlayer
    end
    repeat task.wait(0.2) until lp.Character and lp:FindFirstChild("PlayerGui")
    local allow = false
    pcall(function()
        if isfile then
            allow = false
            if isfile("UZEXHub/rejoin.flag") and delfile then
                pcall(delfile, "UZEXHub/rejoin.flag")
            end
            -- only run when Auto Execute is ON in the saved config
            if isfile("UZEXHub/HeavyweighFishingConfig.json") then
                local dec = HttpService:JSONDecode(readfile("UZEXHub/HeavyweighFishingConfig.json"))
                allow = (type(dec) == "table" and dec.AutoExecute == true)
                -- a weather hop that is in progress must carry on in the next server
                if type(dec) == "table" and not allow then
                    local at = tonumber(dec.HopWeatherResumeAt) or 0
                    if at > 0 and (os.time() - at) >= 0 and (os.time() - at) < 180 then
                        allow = true
                    end
                end
            end
        end
    end)
    if not allow then
        return
    end
    local env = (getgenv and getgenv()) or _G
    if env.UzexBootLock and (os.clock() - env.UzexBootLock) < 90 then
        return
    end
    env.UzexBootLock = os.clock()
    local source
    for _ = 1, 3 do
        local ok, body = pcall(game.HttpGet, game, "]] .. "https://raw.githubusercontent.com/8uzex/izen/refs/heads/main/script.lua" .. [[")
        if ok and type(body) == "string" and #body > 0 then
            source = body
            break
        end
        task.wait(3)
    end
    if source then
        local fn = loadstring(source)
        if fn then
            fn()
        end
    end
end)
]]

local function QueueAutoExecute(force, ignoreSetting)
    if not queueTeleport then return end
    if not Config.AutoExecute and not ignoreSetting then return end
    if autoExecQueued and not force then return end
    if autoExecPayload:find("YOUR-USER", 1, true) then
        pcall(function()
            Library:Notify({
                Title = "Auto Execute ",
                Content = "Hãy đặt liên kết script trong autoExecPayload trước.",
                Type = "warning",
                Duration = 6,
            })
        end)
        return
    end
    autoExecQueued = true
    pcall(function()
        queueTeleport(autoExecPayload)
    end)
end

if Config.AutoExecute then
    QueueAutoExecute()
end

pcall(function()
    LocalPlayer.OnTeleport:Connect(function()
        if Config.AutoExecute then
            QueueAutoExecute()
        end
    end)
end)

    local api = {}
    api.Queue = QueueAutoExecute

    function api.CreateUI(tab)
        tab:CreateSection("Tự chạy script")
        tab:CreateToggle({
            Flag = "AutoExecuteToggle",
            Name = "Tự chạy script",
            CurrentValue = Config.AutoExecute,
            Callback = function(Value)
                Config.AutoExecute = Value
                SaveConfig()
                if Value then
                    QueueAutoExecute()
                end
            end
        })
    end

    return api
end

-------------------------------------------------------------------------------
-- LockBar
-------------------------------------------------------------------------------
-- UZEX Hub module: Khóa thanh bắt cá (Lock Catch Bar / AutoReel)
-- api.Lock()  api.Bind()  api.CreateUI(tab)
local function LockBar(ctx)
    local Config = ctx.Config
    local UzexFilter = ctx.UzexFilter
    local CENTER_BAR_POS = UDim2.new(0.5, 0, 0.5, 0)
    local isLockingBar = false
    local barPosConn = nil
    local boundBar = nil

    -- ScreenGui dùng .Enabled, GuiObject dùng .Visible (đọc nhầm sẽ báo lỗi)
    local function guiShown(g)
        if not g then return false end
        if g:IsA("ScreenGui") then return g.Enabled end
        if g:IsA("GuiObject") then return g.Visible end
        return false
    end

    local function LockFishingBar()
        if isLockingBar then return end
        if UzexFilter.Skip or UzexFilter.SkippingFish then return end
        if UzexFilter.SecretFarmAllowed() then return end
        if not (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss) then return end
        local gui, bar = ctx.getFishingGui(), ctx.getFishingBar()
        if not gui or not bar or not bar.Parent or not guiShown(gui) then return end
        isLockingBar = true
        local char = ctx.getChar()
        if char and (tonumber(char:GetAttribute("GuildPower")) or 0) < 99999999 then
            pcall(function()
                char:SetAttribute("GuildPower", 99999999)
                local stats = ctx.getStats() or char:FindFirstChild("Stats")
                local rp = stats and stats:FindFirstChild("RodPower")
                if rp then
                    local orig = rp.Value
                    rp.Value = orig + 1
                    rp.Value = orig
                end
            end)
        end
        pcall(function()
            bar:TweenPosition(CENTER_BAR_POS, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0, true)
            bar.Position = CENTER_BAR_POS
        end)
        isLockingBar = false
    end

    local function BindFishingBarLock()
        local bar = ctx.getFishingBar()
        if bar and bar ~= boundBar then
            if barPosConn then
                pcall(function() barPosConn:Disconnect() end)
                barPosConn = nil
            end
            boundBar = bar
            barPosConn = bar:GetPropertyChangedSignal("Position"):Connect(function()
                -- dùng bar đã bind, KHÔNG gọi getFishingBar() (có thể trả nil -> lỗi, thanh không khóa nữa)
                if isLockingBar or not bar.Parent then return end
                if math.abs(bar.Position.X.Scale - 0.5) > 0.001 then
                    LockFishingBar()
                end
            end)
        end
    end


    local api = {}
    api.Lock = LockFishingBar
    api.Bind = BindFishingBarLock

    function api.CreateUI(tab)
        tab:CreateSection("Khóa thanh bắt cá")
        tab:CreateToggle({
            Flag = "AutoReelToggle",
            Name = "Khóa thanh bắt cá",
            CurrentValue = Config.AutoReel,
            Callback = function(Value)
                Config.AutoReel = Value
                ctx.SaveConfig()
            end
        })
    end

    return api
end

-------------------------------------------------------------------------------
-- EspSkill
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-- PVP tab: Player Card ESP (giao diện 6 ô tròn · dữ liệu theo NNVN Skills ESP)
--   Z X C V = Data[UserId].FishingRodInventory[<cần đang cầm>].Skill
--   R T     = Data[UserId].PVP.SupportR / SupportT
-------------------------------------------------------------------------------
local function EspSkill(ctx)
    local Config, SaveConfig = ctx.Config, ctx.SaveConfig
    local Players, LocalPlayer, ReplicatedStorage = ctx.Players, ctx.LocalPlayer, ctx.ReplicatedStorage
    local GetModuleData = ctx.GetModuleData
    local Tabs = { PVP = ctx.Tab }

    local CARD_NAME = "UZEXPvpCard"
    local CARD_DISTANCE = 1000 -- studs
    local PURPLE = Color3.fromRGB(255, 255, 255) -- viền thẻ: trắng
    local KEYS = { "Z", "X", "C", "V", "R", "T" }
    local WHITE = Color3.fromRGB(255, 255, 255)
    local KEY_COLORS = { Z = WHITE, X = WHITE, C = WHITE, V = WHITE, R = WHITE, T = WHITE }
    local ROWS = { { "Z", "X", "C", "V" }, { "R", "T" } }

    ---------------------------------------------------------------------------
    -- Giao diện (giữ nguyên): thẻ tím + 6 ô tròn
    ---------------------------------------------------------------------------
    local function makeSlot(parent, order, color)
        local slot = Instance.new("ImageLabel")
        slot.Name = "Slot" .. order
        slot.LayoutOrder = order
        slot.Size = UDim2.new(0, 34, 0, 34)
        slot.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        slot.BackgroundTransparency = 0.55
        slot.BorderSizePixel = 0
        slot.ScaleType = Enum.ScaleType.Fit
        slot.Image = ""
        slot.Parent = parent
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = slot
        local s = Instance.new("UIStroke"); s.Name = "Ring"; s.Thickness = 2; s.Color = color; s.Transparency = 0.35; s.Parent = slot
        local t = Instance.new("TextLabel")
        t.Name = "Txt"; t.Size = UDim2.new(0.84, 0, 0.5, 0); t.Position = UDim2.new(0.08, 0, 0.25, 0)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold; t.TextSize = 14; t.TextColor3 = Color3.new(1, 1, 1)
        t.TextScaled = true; t.Text = ""; t.Parent = slot
        local tc = Instance.new("UITextSizeConstraint"); tc.MaxTextSize = 14; tc.MinTextSize = 5; tc.Parent = t
        return slot
    end

    local function buildCard(head)
        local gui = Instance.new("BillboardGui")
        gui.Name = CARD_NAME
        gui.Adornee = head
        gui.Size = UDim2.new(0, 190, 0, 160)
        gui.StudsOffset = Vector3.new(0, 4.2, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = CARD_DISTANCE
        local frame = Instance.new("Frame")
        frame.Name = "Card"; frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        frame.BackgroundTransparency = 0.65
        frame.BorderSizePixel = 0; frame.Parent = gui
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = frame
        local st = Instance.new("UIStroke"); st.Thickness = 1.6; st.Color = PURPLE; st.Transparency = 0.5; st.Parent = frame
        local title = Instance.new("TextLabel")
        title.Name = "Title"; title.BackgroundTransparency = 1
        title.Position = UDim2.new(0, 0, 0, 6); title.Size = UDim2.new(1, 0, 0, 20)
        title.Font = Enum.Font.GothamBold; title.TextSize = 15
        title.TextColor3 = Color3.new(1, 1, 1); title.TextStrokeTransparency = 0.4; title.Text = ""; title.Parent = frame
        local grid = Instance.new("Frame")
        grid.Name = "Grid"; grid.BackgroundTransparency = 1
        grid.Position = UDim2.new(0, 0, 0, 32); grid.Size = UDim2.new(1, 0, 0, 84)
        grid.Parent = frame
        local gl = Instance.new("UIListLayout")
        gl.FillDirection = Enum.FillDirection.Vertical
        gl.HorizontalAlignment = Enum.HorizontalAlignment.Center
        gl.VerticalAlignment = Enum.VerticalAlignment.Top
        gl.Padding = UDim.new(0, 8); gl.Parent = grid
        for r, keys in ipairs(ROWS) do
            local row = Instance.new("Frame")
            row.Name = "Row" .. r; row.LayoutOrder = r
            row.BackgroundTransparency = 1
            row.Size = UDim2.new(1, 0, 0, 36)
            row.Parent = grid
            local rl = Instance.new("UIListLayout")
            rl.FillDirection = Enum.FillDirection.Horizontal
            rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
            rl.VerticalAlignment = Enum.VerticalAlignment.Center
            rl.Padding = UDim.new(0, 10); rl.SortOrder = Enum.SortOrder.LayoutOrder
            rl.Parent = row
            for i, k in ipairs(keys) do
                local slot = makeSlot(row, i, KEY_COLORS[k])
                slot.Name = "Slot" .. k
                slot.Size = UDim2.new(0, 36, 0, 36)
            end
        end
        local status = Instance.new("TextLabel")
        status.Name = "Status"; status.BackgroundTransparency = 1
        status.Position = UDim2.new(0, 4, 0, 118); status.Size = UDim2.new(1, -8, 0, 38)
        status.TextWrapped = true; status.TextYAlignment = Enum.TextYAlignment.Top
        status.Font = Enum.Font.GothamBold; status.TextSize = 12
        status.RichText = true; status.TextColor3 = Color3.new(1, 1, 1)
        status.TextStrokeTransparency = 0.2; status.Text = ""; status.Parent = frame
        gui.Parent = head
        return gui
    end

    ---------------------------------------------------------------------------
    -- Dữ liệu skill (theo message: NNVN Skills ESP)
    ---------------------------------------------------------------------------
    local function getSkills(userId)
        local data = ReplicatedStorage:FindFirstChild("Data")
        local playerData = data and data:FindFirstChild(tostring(userId))
        if not playerData then return {} end

        local skills = {}

        local pvpFolder = playerData:FindFirstChild("PVP")
        if pvpFolder then
            local rVal = pvpFolder:FindFirstChild("SupportR")
            if rVal and rVal:IsA("ValueBase") then skills.R = tostring(rVal.Value or "") end
            local tVal = pvpFolder:FindFirstChild("SupportT")
            if tVal and tVal:IsA("ValueBase") then skills.T = tostring(tVal.Value or "") end
        end

        local rodValue = playerData:FindFirstChild("FishingRod")
        local rodName = rodValue and tostring(rodValue.Value or "") or ""
        if rodName == "" then return skills end

        local inv = playerData:FindFirstChild("FishingRodInventory")
        local rodFolder = inv and inv:FindFirstChild(rodName)
        local skillFolder = rodFolder and rodFolder:FindFirstChild("Skill")
        if not skillFolder then return skills end

        for _, child in ipairs(skillFolder:GetChildren()) do
            if child:IsA("StringValue") then
                skills[child.Name:upper()] = tostring(child.Value or "")
            end
        end
        return skills
    end

    ---------------------------------------------------------------------------
    -- Hình skill: tìm theo tên skill
    --   1) ReplicatedStorage.Info.Skill / Info.SupportSkill.<tên> (thuộc tính, object con, ModuleScript)
    --   2) Bảng tra tên -> hình quét 1 lần trong ReplicatedStorage + PlayerGui
    --   3) Hình trên nút skill của chính mình (gán theo tên để người khác dùng chung)
    ---------------------------------------------------------------------------
    local function nrm(str) return (tostring(str):lower():gsub("[^%w]", "")) end

    local function norm(v)
        if type(v) == "number" and v > 0 then return "rbxassetid://" .. math.floor(v) end
        if type(v) == "string" and v ~= "" then
            if v:match("^%d+$") then return "rbxassetid://" .. v end
            return v
        end
        return nil
    end

    local ICON_WORDS = { "icon", "image", "thumb", "texture", "img", "logo", "picture", "sprite" }
    local function isIconName(n)
        n = tostring(n):lower()
        for _, w in ipairs(ICON_WORDS) do if n:find(w, 1, true) then return true end end
        return false
    end
    local function looksLikeAsset(v)
        return type(v) == "string" and (v:find("rbxassetid://", 1, true) or v:find("rbxasset://", 1, true)
            or v:find("roblox.com/asset", 1, true)) ~= nil
    end

    local function iconOf(obj)
        if not obj then return nil end
        local ok, attrs = pcall(obj.GetAttributes, obj)
        if ok and attrs then
            for k, v in pairs(attrs) do
                if type(v) == "string" and (looksLikeAsset(v) or (isIconName(k) and v ~= "")) then return norm(v) end
                if type(v) == "number" and isIconName(k) and v > 0 then return norm(v) end
            end
        end
        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then return norm(obj.Image) end
        if obj:IsA("Decal") or obj:IsA("Texture") then return norm(obj.Texture) end
        if obj:IsA("StringValue") and (looksLikeAsset(obj.Value) or isIconName(obj.Name)) then return norm(obj.Value) end
        if (obj:IsA("IntValue") or obj:IsA("NumberValue")) and isIconName(obj.Name) then return norm(obj.Value) end
        return nil
    end

    local function iconFromChildren(obj)
        for _, d in ipairs(obj:GetDescendants()) do
            local n = d.Name:lower()
            if not (n:find("lock") or n == "cd" or n:find("cooldown") or n:find("bg") or n:find("background")) then
                local r = iconOf(d)
                if r then return r end
            end
        end
        return nil
    end

    local function deepIcon(tbl, depth, seen)
        if type(tbl) ~= "table" or depth > 3 or seen[tbl] then return nil end
        seen[tbl] = true
        for k, v in pairs(tbl) do
            if type(k) == "string" and isIconName(k) and (type(v) == "number" or type(v) == "string") and v ~= "" then
                return norm(v)
            end
        end
        for k, v in pairs(tbl) do
            if type(k) == "string" and looksLikeAsset(v) and not k:lower():find("anim") and not k:lower():find("sound") then
                return norm(v)
            end
        end
        for _, v in pairs(tbl) do
            if type(v) == "table" then
                local r = deepIcon(v, depth + 1, seen)
                if r then return r end
            end
        end
        return nil
    end

    local function iconFromInfo(name)
        local info = ReplicatedStorage:FindFirstChild("Info")
        if not info then return nil end
        for _, rn in ipairs({ "Skill", "SupportSkill" }) do
            local root = info:FindFirstChild(rn)
            if root then
                local node = root:FindFirstChild(name)
                if node then
                    local r = iconOf(node) or iconFromChildren(node)
                    if not r and node:IsA("ModuleScript") then
                        local data = GetModuleData(node)
                        if data then r = deepIcon(data, 0, {}) end
                    end
                    if r then return r end
                end
                if root:IsA("ModuleScript") then
                    local data = GetModuleData(root)
                    local entry = data and data[name]
                    if type(entry) == "table" then
                        local r = deepIcon(entry, 0, {})
                        if r then return r end
                    end
                end
            end
        end
        return nil
    end

    -- Bảng tra tên -> hình (quét 1 lần, chạy nền, nhường khung hình để không lag)
    local IconIndex = {}
    local GENERIC = { icon = true, image = true, frame = true, button = true, skill = true, skills = true,
        imagelabel = true, imagebutton = true, background = true, bg = true, texture = true, decal = true }
    local function buildIconIndex()
        local idx = {}
        local all = ReplicatedStorage:GetDescendants()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then for _, d in ipairs(pg:GetDescendants()) do all[#all + 1] = d end end
        for i, inst in ipairs(all) do
            if i % 400 == 0 then task.wait() end
            local r = iconOf(inst)
            if r then
                local named = (inst.Parent and inst.Parent ~= ReplicatedStorage) and inst.Parent or inst
                for _, nm in ipairs({ named.Name, named.Parent and named.Parent.Name or "" }) do
                    local k = nrm(nm)
                    if #k > 2 and not GENERIC[k] and idx[k] == nil then idx[k] = r end
                end
            end
        end
        for k, v in pairs(IconIndex) do idx[k] = v end -- giữ hình đã học từ nút skill
        IconIndex = idx
    end
    task.spawn(function() pcall(buildIconIndex) end)

    local iconCache = {}
    local function skillIcon(name)
        if not name or name == "" then return nil end
        local c = iconCache[name]
        if c and (c.icon or os.clock() - c.t < 3) then return c.icon end
        local r = iconFromInfo(name) or IconIndex[nrm(name)]
        iconCache[name] = { icon = r, t = os.clock() }
        return r
    end

    -- Học hình từ nút skill trên màn hình của chính mình
    task.spawn(function()
        while task.wait(2) do
            pcall(function()
                local frame = ctx.getSkillBtnFrame()
                local mine = getSkills(LocalPlayer.UserId)
                if not frame then return end
                for key, name in pairs(mine) do
                    if name ~= "" then
                        local btn = frame:FindFirstChild(key)
                        if not btn then
                            for _, c in ipairs(frame:GetChildren()) do
                                if tostring(c:GetAttribute("Key") or "") == key then btn = c break end
                            end
                        end
                        local ic = btn and (iconOf(btn) or iconFromChildren(btn))
                        local k = nrm(name)
                        if ic and #k > 2 and IconIndex[k] ~= ic then
                            IconIndex[k] = ic
                            iconCache[name] = nil
                        end
                    end
                end
            end)
        end
    end)

    -- Cooldown: đọc từ Character.Skills (NumberValue theo phím, Value = số giây còn lại)
    local function getCooldowns(char)
        local cds = {}
        local folder = char and char:FindFirstChild("Skills")
        if not folder then return cds end
        for _, sv in ipairs(folder:GetChildren()) do
            if sv:IsA("NumberValue") then
                local k = tostring(sv:GetAttribute("Key") or sv.Name):upper()
                if KEY_COLORS[k] and cds[k] == nil then cds[k] = sv.Value end
            end
        end
        return cds
    end

    local function fillSlot(slot, key, name, cd)
        local has = name and name ~= ""
        local onCd = has and cd and cd > 0
        local icon = has and skillIcon(name) or nil
        slot.Image = icon or ""
        slot.ImageTransparency = onCd and 0.65 or 0
        if onCd then
            slot.Txt.Text = (cd >= 10) and tostring(math.ceil(cd)) or string.format("%.1f", cd)
        elseif icon then
            slot.Txt.Text = "" -- có hình thì không cần chữ
        else
            slot.Txt.Text = has and name or key
        end
        slot.Txt.TextStrokeTransparency = 0
        slot.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        slot.Txt.TextTransparency = has and 0 or 0.5
        slot.Ring.Color = (has and not onCd) and WHITE or Color3.fromRGB(110, 110, 110)
    end

    ---------------------------------------------------------------------------
    -- Hiệu ứng dính người chơi, đọc từ dữ liệu game (replicate lên client):
    --   Cấm chiêu: Character attribute "SkillLocked" (cùng key loader.lua đang dùng)
    --   Đốt máu : chưa biết key thật -> quét attribute / Stats / con trực tiếp của
    --             Character có tên chứa burn, ignit, flame, bleed, scorch
    --             (bỏ tên chứa resist, immun, reduc, chance, mult, bonus, power, boost).
    --   Giảm dame: quét tên chứa reduc, weaken, dmgdown, debuff... (DOWN_NAMES).
    --   Nếu không hiện, bấm nút debug ở dưới để xem tên thật rồi thêm vào BURN_NAMES.
    ---------------------------------------------------------------------------
    local BURN_NAMES = { "burn", "ignit", "flame", "bleed", "scorch" }
    local BURN_SKIP = { "resist", "immun", "reduc", "chance", "mult", "bonus", "power", "boost" }
    local function hasAny(name, list)
        for _, w in ipairs(list) do
            if name:find(w, 1, true) then return true end
        end
        return false
    end
    local function isBurnName(n)
        n = tostring(n):lower()
        return hasAny(n, BURN_NAMES) and not hasAny(n, BURN_SKIP)
    end
    local function isActive(v)
        if v == true then return true end
        if type(v) == "number" then return v > 0 end
        return false
    end

    -- Giảm dame (debuff làm người chơi đánh yếu đi). Tên thật chưa biết -> quét theo từ khóa,
    -- nếu không hiện thì bấm nút debug rồi thêm tên thật vào DOWN_NAMES.
    local DOWN_NAMES = { "reduc", "weaken", "dmgdown", "damagedown", "lowerdamage", "decrease", "debuff", "dmgdebuff" }
    local DOWN_SKIP = { "resist", "immun", "chance", "bonus", "boost", "power", "burn", "ignit", "flame", "bleed", "scorch" }
    local TIME_WORDS = { "time", "dur", "left", "remain", "end", "expire", "timer" }
    local function isDownName(n)
        n = tostring(n):lower()
        return hasAny(n, DOWN_NAMES) and not hasAny(n, DOWN_SKIP)
    end

    -- Quy giá trị về "số giây còn lại" (nhận số giây, hoặc mốc thời gian kết thúc theo giờ server)
    local function normTime(v)
        if type(v) ~= "number" or v <= 0 then return nil end
        if v > 1e8 then
            local ok, now = pcall(function() return workspace:GetServerTimeNow() end)
            local r = v - ((ok and now) or os.time())
            if r > 0 and r < 3600 then return r end
            return nil
        end
        if v > 1 and v <= 3600 then return v end
        return nil
    end

    -- Gom mọi giá trị trạng thái của nhân vật
    local function collect(char)
        local list = {}
        for k, v in pairs(char:GetAttributes()) do list[#list + 1] = { name = tostring(k), value = v } end
        local stats = char:FindFirstChild("Stats")
        if stats then
            for _, sv in ipairs(stats:GetChildren()) do
                if sv:IsA("ValueBase") then list[#list + 1] = { name = sv.Name, value = sv.Value } end
            end
        end
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("ValueBase") then
                list[#list + 1] = { name = c.Name, value = c.Value }
            elseif c:IsA("Folder") or c:IsA("Configuration") then
                -- bỏ qua (Skills, Stats... đã xử lý riêng)
            else
                list[#list + 1] = { name = c.Name, value = true }
            end
        end
        return list
    end

    -- Tìm thời gian còn lại của 1 hiệu ứng: ưu tiên giá trị đi kèm (SkillLockedTime, BurnDuration...), rồi tới chính giá trị đó
    local function remainingOf(entry, list)
        local base = entry.name:lower()
        for _, e in ipairs(list) do
            if e ~= entry then
                local n = e.name:lower()
                if n:find(base, 1, true) and hasAny(n, TIME_WORDS) then
                    local r = normTime(e.value)
                    if r then return r end
                end
            end
        end
        return normTime(entry.value)
    end

    -- Trả về { lock = {t=giây|nil}, burn = {...}, down = {...} } (nil nếu không dính)
    local function getStatus(char)
        local res = {}
        if not char then return res end
        local list = collect(char)
        for _, e in ipairs(list) do
            local active = (e.value == true) or (type(e.value) == "number" and e.value > 0)
                or (type(e.value) == "string" and e.value ~= "")
            if active then
                local n = e.name:lower()
                local kind
                if e.name == "SkillLocked" then kind = "lock"
                elseif isBurnName(n) then kind = "burn"
                elseif isDownName(n) then kind = "down" end
                if kind and not res[kind] then
                    res[kind] = { t = remainingOf(e, list) }
                end
            end
        end
        return res
    end

    local function fmtTime(t)
        if not t then return "" end
        if t >= 10 then return string.format(" %ds", math.ceil(t)) end
        return string.format(" %.1fs", t)
    end

    local function refreshCard(gui, player, char)
        local card = gui:FindFirstChild("Card")
        if not card then return end
        card.Title.Text = player.DisplayName
        local label = card:FindFirstChild("Status")
        if label then
            local parts = {}
            if Config.PvpStatus ~= false then
                local st = getStatus(char)
                if st.lock then parts[#parts + 1] = '<font color="#ff9f45">CẤM CHIÊU' .. fmtTime(st.lock.t) .. '</font>' end
                if st.burn then parts[#parts + 1] = '<font color="#ff4d4d">ĐỐT MÁU' .. fmtTime(st.burn.t) .. '</font>' end
                if st.down then parts[#parts + 1] = '<font color="#5db8ff">GIẢM DAME' .. fmtTime(st.down.t) .. '</font>' end
            end
            label.Text = table.concat(parts, "  ")
        end
        local skills = getSkills(player.UserId)
        local cds = getCooldowns(char)
        for _, k in ipairs(KEYS) do
            local slot = card.Grid:FindFirstChild("Slot" .. k, true)
            if slot then fillSlot(slot, k, skills[k], cds[k]) end
        end
    end

    local function clearPvpCards()
        for _, p in ipairs(Players:GetPlayers()) do
            local ch = p.Character
            local head = ch and ch:FindFirstChild("Head")
            local g = head and head:FindFirstChild(CARD_NAME)
            if g then g:Destroy() end
        end
    end

    task.spawn(function()
        while task.wait(0.1) do
            if Config.PvpCardESP then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        pcall(function()
                            local ch = p.Character
                            local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
                            if not head then return end
                            local g = head:FindFirstChild(CARD_NAME)
                            if not g then g = buildCard(head) end
                            refreshCard(g, p, ch)
                        end)
                    end
                end
            end
        end
    end)

    Tabs.PVP:CreateSection("ESP skill")
    Tabs.PVP:CreateToggle({
        Flag = "PvpCardESP",
        Name = "ESP skill",
        CurrentValue = Config.PvpCardESP,
        Callback = function(v)
            Config.PvpCardESP = v
            SaveConfig()
            if not v then clearPvpCards() end
        end
    })
    Tabs.PVP:CreateToggle({
        Flag = "PvpStatus",
        Name = "Hiện cấm chiêu / đốt máu / giảm dame",
        CurrentValue = Config.PvpStatus ~= false,
        Callback = function(v)
            Config.PvpStatus = v
            SaveConfig()
        end
    })
    Tabs.PVP:CreateButton({
        Name = "In trạng thái người chơi (debug, F9)",
        Callback = function()
            print("[UZEX] ---- trạng thái nhân vật ----")
            for _, p in ipairs(Players:GetPlayers()) do
                local ch = p.Character
                if ch then
                    print("== " .. p.Name)
                    for k, v in pairs(ch:GetAttributes()) do print("  attr", k, v) end
                    local st = ch:FindFirstChild("Stats")
                    if st then
                        for _, sv in ipairs(st:GetChildren()) do
                            print("  Stats", sv.Name, sv.ClassName, sv:IsA("ValueBase") and tostring(sv.Value) or "")
                        end
                    end
                    for _, c in ipairs(ch:GetChildren()) do
                        if c:IsA("ValueBase") or c:IsA("Folder") or c:IsA("Configuration") then
                            print("  child", c.Name, c.ClassName, c:IsA("ValueBase") and tostring(c.Value) or "")
                        end
                    end
                end
            end
        end
    })
end

-------------------------------------------------------------------------------
-- Mount: dựng cửa sổ UzexUI và gắn 3 module vào (Chính + PVP)
-- Mỗi module bọc pcall: lỗi ở module nào thì chỉ module đó mất, menu vẫn hiện.
-------------------------------------------------------------------------------
local function Mount(ctx)
    ctx.Library = ctx.Library or UzexUI
    local win = ctx.Library:CreateWindow({ Name = "UZEX Hub" })
    local tabMain = win:CreateTab("Chính")
    local tabPvp = win:CreateTab("PVP")
    local tabCfg = win:CreateTab("Cấu hình")
    local ui = { Window = win }

    -- Ghi nhớ các toggle để "Tải lại"/"Đặt lại" cập nhật được giao diện
    local FLAG_KEY = { AutoExecuteToggle = "AutoExecute", AutoReelToggle = "AutoReel", PvpCardESP = "PvpCardESP", PvpStatus = "PvpStatus" }
    local toggles = {}
    local function track(tab)
        local orig = tab.CreateToggle
        tab.CreateToggle = function(self, o)
            local api = orig(self, o)
            if o and o.Flag then toggles[o.Flag] = api end
            return api
        end
    end
    track(tabMain); track(tabPvp)
    local function applyToggles()
        for flag, key in pairs(FLAG_KEY) do
            if toggles[flag] then toggles[flag]:Set(ctx.Config[key] == true) end
        end
    end

    local function try(name, fn)
        local ok, err = pcall(fn)
        if not ok then
            warn("[UZEX] " .. name .. ": " .. tostring(err))
            pcall(function()
                ctx.Library:Notify({ Title = name, Content = tostring(err), Duration = 6 })
            end)
        end
    end

    try("Tự chạy script", function()
        ui.AutoExecute = AutoExecute(ctx)
        ui.AutoExecute.CreateUI(tabMain)
    end)
    try("Khóa thanh bắt cá", function()
        ui.LockBar = LockBar(ctx)
        ui.LockBar.CreateUI(tabMain)
        -- LockBar chỉ định nghĩa hàm Bind/Lock, phải có vòng lặp gọi chúng
        task.spawn(function()
            while task.wait(0.05) do
                local c = ctx.Config
                if c.AutoReel or c.AutoMiniGame or c.AutoBoss or c.AutoSecretBoss then
                    pcall(ui.LockBar.Bind)
                    pcall(ui.LockBar.Lock)
                end
            end
        end)
        if ctx.Debug then
            tabMain:CreateButton({ Name = "In GUI câu cá (debug, F9)", Callback = ctx.Debug })
        end
    end)
    try("ESP skill", function()
        ctx.Tab = tabPvp
        ui.EspSkill = EspSkill(ctx)
    end)
    if ctx.SaveConfigNow then
        tabCfg:CreateSection("Lưu cấu hình")
        tabCfg:CreateButton({ Name = "Lưu ngay", Callback = function()
            local ok = ctx.SaveConfigNow()
            ctx.Library:Notify({ Title = "Cấu hình", Content = ok and "Đã lưu." or "Không ghi được file.", Duration = 3 })
        end })
        tabCfg:CreateButton({ Name = "Tải lại từ file", Callback = function()
            ctx.LoadConfig(); applyToggles()
            ctx.Library:Notify({ Title = "Cấu hình", Content = "Đã tải lại.", Duration = 3 })
        end })
        tabCfg:CreateButton({ Name = "Đặt lại mặc định", Callback = function()
            ctx.ResetConfig(); applyToggles(); ctx.SaveConfigNow()
            ctx.Library:Notify({ Title = "Cấu hình", Content = "Đã đặt lại mặc định.", Duration = 3 })
        end })
    end
    return ui
end

-------------------------------------------------------------------------------
-- Chạy độc lập: tự dựng ctx tối thiểu để menu hiện ngay khi bạn execute file.
-- Nếu script chính của bạn tự gọi Features.Mount(ctx) thì đặt trước:
--   getgenv().UZEX_NO_AUTOUI = true
-------------------------------------------------------------------------------
local function StandaloneCtx()
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local CFG = "UZEXHub/HeavyweighFishingConfig.json"
    local DEFAULTS = { AutoExecute = false, AutoReel = false, AutoMiniGame = false, AutoBoss = false, AutoSecretBoss = false, PvpCardESP = false, PvpStatus = true }
    local Config = {}
    local function resetConfig()
        for k in pairs(Config) do Config[k] = nil end
        for k, v in pairs(DEFAULTS) do Config[k] = v end
    end
    local function loadConfig()
        resetConfig()
        local ok = pcall(function()
            if isfile and isfile(CFG) then
                local d = HttpService:JSONDecode(readfile(CFG))
                if type(d) == "table" then
                    for k, v in pairs(d) do Config[k] = v end
                end
            end
        end)
        return ok
    end
    local function writeConfig()
        return pcall(function()
            if makefolder and isfolder and not isfolder("UZEXHub") then makefolder("UZEXHub") end
            writefile(CFG, HttpService:JSONEncode(Config))
        end)
    end
    loadConfig()
    -- Gộp nhiều lần bật/tắt liên tiếp thành 1 lần ghi file
    local saveQueued = false
    local function saveConfig()
        if saveQueued then return end
        saveQueued = true
        task.delay(0.3, function()
            saveQueued = false
            writeConfig()
        end)
    end
    local LP = Players.LocalPlayer
    -- Dò GUI câu cá theo tên (đoán): gui = tên chứa fishing/reel/catch đang hiện,
    -- bar = con có tên chứa "bar". Nếu sai, bấm nút debug để xem tên thật.
    local cache = { t = 0 }
    -- Hiện thật sự = chính nó và mọi cha đều hiện (Visible / Enabled)
    local function isShown(d)
        while d do
            if d:IsA("GuiObject") then
                if not d.Visible then return false end
            elseif d:IsA("LayerCollector") then
                return d.Enabled
            end
            d = d.Parent
        end
        return false
    end
    local function isBarName(d)
        if not d:IsA("GuiObject") then return false end
        local n = d.Name:lower()
        return n:find("bar") ~= nil
            and not (n:find("bg") or n:find("background") or n:find("progress") or n:find("fill"))
    end
    local function findBar(root)
        if isBarName(root) and isShown(root) then return root end
        for _, d in ipairs(root:GetDescendants()) do
            if isBarName(d) and isShown(d) then return d end
        end
    end
    local function scan()
        -- thanh cũ còn dùng được thì giữ, khỏi quét lại cả PlayerGui
        if cache.bar and cache.bar.Parent and isShown(cache.bar) then return end
        if os.clock() - cache.t < 0.5 then return end
        cache.t = os.clock()
        cache.gui, cache.bar = nil, nil
        local pg = LP:FindFirstChild("PlayerGui")
        if not pg then return end
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("GuiObject") or d:IsA("ScreenGui") then
                local n = d.Name:lower()
                if (n:find("fishing") or n:find("reel") or n:find("catch")) and isShown(d) then
                    local bar = findBar(d)
                    if bar then
                        cache.gui, cache.bar = d, bar
                        break
                    end
                end
            end
        end
    end
    local function realFishing()
        local pg = LP:FindFirstChild("PlayerGui")
        local main = pg and pg:FindFirstChild("MainGui")
        local fg = main and main:FindFirstChild("Fishing")
        local bf = fg and fg:FindFirstChild("BarFrame")
        local bar = bf and bf:FindFirstChild("Bar")
        if fg and bar then return fg, bar end
    end
    return {
        Config = Config,
        SaveConfig = saveConfig,
        SaveConfigNow = writeConfig,
        LoadConfig = loadConfig,
        ResetConfig = resetConfig,
        Players = Players,
        LocalPlayer = LP,
        ReplicatedStorage = game:GetService("ReplicatedStorage"),
        GetModuleData = function(m) local ok, r = pcall(require, m) return ok and r or nil end,
        UzexFilter = { Skip = false, SkippingFish = false, SecretFarmAllowed = function() return false end },
        getChar = function() return LP.Character end,
        -- Các hàm dưới phụ thuộc giao diện game, script chính cần cấp lại:
        -- Đường dẫn thật của game (lấy từ loader.lua): MainGui.Fishing.BarFrame.Bar
        -- Không thấy thì mới quay về dò theo tên.
        getFishingGui = function()
            local g = realFishing()
            if g then return g end
            scan()
            return cache.gui
        end,
        getFishingBar = function()
            local g, bar = realFishing()
            if bar then return bar end
            scan()
            return cache.bar
        end,
        Debug = function()
            local pg = LP:FindFirstChild("PlayerGui")
            if not pg then return end
            print("[UZEX] ---- GUI ứng viên ----")
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("GuiObject") then
                    local n = d.Name:lower()
                    if n:find("fish") or n:find("reel") or n:find("catch") or n:find("bar") then
                        print(d:GetFullName(), d.ClassName, "Visible=" .. tostring(d.Visible),
                            "Pos=" .. tostring(d.Position))
                    end
                end
            end
        end,
        getStats = function()
            local c = LP.Character
            return c and c:FindFirstChild("Stats")
        end,
        getSkillBtnFrame = function() return nil end,
    }
end

local env = (getgenv and getgenv()) or _G
if not env.UZEX_NO_AUTOUI then
    task.spawn(function()
        local ok, err = pcall(function() Mount(StandaloneCtx()) end)
        if not ok then warn("[UZEX] Mount: " .. tostring(err)) end
    end)
end

return { AutoExecute = AutoExecute, LockBar = LockBar, EspSkill = EspSkill, Mount = Mount, UI = UzexUI }
