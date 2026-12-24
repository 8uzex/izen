local API_URL    = "https://uzex.izen-ws.workers.dev"
local SCRIPT_URL = "https://raw.githubusercontent.com/8uzex/izen/refs/heads/main/loader.lua"
local SAVE_FILE  = "UzexHub_Key.txt"
local LANGUAGE   = "auto"
if not game:IsLoaded() then game.Loaded:Wait() end
local HttpService      = game:GetService("HttpService")
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local GET_KEY_URL = API_URL .. "/uzexhub"
local GENV     = (type(getgenv) == "function" and getgenv()) or _G
local VI = {
["Key doesn't exist. New key? Wait a minute, then try again."] = "Key không tồn tại. Key vừa lấy thì chờ 1 phút rồi thử lại.",
["Key has expired. Press Get key for a new one."] = "Key đã hết hạn. Bấm Lấy key để lấy key mới.",
["Linked to another device. Reset HWID (website/Discord), then wait here."] = "Key đang gắn máy khác. Reset HWID (web/Discord) rồi chờ ở đây.",
["Couldn't connect to the key server."] = "Không kết nối được server key.",
["No connection. Your key is still saved, press Check key to retry."] = "Lỗi mạng. Key vẫn còn lưu, bấm Kiểm tra để thử lại.",
["Your saved key is no longer valid. Press Get key for a new one."] = "Key đã lưu không còn dùng được. Bấm Lấy key để lấy key mới.",
["Something went wrong"] = "Có lỗi xảy ra",
["Couldn't get HWID from the executor."] = "Executor không cho lấy HWID.",
["Valid key"] = "Key hợp lệ",
["Loading script..."] = "Đang tải script...",
["Slow network, still loading..."] = "Mạng chậm, vẫn đang tải...",
["Couldn't load the script. Check your connection and run it again."] = "Không tải được script. Kiểm tra mạng rồi chạy lại.",
["The script server returned bad data. Try again in a few minutes."] = "Server script trả về dữ liệu lỗi. Thử lại sau vài phút.",
["Ready"] = "Sẵn sàng",
["Uzex Hub is starting..."] = "Đang mở Uzex Hub...",
["Script error:"] = "Script bị lỗi:",
["Key System"] = "Hệ thống key",
["1. Press Get key, open link in browser\n2. Copy your key and paste it below"] = "1. Bấm Lấy key, mở link bằng trình duyệt\n2. Copy key rồi dán vào ô bên dưới",
["Paste your key here"] = "Dán key vào đây",
["Paste"] = "Dán",
["Check key"] = "Kiểm tra",
["Checking"] = "Đang kiểm tra",
["Get key"] = "Lấy key",
["✓ Copied"] = "✓ Đã copy",
["✓ Valid"] = "✓ Đúng key",
["Valid keys are saved for next time"] = "Key đúng sẽ được lưu cho lần sau",
["Enter a key first."] = "Bạn chưa nhập key.",
["Checking key..."] = "Đang kiểm tra key...",
["Checking your saved key..."] = "Đang kiểm tra key đã lưu...",
["No Uzex key in your clipboard. Copy the key first."] = "Chưa có key Uzex trong bộ nhớ tạm. Hãy copy key trước.",
["Link copied. Paste it in your browser to get a key."] = "Đã copy link. Dán vào trình duyệt để lấy key.",
["Hold the link to copy it, then open it in your browser."] = "Nhấn giữ link để copy rồi mở bằng trình duyệt.",
}
local isVi = LANGUAGE == "vi"
if LANGUAGE == "auto" then
pcall(function() isVi = string.sub(string.lower(Players.LocalPlayer.LocaleId), 1, 2) == "vi" end)
end
local function L(text) return isVi and VI[text] or text end
local THEME = {
BG       = Color3.fromRGB(10, 10, 10),
SURFACE  = Color3.fromRGB(22, 22, 22),
SURFACE2 = Color3.fromRGB(38, 38, 38),
STROKE   = Color3.fromRGB(66, 66, 66),
TEXT     = Color3.fromRGB(245, 245, 245),
MUTED    = Color3.fromRGB(150, 150, 150),
ACCENT   = Color3.fromRGB(255, 255, 255),
ACCENT2  = Color3.fromRGB(165, 165, 165),
DARK     = Color3.fromRGB(95, 95, 95),
LIGHT    = Color3.fromRGB(190, 190, 190),
BAD      = Color3.fromRGB(175, 175, 175),
}
local WHITE = THEME.ACCENT
local CENTER = Vector2.new(0.5, 0.5)
local function tween(obj, time, props, style, dir)
local tw = TweenService:Create(
obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props
)
tw:Play()
return tw
end
local function loop(obj, time, props)
local tw = TweenService:Create(
obj, TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), props
)
tw:Play()
return tw
end
local FULL = UDim2.fromScale(1, 1)
local DEFAULTS = {
Frame       = { BorderSizePixel = 0, BackgroundColor3 = WHITE },
CanvasGroup = { BorderSizePixel = 0, BackgroundColor3 = THEME.BG },
TextButton  = { BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold },
TextBox     = { BorderSizePixel = 0, ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextColor3 = THEME.TEXT },
TextLabel   = {
BorderSizePixel = 0, BackgroundTransparency = 1, Size = FULL,
Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.MUTED,
},
}
local function make(class, props)
local o = Instance.new(class)
for k, v in pairs(DEFAULTS[class] or {}) do o[k] = v end
for k, v in pairs(props) do
if k ~= "Parent" then o[k] = v end
end
o.Parent = props.Parent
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
local function slide(grad, time)
grad.Offset = Vector2.new(-1, 0)
return loop(grad, time, { Offset = Vector2.new(1, 0) })
end
local GUI_PARENTS = {
function() return type(gethui) == "function" and gethui() or nil end,
function() return game:GetService("CoreGui") end,
function() return Players.LocalPlayer:WaitForChild("PlayerGui", 10) end,
}
local function newGui(name, order)
local gui = make("ScreenGui", {
Name = name,
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = order,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
for _, getParent in ipairs(GUI_PARENTS) do
local ok = pcall(function()
local parent = getParent()
local old = parent:FindFirstChild(name)
if old then old:Destroy() end
gui.Parent = parent
end)
if ok and gui.Parent then break end
end
return gui
end
local function viewport()
local cam = workspace.CurrentCamera
return cam and cam.ViewportSize or Vector2.new(800, 600)
end
local activeToast
local TOAST_KINDS = {
loading = { color = THEME.LIGHT,     glyph = "" },
success = { color = THEME.ACCENT,      glyph = "✓" },
error   = { color = THEME.BAD,     glyph = "✕" },
info    = { color = THEME.ACCENT2, glyph = "i" },
}
local TOAST_TEXT_SIZE = 12
local function shimmerRamp(c)
return ColorSequence.new({
ColorSequenceKeypoint.new(0, c),
ColorSequenceKeypoint.new(0.5, c:Lerp(THEME.SURFACE2, 0.85)),
ColorSequenceKeypoint.new(1, c),
})
end
local function toastHeight(text, width)
local h = 28
pcall(function()
h = game:GetService("TextService"):GetTextSize(
text, TOAST_TEXT_SIZE, Enum.Font.GothamMedium, Vector2.new(width, 1000)
).Y
end)
return 28 + math.clamp(h, 14, 60) + 12
end
local function makeToast(kind, title, text, tag)
if activeToast then
activeToast.update(title, text, kind, tag)
return activeToast
end
local W = math.clamp(viewport().X * 0.85, 240, 330)
local TEXT_W = W - 64
local gui = newGui("UzexToast", 10002)
local HIDDEN = UDim2.new(0.5, 0, 0, -110)
local SHOWN = UDim2.new(0.5, 0, 0, 6)
local card = make("CanvasGroup", {
AnchorPoint = Vector2.new(0.5, 0), Position = HIDDEN, Size = UDim2.fromOffset(W, toastHeight(text, TEXT_W)),
GroupTransparency = 1, Parent = gui,
})
corner(card, 14)
local cardStroke = stroke(card, WHITE, 1.2, 0.45)
local iconWrap = make("Frame", {
Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = card,
})
local ring = make("Frame", {
AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = FULL,
BackgroundTransparency = 1, Parent = iconWrap,
})
corner(ring, 100)
local ringStroke = stroke(ring, WHITE, 2, 1)
local badge = make("Frame", {
AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5), Size = FULL,
BackgroundTransparency = 0.82, Parent = iconWrap,
})
corner(badge, 100)
local badgeStroke = stroke(badge, WHITE, 1.6, 0)
local badgeScale = make("UIScale", { Scale = 0, Parent = badge })
local spinGrad = make("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.75), NumberSequenceKeypoint.new(1, 1),
}),
Enabled = false, Parent = badgeStroke,
})
local spin = TweenService:Create(
spinGrad, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }
)
local glyph = make("TextLabel", {
Font = Enum.Font.GothamBlack, Text = "", TextSize = 15, TextColor3 = WHITE, Parent = badge,
})
local titleL = make("TextLabel", {
Position = UDim2.fromOffset(52, 10), Size = UDim2.new(1, -88, 0, 16),
Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = THEME.TEXT, TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = card,
})
local textL = make("TextLabel", {
Position = UDim2.fromOffset(52, 28), Size = UDim2.new(1, -64, 1, -38),
TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", Parent = card,
})
local tagL = make("TextLabel", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -36, 0, 10), Size = UDim2.fromOffset(44, 16),
Font = Enum.Font.GothamBold, TextSize = 10, Text = "", Visible = false, BackgroundTransparency = 0, Parent = card,
})
corner(tagL, 6)
local track = make("Frame", {
AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2),
BackgroundColor3 = THEME.SURFACE2, Parent = card,
})
local fill = make("Frame", {
Size = FULL, Parent = track,
})
local fillGrad = make("UIGradient", { Parent = fill })
local shimmer = slide(fillGrad, 1.2)
local tap = make("TextButton", {
Size = FULL, BackgroundTransparency = 1, Text = "", ZIndex = 5, Visible = false, Parent = card,
})
local closeBtn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(36, 34),
BackgroundTransparency = 1, TextSize = 20, TextColor3 = THEME.TEXT, Text = "×", ZIndex = 6, Parent = card,
})
local closed, fillTween = false, nil
local version = 0
local handle = {}
local function applyKind(k)
local nk = TOAST_KINDS[k] or TOAST_KINDS.info
local loading = k == "loading"
tween(cardStroke, 0.3, { Color = nk.color })
tween(badge, 0.3, { BackgroundColor3 = nk.color })
tween(badgeStroke, 0.3, { Color = nk.color })
glyph.TextColor3 = nk.color
glyph.Text = nk.glyph
fillGrad.Color = shimmerRamp(nk.color)
tap.Visible = not loading
spinGrad.Enabled = loading
if loading then
spin:Play()
tween(badgeScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
return
end
spin:Cancel()
badgeScale.Scale = 0.5
tween(badgeScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
ring.Size = FULL
ringStroke.Color = nk.color
ringStroke.Transparency = 0.15
tween(ring, 0.8, { Size = UDim2.fromScale(1.8, 1.8) })
tween(ringStroke, 0.8, { Transparency = 1 })
if k == "error" then
task.spawn(function()
for _, r in ipairs({ 18, -18, 10, -10, 0 }) do
tween(badge, 0.07, { Rotation = r }, Enum.EasingStyle.Linear)
task.wait(0.07)
end
end)
end
end
local function swapText(label, value)
if not value or label.Text == value then return end
label.Text = value
label.TextTransparency = 1
tween(label, 0.25, { TextTransparency = 0 })
end
function handle.update(newTitle, newText, newKind, newTag)
if closed then return end
version += 1
if fillTween then fillTween:Cancel(); fillTween = nil end
fill.Size = FULL
if newKind then applyKind(newKind) end
swapText(titleL, newTitle)
swapText(textL, newText)
if newTag then
local premium = newTag == "PREMIUM"
local w = premium and 62 or 40
tagL.Text = newTag
tagL.Size = UDim2.fromOffset(w, 16)
tagL.BackgroundColor3 = premium and THEME.ACCENT or THEME.SURFACE2
tagL.TextColor3 = premium and THEME.BG or THEME.TEXT
tagL.Visible = true
titleL.Size = UDim2.new(1, -96 - w, 0, 16)
end
tween(card, 0.3, { Size = UDim2.fromOffset(W, toastHeight(textL.Text, TEXT_W)) })
end
function handle.close()
if closed then return end
closed = true
if activeToast == handle then activeToast = nil end
tween(card, 0.35, { Position = HIDDEN }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
tween(card, 0.35, { GroupTransparency = 1 })
task.delay(0.4, function()
shimmer:Cancel()
spin:Cancel()
gui:Destroy()
end)
end
function handle.countdown(seconds)
if closed then return end
seconds = seconds or math.clamp(3 + #textL.Text * 0.05, 4, 9)
local mine = version
fill.Size = FULL
fillTween = tween(fill, seconds, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
task.delay(seconds, function()
if version == mine then handle.close() end
end)
end
tap.MouseButton1Click:Connect(handle.close)
closeBtn.MouseButton1Click:Connect(handle.close)
activeToast = handle
handle.update(title, text, kind, tag)
tween(card, 0.55, { Position = SHOWN }, Enum.EasingStyle.Back)
tween(card, 0.3, { GroupTransparency = 0 })
return handle
end
local function notifyError(text)
warn("[Uzex] " .. text)
makeToast("error", L("Something went wrong"), text).countdown()
end
local HWID_SOURCES = {
function() return type(gethwid) == "function" and gethwid() or nil end,
function() return game:GetService("RbxAnalyticsService"):GetClientId() end,
function() return "uid-" .. Players.LocalPlayer.UserId end,
}
local function getHwid()
for _, source in ipairs(HWID_SOURCES) do
local ok, id = pcall(source)
if ok and id ~= nil and tostring(id) ~= "" then return tostring(id) end
end
return nil
end
local hwid = getHwid()
if not hwid then
return notifyError(L("Couldn't get HWID from the executor."))
end
local function withTimeout(limit, fn)
local finished, ok, result = false, false, nil
task.spawn(function()
local o, r = pcall(fn)
ok, result, finished = o, r, true
end)
local deadline = os.clock() + limit
while not finished and os.clock() < deadline do task.wait(0.05) end
if not finished then return false, "timeout" end
return ok, result
end
local function viaRequest(u)
local req = request or http_request or (http and http.request)
if type(req) ~= "function" then return nil end
local r = req({ Url = u, Method = "GET", Headers = { ["User-Agent"] = "UzexLoader/1.0" } })
return type(r) == "table" and (r.Body or r.body) or nil
end
local function viaHttpGet(u)
return game:HttpGet(u)
end
local function fetch(u, methods, limit, parse)
local lastBody, lastErr
for _, method in ipairs(methods) do
local ok, body = withTimeout(limit, function() return method(u) end)
if ok and type(body) == "string" and body ~= "" then
local value, err = parse(body)
if value ~= nil then return value, body end
lastBody, lastErr = body, err
elseif not ok then
lastErr = lastErr or body
end
end
return nil, lastBody, lastErr
end
local REASONS = {
invalid_key   = L("Key doesn't exist. New key? Wait a minute, then try again."),
expired       = L("Key has expired. Press Get key for a new one."),
hwid_mismatch = L("Linked to another device. Reset HWID (website/Discord), then wait here."),
}
local function cleanKey(text)
text = tostring(text or "")
local found = text:match("UZEX%-%w%w%w%w+%-%w%w%w%w+%-%w%w%w%w+%-%w%w%w%w+")
if found then return found, true end
return (text:gsub("%s+", "")), false
end
local function verifyOnce(key)
local url = string.format(
"%s/verify?key=%s&hwid=%s", API_URL, HttpService:UrlEncode(key), HttpService:UrlEncode(hwid)
)
local res, body = fetch(url, { viaRequest, viaHttpGet }, 10, function(text)
local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
return ok and type(data) == "table" and data or nil
end)
if not res then
if body then warn("[Uzex] Key server returned: " .. body:sub(1, 80)) end
return nil, L("Couldn't connect to the key server."), true
end
if not res.ok then
return nil, REASONS[res.reason] or ("Key rejected: " .. tostring(res.reason)), false
end
return string.lower(tostring(res.tier or "free"))
end
local function verify(key)
local tier, msg, connErr = verifyOnce(key)
if not tier and connErr then
task.wait(1.5)
tier, msg, connErr = verifyOnce(key)
end
return tier, msg, connErr
end
local function launch(tier, key)
local toast = makeToast("loading", L("Valid key"), L("Loading script..."), string.upper(tier))
local loading = true
task.delay(8, function()
if loading then toast.update(nil, L("Slow network, still loading...")) end
end)
GENV.Key = key
local fn, src, loadErr = fetch(SCRIPT_URL, { viaHttpGet, viaRequest }, 45, function(text)
local ok, chunk, err = pcall(loadstring, text)
if ok and type(chunk) == "function" then return chunk end
return nil, ok and err or chunk
end)
loading = false
if not fn then
warn("[Uzex Hub] Load error: " .. tostring(loadErr))
if not src then
return notifyError(L("Couldn't load the script. Check your connection and run it again."))
end
warn("[Uzex Hub] First 60 characters: " .. src:sub(1, 60))
return notifyError(L("The script server returned bad data. Try again in a few minutes."))
end
toast.update(L("Ready"), L("Uzex Hub is starting..."), "success")
toast.countdown(2)
local okRun, err = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
if not okRun then
warn("[Uzex Hub] Script runtime error: " .. tostring(err))
notifyError(L("Script error:") .. " " .. (tostring(err):match("^[^\n]+") or "?"):sub(1, 120))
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
value = cleanKey(value)
if value ~= "" then
return value
end
end
return nil
end
local function forgetKey()
pcall(function()
if type(delfile) == "function" then delfile(SAVE_FILE) else writefile(SAVE_FILE, "") end
end)
end
local function showPrompt(prefill, reason)
local gui = newGui("UzexKeyPrompt", 10001)
local W = math.clamp(viewport().X * 0.92, 290, 390)
local H = 320
local FIT = math.clamp((viewport().Y - 16) / H, 0.6, 1)
local backdrop = make("Frame", {
Size = FULL, BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1, Parent = gui,
})
tween(backdrop, 0.5, { BackgroundTransparency = 0.45 })
local blur
pcall(function()
local oldBlur = Lighting:FindFirstChild("UzexBlur")
if oldBlur then oldBlur:Destroy() end
blur = make("BlurEffect", { Name = "UzexBlur", Size = 0, Parent = Lighting })
tween(blur, 0.6, { Size = 14 })
end)
local lift = make("Frame", {
Size = FULL, BackgroundTransparency = 1, Parent = gui,
})
local holder = make("Frame", {
AnchorPoint = CENTER, Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Parent = lift,
})
local card = make("CanvasGroup", {
AnchorPoint = CENTER, Position = UDim2.new(0.5, 0, 0.5, 26), Size = FULL,
GroupTransparency = 1, Active = true, Parent = holder,
})
corner(card, 20)
local cardScale = make("UIScale", { Scale = 0.84 * FIT, Parent = card })
local strokeGrad = make("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, THEME.ACCENT),
ColorSequenceKeypoint.new(0.35, THEME.ACCENT2),
ColorSequenceKeypoint.new(0.7, THEME.DARK),
ColorSequenceKeypoint.new(1, THEME.ACCENT),
}),
Parent = stroke(card, WHITE, 1.8, 0.1),
})
local strokeTween = loop(strokeGrad, 4.5, { Rotation = 360 })
local bg = make("Frame", {
Size = FULL, ZIndex = 0, Parent = card,
})
gradient(bg, Color3.fromRGB(24, 24, 24), Color3.fromRGB(8, 8, 8), 90)
local topBar = make("Frame", {
Size = UDim2.new(1, 0, 0, 3), ZIndex = 2, Parent = card,
})
local topGrad = make("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, THEME.ACCENT),
ColorSequenceKeypoint.new(0.5, THEME.DARK),
ColorSequenceKeypoint.new(1, THEME.ACCENT2),
}),
Parent = topBar,
})
local topTween = slide(topGrad, 2.2)
local sections = {}
local function section(y, h)
local s = make("Frame", {
Position = UDim2.fromOffset(16, y - 4 + 14), Size = UDim2.new(1, -32, 0, h + 8),
BackgroundTransparency = 1, Visible = false, Parent = card,
})
local inner = make("Frame", {
Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, Parent = s,
})
table.insert(sections, { obj = s, y = y })
return inner
end
local header = section(22, 44)
local logo = make("Frame", {
Size = UDim2.fromOffset(42, 42), Parent = header,
})
corner(logo, 12)
gradient(logo, THEME.ACCENT, THEME.ACCENT2, 45)
make("TextLabel", {
Font = Enum.Font.GothamBlack, Text = "U", TextSize = 22, TextColor3 = THEME.BG, Parent = logo,
})
make("TextLabel", {
Position = UDim2.fromOffset(54, 2), Size = UDim2.new(1, -90, 0, 22),
Font = Enum.Font.GothamBold, TextSize = 19, TextColor3 = THEME.TEXT,
TextXAlignment = Enum.TextXAlignment.Left, Text = "Uzex Hub", Parent = header,
})
make("TextLabel", {
Position = UDim2.fromOffset(54, 24), Size = UDim2.new(1, -90, 0, 16),
TextXAlignment = Enum.TextXAlignment.Left, Text = L("Key System"), Parent = header,
})
local close = make("TextButton", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(36, 36),
BackgroundColor3 = THEME.SURFACE2, TextSize = 24, TextColor3 = THEME.TEXT, Text = "×", Parent = header,
})
corner(close, 10)
close.MouseEnter:Connect(function()
tween(close, 0.15, { BackgroundColor3 = THEME.TEXT, TextColor3 = THEME.BG })
end)
close.MouseLeave:Connect(function()
tween(close, 0.2, { BackgroundColor3 = THEME.SURFACE2, TextColor3 = THEME.TEXT })
end)
local desc = section(78, 34)
make("TextLabel", {
TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
Text = L("1. Press Get key, open link in browser\n2. Copy your key and paste it below"), Parent = desc,
})
local inputWrap = section(122, 46)
local inputBox = make("Frame", {
Size = FULL, BackgroundColor3 = THEME.SURFACE, ClipsDescendants = true, Parent = inputWrap,
})
corner(inputBox, 12)
local inStroke = stroke(inputBox, THEME.STROKE, 1, 0)
local tag = make("TextLabel", {
Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, 42, 1, -16), BackgroundColor3 = THEME.SURFACE2,
Font = Enum.Font.GothamBold, TextSize = 11, Text = "KEY", BackgroundTransparency = 0, Parent = inputBox,
})
corner(tag, 8)
local input = make("TextBox", {
Position = UDim2.fromOffset(60, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1,
TextSize = 14, PlaceholderText = L("Paste your key here"),
PlaceholderColor3 = THEME.MUTED, TextXAlignment = Enum.TextXAlignment.Left,
ClipsDescendants = true, Text = prefill or "", Parent = inputBox,
})
local readClipboard = getclipboard or readclipboard or fromclipboard
local pasteBtn
if type(readClipboard) == "function" then
input.Size = UDim2.new(1, -126, 1, 0)
input.TextSize = 12
pasteBtn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0, 52, 1, -16),
BackgroundColor3 = THEME.SURFACE2, TextSize = 11,
TextColor3 = THEME.TEXT, Text = L("Paste"), AutoButtonColor = true, Parent = inputBox,
})
corner(pasteBtn, 8)
end
local focusBar = make("Frame", {
AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(0, 0, 0, 2),
Parent = inputBox,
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
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
local function avoidKeyboard()
if not input:IsFocused() then return end
local screenH = lift.AbsoluteSize.Y
local keyboardY = screenH * 0.45
pcall(function()
local y = UserInputService.OnScreenKeyboardPosition.Y
if UserInputService.OnScreenKeyboardVisible and y > 0 and y < screenH then keyboardY = y end
end)
local bottom = inputBox.AbsolutePosition.Y - lift.AbsolutePosition.Y + inputBox.AbsoluteSize.Y
tween(lift, 0.25, { Position = UDim2.fromOffset(0, math.min(0, keyboardY - 12 - bottom)) })
end
input.Focused:Connect(function() task.delay(0.3, avoidKeyboard) end)
input.FocusLost:Connect(function()
task.delay(0.45, function()
if not input:IsFocused() then tween(lift, 0.25, { Position = UDim2.fromOffset(0, 0) }) end
end)
end)
end
local statusWrap = section(174, 32)
local status = make("TextLabel", {
TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Text = "", Parent = statusWrap,
})
local rowWrap = section(216, 44)
local function makeButton(text, pos, size, primary)
local b = make("TextButton", {
Position = pos, Size = size, BackgroundColor3 = primary and WHITE or THEME.SURFACE2, TextSize = 13,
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
b.MouseEnter:Connect(function() tween(sc, 0.15, { Scale = 1.03 }) end)
b.MouseLeave:Connect(function() tween(sc, 0.2, { Scale = 1 }) end)
b.MouseButton1Down:Connect(function() tween(sc, 0.08, { Scale = 0.95 }) end)
b.MouseButton1Up:Connect(function() tween(sc, 0.15, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
return b, grad
end
local checkBtn, checkGrad = makeButton(L("Check key"), UDim2.fromOffset(0, 0), UDim2.new(0.58, -5, 1, 0), true)
local getBtn = makeButton(L("Get key"), UDim2.new(0.58, 5, 0, 0), UDim2.new(0.42, -5, 1, 0), false)
local footer = section(278, 16)
make("TextLabel", {
Font = Enum.Font.Gotham, TextSize = 11,
TextColor3 = Color3.fromRGB(110, 110, 110), Text = L("Valid keys are saved for next time"), Parent = footer,
})
local done, busy, spinning = false, false, false
local hideLink
local function setStatus(msg, color)
if hideLink then hideLink() end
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
tween(cardScale, 0.3, { Scale = 0.9 * FIT }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
tween(backdrop, 0.35, { BackgroundTransparency = 1 })
if blur then tween(blur, 0.35, { Size = 0 }) end
task.delay(0.4, function()
strokeTween:Cancel()
topTween:Cancel()
dragConn:Disconnect()
gui:Destroy()
if blur then blur:Destroy() end
end)
end
local function onValid(tier, key)
setStatus(L("✓ Valid") .. " (" .. string.upper(tier) .. ")", THEME.ACCENT)
saveKey(key)
checkBtn.Text = L("✓ Valid")
checkGrad.Color = ColorSequence.new(THEME.ACCENT, THEME.LIGHT)
tween(inStroke, 0.25, { Color = THEME.ACCENT, Thickness = 1.8 })
tween(tag, 0.25, { BackgroundColor3 = THEME.ACCENT, TextColor3 = THEME.BG })
task.wait(0.8)
closeGui()
launch(tier, key)
end
local waitingKey
local function waitForReset(key)
if waitingKey == key then return end
waitingKey = key
task.spawn(function()
local limit = os.clock() + 600
while not done and waitingKey == key and os.clock() < limit do
task.wait(5)
if done or waitingKey ~= key then return end
if cleanKey(input.Text) ~= key then break end
if not busy then
local tier = verifyOnce(key)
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
local typed = cleanKey(input.Text)
if typed == "" then
setStatus(L("Enter a key first."), THEME.BAD)
flashError()
return shake()
end
busy = true
setStatus(L("Checking key..."), THEME.MUTED)
spinning = true
task.spawn(function()
local i = 0
while spinning and not done do
i = i % 3 + 1
checkBtn.Text = L("Checking") .. string.rep(".", i)
task.wait(0.3)
end
end)
task.spawn(function()
local tier, message = verify(typed)
spinning = false
if done then return end
if tier then
onValid(tier, typed)
else
checkBtn.Text = L("Check key")
setStatus(message, THEME.BAD)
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
local lastText, lastAuto = input.Text, nil
input:GetPropertyChangedSignal("Text"):Connect(function()
local text = input.Text
local pasted = #text - #lastText >= 10
lastText = text
if not pasted or busy or done then return end
local key, valid = cleanKey(text)
if not valid or key == lastAuto then return end
lastAuto = key
task.defer(function()
if done then return end
lastText = key
input.Text = key
input:ReleaseFocus()
submit()
end)
end)
if pasteBtn then
pasteBtn.MouseButton1Click:Connect(function()
if busy or done then return end
local ok, text = pcall(readClipboard)
local key, valid = cleanKey(ok and text or "")
if not valid then
setStatus(L("No Uzex key in your clipboard. Copy the key first."), THEME.BAD)
return flashError()
end
lastText, lastAuto = key, key
input.Text = key
submit()
end)
end
local linkBox
local function showLink()
hideLink()
status.Visible = false
linkBox = make("TextBox", {
Size = FULL, BackgroundColor3 = THEME.SURFACE, TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd, Text = GET_KEY_URL, Parent = statusWrap,
})
corner(linkBox, 8)
linkBox.FocusLost:Connect(function() if linkBox then linkBox.Text = GET_KEY_URL end end)
end
hideLink = function()
if linkBox then linkBox:Destroy(); linkBox = nil end
status.Visible = true
end
getBtn.MouseButton1Click:Connect(function()
if busy or done then return end
local copied = false
local copy = setclipboard or toclipboard
if type(copy) == "function" then
copied = pcall(copy, GET_KEY_URL)
end
if not copied then
makeToast("info", "Uzex Hub", L("Hold the link to copy it, then open it in your browser.")).countdown(8)
return showLink()
end
setStatus(L("Link copied. Paste it in your browser to get a key."), THEME.ACCENT)
getBtn.Text = L("✓ Copied")
task.delay(1.5, function()
if getBtn.Parent then getBtn.Text = L("Get key") end
end)
end)
close.MouseButton1Click:Connect(closeGui)
local dragging, dragInput, dragStart, startPos
card.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging, dragInput, dragStart, startPos = true, i, i.Position, holder.Position
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then dragging = false end
end)
end
end)
dragConn = UserInputService.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i == dragInput) then
local d = i.Position - dragStart
holder.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + d.X,
startPos.Y.Scale, startPos.Y.Offset + d.Y
)
end
end)
tween(card, 0.6, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })
tween(cardScale, 0.65, { Scale = FIT }, Enum.EasingStyle.Back)
for idx, s in ipairs(sections) do
task.delay(0.2 + idx * 0.08, function()
if done then return end
s.obj.Visible = true
tween(s.obj, 0.55, { Position = UDim2.fromOffset(16, s.y - 4) })
end)
end
if reason then setStatus(reason, THEME.BAD) end
if prefill and reason == REASONS.hwid_mismatch then waitForReset(prefill) end
end
local presetKey = type(GENV.Key) == "string" and cleanKey(GENV.Key) or ""
if presetKey ~= "" then
local toast = makeToast("loading", "Uzex Hub", L("Checking key..."))
local tier, message = verify(presetKey)
if tier then
saveKey(presetKey)
return launch(tier, presetKey)
end
warn("[Uzex] " .. message)
toast.close()
return showPrompt(presetKey, message)
end
local stored = savedKey()
if stored then
local toast = makeToast("loading", "Uzex Hub", L("Checking your saved key..."))
local tier, message, connErr = verify(stored)
if tier then
return launch(tier, stored)
end
toast.close()
if message == REASONS.hwid_mismatch then
return showPrompt(stored, message)
end
if connErr then
return showPrompt(stored, L("No connection. Your key is still saved, press Check key to retry."))
end
if message == REASONS.expired or message == REASONS.invalid_key then
forgetKey()
return showPrompt(nil, L("Your saved key is no longer valid. Press Get key for a new one."))
end
return showPrompt(stored, message)
end
showPrompt()
