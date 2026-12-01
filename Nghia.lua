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

    local function LockFishingBar()
        if isLockingBar then return end
        if UzexFilter.Skip or UzexFilter.SkippingFish then return end
        if UzexFilter.SecretFarmAllowed() then return end
        if not ctx.getFishingGui() or not ctx.getFishingGui().Visible or not ctx.getFishingBar() then return end
        if not (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss) then return end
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
            ctx.getFishingBar():TweenPosition(CENTER_BAR_POS, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0, true)
            ctx.getFishingBar().Position = CENTER_BAR_POS
        end)
        isLockingBar = false
    end

    local function BindFishingBarLock()
        if ctx.getFishingBar() and ctx.getFishingBar() ~= boundBar then
            if barPosConn then
                pcall(function() barPosConn:Disconnect() end)
                barPosConn = nil
            end
            boundBar = ctx.getFishingBar()
            barPosConn = ctx.getFishingBar():GetPropertyChangedSignal("Position"):Connect(function()
                if not isLockingBar and ctx.getFishingBar().Position.X.Scale ~= 0.5 then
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
        slot.BackgroundTransparency = 0.1
        slot.BorderSizePixel = 0
        slot.ScaleType = Enum.ScaleType.Fit
        slot.Image = ""
        slot.Parent = parent
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = slot
        local s = Instance.new("UIStroke"); s.Name = "Ring"; s.Thickness = 2; s.Color = color; s.Parent = slot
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
        gui.Size = UDim2.new(0, 190, 0, 126)
        gui.StudsOffset = Vector3.new(0, 4.2, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = CARD_DISTANCE
        local frame = Instance.new("Frame")
        frame.Name = "Card"; frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        frame.BackgroundTransparency = 0.3
        frame.BorderSizePixel = 0; frame.Parent = gui
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = frame
        local st = Instance.new("UIStroke"); st.Thickness = 1.6; st.Color = PURPLE; st.Parent = frame
        local title = Instance.new("TextLabel")
        title.Name = "Title"; title.BackgroundTransparency = 1
        title.Position = UDim2.new(0, 0, 0, 6); title.Size = UDim2.new(1, 0, 0, 20)
        title.Font = Enum.Font.GothamBold; title.TextSize = 15
        title.TextColor3 = Color3.new(1, 1, 1); title.Text = ""; title.Parent = frame
        local grid = Instance.new("Frame")
        grid.Name = "Grid"; grid.BackgroundTransparency = 1
        grid.Position = UDim2.new(0, 0, 0, 32); grid.Size = UDim2.new(1, 0, 1, -36)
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
        slot.Txt.TextStrokeTransparency = 0.2
        slot.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        slot.Txt.TextTransparency = has and 0 or 0.5
        slot.Ring.Color = (has and not onCd) and WHITE or Color3.fromRGB(110, 110, 110)
    end

    local function refreshCard(gui, player, char)
        local card = gui:FindFirstChild("Card")
        if not card then return end
        card.Title.Text = player.DisplayName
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
end

-------------------------------------------------------------------------------
-- Mount: dựng cửa sổ UzexUI và gắn 3 module vào (Chính + PVP)
-- Dùng: local ui = Features.Mount({Config=..., SaveConfig=..., LocalPlayer=..., Players=...,
--                                  ReplicatedStorage=..., GetModuleData=..., UzexFilter=..., get...=...})
-------------------------------------------------------------------------------
local UI_PATH = "UZEXHub/UzexUI.lua" -- đổi cho khớp tên file UI của bạn

local function Mount(ctx)
    ctx.Library = ctx.Library or loadstring(readfile(UI_PATH))()
    local win = ctx.Library:CreateWindow({ Name = "UZEX Hub" })
    local tabMain = win:CreateTab("Chính")
    local tabPvp = win:CreateTab("PVP")

    local ui = { Window = win }
    ui.AutoExecute = AutoExecute(ctx)
    ui.AutoExecute.CreateUI(tabMain)
    ui.LockBar = LockBar(ctx)
    ui.LockBar.CreateUI(tabMain)

    ctx.Tab = tabPvp -- EspSkill tự tạo toggle trong ctx.Tab
    ui.EspSkill = EspSkill(ctx)
    return ui
end

return { AutoExecute = AutoExecute, LockBar = LockBar, EspSkill = EspSkill, Mount = Mount }
