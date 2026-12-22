-- Uzex Hub | Key Loader (UI mới có hiệu ứng)
-- Premium (không hiện bảng nhập key):
--   getgenv().Key = "UZEX-XXXX-XXXX-XXXX-XXXX"
--   loadstring(game:HttpGet("https://link-toi-file-nay"))()
-- Free: chạy script không cần đặt key, bấm "Get key" để mở trang lấy key,
--   dán key vào ô rồi bấm "Check key". Key đúng được lưu lại cho lần sau.

---------------- CẤU HÌNH (chủ bot sửa) ----------------
local API_URL        = "https://uzex.izen-ws.workers.dev"   -- server kiểm tra key (premium cũng nằm ở web)
local SCRIPT_PREMIUM = "https://uzexhuh.izen-ws.workers.dev"
local SCRIPT_FREE    = "https://uzexhuh.izen-ws.workers.dev"
local WEB_API        = "https://uzex.izen-ws.workers.dev"                   -- server web cấp key free (phải có /verify)
local GET_KEY_URL    = "https://uzex.izen-ws.workers.dev/uzexhub"          -- trang lấy key free
local SAVE_FILE      = "UzexHub_Key.txt"                                       -- nơi lưu key đã nhập đúng
---------------------------------------------------------

local HttpService      = game:GetService("HttpService")
local Analytics        = game:GetService("RbxAnalyticsService")
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Lighting         = game:GetService("Lighting")
local CoreGui          = game:GetService("CoreGui")

---------------- THEME + HÀM HỖ TRỢ UI ----------------
local THEME = {
    BG       = Color3.fromRGB(10, 10, 10),
    SURFACE  = Color3.fromRGB(22, 22, 22),
    SURFACE2 = Color3.fromRGB(38, 38, 38),
    STROKE   = Color3.fromRGB(66, 66, 66),
    TEXT     = Color3.fromRGB(245, 245, 245),
    MUTED    = Color3.fromRGB(150, 150, 150),
    ACCENT   = Color3.fromRGB(255, 255, 255),
    ACCENT2  = Color3.fromRGB(165, 165, 165),
    PINK     = Color3.fromRGB(95, 95, 95),
    OK       = Color3.fromRGB(255, 255, 255),
    OK2      = Color3.fromRGB(190, 190, 190),
    BAD      = Color3.fromRGB(175, 175, 175),
}
local WHITE = Color3.new(1, 1, 1)
local CENTER = Vector2.new(0.5, 0.5)

local function tween(obj, time, props, style, dir)
    local ok, tw = pcall(function()
        return TweenService:Create(
            obj,
            TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
            props
        )
    end)
    if ok and tw then
        tw:Play()
        return tw
    end
end

local function make(class, props)
    local o = Instance.new(class)
    local parent = props.Parent
    for k, v in pairs(props) do
        if k ~= "Parent" then o[k] = v end
    end
    o.Parent = parent
    return o
end

local function corner(o, r)
    return make("UICorner", { CornerRadius = UDim.new(0, r), Parent = o })
end

local function stroke(o, color, thickness, transparency)
    return make("UIStroke", {
        Color = color, Thickness = thickness or 1, Transparency = transparency or 0, Parent = o,
    })
end

local function gradient(o, c0, c1, rot)
    return make("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 0, Parent = o })
end

-- chạy dải màu trượt vô hạn (hiệu ứng shimmer)
local function loopOffset(grad, fromX, toX, t)
    grad.Offset = Vector2.new(fromX, 0)
    local tw = TweenService:Create(
        grad,
        TweenInfo.new(t, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
        { Offset = Vector2.new(toX, 0) }
    )
    tw:Play()
    return tw
end

local function getGuiParent()
    local parent
    pcall(function()
        parent = (type(gethui) == "function" and gethui()) or CoreGui
    end)
    return parent or Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function newGui(name, order, ignoreInset)
    local parent = getGuiParent()
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
    return make("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        IgnoreGuiInset = ignoreInset,
        DisplayOrder = order,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = parent,
    })
end

local function viewport()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(800, 600)
end

---------------- THÔNG BÁO (TOAST) MỚI ----------------
-- makeToast(kind, title, text) -> handle { setProgress, update, countdown, close }
-- kind: "success" | "error" | "info"
local toastGui
local TOAST_KINDS = {
    success = { color = THEME.OK,      glyph = "✓" },
    error   = { color = THEME.BAD,     glyph = "✕" },
    info    = { color = THEME.ACCENT2, glyph = "i" },
}

local function shimmerRamp(c)
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, c),
        ColorSequenceKeypoint.new(0.5, c:Lerp(Color3.fromRGB(80, 80, 80), 0.6)),
        ColorSequenceKeypoint.new(1, c),
    })
end

local function makeToast(kind, title, text)
    local W = math.clamp(viewport().X * 0.85, 240, 300)
    if toastGui then pcall(function() toastGui:Destroy() end) end
    local gui = newGui("UzexToast", 10002, true)
    toastGui = gui

    local cur = TOAST_KINDS[kind] or TOAST_KINDS.info
    local HIDDEN = UDim2.new(0.5, 0, 0, -70)
    local SHOWN = UDim2.new(0.5, 0, 0, 4)

    local card = make("CanvasGroup", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = HIDDEN,
        Size = UDim2.fromOffset(W, 54),
        BackgroundColor3 = THEME.BG,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        Parent = gui,
    })
    corner(card, 12)
    local cardStroke = stroke(card, cur.color, 1.2, 0.45)

    local accent = make("Frame", {
        Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = cur.color, BorderSizePixel = 0, Parent = card,
    })

    -- icon + vòng sóng lan ra
    local iconWrap = make("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, -1),
        Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = card,
    })
    local ring = make("Frame", {
        AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Parent = iconWrap,
    })
    corner(ring, 100)
    local ringStroke = stroke(ring, cur.color, 2, 1)

    local badge = make("Frame", {
        AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = cur.color, BackgroundTransparency = 0.82, Parent = iconWrap,
    })
    corner(badge, 100)
    local badgeStroke = stroke(badge, cur.color, 1.2, 0.1)
    local badgeScale = make("UIScale", { Scale = 0, Parent = badge })
    local glyph = make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack,
        Text = cur.glyph, TextSize = 15, TextColor3 = cur.color, Parent = badge,
    })

    local titleL = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(50, 8), Size = UDim2.new(1, -60, 0, 16),
        Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left, Text = title, Parent = card,
    })
    local textL = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(50, 25), Size = UDim2.new(1, -60, 0, 24),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = THEME.MUTED,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Text = text, Parent = card,
    })

    -- thanh tiến trình ở đáy
    local track = make("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = THEME.SURFACE2, BorderSizePixel = 0, Parent = card,
    })
    local fill = make("Frame", {
        Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = track,
    })
    local fillGrad = make("UIGradient", { Color = shimmerRamp(cur.color), Parent = fill })
    local shimmer = loopOffset(fillGrad, -1, 1, 1.2)

    local closed = false
    local handle = {}

    local function applyKind(k)
        local nk = TOAST_KINDS[k]
        if not nk then return end
        cur = nk
        tween(accent, 0.3, { BackgroundColor3 = nk.color })
        tween(cardStroke, 0.3, { Color = nk.color })
        tween(badge, 0.3, { BackgroundColor3 = nk.color })
        tween(badgeStroke, 0.3, { Color = nk.color })
        tween(glyph, 0.3, { TextColor3 = nk.color })
        glyph.Text = nk.glyph
        fillGrad.Color = shimmerRamp(nk.color)
        badgeScale.Scale = 0.55
        tween(badgeScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
    end

    function handle.setProgress(alpha, t)
        if closed then return end
        tween(fill, t or 0.5, { Size = UDim2.fromScale(alpha, 1) }, Enum.EasingStyle.Quad)
    end

    function handle.update(newTitle, newText, newKind)
        if closed then return end
        if newKind then applyKind(newKind) end
        if newTitle then titleL.Text = newTitle end
        if newText then textL.Text = newText end
    end

    function handle.close(delay)
        task.delay(delay or 0, function()
            if closed then return end
            closed = true
            tween(card, 0.4, { Position = HIDDEN }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            tween(card, 0.35, { GroupTransparency = 1 })
            task.wait(0.45)
            pcall(function() shimmer:Cancel() end)
            pcall(function() gui:Destroy() end)
            if toastGui == gui then toastGui = nil end
        end)
    end

    -- thanh chạy ngược rồi tự đóng (dùng cho lỗi/thông tin)
    function handle.countdown(d)
        if closed then return end
        fill.Size = UDim2.fromScale(1, 1)
        tween(fill, d, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        handle.close(d)
    end

    -- hiệu ứng vào: trượt xuống + nảy, icon bật ra, vòng sóng lan
    tween(card, 0.6, { Position = SHOWN }, Enum.EasingStyle.Back)
    tween(card, 0.3, { GroupTransparency = 0 })
    task.delay(0.25, function()
        tween(badgeScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        for _ = 1, 2 do
            if not gui.Parent then return end
            ring.Size = UDim2.fromScale(1, 1)
            ringStroke.Transparency = 0.15
            tween(ring, 0.9, { Size = UDim2.fromScale(1.9, 1.9) })
            tween(ringStroke, 0.9, { Transparency = 1 })
            task.wait(0.9)
        end
    end)

    return handle
end

local function notify(msg, kind)
    warn("[Uzex] " .. msg)
    kind = kind or "error"
    local t = makeToast(kind, kind == "error" and "Error" or "Uzex Hub", msg)
    t.countdown(6)
end

---------------- HWID + HTTP ----------------
local function getHwid()
    local ok, id = pcall(function()
        if type(gethwid) == "function" then return gethwid() end
        return Analytics:GetClientId()
    end)
    return ok and id or nil
end

local hwid = getHwid()
if not hwid or hwid == "" then
    return notify("Couldn't get HWID from the executor.")
end

-- ngrok free hiện trang cảnh báo HTML nếu không có header này -> JSON bị lỗi.
-- game:HttpGet không gửi được header, nên dùng hàm request của executor.
local function httpGet(u)
    local req = (syn and syn.request) or (http and http.request)
        or http_request or request or (fluxus and fluxus.request)
    if req then
        local ok, r = pcall(req, {
            Url = u,
            Method = "GET",
            Headers = {
                ["ngrok-skip-browser-warning"] = "1",
                ["User-Agent"] = "UzexLoader/1.0",
            },
        })
        local b = ok and r and (r.Body or r.body)
        if b then return b end
    end
    return game:HttpGet(u)
end

local REASONS = {
    invalid_key   = "Key doesn't exist.",
    expired       = "Key has expired.",
    hwid_mismatch = "Linked to another device. Reset HWID in Discord, then wait here.",
}

-- Kiểm tra key ở 1 server. Trả về tier, hoặc nil + thông báo + cờ lỗi kết nối.
local function verifyAt(base, key)
    local url = string.format(
        "%s/verify?key=%s&hwid=%s",
        base, HttpService:UrlEncode(key), HttpService:UrlEncode(hwid)
    )
    local okReq, body = pcall(httpGet, url)
    if not okReq then
        return nil, "Couldn't connect to the key server.", true
    end
    local okJson, res = pcall(function() return HttpService:JSONDecode(body) end)
    if not okJson or type(res) ~= "table" then
        return nil, "Server returned invalid data: " .. tostring(body):sub(1, 80), true
    end
    if not res.ok then
        return nil, REASONS[res.reason] or ("Key rejected: " .. tostring(res.reason)), false
    end
    return string.lower(tostring(res.tier or "free"))
end

-- Thử server web trước (key free), rồi tới bot (key premium).
-- Trả về "free" / "premium", hoặc nil kèm thông báo lỗi.
local function verify(key)
    local tier, msg, connErr = verifyAt(WEB_API, key)
    if tier then return tier end

    if API_URL == WEB_API then return nil, msg end   -- cùng 1 server thì không hỏi lại
    local tier2, msg2, connErr2 = verifyAt(API_URL, key)
    if tier2 then return tier2 end

    -- ưu tiên hiện lỗi "thật" (key sai/hết hạn) thay vì lỗi kết nối
    if connErr and not connErr2 then return nil, msg2 end
    if connErr2 and not connErr then return nil, msg end
    return nil, msg2 or msg
end

---------------- TẢI SCRIPT (có thông báo "Valid key" mới) ----------------
local function launch(tier, key)
    local toast = makeToast("success", "Valid key", string.upper(tier) .. "  •  Loading script...")
    toast.setProgress(0.3, 0.7)

    local function fail(msg, logMsg)
        if logMsg then warn(logMsg) end
        warn("[Uzex] " .. msg)
        toast.update("Error", msg, "error")
        toast.countdown(6)
    end

    local scriptUrl = (tier == "premium") and SCRIPT_PREMIUM or SCRIPT_FREE
    if key then getgenv().Key = key end   -- script chính đọc key từ getgenv().Key

    -- Bước 1: tải nội dung script
    local okGet, src = pcall(function() return game:HttpGet(scriptUrl) end)
    if not okGet or type(src) ~= "string" or src == "" then
        return fail("Couldn't load the script. Check the GitHub link.", "[Uzex Hub] HttpGet error: " .. tostring(src))
    end
    toast.setProgress(0.7, 0.4)

    -- Bước 2: biên dịch (nếu nội dung không phải code Lua, ví dụ trang 404, sẽ báo ở đây)
    local fn, compileErr = loadstring(src)
    if not fn then
        warn("[Uzex Hub] First 60 characters: " .. src:sub(1, 60))
        return fail(
            "Downloaded script isn't valid code: " .. src:sub(1, 40),
            "[Uzex Hub] Invalid downloaded script: " .. tostring(compileErr)
        )
    end

    -- Tải xong -> hoàn tất thanh tiến trình, đóng thông báo rồi chạy script
    toast.setProgress(1, 0.3)
    toast.update("Loaded", "Launching Uzex Hub...")
    toast.close(1.6)

    -- Bước 3: chạy
    local okRun, err = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
    if not okRun then
        warn("[Uzex Hub] Script runtime error: " .. tostring(err))
        notify("Script error: " .. tostring(err):sub(1, 120))
    end
end

local function saveKey(key)
    pcall(function()
        if type(writefile) == "function" then
            writefile(SAVE_FILE, key)
        end
    end)
end

local function savedKey()
    local value
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_FILE) then
            value = readfile(SAVE_FILE)
        end
    end)
    if type(value) == "string" then
        value = value:gsub("%s+", "")
        if value ~= "" then
            return value
        end
    end
    return nil
end

---------------- BẢNG NHẬP KEY MỚI (cho người dùng free) ----------------
local function showPrompt(prefill, reason)
    local gui = newGui("UzexKeyPrompt", 10001, true)
    local W = math.clamp(viewport().X * 0.92, 290, 390)
    local H = 304

    -- nền tối + blur
    local backdrop = make("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gui,
    })
    tween(backdrop, 0.5, { BackgroundTransparency = 0.45 })

    local blur
    pcall(function()
        local oldBlur = Lighting:FindFirstChild("UzexBlur")
        if oldBlur then oldBlur:Destroy() end
        blur = make("BlurEffect", { Name = "UzexBlur", Size = 0, Parent = Lighting })
        tween(blur, 0.6, { Size = 14 })
    end)

    -- holder (kéo thả được) > card (hiệu ứng vào/ra)
    local holder = make("Frame", {
        AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Parent = gui,
    })
    local card = make("CanvasGroup", {
        AnchorPoint = CENTER, Position = UDim2.new(0.5, 0, 0.5, 26), Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.BG, BorderSizePixel = 0, GroupTransparency = 1, Active = true, Parent = holder,
    })
    corner(card, 20)
    local cardScale = make("UIScale", { Scale = 0.84, Parent = card })

    -- viền gradient xoay liên tục
    local cardStroke = stroke(card, WHITE, 1.8, 0.1)
    local strokeGrad = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.ACCENT),
            ColorSequenceKeypoint.new(0.35, THEME.ACCENT2),
            ColorSequenceKeypoint.new(0.7, THEME.PINK),
            ColorSequenceKeypoint.new(1, THEME.ACCENT),
        }),
        Parent = cardStroke,
    })
    local heartbeat = RunService.Heartbeat:Connect(function()
        strokeGrad.Rotation = (os.clock() * 80) % 360
    end)

    -- nền gradient nhẹ + dải sáng chạy trên đỉnh
    local bg = make("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 0, Parent = card,
    })
    gradient(bg, Color3.fromRGB(24, 24, 24), Color3.fromRGB(8, 8, 8), 90)
    local topBar = make("Frame", {
        Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 2, Parent = card,
    })
    local topGrad = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.ACCENT),
            ColorSequenceKeypoint.new(0.5, THEME.PINK),
            ColorSequenceKeypoint.new(1, THEME.ACCENT2),
        }),
        Parent = topBar,
    })
    local topTween = loopOffset(topGrad, -1, 1, 2.2)

    -- các khối nội dung, hiện lần lượt (stagger)
    local sections = {}
    local function section(y, h)
        local s = make("CanvasGroup", {
            Position = UDim2.fromOffset(16, y - 4 + 14), Size = UDim2.new(1, -32, 0, h + 8),
            BackgroundTransparency = 1, GroupTransparency = 1, Parent = card,
        })
        local inner = make("Frame", {
            Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8),
            BackgroundTransparency = 1, Parent = s,
        })
        table.insert(sections, { obj = s, y = y })
        return inner
    end

    -- Header
    local header = section(22, 44)
    local logo = make("Frame", {
        Size = UDim2.fromOffset(42, 42), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = header,
    })
    corner(logo, 12)
    gradient(logo, THEME.ACCENT, THEME.ACCENT2, 45)
    make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack,
        Text = "U", TextSize = 22, TextColor3 = THEME.BG, Parent = logo,
    })
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(54, 2), Size = UDim2.new(1, -90, 0, 22),
        Font = Enum.Font.GothamBold, TextSize = 19, TextColor3 = THEME.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Uzex Hub", Parent = header,
    })
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(54, 24), Size = UDim2.new(1, -90, 0, 16),
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.MUTED,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Key System", Parent = header,
    })
    local close = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = THEME.SURFACE2, BackgroundTransparency = 0.4, AutoButtonColor = false,
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = THEME.MUTED, Text = "✕", Parent = header,
    })
    corner(close, 10)
    close.MouseEnter:Connect(function()
        tween(close, 0.15, { BackgroundColor3 = THEME.TEXT, BackgroundTransparency = 0.05, TextColor3 = THEME.BG })
    end)
    close.MouseLeave:Connect(function()
        tween(close, 0.2, { BackgroundColor3 = THEME.SURFACE2, BackgroundTransparency = 0.4, TextColor3 = THEME.MUTED })
    end)

    -- Mô tả
    local desc = section(78, 34)
    make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = THEME.MUTED, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Text = "Free: press \"Get key\", follow the website, then paste your key in the box below.",
        Parent = desc,
    })

    -- Ô nhập key
    local inputWrap = section(122, 46)
    local inputBox = make("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.SURFACE, BorderSizePixel = 0,
        ClipsDescendants = true, Parent = inputWrap,
    })
    corner(inputBox, 12)
    local inStroke = stroke(inputBox, THEME.STROKE, 1, 0)
    local tag = make("TextLabel", {
        Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, 42, 1, -16), BackgroundColor3 = THEME.SURFACE2,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = THEME.MUTED, Text = "KEY", Parent = inputBox,
    })
    corner(tag, 8)
    local input = make("TextBox", {
        Position = UDim2.fromOffset(60, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = THEME.TEXT, PlaceholderText = "Paste your key here",
        PlaceholderColor3 = THEME.MUTED, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        Text = prefill or "", Parent = inputBox,
    })
    local focusBar = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(0, 0, 0, 2),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = inputBox,
    })
    gradient(focusBar, THEME.ACCENT, THEME.ACCENT2, 0)

    local function resetInputStroke()
        local focused = input:IsFocused()
        tween(inStroke, 0.25, {
            Color = focused and THEME.ACCENT or THEME.STROKE, Thickness = focused and 1.6 or 1,
        })
    end
    input.Focused:Connect(function()
        tween(inStroke, 0.2, { Color = THEME.ACCENT, Thickness = 1.6 })
        tween(focusBar, 0.35, { Size = UDim2.new(1, -24, 0, 2) })
        tween(tag, 0.2, { BackgroundColor3 = THEME.ACCENT, TextColor3 = THEME.BG })
    end)
    input.FocusLost:Connect(function()
        resetInputStroke()
        tween(focusBar, 0.3, { Size = UDim2.new(0, 0, 0, 2) })
        tween(tag, 0.25, { BackgroundColor3 = THEME.SURFACE2, TextColor3 = THEME.MUTED })
    end)
    inputBox.MouseEnter:Connect(function()
        if not input:IsFocused() then tween(inStroke, 0.15, { Color = Color3.fromRGB(110, 110, 110) }) end
    end)
    inputBox.MouseLeave:Connect(function()
        if not input:IsFocused() then tween(inStroke, 0.2, { Color = THEME.STROKE }) end
    end)

    -- Trạng thái
    local statusWrap = section(176, 18)
    local status = make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = THEME.MUTED, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = statusWrap,
    })

    -- Nút
    local rowWrap = section(204, 44)
    local function makeButton(text, pos, size, primary)
        local b = make("TextButton", {
            Position = pos, Size = size, BackgroundColor3 = primary and WHITE or THEME.SURFACE2,
            AutoButtonColor = false, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = primary and THEME.BG or THEME.TEXT, Text = text, ClipsDescendants = true, Parent = rowWrap,
        })
        corner(b, 12)
        local sc = make("UIScale", { Parent = b })
        local grad
        if primary then
            grad = gradient(b, THEME.ACCENT, THEME.ACCENT2, 25)
        else
            stroke(b, THEME.STROKE, 1, 0)
        end
        local overlay = make("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = primary and Color3.new(0, 0, 0) or WHITE,
            BackgroundTransparency = 1, BorderSizePixel = 0, Parent = b,
        })
        corner(overlay, 12)
        b.MouseEnter:Connect(function()
            tween(sc, 0.15, { Scale = 1.03 }); tween(overlay, 0.15, { BackgroundTransparency = 0.9 })
        end)
        b.MouseLeave:Connect(function()
            tween(sc, 0.2, { Scale = 1 }); tween(overlay, 0.2, { BackgroundTransparency = 1 })
        end)
        b.MouseButton1Down:Connect(function()
            tween(sc, 0.08, { Scale = 0.95 }); tween(overlay, 0.08, { BackgroundTransparency = 0.8 })
        end)
        b.MouseButton1Up:Connect(function()
            tween(sc, 0.15, { Scale = 1.03 }, Enum.EasingStyle.Back); tween(overlay, 0.15, { BackgroundTransparency = 0.9 })
        end)
        return b, grad
    end
    local checkBtn, checkGrad = makeButton("Check key", UDim2.fromOffset(0, 0), UDim2.new(0.58, -5, 1, 0), true)
    local getBtn = makeButton("Get key", UDim2.new(0.58, 5, 0, 0), UDim2.new(0.42, -5, 1, 0), false)

    -- Footer
    local footer = section(264, 16)
    make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = Color3.fromRGB(110, 110, 110), Text = "Valid keys are saved for next time",
        Parent = footer,
    })

    ------------- logic -------------
    local done, busy, spinning = false, false, false

    local function setStatus(msg, color)
        status.Text = msg
        status.TextColor3 = color or THEME.MUTED
        status.TextTransparency = 1
        tween(status, 0.3, { TextTransparency = 0 })
    end

    local function shake()
        local base = holder.Position
        for _, dx in ipairs({ 10, -10, 7, -7, 3, 0 }) do
            tween(holder, 0.045, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Linear)
            task.wait(0.045)
        end
    end

    local function flashError()
        tween(inStroke, 0.1, { Color = THEME.BAD, Thickness = 1.8 })
        task.delay(0.9, function()
            if not done then resetInputStroke() end
        end)
    end

    local dragConn
    local function closeGui()
        if done then return end
        done = true
        tween(card, 0.3, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 20) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(cardScale, 0.3, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(backdrop, 0.35, { BackgroundTransparency = 1 })
        if blur then tween(blur, 0.35, { Size = 0 }) end
        task.delay(0.4, function()
            heartbeat:Disconnect()
            if dragConn then dragConn:Disconnect() end
            pcall(function() topTween:Cancel() end)
            gui:Destroy()
            if blur then blur:Destroy() end
        end)
    end

    local function onValid(tier, key)
        setStatus("Valid key (" .. string.upper(tier) .. ").", THEME.OK)
        saveKey(key)
        checkBtn.Text = "✓ Valid"
        checkGrad.Color = ColorSequence.new(THEME.OK, THEME.OK2)
        tween(inStroke, 0.25, { Color = THEME.OK, Thickness = 1.8 })
        tween(tag, 0.25, { BackgroundColor3 = THEME.OK, TextColor3 = THEME.BG })
        task.wait(0.8)
        closeGui()
        launch(tier, key)
    end

    -- Key đang gắn máy khác: tự kiểm tra lại mỗi 5 giây (tối đa 10 phút),
    -- bấm Reset HWID trong Discord xong là tự vào, không cần thoát game.
    local waitingKey
    local function waitForReset(key)
        if waitingKey == key then return end
        waitingKey = key
        task.spawn(function()
            local limit = os.clock() + 600
            while not done and waitingKey == key and os.clock() < limit do
                task.wait(5)
                if done or waitingKey ~= key then return end
                if input.Text:gsub("%s+", "") ~= key then break end
                if not busy then
                    local tier = verify(key)
                    if tier and not busy and not done then
                        busy = true
                        return onValid(tier, key)
                    end
                end
            end
            if waitingKey == key then waitingKey = nil end
        end)
    end

    local function submit()
        if busy or done then return end
        local typed = input.Text:gsub("%s+", "")
        if typed == "" then
            setStatus("Enter a key first.", THEME.BAD)
            flashError()
            return shake()
        end
        busy = true
        setStatus("Checking key...", THEME.MUTED)

        spinning = true
        task.spawn(function()
            local i = 0
            while spinning and not done do
                i = i % 3 + 1
                checkBtn.Text = "Checking" .. string.rep(".", i)
                task.wait(0.3)
            end
        end)

        task.spawn(function()
            local tier, message = verify(typed)
            spinning = false
            if tier then
                onValid(tier, typed)
            else
                checkBtn.Text = "Check key"
                setStatus(message or "Invalid key.", THEME.BAD)
                flashError()
                shake()
                busy = false
                if message == REASONS.hwid_mismatch then waitForReset(typed) end
            end
        end)
    end

    checkBtn.MouseButton1Click:Connect(submit)
    input.FocusLost:Connect(function(enterPressed)
        if enterPressed then submit() end
    end)
    getBtn.MouseButton1Click:Connect(function()
        local copied = false
        if type(setclipboard) == "function" then
            copied = pcall(setclipboard, GET_KEY_URL)
        end
        setStatus(
            copied and "Link copied. Paste it in your browser to get a key." or GET_KEY_URL,
            copied and THEME.OK or THEME.MUTED
        )
        if copied then
            getBtn.Text = "✓ Copied"
            task.delay(1.5, function()
                if getBtn.Parent then getBtn.Text = "Get key" end
            end)
        end
    end)
    close.MouseButton1Click:Connect(closeGui)

    -- kéo thả bảng
    local dragging, dragStart, startPos
    card.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, holder.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    dragConn = UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            holder.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)

    ------------- hiệu ứng vào -------------
    tween(card, 0.6, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })
    tween(cardScale, 0.65, { Scale = 1 }, Enum.EasingStyle.Back)
    for idx, s in ipairs(sections) do
        task.delay(0.2 + idx * 0.08, function()
            if done then return end
            tween(s.obj, 0.55, { GroupTransparency = 0, Position = UDim2.fromOffset(16, s.y - 4) })
        end)
    end

    if prefill and reason == REASONS.hwid_mismatch then
        setStatus(reason, THEME.BAD)
        waitForReset(prefill)
    end
end

---------------- Luồng chính ----------------
-- 1) Premium: getgenv().Key = "..." -> kiểm tra và vào thẳng.
local presetKey = getgenv().Key
if type(presetKey) == "string" and presetKey:gsub("%s+", "") ~= "" then
    presetKey = presetKey:gsub("%s+", "")
    local tier, message = verify(presetKey)
    if tier then
        saveKey(presetKey)
        return launch(tier, presetKey)
    end
    notify(message or "Invalid key.")
    return showPrompt(presetKey, message)
end

-- 2) Key đã lưu từ lần trước (free hoặc premium).
local stored = savedKey()
if stored then
    local tier, message = verify(stored)
    if tier then
        return launch(tier, stored)
    end
    if message == REASONS.hwid_mismatch then
        return showPrompt(stored, message)
    end
end

-- 3) Free: hiện bảng nhập key, có nút "Get key".
showPrompt()
