local ProtectionConfig = {
HubName = "UZEX Hub"
}
pcall(function()
local G = (type(getgenv) == "function" and getgenv()) or getfenv(0)
local function def(name, value)
if G[name] == nil and value ~= nil then
G[name] = value
end
end
def("request", http_request or (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request))
def("http_request", request)
def("setclipboard", toclipboard or (Clipboard and Clipboard.set) or set_clipboard)
def("queue_on_teleport", queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport))
if G.firesignal == nil and type(getconnections) == "function" then
G.firesignal = function(signal, ...)
for _, conn in ipairs(getconnections(signal)) do
if conn.Fire then
conn:Fire(...)
elseif conn.Function then
task.spawn(conn.Function, ...)
end
end
end
end
if G.fireproximityprompt == nil then
G.fireproximityprompt = function(prompt)
if prompt and prompt:IsA("ProximityPrompt") then
prompt:InputHoldBegin()
task.wait((prompt.HoldDuration or 0) + 0.05)
prompt:InputHoldEnd()
end
end
end
local name = (type(identifyexecutor) == "function" and select(1, identifyexecutor())) or "Unknown"
print(("[Uzex] Executor: %s | file=%s | getconnections=%s | request=%s"):format(
tostring(name),
tostring(type(writefile) == "function"),
tostring(type(getconnections) == "function"),
tostring(type(G.request) == "function")
))
end)
print(ProtectionConfig.HubName .. " Loaded Successfully!")
print("[Uzex] build 2026-12-13-r53 (fake rod / title, line 0 stud)")
local Library = (function()
local UzexUI = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Theme = {
Bg = Color3.fromRGB(12, 12, 12),
Sidebar = Color3.fromRGB(8, 8, 8),
Element = Color3.fromRGB(24, 24, 24),
ElementHover = Color3.fromRGB(36, 36, 36),
Accent = Color3.fromRGB(255, 255, 255),
OnAccent = Color3.fromRGB(10, 10, 10),
Text = Color3.fromRGB(240, 240, 240),
SubText = Color3.fromRGB(140, 140, 140),
Stroke = Color3.fromRGB(50, 50, 50),
}
local Library = UzexUI
Library.Language = "English"
Library._TextObjects = setmetatable({}, { __mode = "k" })
local EN_TRANSLATIONS = {
["Hop thời tiết"] = "Weather Hop", ["Tự động chuyển server tìm thời tiết"] = "Auto Hop Weather",
["Chọn thời tiết"] = "Select Weather", ["Độ trễ chuyển server"] = "Hop Delay", ["Job ID"] = "Job ID",
["Nhập Job ID..."] = "Enter Job ID...", ["Vào server theo Job ID"] = "Join Job ID",
["Sao chép Job ID hiện tại"] = "Copy Current Job ID",
["Sự kiện giới hạn"] = "Limited Event", ["Tự động đưa cá"] = "Auto Give Fish", ["Chọn cá boss"] = "Select Boss Fish", ["Tự dịch chuyển tới NPC"] = "Auto Teleport to NPC",
["UZEX Hub"] = "UZEX Hub", ["Trang chủ"] = "Home", ["Chính"] = "Main",
["Dịch chuyển"] = "Teleport", ["Cửa hàng"] = "Shop", ["Nâng cấp"] = "Upgrade",
["Khác"] = "Misc", ["Cài đặt"] = "Settings", ["Bán cá"] = "Sell Fish",
["Tự động bán cá"] = "Auto Sell Fish", ["Cách bán cá #1"] = "Sell Method #1",
["Nhiệm vụ vé tự động"] = "Auto Ticket Quest", ["Tự nhận vé nhiệm vụ"] = "Auto Claim Quest Tickets",
["Chế độ nhiệm vụ"] = "Quest Mode", ["Chung"] = "General", ["Di chuyển"] = "Movement",
["Tốc độ đi bộ"] = "Walk Speed", ["Tốc độ"] = "Speed", ["Tốc độ bay"] = "Fly Speed",
["Đi xuyên vật thể"] = "Noclip", ["Nhảy vô hạn"] = "Infinite Jump", ["Đảo"] = "Islands",
["Chọn đảo"] = "Select Island", ["Dịch chuyển đến đảo"] = "Teleport to Island",
["NPC"] = "NPCs", ["Chọn NPC"] = "Select NPC", ["Dịch chuyển đến NPC"] = "Teleport to NPC",
["Người chơi"] = "Players", ["Chọn người chơi"] = "Select Player", ["Dịch chuyển đến người chơi"] = "Teleport to Player",
["Mua mồi"] = "Buy Bait",
["Chọn mồi"] = "Select Bait", ["Số lượng mua"] = "Purchase Amount", ["Độ trễ mua (phút)"] = "Purchase Delay (minutes)",
["Tự động mua mồi"] = "Auto Buy Bait", ["Chế tạo mồi"] = "Craft Bait", ["Số lượng chế tạo"] = "Craft Amount",
["Tự động chế tạo mồi"] = "Auto Craft Bait", ["Chế tạo cần câu"] = "Craft Rod",
["Chọn cần câu"] = "Select Rod", ["Tự động chế tạo cần câu"] = "Auto Craft Rod",
["ESP người chơi"] = "Player ESP", ["ESP skill"] = "Skill ESP", ["Hiện kỹ năng"] = "Show Skills", ["Hiện vật phẩm"] = "Show Items", ["Khoảng cách tối đa"] = "Max Distance", ["Quét lại hình skill"] = "Rescan Skill Icons", ["Nâng cấp nhân vật"] = "Character Upgrade",
["Chọn 2 mục nâng cấp"] = "Select 2 Upgrade Stats", ["Phương thức nâng cấp"] = "Upgrade Method",
["Tự động tái sinh"] = "Auto Rebirth", ["Kiểm tra tài nguyên"] = "Check Resources",
["Hiển thị"] = "Visuals", ["Giả lập skin"] = "Fake Skin", ["Tên hoặc ID người chơi"] = "Username or User ID", ["Áp dụng skin"] = "Apply Skin", ["Khôi phục skin gốc"] = "Restore Original Skin", ["Giữ skin khi hồi sinh"] = "Keep Skin After Respawn", ["Chống AFK"] = "Anti-AFK", ["Chống quản trị viên"] = "Anti-Admin",
["Tăng sáng tối đa"] = "Full Bright", ["Tắt sương mù"] = "Disable Fog", ["Chế độ hiệu năng"] = "Performance Mode",
["Bật thông báo"] = "Enable Notifications", ["Thông báo"] = "Notification", ["Đã bật thông báo"] = "Notifications enabled",
["Câu cá"] = "Fishing", ["Khóa thanh bắt cá"] = "Lock Catch Bar", ["Tự động thả câu"] = "Auto Cast",
["Tự động câu cá Boss"] = "Auto Farm Boss", ["Tự động câu cá Secret Boss"] = "Auto Farm Secret Boss", ["Chuyển server"] = "Server Hop", ["Tự động kiểm tra trạng thái"] = "Auto Check Status", ["Tự động chuyển server tìm God Spirit"] = "Auto Hop to God Spirit Server", ["Tự động chuyển server tìm Maoshan"] = "Auto Hop to Maoshan Server", ["Tự động chuyển server tìm Taoist"] = "Auto Hop to Taoist Server", ["Chuyển server ngay (God Spirit)"] = "Hop Now (God Spirit)", ["Chuyển server ngay (Maoshan)"] = "Hop Now (Maoshan)", ["Chuyển server ngay (Taoist)"] = "Hop Now (Taoist)", ["Tìm cá"] = "Search Fish", ["Nhiệm vụ"] = "Quests", ["Giả lập"] = "Cosmetics", ["Kiểm tra thời tiết hiện tại"] = "Check Current Weather", ["Cá yêu thích"] = "Favourite Fish", ["Chọn cá"] = "Select Fish", ["Tự động yêu thích cá đã chọn"] = "Auto Favourite Selected Fish", ["Tự động bỏ qua cá"] = "Auto Skip Fish", ["Cá cần bỏ qua"] = "Fishes to Skip", ["Tự động bỏ qua cá đã chọn"] = "Auto Skip Selected Fish", ["Black Tortoise Bloodline - vùng an toàn"] = "Black Tortoise Bloodline - Safe Band",
["Cách thả câu"] = "Cast Method", ["Độ trễ thả câu"] = "Cast Delay", ["Tự trang bị mồi tốt nhất"] = "Auto Equip Best Bait",
["Tự trang bị cần câu"] = "Auto Equip Rod", ["Kỹ năng"] = "Skills", ["Tự động dùng kỹ năng"] = "Auto Use Skills",
["Chọn kỹ năng"] = "Select Skills", ["Boss"] = "Boss", ["Chọn chế độ Boss"] = "Select Boss Mode",
["Tự động Enzo"] = "Auto Enzo", ["ESP đảo có Sacred Beast"] = "Sacred Beast Island ESP", ["Thời gian về đích (hổ)"] = "Tiger Finish Time", ["Tự động Long DiaoHai"] = "Auto Long DiaoHai",
["Tự động chơi mini game"] = "Auto Play Minigame", ["Vị trí"] = "Position", ["Lưu vị trí"] = "Save Position",
["Đã lưu vị trí!"] = "Position saved!", ["Tự dịch chuyển đến vị trí"] = "Auto Teleport to Position",
["Xóa vị trí"] = "Delete Position", ["Đã xóa vị trí!"] = "Position deleted!",
["Mã quà tặng"] = "Gift Codes", ["Nhập tất cả mã"] = "Redeem All Codes", ["Menu tiện ích"] = "Utility Menu",
["Mở nâng cấp kỹ năng"] = "Open Skill Upgrade", ["Mở học kỹ năng"] = "Open Skill Learning",
["Mở giao diện trao đổi"] = "Open Trade UI", ["Mở đặc tính"] = "Open Traits", ["Phím tắt"] = "Hotkeys",
["Tắt phím tắt"] = "Disable Hotkeys", ["Phím bật bay"] = "Fly Toggle Key", ["Phím bật xuyên vật thể"] = "Noclip Toggle Key",
["Máy chủ"] = "Server", ["Vào lại máy chủ"] = "Rejoin Server", ["Đổi máy chủ ít người"] = "Join Low-Population Server",
["Tự vào lại"] = "Auto Rejoin", ["Tự vào lại khi mất kết nối"] = "Auto Rejoin on Disconnect",
["Thông báo Discord Webhook"] = "Discord Webhook Notifications", ["Thông báo qua Webhook"] = "Webhook Notifications",
["Đường dẫn Webhook"] = "Webhook URL", ["Gửi thử Webhook"] = "Test Webhook", ["Quyền riêng tư"] = "Privacy",
["Ẩn ID"] = "Hide ID", ["ID giả"] = "Fake ID",
["Số ID giả"] = "Fake ID Number", ["Ẩn tên"] = "Hide Name", ["Tên giả"] = "Fake Name",
["Nội dung tên giả"] = "Fake Name Text", ["Language / Ngôn ngữ"] = "Language / Ngôn ngữ",
["Tiếng Việt"] = "Tiếng Việt", ["English"] = "English", ["None"] = "None", ["Không có"] = "None",
["Bật"] = "Enabled", ["Tắt"] = "Disabled", ["Đang tải..."] = "Loading...",
["Đang tìm máy chủ ít người..."] = "Searching for a low-population server...",
["Đang tự động kết nối lại..."] = "Reconnecting automatically...",
["Đã lưu URL Webhook."] = "Webhook URL saved.", ["Đây không phải liên kết Discord Webhook."] = "This is not a Discord Webhook URL.",
}
local EXTRA_EN_TRANSLATIONS = {
["Giả lập cần / danh hiệu"] = "Fake Rod / Title", ["Cần giả"] = "Fake Rod", ["Aura cần giả luôn hiện"] = "Always Show Fake Rod Aura", ["Đỏ (R)"] = "Red (R)", ["Xanh lá (G)"] = "Green (G)", ["Xanh dương (B)"] = "Blue (B)", ["Chọn cần giả"] = "Select Fake Rod",
["Danh hiệu giả"] = "Fake Title", ["Chọn danh hiệu giả"] = "Select Fake Title", ["Ẩn guild"] = "Hide Guild", ["Làm mới danh sách cần"] = "Refresh Rod List", ["Làm mới danh sách danh hiệu"] = "Refresh Title List",
["Đã ẩn"] = "Hidden",
["Hãy đặt liên kết script trong autoExecPayload trước."] = "Set the script link in autoExecPayload first.",
["Nhập tên cá..."] = "Enter fish name...",
["Bỏ qua cá"] = "Skip Fish",
["Bộ lọc cá"] = "Fish Filter",
["Không đọc được sức chứa túi cá, phương thức này sẽ bán cá mỗi 60 giây."] = "Could not read fish bag capacity; this method will sell fish every 60 seconds.",
["Tự trang bị mồi"] = "Auto Equip Bait",
["Không tìm thấy mồi trong túi đồ"] = "No bait found in inventory",
["Dịch chuyển người chơi"] = "Teleport Player",
["Không tìm được server phù hợp, thử lại sau."] = "No suitable server found, try again later.",
["Thời tiết"] = "Weather",
["không có"] = "none",
["KHÔNG KHỚP"] = "NO MATCH",
["KHỚP"] = "MATCH",
["Hãy nhập Job ID hợp lệ."] = "Enter a valid Job ID.",
["Không vào được server này."] = "Could not join this server.",
["Nhiệm vụ hàng ngày"] = "Daily Quest",
["Tự nhận nhiệm vụ hàng ngày"] = "Auto Claim Daily Quest",
["Tự tương tác với NPC nhiệm vụ hàng ngày và nhận thưởng"] = "Automatically interact with the daily quest NPC and claim rewards",
["Không tìm thấy NPC Noro Derasu."] = "Noro Derasu NPC not found.",
["Không đưa được cá cho Noro Derasu, tạm dừng 60 giây."] = "Could not give the fish to Noro Derasu, pausing for 60 seconds.",
["Tự chạy script"] = "Auto Execute",
["Tài nguyên"] = "Resources",
["Chỉ được chọn tối đa 2 mục!"] = "You can only select 2 options!",
["Hãy chọn đúng 2 mục nâng cấp!"] = "Please select exactly 2 options!",
["Không tìm thấy The Shadow, dịch chuyển thất bại. Vẫn tiếp tục."] = "Could not find The Shadow, teleport failed. Continuing anyway.",
["Nâng cấp thành công!"] = "Upgraded successfully!",
["Đã dừng"] = "Stopped",
["Không tìm thấy chức năng tái sinh trong game này"] = "Rebirth feature not found in this game",
["Giao diện tiện ích"] = "Utility UI",
["Phím thu nhỏ giao diện"] = "UI Minimize Key",
["Đổi máy chủ"] = "Change Server",
["Không tìm thấy máy chủ ít người. Đang chuyển đến máy chủ ngẫu nhiên..."] = "No low-population server found. Moving to a random server...",
["Đang vào lại máy chủ hiện tại..."] = "Rejoining the current server...",
["Tạm dừng tự vào lại"] = "Auto Rejoin Paused",
["Đã vào lại quá nhiều lần trong 10 phút. Vui lòng vào lại thủ công."] = "Rejoined too many times in 10 minutes. Please rejoin manually.",
["Mất kết nối"] = "Disconnected",
["Báo cáo trạng thái (phút, 0 = tắt)"] = "Status Report (minutes, 0 = off)",
["Thông báo mỗi lần câu được cá"] = "Notify on Every Catch",
["Danh sách Server Hop"] = "List Server Hop",
["Loại sự kiện"] = "Event Type",
["Mục tiêu thời tiết"] = "Weather Target",
["Tự động hop server sự kiện đã xác nhận"] = "Auto Hop Confirmed Events",
["Làm mới danh sách server"] = "Refresh Server List",
["Chia sẻ sự kiện server của bạn"] = "Share Your Server Events",
["Đường dẫn Feed"] = "Feed URL",
["Dán đường dẫn Feed..."] = "Paste Feed URL...",
["Độ trong suốt giao diện"] = "UI Transparency",
["Tốc độ bấm nhanh Phật (lần/giây)"] = "Buddha Mash Speed (per sec)", ["Bấm sớm thanh ô xanh (ms)"] = "Green Bar Lead (ms)",
["Tinh chỉnh mini game Buddha"] = "Buddha Minigame Tuning", ["Cách bấm (Buddha)"] = "Click Method (Buddha)",
["Tự động"] = "Auto", ["Bấm chuột"] = "Mouse Click", ["Phím E"] = "E Key",
["Bấm khi vòng còn lớn hơn (%)"] = "Click When Ring Is Within (%)",
["Ghi log Buddha (F9)"] = "Log Buddha (F9)", ["Quét nút Buddha đang hiện"] = "Scan Buddha Circles",
}
for vi, en in pairs(EXTRA_EN_TRANSLATIONS) do
if EN_TRANSLATIONS[vi] == nil then EN_TRANSLATIONS[vi] = en end
end
local FRAGMENT_TRANSLATIONS = {
{ "Nâng cấp thất bại: ", "Upgrade failed: " },
{ "Gửi cá cho Noro Derasu chưa thành công (", "Giving the fish to Noro Derasu was not successful (" },
{ "Đã dừng tự động chuyển server - ", "Auto hop stopped - " },
{ "! Đã dừng tự động chuyển server.", "! Auto hop stopped." },
{ " hoặc chạm vào logo để mở lại.", " or tap the logo to show it again." },
{ " người chơi! Đang dịch chuyển...", " players! Teleporting..." },
{ "Tự động chuyển server tìm ", "Auto Hop Server to find " },
{ "Tiếp tục tìm thời tiết: ", "Continuing weather search: " },
{ "Không cầm được cá ở ô ", "Could not hold the fish in slot " },
{ "Phát hiện quản trị viên: ", "Admin detected: " },
{ "Đã tìm thấy máy chủ có ", "Found a server with " },
{ "Đã tìm thấy thời tiết ", "Found weather " },
{ " đã có trong server này!", " is already in this server!" },
{ ". Đang chuyển server...", ". Hopping server..." },
{ " - đang rời máy chủ", " - leaving the server" },
{ "Đang farm Secret Boss: ", "Farming Secret Boss: " },
{ "Nhập tên hoặc ID người chơi trước", "Enter a username or User ID first" },
{ "Không tìm thấy người chơi: ", "Player not found: " },
{ "Đang tải skin...", "Loading skin..." },
{ "Đã đổi skin: ", "Skin changed: " },
{ "Không áp dụng được skin", "Could not apply the skin" },
{ "Chưa có nhân vật", "No character yet" },
{ "Đã khôi phục skin gốc", "Original skin restored" },
{ "Chưa đổi skin nào", "No fake skin is active" },
{ "Đã đổi skin (một số bộ phận chưa khớp, xem console)", "Skin changed (some body parts did not match, see console)" },
{ "Chuyển server ngay (", "Hop Now (" },
{ ". Chuyển server sau ", ". Hopping server in " },
{ " không tìm thấy!", " not found!" },
{ "Đã tìm thấy: ", "Found: " },
{ "Đang vào server ", "Joining server " },
{ " đang ở đây!", " is here!" },
{ "Đọc được: ", "Read: " },
{ "Đang bỏ qua: ", "Skipping: " },
{ "Đã trang bị ", "Equipped " },
{ "Đã sao chép: ", "Copied: " },
{ "Đã bỏ qua: ", "Skipped: " },
{ "Người chơi ", "Player " },
{ ". Mục tiêu: ", ". Target: " },
{ "Không thấy ", "Not seeing " },
{ "Hiện tại: ", "Current: " },
{ "KHÔNG KHỚP", "NO MATCH" },
{ " (bí mật)", " (secret)" },
{ "Không có ", "No " },
{ "không có", "none" },
{ "Nhấn ", "Press " },
{ "KHỚP", "MATCH" },
}
for _, pair in ipairs(FRAGMENT_TRANSLATIONS) do
pair[3] = (pair[1]:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
pair[4] = (pair[2]:gsub("%%", "%%%%"))
end
local function translateText(value)
if type(value) ~= "string" then return value end
local REVERSE_TRANSLATIONS = Library._ReverseTranslations
if not REVERSE_TRANSLATIONS then
REVERSE_TRANSLATIONS = {}
for vi, en in pairs(EN_TRANSLATIONS) do
if REVERSE_TRANSLATIONS[en] == nil then
REVERSE_TRANSLATIONS[en] = vi
end
end
Library._ReverseTranslations = REVERSE_TRANSLATIONS
end
local map = (Library.Language == "English") and EN_TRANSLATIONS or REVERSE_TRANSLATIONS
local exact = map[value]
if exact then return exact end
local upper = string.upper(value)
for source, target in pairs(map) do
if string.upper(source) == upper then
return string.upper(target)
end
end
if Library.Language == "English" then
local out = value
for _, pair in ipairs(FRAGMENT_TRANSLATIONS) do
if string.find(out, pair[1], 1, true) then
out = string.gsub(out, pair[3], pair[4])
end
end
return out
end
return value
end
function Library:SetLanguage(language)
self.Language = (language == "English") and "English" or "Tiếng Việt"
for obj, record in pairs(self._TextObjects) do
if obj and obj.Parent then
record.updating = true
obj.Text = translateText(record.source)
task.defer(function()
record.updating = false
end)
else
self._TextObjects[obj] = nil
end
end
end
EN_TRANSLATIONS["Chạy"] = "Run"
EN_TRANSLATIONS["Chọn..."] = EN_TRANSLATIONS["Chọn..."] or "Select..."
local function RegText(o)
local t = o.Text
if t == "" then return end
local rec = { source = t, updating = false }
UzexUI._TextObjects[o] = rec
o:GetPropertyChangedSignal("Text"):Connect(function()
if not rec.updating then rec.source = o.Text end
end)
local tr = translateText(t)
if tr ~= t then
rec.updating = true
o.Text = tr
task.defer(function() rec.updating = false end)
end
end
local TI = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function New(class, props, children)
local o = Instance.new(class)
local parent
for k, v in pairs(props or {}) do
if k == "Parent" then parent = v else o[k] = v end
end
for _, c in ipairs(children or {}) do c.Parent = o end
if parent then o.Parent = parent end
if class == "TextLabel" or class == "TextButton" then
RegText(o)
elseif class == "TextBox" and o.PlaceholderText ~= "" then
o.PlaceholderText = translateText(o.PlaceholderText)
end
return o
end
local function Corner(o, r)
return New("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = o })
end
local function Stroke(o, color, t)
return New("UIStroke", {
Color = color or Theme.Stroke, Thickness = t or 1,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o,
})
end
local HasBg = false
local GlassList = setmetatable({}, { __mode = "k" })
local GlassOpacity = 0.7
local function Glass(o, k)
GlassList[o] = k
o.BackgroundTransparency = math.clamp(1 - GlassOpacity * k, 0, 1)
end
local function Card(o, r)
Corner(o, r or 11)
Glass(o, 0.85)
local st = Stroke(o, Color3.fromRGB(255, 255, 255), 1)
st.Transparency = 0.93
return st
end
local function Tween(o, props, info)
TweenService:Create(o, info or TI, props):Play()
end
local function Label(props)
props.BackgroundTransparency = 1
props.Font = props.Font or Enum.Font.GothamMedium
props.TextSize = props.TextSize or 13
props.TextColor3 = props.TextColor3 or Theme.Text
props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
return New("TextLabel", props)
end
local function IsPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1
or i.UserInputType == Enum.UserInputType.Touch
end
local function IsMove(i)
return i.UserInputType == Enum.UserInputType.MouseMovement
or i.UserInputType == Enum.UserInputType.Touch
end
local GlobalConns = {}
local function UIS(signal, fn)
local c = signal:Connect(fn)
table.insert(GlobalConns, c)
return c
end
local function MakeDraggable(handle, target, threshold)
local dragging, startInput, startPos
local state = { moved = false }
handle.InputBegan:Connect(function(i)
if IsPress(i) then
dragging, startInput, startPos = true, i.Position, target.Position
state.moved = false
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then dragging = false end
end)
end
end)
UIS(UserInputService.InputChanged, function(i)
if dragging and IsMove(i) then
local d = i.Position - startInput
if d.Magnitude > (threshold or 4) then state.moved = true end
if threshold and not state.moved then return end
target.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + d.X,
startPos.Y.Scale, startPos.Y.Offset + d.Y
)
end
end)
return state
end
local function GetGuiParent()
local ok, ui = pcall(function() return gethui and gethui() end)
if ok and ui then return ui end
ok, ui = pcall(function() return game:GetService("CoreGui") end)
if ok and ui then return ui end
return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local LOGO_FILE = "uzex_logo_v8.png"
local LOGO_B64 = [[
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
]]
local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function B64Decode(data)
data = data:gsub("[^%w%+/=]", "")
local lookup = {}
for i = 1, #B64CHARS do lookup[B64CHARS:sub(i, i)] = i - 1 end
local out, n = {}, 0
for i = 1, #data, 4 do
local a, b = data:sub(i, i), data:sub(i + 1, i + 1)
local c, d = data:sub(i + 2, i + 2), data:sub(i + 3, i + 3)
local v = (lookup[a] or 0) * 262144 + (lookup[b] or 0) * 4096
+ (lookup[c] or 0) * 64 + (lookup[d] or 0)
local b1, b2, b3 = math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256
n = n + 1
if c == "=" then
out[n] = string.char(b1)
elseif d == "=" then
out[n] = string.char(b1, b2)
else
out[n] = string.char(b1, b2, b3)
end
end
return table.concat(out)
end
local function LoadLogo(custom)
if custom and custom ~= "" then return custom end
local ok, asset = pcall(function()
if isfile and delfile then
for _, old in ipairs({ "uzex_logo.png", "uzex_logo_v2.png", "uzex_logo_v3.png", "uzex_logo_v4.png", "uzex_logo_v5.png", "uzex_logo_v6.png", "uzex_logo_btn_v7.png", "uzex_toggle_style.txt" }) do
if isfile(old) then pcall(delfile, old) end
end
end
local file, b64 = LOGO_FILE, LOGO_B64
if not (isfile and isfile(file)) then
writefile(file, B64Decode(b64))
end
return getcustomasset(file)
end)
if ok and asset and asset ~= "" then return asset end
return nil
end
local function LoadBackground(src)
if type(src) == "string" and src ~= "" then
if src:find("^rbxasset") then return src end
local ok, asset = pcall(function() return getcustomasset(src) end)
return ok and asset or nil
end
return nil
end
function UzexUI:CreateWindow(opts)
opts = opts or {}
GlassOpacity = math.clamp(1 - (tonumber(opts.Transparency) or 0.3), 0.05, 1)
local guiName = opts.Name or "UzexUI"
local parent = GetGuiParent()
if UzexUI._current then UzexUI._current:Destroy() end
local old = parent:FindFirstChild(guiName)
if old then old:Destroy() end
local Gui = New("ScreenGui", {
Name = guiName, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
IgnoreGuiInset = true, Parent = parent,
})
local Main = New("Frame", {
Name = "Main", Size = UDim2.fromOffset(600, 390),
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
ClipsDescendants = true, Parent = Gui,
})
Corner(Main, 14)
Glass(Main, 1)
New("UIGradient", {
Rotation = 90,
Color = ColorSequence.new(Color3.fromRGB(22, 22, 22), Color3.fromRGB(9, 9, 9)),
Parent = Main,
})
local mainStroke = Stroke(Main, Color3.new(1, 1, 1), 1)
New("UIGradient", {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0.9),
}),
Parent = mainStroke,
})
-- Kích thước menu tự khớp màn hình (điện thoại ngang / máy tính)
local function CalcSize()
local cam = workspace.CurrentCamera
local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
local w = math.clamp(math.floor(v.X * 0.66), 460, 640)
local h = math.clamp(math.floor(v.Y * 0.84), 280, 430)
return w, h, v
end
local function FitScale()
local w, h, v = CalcSize()
return math.clamp(math.min(v.X * 0.96 / w, v.Y * 0.92 / h), 0.5, 1)
end
do
local w, h = CalcSize()
Main.Size = UDim2.fromOffset(w, h)
end
local Window
local introScale = New("UIScale", { Scale = 0.92 * FitScale(), Parent = Main })
local fade = New("Frame", {
Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 100, Visible = false, Parent = Main,
})
Corner(fade, 14)
do
local cam = workspace.CurrentCamera
if cam then
cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
local w, h = CalcSize()
Main.Size = UDim2.fromOffset(w, h)
if Window and Window.ApplyLayout then Window.ApplyLayout() end
if Main.Visible and not fade.Visible then introScale.Scale = FitScale() end
end)
end
end
Tween(introScale, { Scale = FitScale() }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
HasBg = false
local bgAsset = LoadBackground(opts.Background)
if bgAsset then
HasBg = true
local bg = New("ImageLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = bgAsset,
ScaleType = Enum.ScaleType.Crop, Parent = Main,
})
Corner(bg, 14)
local shade = New("Frame", {
Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0, BorderSizePixel = 0, Parent = Main,
})
Corner(shade, 14)
New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.35, 0.6), Parent = shade })
end
local Top = New("Frame", {
Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1,
BorderSizePixel = 0, Parent = Main,
})
New("Frame", {
Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Top,
})
local logoAsset = LoadLogo(opts.Logo)
New("Frame", {
Size = UDim2.fromOffset(4, 16), Position = UDim2.fromOffset(14, 12),
BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = Top,
}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
Label({
Text = opts.Title or "UZEX Hub", Font = Enum.Font.GothamBold, TextSize = 15,
Position = UDim2.fromOffset(26, 0), Size = UDim2.new(0.5, 0, 1, 0), Parent = Top,
})
Label({
Text = opts.Subtitle or "", TextSize = 12, TextColor3 = Theme.SubText,
TextXAlignment = Enum.TextXAlignment.Right,
Position = UDim2.new(0.4, 0, 0, 0), Size = UDim2.new(0.6, -84, 1, 0), Parent = Top,
})
local function TopButton(text, xOff, color)
local b = New("TextButton", {
Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text,
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0),
Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Theme.Element,
AutoButtonColor = false, Parent = Top,
})
Corner(b, 7)
b.MouseEnter:Connect(function() Tween(b, { BackgroundColor3 = color }) end)
b.MouseLeave:Connect(function() Tween(b, { BackgroundColor3 = Theme.Element }) end)
return b
end
local CloseBtn = TopButton("×", -10, Color3.fromRGB(220, 70, 80))
local MinBtn = TopButton("–", -42, Theme.ElementHover)
MakeDraggable(Top, Main)
local Side = New("ScrollingFrame", {
Position = UDim2.fromOffset(0, 46), Size = UDim2.new(0, 150, 1, -58),
BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, ScrollBarImageTransparency = 0.5,
ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Always,
VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
Parent = Main,
})
New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Side })
New("UIPadding", {
PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8),
PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 14), Parent = Side,
})
-- tự cuộn tới tab đang chọn để không bị che ở mép dưới
local function ScrollSideTo(btn)
local top = btn.AbsolutePosition.Y - Side.AbsolutePosition.Y + Side.CanvasPosition.Y
local bottom = top + btn.AbsoluteSize.Y
local viewH = Side.AbsoluteSize.Y
local y = Side.CanvasPosition.Y
if top - 8 < y then y = top - 8 elseif bottom + 14 > y + viewH then y = bottom + 14 - viewH end
Tween(Side, { CanvasPosition = Vector2.new(0, math.max(0, y)) })
end
local Content = New("Frame", {
Position = UDim2.fromOffset(150, 46), Size = UDim2.new(1, -150, 1, -46),
BackgroundTransparency = 1, Parent = Main,
})
local SideLine = New("Frame", {
Position = UDim2.fromOffset(150, 46), Size = UDim2.new(0, 1, 1, -46),
BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Main,
})
local function ApplyLayout()
local sw = Main.Size.X.Offset < 540 and 128 or 150
Side.Size = UDim2.new(0, sw, 1, -58)
Content.Position = UDim2.fromOffset(sw, 46)
Content.Size = UDim2.new(1, -sw, 1, -46)
SideLine.Position = UDim2.fromOffset(sw, 46)
end
ApplyLayout()
local NotifyHolder = New("Frame", {
AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
Size = UDim2.fromOffset(250, 300), BackgroundTransparency = 1, Parent = Gui,
})
New("UIListLayout", {
Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
HorizontalAlignment = Enum.HorizontalAlignment.Right,
SortOrder = Enum.SortOrder.LayoutOrder, Parent = NotifyHolder,
})
Window = { Gui = Gui, Main = Main, Tabs = {}, Active = nil, ToggleList = {} }
UzexUI._current = Window
Window.ApplyLayout = ApplyLayout
function Window:Destroy()
if Window.Destroyed then return end
Window.Destroyed = true
for _, t in ipairs(Window.ToggleList) do
if t.get() and t.cb then task.spawn(t.cb, false) end
end
for _, c in ipairs(GlobalConns) do pcall(function() c:Disconnect() end) end
table.clear(GlobalConns)
if UzexUI._current == Window then UzexUI._current = nil end
Gui:Destroy()
if opts.OnClose then task.spawn(opts.OnClose) end
end
function Window:Notify(o)
if UzexUI.NotificationsEnabled == false then return end
o = type(o) == "table" and o or { Title = tostring(o) }
local kind = string.lower(tostring(o.Type or ""))
local accent = (kind == "error" and Color3.fromRGB(232, 92, 92))
or (kind == "warning" and Color3.fromRGB(236, 190, 80))
or (kind == "success" and Color3.fromRGB(110, 200, 120))
or Theme.Accent
local cText = translateText(tostring(o.Content or ""))
local okH, sz = pcall(function()
return game:GetService("TextService"):GetTextSize(cText, 12, Enum.Font.GothamMedium, Vector2.new(246, 1000))
end)
local cH = math.max(16, okH and sz.Y or 16)
local card = New("Frame", {
Size = UDim2.fromOffset(270, math.max(52, 32 + cH + 6)), BackgroundColor3 = Theme.Bg,
BackgroundTransparency = 1, Parent = NotifyHolder,
})
Corner(card, 9)
local st = Stroke(card, accent)
st.Transparency = 1
local bar = New("Frame", {
Size = UDim2.new(0, 3, 1, -16), Position = UDim2.fromOffset(0, 8),
BackgroundColor3 = accent, BackgroundTransparency = 1,
BorderSizePixel = 0, Parent = card,
})
local t1 = Label({
Text = o.Title or "Thông báo", Font = Enum.Font.GothamBold, TextSize = 13,
Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 0, 16),
TextTransparency = 1, Parent = card,
})
local t2 = Label({
Text = o.Content or "", TextSize = 12, TextColor3 = Theme.SubText,
Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -24, 0, cH),
TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 1, Parent = card,
})
Tween(card, { BackgroundTransparency = 0.05 })
Tween(bar, { BackgroundTransparency = 0 })
Tween(st, { Transparency = 0 })
Tween(t1, { TextTransparency = 0 })
Tween(t2, { TextTransparency = 0 })
task.delay(o.Duration or 3, function()
if not card.Parent then return end
Tween(card, { BackgroundTransparency = 1 })
Tween(bar, { BackgroundTransparency = 1 })
Tween(st, { Transparency = 1 })
Tween(t1, { TextTransparency = 1 })
Tween(t2, { TextTransparency = 1 })
task.wait(0.2)
card:Destroy()
end)
end
local visible = true
local toggleId = 0
local EASE_OUT = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local EASE_IN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
function Window:Toggle(v)
if v == nil then v = not visible end
if v == visible then return end
visible = v
if Window.OnVisible then Window.OnVisible(v) end
toggleId = toggleId + 1
local id = toggleId
if v then
Main.Visible = true
introScale.Scale = 0.8 * FitScale()
fade.BackgroundTransparency = 0.4
fade.Visible = true
Tween(introScale, { Scale = FitScale() }, EASE_OUT)
Tween(fade, { BackgroundTransparency = 1 }, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
task.delay(0.22, function()
if toggleId == id and not Window.Destroyed then fade.Visible = false end
end)
else
if Window.OpenDD then Window.OpenDD(true) end
fade.BackgroundTransparency = 1
fade.Visible = true
Tween(introScale, { Scale = 0.8 * FitScale() }, EASE_IN)
Tween(fade, { BackgroundTransparency = 0.35 }, EASE_IN)
task.delay(0.14, function()
if toggleId ~= id or Window.Destroyed then return end
Main.Visible = false
fade.Visible = false
fade.BackgroundTransparency = 1
if Window.Fab then
Window.Fab.Visible = true
if Window.FabPop then Window.FabPop() end
end
end)
end
end
MinBtn.MouseButton1Click:Connect(function() Window:Toggle(false) end)
CloseBtn.MouseButton1Click:Connect(function()
if Window.Destroyed then return end
fade.BackgroundTransparency = 1
fade.Visible = true
Tween(introScale, { Scale = 0.8 * FitScale() }, EASE_IN)
Tween(fade, { BackgroundTransparency = 0.35 }, EASE_IN)
task.delay(0.14, function() Window:Destroy() end)
end)
Window.ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
UIS(UserInputService.InputBegan, function(i, gpe)
if not gpe and i.KeyCode == Window.ToggleKey then Window:Toggle() end
end)
function Window:SetTransparency(v)
GlassOpacity = math.clamp(1 - (tonumber(v) or 0.3), 0.05, 1)
for obj, k in pairs(GlassList) do
if obj.Parent then obj.BackgroundTransparency = math.clamp(1 - GlassOpacity * k, 0, 1) end
end
end
function Window:SetKeybind(k)
if typeof(k) == "EnumItem" then Window.ToggleKey = k end
end
function Window:SelectTab(tab)
if not tab or Window.Active == tab then return end
if Window.Active then Window.Active.SetActive(false) end
Window.Active = tab
tab.SetActive(true)
end
do
local fab = New("TextButton", {
Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0),
Size = UDim2.fromOffset(330, 40), Position = UDim2.new(0.5, 0, 0, 12),
BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = true, Parent = Gui,
})
New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fab })
Glass(fab, 1.15)
New("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 56, 62)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(38, 38, 44)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 56, 62)),
}),
Parent = fab,
})
local edge = Stroke(fab, Color3.new(1, 1, 1), 1.5)
New("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 0.7), NumberSequenceKeypoint.new(1, 0.25),
}),
Parent = edge,
})
if logoAsset then
local img = New("ImageLabel", {
Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
BackgroundTransparency = 1, Image = logoAsset, Parent = fab,
})
Corner(img, 7)
else
Label({
Text = "U", Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Parent = fab,
})
end
Label({
Text = "<b>UZEX</b>  Hub", RichText = true, TextSize = 15, TextColor3 = Color3.new(1, 1, 1),
Position = UDim2.fromOffset(46, 0), Size = UDim2.new(0, 110, 1, 0), Parent = fab,
})
local stat = Instance.new("TextLabel")
stat.BackgroundTransparency = 1
stat.Font = Enum.Font.Code
stat.TextSize = 14
stat.TextColor3 = Color3.fromRGB(235, 235, 235)
stat.TextXAlignment = Enum.TextXAlignment.Right
stat.AnchorPoint = Vector2.new(1, 0.5)
stat.Position = UDim2.new(1, -40, 0.5, 0)
stat.Size = UDim2.fromOffset(130, 20)
stat.Text = "-- fps · --ms"
stat.Parent = fab
local chev = New("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -22, 0.5, 0),
Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Rotation = 180, Parent = fab,
})
for _, sd in ipairs({ { 4.2, 45 }, { 9.8, -45 } }) do
local bar = New("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(sd[1], 6.3),
Size = UDim2.fromOffset(8, 2.5), Rotation = sd[2],
BackgroundColor3 = Color3.fromRGB(210, 210, 215), BorderSizePixel = 0, Parent = chev,
})
Corner(bar, 1)
end
function Window.OnVisible(v)
Tween(chev, { Rotation = v and 180 or 0 }, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end
do
local RunService = game:GetService("RunService")
local frames, last = 0, os.clock()
UIS(RunService.RenderStepped, function()
frames = frames + 1
local now = os.clock()
if now - last < 0.5 then return end
local fps = math.floor(frames / (now - last) + 0.5)
frames, last = 0, now
local ping = 0
pcall(function() ping = math.floor(Players.LocalPlayer:GetNetworkPing() * 1000 + 0.5) end)
stat.Text = fps .. " fps · " .. ping .. "ms"
end)
end
local pill = fab
local function AttachToggle(btn, hoverScale, pressScale, popFrom)
local drag = MakeDraggable(btn, btn, 8)
local sc = New("UIScale", { Scale = 1, Parent = btn })
local function pop()
sc.Scale = popFrom
Tween(sc, { Scale = 1 }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end
btn.MouseEnter:Connect(function() Tween(sc, { Scale = hoverScale }) end)
btn.MouseLeave:Connect(function() Tween(sc, { Scale = 1 }) end)
local press = nil
local lastToggle, lastDragAt = 0, 0
btn.InputBegan:Connect(function(i)
if not IsPress(i) then return end
if press and os.clock() - press.at < 2 then return end
local cur = { input = i, pos = i.Position, at = os.clock(), dragged = false }
press = cur
Tween(sc, { Scale = pressScale }, TweenInfo.new(0.08))
i.Changed:Connect(function()
local st = i.UserInputState
if st ~= Enum.UserInputState.End and st ~= Enum.UserInputState.Cancel then return end
if press ~= cur then return end
press = nil
Tween(sc, { Scale = 1 }, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
local now = os.clock()
if st == Enum.UserInputState.Cancel then return end
if cur.dragged or drag.moved or (i.Position - cur.pos).Magnitude >= 10 then
lastDragAt = now
return
end
if now - cur.at >= 0.3 then return end
if now - lastDragAt < 0.4 or now - lastToggle < 0.4 then return end
lastToggle = now
Window:Toggle()
end)
end)
UIS(UserInputService.InputChanged, function(i)
if press and IsMove(i) and (i.Position - press.pos).Magnitude > 8 then
press.dragged = true
lastDragAt = os.clock()
end
end)
return pop
end
local pillPop = AttachToggle(pill, 1.03, 0.96, 0.9)
Window.Fab = pill
Window.FabPop = pillPop
end
function Window:AddTab(name)
local Tab = {}
Window._tabN = (Window._tabN or 0) + 1
local btn = New("TextButton", {
Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.Element,
Text = "", AutoButtonColor = false, LayoutOrder = Window._tabN, Parent = Side,
})
Corner(btn, 10)
Glass(btn, 0.85)
local txt = Label({
Text = name, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -18, 1, 0), Parent = btn,
})
local ind = New("Frame", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0),
Size = UDim2.fromOffset(3, 0), BackgroundColor3 = Theme.OnAccent,
BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = btn,
})
Corner(ind, 2)
btn.MouseEnter:Connect(function()
if Window.Active ~= Tab then Tween(txt, { TextColor3 = Theme.Text }) end
end)
btn.MouseLeave:Connect(function()
if Window.Active ~= Tab then Tween(txt, { TextColor3 = Theme.SubText }) end
end)
local Page = New("ScrollingFrame", {
Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false,
BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, ScrollBarImageTransparency = 0.6,
CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Content,
})
New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Page })
New("UIPadding", {
PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10),
PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10), Parent = Page,
})
Tab.Page = Page
Label({
Text = name, Font = Enum.Font.GothamBold, TextSize = 18, LayoutOrder = -10,
Size = UDim2.new(1, 0, 0, 28), Parent = Page,
})
local function setActive(on)
if on then
GlassList[btn] = nil
btn.BackgroundTransparency = 0
else
Glass(btn, 0.85)
end
Page.Visible = on
if on then
-- trang mới trượt nhẹ lên khi chuyển tab
Page.Position = UDim2.fromOffset(0, 10)
Tween(Page, { Position = UDim2.fromOffset(0, 0) }, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
end
Tween(ind, { Size = UDim2.fromOffset(3, on and 16 or 0) })
if not on and Window.OpenDD then Window.OpenDD(true) end
Tween(btn, { BackgroundColor3 = on and Theme.Accent or Theme.Element })
Tween(txt, { TextColor3 = on and Theme.OnAccent or Theme.SubText })
txt.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
end
Tab.SetActive = setActive
btn.MouseButton1Click:Connect(function()
if Window.Active == Tab then return end
if Window.Active then Window.Active.SetActive(false) end
Window.Active = Tab
setActive(true)
ScrollSideTo(btn)
end)
btn.MouseEnter:Connect(function()
if Window.Active ~= Tab then Tween(btn, { BackgroundColor3 = Theme.ElementHover }) end
end)
btn.MouseLeave:Connect(function()
if Window.Active ~= Tab then Tween(btn, { BackgroundColor3 = Theme.Element }) end
end)
if not Window.Active then
Window.Active = Tab
setActive(true)
end
local function Row(h)
local r = New("Frame", {
Size = UDim2.new(1, 0, 0, h or 36), BackgroundColor3 = Theme.Element,
BorderSizePixel = 0, Parent = Page,
})
Card(r)
return r
end
function Tab:AddSection(title)
local f = New("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Parent = Page })
local dot = New("Frame", {
Size = UDim2.fromOffset(5, 5), Position = UDim2.new(0, 2, 0.5, -2),
BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = f,
})
Corner(dot, 3)
local lbl = Label({
Text = string.upper(title), Font = Enum.Font.GothamBold, TextSize = 11,
TextColor3 = Theme.SubText, Position = UDim2.fromOffset(14, 0),
Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = f,
})
local line = New("Frame", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Stroke,
BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = f,
})
local function place()
local x = 14 + lbl.AbsoluteSize.X + 8
line.Position = UDim2.new(0, x, 0.5, 0)
line.Size = UDim2.new(1, -x, 0, 1)
end
lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
task.defer(place)
f.Size = UDim2.new(1, 0, 0, 24)
end
function Tab:AddLabel(text)
local r = Row(30)
local l = Label({
Text = text, TextColor3 = Theme.SubText, TextSize = 12,
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), Parent = r,
})
return { Set = function(_, t) l.Text = t end }
end
function Tab:AddButton(o)
local b = New("TextButton", {
Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Element,
Text = "", AutoButtonColor = false, Parent = Page,
})
Card(b)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -86, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b,
})
local pill = New("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = b,
})
Corner(pill, 6)
New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = pill })
Label({
Text = "Chạy", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.OnAccent,
Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X,
TextXAlignment = Enum.TextXAlignment.Center, Parent = pill,
})
b.MouseEnter:Connect(function() Tween(b, { BackgroundColor3 = Theme.ElementHover }) end)
b.MouseLeave:Connect(function() Tween(b, { BackgroundColor3 = Theme.Element }) end)
b.MouseButton1Click:Connect(function()
Tween(pill, { BackgroundColor3 = Color3.fromRGB(190, 190, 190) })
task.delay(0.12, function() Tween(pill, { BackgroundColor3 = Theme.Accent }) end)
if o.Callback then task.spawn(o.Callback) end
end)
end
function Tab:AddToggle(o)
local state = o.Default == true
local r = New("TextButton", {
Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Element,
Text = "", AutoButtonColor = false, Parent = Page,
})
Card(r)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -70, 1, 0), Parent = r,
})
local pill = New("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
Size = UDim2.fromOffset(36, 18), BackgroundColor3 = Theme.Stroke,
BorderSizePixel = 0, Parent = r,
})
Corner(pill, 9)
local knob = New("Frame", {
Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 2, 0.5, -7),
BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = pill,
})
Corner(knob, 7)
local function render(animate)
local pos = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
local col = state and Theme.Accent or Theme.Stroke
local kcol = state and Theme.OnAccent or Theme.Text
if animate then
Tween(knob, { Position = pos, BackgroundColor3 = kcol })
Tween(pill, { BackgroundColor3 = col })
else
knob.Position, knob.BackgroundColor3, pill.BackgroundColor3 = pos, kcol, col
end
end
render(false)
local obj = {}
table.insert(Window.ToggleList, { get = function() return state end, cb = o.Callback })
function obj:Set(v, fire)
state = v and true or false
render(true)
if fire ~= false and o.Callback then task.spawn(o.Callback, state) end
end
function obj:Get() return state end
r.MouseButton1Click:Connect(function() obj:Set(not state) end)
r.MouseEnter:Connect(function() Tween(r, { BackgroundColor3 = Theme.ElementHover }) end)
r.MouseLeave:Connect(function() Tween(r, { BackgroundColor3 = Theme.Element }) end)
if state and o.Callback then task.spawn(o.Callback, state) end
return obj
end
function Tab:AddSlider(o)
local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
local value = math.clamp(o.Default or min, min, max)
local suffix = tostring(o.Suffix or "")
local function fmt(v)
local t = tostring(math.floor(v * 1000 + 0.5) / 1000)
return suffix ~= "" and (t .. ' <font color="#8C8C8C">' .. suffix .. "</font>") or t
end
local r = Row(36)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -216, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
})
-- khung ô số: cho người mới biết là bấm vào để nhập số
local valFrame = New("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -140, 0.5, 0),
Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = Color3.fromRGB(30, 30, 30), BorderSizePixel = 0, Parent = r,
})
Corner(valFrame, 10)
New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = valFrame })
New("UISizeConstraint", { MinSize = Vector2.new(34, 20), Parent = valFrame })
New("UIGradient", {
Rotation = 90,
Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 200, 200)),
Parent = valFrame,
})
local valStroke = Stroke(valFrame, Color3.new(1, 1, 1), 1)
valStroke.Transparency = 0.82
local valLbl = Label({
Text = fmt(value), TextColor3 = Theme.Text, TextSize = 11, Font = Enum.Font.GothamBold,
RichText = true, TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = valFrame,
})
local track = New("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(120, 6), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = r,
})
Corner(track, 3)
local fill = New("Frame", {
Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track,
})
Corner(fill, 3)
local knob = New("Frame", { Visible = false, Size = UDim2.fromOffset(0, 0), Parent = track })
local obj = {}
function obj:Set(v, fire)
v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
if v == value then return end
value = v
valLbl.Text = fmt(v)
fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
knob.Position = UDim2.new((v - min) / (max - min), 0, 0.5, 0)
if fire ~= false and o.Callback then task.spawn(o.Callback, v) end
end
function obj:Get() return value end
local valBox = New("TextBox", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -140, 0.5, 0),
Size = UDim2.fromOffset(46, 20), BackgroundColor3 = Color3.fromRGB(30, 30, 30),
BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 11,
TextColor3 = Theme.Text, Text = "", ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Center, Visible = false, ZIndex = 3, Parent = r,
})
Corner(valBox, 10)
Stroke(valBox, Theme.Accent).Transparency = 0.3
local valBtn = New("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -140, 0.5, 0),
Size = UDim2.fromOffset(46, 20), BackgroundTransparency = 1,
Text = "", AutoButtonColor = false, Parent = r,
})
-- vùng bấm và ô nhập luôn bằng đúng khung số
local function syncValSize()
local w = math.max(valFrame.AbsoluteSize.X, 34)
valBtn.Size = UDim2.fromOffset(w, 20)
valBox.Size = UDim2.fromOffset(math.max(w, 46), 20)
end
valFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncValSize)
task.defer(syncValSize)
valBtn.MouseEnter:Connect(function() Tween(valStroke, { Transparency = 0.45 }) end)
valBtn.MouseLeave:Connect(function() Tween(valStroke, { Transparency = 0.82 }) end)
valBtn.MouseButton1Click:Connect(function()
valLbl.Visible = false
valBtn.Visible = false
valBox.Text = tostring(math.floor(value * 1000 + 0.5) / 1000)
valBox.Visible = true
valBox:CaptureFocus()
valBox.CursorPosition = #valBox.Text + 1
end)
valBox:GetPropertyChangedSignal("Text"):Connect(function()
local cleaned = valBox.Text:gsub("[^%d%.%-,]", "")
if cleaned ~= valBox.Text then valBox.Text = cleaned end
end)
valBox.FocusLost:Connect(function()
local n = tonumber((valBox.Text:gsub(",", ".")))
valBox.Visible = false
valLbl.Visible = true
valBtn.Visible = true
if n then obj:Set(n) end
end)
local dragging = false
local function update(x)
local a = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
obj:Set(min + (max - min) * a)
end
local hit = New("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
Size = UDim2.fromOffset(132, 30), BackgroundTransparency = 1, Parent = r,
})
hit.InputBegan:Connect(function(i)
if IsPress(i) then
dragging = true
update(i.Position.X)
i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then dragging = false end
end)
end
end)
UIS(UserInputService.InputChanged, function(i)
if dragging and IsMove(i) then update(i.Position.X) end
end)
return obj
end
function Tab:AddDropdown(o)
local options = table.clone(o.Options or {})
local multi = o.Multi == true
local ITEM_H, GAP, MAX_VIS, PW = 30, 4, 5, 190
local open, openId = false, 0
local HEAD = o.Search and (ITEM_H + GAP) or 0
local searchBox
local dirty, rebuild = true, nil
local selected, current = {}, nil
local function has(list, v)
for _, x in ipairs(list) do if x == v then return true end end
return false
end
local d = o.Default
if multi then
if type(d) == "table" then
for _, v in ipairs(d) do selected[v] = true end
elseif d ~= nil then
selected[d] = true
end
else
if type(d) == "table" then d = d[1] end
if d == nil or not has(options, d) then d = options[1] end
current = d
end
local function selectedList()
local out = {}
for _, v in ipairs(options) do
if selected[v] then table.insert(out, v) end
end
return out
end
local function headText()
if multi then
local l = selectedList()
if #l == 0 then return "Chọn..." end
local t = {}
for _, v in ipairs(l) do t[#t + 1] = tostring(v) end
return table.concat(t, ", ")
end
return current ~= nil and tostring(current) or "Chọn..."
end
local row = Row(36)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -176, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
})
local box = New("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
Size = UDim2.fromOffset(150, 26), BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.93, Text = "", AutoButtonColor = false, Parent = row,
})
Corner(box, 8)
Stroke(box, Color3.new(1, 1, 1)).Transparency = 0.88
local valLbl = Label({
Text = headText(), TextSize = 12, TextColor3 = Color3.fromRGB(232, 232, 232),
TextTruncate = Enum.TextTruncate.AtEnd,
Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -32, 1, 0), Parent = box,
})
local arrow = New("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Parent = box,
})
for _, sd in ipairs({ { 4.2, 45 }, { 9.8, -45 } }) do
local bar = New("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(sd[1], 6.3),
Size = UDim2.fromOffset(8, 2), Rotation = sd[2],
BackgroundColor3 = Color3.fromRGB(190, 190, 190), BorderSizePixel = 0, Parent = arrow,
})
Corner(bar, 1)
end
local blocker = New("TextButton", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
AutoButtonColor = false, ZIndex = 49, Visible = false, Parent = Main,
})
local panel = New("Frame", {
AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(PW, 100),
BackgroundColor3 = Color3.fromRGB(15, 15, 15), BorderSizePixel = 0,
ZIndex = 50, Visible = false, Parent = Main,
})
Corner(panel, 12)
local pStroke = Stroke(panel, Color3.fromRGB(42, 42, 42))
local pScale = New("UIScale", { Scale = 1, Parent = panel })
local list = New("ScrollingFrame", {
Position = UDim2.fromOffset(5, 5 + HEAD), Size = UDim2.new(1, -10, 1, -10 - HEAD),
BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
ScrollBarImageColor3 = Theme.Accent, ScrollBarImageTransparency = 0.6,
CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = panel,
})
New("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
local items = {}
local function applyFilter()
local q = searchBox and string.lower((searchBox.Text:gsub("^%s+", ""):gsub("%s+$", ""))) or ""
local pinned = {}
for _, v in ipairs(o.Pinned or {}) do pinned[v] = true end
for i, it in ipairs(items) do
local opt = options[i]
it.btn.Visible = q == "" or pinned[opt] == true or string.find(string.lower(tostring(opt)), q, 1, true) ~= nil
end
list.CanvasPosition = Vector2.new(0, 0)
end
if o.Search then
searchBox = New("TextBox", {
Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 0, ITEM_H),
BackgroundColor3 = Color3.fromRGB(32, 32, 32), BorderSizePixel = 0,
Text = "", PlaceholderText = "Tìm cá...", PlaceholderColor3 = Color3.fromRGB(140, 140, 140),
TextColor3 = Color3.new(1, 1, 1), TextSize = 13, Font = Enum.Font.Gotham,
ClearTextOnFocus = false, Parent = panel,
})
Corner(searchBox, 8)
searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
end
local function itemOn(i)
local opt = options[i]
return (multi and selected[opt] == true) or (not multi and opt == current)
end
local function paint()
valLbl.Text = headText()
for i, it in pairs(items) do
it.bar.BackgroundTransparency = itemOn(i) and 0 or 1
end
end
local function place()
local n = math.max(1, math.min(#options, MAX_VIS))
local h = n * ITEM_H + (n - 1) * GAP + 10 + HEAD
local sc = introScale.Scale
if sc <= 0 then sc = 1 end
local mp = Main.AbsolutePosition
local bp, bs = box.AbsolutePosition, box.AbsoluteSize
local x = math.clamp((bp.X + bs.X - mp.X) / sc, PW + 8, 592)
local y = (bp.Y + bs.Y - mp.Y) / sc + 6
if y + h > 386 then y = (bp.Y - mp.Y) / sc - h - 6 end
panel.Size = UDim2.fromOffset(PW, h)
panel.Position = UDim2.fromOffset(x, math.max(4, y))
end
local obj = {}
local function fireCb()
if o.Callback then
task.spawn(o.Callback, multi and selectedList() or current)
end
end
local setOpen
local function closeSelf(instant) setOpen(false, instant) end
setOpen = function(v, instant)
if v == open then return end
open = v
openId = openId + 1
local id = openId
Tween(arrow, { Rotation = v and 180 or 0 }, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
if v then
if Window.OpenDD and Window.OpenDD ~= closeSelf then Window.OpenDD() end
Window.OpenDD = closeSelf
if dirty then rebuild() end
if searchBox then searchBox.Text = "" end
place()
blocker.Visible = true
panel.Visible = true
panel.BackgroundTransparency = 1
pStroke.Transparency = 1
pScale.Scale = 0.9
Tween(panel, { BackgroundTransparency = 0 }, TweenInfo.new(0.15))
Tween(pStroke, { Transparency = 0 }, TweenInfo.new(0.15))
Tween(pScale, { Scale = 1 }, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
for i, it in ipairs(items) do
if #items > 15 then
it.btn.BackgroundTransparency = 0
it.lbl.TextTransparency = 0
it.bar.BackgroundTransparency = itemOn(i) and 0 or 1
else
it.btn.BackgroundTransparency = 1
it.lbl.TextTransparency = 1
it.bar.BackgroundTransparency = 1
task.delay(math.min(i - 1, 6) * 0.03, function()
if openId ~= id then return end
Tween(it.btn, { BackgroundTransparency = 0 }, TweenInfo.new(0.18))
Tween(it.lbl, { TextTransparency = 0 }, TweenInfo.new(0.18))
Tween(it.bar, { BackgroundTransparency = itemOn(i) and 0 or 1 }, TweenInfo.new(0.18))
end)
end
end
else
if Window.OpenDD == closeSelf then Window.OpenDD = nil end
blocker.Visible = false
if instant or #items > 15 then
panel.Visible = false
return
end
for _, it in ipairs(items) do
Tween(it.btn, { BackgroundTransparency = 1 }, TweenInfo.new(0.11))
Tween(it.bar, { BackgroundTransparency = 1 }, TweenInfo.new(0.11))
end
task.delay(0.11, function()
if openId ~= id then return end
Tween(panel, { BackgroundTransparency = 1 }, TweenInfo.new(0.13))
Tween(pStroke, { Transparency = 1 }, TweenInfo.new(0.13))
Tween(pScale, { Scale = 0.95 }, TweenInfo.new(0.13))
for _, it in ipairs(items) do
Tween(it.lbl, { TextTransparency = 1 }, TweenInfo.new(0.13))
end
task.delay(0.13, function()
if openId == id then panel.Visible = false end
end)
end)
end
end
rebuild = function()
dirty = false
for _, c in ipairs(list:GetChildren()) do
if c:IsA("TextButton") then c:Destroy() end
end
table.clear(items)
for i, opt in ipairs(options) do
local ob = New("TextButton", {
Size = UDim2.new(1, 0, 0, ITEM_H), BackgroundColor3 = Color3.fromRGB(28, 28, 28),
Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = list,
})
Corner(ob, 8)
local bar = New("Frame", {
Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, 0, 0.5, -8),
BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1,
BorderSizePixel = 0, Parent = ob,
})
Corner(bar, 2)
local lbl = Label({
Text = tostring(opt), TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
TextTruncate = Enum.TextTruncate.AtEnd,
Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -24, 1, 0), Parent = ob,
})
items[i] = { btn = ob, bar = bar, lbl = lbl }
ob.MouseEnter:Connect(function() Tween(ob, { BackgroundColor3 = Color3.fromRGB(40, 40, 40) }) end)
ob.MouseLeave:Connect(function() Tween(ob, { BackgroundColor3 = Color3.fromRGB(28, 28, 28) }) end)
ob.MouseButton1Click:Connect(function()
if multi then
selected[opt] = (not selected[opt]) or nil
paint()
fireCb()
else
setOpen(false)
if opt ~= current then
current = opt
paint()
fireCb()
end
end
end)
end
applyFilter()
paint()
end
paint()
function obj:Get()
if multi then return selectedList() end
return current
end
function obj:Set(v, fire)
if multi then
selected = {}
if type(v) == "table" then
for _, x in ipairs(v) do selected[x] = true end
end
else
current = v
end
paint()
if fire ~= false then fireCb() end
end
function obj:Refresh(newOptions, keep, fire)
options = table.clone(newOptions or {})
if multi then
local kept = {}
if keep then
for k in pairs(selected) do
if has(options, k) then kept[k] = true end
end
end
selected = kept
elseif not (keep and current ~= nil and has(options, current)) then
current = options[1]
end
dirty = true
if open then rebuild() place() else paint() end
if fire ~= false then fireCb() end
end
box.MouseButton1Click:Connect(function() setOpen(not open) end)
blocker.MouseButton1Click:Connect(function() setOpen(false) end)
box.MouseEnter:Connect(function() Tween(box, { BackgroundTransparency = 0.88 }) end)
box.MouseLeave:Connect(function() Tween(box, { BackgroundTransparency = 0.93 }) end)
return obj
end
function Tab:AddInput(o)
local r = Row(36)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -170, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
})
local box = New("TextBox", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
Size = UDim2.fromOffset(140, 24), BackgroundColor3 = Theme.ElementHover,
BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
TextColor3 = Theme.Text, PlaceholderText = tostring(o.Placeholder or ""),
PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false,
ClipsDescendants = true, TextXAlignment = Enum.TextXAlignment.Left,
Text = o.Default ~= nil and tostring(o.Default) or "", Parent = r,
})
Corner(box, 6)
New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = box })
local state = box.Text
box.FocusLost:Connect(function()
state = box.Text
if o.Finished ~= false and o.Callback then task.spawn(o.Callback, state) end
end)
box:GetPropertyChangedSignal("Text"):Connect(function()
if o.Numeric == true then
local cleaned = box.Text:gsub("[^%d%.]", "")
if cleaned ~= box.Text then box.Text = cleaned return end
end
state = box.Text
if o.Finished == false and o.Callback then task.spawn(o.Callback, state) end
end)
local obj = {}
function obj:Get() return state end
function obj:Set(v, fire)
state = tostring(v)
box.Text = state
if fire ~= false and o.Finished ~= false and o.Callback then task.spawn(o.Callback, state) end
end
return obj
end
function Tab:AddKeybind(o)
local function keyFrom(v)
if typeof(v) == "EnumItem" then return v end
local ok, found = pcall(function() return Enum.KeyCode[tostring(v)] end)
return (ok and found) or Enum.KeyCode.Unknown
end
local current = keyFrom(o.Default)
local listening, lastFire = false, 0
local function keyText()
return current == Enum.KeyCode.Unknown and "None" or current.Name
end
local r = Row(36)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -120, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
})
local btn = New("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
Size = UDim2.fromOffset(90, 24), BackgroundColor3 = Theme.ElementHover,
BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 12,
TextColor3 = Theme.Text, AutoButtonColor = false, Text = keyText(), Parent = r,
})
Corner(btn, 6)
btn.MouseButton1Click:Connect(function()
if listening then return end
listening = true
btn.Text = "..."
local c
c = UserInputService.InputBegan:Connect(function(i)
if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
c:Disconnect()
listening = false
lastFire = os.clock()
if i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode ~= current then
current = i.KeyCode
if o.OnChanged then task.spawn(o.OnChanged, current.Name) end
end
btn.Text = keyText()
end)
end)
UIS(UserInputService.InputBegan, function(i)
if listening or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
if current ~= Enum.KeyCode.Unknown and i.KeyCode == current
and not UserInputService:GetFocusedTextBox() then
local now = os.clock()
if now - lastFire > 0.15 then
lastFire = now
if o.Callback then task.spawn(o.Callback) end
end
end
end)
local obj = {}
function obj:Get() return current.Name end
function obj:Set(v) current = keyFrom(v); btn.Text = keyText() end
return obj
end
function Tab:AddParagraph(o)
local r = New("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Theme.Element, BorderSizePixel = 0, Parent = Page,
})
Card(r)
New("UIPadding", {
PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = r,
})
New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = r })
Label({
Text = tostring(o.Title or ""), Font = Enum.Font.GothamBold, TextSize = 14,
Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, Parent = r,
})
if o.Content and o.Content ~= "" then
Label({
Text = tostring(o.Content), TextColor3 = Theme.SubText, TextSize = 12,
TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
LayoutOrder = 2, Parent = r,
})
end
end
function Tab:AddStatGrid(o)
local items = o.Items or {}
local cols = math.max(1, tonumber(o.Columns) or 3)
local rows = math.max(1, math.ceil(#items / cols))
local CELL_H, GAP = 46, 6
local g = New("Frame", {
Size = UDim2.new(1, 0, 0, rows * CELL_H + (rows - 1) * GAP),
BackgroundTransparency = 1, Parent = Page,
})
New("UIGridLayout", {
CellSize = UDim2.new(1 / cols, -GAP, 0, CELL_H),
CellPadding = UDim2.fromOffset(GAP, GAP),
SortOrder = Enum.SortOrder.LayoutOrder, Parent = g,
})
local vals = {}
for i, it in ipairs(items) do
local c = New("Frame", {
BackgroundColor3 = Theme.Element, BorderSizePixel = 0, LayoutOrder = i, Parent = g,
})
Card(c)
Label({
Text = tostring(it.Label or it.Key), TextColor3 = Theme.SubText, TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 14), Parent = c,
})
vals[it.Key] = Label({
Text = tostring(it.Value or "-"), Font = Enum.Font.GothamBold, TextSize = 14,
TextColor3 = it.Color or Theme.Text, TextTruncate = Enum.TextTruncate.AtEnd,
Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 18), Parent = c,
})
end
local obj = {}
function obj:Set(key, value)
local l = vals[key]
if l then l.Text = tostring(value) end
end
return obj
end
function Tab:AddServerList(o)
o = o or {}
local MAX = math.max(1, tonumber(o.Max) or 12)
local holder = New("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1, Parent = Page,
})
New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
local rows, calls = {}, {}
for i = 1, MAX do
local b = New("TextButton", {
Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Element,
Text = "", AutoButtonColor = false, Visible = false, LayoutOrder = i, Parent = holder,
})
Card(b)
local t = Label({
Text = "", Font = Enum.Font.GothamBold, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b,
})
local arrow = Label({
Text = ">", TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Center,
Position = UDim2.new(1, -26, 0, 0), Size = UDim2.fromOffset(18, 36), Parent = b,
})
b.MouseEnter:Connect(function()
if calls[i] then Tween(b, { BackgroundColor3 = Theme.ElementHover }) end
end)
b.MouseLeave:Connect(function() Tween(b, { BackgroundColor3 = Theme.Element }) end)
b.MouseButton1Click:Connect(function()
local cb = calls[i]
if cb then task.spawn(cb) end
end)
rows[i] = { btn = b, text = t, arrow = arrow }
end
local obj = {}
function obj:Set(items, emptyText)
items = items or {}
for i = 1, MAX do
local r, it = rows[i], items[i]
if it then
r.text.Text = tostring(it.Text or "")
r.text.TextColor3 = Theme.Text
r.arrow.Visible = true
calls[i] = it.Callback
r.btn.Visible = true
elseif i == 1 and #items == 0 and emptyText then
r.text.Text = tostring(emptyText)
r.text.TextColor3 = Theme.SubText
r.arrow.Visible = false
calls[i] = nil
r.btn.Visible = true
else
calls[i] = nil
r.btn.Visible = false
end
end
end
return obj
end
return Tab
end
return Window
end
UzexUI.Flags = {}
UzexUI.Assets = { Logo = "", Background = "" }
UzexUI.NotificationsEnabled = true
local function AsOpt(s)
if type(s) == "string" then return { Name = s } end
return type(s) == "table" and s or {}
end
local function TitleOf(o) return tostring(o.Name or o.Title or o.Text or "") end
local function RegFlag(o, el)
if o.Flag then UzexUI.Flags[o.Flag] = el end
return el
end
local function WrapTab(tab)
function tab:CreateSection(name)
return tab:AddSection(type(name) == "table" and TitleOf(name) or tostring(name))
end
function tab:CreateParagraph(o)
o = AsOpt(o)
tab:AddParagraph({ Title = tostring(o.Title or o.Name or o.Text or ""), Content = tostring(o.Content or "") })
return RegFlag(o, {})
end
tab.CreateLabel = tab.CreateParagraph
function tab:CreateStatGrid(o)
o = AsOpt(o)
return RegFlag(o, tab:AddStatGrid({ Items = o.Items or {}, Columns = o.Columns }))
end
function tab:CreateButton(o)
o = AsOpt(o)
tab:AddButton({ Name = TitleOf(o), Callback = o.Callback })
return RegFlag(o, {})
end
function tab:CreateToggle(o)
o = AsOpt(o)
local el = tab:AddToggle({ Name = TitleOf(o), Default = o.CurrentValue == true, Callback = o.Callback })
local w = {}
function w:Get() return el:Get() end
function w:Set(v, quiet)
v = v == true
if v == el:Get() then return end
el:Set(v, not quiet)
end
return RegFlag(o, w)
end
function tab:CreateSlider(o)
o = AsOpt(o)
local r = o.Range
local el = tab:AddSlider({
Name = TitleOf(o),
Min = o.Min or (r and r[1]) or 0, Max = o.Max or (r and r[2]) or 100,
Step = o.Increment or o.Step or 1, Default = o.CurrentValue or o.Default,
Suffix = o.Suffix or o.Unit, Callback = o.Callback,
})
local w = {}
function w:Get() return el:Get() end
function w:Set(v, quiet)
v = tonumber(v)
if v == nil then return end
el:Set(v, not quiet)
end
return RegFlag(o, w)
end
function tab:CreateDropdown(o)
o = AsOpt(o)
local cur = o.CurrentOption
if cur == nil then cur = o.Default end
local el = tab:AddDropdown({
Name = TitleOf(o), Options = o.Options or o.Values or o.Items or {},
Default = cur, Multi = (o.MultipleOptions or o.Multi) == true, Callback = o.Callback,
Search = o.Search, Pinned = o.Pinned,
})
local w = {}
function w:Get() return el:Get() end
function w:Set(v, quiet) el:Set(v, not quiet) end
function w:Refresh(opts, keep, quiet) el:Refresh(opts, keep, not quiet) end
return RegFlag(o, w)
end
function tab:CreateInput(o)
o = AsOpt(o)
local d = o.CurrentValue
if d == nil then d = o.Default end
if d == nil then d = o.Value end
local el = tab:AddInput({
Name = TitleOf(o), Default = d, Placeholder = o.Placeholder or o.PlaceholderText,
Numeric = o.Numeric, Finished = o.Finished, Callback = o.Callback,
})
local w = {}
function w:Get() return el:Get() end
function w:Set(v, quiet) el:Set(v, not quiet) end
return RegFlag(o, w)
end
function tab:CreateKeybind(o)
o = AsOpt(o)
local el = tab:AddKeybind({
Name = TitleOf(o), Default = o.CurrentKeybind or o.Default,
OnChanged = o.OnChanged, Callback = o.Callback,
})
local w = {}
function w:Get() return el:Get() end
function w:Set(v) el:Set(v) end
return RegFlag(o, w)
end
return tab
end
function UzexUI:SetTransparency(v)
local w = UzexUI._current
if w then w:SetTransparency(v) end
end
function UzexUI:Notify(o)
local w = UzexUI._current
if w then w:Notify(o) end
end
local RawCreateWindow = UzexUI.CreateWindow
function UzexUI:CreateWindow(o)
o = AsOpt(o)
local win = RawCreateWindow(self, {
Name = o.Name, Title = o.Name, Subtitle = o.Subtitle,
Logo = (type(o.Icon) == "string" and o.Icon ~= "") and o.Icon or nil,
ToggleKey = o.ToggleUIKeybind, Transparency = o.Transparency,
})
function win:CreateTab(t)
t = AsOpt(t)
return WrapTab(win:AddTab(TitleOf(t) ~= "" and TitleOf(t) or "Tab"))
end
local home = o.Home
if type(home) == "table" then
local tab = win:CreateTab({ Name = home.Name or "Home" })
if type(home.Stats) == "table" then
tab:CreateSection(tostring(home.StatsTitle or "Session"))
win.Stats = tab:CreateStatGrid({ Items = home.Stats, Columns = 3 })
end
tab:CreateParagraph({
Title = tostring(home.Title or o.Name or ""),
Content = tostring(home.Desc or o.Subtitle or ""),
})
if home.Discord then
tab:CreateButton({
Name = tostring(home.DiscordTitle or "Discord"),
Callback = function()
local copied = false
if type(setclipboard) == "function" then
copied = pcall(setclipboard, tostring(home.Discord))
end
UzexUI:Notify({
Title = tostring(home.DiscordTitle or "Discord"),
Content = copied and "Invite link copied to clipboard" or tostring(home.Discord),
Duration = 3,
})
end,
})
end
end
return win
end
UzexUI.Window = UzexUI.CreateWindow
return UzexUI
end)()
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local Events = ReplicatedStorage:WaitForChild("Events")
local Info = ReplicatedStorage:WaitForChild("Info")
local DataFolder = ReplicatedStorage:WaitForChild("Data")
local PlayerData = DataFolder:WaitForChild(LocalPlayer.UserId)
local ToggleHotbar = Events:WaitForChild("ToggleHotbar")
-- Gọi RemoteFunction có giới hạn thời gian: server không trả lời thì bỏ qua,
-- tránh cả vòng lặp auto bị treo (đứng im) mãi mãi.
local function SafeInvoke(remote, timeout, ...)
local args = table.pack(...)
local done, res = false, nil
task.spawn(function()
res = table.pack(pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end))
done = true
end)
local t0 = os.clock()
while not done and os.clock() - t0 < (timeout or 5) do task.wait() end
if done and res[1] then return table.unpack(res, 2, res.n) end
if done then error(res[2], 0) end
return nil
end
local FishingEvent = Events:WaitForChild("Fishing")
local UpdateFishProgression = Events:WaitForChild("UpdateFishProgression")
local UseSkill = Events:WaitForChild("UseSkill")
local SellFish = Events:WaitForChild("SellFish")
local CraftBaitEvent = Events:WaitForChild("CraftBait")
local CraftRodEvent = Events:WaitForChild("CraftRod")
local RedeemCodeEvent = Events:WaitForChild("RedeemCode")
local EquipBaitEvent = Events:WaitForChild("EquipBait", 9e9)
local Config = {
AutoCast = false,
AutoCastMethod = "Instant",
AntiStaff = false,
HideName = false,
FakeSkinName = "",
FakeSkinUserId = 0,
FakeSkinKeep = false,
NotificationsEnabled = true,
PerformanceMode = false,
UpgradeOptions = {"Cash", "Level"},
UpgradeMethod = "Instant",
AutoRebirth = false,
FilterBossFish = false,
AutoFarmSecretBoss = false,
FavoriteFish = "",
AutoFavoriteFish = false,
SkipFishList = {},
AutoSkipFish = false,
BlackTortoiseBand = 0.12,
DumpGuyHotbarSlot = 4,
AutoGiveFish = false,
AutoGiveEventFish = false,
AutoGiveEventFishTarget = {},
EventGiveTeleport = true,
AutoHopWeather = false,
HopWeatherResumeAt = 0,
HopListEvent = "Taoist",
HopListWeather = "Thunderstorm",
AutoHopConfirmed = false,
HopFeedReport = true,
HopFeedUrl = "",
CastDelay = 0.3,
AutoReel = false,
AutoMiniGame = false,
AutoWhiteTigerTrial = false,
AutoVajra = false,
SacredBeastESP = false,
TigerFinishTime = 85,
BossHitDelay = 35,
BossMode = "Normal",
AutoBoss = false,
AutoSecretBoss = false,
AutoSkill = false,
SkillOrder = {"Z", "X", "C", "V"},
AutoSell = false,
AutoSellMethod = "Spam",
SelectedBuyBait = "",
BuyBaitAmount = 1,
BuyBaitDelay = 1,
AutoBuyBait = false,
SelectedBait = "",
BaitAmount = 1,
AutoCraftBait = false,
SelectedRod = "",
AutoCraftRod = false,
SelectedIsland = "",
SelectedNPC = "",
SelectedPlayer = "",
ESPEnabled = false,
PvpCardESP = false,
AntiAFK = true,
FullBright = false,
NoFog = false,
LoopSpeedEnabled = false,
WalkSpeed = 30,
NoclipEnabled = false,
InfJumpEnabled = false,
FlyEnabled = false,
FlySpeed = 2,
SavedPos = false,
AutoTPPos = false,
AutoExecute = false,
AutoRejoin = true,
WebhookEnabled = false,
WebhookUrl = "",
WebhookInterval = 0,
WebhookOnCatch = false,
HideId = false,
FakeNameEnabled = false,
FakeName = "Player",
FakeIdEnabled = false,
FakeId = "",
AutoTicketQuest = false,
AutoDailyQuest = false,
TicketQuestMode = "Hard",
AutoEquipBestBait = false,
AutoEquipRod = false,
FakeRodEnabled = false,
FakeRodName = "",
FakeAuraAlways = false,
FakeColorEnabled = false,
FakeColorR = 255,
FakeColorG = 255,
FakeColorB = 255,
FakeTitleEnabled = false,
FakeTitleName = "",
HideGuild = false,
Language = "English"
}
local SAVE_FOLDER = "UZEXHub"
local SAVE_FILE = SAVE_FOLDER .. "/HeavyweighFishingConfig.json"
local function SaveConfig()
pcall(function()
if not isfolder(SAVE_FOLDER) then makefolder(SAVE_FOLDER) end
local toSave = table.clone(Config)
toSave.AutoHopWeather = false
writefile(SAVE_FILE, HttpService:JSONEncode(toSave))
end)
end
local function LoadConfig()
pcall(function()
if isfile(SAVE_FILE) then
local decoded = HttpService:JSONDecode(readfile(SAVE_FILE))
for k, v in pairs(decoded) do
if Config[k] ~= nil then
Config[k] = v
end
end
end
end)
end
LoadConfig()
Config.AntiAFK = true
do
local resumeAt = tonumber(Config.HopWeatherResumeAt) or 0
Config.AutoHopWeather = resumeAt > 0 and (os.time() - resumeAt) >= 0 and (os.time() - resumeAt) < 120
if not Config.AutoHopWeather then
Config.HopWeatherResumeAt = 0
end
end
if type(Config.AutoGiveEventFishTarget) == "string" then
Config.AutoGiveEventFishTarget = Config.AutoGiveEventFishTarget ~= "" and { Config.AutoGiveEventFishTarget } or {}
elseif type(Config.AutoGiveEventFishTarget) ~= "table" then
Config.AutoGiveEventFishTarget = {}
end
Library.NotificationsEnabled = Config.NotificationsEnabled ~= false
Library.Language = (Config.Language == "Tiếng Việt") and "Tiếng Việt" or "English"
if type(Config.SkillOrder) ~= "table" then
Config.SkillOrder = {"Z", "X", "C", "V"}
else
local validKeys = {Z = true, X = true, C = true, V = true}
local filtered = {}
for _, k in ipairs(Config.SkillOrder) do
if validKeys[k] and not table.find(filtered, k) then
table.insert(filtered, k)
end
end
Config.SkillOrder = filtered
end
local queueTeleport = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport) or queueonteleport
local autoExecQueued = false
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
local function GetSavedCFrame()
if type(Config.SavedPos) == "table" and #Config.SavedPos >= 3 then
local ok, cf = pcall(CFrame.new, unpack(Config.SavedPos))
if ok and cf then
return cf
end
end
return nil
end
local ModuleCache = {}
local function GetModuleData(mod)
if not mod or not mod:IsA("ModuleScript") then return nil end
local cached = ModuleCache[mod]
if cached ~= nil then
return cached ~= false and cached or nil
end
local ok, data = pcall(require, mod)
if ok and type(data) == "table" then
ModuleCache[mod] = data
return data
end
ModuleCache[mod] = false
return nil
end
if getconnections then
pcall(function()
for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
if conn.Disable then
conn:Disable()
elseif conn.Disconnect then
conn:Disconnect()
end
end
end)
end
local lastAfkTick = os.clock()
local function AntiAfkPulse()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new(0, 0))
end)
pcall(function()
VirtualInputManager:SendMouseMoveEvent(1, 1, game)
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
task.wait(0.05)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
end)
end
LocalPlayer.Idled:Connect(function()
if not Config.AntiAFK then return end
AntiAfkPulse()
end)
task.spawn(function()
while true do
pcall(function()
task.wait(1)
if Config.AntiAFK then
local now = os.clock()
if now - lastAfkTick >= 240 then
lastAfkTick = now
AntiAfkPulse()
end
pcall(function()
local afkVal = PlayerData and PlayerData:FindFirstChild("AFK")
if afkVal and afkVal.Value == true then
local afkEvent = Events:FindFirstChild("AFK")
if afkEvent then
afkEvent:FireServer()
end
end
end)
else
lastAfkTick = os.clock()
end
end)
end
end)
local cachedChar = LocalPlayer.Character
local cachedHum = cachedChar and cachedChar:FindFirstChildOfClass("Humanoid")
local cachedHrp = cachedChar and cachedChar:FindFirstChild("HumanoidRootPart")
local cachedSkillsFolder = cachedChar and cachedChar:FindFirstChild("Skills")
local cachedStatsFolder = cachedChar and cachedChar:FindFirstChild("Stats")
local FishesFolder = workspace:FindFirstChild("Fishes")
local MainGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainGui")
local FishingGui = MainGui:WaitForChild("Fishing")
local BarFrame = FishingGui:WaitForChild("BarFrame")
local FishingBar = BarFrame:WaitForChild("Bar")
local SkillBtnFrame = FishingGui:WaitForChild("SkillButton"):WaitForChild("Frame")
local RhythmGui = FishingGui:FindFirstChild("Rhythm")
local BossFightBar = FishingGui:FindFirstChild("BossFightBar")
local MobileGui = MainGui:FindFirstChild("Mobile")
local MobileFishingBtn = MobileGui and MobileGui:FindFirstChild("Fishing")
local RhythmHitEvent = Events:FindFirstChild("RhythmHit")
local function RefreshGuiCache()
if not MainGui or not MainGui.Parent then
local pg = LocalPlayer:FindFirstChild("PlayerGui")
MainGui = pg and pg:FindFirstChild("MainGui")
FishingGui = MainGui and MainGui:FindFirstChild("Fishing")
BarFrame = FishingGui and FishingGui:FindFirstChild("BarFrame")
FishingBar = BarFrame and BarFrame:FindFirstChild("Bar")
local sb = FishingGui and FishingGui:FindFirstChild("SkillButton")
SkillBtnFrame = sb and sb:FindFirstChild("Frame")
RhythmGui = FishingGui and FishingGui:FindFirstChild("Rhythm")
BossFightBar = FishingGui and FishingGui:FindFirstChild("BossFightBar")
MobileGui = MainGui and MainGui:FindFirstChild("Mobile")
MobileFishingBtn = MobileGui and MobileGui:FindFirstChild("Fishing")
else
if not RhythmGui or not RhythmGui.Parent then
RhythmGui = FishingGui and FishingGui:FindFirstChild("Rhythm")
end
if not BossFightBar or not BossFightBar.Parent then
BossFightBar = FishingGui and FishingGui:FindFirstChild("BossFightBar")
end
if not MobileFishingBtn or not MobileFishingBtn.Parent then
MobileGui = MainGui and MainGui:FindFirstChild("Mobile")
MobileFishingBtn = MobileGui and MobileGui:FindFirstChild("Fishing")
end
end
if not RhythmHitEvent then
RhythmHitEvent = Events:FindFirstChild("RhythmHit")
end
if not FishesFolder or not FishesFolder.Parent then
FishesFolder = workspace:FindFirstChild("Fishes")
end
end
local _noclipThrottle = 0
RunService.Stepped:Connect(function(_, dt)
if not Config.NoclipEnabled and not Config.LoopSpeedEnabled then return end
_noclipThrottle = _noclipThrottle + dt
if _noclipThrottle < 0.08 then return end
_noclipThrottle = 0
local char = cachedChar
if not char or not char.Parent then return end
if Config.NoclipEnabled then
for _, part in ipairs(char:GetChildren()) do
if part:IsA("BasePart") and part.CanCollide then
part.CanCollide = false
end
end
end
if Config.LoopSpeedEnabled and cachedHum and cachedHum.WalkSpeed ~= Config.WalkSpeed then
cachedHum.WalkSpeed = Config.WalkSpeed
end
end)
local lastInfJumpTick = 0
local function IsInsideOceanWater(hrp)
if not hrp then return false end
local ocean = workspace:FindFirstChild("Ocean")
if not ocean then return false end
local pos = hrp.Position
for _, child in ipairs(ocean:GetChildren()) do
if child.Name == "Water" and child:IsA("BasePart") then
local half = child.Size * 0.5
local diff = child.Position - pos
if math.abs(diff.X) <= half.X and math.abs(diff.Y) <= half.Y and math.abs(diff.Z) <= half.Z then
return true
end
end
end
return false
end
UserInputService.JumpRequest:Connect(function()
if not Config.InfJumpEnabled then return end
local now = os.clock()
if now - lastInfJumpTick < 0.18 then return end
local char = cachedChar or LocalPlayer.Character
local hum = cachedHum or (char and char:FindFirstChildOfClass("Humanoid"))
local hrp = cachedHrp or (char and char:FindFirstChild("HumanoidRootPart"))
if not char or not hum or not hrp or hum.Health <= 0 then return end
if char:GetAttribute("Swimming") == true or hrp:FindFirstChildOfClass("BodyPosition") or IsInsideOceanWater(hrp) then
return
end
lastInfJumpTick = now
hum:ChangeState(Enum.HumanoidStateType.Jumping)
end)
local flyConnection = nil
local jumpStateConnection = nil
local function startFly()
local char = LocalPlayer.Character
if not char then return end
local hrp = char:FindFirstChild("HumanoidRootPart")
local humanoid = char:FindFirstChildOfClass("Humanoid")
if not hrp or not humanoid then return end
humanoid.PlatformStand = true
local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
bv.Velocity = Vector3.zero
bv.Parent = hrp
local bg = Instance.new("BodyGyro")
bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
bg.P = 1e7
bg.D = 12000
bg.CFrame = hrp.CFrame
bg.Parent = hrp
jumpStateConnection = humanoid.StateChanged:Connect(function(_, new)
if new == Enum.HumanoidStateType.Jumping or new == Enum.HumanoidStateType.Freefall then
humanoid.PlatformStand = true
end
end)
flyConnection = RunService.RenderStepped:Connect(function()
local cam = workspace.CurrentCamera
local move = Vector3.zero
local md = humanoid.MoveDirection
if md.Magnitude > 0 then
local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
local flatRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
if flatLook.Magnitude > 0.01 and flatRight.Magnitude > 0.01 then
local fwdAmt = md:Dot(flatLook.Unit)
local rightAmt = md:Dot(flatRight.Unit)
move += cam.CFrame.LookVector * fwdAmt
move += cam.CFrame.RightVector * rightAmt
end
end
if move.Magnitude > 0 then move = move.Unit end
bv.Velocity = move * Config.FlySpeed * 50
local look = cam.CFrame.LookVector
bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + look, Vector3.new(0, 1, 0))
end)
end
local function stopFly()
local char = LocalPlayer.Character
if not char then return end
local hrp = char:FindFirstChild("HumanoidRootPart")
local humanoid = char:FindFirstChildOfClass("Humanoid")
if humanoid then humanoid.PlatformStand = false end
if jumpStateConnection then
jumpStateConnection:Disconnect()
jumpStateConnection = nil
end
if flyConnection then
flyConnection:Disconnect()
flyConnection = nil
end
if hrp then
for _, v in pairs(hrp:GetChildren()) do
if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then
v:Destroy()
end
end
end
end
local function IsAntiConfuseActive()
return Config.AutoSkill or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss
end
local function ApplyAntiConfuse(char)
if not IsAntiConfuseActive() then return end
if char then
if char:GetAttribute("Confused") == true then
pcall(function() char:SetAttribute("Confused", false) end)
end
if char:GetAttribute("SkillLocked") == true then
pcall(function() char:SetAttribute("SkillLocked", false) end)
end
end
if SkillBtnFrame then
for _, btn in ipairs(SkillBtnFrame:GetChildren()) do
if btn:IsA("TextButton") then
local lock = btn:FindFirstChild("Lock")
if lock and lock.Visible then
lock.Visible = false
end
end
end
end
if FishingGui then
local hpPlayer = FishingGui:FindFirstChild("HPPlayer")
local debuff = hpPlayer and hpPlayer:FindFirstChild("Debuff")
local confusedGui = debuff and debuff:FindFirstChild("Confused")
if confusedGui then
pcall(function() confusedGui:Destroy() end)
end
end
end
local antiConfuseConns = {}
local function BindCharacterAntiConfuse(char)
for _, c in ipairs(antiConfuseConns) do
pcall(function() c:Disconnect() end)
end
table.clear(antiConfuseConns)
if not char then return end
table.insert(antiConfuseConns, char:GetAttributeChangedSignal("Confused"):Connect(function()
if IsAntiConfuseActive() and char:GetAttribute("Confused") == true then
ApplyAntiConfuse(char)
end
end))
table.insert(antiConfuseConns, char:GetAttributeChangedSignal("SkillLocked"):Connect(function()
if IsAntiConfuseActive() and char:GetAttribute("SkillLocked") == true then
ApplyAntiConfuse(char)
end
end))
if IsAntiConfuseActive() then
ApplyAntiConfuse(char)
end
end
local function StepAutoTPPos(char)
if not Config.AutoTPPos then return end
if UzexFilter and UzexFilter.InTrial and UzexFilter.InTrial() then return end
if Config.AutoBoss or Config.AutoSecretBoss then return end
local targetCF = GetSavedCFrame()
if not targetCF then return end
local c = char or cachedChar or LocalPlayer.Character
local hrp = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
if hrp and (hrp.Position - targetCF.Position).Magnitude > 5 then
hrp.CFrame = targetCF
end
end
if cachedChar then
BindCharacterAntiConfuse(cachedChar)
task.spawn(function()
StepAutoTPPos(cachedChar)
end)
end
LocalPlayer.CharacterAdded:Connect(function(newChar)
cachedChar = newChar
cachedHum = newChar:WaitForChild("Humanoid", 5)
cachedHrp = newChar:WaitForChild("HumanoidRootPart", 5)
cachedSkillsFolder = newChar:WaitForChild("Skills", 5)
cachedStatsFolder = newChar:WaitForChild("Stats", 5)
BindCharacterAntiConfuse(newChar)
task.wait(0.3)
StepAutoTPPos(newChar)
if Config.FlyEnabled then
startFly()
end
end)
local minigameOpenTick = 0
local wasMinigameVisible = false
local bossPhase2SetupUntil = 0
do
local bp2 = Events:FindFirstChild("BossPhase2Setup")
if bp2 and bp2:IsA("RemoteEvent") then
bp2.OnClientEvent:Connect(function()
bossPhase2SetupUntil = os.clock() + 5
end)
end
end
local IsGameAllowingSkill, IsSkillSlotAvailable, IsSkillOnCooldown, IsSkillKeyReady, UzexFilter, TriggerGuiButton
do
local function FindSkillNumberValue(char, key)
local skillsFolder = cachedSkillsFolder or (char and char:FindFirstChild("Skills"))
if not skillsFolder then return nil, nil end
for _, s in ipairs(skillsFolder:GetChildren()) do
if s:IsA("NumberValue") then
local k = s:GetAttribute("Key") or s.Name
if tostring(k) == key then
return s, skillsFolder
end
end
end
return nil, skillsFolder
end
local function FindSkillButton(key)
if not SkillBtnFrame then return nil end
local direct = SkillBtnFrame:FindFirstChild(key)
if direct then return direct end
for _, child in ipairs(SkillBtnFrame:GetChildren()) do
if child:IsA("GuiObject") then
if tostring(child:GetAttribute("Key") or "") == key then
return child
end
for _, desc in ipairs(child:GetDescendants()) do
if desc:IsA("TextLabel") and desc.Name ~= "CD" and desc.Text == key then
return child
end
end
end
end
return nil
end
function IsGameAllowingSkill(char)
if not FishingGui or not FishingGui.Visible then
wasMinigameVisible = false
return false
end
if not wasMinigameVisible then
wasMinigameVisible = true
minigameOpenTick = os.clock()
end
if (RhythmGui and RhythmGui.Visible) or (BossFightBar and BossFightBar.Visible) then
return false
end
if char:GetAttribute("Phase2") == true then
bossPhase2SetupUntil = 0
return false
end
if bossPhase2SetupUntil > 0 and os.clock() < bossPhase2SetupUntil then
return false
end
if not IsAntiConfuseActive() then
if char:GetAttribute("SkillLocked") or char:GetAttribute("Confused") then
return false
end
else
ApplyAntiConfuse(char)
end
local stats = cachedStatsFolder or char:FindFirstChild("Stats")
if stats and stats:FindFirstChild("Stun") and stats.Stun.Value == true then
return false
end
local fishId = LocalPlayer:GetAttribute("FishID")
local fishObj = (fishId and FishesFolder) and FishesFolder:FindFirstChild(tostring(fishId)) or nil
if fishObj then
local readyVal = fishObj:FindFirstChild("Ready")
if readyVal then
if readyVal.Value ~= true then
return false
end
elseif os.clock() - minigameOpenTick < 3.1 then
return false
end
if fishObj:GetAttribute("FinalPhase") == true or fishObj:GetAttribute("PreFinalPhase") == true then
return false
end
elseif os.clock() - minigameOpenTick < 3.1 then
return false
end
local skillsFolder = cachedSkillsFolder or char:FindFirstChild("Skills")
if skillsFolder then
for _, s in ipairs(skillsFolder:GetChildren()) do
if s:IsA("NumberValue") and (s:GetAttribute("UsingSkill") or 0) > 0 then
return false
end
end
end
return true
end
function IsSkillSlotAvailable(char, key)
if PlayerData then
local rodVal = PlayerData:FindFirstChild("FishingRod")
local rodInv = PlayerData:FindFirstChild("FishingRodInventory")
local rf = (rodVal and rodVal.Value ~= "" and rodInv) and rodInv:FindFirstChild(rodVal.Value) or nil
local skFolder = rf and rf:FindFirstChild("Skill")
local skVal = skFolder and skFolder:FindFirstChild(key)
if skVal and skVal:IsA("StringValue") then
return skVal.Value ~= ""
end
end
local btn = FindSkillButton(key)
if btn then
return btn.Visible == true
end
local s = FindSkillNumberValue(char, key)
return s ~= nil
end
function IsSkillOnCooldown(char, key)
local btn = FindSkillButton(key)
if btn then
local cd = btn:FindFirstChild("CD")
if cd and cd.Visible then
local txt = cd.Text or ""
local num = tonumber(string.match(txt, "%d+%.?%d*"))
if num and num > 0 then
return true
end
end
end
local s = FindSkillNumberValue(char, key)
if s and (s.Value > 0 or (s:GetAttribute("UsingSkill") or 0) > 0) then
return true
end
return false
end
function IsSkillKeyReady(char, key)
if not IsSkillSlotAvailable(char, key) then
return false
end
if IsSkillOnCooldown(char, key) then
return false
end
local btn = FindSkillButton(key)
if btn then
if not btn.Visible then
return false
end
local lock = btn:FindFirstChild("Lock")
if lock and lock.Visible then
if IsAntiConfuseActive() then
lock.Visible = false
else
return false
end
end
end
local s, skillsFolder = FindSkillNumberValue(char, key)
if s then
return true
end
if skillsFolder and #skillsFolder:GetChildren() > 0 then
return false
end
return btn ~= nil and btn.Visible == true
end
local rhythmLanes = {"A", "S", "D"}
local rhythmKeyMap = {
A = Enum.KeyCode.A,
S = Enum.KeyCode.S,
D = Enum.KeyCode.D
}
local lastRhythmLaneHit = { A = 0, S = 0, D = 0 }
local lastRhythmScan = 0
local lastPhase2HitTick = 0
local phase2BarHistory = {}
local CENTER_BAR_POS = UDim2.new(0.5, 0, 0.5, 0)
local isLockingBar = false
local barPosConn = nil
local boundBar = nil
UzexFilter = { Skip = false, Cache = {}, LastNotify = 0, AntiChecked = {} }
UzexFilter.SecretFarmAllowed = function() return false end
UzexFilter.SecretFarmShouldLock = function() return false end
UzexFilter.ResolveBar = function()
if not FishingGui or not FishingGui.Parent then
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local mg = pg and pg:FindFirstChild("MainGui")
MainGui = mg or MainGui
FishingGui = (mg and mg:FindFirstChild("Fishing")) or FishingGui
end
if not FishingGui then return end
local bf = FishingGui:FindFirstChild("BarFrame")
local bar = bf and (bf:FindFirstChild("Bar") or bf:FindFirstChild("Bar", true))
if bar and bar ~= FishingBar then
BarFrame = bf
FishingBar = bar
end
end
local function LockFishingBar()
if isLockingBar then return end
pcall(UzexFilter.ResolveBar)
if UzexFilter.SkippingFish and not Config.AutoSkipFish then UzexFilter.SkippingFish = false end
if UzexFilter.Skip or UzexFilter.SkippingFish then return end
if UzexFilter.SecretFarmAllowed() and not UzexFilter.SecretFarmShouldLock() then return end
if not FishingGui or not FishingGui.Visible or not FishingBar then return end
if not (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss) then return end
isLockingBar = true
local char = cachedChar
if char and (tonumber(char:GetAttribute("GuildPower")) or 0) < 99999999 then
pcall(function()
char:SetAttribute("GuildPower", 99999999)
local stats = cachedStatsFolder or char:FindFirstChild("Stats")
local rp = stats and stats:FindFirstChild("RodPower")
if rp then
local orig = rp.Value
rp.Value = orig + 1
rp.Value = orig
end
end)
end
pcall(function()
FishingBar:TweenPosition(CENTER_BAR_POS, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0, true)
FishingBar.Position = CENTER_BAR_POS
end)
isLockingBar = false
end
local function BindFishingBarLock()
pcall(UzexFilter.ResolveBar)
if FishingBar and FishingBar ~= boundBar then
if barPosConn then
pcall(function() barPosConn:Disconnect() end)
barPosConn = nil
end
boundBar = FishingBar
barPosConn = FishingBar:GetPropertyChangedSignal("Position"):Connect(function()
if not isLockingBar and FishingBar and FishingBar.Position ~= CENTER_BAR_POS then
LockFishingBar()
end
end)
end
end
BindFishingBarLock()
function TriggerGuiButton(btn)
if not btn then return false end
if not btn:IsA("GuiButton") then
btn = btn:FindFirstChildWhichIsA("GuiButton", true) or (btn.Parent and btn.Parent:IsA("GuiButton") and btn.Parent) or nil
if not btn then return false end
end
local triggered = false
local sigNames = {"MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up"}
if getconnections then
for _, sName in ipairs(sigNames) do
local okSig, sig = pcall(function() return btn[sName] end)
if okSig and sig then
pcall(function()
for _, conn in pairs(getconnections(sig)) do
if conn.Function then
task.spawn(conn.Function)
triggered = true
elseif conn.Fire then
conn:Fire()
triggered = true
end
end
end)
end
end
end
if firesignal then
for _, sName in ipairs(sigNames) do
pcall(function()
firesignal(btn[sName])
triggered = true
end)
end
end
return triggered
end
local getupval = (debug and debug.getupvalue) or getupvalue
local function StepPhase2MiniGame()
if not BossFightBar or not BossFightBar.Visible then
if #phase2BarHistory > 0 then
table.clear(phase2BarHistory)
end
UzexFilter.P2Locked = false
return
end
local bar = BossFightBar:FindFirstChild("Bar")
local hitbox = BossFightBar:FindFirstChild("Hitbox")
if not bar or not hitbox then return end
local barW = bar.Size.X.Scale
local barCenter = bar.Position.X.Scale + barW * (0.5 - bar.AnchorPoint.X)
local hbW = hitbox.Size.X.Scale
local hbLeft = hitbox.Position.X.Scale - hbW * hitbox.AnchorPoint.X
local now = os.clock()
table.insert(phase2BarHistory, { t = now, x = barCenter })
while #phase2BarHistory > 1 and (now - phase2BarHistory[1].t) > 0.15 do
table.remove(phase2BarHistory, 1)
end
local hitDelay = math.max(tonumber(Config.BossHitDelay) or 35, 35) / 1000
local handledViaUpval = false
local onClickFn = nil
if getconnections and getupval and MobileFishingBtn then
pcall(function()
for _, conn in pairs(getconnections(MobileFishingBtn.MouseButton1Down)) do
local fn = conn.Function and getupval(conn.Function, 1)
if type(fn) == "function" then
onClickFn = fn
local u12 = getupval(fn, 1)
local u14 = getupval(fn, 2)
local u27 = getupval(fn, 3)
local u26 = getupval(fn, 4)
local u1 = getupval(fn, 5)
local u25 = getupval(fn, 6)
local u23 = getupval(fn, 7)
local u2 = getupval(fn, 8)
local u15 = getupval(fn, 9)
if u12 == true and type(u14) == "number" and type(u27) == "number" and type(u26) == "number" and type(u1) == "number" and type(u25) == "number" and type(u23) == "number" and type(u2) == "number" and type(u15) == "number" then
if math.abs(u2 - hbW) < 0.005 and math.abs(u15 - hbLeft) < 0.005 then
handledViaUpval = true
local v91 = (now - 0.025 - u27) % u26 * u1
if u25 < v91 then
v91 = u25 * 2 - v91
end
local v92 = u23 + v91
local v93 = u2 * 0.3
local inZone = v92 >= (u15 - v93 * 0.8) and v92 <= (u15 + u2 + v93 * 0.8)
if UzexFilter.P2Locked and (not inZone or now - UzexFilter.P2LockTick > 0.6) then
UzexFilter.P2Locked = false
end
if inZone and not UzexFilter.P2Locked
and (now - u14 >= hitDelay or u14 == 0) and now - lastPhase2HitTick >= hitDelay then
lastPhase2HitTick = now
UzexFilter.P2Locked = true
UzexFilter.P2LockTick = now
fn(false)
end
end
break
end
end
end
end)
end
if handledViaUpval then return end
if now - lastPhase2HitTick < hitDelay then return end
local evalX = barCenter
local targetTime = now - 0.041
for i = #phase2BarHistory, 1, -1 do
if phase2BarHistory[i].t <= targetTime then
evalX = phase2BarHistory[i].x
break
end
end
local pad = hbW * 0.2
local badBox = BossFightBar:FindFirstChild("HitboxBad")
if badBox and badBox.Visible then
local badW = badBox.Size.X.Scale
local badLeft = badBox.Position.X.Scale - badW * badBox.AnchorPoint.X
if evalX >= (badLeft - 0.01) and evalX <= (badLeft + badW + 0.01) then
return
end
end
local inZone = evalX >= (hbLeft - pad) and evalX <= (hbLeft + hbW + pad)
if UzexFilter.P2Locked and (not inZone or now - UzexFilter.P2LockTick > 0.6) then
UzexFilter.P2Locked = false
end
if inZone and not UzexFilter.P2Locked then
lastPhase2HitTick = now
UzexFilter.P2Locked = true
UzexFilter.P2LockTick = now
local clicked = false
if onClickFn then
pcall(function()
onClickFn(false)
clicked = true
end)
end
if not clicked and MobileFishingBtn then
if getconnections then
pcall(function()
for _, conn in pairs(getconnections(MobileFishingBtn.MouseButton1Down)) do
if conn.Function then
task.spawn(conn.Function)
clicked = true
elseif conn.Fire then
conn:Fire()
clicked = true
end
end
end)
end
if not clicked and firesignal then
pcall(function()
firesignal(MobileFishingBtn.MouseButton1Down)
clicked = true
end)
end
end
if not clicked then
pcall(function()
VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
task.delay(0.01, function()
VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end)
end)
end
end
end
local function IsTrapNote(gui)
if not gui or not gui:IsA("GuiObject") then
return false
end
if gui:GetAttribute("Trap") == true or gui:GetAttribute("trap") == true or gui:GetAttribute("IsTrap") == true then
return true
end
if string.find(string.lower(gui.Name), "trap", 1, true) then
return true
end
local function isRed(c)
return c and c.R > 0.65 and c.G < 0.45 and c.B < 0.45 and c.R > c.G * 1.8 and c.R > c.B * 1.8
end
if isRed(gui.BackgroundColor3) then
return true
end
if (gui:IsA("ImageLabel") or gui:IsA("ImageButton")) and isRed(gui.ImageColor3) then
return true
end
for _, desc in ipairs(gui:GetDescendants()) do
if desc:IsA("GuiObject") then
if isRed(desc.BackgroundColor3) then
return true
end
if (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) and isRed(desc.ImageColor3) then
return true
end
end
end
return false
end
local function StepRhythmMiniGame()
if not RhythmGui or not RhythmGui.Visible then return end
local now = os.clock()
if now - lastRhythmScan < 0.025 then return end
lastRhythmScan = now
for _, lane in ipairs(rhythmLanes) do
if now - (lastRhythmLaneHit[lane] or 0) >= 0.05 then
local laneFrame = RhythmGui:FindFirstChild("Progression" .. lane)
if laneFrame then
local barFrame = laneFrame:FindFirstChild("BarFrame")
local targetY = barFrame and barFrame.Position.Y.Scale or 0.85
local targetNote = nil
local bestDist = 999
for _, child in ipairs(laneFrame:GetChildren()) do
if child.Name == "Note_FX" and child:IsA("GuiObject") and child.Visible then
local dist = math.abs(child.Position.Y.Scale - targetY)
if dist < bestDist then
bestDist = dist
targetNote = child
end
end
end
if targetNote and not IsTrapNote(targetNote) and bestDist <= 0.18 then
lastRhythmLaneHit[lane] = now
local btn = laneFrame:FindFirstChild("Button")
if btn then
TriggerGuiButton(btn)
end
if targetNote.Parent ~= nil then
local kc = rhythmKeyMap[lane]
if kc then
pcall(function()
VirtualInputManager:SendKeyEvent(true, kc, false, game)
task.delay(0.02, function()
VirtualInputManager:SendKeyEvent(false, kc, false, game)
end)
end)
end
end
if targetNote.Parent ~= nil and bestDist <= 0.1 and RhythmHitEvent then
pcall(function()
targetNote:Destroy()
RhythmHitEvent:FireServer("hit")
end)
end
end
end
end
end
end
-- ===== Mini game Phật (UltraMiniGame) – lấy từ star.lua =====
local GuiService = game:GetService("GuiService")
local UltraMiniGame = MainGui and MainGui:FindFirstChild("UltraMiniGame")
local getupvals = (debug and debug.getupvalues) or getupvalues
local getgcFn = getgc or get_gc_objects
local debugInfo = debug and debug.info
local cachedTrialState = nil
local cachedTrialInputFn = nil
local fnTrialCameraStep = nil
local fnTrialAlive = nil
local fnTrialTimingClick = nil
local fnTrialDoClick = nil
local fnTrialCloseCircle = nil
local fnTrialOnInput = nil
local didScanTrialFuncs = false
local lastTrialSessionScan = 0
local lastGcTableScan = 0
local ultraLastFrameT = 0
local ultraFrameDt = 0.0167
local exactTimingSpeed = 1.25
local solvedT0 = nil
local ultraTimingPrevT = 0
local ultraTimingPrevX = -1
local ultraTimingLastHit = 0
local ultraTimingLastHb = -1
local ultraBlockLastClick = 0
local osuSeenAt = setmetatable({}, { __mode = "k" })
local osuLastTry = setmetatable({}, { __mode = "k" })

task.spawn(function()
local te = Events:FindFirstChild("TrialEvent") or Events:WaitForChild("TrialEvent")
if te then
te.OnClientEvent:Connect(function(kind, data)
if kind == "Phase" and type(data) == "table" and data.Name == "Timing" then
exactTimingSpeed = tonumber(data.BarSpeed) or 1.25
solvedT0 = nil
ultraTimingPrevT = 0
ultraTimingPrevX = -1
elseif kind == "Start" or kind == "End" or kind == "Over" then
solvedT0 = nil
ultraTimingPrevT = 0
ultraTimingPrevX = -1
end
end)
end
end)

local function IsTrialStateTable(t)
if type(t) ~= "table" then
return false
end
local ok, valid = pcall(function()
return not rawget(t, "Closed")
and type(rawget(t, "Circles")) == "table"
and type(rawget(t, "Hover")) == "table"
and rawget(t, "BossName") ~= nil
end)
return ok and valid == true
end

local function ExtractTrialStateFromFn(fn)
if type(fn) ~= "function" then
return nil
end
if getupvals then
local ok, ups = pcall(getupvals, fn)
if ok and type(ups) == "table" then
for _, uv in pairs(ups) do
if IsTrialStateTable(uv) then
return uv
end
end
end
end
if getupval then
for i = 1, 10 do
local ok, uv = pcall(getupval, fn, i)
if ok and IsTrialStateTable(uv) then
return uv
end
end
end
return nil
end

-- Quét getgc chạy NỀN, chia nhỏ (nghỉ mỗi 4000 phần tử) để không làm đơ màn hình
local gcScanBusy, lastFuncScan = false, -1e9
local function ScanTrialBossFunctions()
if gcScanBusy or not getgcFn or not debugInfo then return end
if os.clock() - lastFuncScan < 8 then return end
lastFuncScan = os.clock()
gcScanBusy = true
task.spawn(function()
pcall(function()
local ok, list = pcall(getgcFn, false)
if not ok or type(list) ~= "table" then return end
for i = 1, #list do
local v = list[i]
if type(v) == "function" then
local okInfo, src, name = pcall(debugInfo, v, "sn")
if okInfo and type(src) == "string" and string.find(src, "TrialBoss", 1, true) then
if name == "CameraStep" then fnTrialCameraStep = v
elseif name == "Alive" then fnTrialAlive = v
elseif name == "TimingClick" then fnTrialTimingClick = v
elseif name == "DoClick" then fnTrialDoClick = v
elseif name == "CloseCircle" then fnTrialCloseCircle = v
elseif name == "OnInput" then fnTrialOnInput = v
end
end
end
if i % 4000 == 0 then task.wait() end
end
end)
if fnTrialTimingClick or fnTrialCameraStep or fnTrialOnInput then
didScanTrialFuncs = true
end
gcScanBusy = false
end)
end

local function GetTrialBossSession(now)
if IsTrialStateTable(cachedTrialState) then
return cachedTrialState, cachedTrialInputFn
end
cachedTrialState = nil
cachedTrialInputFn = nil
if now - lastTrialSessionScan < 0.2 then
return nil, nil
end
lastTrialSessionScan = now

if not didScanTrialFuncs then
ScanTrialBossFunctions()
end

if fnTrialCameraStep then
cachedTrialState = ExtractTrialStateFromFn(fnTrialCameraStep)
end
if not cachedTrialState and fnTrialAlive then
cachedTrialState = ExtractTrialStateFromFn(fnTrialAlive)
end

if not cachedTrialState and getconnections and (getupval or getupvals) then
local okConns, inputConns = pcall(getconnections, UserInputService.InputBegan)
if okConns and type(inputConns) == "table" then
for _, conn in pairs(inputConns) do
local okFn, fn = pcall(function()
return conn.Function
end)
if okFn and type(fn) == "function" then
local found = ExtractTrialStateFromFn(fn)
if found then
cachedTrialState = found
cachedTrialInputFn = fn
break
end
end
end
end
if not cachedTrialState then
local te = Events:FindFirstChild("TrialEvent")
if te then
local okTe, teConns = pcall(getconnections, te.OnClientEvent)
if okTe and type(teConns) == "table" then
for _, conn in pairs(teConns) do
local okFn, fn = pcall(function()
return conn.Function
end)
if okFn and type(fn) == "function" then
local found = ExtractTrialStateFromFn(fn)
if found then
cachedTrialState = found
break
end
end
end
end
end
end
end

if not cachedTrialState and getgcFn and not gcScanBusy and (now - lastGcTableScan) >= 5 then
lastGcTableScan = now
gcScanBusy = true
task.spawn(function()
pcall(function()
local okGc, gcList = pcall(getgcFn, true)
if not okGc or type(gcList) ~= "table" then return end
for i = 1, #gcList do
local v = gcList[i]
if type(v) == "table" and IsTrialStateTable(v) then
cachedTrialState = v
break
end
if i % 4000 == 0 then task.wait() end
end
end)
gcScanBusy = false
end)
end

return cachedTrialState, cachedTrialInputFn
end

local function TriBarPosAt(t, t0, period, speed, travel, lo)
local dist = ((t - t0) % period) * speed
if travel < dist then
dist = 2 * travel - dist
end
return lo + dist
end

local function HasDirectTimingInvoke(trialState, inputFn)
return (trialState ~= nil and (type(fnTrialTimingClick) == "function" or type(fnTrialOnInput) == "function"))
or type(inputFn) == "function"
end

local function FireTimingPress(trialState, inputFn)
if trialState and type(fnTrialTimingClick) == "function" then
local ok = pcall(fnTrialTimingClick, trialState, false)
if ok then
return true
end
end
if trialState and type(fnTrialOnInput) == "function" then
local ok = pcall(fnTrialOnInput, trialState, {
UserInputType = Enum.UserInputType.MouseButton1,
KeyCode = Enum.KeyCode.Unknown,
}, false)
if ok then
return true
end
end
if type(inputFn) == "function" then
local ok = pcall(inputFn, {
UserInputType = Enum.UserInputType.MouseButton1,
KeyCode = Enum.KeyCode.Unknown,
}, false)
if ok then
return true
end
end
pcall(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
task.delay(0.01, function()
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end)
end)
return false
end

local function FireBlockPress(trialState, inputFn)
if trialState and type(fnTrialDoClick) == "function" then
local ok = pcall(fnTrialDoClick, trialState)
if ok then
return true
end
end
if trialState and type(fnTrialOnInput) == "function" then
local ok = pcall(fnTrialOnInput, trialState, {
UserInputType = Enum.UserInputType.MouseButton1,
KeyCode = Enum.KeyCode.Unknown,
}, false)
if ok then
return true
end
end
if type(inputFn) == "function" then
local ok = pcall(inputFn, {
UserInputType = Enum.UserInputType.MouseButton1,
KeyCode = Enum.KeyCode.Unknown,
}, false)
if ok then
return true
end
end
pcall(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
task.delay(0.01, function()
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end)
end)
return false
end

local function ClickOsuButtonFallback(btn)
if not btn then
return
end
local ring = btn:FindFirstChild("Circle")
TriggerGuiButton(btn)
if ring and not ring.Visible then
return
end
pcall(function()
local insetY = (MainGui and MainGui.IgnoreGuiInset) and 0 or GuiService:GetGuiInset().Y
local cx = math.floor(btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5)
local cy = math.floor(btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5 + insetY)
VirtualInputManager:SendMouseMoveEvent(cx, cy, game)
VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
task.delay(0.015, function()
VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
end)
end)
end

local function StepUltraMiniGame()
if not Config.AutoMiniGame then
return
end
if not UltraMiniGame or not UltraMiniGame.Parent then
if not MainGui or not MainGui.Parent then
local pg = LocalPlayer:FindFirstChild("PlayerGui")
MainGui = pg and pg:FindFirstChild("MainGui")
end
UltraMiniGame = MainGui and MainGui:FindFirstChild("UltraMiniGame")
end
if not UltraMiniGame or not UltraMiniGame.Visible then
ultraTimingPrevT = 0
ultraTimingPrevX = -1
solvedT0 = nil
ultraLastFrameT = 0
return
end

local now = os.clock()
if ultraLastFrameT > 0 then
local fdt = now - ultraLastFrameT
if fdt >= 0.004 and fdt <= 0.1 then
ultraFrameDt = ultraFrameDt * 0.75 + fdt * 0.25
end
end
ultraLastFrameT = now

local trialState, trialInputFn = GetTrialBossSession(now)

local ultraBar = UltraMiniGame:FindFirstChild("BossFightBar")
if ultraBar and ultraBar.Visible then
local isDirect = HasDirectTimingInvoke(trialState, trialInputFn)
if trialState and type(trialState.Timing) == "table" then
local tm = trialState.Timing
local hits = tonumber(tm.Hits) or 0
local need = tonumber(tm.Need) or 10
local lastClick = tonumber(tm.LastClick) or 0
if hits < need and (now - lastClick) >= 0.04 and (now - ultraTimingLastHit) >= 0.07 then
local period = tonumber(tm.Period) or 0
local speed = tonumber(tm.Speed) or 0
local travel = tonumber(tm.Travel) or 0
local t0 = tonumber(tm.T0) or 0
local lo = tonumber(tm.Lo) or 0
local left = tonumber(tm.Left) or 0
local hbw = tonumber(tm.HitboxW) or 0.11
if period > 0 and speed > 0 then
local evalClock = isDirect and (now - 0.025) or (now + ultraFrameDt - 0.025)
local curX = TriBarPosAt(evalClock, t0, period, speed, travel, lo)
local nextX = TriBarPosAt(evalClock + ultraFrameDt, t0, period, speed, travel, lo)
local center = left + hbw * 0.5
local distNow = math.abs(curX - center)
local distNext = math.abs(nextX - center)
if distNow <= (hbw * 0.46) and (distNow <= (hbw * 0.20) or distNow <= distNext) then
ultraTimingLastHit = now
FireTimingPress(trialState, trialInputFn)
end
end
end
else
local doneHits = false
local readyTime = UltraMiniGame:FindFirstChild("ReadyTime")
local notifyLbl = readyTime and readyTime:FindFirstChild("Notify")
if notifyLbl and readyTime.Visible then
local a, b = string.match(tostring(notifyLbl.Text or ""), "^(%d+)%s*/%s*(%d+)$")
if a and b and tonumber(a) >= tonumber(b) then
doneHits = true
end
end
if not doneHits then
local bar = ultraBar:FindFirstChild("Bar")
local hitbox = ultraBar:FindFirstChild("Hitbox")
if bar and hitbox then
local barW = bar.Size.X.Scale
local barCenter = bar.Position.X.Scale + barW * (0.5 - bar.AnchorPoint.X)
local hbW = hitbox.Size.X.Scale
local hbLeft = hitbox.Position.X.Scale - hbW * hitbox.AnchorPoint.X
local lo = barW * 0.5
local hi = 1 - barW * 0.5
local travel = math.max(hi - lo, 0.0001)
local speed = exactTimingSpeed > 0 and exactTimingSpeed or 1.25
local period = 2 * travel / speed
local lead = 1 / 60

if ultraTimingPrevT > 0 and math.abs(barCenter - ultraTimingPrevX) > 0.0003 and (now - ultraTimingPrevT) < 0.12 then
local d = math.clamp(barCenter - lo, 0, travel)
local t0A = (now + lead) - (d / speed)
local t0B = (now + lead) - ((2 * travel - d) / speed)
local predA = TriBarPosAt(ultraTimingPrevT + lead, t0A, period, speed, travel, lo)
local predB = TriBarPosAt(ultraTimingPrevT + lead, t0B, period, speed, travel, lo)
local errA = math.abs(predA - ultraTimingPrevX)
local errB = math.abs(predB - ultraTimingPrevX)
if math.min(errA, errB) < 0.025 then
solvedT0 = (errA <= errB) and t0A or t0B
end
end
if math.abs(barCenter - ultraTimingPrevX) > 0.0001 or ultraTimingPrevT == 0 then
ultraTimingPrevT = now
ultraTimingPrevX = barCenter
end

if solvedT0 then
local evalClock = now + ultraFrameDt - 0.025
local curX = TriBarPosAt(evalClock, solvedT0, period, speed, travel, lo)
local nextX = TriBarPosAt(evalClock + ultraFrameDt, solvedT0, period, speed, travel, lo)
local center = hbLeft + hbW * 0.5
local distNow = math.abs(curX - center)
local distNext = math.abs(nextX - center)
local hbChanged = math.abs(hbLeft - ultraTimingLastHb) > 0.001
local canClick = (hbChanged and (now - ultraTimingLastHit) >= 0.08)
or ((now - ultraTimingLastHit) >= 0.25)
if canClick and distNow <= (hbW * 0.44) and (distNow <= (hbW * 0.18) or distNow <= distNext) then
ultraTimingLastHit = now
ultraTimingLastHb = hbLeft
FireTimingPress(nil, nil)
end
end
end
end
end
else
ultraTimingPrevT = 0
ultraTimingPrevX = -1
solvedT0 = nil
end

local ultraClick = UltraMiniGame:FindFirstChild("UltraClick")
local clickBtn = ultraClick and ultraClick:FindFirstChild("Button")
if clickBtn and clickBtn.Visible then
if trialState and type(trialState.Click) == "table" then
local ck = trialState.Click
local count = tonumber(ck.Count) or 0
local need = tonumber(ck.Need) or 100
local last = tonumber(ck.Last) or 0
local cd = tonumber(ck.Cooldown) or 0.1
local endAt = tonumber(ck.EndAt) or 0
if count < need and now <= endAt then
local remainTime = endAt - now
local remainClicks = need - count
local safeCd = (remainTime > remainClicks * (cd + 0.006) + 0.4) and (cd + 0.004) or cd
if (now - last) >= safeCd and (now - ultraBlockLastClick) >= math.max(safeCd * 0.8, 0.02) then
ultraBlockLastClick = now
FireBlockPress(trialState, trialInputFn)
end
end
else
local chargeLbl = clickBtn:FindFirstChild("Charge")
local chargeTxt = chargeLbl and tostring(chargeLbl.Text or "") or ""
if chargeTxt ~= "100%" and (now - ultraBlockLastClick) >= 0.035 then
ultraBlockLastClick = now
FireBlockPress(nil, nil)
end
end
end

local osuFrame = UltraMiniGame:FindFirstChild("Osu")
if trialState and type(trialState.Circles) == "table" then
for _, c in pairs(trialState.Circles) do
if type(c) == "table" and not c.Done and c.Button and c.Button.Parent then
local born = tonumber(c.Born) or 0
local life = tonumber(c.Life) or 0.8
local waitNeeded = math.clamp(life * 0.28, 0.06, 0.18)
if (now - born) >= waitNeeded and (now - (osuLastTry[c] or 0)) >= 0.06 then
osuLastTry[c] = now
if type(fnTrialCloseCircle) == "function" then
pcall(fnTrialCloseCircle, trialState, c, true)
end
if not c.Done then
TriggerGuiButton(c.Button)
end
if not c.Done and (fnTrialOnInput or trialInputFn) and not trialState.Timing and not trialState.Click then
if type(trialState.Hover) == "table" then
trialState.Hover[c] = true
end
local targetFn = fnTrialOnInput or trialInputFn
pcall(targetFn, trialState, {
UserInputType = Enum.UserInputType.Keyboard,
KeyCode = Enum.KeyCode.E,
}, false)
end
if not c.Done then
ClickOsuButtonFallback(c.Button)
end
end
end
end
elseif osuFrame then
for _, child in ipairs(osuFrame:GetChildren()) do
if child.Name == "TrialCircle" and child:IsA("GuiObject") and child.Visible then
local ring = child:FindFirstChild("Circle")
if not ring or ring.Visible then
if not osuSeenAt[child] then
osuSeenAt[child] = now
end
local ready = (ring and ring.Size.X.Scale <= 1.65) or ((now - osuSeenAt[child]) >= 0.12)
if ready and (now - (osuLastTry[child] or 0)) >= 0.06 then
osuLastTry[child] = now
ClickOsuButtonFallback(child)
end
end
end
end
end
end

pcall(function()
RunService:UnbindFromRenderStep("UzexUltraMiniGame")
end)
RunService:BindToRenderStep("UzexUltraMiniGame", Enum.RenderPriority.Camera.Value + 2, StepUltraMiniGame)
local function StepFishingFrame(includeRhythm)
if not FishingGui or not FishingGui.Visible then return end
BindFishingBarLock()
LockFishingBar()
if Config.AutoMiniGame then
StepPhase2MiniGame()
if includeRhythm and not UzexFilter.BTActive then
StepRhythmMiniGame()
end
end
end
RunService.RenderStepped:Connect(function()
StepFishingFrame(false)
end)
RunService.Stepped:Connect(function()
StepFishingFrame(false)
end)
pcall(function()
RunService:BindToRenderStep("UzexBarLockLast", Enum.RenderPriority.Last.Value + 1, function()
StepFishingFrame(false)
end)
end)
RunService.Heartbeat:Connect(function()
StepFishingFrame(true)
end)
end
do
-- ===== ESP đảo có Sacred Beast (tìm con thú trên bản đồ) =====
local SBE = { island = nil, beast = nil, bill = nil }
local ISLANDS = {
["Beginning Isle"] = Vector3.new(-311.57, 8.08, 60.39),
["Bamboo Isle"] = Vector3.new(-1404.80, 8.08, -94.20),
["Fallout Isle"] = Vector3.new(76.47, 9.28, 1265.92),
["Sovereign Isle"] = Vector3.new(-1254.18, 9.28, 1301.79),
["Perch Isle"] = Vector3.new(-38.55, 9.28, -1343.82),
["Frost Isle"] = Vector3.new(-1348.71, 9.28, -1446.51),
["Coconut Isle"] = Vector3.new(1431.00, 9.28, -1430.22),
["Amber Isle"] = Vector3.new(1122.07, 9.28, 1414.54),
["Battlefield Isle"] = Vector3.new(1706.70, 6.56, 68.73),
["Mistpeak Isle"] = Vector3.new(2549.02, 9.28, -80.77),
["World Angler Isle"] = Vector3.new(-2345.67, 9.28, -203.65),
["Weather Isle"] = Vector3.new(-2886.12, 6.76, 1199.79),
["Mystic Reef Isle"] = Vector3.new(-2561.58, 9.28, -1288.64),
}
local WORDS = {
{ name = "Vermilion Birdblood", words = { "vermilion", "birdblood" } },
{ name = "Black Tortoise Bloodline", words = { "black tortoise", "tortoise" } },
}
local function BeastOf(name)
local l = string.lower(tostring(name or ""))
for _, b in ipairs(WORDS) do
for _, w in ipairs(b.words) do
if string.find(l, w, 1, true) then return b.name end
end
end
end
local function NearestIsland(pos)
local best, bd = nil, math.huge
for n, p in pairs(ISLANDS) do
local d = (Vector3.new(p.X, 0, p.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bd then best, bd = n, d end
end
return best
end
local function IslandPos(name)
if ISLANDS[name] then return ISLANDS[name] end
local sp = workspace:FindFirstChild("Spawnpoint")
local c = sp and sp:FindFirstChild(name)
local p = c and (c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart", true))
return p and p.Position or nil
end
local function ClearESP()
if SBE.bill then pcall(function() SBE.bill:Destroy() end) SBE.bill = nil end
if SBE.anchor then pcall(function() SBE.anchor:Destroy() end) SBE.anchor = nil end
end
local function ShowESP()
ClearESP()
if not (Config.SacredBeastESP and SBE.island) then return end
local pos = IslandPos(SBE.island)
if not pos then return end
local a = Instance.new("Part")
a.Name = "UzexSacredAnchor"
a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch = true, false, false, false
a.Transparency = 1
a.Size = Vector3.new(1, 1, 1)
a.Position = pos + Vector3.new(0, 40, 0)
a.Parent = workspace.CurrentCamera or workspace
local bill = Instance.new("BillboardGui")
bill.Name = "UzexSacredESP"
bill.AlwaysOnTop = true
bill.Size = UDim2.fromOffset(260, 50)
bill.MaxDistance = 1e6
bill.Adornee = a
local t = Instance.new("TextLabel")
t.BackgroundTransparency = 1
t.Size = UDim2.fromScale(1, 1)
t.Font = Enum.Font.GothamBold
t.TextSize = 16
t.TextStrokeTransparency = 0.2
t.TextColor3 = SBE.beast == "Vermilion Birdblood" and Color3.fromRGB(255, 120, 70)
or SBE.beast == "Black Tortoise Bloodline" and Color3.fromRGB(90, 220, 140)
or Color3.fromRGB(255, 220, 90)
t.Text = SBE.beast .. "\n" .. SBE.island
t.Parent = bill
pcall(function() bill.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not bill.Parent then bill.Parent = LocalPlayer:FindFirstChild("PlayerGui") end
SBE.bill, SBE.anchor = bill, a
end
-- Tìm Sacred Beast trên bản đồ (model có tên con thú), không hỏi NPC
local found = {}
local function Consider(d)
if not (d:IsA("Model") or d:IsA("BasePart")) then return end
local c = LocalPlayer.Character
if c and d:IsDescendantOf(c) then return end
if d:FindFirstAncestorOfClass("Tool") then return end
local beast = BeastOf(d.Name)
if not beast then return end
local m = d
if d:IsA("BasePart") and d.Parent and d.Parent:IsA("Model") and d.Parent ~= workspace then m = d.Parent end
found[m] = beast
end
-- chỉ quét bản đồ khi bật ESP (đỡ lag lúc không dùng)
local addConn = nil
local function StartWatch()
if addConn then return end
addConn = workspace.DescendantAdded:Connect(function(d) pcall(Consider, d) end)
task.spawn(function()
local list = workspace:GetDescendants()
for i, d in ipairs(list) do
pcall(Consider, d)
if i % 3000 == 0 then task.wait() end
end
end)
end
local function StopWatch()
if addConn then addConn:Disconnect() addConn = nil end
table.clear(found)
end
local function PosOf(o)
if o:IsA("BasePart") then return o.Position end
local ok, cf = pcall(function() return o:GetPivot() end)
return ok and cf.Position or nil
end
function SBE.Check()
local island, beast = nil, nil
for m, b in pairs(found) do
if m.Parent and m:IsDescendantOf(workspace) then
local p = PosOf(m)
if p then island, beast = NearestIsland(p), b break end
else
found[m] = nil
end
end
if island ~= SBE.island or beast ~= SBE.beast then
SBE.island, SBE.beast = island, beast
ShowESP()
if island then
pcall(function() Library:Notify({ Title = "Sacred Beast", Content = beast .. " đang ở " .. island .. "!", Duration = 6 }) end)
end
end
end
function SBE.Refresh() ShowESP() end
SBE.PosOf, SBE.NearestIsland = PosOf, NearestIsland
-- Tên đảo có trong một câu (chữ thường, có dấu cách ở hai đầu). Có từ 2 đảo trở lên thì coi như không biết
function SBE.IslandIn(text)
local hit
for name in pairs(ISLANDS) do
local word = string.lower(name):gsub(" isle$", "")
local found = string.find(text, " " .. word .. " isl", 1, true)
for _, before in ipairs({ " at ", " on ", " in ", " near ", " to " }) do
found = found or string.find(text, before .. word .. " ", 1, true)
end
if found then
if hit then return nil end
hit = name
end
end
return hit
end
-- Nhớ kết quả theo tên: bản đồ có hàng chục nghìn vật nhưng chỉ vài trăm tên khác nhau
function UzexFilter.ByName(fn)
local saved, count = {}, 0
return function(name)
local v = saved[name]
if v == nil then
v = fn(name) or false
count = count + 1
if count > 5000 then saved, count = {}, 1 end
saved[name] = v
end
return v
end
end
local beastOfName = UzexFilter.ByName(BeastOf)
local function IsBeast(d, beast)
if beastOfName(d.Name) ~= beast then return false end
if not (d:IsA("Model") or d:IsA("BasePart")) or d:FindFirstAncestorOfClass("Tool") then return false end
for _, plr in ipairs(Players:GetPlayers()) do
if plr.Character and (d == plr.Character or d:IsDescendantOf(plr.Character)) then return false end
end
return true
end
-- Tìm con thú để báo tên đảo lên feed. Cached: lấy kết quả đã tìm, Find: tìm thật (chạy nền, chia nhỏ)
local lastFound
function SBE.Cached(beast)
if lastFound and lastFound:IsDescendantOf(workspace) and beastOfName(lastFound.Name) == beast then return lastFound end
return nil
end
function SBE.Find(beast)
if SBE.Cached(beast) then return lastFound end
lastFound = nil
local n = 0
local function Look(list)
for _, d in ipairs(list) do
if IsBeast(d, beast) then
lastFound = d
return d
end
n = n + 1
if n % 3000 == 0 then task.wait() end
end
return nil
end
-- xem chỗ hay có trước, rồi mới tới cả bản đồ
local near = workspace:GetChildren()
for _, name in ipairs({ "NPC", "Boss", "BossSetUp", "God" }) do
local folder = workspace:FindFirstChild(name)
for _, d in ipairs(folder and folder:GetDescendants() or {}) do table.insert(near, d) end
end
return Look(near) or Look(workspace:GetDescendants())
end
UzexFilter.SacredESP = SBE
task.spawn(function()
while true do
pcall(function()
task.wait(2)
if Config.SacredBeastESP then
StartWatch()
pcall(SBE.Check)
elseif not Config.SacredBeastESP and (SBE.bill or addConn) then
ClearESP()
StopWatch()
SBE.island, SBE.beast = nil, nil
end
end)
end
end)
end
do
-- ===== Auto Join Wrathful Vajra (vé Wrathful Trial T1 -> T2 -> T3) =====
local WV = { lastStart = 0 }
function WV.GetTicket()
local items = PlayerData and PlayerData:FindFirstChild("Items")
if not items then return nil end
for tier = 1, 3 do
local name = "Wrathful Trial T" .. tier
local item = items:FindFirstChild(name)
if item then
local q = item
if not item:IsA("ValueBase") then q = item:FindFirstChild("Quantity") end
if not q or (tonumber(q.Value) or 0) > 0 then return name end
end
end
return nil
end
local function Busy(char)
if FishingGui and FishingGui.Visible then return true end
if BossFightBar and BossFightBar.Visible then return true end
if RhythmGui and RhythmGui.Visible then return true end
if char and char:GetAttribute("Phase2") == true then return true end
if UzexFilter.InTrial and UzexFilter.InTrial() then return true end
local wt = UzexFilter.WhiteTiger
if wt and wt.invoking then return true end
return false
end
local function Step()
if not Config.AutoVajra then return end
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hrp or (hum and hum.Health <= 0) then return end
if os.clock() - WV.lastStart < 8 then return end
local ticket = WV.GetTicket()
if not ticket or Busy(char) then return end
-- đang thả câu thì thu cần trước
if char:GetAttribute("Fishing") == true then
if Config.AutoBoss or Config.AutoSecretBoss then return end
pcall(function() FishingEvent:FireServer(hrp.CFrame) end)
task.wait(1)
return
end
WV.lastStart = os.clock()
local ok, reply = pcall(function()
return SafeInvoke(Events:WaitForChild("JoinTrial", 10), 8, ticket)
end)
if ok and type(reply) == "string" then
pcall(function() Library:Notify({ Title = "Wrathful Vajra", Content = reply, Duration = 6 }) end)
end
end
UzexFilter.WrathfulVajra = WV
task.spawn(function()
while task.wait(0.5) do
pcall(Step)
end
end)
end
do
local WT = { cooldownUntil = 0, pendingUntil = 0, invoking = false, fails = 0, lastMissing = 0, lastTry = 0 }
UzexFilter.WhiteTiger = WT
local function wLog(...)

end
local function Notify(text, dur)
pcall(function() Library:Notify({ Title = "White Tiger Trial", Content = text, Duration = dur or 3 }) end)
end
function WT.HasItem()
local pData = PlayerData
if not pData then return true end
local items = pData:FindFirstChild("Items")
if items then
local it = items:FindFirstChild("White Tiger Trial")
if it then
if it:IsA("ValueBase") then
if (tonumber(it.Value) or 0) > 0 then return true end
else
return true
end
end
end
local hotbar = pData:FindFirstChild("Hotbar")
if hotbar then
for _, child in ipairs(hotbar:GetChildren()) do
if child.Name == "White Tiger Trial" or (child:IsA("ValueBase") and tostring(child.Value) == "White Tiger Trial") then
local qty = child:FindFirstChild("Quantity")
if not qty or (tonumber(qty.Value) or 0) > 0 then return true end
end
end
end
local inv = pData:FindFirstChild("Inventory")
if inv then
for _, child in ipairs(inv:GetChildren()) do
if string.find(string.lower(child.Name), "white tiger trial", 1, true) then return true end
end
end
return items == nil
end
function WT.InTrial()
if LocalPlayer:GetAttribute("InTrial") == true then return true end
if workspace:FindFirstChild("TrialParkourLocal") or workspace:FindFirstChild("TrialLocal") then return true end
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local tp = pg and pg:FindFirstChild("TrialParkour")
local tpMain = tp and tp:FindFirstChild("Main")
if tpMain and tpMain.Visible then return true end
return false
end
UzexFilter.InTrial = WT.InTrial
local function ParseSeconds(lower)
local h, m, s = string.match(lower, "(%d+):(%d+):(%d+)")
if h then return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s) end
m, s = string.match(lower, "(%d+):(%d+)")
if m then return tonumber(m) * 60 + tonumber(s) end
local total, found = 0, false
for ns, u in string.gmatch(lower, "(%d+)%s*([hms])") do
found = true
local n = tonumber(ns)
if u == "h" then total = total + n * 3600 elseif u == "m" then total = total + n * 60 else total = total + n end
end
if found then return total end
local n = string.match(lower, "(%d+)%s*sec") or string.match(lower, "(%d+)")
return n and tonumber(n) or nil
end
function WT.CheckText(text)
if type(text) ~= "string" or text == "" then return end
local lower = string.lower(text)
if not (string.find(lower, "white tiger", 1, true) or string.find(lower, "whitetiger", 1, true) or string.find(lower, "trial", 1, true)) then return end
local now = os.clock()
if string.find(lower, "cooldown", 1, true) or string.find(lower, "again in", 1, true) then
local sec = ParseSeconds(lower)
if sec and sec > 0 and sec <= 3600 then
WT.cooldownUntil = now + sec
WT.fails = 0
WT.pendingUntil = 0
wLog("hồi chiêu", sec, "giây")
if Config.AutoWhiteTigerTrial then Notify("Đang hồi, thử lại sau " .. math.floor(sec) .. " giây.", 3) end
end
elseif string.find(lower, "busy", 1, true) or string.find(lower, "already", 1, true) then
WT.cooldownUntil = math.max(WT.cooldownUntil, now + 5)
WT.pendingUntil = 0
elseif string.find(lower, "don't have", 1, true) or string.find(lower, "do not have", 1, true) or string.find(lower, "don't own", 1, true)
or string.find(lower, "missing", 1, true) or string.find(lower, "need", 1, true) or string.find(lower, "require", 1, true) then
WT.cooldownUntil = math.max(WT.cooldownUntil, now + 15)
WT.pendingUntil = 0
if Config.AutoWhiteTigerTrial and now - WT.lastMissing > 12 then
WT.lastMissing = now
Notify("Bạn không có vé White Tiger Trial!", 3)
end
end
end
pcall(function()
local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
if not pg then return end
pg.DescendantAdded:Connect(function(d)
if d:IsA("TextLabel") then
pcall(WT.CheckText, d.Text)
d:GetPropertyChangedSignal("Text"):Connect(function() pcall(WT.CheckText, d.Text) end)
end
end)
end)
local function BusyWithBoss(char)
if FishingGui and FishingGui.Visible then return true end
if BossFightBar and BossFightBar.Visible then return true end
if RhythmGui and RhythmGui.Visible then return true end
if char and char:GetAttribute("Phase2") == true then return true end
return false
end
local function Step()
if not Config.AutoWhiteTigerTrial then return end
local now = os.clock()
if WT.invoking or now < WT.cooldownUntil or now < WT.pendingUntil then return end
if WT.InTrial() then
WT.fails = 0
return
end
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hrp or (hum and hum.Health <= 0) or BusyWithBoss(char) then return end
if not WT.HasItem() then
if now - WT.lastMissing > 12 then
WT.lastMissing = now
Notify("Bạn không có vé White Tiger Trial!", 3)
end
WT.cooldownUntil = now + 15
return
end
if WT.pendingUntil > 0 then
WT.pendingUntil = 0
WT.fails = WT.fails + 1
if WT.fails >= 3 then
WT.fails = 0
WT.cooldownUntil = now + 10
return
end
end
if char:GetAttribute("Fishing") == true then
if Config.AutoBoss or Config.AutoSecretBoss then return end
if char:GetAttribute("Type") ~= "Fishing Rod" then
pcall(function() SafeInvoke(ToggleHotbar, 5, "1") end)
else
pcall(function() FishingEvent:FireServer(hrp.CFrame) end)
end
return
end
if now - WT.lastTry < 0.5 then return end
WT.lastTry = now
WT.invoking = true
WT.pendingUntil = now + 3.5
wLog("đang vào White Tiger Trial")
task.spawn(function()
local ok, r1, r2, r3 = pcall(function()
return SafeInvoke(Events:WaitForChild("JoinTrial", 10), 8, "White Tiger Trial")
end)
WT.invoking = false
if ok then
for _, rv in ipairs({ r1, r2, r3 }) do
if type(rv) == "string" then
WT.CheckText(rv)
elseif type(rv) == "table" then
for _, sub in pairs(rv) do
if type(sub) == "string" then WT.CheckText(sub) end
end
end
end
else
wLog("lỗi vào trial:", r1)
end
end)
end
task.spawn(function()
while true do
pcall(function()
task.wait(0.5)
pcall(Step)
end)
end
end)
end
do
task.spawn(function()
local trialEvent = Events:FindFirstChild("TrialEvent") or Events:WaitForChild("TrialEvent")
if not trialEvent then
return
end
local parkourActive = false
local parkourPhase = ""
local parkourBoss = ""
local parkourToken = 0
local function getParkourPath(bossName)
local tb = workspace:FindFirstChild("TrialBoss")
local folder = tb and tb:FindFirstChild(bossName)
local pathFolder = folder and folder:FindFirstChild("Path")
if not pathFolder then
return nil
end
local list = {}
for _, child in ipairs(pathFolder:GetChildren()) do
local idx = tonumber(child.Name)
if idx and child:IsA("BasePart") then
table.insert(list, { Index = idx, Pos = child.Position, Part = child })
end
end
table.sort(list, function(a, b)
return a.Index < b.Index
end)
if #list < 2 then
return nil
end
local floorRay = RaycastParams.new()
floorRay.FilterType = Enum.RaycastFilterType.Exclude
local ex = { pathFolder }
if LocalPlayer.Character then
table.insert(ex, LocalPlayer.Character)
end
local localFolder = workspace:FindFirstChild("TrialParkourLocal")
if localFolder then
table.insert(ex, localFolder)
end
floorRay.FilterDescendantsInstances = ex
for _, wp in ipairs(list) do
local hit = workspace:Raycast(wp.Pos + Vector3.new(0, 3, 0), Vector3.new(0, -18, 0), floorRay)
if hit and hit.Instance.CanCollide and hit.Position.Y <= wp.Pos.Y + 0.5 then
wp.FloorY = hit.Position.Y
else
wp.FloorY = wp.Pos.Y - 3
end
end
return list
end
local function runParkour(bossName, tok)
local path = getParkourPath(bossName)
if not path then
return
end
local tb = workspace:FindFirstChild("TrialBoss")
local bossFolder = tb and tb:FindFirstChild(bossName)
local pathFolder = bossFolder and bossFolder:FindFirstChild("Path")
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local idx = 1
local runT0 = os.clock()
local origSpeed = nil
local suffix = {}
suffix[#path] = 0
for i = #path - 1, 1, -1 do
local a, b = path[i].Pos, path[i + 1].Pos
suffix[i] = suffix[i + 1] + Vector3.new(b.X - a.X, 0, b.Z - a.Z).Magnitude
end
local lastJump = 0
local steerSign = 0
local steerUntil = 0
local airPad = nil
local padConn = nil
local startPos = nil
local startFloorY = nil
local airRatchetY = nil
local lastRatchetIdx = 1
-- ===== Animation sprint lấy từ data game =====
local Sprint = { track = nil, conn = nil, animScript = nil, id = nil }
local function FindSprintAnimId(char)
local found, from = nil, nil
local runFallback = nil
local function check(inst)
if found then return end
local n = string.lower(inst.Name)
if inst:IsA("Animation") and inst.AnimationId ~= "" and string.find(n, "sprint", 1, true) then
found, from = inst.AnimationId, inst:GetFullName()
return
end
if not runFallback and inst:IsA("Animation") and inst.AnimationId ~= "" and (n == "run" or n == "running" or n == "runanim" or string.find(n, "run", 1, true) == 1) then
runFallback = inst.AnimationId
end
if inst:IsA("StringValue") and string.find(n, "sprint", 1, true) and string.find(inst.Value, "%d") then
found, from = inst.Value, inst:GetFullName()
return
end
for k, v in pairs(inst:GetAttributes()) do
if type(v) == "string" and string.find(string.lower(k), "sprint", 1, true) and string.find(v, "%d") then
found, from = v, inst:GetFullName() .. "@" .. k
return
end
end
end
local roots = { ReplicatedStorage, game:GetService("ReplicatedFirst"), game:GetService("StarterPlayer"), LocalPlayer:FindFirstChild("PlayerScripts"), char }
for _, root in ipairs(roots) do
if found then break end
if root then
pcall(function()
for _, d in ipairs(root:GetDescendants()) do
check(d)
if found then break end
end
end)
end
end
found = found or runFallback
if found and not string.find(found, "rbxassetid://", 1, true) and not string.find(found, "http", 1, true) then
found = "rbxassetid://" .. string.match(found, "%d+")
end
return found
end
local function StartSprintAnim(char, hum)
if Sprint.track then return end
local animator = hum:FindFirstChildOfClass("Animator")
if not animator then return end
if Sprint.id == nil then Sprint.id = FindSprintAnimId(char) or false end
if not Sprint.id then return end
local anim = Instance.new("Animation")
anim.AnimationId = Sprint.id
local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
if not ok or not tr then return end
-- tắt Animate gốc để không có animation nào chen vào
local a = char:FindFirstChild("Animate")
if a then pcall(function() a.Disabled = true end) Sprint.animScript = a end
for _, t in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0.1) end) end
tr.Looped = true
tr.Priority = Enum.AnimationPriority.Action4
tr:Play(0.15)
Sprint.track = tr
Sprint.conn = animator.AnimationPlayed:Connect(function(t)
if t ~= Sprint.track then pcall(function() t:Stop(0) end) end
end)
end
local function StopSprintAnim()
if Sprint.conn then pcall(function() Sprint.conn:Disconnect() end) Sprint.conn = nil end
if Sprint.track then pcall(function() Sprint.track:Stop(0.2) end) Sprint.track = nil end
if Sprint.animScript then pcall(function() Sprint.animScript.Disabled = false end) Sprint.animScript = nil end
end
local function destroyAirPad()
if padConn then
pcall(function()
padConn:Disconnect()
end)
padConn = nil
end
if airPad then
pcall(function()
airPad:Destroy()
end)
airPad = nil
end
end
local function ensureAirPad()
if airPad and airPad.Parent then
return airPad
end
local p = Instance.new("Part")
p.Name = "TrialStepPad"
p.Size = Vector3.new(18, 0.5, 18)
p.Transparency = 1
p.CastShadow = false
p.Anchored = true
p.CanCollide = true
p.CanTouch = false
p.CanQuery = false
p.Parent = workspace:FindFirstChild("TrialParkourLocal") or workspace
airPad = p
return p
end
local function updateAirPad()
if not parkourActive or tok ~= parkourToken or parkourPhase ~= "Run" or not Config.AutoMiniGame then
if airPad then
airPad.CanCollide = false
end
return
end
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (char and hrp and hum and hum.Health > 0) then
return
end
local footOffset = (hum.RigType == Enum.HumanoidRigType.R6) and (hrp.Size.Y * 0.5 + 2) or (hum.HipHeight + hrp.Size.Y * 0.5)
local footY = hrp.Position.Y - footOffset
if not startPos then
startPos = hrp.Position
startFloorY = footY
end
local curIdx = math.clamp(idx, 1, #path)
if curIdx ~= lastRatchetIdx then
lastRatchetIdx = curIdx
airRatchetY = nil
end
local p0 = curIdx > 1 and path[curIdx - 1].Pos or startPos
local f0 = curIdx > 1 and path[curIdx - 1].FloorY or startFloorY
local p1 = path[curIdx].Pos
local f1 = path[curIdx].FloorY
local segVec = Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z)
local segLenSq = segVec:Dot(segVec)
local t = 0
if segLenSq > 0.01 then
t = math.clamp(Vector3.new(hrp.Position.X - p0.X, 0, hrp.Position.Z - p0.Z):Dot(segVec) / segLenSq, 0, 1)
end
local segFloorY = f0 + (f1 - f0) * t
local downHit = workspace:Raycast(hrp.Position, Vector3.new(0, -(footOffset + 4), 0), rayParams)
local hasRealGround = downHit and downHit.Instance.CanCollide and downHit.Position.Y >= math.min(f0, f1) - 1.5 and downHit.Position.Y <= hrp.Position.Y - 1
local desiredTopY
if hasRealGround then
airRatchetY = nil
desiredTopY = downHit.Position.Y - 0.12
else
if f1 > f0 then
airRatchetY = math.max(airRatchetY or f0, math.min(footY, f1))
desiredTopY = math.max(segFloorY, airRatchetY) - 0.05
if desiredTopY > footY + 0.35 then
desiredTopY = footY + 0.35
end
else
desiredTopY = segFloorY - 0.05
end
end
local pad = ensureAirPad()
pad.CanCollide = true
pad.CFrame = CFrame.new(hrp.Position.X, desiredTopY - pad.Size.Y * 0.5, hrp.Position.Z)
end
padConn = RunService.Heartbeat:Connect(updateAirPad)
while parkourActive and tok == parkourToken and parkourPhase == "Run" and idx <= #path do
if Config.AutoMiniGame then
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if char and hrp and hum and hum.Health > 0 then
local exclude = { char }
if pathFolder then
table.insert(exclude, pathFolder)
end
local localFolder = workspace:FindFirstChild("TrialParkourLocal")
if localFolder then
table.insert(exclude, localFolder)
end
if airPad then
table.insert(exclude, airPad)
end
rayParams.FilterDescendantsInstances = exclude
updateAirPad()
pcall(StartSprintAnim, char, hum)
while idx < #path do
local p = path[idx].Pos
local flat = Vector3.new(p.X - hrp.Position.X, 0, p.Z - hrp.Position.Z).Magnitude
if flat <= 4.5 and math.abs(p.Y - hrp.Position.Y) <= 10 then
idx = idx + 1
else
break
end
end
local target = path[idx].Pos
local moveTarget = target
local dir = Vector3.new(target.X - hrp.Position.X, 0, target.Z - hrp.Position.Z)
local flatDist = dir.Magnitude
if not origSpeed then origSpeed = hum.WalkSpeed end
local goal = tonumber(Config.TigerFinishTime) or 85
local timeLeft = math.max(1, goal - (os.clock() - runT0))
local remain = flatDist + (suffix[idx] or 0)
hum.WalkSpeed = math.clamp(remain / timeLeft, 10, 60)
if flatDist > 0.4 then
local unit = dir.Unit
local rightVec = Vector3.new(-unit.Z, 0, unit.X)
local now = os.clock()
local function isBlockedAt(origin, castDir, dist)
local h1 = workspace:Raycast(origin - Vector3.new(0, 1.5, 0), castDir * dist, rayParams)
if h1 and h1.Instance.CanCollide then
return true
end
local h2 = workspace:Raycast(origin, castDir * dist, rayParams)
if h2 and h2.Instance.CanCollide then
return true
end
return false
end
local blocked = isBlockedAt(hrp.Position, unit, 8)
or isBlockedAt(hrp.Position + rightVec * 1.2, unit, 6.5)
or isBlockedAt(hrp.Position - rightVec * 1.2, unit, 6.5)
local steered = false
if blocked or now < steerUntil then
local order = steerSign ~= 0 and { steerSign, -steerSign } or { -1, 1 }
local bestSide = nil
local chosenSign = 0
for _, requireRealGround in ipairs({ true, false }) do
for _, sign in ipairs(order) do
for _, width in ipairs({ 4.5, 7 }) do
local sideOffset = rightVec * (sign * width)
local sidePos = hrp.Position + sideOffset
local sideGround = not requireRealGround or workspace:Raycast(sidePos + Vector3.new(0, 1, 0), Vector3.new(0, -8, 0), rayParams) ~= nil
local sideBlocked = isBlockedAt(hrp.Position, rightVec * sign, width)
local fwdBlocked = isBlockedAt(sidePos, unit, 6)
if sideGround and not sideBlocked and not fwdBlocked then
bestSide = sidePos + unit * 6
chosenSign = sign
break
end
end
if bestSide then
break
end
end
if bestSide then
break
end
end
if bestSide then
moveTarget = bestSide
steered = true
if blocked then
steerSign = chosenSign
steerUntil = now + 0.35
end
else
steerUntil = 0
end
end
hum:MoveTo(moveTarget)
local moveDir = Vector3.new(moveTarget.X - hrp.Position.X, 0, moveTarget.Z - hrp.Position.Z)
local moveUnit = moveDir.Magnitude > 0.2 and moveDir.Unit or unit
local grounded = hum.FloorMaterial ~= Enum.Material.Air
if grounded and now - lastJump >= 0.3 then
local shouldJump = false
local vel = hrp.AssemblyLinearVelocity
local horizSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
local edgeDist = math.clamp(horizSpeed * 0.14, 1.8, 3.2)
local edgeRay = workspace:Raycast(hrp.Position + moveUnit * edgeDist + Vector3.new(0, 0.5, 0), Vector3.new(0, -8, 0), rayParams)
if not edgeRay then
shouldJump = true
end
if not shouldJump and blocked and not steered and isBlockedAt(hrp.Position, unit, 3.5) then
shouldJump = true
end
if not shouldJump and target.Y - hrp.Position.Y > 2.2 and flatDist <= 10 then
shouldJump = true
end
if shouldJump then
lastJump = now
hum.Jump = true
hum:ChangeState(Enum.HumanoidStateType.Jumping)
end
end
else
hum:MoveTo(moveTarget)
end
end
else
if airPad then
airPad.CanCollide = false
end
end
task.wait(0.02)
end
destroyAirPad()
StopSprintAnim()
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hrp and hum then
hum:MoveTo(hrp.Position)
if origSpeed then hum.WalkSpeed = origSpeed end
end
end
trialEvent.OnClientEvent:Connect(function(kind, data)
if kind == "Start" then
if type(data) == "table" and data.Mode == "Parkour" then
parkourActive = true
parkourPhase = "Start"
parkourBoss = tostring(data.Boss or "White Tiger")
parkourToken = parkourToken + 1
else
parkourActive = false
parkourToken = parkourToken + 1
end
return
end
if kind == "End" or kind == "Over" or kind == "Result" then
if parkourActive then
parkourActive = false
parkourPhase = kind
parkourToken = parkourToken + 1
end
return
end
if parkourActive and kind == "Phase" and type(data) == "table" then
parkourPhase = tostring(data.Name or "")
if parkourPhase == "Run" then
parkourToken = parkourToken + 1
local tok = parkourToken
local bName = parkourBoss
task.spawn(runParkour, bName, tok)
end
end
end)
end)
end
local GetModelPart, FindBossTarget, GetButtonLabelText, FindBossMenuFrame, CheckBossStatusOnToggle, clearPlayerESP
do
function GetModelPart(obj)
if not obj then return nil end
if obj:IsA("BasePart") then return obj end
if obj:IsA("Model") then
return obj:FindFirstChild("HumanoidRootPart")
or obj:FindFirstChild("Head")
or obj.PrimaryPart
or obj:FindFirstChildWhichIsA("BasePart", true)
end
return obj:FindFirstChildWhichIsA("BasePart", true)
end
local function IsSecretBossEntity(obj)
if not obj then return false end
if obj:GetAttribute("Secret") == true or obj:GetAttribute("Rarity") == "Secret" then
return true
end
local rawName = tostring(obj:GetAttribute("Name") or obj:GetAttribute("FishName") or obj.Name)
local lowerName = string.lower(rawName)
if string.find(lowerName, "secret") or string.find(lowerName, "long diaohai") or string.find(lowerName, "longdiaohai") or string.find(lowerName, "diaohai") or string.find(lowerName, "wuzhi") then
return true
end
local inv = Info:FindFirstChild("Inventory")
local mod = inv and inv:FindFirstChild(rawName)
local data = GetModuleData(mod)
if data and (data.Secret == true or data.Rarity == "Secret" or (data.Boss == true and (tonumber(data.Chance) or 100) <= 1)) then
return true
end
return false
end
local function UzexCleanName(name)
name = tostring(name or "")
name = string.gsub(name, "<[^>]+>", "")
name = string.gsub(name, "%s*[xX]%s*%d+$", "")
name = string.gsub(name, "^%s+", "")
name = string.gsub(name, "%s+$", "")
return name
end
local function UzexFishData(name)
local key = string.lower(name)
if key == "" then return nil end
local cached = UzexFilter.Cache[key]
if cached ~= nil then return cached or nil end
local inv = Info:FindFirstChild("Inventory")
local mod = inv and inv:FindFirstChild(name)
if not mod and inv then
for _, child in ipairs(inv:GetChildren()) do
if string.lower(child.Name) == key then
mod = child
break
end
end
end
local data = mod and GetModuleData(mod) or nil
UzexFilter.Cache[key] = data or false
return data
end
function UzexFilter.SecretSet()
local now = os.clock()
if UzexFilter.SecretSetData and now - (UzexFilter.SecretSetAt or 0) < 30 then
return UzexFilter.SecretSetData
end
local set = {}
pcall(function()
local mod = Info:FindFirstChild("FishingAreaRarity")
local data = mod and require(mod)
local list = type(data) == "table" and data["Secret Boss"]
if type(list) == "table" then
for key, value in pairs(list) do
if type(key) == "string" then set[string.lower(key)] = true end
if type(value) == "string" then set[string.lower(value)] = true end
end
end
end)
UzexFilter.SecretSetData = set
UzexFilter.SecretSetAt = now
return set
end
function UzexFilter.Classify()
local isBoss, isSecret, shown, known = false, false, "", false
pcall(function()
local names = {}
local fishId = LocalPlayer:GetAttribute("FishID")
local fishObj = (fishId and FishesFolder) and FishesFolder:FindFirstChild(tostring(fishId)) or nil
if fishObj then
table.insert(names, fishObj.Name)
for k, v in pairs(fishObj:GetAttributes()) do
local lk = string.lower(tostring(k))
if type(v) == "string" then
table.insert(names, v)
if lk == "rarity" then
local lv = string.lower(v)
if lv == "secret" then isSecret = true end
if lv == "boss" then isBoss = true end
end
elseif v == true then
if lk == "boss" or lk == "isboss" then isBoss = true end
if lk == "secret" or lk == "issecret" then isSecret = true end
end
end
end
local pb = FishingGui and FishingGui:FindFirstChild("ProgressionBar")
if pb then
for _, d in ipairs(pb:GetDescendants()) do
if d:IsA("TextLabel") and d.Text ~= "" then
table.insert(names, d.Text)
end
end
end
for _, raw in ipairs(names) do
local clean = UzexCleanName(raw)
if clean ~= "" then
if shown == "" then shown = clean end
local data = UzexFishData(clean)
if data then
shown = clean
known = true
if data.Boss == true then isBoss = true end
if data.Secret == true or data.SecretBoss == true or data.Rarity == "Secret" then
isSecret = true
end
if data.SpecialBoss == true then isBoss = true end
if type(data.Rarity) == "string" and string.lower(data.Rarity) == "boss" then
isBoss = true
end
end
local lower = string.lower(clean)
if string.find(lower, "vermilion", 1, true) or string.find(lower, "birdblood", 1, true)
or string.find(lower, "black tortoise", 1, true) then
isBoss = true
known = true
end
if UzexFilter.SecretSet()[lower] then
isSecret = true
known = true
end
if string.find(lower, "secret", 1, true) or string.find(lower, "diaohai", 1, true)
or string.find(lower, "wuzhi", 1, true) then
isSecret = true
end
end
end
end)
return isBoss, isSecret, shown, known
end
function UzexFilter.HoldingRod()
local c = LocalPlayer.Character
return c ~= nil and c:GetAttribute("Type") == "Fishing Rod"
end
UzexFilter.EquipLock = false
UzexFilter.LastToggle = 0
function UzexFilter.EquipRod(force, reason)
if UzexFilter.HoldingRod() then return true end
if UzexFilter.EquipLock then return false end
if UzexFilter.Busy and not force then return false end
print("[Uzex] EquipRod requested by: " .. tostring(reason or "unknown"))
UzexFilter.EquipLock = true
local ok = false
for _ = 1, 3 do
if UzexFilter.HoldingRod() then ok = true break end
local gap = 1.2 - (os.clock() - UzexFilter.LastToggle)
if gap > 0 then task.wait(gap) end
if UzexFilter.HoldingRod() then ok = true break end
UzexFilter.LastToggle = os.clock()
pcall(function()
SafeInvoke(ToggleHotbar, 5, "1")
end)
local w = 0
while not UzexFilter.HoldingRod() and w < 1.0 do
task.wait(0.05)
w = w + 0.05
end
if UzexFilter.HoldingRod() then ok = true break end
end
if not ok then
local c = LocalPlayer.Character
print("[Uzex] could not equip the rod, Type=" .. tostring(c and c:GetAttribute("Type")))
end
UzexFilter.EquipLock = false
return ok
end
function UzexFilter.Recycle()
if UzexFilter.Busy then return end
UzexFilter.Busy = true
UzexFilter.NeedRod = true
task.spawn(function()
local function toggle()
UzexFilter.LastToggle = os.clock()
pcall(function()
SafeInvoke(ToggleHotbar, 5, "1")
end)
end
local function waitFor(state, maxTime)
local t = 0
while UzexFilter.HoldingRod() ~= state and t < maxTime do
task.wait(0.01)
t = t + 0.01
end
return UzexFilter.HoldingRod() == state
end
if UzexFilter.HoldingRod() then
toggle()
waitFor(false, 0.6)
end
UzexFilter.EquipRod(true, "Recycle (Tự động câu cá Boss)")
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if char and hrp and UzexFilter.HoldingRod() then
local t = 0
while char:GetAttribute("Fishing") and t < 0.4 do
task.wait(0.01)
t = t + 0.01
end
if UzexFilter.HoldingRod() and not char:GetAttribute("Fishing") then
pcall(function()
FishingEvent:FireServer(hrp.CFrame)
end)
end
end
if UzexFilter.HoldingRod() then
UzexFilter.NeedRod = false
end
UzexFilter.Busy = false
end)
end
local function IsLongDiaoHaiName(obj)
local raw = string.lower(tostring(obj:GetAttribute("Name") or obj:GetAttribute("FishName") or obj.Name))
raw = string.gsub(raw, "%s+", "")
return string.find(raw, "diaohai", 1, true) ~= nil or string.find(raw, "longdiao", 1, true) ~= nil
end
local bossMissUntil = { [true] = 0, [false] = 0 }
local FindBossTargetRaw
function FindBossTarget(wantSecret)
local k = wantSecret and true or false
-- không thấy boss thì 1 giây sau mới quét lại (đỡ giật khi bật Auto Boss)
if os.clock() < bossMissUntil[k] then return nil, nil end
local o, p = FindBossTargetRaw(wantSecret)
if not o then bossMissUntil[k] = os.clock() + 1 end
return o, p
end
function FindBossTargetRaw(wantSecret)
local npcFolder = workspace:FindFirstChild("NPC")
local bossFolder = npcFolder and npcFolder:FindFirstChild("Boss")
if not wantSecret then
if bossFolder then
for _, boss in ipairs(bossFolder:GetChildren()) do
local part = GetModelPart(boss)
if part and not IsSecretBossEntity(boss) and not IsLongDiaoHaiName(boss) then
return boss, part
end
end
end
local wsBoss = workspace:FindFirstChild("Boss") or workspace:FindFirstChild("BossZone")
if wsBoss then
local part = GetModelPart(wsBoss)
if part then
return wsBoss, part
end
end
return nil, nil
end
local containers = {}
if bossFolder then table.insert(containers, bossFolder) end
if npcFolder then
local god = npcFolder:FindFirstChild("God")
if god then table.insert(containers, god) end
end
for _, n in ipairs({"God", "BossSetUp"}) do
local f = workspace:FindFirstChild(n)
if f then table.insert(containers, f) end
end
for _, c in ipairs(containers) do
for _, boss in ipairs(c:GetChildren()) do
if IsLongDiaoHaiName(boss) or IsSecretBossEntity(boss) then
local part = GetModelPart(boss)
if part then
return boss, part
end
end
end
end
for _, n in ipairs({"NPC", "God", "BossSetUp"}) do
local f = workspace:FindFirstChild(n)
if f then
for _, d in ipairs(f:GetDescendants()) do
if d:IsA("Model") and IsLongDiaoHaiName(d) then
local part = GetModelPart(d)
if part then
return d, part
end
end
end
end
end
return nil, nil
end
local BossFarmPositions = {
Enzo = CFrame.new(-114.81, 9.28, 1356.67, 0.05, -0.00, -1.00, -0.00, 1.00, -0.00, 1.00, 0.00, 0.05),
LongDiaoHai = CFrame.new(-2873.62, 32.17, 1337.38, -0.09, 0.00, -1.00, 0.00, 1.00, 0.00, 1.00, -0.00, -0.09)
}
local function GetBossFarmCFrame(wantSecret)
return wantSecret and BossFarmPositions.LongDiaoHai or BossFarmPositions.Enzo
end
local lastBossActionTick = 0
function GetButtonLabelText(obj)
if not obj then return "" end
if obj:IsA("TextButton") or obj:IsA("TextLabel") then
if obj.Text and obj.Text ~= "" then
return obj.Text
end
end
local lbl = obj:FindFirstChild("Title") or obj:FindFirstChild("TextLabel") or obj:FindFirstChildWhichIsA("TextLabel", true)
if lbl and lbl.Text then
return lbl.Text
end
return ""
end
local function TriggerGuiButton(btn)
if not btn then return false end
if not btn:IsA("GuiButton") then
btn = btn:FindFirstChildWhichIsA("GuiButton", true) or (btn.Parent and btn.Parent:IsA("GuiButton") and btn.Parent) or nil
if not btn then return false end
end
local triggered = false
pcall(function()
if btn.AbsolutePosition and btn.AbsoluteSize then
local pos = btn.AbsolutePosition + (btn.AbsoluteSize / 2)
VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
task.wait(0.02)
VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
triggered = true
end
end)
local sigNames = {"MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up"}
if getconnections then
for _, sName in ipairs(sigNames) do
local okSig, sig = pcall(function() return btn[sName] end)
if okSig and sig then
pcall(function()
for _, conn in pairs(getconnections(sig)) do
if conn.Function then
task.spawn(conn.Function)
triggered = true
elseif conn.Fire then
conn:Fire()
triggered = true
end
end
end)
end
end
end
if firesignal then
for _, sName in ipairs(sigNames) do
pcall(function()
firesignal(btn[sName])
triggered = true
end)
end
end
return triggered
end
function FindBossMenuFrame()
if not MainGui then return nil end
local menu = MainGui:FindFirstChild("Menu")
if not menu then return nil end
for _, name in ipairs({"BossFight", "Boss", "BossMenu", "Raid", "SecretBoss"}) do
local f = menu:FindFirstChild(name)
if f and f:IsA("GuiObject") then
return f
end
end
for _, child in ipairs(menu:GetChildren()) do
if child:IsA("Frame") and child.Name ~= "Info" and child.Name ~= "Black" and child.Name ~= "Dialogue" then
local title = child:FindFirstChild("Title")
if title and title:IsA("TextLabel") and string.find(string.lower(title.Text), "boss") then
return child
end
if child:FindFirstChild("Normal", true) and child:FindFirstChild("Hard", true) and child:FindFirstChild("Nightmare", true) then
return child
end
end
end
return nil
end
local bossSummoned = false
local bossSummonTick = 0
local function CloseBossMenuFrame(bossFrame)
if not bossFrame or not bossFrame.Visible then return end
local closed = false
for _, desc in ipairs(bossFrame:GetDescendants()) do
if desc:IsA("GuiButton") and desc.Visible then
local bName = string.lower(desc.Name)
local bTxt = string.lower(GetButtonLabelText(desc))
local pName = desc.Parent and string.lower(desc.Parent.Name) or ""
if bName == "close" or bTxt == "x" or pName == "close" then
if TriggerGuiButton(desc) then
closed = true
break
end
end
end
end
if not closed then
pcall(function()
bossFrame.Visible = false
end)
end
end
function CheckBossStatusOnToggle(wantSecret)
bossSummoned = false
bossSummonTick = 0
local rodVal = PlayerData and PlayerData:FindFirstChild("FishingRod")
if not rodVal or rodVal.Value == "" then
return
end
local bossObj = FindBossTarget(wantSecret)
if not bossObj then
return
end
local hrp = cachedHrp or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
local targetCF = GetBossFarmCFrame(wantSecret)
if hrp and targetCF then
hrp.CFrame = targetCF
end
local char = cachedChar or LocalPlayer.Character
if char and char:GetAttribute("Type") ~= "Fishing Rod" then
pcall(function()
SafeInvoke(ToggleHotbar, 5, "1")
end)
end
end
local function FireGuiSignal(btn)
if not btn then return false end
if not btn:IsA("GuiButton") then
btn = btn:FindFirstChildWhichIsA("GuiButton", true) or (btn.Parent and btn.Parent:IsA("GuiButton") and btn.Parent) or nil
if not btn then return false end
end
local triggered = false
local sigNames = {"MouseButton1Click", "Activated"}
if firesignal then
for _, sName in ipairs(sigNames) do
pcall(function()
firesignal(btn[sName])
triggered = true
end)
end
end
if getconnections then
for _, sName in ipairs(sigNames) do
local okSig, sig = pcall(function() return btn[sName] end)
if okSig and sig then
pcall(function()
for _, conn in pairs(getconnections(sig)) do
if conn.Function then
task.spawn(conn.Function)
triggered = true
elseif conn.Fire then
conn:Fire()
triggered = true
end
end
end)
end
end
end
return triggered
end
local function ClickBossModeAndStart(bossFrame, bossName, mode, wantSecret)
local targetMode = mode or "Normal"
local selectContainer = bossFrame:FindFirstChild("Select", true)
local btnContainer = (selectContainer and selectContainer:FindFirstChild("button")) or selectContainer or bossFrame
local modeBtn = nil
if btnContainer then
modeBtn = btnContainer:FindFirstChild(targetMode)
if not modeBtn then
for _, child in ipairs(btnContainer:GetChildren()) do
if child:IsA("GuiButton") and string.lower(child.Name) == string.lower(targetMode) then
modeBtn = child
break
end
end
end
end
if not modeBtn then
for _, desc in ipairs(bossFrame:GetDescendants()) do
if desc:IsA("GuiButton") then
local dName = string.lower(desc.Name)
local dText = string.lower(GetButtonLabelText(desc))
if dName == string.lower(targetMode) or dText == string.lower(targetMode) then
modeBtn = desc
break
end
end
end
end
if modeBtn then
FireGuiSignal(modeBtn)
task.wait(0.6)
end
local fightBtn = bossFrame:FindFirstChild("Fight", true)
if not fightBtn then
for _, desc in ipairs(bossFrame:GetDescendants()) do
if desc:IsA("GuiButton") then
local dName = string.lower(desc.Name)
local dText = string.lower(GetButtonLabelText(desc))
if dName == "fight" or dText == "fight" or string.find(dName, "fight") or string.find(dText, "fight") then
fightBtn = desc
break
end
end
end
end
if fightBtn then
FireGuiSignal(fightBtn)
end
local remotes = {}
local function collectRemotes(folder)
if not folder then return end
for _, child in ipairs(folder:GetChildren()) do
if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
table.insert(remotes, child)
end
end
end
collectRemotes(Events)
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
collectRemotes(RemotesFolder)
local targetNames = {
["bossfight"] = true,
["startbossfight"] = true,
["startboss"] = true,
["boss"] = true,
["challengeboss"] = true,
["fightboss"] = true,
["choosedialogueoption"] = true
}
for _, ev in ipairs(remotes) do
local lowerName = string.lower(ev.Name)
if targetNames[lowerName] or string.find(lowerName, "boss") then
pcall(function()
if ev:IsA("RemoteEvent") then
ev:FireServer(targetMode)
elseif ev:IsA("RemoteFunction") then
SafeInvoke(ev, 5, targetMode)
end
end)
end
end
task.wait(0.25)
if FishingGui and FishingGui.Visible then
bossSummoned = true
bossSummonTick = os.clock()
if bossFrame then
CloseBossMenuFrame(bossFrame)
end
return true
end
return false
end
do
local repEv = Events:FindFirstChild("ReplicateFishCaught")
if repEv and repEv:IsA("RemoteEvent") then
repEv.OnClientEvent:Connect(function(charModel, fishName)
if charModel == LocalPlayer.Character then
bossSummoned = false
bossSummonTick = 0
end
end)
end
end
local trackingBossFight = false
local function MonitorBossMinigame()
if trackingBossFight then return end
local fishId = LocalPlayer:GetAttribute("FishID")
local fishesFolder = workspace:FindFirstChild("Fishes")
local fishObj = (fishId and fishesFolder) and fishesFolder:FindFirstChild(tostring(fishId)) or nil
if not fishObj then return end
trackingBossFight = true
task.spawn(function()
while fishObj.Parent and (FishingGui and FishingGui.Visible) do
bossSummonTick = os.clock()
task.wait(0.1)
end
task.wait(0.35)
bossSummoned = false
bossSummonTick = 0
trackingBossFight = false
end)
end
local function StepAutoBoss(char, isMinigame)
if isMinigame then
bossSummoned = true
bossSummonTick = os.clock()
MonitorBossMinigame()
return
end
if UzexFilter and UzexFilter.InTrial and UzexFilter.InTrial() then return end
local now = os.clock()
if now - lastBossActionTick < 0.8 then return end
lastBossActionTick = now
if bossSummoned and (now - bossSummonTick > 45) then
bossSummoned = false
end
local wantSecret = Config.AutoSecretBoss
local rodVal = PlayerData and PlayerData:FindFirstChild("FishingRod")
if not rodVal or rodVal.Value == "" then
return
end
local bossObj, bossPart = FindBossTarget(wantSecret)
local targetCF = GetBossFarmCFrame(wantSecret)
if not bossObj and not targetCF then
return
end
local hrp = cachedHrp or (char and char:FindFirstChild("HumanoidRootPart"))
local bossName = bossObj and (bossObj:GetAttribute("Name") or bossObj.Name) or (wantSecret and "Long DiaoHai" or "Enzo")
if hrp then
if targetCF then
if (hrp.Position - targetCF.Position).Magnitude > 5 then
hrp.CFrame = targetCF
end
elseif bossPart then
local dist = (hrp.Position - bossPart.Position).Magnitude
if dist > 12 then
hrp.CFrame = bossPart.CFrame * CFrame.new(0, 3, -5)
end
end
end
if char and char:GetAttribute("Type") ~= "Fishing Rod" then
pcall(function()
SafeInvoke(ToggleHotbar, 5, "1")
end)
end
local bossFrame = FindBossMenuFrame()
if not bossSummoned then
if bossPart and hrp then
local prompt = bossObj and bossObj:FindFirstChildWhichIsA("ProximityPrompt", true)
if not prompt and bossPart then
prompt = bossPart:FindFirstChildWhichIsA("ProximityPrompt", true)
end
if prompt and fireproximityprompt then
pcall(function()
fireproximityprompt(prompt)
end)
end
end
if bossFrame and bossFrame.Visible then
ClickBossModeAndStart(bossFrame, bossName, Config.BossMode, wantSecret)
end
if MainGui and not bossSummoned then
local menu = MainGui:FindFirstChild("Menu")
local dialogue = menu and menu:FindFirstChild("Dialogue")
if dialogue and dialogue.Visible then
local btnFrame = dialogue:FindFirstChild("ButtonFrame")
if btnFrame then
local chosenBtn = nil
local modeLower = string.lower(Config.BossMode or "Normal")
for _, btn in ipairs(btnFrame:GetChildren()) do
if btn:IsA("TextButton") and btn.Name ~= "Template" and btn.Visible then
local title = btn:FindFirstChild("Title")
local txt = title and string.lower(title.Text) or ""
if string.find(txt, modeLower) then
chosenBtn = btn
break
elseif not chosenBtn and not string.find(txt, "close") and not string.find(txt, "cancel") and not string.find(txt, "nevermind") and not string.find(txt, "leave") then
chosenBtn = btn
end
end
end
if chosenBtn then
TriggerGuiButton(chosenBtn)
end
end
end
end
else
if bossFrame and bossFrame.Visible then
CloseBossMenuFrame(bossFrame)
end
if char and char:GetAttribute("Type") ~= "Fishing Rod" then
pcall(function()
SafeInvoke(ToggleHotbar, 5, "1")
end)
elseif char and not char:GetAttribute("Fishing") then
local castHrp = cachedHrp or char:FindFirstChild("HumanoidRootPart")
if castHrp then
pcall(function()
FishingEvent:FireServer(castHrp.CFrame)
end)
end
end
end
end
do
local SecretFarmAllowed
local SecretFarm = {
CurrentTarget = nil,
CurrentToken = nil,
CurrentRunId = 0,
HasHooked = false,
PendingCancel = false,
LastCast = 0,
LastCancel = 0,
LastFastCancel = 0,
LastProgress = 0,
LastNotify = "",
}
local SecretFarmKeywords = { "secret", "hidden", "mythic", "event", "rare" }
local SecretFarmNames = {}
local function SecretFarmHasKeyword(text)
text = string.lower(tostring(text or ""))
for _, kw in ipairs(SecretFarmKeywords) do
if string.find(text, kw, 1, true) then
return true
end
end
return false
end
local BossFarmKeywords = { "boss", "raid", "giant", "king", "lord" }
local BossFarmNames = {}
local function BossFarmHasKeyword(text)
text = string.lower(tostring(text or ""))
for _, kw in ipairs(BossFarmKeywords) do
if string.find(text, kw, 1, true) then return true end
end
return false
end
local function SecretFarmLoadNames()
local set = {}
local bset = {}
pcall(function()
local rarity = Info:FindFirstChild("FishingAreaRarity")
if rarity then
local data = require(rarity)
if type(data) == "table" and type(data["Secret Boss"]) == "table" then
for key in pairs(data["Secret Boss"]) do
set[string.lower(tostring(key))] = true
end
end
end
end)
pcall(function()
local inventory = Info:FindFirstChild("Inventory")
if inventory then
for _, entry in ipairs(inventory:GetChildren()) do
if entry:IsA("ModuleScript") then
local ok, data = pcall(require, entry)
if ok and type(data) == "table" then
local nm = string.lower(tostring(data.FishName or entry.Name))
if data.SecretBoss == true then set[nm] = true end
if data.Boss == true or data.SpecialBoss == true or data.SecretBoss == true then bset[nm] = true end
end
end
end
end
end)
for k in pairs(set) do bset[k] = true end
SecretFarmNames = set
BossFarmNames = bset
end
task.spawn(function()
while true do
pcall(function()
SecretFarmLoadNames()
task.wait(30)
end)
end
end)
-- Secret Boss bật và (không cần thời tiết hoặc đang đúng thời tiết)
local function SecretOn()
return Config.AutoFarmSecretBoss == true
end
-- Farm boss kiểu nexus: bật khi "Tự động câu cá Boss" hoặc "Tự động câu cá Secret Boss"
SecretFarmAllowed = function()
if Config.AutoBoss or Config.AutoSecretBoss then return false end
return Config.FilterBossFish == true or SecretOn()
end
UzexFilter.SecretFarmAllowed = SecretFarmAllowed
local function SecretFarmCurrentTarget()
local current = SecretFarm.CurrentTarget
local info = { Name = nil, SecretBoss = false, Boss = false }
if type(current) == "table" then
info.Name = current.FishName or current.Name or current.fishName
info.SecretBoss = current.SecretBoss == true
info.Boss = current.Boss == true or current.SpecialBoss == true or current.SecretBoss == true
elseif typeof(current) == "Instance" then
info.Name = current:GetAttribute("FishName") or current.Name
info.SecretBoss = current:GetAttribute("SecretBoss") == true
info.Boss = current:GetAttribute("Boss") == true or current:GetAttribute("SpecialBoss") == true or info.SecretBoss
elseif type(current) == "string" then
info.Name = current
end
local fishId = LocalPlayer:GetAttribute("FishID")
local fishes = workspace:FindFirstChild("Fishes")
local entry = fishId and fishes and fishes:FindFirstChild(tostring(fishId))
if entry then
info.Name = info.Name or entry:GetAttribute("FishName") or entry.Name
info.SecretBoss = info.SecretBoss or entry:GetAttribute("SecretBoss") == true
info.Boss = info.Boss or entry:GetAttribute("Boss") == true or entry:GetAttribute("SpecialBoss") == true or info.SecretBoss
end
local fishing = MainGui and MainGui:FindFirstChild("Fishing")
local bar = fishing and fishing:FindFirstChild("ProgressionBar")
local label = bar and bar:FindFirstChild("FishName")
if (not info.Name or info.Name == "" or info.Name == "???") and label and label.Text ~= "" then
info.Name = label.Text
end
return info
end
local function IsSecretTarget(info)
local lower = string.lower(tostring(info.Name or ""))
return info.SecretBoss == true or SecretFarmNames[lower] == true or SecretFarmHasKeyword(lower)
end
local function IsBossTarget(info)
if IsSecretTarget(info) then return true end
local lower = string.lower(tostring(info.Name or ""))
return info.Boss == true or BossFarmNames[lower] == true or BossFarmHasKeyword(lower)
end
-- giống shouldFarmBossTarget của nexus
local function SecretFarmIsSecret(info)
info = info or SecretFarmCurrentTarget()
if IsSecretTarget(info) then return true, "Secret Boss" end
if Config.FilterBossFish and IsBossTarget(info) then return true, "Boss" end
return false, "Normal"
end
UzexFilter.SecretFarmShouldLock = function()
if not SecretFarmAllowed() then return false end
if SecretFarm.PendingCancel or not SecretFarm.HasHooked then return false end
if os.clock() < (SecretFarm.IdentifyUntil or 0) then return false end
local now = os.clock()
if SecretFarm.LockRun == SecretFarm.CurrentRunId and now - (SecretFarm.LockAt or 0) < 0.1 then
return SecretFarm.LockVal == true
end
SecretFarm.LockRun = SecretFarm.CurrentRunId
SecretFarm.LockAt = now
SecretFarm.LockVal = SecretFarmIsSecret() == true
return SecretFarm.LockVal
end
local function SecretFarmReset()
SecretFarm.CurrentTarget = nil
SecretFarm.CurrentToken = nil
SecretFarm.HasHooked = false
SecretFarm.PendingCancel = false
end
local function SecretFarmCast()
if not SecretFarmAllowed() or os.clock() - SecretFarm.LastCast < 0.35 then
return false
end
local char = LocalPlayer.Character
if not char then return false end
if char:GetAttribute("Fishing") and not char:GetAttribute("Retractable") then
return false
end
SecretFarm.LastCast = os.clock()
SecretFarmReset()
pcall(function()
local hrp = char:FindFirstChild("HumanoidRootPart")
if hrp then
FishingEvent:FireServer(hrp.CFrame)
else
FishingEvent:FireServer()
end
end)
return true
end
local function SecretFarmDropFish()
if not SecretFarmAllowed() then return false end
local char = LocalPlayer.Character
if not char then return false end
if not char:GetAttribute("Fishing") then
SecretFarmReset()
return true
end
SecretFarm.PendingCancel = true
pcall(function()
local fishing = MainGui and MainGui:FindFirstChild("Fishing")
local frame = fishing and fishing:FindFirstChild("BarFrame")
local bar = frame and frame:FindFirstChild("Bar")
if bar then
bar.Position = UDim2.new(-0.15, 0, bar.Position.Y.Scale, bar.Position.Y.Offset)
end
end)
if SecretFarm.CurrentToken and os.clock() - SecretFarm.LastFastCancel > 0.5 then
SecretFarm.LastFastCancel = os.clock()
pcall(function()
Events.FishingMinigame:FireServer(false, SecretFarm.CurrentToken)
end)
end
if not char:GetAttribute("Retractable") then return false end
if os.clock() - SecretFarm.LastCancel < 0.35 then return false end
SecretFarm.LastCancel = os.clock()
pcall(function()
local hrp = char:FindFirstChild("HumanoidRootPart")
if hrp then
FishingEvent:FireServer(hrp.CFrame)
else
FishingEvent:FireServer()
end
end)
return false
end
local function SecretFarmReel(info)
if not SecretFarmAllowed() then return end
local ok, kind = SecretFarmIsSecret(info)
if not ok then return end
local key = kind .. tostring(info.Name)
if SecretFarm.LastNotify ~= key then
SecretFarm.LastNotify = key
pcall(function()
Library:Notify({
Title = "Boss Farm",
Content = "Đang farm " .. kind .. ": " .. tostring(info.Name or "Unknown"),
Duration = 3,
})
end)
end
if os.clock() - SecretFarm.LastProgress > 0.04 then
SecretFarm.LastProgress = os.clock()
pcall(function()
UpdateFishProgression:FireServer()
end)
end
end
task.spawn(function()
while true do
pcall(function()
if not SecretFarmAllowed() then
task.wait(1.5)
else
task.wait(0.2)
pcall(function()
local char = LocalPlayer.Character
local fishing = MainGui and MainGui:FindFirstChild("Fishing")
if char and char:GetAttribute("Fishing") and not SecretFarm.HasHooked
and not (fishing and fishing.Visible) then
SecretFarm.LineOutSince = SecretFarm.LineOutSince or os.clock()
if os.clock() - SecretFarm.LineOutSince > 45 then
SecretFarm.LineOutSince = nil
if char:GetAttribute("Retractable") then
local hrp0 = char:FindFirstChild("HumanoidRootPart")
if hrp0 then
FishingEvent:FireServer(hrp0.CFrame)
else
FishingEvent:FireServer()
end
end
end
else
SecretFarm.LineOutSince = nil
end
if char and char:GetAttribute("Fishing") then
if SecretFarm.PendingCancel then
SecretFarmDropFish()
elseif SecretFarm.HasHooked and fishing and fishing.Visible
and os.clock() >= (SecretFarm.IdentifyUntil or 0) then
local info = SecretFarmCurrentTarget()
if SecretFarmIsSecret(info) then
SecretFarm.PendingCancel = false
SecretFarmReel(info)
elseif info.Name and info.Name ~= "???" then
SecretFarm.PendingCancel = true
SecretFarmDropFish()
end
end
else
SecretFarmReset()
SecretFarmCast()
end
end)
end
end)
end
end)
pcall(function()
local minigame = Events:FindFirstChild("FishingMinigame")
if not minigame then return end
minigame.OnClientEvent:Connect(function(target, second, token)
if not target or not second then return end
SecretFarm.CurrentTarget = target
SecretFarm.CurrentToken = token
SecretFarm.HasHooked = true
SecretFarm.PendingCancel = false
SecretFarm.CurrentRunId = SecretFarm.CurrentRunId + 1
local runId = SecretFarm.CurrentRunId
if not SecretFarmAllowed() then return end
SecretFarm.IdentifyUntil = os.clock() + 0.4
task.spawn(function()
task.wait(0.4)
local info
for _ = 1, 30 do
if not SecretFarmAllowed() or runId ~= SecretFarm.CurrentRunId then return end
info = SecretFarmCurrentTarget()
if SecretFarmIsSecret(info) or (info.Name and info.Name ~= "" and info.Name ~= "???") then break end
task.wait(0.05)
end
if not SecretFarmIsSecret(info) then
SecretFarm.PendingCancel = true
SecretFarmDropFish()
return
end
local active = true
local conn
local fishing = MainGui and MainGui:FindFirstChild("Fishing")
if fishing then
conn = fishing:GetPropertyChangedSignal("Visible"):Connect(function()
if not fishing.Visible then
active = false
if conn then conn:Disconnect() end
end
end)
end
while active do
if not SecretFarmAllowed() or runId ~= SecretFarm.CurrentRunId then
break
end
local now = SecretFarmCurrentTarget()
if not SecretFarmIsSecret(now) then
SecretFarm.PendingCancel = true
SecretFarmDropFish()
break
end
SecretFarmReel(now)
task.wait(0.05)
end
if conn then conn:Disconnect() end
if SecretFarmAllowed() and runId == SecretFarm.CurrentRunId then
SecretFarmReset()
end
end)
end)
end)
end
do
function UzexFilter.FishNames()
local list, seen = {}, {}
pcall(function()
local inventory = Info:FindFirstChild("Inventory")
if inventory then
for _, entry in ipairs(inventory:GetChildren()) do
if entry:IsA("ModuleScript") and not seen[entry.Name] then
seen[entry.Name] = true
table.insert(list, entry.Name)
end
end
end
end)
if #list == 0 then
pcall(function()
local index = PlayerData:FindFirstChild("Index")
if index then
for _, entry in ipairs(index:GetChildren()) do
if not seen[entry.Name] then
seen[entry.Name] = true
table.insert(list, entry.Name)
end
end
end
end)
end
if #list == 0 then
list = {
"Rainbow Dragonfish", "Frost Queenfish", "Nameless Octoparasite", "Colossal Tigerfish",
"Heavenpiercer Turtle", "Golden Guardian Fish", "Crimson Electric Eel", "Frost Kingfish",
"Ascended Perch", "Primordial Kunfish Overlord", "Warbringer Shark", "Flying Fish Emperor",
"Flying Fish Empress", "Sanguine Fish", "Draconic Koi", "Reborn Puffer Beast",
}
end
table.sort(list)
return list
end
function UzexFilter.CreateFishSearchDropdown(o)
return o.Tab:CreateDropdown({
Flag = o.Flag,
Name = o.Name,
Options = o.Options,
CurrentOption = o.Current,
MultipleOptions = o.Multi == true,
AllowNone = false,
Search = true,
Pinned = o.Pinned,
Callback = function(value)
local picked = {}
if type(value) == "table" then
for _, v in ipairs(value) do picked[#picked + 1] = v end
elseif type(value) == "string" and value ~= "" then
picked[1] = value
end
o.SetSelected(picked)
end
})
end
local function FavoriteSelectedFish()
local selected = Config.FavoriteFish
if type(selected) ~= "string" or selected == "" or selected == "No Selection" then
return 0
end
local inventory = PlayerData:FindFirstChild("Inventory")
local favoriteItem = Events:FindFirstChild("FavoriteItem")
if not inventory or not favoriteItem then
return 0
end
local prefix = selected .. " | "
local count = 0
for _, entry in ipairs(inventory:GetChildren()) do
if not Config.AutoFavoriteFish then break end
if entry.Name:sub(1, #prefix) == prefix and not entry.Name:match(" | Favorite$") then
favoriteItem:FireServer(entry.Name)
count = count + 1
task.wait(0.12)
end
end
return count
end
task.spawn(function()
while true do
pcall(function()
if Config.AutoFavoriteFish then
pcall(FavoriteSelectedFish)
end
task.wait(1)
end)
end
end)
local skipRequestId = 0
local activeSkipId = 0
local lastHookedName = ""
local function SkipSet()
local set = {}
if type(Config.SkipFishList) == "table" then
for _, name in ipairs(Config.SkipFishList) do
set[string.lower(UzexCleanName(name))] = true
end
end
return set
end
local function HookedNames(arg)
local out = {}
local function add(v)
if v ~= nil and tostring(v) ~= "" and tostring(v) ~= "???" then
table.insert(out, tostring(v))
end
end
if type(arg) == "table" then
add(arg.FishName); add(arg.Name); add(arg.Fish); add(arg.fishName)
elseif typeof(arg) == "Instance" then
add(arg:GetAttribute("FishName")); add(arg.Name)
elseif type(arg) == "string" then
add(arg)
end
pcall(function()
local fishId = LocalPlayer:GetAttribute("FishID")
local fishes = workspace:FindFirstChild("Fishes")
local entry = fishId and fishes and fishes:FindFirstChild(tostring(fishId))
if entry then
add(entry:GetAttribute("FishName")); add(entry.Name)
end
end)
pcall(function()
local pb = FishingGui and FishingGui:FindFirstChild("ProgressionBar")
local label = pb and pb:FindFirstChild("FishName")
if label and label:IsA("TextLabel") then
add(label.Text)
end
end)
return out
end
local function MatchesSkip(names, set)
for _, raw in ipairs(names) do
local clean = string.lower(UzexCleanName(raw))
if set[clean] then return clean end
local stripped = string.gsub(clean, "%s*[%(%[|].-$", "")
stripped = string.gsub(stripped, "%s+$", "")
if stripped ~= "" and set[stripped] then return stripped end
end
return nil
end
pcall(function()
local minigame = Events:FindFirstChild("FishingMinigame")
if not minigame then return end
minigame.OnClientEvent:Connect(function(data, _, token)
local rawName = type(data) == "table" and (data.FishName or data.Name or data.Fish) or nil
lastHookedName = tostring(rawName or "")
if not Config.AutoSkipFish or token == nil then return end
skipRequestId = skipRequestId + 1
local myId = skipRequestId
task.spawn(function()
local set = SkipSet()
if next(set) == nil then return end
local known = {}
for _, n in ipairs(UzexFilter.FishNames()) do
known[string.lower(UzexCleanName(n))] = true
end
for n in pairs(set) do known[n] = true end
task.wait(0.4)
local fish
for _ = 1, 30 do
if not Config.AutoSkipFish or myId ~= skipRequestId then return end
for _, raw in ipairs(HookedNames(data)) do
fish = MatchesSkip({ raw }, known)
if fish then break end
end
if fish then break end
task.wait(0.05)
end
print("[Uzex] hooked fish: " .. tostring(fish or "unknown"))
if not fish or not set[fish] then return end
local matched = fish
pcall(function()
Library:Notify({ Title = "Bỏ qua cá", Content = "Đang bỏ qua: " .. matched, Duration = 2 })
end)
UzexFilter.SkippingFish = true
activeSkipId = myId
local lastRetract = 0
for _ = 1, 60 do
if not Config.AutoSkipFish or myId ~= skipRequestId then break end
pcall(function()
local fishing = MainGui and MainGui:FindFirstChild("Fishing")
local frame = fishing and fishing:FindFirstChild("BarFrame")
local bar = frame and frame:FindFirstChild("Bar")
if bar then
bar.Position = UDim2.new(-0.15, 0, bar.Position.Y.Scale, bar.Position.Y.Offset)
end
end)
pcall(function()
minigame:FireServer(false, token)
end)
local char = LocalPlayer.Character
if char and char:GetAttribute("Retractable") and os.clock() - lastRetract > 0.12 then
lastRetract = os.clock()
pcall(function()
local hrp = char:FindFirstChild("HumanoidRootPart")
if hrp then
FishingEvent:FireServer(hrp.CFrame)
else
FishingEvent:FireServer()
end
end)
end
task.wait(0.08)
if not (FishingGui and FishingGui.Visible) then break end
end
pcall(function()
local char = LocalPlayer.Character
local t0 = os.clock()
local lastFail = 0
while os.clock() - t0 < 3 and myId == skipRequestId and Config.AutoSkipFish do
local guiOpen = FishingGui and FishingGui.Visible
local lineOut = char and char:GetAttribute("Fishing")
if not guiOpen and not lineOut then break end
if guiOpen and os.clock() - lastFail > 0.3 then
lastFail = os.clock()
pcall(function() minigame:FireServer(false, token) end)
end
if lineOut and char:GetAttribute("Retractable") then
local hrp = char:FindFirstChild("HumanoidRootPart")
if hrp then
FishingEvent:FireServer(hrp.CFrame)
else
FishingEvent:FireServer()
end
end
task.wait(0.05)
end
if myId == skipRequestId then
local guiOpen = FishingGui and FishingGui.Visible
local lineOut = char and char:GetAttribute("Fishing")
if guiOpen or lineOut then
print(string.format("[Uzex] skip cleanup: still gui=%s fishing=%s retractable=%s",
tostring(guiOpen), tostring(lineOut), tostring(char and char:GetAttribute("Retractable"))))
end
if guiOpen then
pcall(function() FishingGui.Visible = false end)
end
end
end)
if activeSkipId == myId then
UzexFilter.NextCastAt = os.clock() + 0.3
UzexFilter.SkippingFish = false
end
end)
end)
end)
local NOTE_SPEED = 1.15 / 1.4
local HIT_WINDOW = 0.22
local lanes = { "A", "S", "D" }
local keyMap = { A = Enum.KeyCode.A, S = Enum.KeyCode.S, D = Enum.KeyCode.D }
local bt = {
active = false,
generation = 0,
seen = setmetatable({}, { __mode = "k" }),
lastPress = { A = 0, S = 0, D = 0 },
pressBusy = { A = false, S = false, D = false },
connections = {},
}
local function IsBlackTortoise(name)
return string.find(string.lower(tostring(name or "")), "black tortoise", 1, true) ~= nil
end
local function IsBadNote(note)
local c = note.BackgroundColor3
return c.R > 0.65 and c.G * 1.5 < c.R and c.B * 1.5 < c.R
end
local function PressLane(lane)
if bt.pressBusy[lane] then return false end
local key = keyMap[lane]
if not key then return false end
bt.pressBusy[lane] = true
local ok = pcall(function()
VirtualInputManager:SendKeyEvent(true, key, false, game)
end)
if not ok then
bt.pressBusy[lane] = false
return false
end
task.delay(0.025, function()
pcall(function()
VirtualInputManager:SendKeyEvent(false, key, false, game)
end)
bt.pressBusy[lane] = false
end)
return true
end
local function ScheduleNote(laneFrame, barFrame, lane, note, generation)
if not note or note.Name ~= "Note_FX" or not note:IsA("GuiObject") then return end
if bt.seen[note] then return end
bt.seen[note] = true
if IsBadNote(note) then return end
local ok1, noteY = pcall(function() return note.Position.Y.Scale end)
local ok2, targetY = pcall(function() return barFrame.Position.Y.Scale end)
if not ok1 or not ok2 or type(noteY) ~= "number" or type(targetY) ~= "number" then return end
local band = math.clamp(tonumber(Config.BlackTortoiseBand) or 0.12, 0.03, 0.17)
local delay = math.clamp((targetY - math.min(0.04, band * 0.35) - noteY) / NOTE_SPEED, 0, 2)
local function try(retries)
if generation ~= bt.generation or not bt.active or not Config.AutoMiniGame then return end
if note.Parent ~= laneFrame or not note.Visible or not laneFrame.Parent then return end
if targetY + HIT_WINDOW < note.Position.Y.Scale then return end
local best, bestDist = nil, math.huge
for _, child in ipairs(laneFrame:GetChildren()) do
if child.Name == "Note_FX" and child:IsA("GuiObject") and child.Visible then
local d = math.abs(child.Position.Y.Scale - targetY)
if d <= HIT_WINDOW and d < bestDist then
best, bestDist = child, d
end
end
end
if best == note and not IsBadNote(best) then
local now = os.clock()
if now - (bt.lastPress[lane] or 0) >= 0.12 and PressLane(lane) then
bt.lastPress[lane] = now
end
elseif retries > 0 then
task.delay(0.04, try, retries - 1)
end
end
task.delay(delay, try, 5)
end
local function StopBlackTortoise()
bt.active = false
UzexFilter.BTActive = false
bt.generation = bt.generation + 1
bt.seen = setmetatable({}, { __mode = "k" })
bt.pressBusy = { A = false, S = false, D = false }
for _, conn in ipairs(bt.connections) do
pcall(function() conn:Disconnect() end)
end
table.clear(bt.connections)
end
local function StartBlackTortoise(data)
StopBlackTortoise()
if type(data) ~= "table" or tostring(data.Mode):lower() ~= "hard" then return end
if not Config.AutoMiniGame then return end
local generation = bt.generation
task.defer(function()
if generation ~= bt.generation then return end
local isBT = IsBlackTortoise(lastHookedName)
if not isBT then
local ok, _, _, shown = pcall(UzexFilter.Classify)
isBT = ok and IsBlackTortoise(shown)
end
if not isBT then return end
local gui = FishingGui and FishingGui:FindFirstChild("Rhythm")
if not gui then return end
bt.active = true
UzexFilter.BTActive = true
for _, lane in ipairs(lanes) do
local laneFrame = gui:FindFirstChild("Progression" .. lane)
local barFrame = laneFrame and laneFrame:FindFirstChild("BarFrame")
if laneFrame and barFrame then
table.insert(bt.connections, laneFrame.ChildAdded:Connect(function(child)
pcall(ScheduleNote, laneFrame, barFrame, lane, child, generation)
end))
for _, child in ipairs(laneFrame:GetChildren()) do
pcall(ScheduleNote, laneFrame, barFrame, lane, child, generation)
end
end
end
end)
end
pcall(function()
local rhythmStart = Events:FindFirstChild("RhythmStart")
local rhythmStop = Events:FindFirstChild("RhythmStop")
if rhythmStart then rhythmStart.OnClientEvent:Connect(StartBlackTortoise) end
if rhythmStop then rhythmStop.OnClientEvent:Connect(StopBlackTortoise) end
end)
end
local lastMinigameEndTick = 0
local wasFishingBusy = false
task.spawn(function()
local lastCastTry = 0
local lastSkillTry = 0
local skillSeqIndex = 1
local fightAllowed = false
local fightStart = nil
local cancelStage = 0
local fightKey = nil
local lineOutSince = nil
local lastReelFire = 0
while task.wait(0.05) do
pcall(function()
local now = os.clock()
RefreshGuiCache()
local isMinigame = FishingGui and FishingGui.Visible or false
do
-- Bắt đầu tính "Độ trễ thả câu" từ lúc câu xong (hết mini game / thu cần)
local c = cachedChar
local busyNow = isMinigame or (c and c:GetAttribute("Fishing") == true) or false
if wasFishingBusy and not busyNow then
lastMinigameEndTick = now
end
wasFishingBusy = busyNow
end
do
local wchar = cachedChar
local watching = (Config.AutoCast or Config.FilterBossFish or Config.AutoSkipFish)
and not (Config.AutoBoss or Config.AutoSecretBoss)
and not UzexFilter.Busy and not UzexFilter.SecretFarmAllowed()
if watching and wchar and not isMinigame and wchar:GetAttribute("Fishing") then
lineOutSince = lineOutSince or now
if now - lineOutSince > 45 then
lineOutSince = nil
if wchar:GetAttribute("Retractable") then
pcall(function()
local hrp = wchar:FindFirstChild("HumanoidRootPart")
if hrp then
FishingEvent:FireServer(hrp.CFrame)
else
FishingEvent:FireServer()
end
end)
end
end
else
lineOutSince = nil
end
end
local filterOn = false -- đã thay bằng Boss Farm kiểu nexus
local curFishId = LocalPlayer:GetAttribute("FishID")
if filterOn and (isMinigame or curFishId ~= nil) then
local key = tostring(curFishId or "gui")
if key ~= fightKey then
fightKey = key
fightStart = now
fightAllowed = false
cancelStage = 0
end
if not fightAllowed and cancelStage == 0 then
local isBoss, isSecret, shown, known = UzexFilter.Classify()
local waited = now - fightStart
if Config.FilterBossFish and (isBoss or isSecret) then
fightAllowed = true
pcall(function()
Library:Notify({
Title = "Bộ lọc cá",
Content = "Đã tìm thấy: " .. (shown ~= "" and shown or "boss fish") .. (isSecret and " (bí mật)" or " (boss)"),
Duration = 4,
})
end)
elseif (known and waited > 0.15) or waited > 3.0 then
cancelStage = 1
if now - UzexFilter.LastNotify > 3 then
UzexFilter.LastNotify = now
pcall(function()
Library:Notify({
Title = "Bộ lọc cá",
Content = "Đã bỏ qua: " .. (shown ~= "" and shown or "unknown fish") .. (isSecret and " [secret]" or (isBoss and " [boss]" or " [normal]")),
Duration = 2,
})
end)
end
UzexFilter.Recycle()
end
elseif cancelStage == 1 and isMinigame and (now - fightStart) > 4 then
cancelStage = 2
end
UzexFilter.Skip = not fightAllowed
else
fightAllowed = false
fightStart = nil
fightKey = nil
cancelStage = 0
UzexFilter.Skip = false
end
if UzexFilter.NeedRod and not UzexFilter.Busy then
if true then
UzexFilter.NeedRod = false
elseif now - (UzexFilter.LastEquip or 0) > 0.3 then
UzexFilter.LastEquip = now
task.spawn(UzexFilter.EquipRod, false, "NeedRod (Tự động câu cá Boss)")
end
end
local secretFarmOn = UzexFilter.SecretFarmAllowed()
local activeReel = (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss) and not UzexFilter.Skip and not UzexFilter.SkippingFish and not secretFarmOn
local activeCast = Config.AutoCast and not secretFarmOn
and not (UzexFilter.HasPendingEventFish and UzexFilter.HasPendingEventFish())
local activeSkill = (Config.AutoSkill or Config.AutoBoss or Config.AutoSecretBoss) and not UzexFilter.Skip
if not isMinigame then
skillSeqIndex = 1
end
if activeReel and isMinigame and now - lastReelFire >= 0.075 then
lastReelFire = now
pcall(function()
UpdateFishProgression:FireServer()
end)
end
if activeSkill and isMinigame then
local char = cachedChar
local order = Config.SkillOrder
local orderCount = type(order) == "table" and #order or 0
if char and orderCount > 0 then
if skillSeqIndex < 1 or skillSeqIndex > orderCount then
skillSeqIndex = 1
end
local readyIdx = nil
for step = 1, orderCount do
local idx = ((skillSeqIndex - 1 + (step - 1)) % orderCount) + 1
local k = order[idx]
if IsSkillKeyReady(char, k) then
readyIdx = idx
break
end
end
if readyIdx then
skillSeqIndex = readyIdx
local currentKey = order[skillSeqIndex]
if IsGameAllowingSkill(char) and (now - lastSkillTry >= 0.25) then
lastSkillTry = os.clock()
pcall(function()
UseSkill:FireServer(currentKey)
end)
skillSeqIndex = (skillSeqIndex % orderCount) + 1
end
else
for step = 1, orderCount do
local idx = ((skillSeqIndex - 1 + (step - 1)) % orderCount) + 1
if IsSkillSlotAvailable(char, order[idx]) and not IsSkillOnCooldown(char, order[idx]) then
skillSeqIndex = idx
break
end
end
end
end
end
if Config.AutoBoss or Config.AutoSecretBoss then
StepAutoBoss(cachedChar, isMinigame)
else
if not isMinigame then
StepAutoTPPos(cachedChar)
end
if activeCast and not isMinigame and not UzexFilter.SkippingFish
and now >= (UzexFilter.NextCastAt or 0) then
local minCastInterval = (Config.AutoCastMethod == "Instant") and 0.05 or math.clamp(tonumber(Config.CastDelay) or 1, 0, 10)
if (now - lastMinigameEndTick >= minCastInterval) and (now - lastCastTry >= math.max(minCastInterval, 0.5)) then
local char = cachedChar
if char and not char:GetAttribute("Fishing") then
-- Auto cast kiểu nexus: gọi Fishing không kèm vị trí, game tự cầm cần và thả.
-- Thời điểm thả vẫn theo "Cách thả câu" (Instant / Delay + Độ trễ thả câu).
lastCastTry = now
pcall(function()
FishingEvent:FireServer()
end)
end
end
end
end
end)
end
end)
task.spawn(function()
local GuiService = game:GetService("GuiService")
local stuckSince, lastFix, gap = nil, 0, 1.5
local busySince = nil
local function getParts()
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local tg = pg and pg:FindFirstChild("TouchGui")
local char = LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local hrp = char and char:FindFirstChild("HumanoidRootPart")
return tg, hum, hrp
end
local function getControls()
local ok, controls = pcall(function()
local ps = LocalPlayer:FindFirstChild("PlayerScripts")
local pm = ps and ps:FindFirstChild("PlayerModule")
return pm and require(pm):GetControls()
end)
return ok and controls or nil
end
local function canJump(hum)
if not hum then return false end
local ok, v = pcall(function()
if hum.UseJumpPower then return hum.JumpPower > 0 end
return hum.JumpHeight > 0
end)
return ok and v == true
end
local function isStuck()
local tg, hum, hrp = getParts()
local isTouch = pcall(function() return game:GetService("UserInputService").TouchEnabled end)
and game:GetService("UserInputService").TouchEnabled
if tg then
if not tg.Enabled then return true end
local frame = tg:FindFirstChild("TouchControlFrame")
if frame then
if not frame.Visible then return true end
local th, dyn = frame:FindFirstChild("ThumbstickFrame"), frame:FindFirstChild("DynamicThumbstickFrame")
local anyStick = (th and th:IsA("GuiObject")) or (dyn and dyn:IsA("GuiObject"))
if anyStick and not ((th and th.Visible) or (dyn and dyn.Visible)) then return true end
local jb = frame:FindFirstChild("JumpButton")
if jb and jb:IsA("GuiObject") and not jb.Visible and canJump(hum) then return true end
end
end
if isTouch then
local okG, enabled = pcall(function() return GuiService.TouchControlsEnabled end)
if okG and enabled == false then return true end
end
local controls = getControls()
if controls and controls.controlsEnabled == false then return true end
if hum then
local okS, jumpOn = pcall(function() return hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) end)
if okS and jumpOn == false then return true end
end
if not Config.FlyEnabled then
if hrp and hrp.Anchored then return true end
if hum and hum.PlatformStand then return true end
end
return false
end
local restoreControls
restoreControls = function()
pcall(function() GuiService.TouchControlsEnabled = true end)
pcall(function()
local controls = getControls()
if controls then controls:Enable() end
end)
local tg, hum, hrp = getParts()
pcall(function()
if tg then
tg.Enabled = true
local frame = tg:FindFirstChild("TouchControlFrame")
if frame then
frame.Visible = true
local th, dyn = frame:FindFirstChild("ThumbstickFrame"), frame:FindFirstChild("DynamicThumbstickFrame")
if th and dyn and not (th.Visible or dyn.Visible) then
dyn.Visible = true
elseif th and not dyn and not th.Visible then
th.Visible = true
elseif dyn and not th and not dyn.Visible then
dyn.Visible = true
end
local jb = frame:FindFirstChild("JumpButton")
if jb and jb:IsA("GuiObject") and not jb.Visible and canJump(hum) then jb.Visible = true end
end
end
end)
pcall(function()
if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
end)
pcall(function()
if not Config.FlyEnabled then
if hrp and hrp.Anchored then hrp.Anchored = false end
if hum and hum.PlatformStand then hum.PlatformStand = false end
end
end)
end
UzexFilter.ControlsStuck = isStuck
UzexFilter.RestoreControls = restoreControls
local hookedGui = nil
local function hookGui()
local g = FishingGui
if g and g ~= hookedGui then
hookedGui = g
g:GetPropertyChangedSignal("Visible"):Connect(function()
if g.Visible then return end
for _, d in ipairs({0.35, 1.2}) do
task.delay(d, function()
if not g.Visible and isStuck() then
lastFix = os.clock()
restoreControls()
end
end)
end
end)
end
end
local guiVisSince = nil
local function inMinigame()
if not (FishingGui and FishingGui.Visible) then guiVisSince = nil return false end
guiVisSince = guiVisSince or os.clock()
local char = LocalPlayer.Character
local fishing = (char and char:GetAttribute("Fishing") and true) or LocalPlayer:GetAttribute("FishID") ~= nil
if fishing then return true end
-- bảng câu cá còn "hiện" nhưng không còn câu nữa quá 4 giây => kẹt, cho phép khôi phục
return os.clock() - guiVisSince < 4
end
while task.wait(0.5) do
pcall(function()
hookGui()
if UzexFilter.Busy then
busySince = busySince or os.clock()
else
busySince = nil
end
local busy = UzexFilter.Busy and busySince and os.clock() - busySince < 8
local inTrial = UzexFilter.InTrial and UzexFilter.InTrial()
if inMinigame() or busy or inTrial then
stuckSince = nil
return
end
if not isStuck() then
stuckSince = nil
gap = 1.5
return
end
stuckSince = stuckSince or os.clock()
if os.clock() - stuckSince >= 1 and os.clock() - lastFix >= gap then
lastFix = os.clock()
gap = math.min(gap * 1.5, 3)
restoreControls()
end
end)
end
end)
task.spawn(function()
local UserInputService = game:GetService("UserInputService")
local isTouch = UserInputService.TouchEnabled
local trackedBtn, seenShown = nil, false
local lastNotify, badTicks = 0, 0
local lastRestore, backoff = 0, 5
local LOST_TICKS = 4
local function chainShown(btn)
if MainGui and MainGui:IsA("LayerCollector") and not MainGui.Enabled then
return false
end
local node = btn
while node and node ~= MainGui do
if node:IsA("GuiObject") and not node.Visible then
return false
end
node = node.Parent
end
return node == MainGui
end
local function findBtn()
pcall(RefreshGuiCache)
local btn = MobileFishingBtn
if btn and btn.Parent then return btn end
local mg = MainGui and (MainGui:FindFirstChild("Mobile") or MainGui:FindFirstChild("Mobile", true))
local b = mg and (mg:FindFirstChild("Fishing") or mg:FindFirstChild("Fishing", true))
if b and b:IsA("GuiObject") then
MobileGui, MobileFishingBtn = mg, b
return b
end
return nil
end
local function shouldKeepShown()
if not (isTouch or seenShown) then return false end
if not UzexFilter.HoldingRod() then return false end
if FishingGui and FishingGui.Visible then return false end
if UzexFilter.Busy then return false end
local char = LocalPlayer.Character
if char and (char:GetAttribute("Fishing") or char:GetAttribute("Retractable")) then
return false
end
return true
end
local function forceShow(btn)
if MainGui and MainGui:IsA("LayerCollector") then MainGui.Enabled = true end
local node = btn
while node and node ~= MainGui do
if node:IsA("GuiObject") and not node.Visible then
node.Visible = true
end
node = node.Parent
end
end
while task.wait(1) do
pcall(function()
local btn = findBtn()
if btn and btn ~= trackedBtn then
if seenShown then print("[Uzex] Fishing button was replaced by the game") end
trackedBtn, seenShown = btn, false
end
if btn and chainShown(btn) then
seenShown, badTicks = true, 0
if lastRestore > 0 and os.clock() - lastRestore > 10 then
backoff = 5
end
return
end
if not shouldKeepShown() then
badTicks = 0
return
end
badTicks = badTicks + 1
if badTicks < LOST_TICKS then return end
if os.clock() - lastRestore < backoff then return end
if lastRestore > 0 and os.clock() - lastRestore < backoff + 3 then
backoff = math.min(backoff * 2, 60)
end
local char = LocalPlayer.Character
print(string.format("[Uzex] Fishing button lost: btn=%s parent=%s rod=%s fishingAttr=%s retractable=%s minigame=%s backoff=%s",
tostring(btn ~= nil), tostring(btn and btn.Parent and btn.Parent.Name),
tostring(UzexFilter.HoldingRod()),
tostring(char and char:GetAttribute("Fishing")),
tostring(char and char:GetAttribute("Retractable")),
tostring(FishingGui and FishingGui.Visible), tostring(backoff)))
if btn then
lastRestore = os.clock()
forceShow(btn)
end
if os.clock() - lastNotify > 30 then
lastNotify = os.clock()
pcall(function()
Library:Notify({ Title = "Fishing", Content = "Fishing button lost - restoring", Duration = 2 })
end)
end
end)
end
end)
Events:WaitForChild("Slam").OnClientEvent:Connect(function(remote)
if (Config.AutoMiniGame or Config.AutoReel or Config.AutoBoss or Config.AutoSecretBoss) and not UzexFilter.Skip and remote then
task.wait(0.05)
local handled = false
pcall(function()
local tc = FishingGui and FishingGui:FindFirstChild("TrashCan")
local slamGui = tc and tc:FindFirstChild("Slam")
local btn = slamGui and slamGui:FindFirstChild("Button")
local line = btn and btn:FindFirstChild("Line")
if line then
line.Size = UDim2.new(1, 0, 1, 0)
end
if btn then
TriggerGuiButton(btn)
if not slamGui.Parent then
handled = true
end
end
if not handled then
remote:FireServer("Perfect")
if slamGui and slamGui.Parent then
slamGui:Destroy()
end
end
end)
end
end)
Events:WaitForChild("Charge").OnClientEvent:Connect(function(remote)
if (Config.AutoMiniGame or Config.AutoReel or Config.AutoBoss or Config.AutoSecretBoss) and not UzexFilter.Skip and remote then
task.wait(1.05)
pcall(function()
local tc = FishingGui and FishingGui:FindFirstChild("TrashCan")
local chargeGui = tc and tc:FindFirstChild("Charge")
local btn = chargeGui and chargeGui:FindFirstChild("Button")
if btn and chargeGui.Parent then
TriggerGuiButton(btn)
end
if chargeGui and chargeGui.Parent then
remote:FireServer()
chargeGui:Destroy()
end
end)
end
end)
function clearPlayerESP()
for _, player in ipairs(Players:GetPlayers()) do
local char = player.Character
if char then
local head = char:FindFirstChild("Head")
if head then
local esp = head:FindFirstChild("UZEXHubESP")
if esp then esp:Destroy() end
end
end
end
end
end
local function updateESP()
if not Config.ESPEnabled then return end
for _, player in ipairs(Players:GetPlayers()) do
if player ~= LocalPlayer then
local char = player.Character
if char then
local head = char:FindFirstChild("Head")
local hum = char:FindFirstChildOfClass("Humanoid")
if head and hum then
local esp = head:FindFirstChild("UZEXHubESP")
if hum.Health > 0 then
if not esp then
esp = Instance.new("BillboardGui")
esp.Name = "UZEXHubESP"
esp.Adornee = head
esp.Size = UDim2.new(0, 200, 0, 25)
esp.StudsOffset = Vector3.new(0, 2.5, 0)
esp.AlwaysOnTop = true
esp.MaxDistance = math.huge
local text = Instance.new("TextLabel")
text.Name = "NameText"
text.Parent = esp
text.Size = UDim2.new(1, 0, 1, 0)
text.BackgroundTransparency = 1
text.TextScaled = false
text.TextSize = 13
text.Font = Enum.Font.GothamBold
text.TextColor3 = Color3.fromRGB(255, 255, 255)
text.TextStrokeTransparency = 0
text.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
text.TextXAlignment = Enum.TextXAlignment.Center
esp.Parent = head
end
esp.NameText.Text = player.DisplayName
else
if esp then esp:Destroy() end
end
end
end
end
end
end
task.spawn(function()
while task.wait(0.4) do
pcall(function()
if Config.ESPEnabled then
updateESP()
end
end)
end
end)
local lastSellTime = 0
local lastBuyBaitTime = 0
local StepAutoEquipBestBait
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
local function FindRemote(name)
return Events:FindFirstChild(name) or (RemotesFolder and RemotesFolder:FindFirstChild(name))
end
local function FireOrInvokeEvent(ev, ...)
if not ev then return false end
local args = {...}
local ok = pcall(function()
if ev:IsA("RemoteEvent") then
ev:FireServer(unpack(args))
elseif ev:IsA("RemoteFunction") then
SafeInvoke(ev, 5, unpack(args))
end
end)
return ok
end
local function DoBuyBait(baitName, amount)
if not baitName or baitName == "" then return end
local amt = math.max(1, math.floor(tonumber(amount) or 1))
local buyEvent = FindRemote("BuyBait") or FindRemote("Bait") or FindRemote("PurchaseBait") or FindRemote("BaitShop") or FindRemote("BuyItem")
if buyEvent then
FireOrInvokeEvent(buyEvent, baitName, amt)
else
pcall(function()
CraftBaitEvent:FireServer(baitName, amt)
end)
end
end
do
local SPAM_INTERVAL = 0.5
local FULL_COOLDOWN = 2
local FALLBACK_INTERVAL = 60
local STORAGE_WORDS = { "inventory", "backpack", "bag", "storage", "capacity" }
local counterLabel = nil
local lastCounterScan = 0
local lastMessageScan = 0
local messageSeen = false
local warnedFallback = false
local function SellAllFish()
lastSellTime = os.clock()
if string.sub(tostring(Config.AutoSellMethod or ""), 1, 2) == "x2" then
-- Sell x2: gửi 2 lệnh bán cùng lúc
task.spawn(function() pcall(function() SellFish:FireServer("All") end) end)
task.spawn(function() pcall(function() SellFish:FireServer("All") end) end)
return
end
pcall(function()
SellFish:FireServer("All")
end)
end
local function ParseFraction(str)
local a, b = string.match(tostring(str or ""), "([%d%.,]+)%s*/%s*([%d%.,]+)")
a = tonumber((tostring(a or ""):gsub(",", "")))
b = tonumber((tostring(b or ""):gsub(",", "")))
if a and b and b > 0 then
return a, b
end
return nil
end
local function HasStorageWord(str)
str = string.lower(tostring(str or ""))
for _, w in ipairs(STORAGE_WORDS) do
if string.find(str, w, 1, true) then
return true
end
end
return false
end
local function IsShown(obj)
local p = obj
while p do
if p:IsA("GuiObject") and not p.Visible then
return false
end
if p:IsA("ScreenGui") and not p.Enabled then
return false
end
p = p.Parent
end
return true
end
local function InStorageGui(obj, root)
local p, depth = obj, 0
while p and p ~= root and depth < 6 do
if HasStorageWord(p.Name) then
return true
end
p = p.Parent
depth = depth + 1
end
return false
end
local function FindCounter(playerGui)
for _, d in ipairs(playerGui:GetDescendants()) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and ParseFraction(d.Text)
and InStorageGui(d, playerGui) and not (FishingGui and d:IsDescendantOf(FishingGui)) then
return d
end
end
return nil
end
local function FullMessageVisible(playerGui)
for _, d in ipairs(playerGui:GetDescendants()) do
if d:IsA("TextLabel") and d.Text ~= "" and d.TextTransparency < 0.9 then
local t = string.lower(d.Text)
if string.find(t, "full", 1, true) and HasStorageWord(t) and IsShown(d) then
return true
end
end
end
return false
end
local function IsFishStorageFull()
local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
if not playerGui then
return nil
end
local now = os.clock()
if not (counterLabel and counterLabel.Parent) and now - lastCounterScan >= 5 then
lastCounterScan = now
counterLabel = FindCounter(playerGui)
end
if counterLabel and counterLabel.Parent then
local cur, cap = ParseFraction(counterLabel.Text)
if cur and cap then
return cur >= math.max(1, cap - 1)
end
end
if now - lastMessageScan >= 1 then
lastMessageScan = now
messageSeen = FullMessageVisible(playerGui)
end
if messageSeen then
return true
end
return nil
end
task.spawn(function()
while task.wait(0.5) do
pcall(function()
if Config.AutoSell then
local now = os.clock()
if Config.AutoSellMethod == "When full" or Config.AutoSellMethod == "x2 When full" then
if now - lastSellTime >= FULL_COOLDOWN then
local ok, full = pcall(IsFishStorageFull)
if not ok then
full = nil
end
if full == true then
SellAllFish()
elseif full == nil then
if not warnedFallback then
warnedFallback = true
Library:Notify({
Title = "Tự động bán cá",
Content = "Không đọc được sức chứa túi cá, phương thức này sẽ bán cá mỗi 60 giây.",
Type = "warning",
Duration = 6,
})
end
if now - lastSellTime >= FALLBACK_INTERVAL then
SellAllFish()
end
end
end
elseif now - lastSellTime >= SPAM_INTERVAL then
SellAllFish()
end
end
end)
end
end)
end
task.spawn(function()
while task.wait(0.8) do
pcall(function()
if Config.AutoBuyBait and Config.SelectedBuyBait ~= "" then
local delaySec = math.max(1, tonumber(Config.BuyBaitDelay) or 1) * 60
local now = os.clock()
if now - lastBuyBaitTime >= delaySec then
lastBuyBaitTime = now
DoBuyBait(Config.SelectedBuyBait, Config.BuyBaitAmount)
end
end
if Config.AutoCraftBait and Config.SelectedBait ~= "" then
pcall(function()
CraftBaitEvent:FireServer(Config.SelectedBait, math.max(1, math.floor(tonumber(Config.BaitAmount) or 1)))
end)
end
if Config.AutoCraftRod and Config.SelectedRod ~= "" then
pcall(function()
CraftRodEvent:FireServer(Config.SelectedRod)
end)
end
end)
end
end)
local GetBuyableBaits
do
local ChooseDialogueOption = Events:WaitForChild("ChooseDialogueOption", 9e9)
local function HideTicketDialogueUI()
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local mg = pg and pg:FindFirstChild("MainGui")
local menu = mg and mg:FindFirstChild("Menu")
local dialogue = menu and menu:FindFirstChild("Dialogue")
if dialogue and dialogue.Visible then
local nameLabel = dialogue:FindFirstChild("Name", true) or dialogue:FindFirstChild("NPCName", true) or dialogue:FindFirstChild("Title", true)
local dName = nameLabel and tostring(nameLabel.Text) or ""
if dName == "" or string.find(dName, "Ticket", 1, true) or string.find(dName, "Giver", 1, true) then
dialogue.Visible = false
end
end
end
local function GetTicketQuestGiverPart()
local npcFolder = workspace:FindFirstChild("NPC")
local funcFolder = npcFolder and npcFolder:FindFirstChild("Function")
local giver = funcFolder and funcFolder:FindFirstChild("Ticket Quest Giver")
if giver then return giver end
local n = workspace:WaitForChild("NPC", 5)
local f = n and n:WaitForChild("Function", 5)
return f and f:WaitForChild("Ticket Quest Giver", 5) or nil
end
local function GetActiveTicketQuest()
local pData = PlayerData
if not pData then return nil end
local qFolder = pData:FindFirstChild("Quest")
local mainFolder = qFolder and qFolder:FindFirstChild("Main")
if mainFolder then
local tq = mainFolder:FindFirstChild("Hard Ticket Quest")
or mainFolder:FindFirstChild("Easy Ticket Quest")
or mainFolder:FindFirstChild("Ticket Quest")
if tq then return tq end
end
for _, child in ipairs(pData:GetChildren()) do
if child:IsA("Folder") and (child.Name == "Hard Ticket Quest" or child.Name == "Easy Ticket Quest" or child.Name == "Ticket Quest") then
return child
end
end
return nil
end
local function IsTicketQuestCompleted(tq)
if not tq then return false end
local infoMain = Info and Info:FindFirstChild("MainQuest")
local questInfo = nil
if infoMain and infoMain:FindFirstChild(tq.Name) then
pcall(function()
questInfo = require(infoMain[tq.Name])
end)
end
local hasObjectives = false
for _, child in ipairs(tq:GetChildren()) do
if child:IsA("NumberValue") then
hasObjectives = true
local targetVal = nil
if questInfo and questInfo[tonumber(child.Name)] then
targetVal = tonumber(questInfo[tonumber(child.Name)][2])
elseif tq:FindFirstChild("Objective") then
local objVal = tq.Objective:FindFirstChild(child.Name)
if objVal and objVal:IsA("StringValue") then
local parts = string.split(objVal.Value, ",")
targetVal = tonumber(parts[2])
end
end
if targetVal and child.Value < targetVal then
return false
end
end
end
return hasObjectives
end
local function GetTicketQuestState()
local tq = GetActiveTicketQuest()
if not tq then
return "none"
end
if IsTicketQuestCompleted(tq) then
return "completed"
else
return "in_progress"
end
end
local StepSmartTicketQuest
do
local questCooldownUntil = 0
local lastAcceptAttempt = 0
local lastTurnInAttempt = 0
local lastRecordedCooldownText = ""
local function ParseCooldownSeconds(text)
if not text or text == "" then return nil end
local lower = string.lower(text)
if string.find(lower, "another quest in") or string.find(lower, "take another quest in") then
local m, s = string.match(lower, "(%d+)%s*:%s*(%d+)")
if m and s then
return (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
end
local mPart = string.match(lower, "(%d+)%s*m")
local sPart = string.match(lower, "(%d+)%s*s")
if mPart or sPart then
return (tonumber(mPart) or 0) * 60 + (tonumber(sPart) or 0)
end
end
return nil
end
local function CheckAndSetCooldown(text)
if not text or text == "" then return end
if text == lastRecordedCooldownText then return end
local sec = ParseCooldownSeconds(text)
if sec and sec > 0 and sec <= 3600 then
lastRecordedCooldownText = text
questCooldownUntil = os.clock() + sec
end
end
local function TurnInTicketQuest(giver)
local g = giver or GetTicketQuestGiverPart()
if not g then return end
local turnInArgs = {
[1] = "Ticket Quest Giver",
[2] = 1,
[3] = "Quest",
[4] = {
[1] = g
}
}
pcall(function()
ChooseDialogueOption:FireServer(unpack(turnInArgs))
end)
HideTicketDialogueUI()
lastTurnInAttempt = os.clock()
end
local function AcceptTicketQuest(giver)
local g = giver or GetTicketQuestGiverPart()
if not g then return end
local acceptOption = (Config.TicketQuestMode == "Easy") and "EasyAcceptQuest" or "HardAcceptQuest"
local acceptIndex = 1 -- như nexus: luôn chọn dòng 1, phân biệt bằng Easy/HardAcceptQuest
local acceptArgs = {
[1] = "Ticket Quest Giver",
[2] = acceptIndex,
[3] = acceptOption,
[4] = {
[1] = g,
[2] = "Ticket Quest"
}
}
pcall(function()
ChooseDialogueOption:FireServer(unpack(acceptArgs))
end)
HideTicketDialogueUI()
lastAcceptAttempt = os.clock()
end
local function AfterTicketClaim()
task.spawn(function()
task.wait(0.6)
if Config.SelectedBuyBait ~= "" then
DoBuyBait(Config.SelectedBuyBait, Config.BuyBaitAmount)
end
task.wait(0.8)
if StepAutoEquipBestBait then
pcall(StepAutoEquipBestBait, true)
end
end)
end
local lastQuestStep = 0
function StepSmartTicketQuest()
local now = os.clock()
-- như nexus: 5 giây kiểm tra một lần
if now - lastQuestStep < 5 then return end
lastQuestStep = now
if now < questCooldownUntil then return end
local giver = GetTicketQuestGiverPart()
if not giver then return end
local state = GetTicketQuestState()
local mode = (Config.TicketQuestMode == "Easy") and "Easy Quest" or "Hard Quest"
if state == "completed" then
-- trả nhiệm vụ xong game bắt chờ 10:00 mới nhận được cái mới
TurnInTicketQuest(giver)
AfterTicketClaim()
questCooldownUntil = os.clock() + 600
pcall(function() Library:Notify({ Title = "Quest", Content = "Đã trả nhiệm vụ. Chờ 10:00 rồi tự nhận " .. mode, Duration = 4 }) end)
elseif state == "in_progress" then
return
else
AcceptTicketQuest(giver)
task.delay(3, function()
if GetTicketQuestState() == "none" then
-- game chưa cho nhận (đang hồi) => chờ 10:00 nếu chưa đọc được thời gian từ game
if os.clock() >= questCooldownUntil then questCooldownUntil = os.clock() + 600 end
local left = math.max(0, math.floor(questCooldownUntil - os.clock()))
pcall(function() Library:Notify({ Title = "Quest", Content = string.format("Chưa nhận được, thử lại sau %d:%02d", left // 60, left % 60), Duration = 4 }) end)
else
pcall(function() Library:Notify({ Title = "Quest", Content = "Đã nhận " .. mode, Duration = 2 }) end)
end
end)
end
end
pcall(function()
local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
if pg then
pg.DescendantAdded:Connect(function(desc)
if desc:IsA("TextLabel") then
CheckAndSetCooldown(desc.Text)
desc:GetPropertyChangedSignal("Text"):Connect(function()
CheckAndSetCooldown(desc.Text)
end)
end
end)
end
end)
pcall(function()
for _, ev in ipairs(Events:GetChildren()) do
if ev:IsA("RemoteEvent") then
ev.OnClientEvent:Connect(function(...)
local args = {...}
for _, a in ipairs(args) do
if type(a) == "string" then
CheckAndSetCooldown(a)
elseif type(a) == "table" then
for _, sub in pairs(a) do
if type(sub) == "string" then
CheckAndSetCooldown(sub)
end
end
end
end
end)
end
end
end)
pcall(function()
local startDialogueEvent = Events:FindFirstChild("StartDialogue")
if startDialogueEvent and startDialogueEvent:IsA("RemoteEvent") then
startDialogueEvent.OnClientEvent:Connect(function(dialogueName, npcModel, dialogueData)
if not Config.AutoTicketQuest then return end
if tostring(dialogueName) == "Ticket Quest Giver" or (npcModel and npcModel.Name == "Ticket Quest Giver") then
HideTicketDialogueUI()
if type(dialogueData) == "table" and type(dialogueData[1]) == "string" then
CheckAndSetCooldown(dialogueData[1])
end
end
end)
end
end)
end
do
local function CleanBaitName(str)
if not str or str == "" then return "" end
local clean = string.split(str, "|")[1] or str
return string.gsub(clean, "^%s*(.-)%s*$", "%1")
end
local function GetSafeItemCount(obj)
if not obj then return 0 end
local count = 0
pcall(function()
if obj:IsA("ValueBase") then
count = tonumber(obj.Value) or 0
end
end)
if count and count > 0 then return count end
pcall(function()
local q = obj:FindFirstChild("Quantity") or obj:FindFirstChild("Count") or obj:FindFirstChild("Value") or obj:FindFirstChild("Amount")
if q and q:IsA("ValueBase") then
count = tonumber(q.Value) or 0
end
end)
if count and count > 0 then return count end
pcall(function()
local attr = obj:GetAttribute("Quantity") or obj:GetAttribute("Count") or obj:GetAttribute("Amount") or obj:GetAttribute("Value")
if attr then
count = tonumber(attr) or 0
end
end)
if count and count > 0 then return count end
pcall(function()
if obj:IsA("BoolValue") and obj.Value == true then
count = 1
end
end)
return count or 0
end
local function GetBaitLuck(cleanName)
local infoBait = Info and Info:FindFirstChild("Bait")
if not infoBait or not cleanName or cleanName == "" then return 0 end
local mod = infoBait:FindFirstChild(cleanName)
if not mod or not mod:IsA("ModuleScript") then return 0 end
local luck = 0
local success, data = pcall(require, mod)
if success and type(data) == "table" and data.Luck ~= nil then
local num = tonumber(data.Luck)
if not num then
local str = tostring(data.Luck)
local cleanStr = string.match(str, "%d+%.?%d*")
num = tonumber(cleanStr)
end
luck = num or 0
end
return luck
end
local function GetBestOwnedBait()
local pData = PlayerData
if not pData then return nil end
local infoBait = Info and Info:FindFirstChild("Bait")
if not infoBait then return nil end
local bestName = nil
local bestRawName = nil
local bestLuck = -1
local bestCount = 0
local bestSource = nil
local bestInst = nil
local function consider(rawName, count, inst, src)
local c = tonumber(count) or 0
if c > 0 then
local clean = CleanBaitName(rawName)
if infoBait:FindFirstChild(clean) then
local luck = GetBaitLuck(clean)
if luck > bestLuck then
bestLuck = luck
bestName = clean
bestRawName = rawName
bestCount = c
bestSource = src
bestInst = inst
elseif not bestName then
bestName = clean
bestRawName = rawName
bestCount = c
bestSource = src
bestInst = inst
end
end
end
end
local baitFolder = pData:FindFirstChild("Bait")
if baitFolder then
for _, child in ipairs(baitFolder:GetChildren()) do
local cnt = GetSafeItemCount(child)
if cnt > 0 then
consider(child.Name, cnt, child, "Bait")
end
end
end
local invFolder = pData:FindFirstChild("Inventory")
if invFolder then
for _, child in ipairs(invFolder:GetChildren()) do
local clean = CleanBaitName(child.Name)
if infoBait:FindFirstChild(clean) then
local cnt = GetSafeItemCount(child)
if cnt <= 0 then cnt = 1 end
consider(child.Name, cnt, child, "Inventory")
end
end
end
return bestName, bestRawName, bestLuck, bestCount, bestSource, bestInst
end
local BaitImageMap = {}
local function InitBaitImageMap()
local infoBait = Info and Info:FindFirstChild("Bait")
if not infoBait then return end
for _, bMod in ipairs(infoBait:GetChildren()) do
if bMod:IsA("ModuleScript") then
local success, data = pcall(require, bMod)
if success and type(data) == "table" and data.Image then
local rawImg = tostring(data.Image)
BaitImageMap[rawImg] = bMod.Name
BaitImageMap[string.lower(rawImg)] = bMod.Name
local numId = string.match(rawImg, "%d+")
if numId then
BaitImageMap[numId] = bMod.Name
end
end
end
end
end
InitBaitImageMap()
local function GetSlot2Quantity()
local qty = -1
pcall(function()
local mainGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
local hotbarList = mainGui and mainGui:FindFirstChild("Main") and mainGui.Main:FindFirstChild("Hotbar") and mainGui.Main.Hotbar:FindFirstChild("List")
local btn2 = hotbarList and hotbarList:FindFirstChild("2")
if btn2 then
local qLabel = btn2:FindFirstChild("Quantity") or (btn2:FindFirstChild("Quantity_BG") and btn2.Quantity_BG:FindFirstChild("Quantity")) or (btn2:FindFirstChild("Detail") and btn2.Detail:FindFirstChild("Quantity")) or (btn2:FindFirstChild("Inner") and btn2.Inner:FindFirstChild("Quantity"))
if qLabel and qLabel:IsA("TextLabel") then
if not qLabel.Visible or qLabel.Text == "" then
qty = 0
else
local n = string.match(qLabel.Text, "%d+")
qty = tonumber(n) or 0
end
end
end
end)
if qty == -1 and PlayerData then
pcall(function()
local hb = PlayerData:FindFirstChild("Hotbar")
local slot2 = hb and hb:FindFirstChild("2")
if slot2 then
local q = slot2:FindFirstChild("Quantity")
if q and q:IsA("ValueBase") then
qty = tonumber(q.Value) or 0
end
end
end)
end
return math.max(0, qty)
end
local function GetEquippedBaitName()
if not next(BaitImageMap) then
InitBaitImageMap()
end
local foundName = nil
pcall(function()
local mainGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
local hotbarList = mainGui and mainGui:FindFirstChild("Main") and mainGui.Main:FindFirstChild("Hotbar") and mainGui.Main.Hotbar:FindFirstChild("List")
local btn2 = hotbarList and hotbarList:FindFirstChild("2")
if btn2 then
local img = btn2:FindFirstChild("Image") or (btn2:FindFirstChild("Inner") and btn2.Inner:FindFirstChild("Image"))
if not img then
img = btn2:FindFirstChildWhichIsA("ImageLabel", true)
end
if img and img.Visible and img.Image ~= "" then
local raw = tostring(img.Image)
local num = string.match(raw, "%d+")
if num and BaitImageMap[num] then
foundName = BaitImageMap[num]
elseif BaitImageMap[raw] then
foundName = BaitImageMap[raw]
elseif BaitImageMap[string.lower(raw)] then
foundName = BaitImageMap[string.lower(raw)]
end
end
if not foundName then
for _, desc in ipairs(btn2:GetDescendants()) do
if desc:IsA("TextLabel") and desc.Text ~= "" then
local cl = CleanBaitName(desc.Text)
if Info and Info:FindFirstChild("Bait") and Info.Bait:FindFirstChild(cl) then
foundName = cl
break
end
end
local attr = desc:GetAttribute("ItemName") or desc:GetAttribute("Bait")
if attr and tostring(attr) ~= "" then
local cl = CleanBaitName(tostring(attr))
if Info and Info:FindFirstChild("Bait") and Info.Bait:FindFirstChild(cl) then
foundName = cl
break
end
end
end
end
local qLabel = btn2:FindFirstChild("Quantity") or (btn2:FindFirstChild("Quantity_BG") and btn2.Quantity_BG:FindFirstChild("Quantity")) or (btn2:FindFirstChild("Detail") and btn2.Detail:FindFirstChild("Quantity")) or (btn2:FindFirstChild("Inner") and btn2.Inner:FindFirstChild("Quantity"))
if qLabel and qLabel:IsA("TextLabel") then
if not qLabel.Visible or qLabel.Text == "" or qLabel.Text == "x0" or qLabel.Text == "0" then
foundName = nil
end
end
end
end)
if not foundName and PlayerData then
pcall(function()
local hb = PlayerData:FindFirstChild("Hotbar")
local slot2 = hb and hb:FindFirstChild("2")
if slot2 then
local vn = slot2:FindFirstChild("ValueName")
local q = slot2:FindFirstChild("Quantity")
local cnt = q and tonumber(q.Value) or 0
if vn and vn.Value ~= "" and cnt > 0 then
local cl = CleanBaitName(vn.Value)
if Info and Info:FindFirstChild("Bait") and Info.Bait:FindFirstChild(cl) then
foundName = cl
end
end
end
if not foundName then
local bVal = PlayerData:FindFirstChild("EquippedBait") or PlayerData:FindFirstChild("CurrentBait")
if bVal and bVal:IsA("StringValue") and bVal.Value ~= "" then
foundName = CleanBaitName(bVal.Value)
end
end
if not foundName then
local attr = PlayerData:GetAttribute("EquippedBait") or PlayerData:GetAttribute("Bait")
if attr and tostring(attr) ~= "" then
foundName = CleanBaitName(tostring(attr))
end
end
end)
end
return foundName
end
local lastEquipTime = 0
function StepAutoEquipBestBait(force)
if not Config.AutoEquipBestBait and not force then return end
local now = os.clock()
if not force and now - lastEquipTime < 2 then return end
local bestBait, bestRaw, bestLuck, bestCount = GetBestOwnedBait()
if not bestBait or bestCount <= 0 then
if force then
pcall(function()
Library:Notify({
Title = "Tự trang bị mồi",
Content = "Không tìm thấy mồi trong túi đồ",
Duration = 3
})
end)
end
return
end
local curEquipped = GetEquippedBaitName()
local curQty = GetSlot2Quantity()
if not force and curEquipped == bestBait and curQty > 0 then
return
end
lastEquipTime = now
local ev = EquipBaitEvent or (Events and Events:FindFirstChild("EquipBait")) or (Events and Events:WaitForChild("EquipBait", 5))
if ev then
pcall(function()
if ev:IsA("RemoteFunction") then
SafeInvoke(ev, 5, bestBait)
elseif ev:IsA("RemoteEvent") then
ev:FireServer(bestBait)
else
SafeInvoke(ev, 5, bestBait)
end
end)
task.delay(0.3, function()
local checkEq = GetEquippedBaitName()
local checkQ = GetSlot2Quantity()
if checkQ <= 0 and checkEq ~= bestBait then
pcall(function()
if ev:IsA("RemoteFunction") then
SafeInvoke(ev, 5, bestBait)
elseif ev:IsA("RemoteEvent") then
ev:FireServer(bestBait)
else
SafeInvoke(ev, 5, bestBait)
end
end)
end
end)
end
pcall(function()
Library:Notify({
Title = "Tự trang bị mồi",
Content = "Đã trang bị " .. bestBait .. " - Luck " .. bestLuck .. "%",
Duration = 3
})
end)
end
LocalPlayer.CharacterAdded:Connect(function()
lastEquipTime = 0
end)
end
do
local lastDailyAttempt = 0
local DAILY_COOLDOWN = 30
local function findRemote(names)
for _, name in ipairs(names) do
local r = Events:FindFirstChild(name)
if r then return r end
end
for _, name in ipairs(names) do
local r = ReplicatedStorage:FindFirstChild(name, true)
if r then return r end
end
return nil
end
local function TryClaimDaily()
local claimRemote = findRemote({
"ClaimDailyQuest", "ClaimDailyReward", "ClaimDaily",
"DailyQuestClaim", "DailyRewardClaim", "ClaimDailyTask",
"DailyQuest", "DailyReward",
})
if claimRemote then
if claimRemote:IsA("RemoteFunction") then
pcall(function() SafeInvoke(claimRemote, 5) end)
else
pcall(function() claimRemote:FireServer() end)
end
end
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local mg = pg and pg:FindFirstChild("MainGui")
local menu = mg and mg:FindFirstChild("Menu")
local questMenu = menu and menu:FindFirstChild("Quest")
if not questMenu then return end
local function clickButton(container, names)
for _, name in ipairs(names) do
local btn = container:FindFirstChild(name, true)
if btn and btn:IsA("GuiButton") and btn.Visible then
local fireClick = btn.MouseButton1Click
if fireClick then
pcall(function() fireClick:Fire() end)
task.wait(0.15)
end
end
end
end
clickButton(questMenu, { "DailyQuest", "Daily Quest", "Daily", "DailyTab" })
task.wait(0.3)
local function tryClaimButtons(root)
if not root then return end
local claimed = 0
for _, descendant in ipairs(root:GetDescendants()) do
if descendant:IsA("GuiButton") and descendant.Visible then
local name = string.lower(descendant.Name)
if name == "claim" or name == "claimbtn" or name == "claimbutton"
or name == "checkmark" or name == "done" or name == "collect"
or name == "collectbtn" or name == "completebtn"
or string.find(name, "claim", 1, true)
or string.find(name, "collect", 1, true) then
local parent = descendant.Parent
local completed = false
if parent then
for _, child in ipairs(parent:GetDescendants()) do
if child:IsA("TextLabel") then
local t = child.Text
local a, b = t:match("(%d+)/(%d+)")
if a and b and tonumber(a) >= tonumber(b) then
completed = true
break
end
end
end
end
if completed or descendant.BackgroundTransparency < 0.9 then
pcall(function() descendant.MouseButton1Click:Fire() end)
claimed = claimed + 1
task.wait(0.2)
end
end
end
end
return claimed
end
local dailyPanel = questMenu:FindFirstChild("DailyQuest", true)
or questMenu:FindFirstChild("Daily Quest", true)
or questMenu:FindFirstChild("Daily", true)
tryClaimButtons(dailyPanel or questMenu)
local rewardPanel = questMenu:FindFirstChild("DailyReward", true)
or questMenu:FindFirstChild("Daily Reward", true)
if rewardPanel then
local claimBtn = rewardPanel:FindFirstChild("Claim", true)
or rewardPanel:FindFirstChild("ClaimBtn", true)
or rewardPanel:FindFirstChild("CollectBtn", true)
if claimBtn and claimBtn:IsA("GuiButton") and claimBtn.Visible then
pcall(function() claimBtn.MouseButton1Click:Fire() end)
end
end
end
_G.StepDailyQuest = function()
if not Config.AutoDailyQuest then return end
if os.clock() - lastDailyAttempt < DAILY_COOLDOWN then return end
lastDailyAttempt = os.clock()
task.spawn(TryClaimDaily)
end
end
task.spawn(function()
while task.wait(1) do
pcall(function()
if Config.AutoTicketQuest then
StepSmartTicketQuest()
end
if type(_G.StepDailyQuest) == "function" then
_G.StepDailyQuest()
end
if Config.AutoEquipBestBait then
StepAutoEquipBestBait()
end
end)
end
end)
function GetBuyableBaits()
local list = {}
local seen = {}
local baitFolder = Info:FindFirstChild("Bait")
if baitFolder then
for _, child in ipairs(baitFolder:GetChildren()) do
local data = GetModuleData(child)
if data and not data.Ingredient then
seen[child.Name] = true
table.insert(list, child.Name)
end
end
end
local itemFolder = Info:FindFirstChild("Item")
if itemFolder then
for _, child in ipairs(itemFolder:GetChildren()) do
if not seen[child.Name] then
local data = GetModuleData(child)
if data and data.Type == "Bait" and not data.Ingredient then
seen[child.Name] = true
table.insert(list, child.Name)
end
end
end
end
table.sort(list)
return list
end
end
local function GetCraftableBaits()
local list = {}
local baitFolder = Info:FindFirstChild("Bait")
if baitFolder then
for _, child in ipairs(baitFolder:GetChildren()) do
local data = GetModuleData(child)
if data and data.Ingredient then
table.insert(list, child.Name)
end
end
end
table.sort(list)
return list
end
local function GetCraftableRods()
local list = {}
local invFolder = Info:FindFirstChild("Inventory")
if invFolder then
for _, child in ipairs(invFolder:GetChildren()) do
local data = GetModuleData(child)
if data and data.Ingredient and data.Type == "Fishing Rod" then
table.insert(list, child.Name)
end
end
end
table.sort(list)
return list
end
local IslandTargets = {}
local CanonicalIslandOrder = {
["Beginning Isle"] = 1,
["Bamboo Isle"] = 2,
["Fallout Isle"] = 3,
["Sovereign Isle"] = 4,
["Perch Isle"] = 5,
["Frost Isle"] = 6,
["Coconut Isle"] = 7,
["Amber Isle"] = 8,
["Battlefield Isle"] = 9,
["Mistpeak Isle"] = 10,
["World Angler Isle"] = 11,
["Weather Isle"] = 12,
["Mystic Reef Isle"] = 13
}
local CanonicalIslandPower = {
["Beginning Isle"] = 1,
["Bamboo Isle"] = 19,
["Fallout Isle"] = 32,
["Sovereign Isle"] = 39,
["Perch Isle"] = 48,
["Frost Isle"] = 55,
["Coconut Isle"] = 65,
["Amber Isle"] = 75,
["Battlefield Isle"] = 90,
["Mistpeak Isle"] = 100,
["World Angler Isle"] = 100,
["Weather Isle"] = 100,
["Mystic Reef Isle"] = 100
}
local function GetCanonicalIslandRank(name)
if CanonicalIslandOrder[name] then
return CanonicalIslandOrder[name]
end
local lowerName = string.lower(name)
for k, rank in pairs(CanonicalIslandOrder) do
local lk = string.lower(k)
if lowerName == lk or string.find(lowerName, lk, 1, true) or string.find(lk, lowerName, 1, true) then
return rank
end
end
return nil
end
local function GetCanonicalIslandPower(name)
if CanonicalIslandPower[name] then
return CanonicalIslandPower[name]
end
local lowerName = string.lower(name)
for k, pwr in pairs(CanonicalIslandPower) do
local lk = string.lower(k)
if lowerName == lk or string.find(lowerName, lk, 1, true) or string.find(lk, lowerName, 1, true) then
return pwr
end
end
return nil
end
local function GetIslandList()
local rawIslands = {}
local seen = {}
table.clear(IslandTargets)
local sp = workspace:FindFirstChild("Spawnpoint")
if not sp then return {} end
local startPart = sp:FindFirstChild("Beginning Isle")
local startPos = startPart and GetModelPart(startPart) and GetModelPart(startPart).Position or Vector3.zero
local compassOrder = {}
local compassPower = {}
if MainGui then
local menu = MainGui:FindFirstChild("Menu")
local compass = menu and menu:FindFirstChild("Compass")
local areaList = compass and compass:FindFirstChild("AreaList")
if areaList then
for _, item in ipairs(areaList:GetChildren()) do
if item:IsA("GuiObject") and item:FindFirstChild("Track") then
local powerVal = nil
for _, desc in ipairs(item:GetDescendants()) do
if desc:IsA("TextLabel") and desc.Text then
local m = string.match(desc.Text, "Power:%s*(%d+)")
if m then
powerVal = tonumber(m)
break
end
end
end
if powerVal then
compassPower[item.Name] = powerVal
end
local orderScore = (powerVal or 999) * 1000 + (item.LayoutOrder or 0)
compassOrder[item.Name] = orderScore
end
end
end
end
for _, child in ipairs(sp:GetChildren()) do
local part = GetModelPart(child)
if part and not seen[child.Name] then
seen[child.Name] = true
local rank = GetCanonicalIslandRank(child.Name)
local weight
if rank then
weight = rank
elseif compassOrder[child.Name] then
weight = 1000 + compassOrder[child.Name]
else
weight = 1e7 + (part.Position - startPos).Magnitude
end
local pwr = compassPower[child.Name] or GetCanonicalIslandPower(child.Name)
table.insert(rawIslands, {
name = child.Name,
part = part,
weight = weight,
power = pwr
})
end
end
table.sort(rawIslands, function(a, b)
if a.weight ~= b.weight then
return a.weight < b.weight
end
return a.name < b.name
end)
local list = {}
for _, entry in ipairs(rawIslands) do
local label = entry.power and (entry.name .. " | " .. tostring(entry.power)) or entry.name
IslandTargets[label] = entry.part
IslandTargets[entry.name] = entry.part
table.insert(list, label)
end
return list
end
local function TeleportToIsland(islandName)
if not islandName or islandName == "" then return end
if not IslandTargets[islandName] then
GetIslandList()
end
local targetPart = IslandTargets[islandName]
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if hrp and targetPart then
hrp.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
end
end
local NPCTargets = {}
local function GetNPCList()
local list = {}
local seen = {}
table.clear(NPCTargets)
local function addNPC(name, part)
if not name or name == "" then return end
local norm = string.lower(string.gsub(name, "%s+", ""))
if norm == "longdiaohai" then
name = "Long DiaoHai"
end
if part and part:IsDescendantOf(workspace) then
NPCTargets[name] = part
NPCTargets[norm] = part
end
if not seen[norm] then
seen[norm] = true
table.insert(list, name)
end
end
for _, folderName in ipairs({"Merchant", "NPCDialogue", "NPCPVP", "NPC", "BossSetUp"}) do
local f = workspace:FindFirstChild(folderName) or ReplicatedStorage:FindFirstChild(folderName)
if f then
for _, child in ipairs(f:GetChildren()) do
local name = tostring(child.Name)
if name ~= "" and name ~= "Lamp" and name ~= "Boss" and name ~= "God" then
local wsFolder = workspace:FindFirstChild(folderName)
local liveModel = wsFolder and wsFolder:FindFirstChild(name)
local part = liveModel and GetModelPart(liveModel)
addNPC(name, part)
elseif name == "Boss" or name == "God" then
for _, b in ipairs(child:GetChildren()) do
local bName = tostring(b.Name)
if bName ~= "" and bName ~= "God" then
local wsFolder = workspace:FindFirstChild(folderName)
local wsSub = wsFolder and wsFolder:FindFirstChild(name)
local liveSub = wsSub and wsSub:FindFirstChild(bName)
local part = liveSub and GetModelPart(liveSub)
addNPC(bName, part)
end
end
end
end
end
end
local godFolder = workspace:FindFirstChild("God") or ReplicatedStorage:FindFirstChild("God")
if godFolder then
for _, child in ipairs(godFolder:GetChildren()) do
local name = tostring(child.Name)
if name ~= "" and name ~= "Lamp" and name ~= "God" then
local liveModel = workspace:FindFirstChild("God") and workspace.God:FindFirstChild(name)
local part = liveModel and GetModelPart(liveModel)
addNPC(name, part)
end
end
end
addNPC("Long DiaoHai")
local priorityOrder = {
"The Shadow", "TheShadow", "Shadow", "???",
"Taoist", "Taosi",
"Maoshan", "Maosan",
"Long DiaoHai", "LongDiaoHai", "Longdiaohai",
"Enzo",
"Blue",
"Green",
"Yellow",
"Nanjiang",
"Zeng Tianguo"
}
local priorityRank = {}
for rank, name in ipairs(priorityOrder) do
local lower = string.lower(string.gsub(name, "%s+", ""))
if not priorityRank[lower] then
priorityRank[lower] = rank
end
end
local function getRank(name)
local lower = string.lower(string.gsub(tostring(name), "%s+", ""))
return priorityRank[lower] or 9999
end
table.sort(list, function(a, b)
local rankA = getRank(a)
local rankB = getRank(b)
if rankA ~= rankB then
return rankA < rankB
end
return tostring(a):lower() < tostring(b):lower()
end)
return list
end
local function FindLooseNPCPart(npcName, lowerNpc)
local function norm(text)
return string.lower((string.gsub(tostring(text or ""), "[%s_%-]+", "")))
end
local want = norm(npcName)
if want == "" then
return nil
end
local color
for _, c in ipairs({ "blue", "green", "yellow" }) do
if string.find(want, c, 1, true) then
color = c
break
end
end
local anySpirit = string.find(want, "spirit", 1, true) ~= nil or want == "god" or want == "gods"
local char = LocalPlayer.Character or cachedChar
local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
local best, bestDist
local function consider(inst, inGod)
if not (inst:IsA("Model") or inst:IsA("BasePart")) then
return
end
local name = norm(inst.Name)
local attr = norm(inst:GetAttribute("Name"))
local hit = (name == want or attr == want)
if not hit and color and (name == color or attr == color) then
hit = true
end
if not hit and anySpirit and not color then
hit = inGod and (inst.Parent and inst.Parent.Name == "God") or string.find(name, "spirit", 1, true) ~= nil
end
if not hit and #want >= 4 then
hit = string.find(name, want, 1, true) ~= nil or (#name >= 4 and string.find(want, name, 1, true) ~= nil)
end
if not hit then
return
end
local part = GetModelPart(inst)
if part and part:IsDescendantOf(workspace) then
local dist = hrp and (part.Position - hrp.Position).Magnitude or 0
if not best or dist < bestDist then
best, bestDist = part, dist
end
end
end
local godFolder = workspace:FindFirstChild("God")
if godFolder then
for _, inst in ipairs(godFolder:GetDescendants()) do
consider(inst, true)
end
end
if not best then
for _, inst in ipairs(workspace:GetDescendants()) do
consider(inst, false)
end
end
return best
end
local function TeleportToNPC(npcName)
if not npcName or npcName == "" then return end
local lowerNpc = string.lower(string.gsub(tostring(npcName), "%s+", ""))
local targetPart = nil
if lowerNpc == "blue" or lowerNpc == "green" or lowerNpc == "yellow" then
local godFolder = workspace:FindFirstChild("God")
if godFolder then
for _, child in ipairs(godFolder:GetChildren()) do
local cLower = string.lower(string.gsub(tostring(child.Name), "%s+", ""))
if cLower == lowerNpc then
targetPart = GetModelPart(child)
if targetPart and targetPart:IsDescendantOf(workspace) then
break
end
end
end
end
if not targetPart then
for _, child in ipairs(workspace:GetChildren()) do
local cLower = string.lower(string.gsub(tostring(child.Name), "%s+", ""))
if cLower == lowerNpc then
local p = GetModelPart(child)
if p and p:IsDescendantOf(workspace) then
targetPart = p
break
end
end
end
end
elseif string.find(lowerNpc, "longdiaohai") or lowerNpc == "enzo" then
local safeCF = GetBossFarmCFrame(string.find(lowerNpc, "longdiaohai") ~= nil)
local safeChar = LocalPlayer.Character or cachedChar
local safeHrp = (safeChar and safeChar:FindFirstChild("HumanoidRootPart")) or cachedHrp
if safeHrp and safeCF then
safeHrp.AssemblyLinearVelocity = Vector3.zero
safeHrp.AssemblyAngularVelocity = Vector3.zero
safeHrp.CFrame = safeCF
return
end
end
local candidates = {}
if not targetPart then
for _, folderName in ipairs({"NPC", "Merchant", "NPCDialogue", "NPCPVP", "God", "BossSetUp"}) do
local wsFolder = workspace:FindFirstChild(folderName)
if wsFolder then
for _, desc in ipairs(wsFolder:GetDescendants()) do
if (desc:IsA("Model") or desc:IsA("BasePart")) and not desc:IsA("Folder") and (desc.Name == npcName or desc:GetAttribute("Name") == npcName) and desc.Name ~= "God" then
local p = GetModelPart(desc)
if p and p:IsDescendantOf(workspace) then
table.insert(candidates, { folder = folderName, part = p })
end
end
end
end
end
end
if not targetPart and #candidates == 0 then
local directWs = workspace:FindFirstChild(npcName)
if directWs then
local p = GetModelPart(directWs)
if p and p:IsDescendantOf(workspace) then
targetPart = p
end
end
end
if #candidates > 0 then
if (npcName == "Maoshan" or npcName == "Taoist") and #candidates > 1 then
local daShixiong = workspace:FindFirstChild("Da Shixiong", true)
local dsPart = daShixiong and GetModelPart(daShixiong)
for _, cand in ipairs(candidates) do
if cand.folder == "NPC" then
targetPart = cand.part
break
end
if dsPart and (cand.part.Position - dsPart.Position).Magnitude > 15 then
targetPart = cand.part
break
end
end
end
if not targetPart then
targetPart = candidates[1].part
end
end
if not targetPart or not targetPart:IsDescendantOf(workspace) then
local cached = NPCTargets[npcName] or NPCTargets[lowerNpc]
if cached and cached:IsDescendantOf(workspace) then
targetPart = cached
end
end
if not targetPart or not targetPart:IsDescendantOf(workspace) then
targetPart = FindLooseNPCPart(npcName, lowerNpc)
end
if not targetPart or not targetPart:IsDescendantOf(workspace) then
pcall(function()
Library:Notify({
Title = "Dịch chuyển đến NPC",
Content = npcName .. " has not spawned on the map yet!",
Duration = 4
})
end)
return
end
local char = LocalPlayer.Character or cachedChar
local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
if hrp and targetPart then
hrp.CFrame = targetPart.CFrame * CFrame.new(0, 3, -4)
end
end
local function GetPlayerList()
local list = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
table.insert(list, plr.Name)
end
end
table.sort(list, function(a, b)
return string.lower(a) < string.lower(b)
end)
return list
end
local function TeleportToPlayer(targetName)
if not targetName or targetName == "" then return end
local targetPlr = Players:FindFirstChild(targetName)
if not targetPlr then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and (string.lower(plr.Name) == string.lower(targetName) or string.lower(plr.DisplayName) == string.lower(targetName)) then
targetPlr = plr
break
end
end
end
if not targetPlr then
pcall(function()
Library:Notify({
Title = "Dịch chuyển người chơi",
Content = "Người chơi " .. tostring(targetName) .. " không tìm thấy!",
Duration = 3
})
end)
return
end
local tChar = targetPlr.Character
local tHrp = tChar and (tChar:FindFirstChild("HumanoidRootPart") or tChar:FindFirstChild("Torso") or tChar:FindFirstChild("UpperTorso"))
if not tHrp then
pcall(function()
Library:Notify({
Title = "Dịch chuyển người chơi",
Content = targetPlr.Name .. " has no character spawned!",
Duration = 3
})
end)
return
end
local char = LocalPlayer.Character or cachedChar
local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
if hrp then
hrp.CFrame = tHrp.CFrame * CFrame.new(0, 2, 3)
end
end
local KnownCodes = {
"HWF",
"Welcome",
"80KLikes",
"55MVisits",
"VermilionBird",
"23KActives"
}
local function RedeemAllCodes()
task.spawn(function()
local codeSet = {}
for _, c in ipairs(KnownCodes) do
codeSet[c] = true
end
local function scanContainer(container)
if not container then return end
if container:IsA("ModuleScript") then
local ok, data = pcall(require, container)
if ok and type(data) == "table" then
for k, v in pairs(data) do
if type(k) == "string" then codeSet[k] = true end
if type(v) == "string" then codeSet[v] = true end
end
end
end
for _, child in ipairs(container:GetChildren()) do
codeSet[child.Name] = true
if child:IsA("StringValue") and child.Value ~= "" then
codeSet[child.Value] = true
end
end
end
scanContainer(Info:FindFirstChild("Code"))
scanContainer(Info:FindFirstChild("Codes"))
scanContainer(PlayerData:FindFirstChild("Code"))
scanContainer(PlayerData:FindFirstChild("Codes"))
for code in pairs(codeSet) do
pcall(function()
RedeemCodeEvent:FireServer(code)
end)
task.wait(0.15)
end
end)
end
local function OpenMenuFrameRemotely(frameName)
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local mg = (pg and pg:FindFirstChild("MainGui")) or MainGui
local menu = mg and mg:FindFirstChild("Menu")
if not menu then return false end
local target = menu:FindFirstChild(frameName)
if not target and (string.lower(frameName) == "trait" or string.find(string.lower(frameName), "trait")) then
for _, child in pairs(menu:GetChildren()) do
local lName = string.lower(child.Name)
if string.find(lName, "trait") or string.find(lName, "reroll") then
target = child
frameName = child.Name
break
end
end
if not target then
for _, desc in pairs(mg:GetDescendants()) do
if desc:IsA("Frame") then
local lName = string.lower(desc.Name)
if string.find(lName, "trait") or string.find(lName, "reroll") then
target = desc
break
end
end
end
end
end
if not target then return false end
for _, child in pairs(menu:GetChildren()) do
if child:IsA("Frame") and child.Name ~= "Info" and child.Name ~= "Black" and child.Name ~= "Dialogue" then
if child == target or child.Name == frameName then
child.Visible = not child.Visible
else
child.Visible = false
end
end
end
if target.Parent ~= menu then
target.Visible = not target.Visible
end
return target.Visible
end
local OriginalLighting = {
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
FogEnd = Lighting.FogEnd,
FogStart = Lighting.FogStart,
GlobalShadows = Lighting.GlobalShadows,
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient
}
local OriginalAtmosphere = {}
for _, child in ipairs(Lighting:GetChildren()) do
if child:IsA("Atmosphere") then
OriginalAtmosphere[child] = {
Density = child.Density,
Haze = child.Haze,
Glare = child.Glare
}
end
end
local applyingLighting = false
local function ApplyLightingSettings()
if applyingLighting then return end
applyingLighting = true
pcall(function()
if Config.FullBright then
Lighting.Brightness = 2
Lighting.ClockTime = 14
Lighting.GlobalShadows = false
Lighting.Ambient = Color3.fromRGB(255, 255, 255)
Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
end
if Config.NoFog then
Lighting.FogStart = 100000
Lighting.FogEnd = 100000
for _, child in ipairs(Lighting:GetChildren()) do
if child:IsA("Atmosphere") then
if not OriginalAtmosphere[child] then
OriginalAtmosphere[child] = {
Density = child.Density,
Haze = child.Haze,
Glare = child.Glare
}
end
child.Density = 0
child.Haze = 0
child.Glare = 0
end
end
end
end)
applyingLighting = false
end
local function RestoreFullBright()
applyingLighting = true
pcall(function()
Lighting.Brightness = OriginalLighting.Brightness
Lighting.ClockTime = OriginalLighting.ClockTime
Lighting.GlobalShadows = OriginalLighting.GlobalShadows
Lighting.Ambient = OriginalLighting.Ambient
Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
end)
applyingLighting = false
end
local function RestoreNoFog()
applyingLighting = true
pcall(function()
Lighting.FogStart = OriginalLighting.FogStart
Lighting.FogEnd = OriginalLighting.FogEnd
for atm, orig in pairs(OriginalAtmosphere) do
if atm and atm.Parent then
atm.Density = orig.Density
atm.Haze = orig.Haze
atm.Glare = orig.Glare
end
end
end)
applyingLighting = false
end
Lighting.Changed:Connect(function()
if Config.FullBright or Config.NoFog then
ApplyLightingSettings()
end
end)
ApplyLightingSettings()
local DISCORD_INVITE = "https://discord.gg/QPux5hHVY"
local Window = Library:CreateWindow({
Name = "UZEX Hub",
Subtitle = "Heavyweigh Fishing",
Icon = Library.Assets.Logo,
Size = UDim2.fromOffset(640, 460),
MinSize = Vector2.new(480, 360),
SidebarWidth = 170,
DefaultTheme = "Taichi",
ToggleUIKeybind = Enum.KeyCode.LeftControl,
ConfigurationSaving = { Enabled = false, FolderName = SAVE_FOLDER },
SaveSize = false,
Home = {
Name = "Trang chủ",
Title = "UZEX Hub",
Desc = "Heavyweigh Fishing",
Discord = DISCORD_INVITE,
DiscordTitle = "UZEX Hub Discord",
DiscordIcon = "message-circle",
Features = false,
Stats = {
{ Key = "Level", Label = "Level", Value = "-", Color = Color3.fromRGB(206, 172, 108) },
{ Key = "Balance", Label = "Balance", Value = "-", Color = Color3.fromRGB(130, 172, 178) },
{ Key = "Session", Label = "Session", Value = "-", Color = Color3.fromRGB(150, 182, 150) },
{ Key = "Rod", Label = "Rod", Value = "-", Color = Color3.fromRGB(240, 212, 60) },
{ Key = "Crystal", Label = "Crystal", Value = "-", Color = Color3.fromRGB(92, 190, 240) },
{ Key = "Essence", Label = "Essence", Value = "-", Color = Color3.fromRGB(240, 100, 190) },
{ Key = "Bait", Label = "Bait", Value = "-", Color = Color3.fromRGB(120, 200, 120) },
{ Key = "FishCaught", Label = "Fish Caught", Value = "-", Color = Color3.fromRGB(212, 170, 72) },
{ Key = "Ticket", Label = "Ticket", Value = "-", Color = Color3.fromRGB(172, 132, 222) },
{ Key = "TraitReroll", Label = "Trait Reroll", Value = "-", Color = Color3.fromRGB(232, 132, 132) },
{ Key = "HeaviestFish", Label = "Heaviest Fish", Value = "-", Color = Color3.fromRGB(236, 166, 50) },
{ Key = "BaseHP", Label = "Base HP", Value = "-", Color = Color3.fromRGB(226, 90, 90) },
},
StatsTitle = "Session",
},
Backdrop = {
Weather = "Snow",
Mode = "Screen",
Tint = 0.65,
Dim = true,
Density = 1,
Speed = 1,
},
Loading = false,
UnsupportedExecutor = false,
ToggleButton = false,
OpenButton = false
})
local Tabs = {
Fishing = Window:CreateTab({ Name = "Câu cá", Icon = "fish" }),
Main = Window:CreateTab({ Name = "Nhiệm vụ", Icon = "home" }),
LimitedEvent = Window:CreateTab({ Name = "Sự kiện giới hạn", Icon = "gift" }),
Teleport = Window:CreateTab({ Name = "Dịch chuyển", Icon = "map-pin" }),
Hop = Window:CreateTab({ Name = "Chuyển server", Icon = "server" }),
Shop = Window:CreateTab({ Name = "Cửa hàng", Icon = "shopping-cart" }),
Upgrade = Window:CreateTab({ Name = "Nâng cấp", Icon = "arrow-up" }),
PVP = Window:CreateTab({ Name = "PVP", Icon = "swords" }),
Misc = Window:CreateTab({ Name = "Khác", Icon = "layers" }),
Settings = Window:CreateTab({ Name = "Cài đặt", Icon = "settings" })
}
task.spawn(function() -- nằm trong hàm riêng vì Lua chỉ cho tối đa 200 biến local trong một hàm
local bootAt = os.clock()
local HOP_FILE = "UZEXHub/server-hop-visited.json"
local function Notify(title, content, duration)
pcall(function()
Library:Notify({ Title = title, Content = content, Duration = duration or 3 })
end)
end
local function Norm(text)
return (string.lower(tostring(text or "")):gsub("[_%-]+", " "):gsub("%s+", " "))
end
local trackerPaths = {
taoist = { { "NPC", "Function", "Taoist" }, { "NPC", "Taoist" }, { "world", "NPC", "Taoist" } },
maoshan = { { "NPC", "Function", "Maoshan" }, { "NPC", "Maoshan" }, { "world", "NPC", "Maoshan" } },
}
local trackerNames = {
taoist = { taoist = true },
maoshan = { maoshan = true, ["mao shan"] = true },
spirit = { ["god spirit"] = true, ["spirit god"] = true },
}
local function FindAtPath(path)
local node = workspace
for _, name in ipairs(path) do
node = node and node:FindFirstChild(name)
if not node then return nil end
end
return node
end
-- NPC nằm ở chỗ lạ: quét bản đồ chạy nền mỗi 45 giây, chia nhỏ theo khung hình nên không khựng
local trackerOfName = UzexFilter.ByName(function(name)
local n = Norm(name)
for kind, names in pairs(trackerNames) do
if names[n] then return kind end
end
return nil
end)
local deep = {}
local function DeepScan()
local roots, hit, n = {}, {}, 0
for _, name in ipairs({ "NPC", "Map", "World" }) do
local root = workspace:FindFirstChild(name)
if root then table.insert(roots, root) end
end
if #roots == 0 then table.insert(roots, workspace) end
local chars = workspace:FindFirstChild("Characters")
if chars then table.insert(roots, chars) end
for _, root in ipairs(roots) do
for _, inst in ipairs(root:GetDescendants()) do
local kind = trackerOfName(inst.Name)
-- trong Characters chỉ tìm Spirit, vì người chơi cũng có thể đặt tên là Taoist
if kind and not hit[kind] and (root ~= chars or kind == "spirit") then hit[kind] = inst end
n = n + 1
if n % 2500 == 0 then task.wait() end
end
end
deep = hit
end
local function FindTracker(kind)
for _, path in ipairs(trackerPaths[kind] or {}) do
local hit = FindAtPath(path)
if hit then return hit end
end
local hit = deep[kind]
return hit and hit:IsDescendantOf(workspace) and hit or nil
end
local function LoadVisited()
local data = { hour = os.date("!*t").hour, ids = {} }
pcall(function()
if isfile and isfile(HOP_FILE) then
local dec = HttpService:JSONDecode(readfile(HOP_FILE))
if type(dec) == "table" and dec.hour == data.hour and type(dec.ids) == "table" then
data = dec
end
end
end)
return data
end
local function SaveVisited(data)
pcall(function()
if writefile then
writefile(HOP_FILE, HttpService:JSONEncode(data))
end
end)
end
local function GetWeatherList()
local list = {}
pcall(function()
local clientMod = ReplicatedStorage:FindFirstChild("ClientModule")
local wScript = clientMod and clientMod:FindFirstChild("Weather")
local wFolder = wScript and wScript:FindFirstChild("Weather")
if not wFolder then return end
for _, child in ipairs(wFolder:GetChildren()) do
if child:IsA("ModuleScript") or child:IsA("Folder") then
local lower = string.lower(child.Name)
if lower ~= "clear" and not string.find(lower, "blood", 1, true) then
table.insert(list, child.Name)
end
end
end
end)
if #list == 0 then
list = { "Rain", "Thunderstorm", "Snow", "Fog", "Windy", "Cloudy", "Solar Eclipse" }
else
table.sort(list)
end
return list
end
local function CleanWeatherText(text)
text = tostring(text or ""):gsub("<[^>]+>", "")
text = text:gsub("^%s*[Ww]eather%s*:?%s*", "")
return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end
local function WeatherLabel()
local gui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
local i1 = gui and gui:FindFirstChild("Info")
local i2 = i1 and i1:FindFirstChild("Info")
local w = i2 and i2:FindFirstChild("Weather")
return w and w:FindFirstChild("Value")
end
local function ReadWeatherSources()
local sources = {}
local attr = workspace:GetAttribute("Weather")
if attr ~= nil and tostring(attr) ~= "" then
table.insert(sources, CleanWeatherText(attr))
end
pcall(function()
local v = WeatherLabel()
if not v then return end
local raw
if v:IsA("TextLabel") or v:IsA("TextButton") then
raw = v.Text
else
raw = v.Value
end
local text = CleanWeatherText(raw)
if text ~= "" and not table.find(sources, text) then
table.insert(sources, text)
end
end)
return sources
end
local weatherNames = GetWeatherList()
local function WordsOf(text)
local t = string.lower(tostring(text or ""))
t = t:gsub("%b()", " "):gsub("%b[]", " ")
t = t:gsub("[^%a]+", " ")
t = t:gsub("^%s+", ""):gsub("%s+$", "")
return t
end
local weatherEntries = {}
for _, name in ipairs(weatherNames) do
local words = WordsOf(name)
if words ~= "" then
table.insert(weatherEntries, { words = words, key = (words:gsub("%s+", "")) })
end
end
table.sort(weatherEntries, function(x, y) return #x.words > #y.words end)
local function CanonicalWeather(text)
local words = WordsOf(text)
if words == "" then return "" end
for _, e in ipairs(weatherEntries) do
if words == e.words or string.sub(words, 1, #e.words + 1) == e.words .. " " then
return e.key
end
end
local first = words:match("^(%a+)")
for _, e in ipairs(weatherEntries) do
if not e.words:find(" ", 1, true) and #e.words >= 3 and first
and (first == e.words .. "y" or first == e.words .. "gy" or first == e.words .. "ing") then
return e.key
end
end
return (words:gsub("%s+", ""))
end
local function L(vi, en)
return (Library.Language == "English") and en or vi
end
local LIST_EVENTS = { "Taoist", "Maoshan", "Spirit", "Weather", "Vermilion Birdblood", "Black Tortoise Bloodline" }
local function IsListEvent(name)
return table.find(LIST_EVENTS, name) ~= nil
end
-- Địa chỉ máy chủ chạy hop_feed.py. Đổi máy chủ hoặc cổng thì chỉ sửa dòng này.
local HOP_FEED_URL = "http://78.154.103.26:15445"
if Config.HopFeedUrl ~= HOP_FEED_URL then
Config.HopFeedUrl = HOP_FEED_URL -- thay địa chỉ cũ còn lưu trong máy người chơi
SaveConfig()
end
if not IsListEvent(Config.HopListEvent) then
Config.HopListEvent = "Taoist"
end
local weatherPretty = {}
for _, n in ipairs(weatherNames) do
weatherPretty[(WordsOf(n):gsub("%s+", ""))] = n
end
local function RequestFn()
return (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
end
local function FeedBase()
local url = (tostring(Config.HopFeedUrl or ""):gsub("%s+", ""))
url = (url:gsub("/+$", ""))
if not url:match("^https?://") then return nil end
return url
end
local function FeedCall(method, path, body)
local base, fn = FeedBase(), RequestFn()
if not base or not fn then return nil end
local ok, res = pcall(fn, {
Url = base .. path,
Method = method,
Headers = { ["Content-Type"] = "application/json", ["ngrok-skip-browser-warning"] = "1" },
Body = body and HttpService:JSONEncode(body) or nil,
})
if not ok or type(res) ~= "table" then return nil end
local code = tonumber(res.StatusCode or res.Status)
if code and (code < 200 or code >= 300) then return nil end
local data
pcall(function() data = HttpService:JSONDecode(res.Body) end)
return type(data) == "table" and data or nil
end
-- NPC đứng một chỗ nên ở xa có thể chưa tải tới. Boss thì đi kèm thời tiết nên ở đâu cũng biết
local NPC_EVENTS = { Taoist = true, Maoshan = true, Spirit = true }
local BEAST_EVENTS = { ["Vermilion Birdblood"] = "vermilion", ["Black Tortoise Bloodline"] = "tortoise" }
-- Game báo có gì đổi thì Touch() để xem lại ngay, khỏi đợi lượt kiểm tra 3 giây
local dirtyAt, dirtyFirst
local urgent = false -- true: gửi luôn, không chờ khoảng cách tối thiểu giữa hai lần báo
local function Touch()
dirtyAt = os.clock()
dirtyFirst = dirtyFirst or dirtyAt
end
local known = {} -- NPC đã báo lên feed: tên -> { pos, dist, at }
local streaming = true
pcall(function() streaming = workspace.StreamingEnabled end)
local function DistanceTo(pos)
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
return hrp and pos and (hrp.Position - pos).Magnitude or nil
end
-- Không thấy NPC nữa: vẫn đứng gần thì chắc chắn là hết, đã đi xa thì có thể do bản đồ không tải tới
local function SureGone(k)
if streaming == false or os.clock() - k.at > 600 then return true end
local dist = DistanceTo(k.pos)
return dist ~= nil and dist < math.max(200, (k.dist or 0) + 50)
end
-- ===== Chat của game: NPC ra thì game báo trong chat, nên đứng đâu cũng biết =====
-- heard: NPC nghe được từ chat, tên -> { event, color, island, at }
-- lines: câu chat gửi về feed, in ra console để chủ hub xem script hiểu đúng chưa
local Chat = { heard = {}, lines = {}, sent = {}, total = 0 }
do
local STAY = 600 -- Taoist, Maoshan và Spirit ở lại khoảng 10 phút rồi đi
local NAMES = { -- chữ trong câu -> event
{ " taoist", "Taoist" }, { " mao ?shan", "Maoshan" }, { " spirits? ", "Spirit" },
{ " tortoise", "Black Tortoise Bloodline" }, { " vermilion", "Vermilion Birdblood" }, { " birdblood", "Vermilion Birdblood" },
}
local LEFT = { " has left ", " has gone ", " is gone ", " has vanished ", " has disappeared ", " has despawned ", " has departed " }
local CAME = { " appeared ", " spawned ", " arrived ", " emerged ", " descended ", " awakened ", " awoken ", " has come ", " is here ", " are here ", " s here ", " showed up " }
local GONE = { " left ", " leav", " gone ", " vanish", " disappear", " despawn", " depart", " expire", " ended ", " defeated ", " slain ", " killed " }
-- nói chung chung (mẹo chơi) hoặc chuyện chưa xảy ra
local GENERAL = { " will ", " soon ", " about to ", " going to ", " next ", " every ", " each ", " any ", " can ", " may ", " if ", " when ", " except ", " chance ", " tip ", " tips " }
-- chuyện của một người chơi: câu được cá, mua đồ, quay thưởng, được ban phước...
local SOMEONE = { " caught ", " catch", " obtain", " bought ", " purchas", " summon", " unlock", " rolled ", " hooked ", " kg ", " bless", " pray", " reward", " receiv", " quest" }
-- người chơi đặt tên trùng mấy chữ này thì không tính là câu nói về họ
local COMMON = " god spirit spirits yellow blue green taoist maoshan merchant black tortoise bloodline vermilion birdblood the has have appeared arrived spawned left isle island beginning bamboo fallout sovereign perch frost coconut amber battlefield mistpeak world angler weather mystic reef "
local function HasAny(text, words)
for _, w in ipairs(words) do
if string.find(text, w, 1, true) then return true end
end
return false
end
-- chữ thường, bỏ hết dấu câu và emoji, có một dấu cách ở hai đầu
local function Words(text)
return " " .. (string.lower(tostring(text or "")):gsub("[^%w_]+", " "):gsub("^ ", ""):gsub(" $", "")) .. " "
end
local function AboutPlayer(text, t)
for _, p in ipairs(Players:GetPlayers()) do
for _, name in ipairs({ p.Name, p.DisplayName }) do
local w = Words(name)
if string.find(name, "[\128-\255]") then -- tên có dấu hoặc emoji: so nguyên văn
if string.find(text, name, 1, true) then return true end
elseif #w >= 5 and string.find(t, w, 1, true) and not string.find(COMMON, w, 1, true) then
return true
end
end
end
return false
end
-- Đọc một câu chat hệ thống -> { kind, event, colors, island }, hoặc nil nếu không liên quan
-- kind: "start" = vừa ra, "stop" = đã đi, nil = có nhắc tới nhưng script không hiểu
function Chat.Read(text)
local t = Words(text):gsub(" have ", " has "):gsub(" before .*", " "):gsub("(%d+ %a+) left ", "%1 ")
t = t:gsub(" %a+ orb ", " orb "):gsub(" %a+ rod ", " rod ")
local foreign = string.find(text, "[\195-\225\227-\233]") ~= nil -- có chữ tiếng Việt, tiếng Trung...
local came = HasAny(t, CAME) and not HasAny(t, { " every ", " tip ", " tips " })
if AboutPlayer(text, t) or (not came and HasAny(t, SOMEONE)) then return nil end
local got, first = { colors = {}, island = UzexFilter.SacredESP.IslandIn(t) }, nil
for _, n in ipairs(NAMES) do
local at = string.find(t, n[1])
if at and (not first or at < first) then got.event, first = n[2], at end
end
if not got.event then
return (got.island or foreign or string.find(t, " merchant", 1, true)) and got or nil
end
for _, c in ipairs(got.event == "Spirit" and { "Yellow", "Blue", "Green" } or {}) do
if string.find(t, " " .. string.lower(c) .. " ", 1, true) then table.insert(got.colors, c) end
end
local timed = string.find(t, " in %d") ~= nil -- "leaves in 10 minutes": còn đó, "spawns in 5 minutes": chưa ra
if HasAny(t, LEFT) then
got.kind = "stop"
elseif came then
got.kind = "start"
elseif HasAny(t, GENERAL) then
got.kind = nil
elseif HasAny(t, GONE) then
got.kind = not timed and "stop" or got.island and "start" or nil
elseif got.island and not timed and not foreign then
got.kind = "start"
end
return got
end
-- Quên một NPC. Spirit không rõ màu thì quên cả 3 màu
local function Forget(event, color)
local name = event .. (color and ":" .. color or "")
for _, list in ipairs({ Chat.heard, known }) do
for k in pairs(list) do
if k == name or (name == "Spirit" and string.sub(k, 1, 7) == "Spirit:") then list[k] = nil end
end
end
end
local function Cut(text)
local stop = utf8.offset(text, 121)
return stop and string.sub(text, 1, stop - 1) or text
end
local function Hear(line)
local got = Chat.Read(line)
if not got then return end
-- mỗi kiểu câu chỉ gửi về 1 lần: thay số, tên đảo và màu rồi mới so
local key = string.lower(line):gsub("%d+", "#")
if got.island then key = key:gsub((string.lower(got.island):gsub(" isle$", "")), "@") end
for _, c in ipairs(got.colors) do key = key:gsub(string.lower(c), "$") end
if not Chat.sent[key] and #Chat.lines < 3 and Chat.total < 30 then
Chat.sent[key], Chat.total = true, Chat.total + 1
table.insert(Chat.lines, { text = Cut(line), key = Cut(key), read = got.kind and (got.kind == "start" and "có " or "hết ")
.. (#got.colors > 0 and table.concat(got.colors, "+") .. " " or "") .. got.event .. (got.island and " @ " .. got.island or "") or nil })
end
if not got.kind then return end
for _, color in ipairs(#got.colors > 0 and got.colors or { false }) do
local name = got.event .. (color and ":" .. color or "")
local h = Chat.heard[name]
if got.kind == "stop" then
Forget(got.event, color)
elseif h and os.clock() - h.at < STAY and (not got.island or not h.island or h.island == got.island) then
h.island = h.island or got.island -- nhắc lại thì vẫn tính giờ từ lần đầu
else
Chat.heard[name] = { event = got.event, color = color or nil, island = got.island, at = os.clock() }
known[name] = nil -- lần xuất hiện mới, quên chỗ cũ
end
end
Touch()
end
pcall(function()
game:GetService("TextChatService").MessageReceived:Connect(function(msg)
-- tin của người chơi luôn có TextSource, tin hệ thống thì không: người chơi gõ bậy cũng không lừa được
if msg.TextSource ~= nil then return end
pcall(function()
for line in string.gmatch((msg.Text:gsub("<br%s*/?>", "\n"):gsub("<[^>]->", "")), "[^\r\n]+") do Hear(line) end
end)
end)
end)
function Chat.IslandOf(name)
local h = Chat.heard[name]
return h and os.clock() - h.at < STAY and h.island or nil
end
-- Thêm vào danh sách những NPC nghe từ chat mà chưa thấy tận mắt (heard = nghe cách đây bao nhiêu giây)
function Chat.Add(events)
local here, spirits = {}, nil
for _, e in ipairs(events) do
here[e.event] = true
e.island = e.island or Chat.IslandOf(e.event)
for _, g in ipairs(e.spirits or {}) do
here["Spirit:" .. tostring(g.color)] = true
g.island = g.island or Chat.IslandOf("Spirit:" .. tostring(g.color))
end
spirits = spirits or e.spirits
end
for name, h in pairs(Chat.heard) do
if NPC_EVENTS[h.event] then
local k = known[name]
if os.clock() - h.at >= STAY or (not here[name] and k and k.pos and SureGone(k)) then
Forget(h.event, h.color) -- hết giờ, hoặc đã thấy tận mắt mà giờ đứng gần đó không còn
elseif not here[name] then
if h.event ~= "Spirit" then
table.insert(events, { event = h.event, island = h.island, heard = math.floor(os.clock() - h.at) })
else
if not spirits then
spirits = {}
table.insert(events, { event = "Spirit", spirits = spirits })
end
table.insert(spirits, { color = h.color, island = h.island, heard = math.floor(os.clock() - h.at) })
end
end
end
end
return events
end
end
-- Vị trí và đảo gần nhất của một NPC/boss
local function Where(inst)
if not inst then return nil, nil end
local ok, pos, island = pcall(function()
local p = UzexFilter.SacredESP.PosOf(inst)
return p, p and UzexFilter.SacredESP.NearestIsland(p) or nil
end)
if ok then return pos, island end
return nil, nil
end
local function SpiritList()
local list, seen, other = {}, {}, nil
local npc = workspace:FindFirstChild("NPC")
for _, folder in pairs({ workspace:FindFirstChild("God") or false, npc and npc:FindFirstChild("God") or false }) do
for _, inst in ipairs(folder and folder:GetChildren() or {}) do
local name = Norm(tostring(inst:GetAttribute("Name") or "") .. " " .. inst.Name)
local short = (Norm(inst.Name):gsub(" ", ""))
local color
for _, c in ipairs({ "Blue", "Green", "Yellow" }) do
if string.find(name, string.lower(c), 1, true) then color = c break end
end
if color and not seen[color] then
seen[color] = true
local pos, island = Where(inst)
table.insert(list, { color = color, pos = pos, island = island })
elseif not color and short ~= "lamp" and not short:find("diaohai", 1, true) then
other = other or inst
end
end
end
if #list == 0 then
other = other or FindTracker("spirit")
if other then
local pos, island = Where(other)
table.insert(list, { pos = pos, island = island })
end
end
table.sort(list, function(a, b) return tostring(a.color) < tostring(b.color) end)
return list
end
-- Boss: báo trước cho nhanh, tìm chạy nền, thấy thì loader tự báo thêm tên đảo
local beastAt = -1e9
local function FindBeast(eventName)
local sbe = UzexFilter.SacredESP
local hit = sbe.Cached(eventName)
if not hit and os.clock() - beastAt > 45 then
beastAt = os.clock()
task.spawn(function()
local ok, found = pcall(sbe.Find, eventName)
if ok and found then
urgent = true
Touch()
end
end)
hit = sbe.Cached(eventName) -- tìm ra ngay thì kèm luôn tên đảo
end
return hit
end
-- Các nguồn phải khớp nhau, lúc đang chuyển thời tiết thì coi như chưa có gì
local function WeatherNow()
local agreed
for _, src in ipairs(ReadWeatherSources()) do
local key = CanonicalWeather(src)
if key ~= "" then
if agreed and agreed ~= key then return nil end
agreed = key
end
end
return agreed
end
-- Chỉ đọc vài chỗ cố định nên gọi thường xuyên không lag
local function CurrentEvents()
local events = {}
for _, name in ipairs({ "Taoist", "Maoshan" }) do
local inst = FindTracker(string.lower(name))
if inst then
local pos, island = Where(inst)
table.insert(events, { event = name, pos = pos, island = island })
end
end
local okS, spirits = pcall(SpiritList)
if okS and #spirits > 0 then table.insert(events, { event = "Spirit", spirits = spirits }) end
local key = WeatherNow()
if key then
local beast
for name, word in pairs(BEAST_EVENTS) do
if string.find(key, word, 1, true) then beast = name end
end
if beast then
local _, island = Where(FindBeast(beast))
table.insert(events, { event = beast, island = island })
elseif key ~= "clear" and #key >= 3 then
table.insert(events, { event = "Weather", detail = weatherPretty[key] or key })
end
end
return Chat.Add(events)
end
-- Dấu hiệu để biết có gì mới so với lần báo trước
local function SignOf(events)
local parts = {}
for _, e in ipairs(events) do
for _, g in ipairs(e.spirits or { e }) do
table.insert(parts, e.event .. ":" .. tostring(e.detail or g.color or "") .. (g.island and "@" or "") .. (g.heard and "?" or ""))
end
end
table.sort(parts)
return table.concat(parts, "|")
end
local hooks = {}
local function Hook(key, inst, signals)
local old = hooks[key]
if old and old.inst == inst then return end
if old then
for _, c in ipairs(old.conns) do pcall(function() c:Disconnect() end) end
hooks[key] = nil
end
if not inst then return end
local conns = {}
for _, signal in ipairs(signals(inst)) do table.insert(conns, signal:Connect(Touch)) end
hooks[key] = { inst = inst, conns = conns }
end
local function HookAll()
local children = function(f) return { f.ChildAdded, f.ChildRemoved } end
local npc = workspace:FindFirstChild("NPC")
pcall(Hook, "god", workspace:FindFirstChild("God"), children)
pcall(Hook, "npc", npc, children)
pcall(Hook, "npcGod", npc and npc:FindFirstChild("God"), children)
pcall(Hook, "npcFunction", npc and npc:FindFirstChild("Function"), children)
pcall(Hook, "weather", workspace, function(w) return { w:GetAttributeChangedSignal("Weather") } end)
local okL, label = pcall(WeatherLabel)
pcall(Hook, "weatherLabel", okL and label or nil, function(v)
return { v:IsA("ValueBase") and v.Changed or v:GetPropertyChangedSignal("Text") }
end)
end
local typeDone = false
local serverType -- "Public" / "Private" / nil (không biết)
task.spawn(function()
pcall(function()
local remote = game:GetService("RobloxReplicatedStorage"):WaitForChild("GetServerType", 10)
local kind = remote and remote:InvokeServer()
if kind == "StandardServer" then
serverType = "Public"
elseif kind == "VIPServer" or kind == "ReservedServer" then
serverType = "Private"
end
end)
typeDone = true
end)
local function PingMs()
local ok, ms = pcall(function() return math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5) end)
return ok and ms or nil
end
local function EventPresent(eventName, weatherTarget)
for _, e in ipairs(CurrentEvents()) do
if e.event == eventName then
if eventName ~= "Weather" then return true, e.island or (e.spirits and e.spirits[1].island) end
return CanonicalWeather(e.detail) == CanonicalWeather(weatherTarget)
end
end
return false
end
local function FetchList(eventName)
local data = FeedCall("GET", "/hop/list?place=" .. tostring(game.PlaceId)
.. "&event=" .. HttpService:UrlEncode(eventName) .. "&job=" .. tostring(game.JobId))
if not data or type(data.servers) ~= "table" then return nil end
return data.servers
end
local function FilterServers(servers, eventName, weatherTarget)
local out = {}
for _, s in ipairs(servers) do
if type(s) == "table" and tostring(s.event) == eventName and tostring(s.job or "") ~= "" then
if eventName ~= "Weather" or CanonicalWeather(s.detail) == CanonicalWeather(weatherTarget) then
table.insert(out, s)
end
end
end
table.sort(out, function(a, b)
local pa, pb = tonumber(a.players) or 0, tonumber(b.players) or 0
if pa ~= pb then return pa < pb end
return (tonumber(a.age) or 0) < (tonumber(b.age) or 0)
end)
return out
end
-- Vào một server rồi chờ kết quả. Vào được thì script dừng ở đây luôn,
-- nên hàm này chỉ trả về (tên lỗi) khi KHÔNG vào được.
local function HopTo(job)
if UzexFilter.HopActive then return "IsTeleporting" end
UzexFilter.HopActive = true
local failed
local conn
pcall(function()
conn = TeleportService.TeleportInitFailed:Connect(function(plr, result)
if plr == LocalPlayer then
UzexFilter.HopFailAt = os.clock()
failed = (typeof(result) == "EnumItem") and result.Name or tostring(result)
end
end)
end)
local ok = pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, tostring(job), LocalPlayer)
end)
local t0 = os.clock()
while ok and not failed and os.clock() - t0 < 20 do task.wait(0.2) end
if conn then pcall(function() conn:Disconnect() end) end
UzexFilter.HopActive = false
return failed or (ok and "Timeout" or "Failure")
end
UzexFilter.HopTo = HopTo
local function HopErrorText(reason)
if reason == "GameFull" then return L("Server đã đầy.", "Server is full.") end
if reason == "GameEnded" or reason == "GameNotFound" then
return L("Server đã đóng.", "Server has closed.")
end
if reason == "IsTeleporting" then return L("Đang chuyển server rồi, chờ chút.", "Already changing server, please wait.") end
return L("Không vào được server này.", "Could not join this server.")
end
local function JoinJob(job)
job = tostring(job)
if job == tostring(game.JobId) then
Notify("Server Hop", L("Bạn đang ở server này rồi.", "You are already in this server."), 3)
return
end
Notify("Server Hop", L("Đang vào server ", "Joining server ") .. string.sub(job, 1, 8) .. "...", 3)
Notify("Server Hop", HopErrorText(HopTo(job)), 4)
end
-- Hỏi feed 1 server còn chỗ (feed giữ chỗ để mọi người không dồn vào cùng server).
-- Feed bản cũ chưa có /hop/next thì tự chọn từ danh sách. Trả về job, feedLoi, here
-- here: feed biết NPC đang ở chính server này (người khác thấy), chỉ là mình đứng xa nên chưa thấy
local function NextServer(eventName, target, skipIds)
local seen, skip = { [tostring(game.JobId)] = true }, {}
for i, id in ipairs(skipIds) do
seen[tostring(id)] = true
if i > #skipIds - 40 then table.insert(skip, tostring(id)) end
end
local path = "/hop/next?place=" .. tostring(game.PlaceId)
.. "&event=" .. HttpService:UrlEncode(eventName) .. "&job=" .. tostring(game.JobId)
if eventName == "Weather" then path = path .. "&detail=" .. HttpService:UrlEncode(tostring(target)) end
if #skip > 0 then path = path .. "&skip=" .. table.concat(skip, ",") end
local data = FeedCall("GET", path)
if data then
if type(data.here) == "table" then return nil, false, data.here end
if type(data.server) ~= "table" then return nil, false end
local s = FilterServers({ data.server }, eventName, target)[1]
if s and not seen[tostring(s.job)] then return tostring(s.job), false end
end
local servers = FetchList(eventName)
if not servers then return nil, true end
for _, s in ipairs(FilterServers(servers, eventName, target)) do
if not seen[tostring(s.job)] then return tostring(s.job), false end
end
return nil, false
end
local retryAt = {}
-- Thử lần lượt tối đa 4 server. Trả về đãThử, feedLỗi, here (xem NextServer)
local function HopToEvent(eventName, target)
local tried = false
for _ = 1, 4 do
if not Config.AutoHopConfirmed or Config.HopListEvent ~= eventName then return true, false end
local visited = LoadVisited()
local skipIds = table.clone(visited.ids)
for job, at in pairs(retryAt) do
if os.clock() < at then table.insert(skipIds, job) else retryAt[job] = nil end
end
local pick, offline, here = NextServer(eventName, target, skipIds)
if not pick then return tried, offline, here end
tried = true
table.insert(visited.ids, pick)
SaveVisited(visited)
-- để script tự chạy tiếp ở server mới, kể cả khi tắt Auto Execute
Config.HopWeatherResumeAt = os.time()
SaveConfig()
QueueAutoExecute(false, true)
Notify("Server Hop", L("Đang vào server ", "Joining server ") .. string.sub(pick, 1, 8) .. "...", 3)
local reason = HopTo(pick)
if reason ~= "GameEnded" and reason ~= "GameNotFound" and reason ~= "Unauthorized" then
-- lỗi tạm thời (đầy, mạng chậm): 1 phút sau được thử lại server này
table.remove(visited.ids)
SaveVisited(visited)
retryAt[pick] = os.clock() + 60
end
Notify("Server Hop", HopErrorText(reason) .. L(" Đang thử server khác...", " Trying another server..."), 3)
task.wait((reason == "Flooded" or reason == "IsTeleporting") and 10 or 1)
end
return tried, false
end
local listStatus, serverList
local refreshing = false
local function RefreshList()
if refreshing then return end
refreshing = true
task.spawn(function()
local eventName = Config.HopListEvent
local target = Config.HopListWeather
local servers = FetchList(eventName)
refreshing = false
if not (serverList and listStatus) then return end
if servers == nil then
listStatus:Set(L("Trạng thái: feed lỗi | ", "Status: feed offline | ") .. eventName)
serverList:Set({}, L("Không kết nối được feed danh sách server. Kiểm tra Feed URL.",
"Could not reach the server list feed. Check the Feed URL."))
return
end
local found = FilterServers(servers, eventName, target)
local items = {}
for _, s in ipairs(found) do
local job = tostring(s.job)
local label = (eventName == "Weather") and ("Weather: " .. tostring(s.detail or target)) or eventName
table.insert(items, {
Text = string.format("%s | %d/%d | %s%ds | %s", label, tonumber(s.players) or 0,
tonumber(s.max) or 0, s.confirms and ("✓" .. tostring(s.confirms) .. " | ") or "",
tonumber(s.age) or 0, string.sub(job, 1, 8)),
Callback = function() JoinJob(job) end,
})
end
listStatus:Set(string.format(L("Trạng thái: %d server | %s", "Status: %d server(s) | %s"), #found, eventName))
serverList:Set(items, string.format(L("%s chưa có server nào. Bấm Làm mới.",
"%s has no active server. Press Refresh."), eventName))
end)
end
Tabs.Hop:CreateSection("Danh sách Server Hop")
Tabs.Hop:CreateDropdown({
Flag = "HopListEventDropdown",
Name = "Loại sự kiện",
Options = LIST_EVENTS,
CurrentOption = Config.HopListEvent,
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
if type(Value) == "table" then Value = Value[1] end
if not IsListEvent(Value) or Value == Config.HopListEvent then return end
Config.HopListEvent = Value
SaveConfig()
RefreshList()
end
})
Tabs.Hop:CreateDropdown({
Flag = "HopListWeatherDropdown",
Name = "Mục tiêu thời tiết",
Options = weatherNames,
CurrentOption = tostring(Config.HopListWeather or "Thunderstorm"),
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
if type(Value) == "table" then Value = Value[1] end
if not Value or Value == Config.HopListWeather then return end
Config.HopListWeather = Value
SaveConfig()
if Config.HopListEvent == "Weather" then RefreshList() end
end
})
listStatus = Tabs.Hop:AddLabel(L("Trạng thái: chưa làm mới | ", "Status: not refreshed | ") .. Config.HopListEvent)
Tabs.Hop:CreateToggle({
Flag = "AutoHopConfirmedToggle",
Name = "Tự động hop server sự kiện đã xác nhận",
CurrentValue = Config.AutoHopConfirmed,
Callback = function(Value)
Config.AutoHopConfirmed = Value
if not Value then Config.HopWeatherResumeAt = 0 end
SaveConfig()
end
})
Tabs.Hop:CreateButton({
Name = "Làm mới danh sách server",
Callback = RefreshList
})
serverList = Tabs.Hop:AddServerList({ Max = 12 })
serverList:Set({}, L("Bấm Làm mới để tải danh sách server.", "Press Refresh to load the server list."))
Config.HopFeedReport = true
local lastListFetch, lastWaitNote = 0, 0
task.spawn(function()
while true do
pcall(function()
task.wait(2)
local eventName, target = Config.HopListEvent, Config.HopListWeather
local age = os.clock() - bootAt
-- thời tiết thì biết ngay, còn NPC có thể tải chậm nên chờ lâu hơn rồi mới nhảy tiếp
local first = workspace:GetAttribute("Weather") ~= nil and 4 or 8
local settle = NPC_EVENTS[eventName] and 20 or 8
if Config.AutoHopConfirmed and not UzexFilter.HopActive and age > first
and LocalPlayer.Character and game:IsLoaded() then
local function Found(island)
Config.AutoHopConfirmed = false
Config.HopWeatherResumeAt = 0
SaveConfig()
local flag = Library.Flags["AutoHopConfirmedToggle"]
if flag and flag.Set then
pcall(flag.Set, flag, false, true)
end
island = tostring(island or "")
Notify(eventName .. " Found!", L("Đã dừng tự động hop - ", "Auto hop stopped - ") .. eventName
.. (island ~= "" and L(" đang ở ", " is at ") .. island .. "!" or L(" đang ở đây!", " is here!")), 6)
end
local present, island = EventPresent(eventName, target)
if present then
Found(island)
elseif age > settle and os.clock() - lastListFetch > 4 then
local tried, offline, here = HopToEvent(eventName, target)
lastListFetch = os.clock()
if here then
Found(here.island)
elseif not tried and os.clock() - lastWaitNote > 30 then
lastWaitNote = os.clock()
if offline then
Notify("Server Hop", L("Không kết nối được feed, đang thử lại...", "Feed is offline, retrying..."), 4)
else
Notify("Server Hop", L("Chưa có server xác nhận cho ", "No confirmed server yet for ")
.. eventName .. L(", đang chờ...", ", waiting..."), 4)
end
end
end
end
end)
end
end)
-- mã ngẫu nhiên của lần chạy này: nhiều acc chung một mạng, hoặc chạy lại script, thì feed vẫn phân biệt được
local run = string.format("%04x%04x", math.random(0, 65535), math.random(0, 65535))
local function BuildReport(events)
local list, here, unsure = {}, {}, {}
local function Seen(key, pos)
here[key] = true
-- chỉ nghe từ chat thì không có vị trí: giữ vị trí đã thấy tận mắt trước đó
if pos or not known[key] then known[key] = { pos = pos, dist = DistanceTo(pos), at = os.clock() } end
end
for _, e in ipairs(events) do
local item = { event = e.event, detail = e.detail, island = e.island, heard = e.heard }
for _, g in ipairs(e.spirits or {}) do
if g.color then
item.spirits = item.spirits or {}
table.insert(item.spirits, { color = g.color, island = g.island, heard = g.heard })
else
item.island, item.heard = g.island, g.heard
end
Seen(g.color and "Spirit:" .. g.color or "Spirit", g.pos)
end
if e.event == "Taoist" or e.event == "Maoshan" then Seen(e.event, e.pos) end
table.insert(list, item)
end
for key, k in pairs(known) do
if not here[key] then
if SureGone(k) then known[key] = nil else table.insert(unsure, key) end
end
end
return {
v = 2, -- danh sách đầy đủ: event đã báo mà không còn trong đây là đã hết (trừ unsure)
place = tostring(game.PlaceId),
job = tostring(game.JobId),
events = list,
unsure = #unsure > 0 and unsure or nil,
players = #Players:GetPlayers(),
max = Players.MaxPlayers,
ping = PingMs(),
server = serverType,
run = run,
chat = #Chat.lines > 0 and table.clone(Chat.lines) or nil,
}
end
local function CanReport()
return Config.HopFeedReport and LocalPlayer.Character and game:IsLoaded()
and tostring(game.JobId) ~= "" and serverType ~= "Private" -- server riêng thì người khác không vào được
end
local reported, lastSign, lastSend = false, nil, -1e9
local lastLook, lastHook, minGap = -1e9, -1e9, 1.5
local function ReportStep()
local now = os.clock()
if now - lastHook >= 3 then
lastHook = now
pcall(HookAll)
end
-- có tín hiệu: đợi 0,5 giây cho ổn định (tối đa 1,5) rồi mới xem, tránh báo nhầm lúc đang chuyển
local ready = dirtyFirst and (now - dirtyAt >= 0.5 or now - dirtyFirst >= 1.5)
if not ready and now - lastLook < 3 then return end
lastLook, dirtyFirst = now, nil
if not CanReport() then return end
local events = CurrentEvents()
local sign, gap = SignOf(events), now - lastSend
if gap > 15 then minGap = 1.5 end
if sign ~= lastSign then
if gap < minGap and not urgent then return Touch() end -- vừa gửi xong: lát nữa xem lại
minGap = math.min(minGap * 1.5, 6) -- đổi liên tục thì gửi thưa dần
elseif gap < 45 then
return
end
lastSign, lastSend, urgent = sign, now, false
if #events == 0 and not reported and #Chat.lines == 0 then return end
local report = BuildReport(events)
table.clear(Chat.lines)
if FeedCall("POST", "/hop/report", report) then
-- event vừa hết thì vẫn báo thêm một lần danh sách rỗng để feed biết
reported = #events > 0 or next(known) ~= nil
else
lastSend = os.clock() - 30 -- gửi hụt: 15 giây sau thử lại
end
end
task.spawn(function()
while true do
pcall(DeepScan)
task.wait(45)
end
end)
task.spawn(function()
local started = os.clock()
-- đủ dữ liệu thì bắt đầu sau 2 giây, còn thiếu thì chờ tối đa 8 giây
local function Ready()
return typeDone and game:IsLoaded() and LocalPlayer.Character and workspace:GetAttribute("Weather") ~= nil
end
task.wait(2)
while not Ready() and os.clock() - started < 8 do task.wait(0.25) end
while true do
pcall(ReportStep)
task.wait(0.25)
end
end)
Tabs.Hop:CreateSection("Job ID")
local targetJobId = ""
Tabs.Hop:CreateInput({
Flag = "JobIdInput",
Name = "Job ID",
Placeholder = "Nhập Job ID...",
Finished = false,
Callback = function(Value)
targetJobId = (tostring(Value or ""):gsub("%s+", ""))
end
})
Tabs.Hop:CreateButton({
Name = "Vào server theo Job ID",
Callback = function()
if targetJobId == "" then
Notify("Job ID", "Hãy nhập Job ID hợp lệ.", 3)
return
end
JoinJob(targetJobId)
end
})
Tabs.Hop:CreateButton({
Name = "Sao chép Job ID hiện tại",
Callback = function()
local jobId = tostring(game.JobId or "")
local copied = false
pcall(function()
if setclipboard then
setclipboard(jobId)
copied = true
elseif toclipboard then
toclipboard(jobId)
copied = true
elseif syn and syn.write_clipboard then
syn.write_clipboard(jobId)
copied = true
end
end)
Notify("Job ID", (copied and "Đã sao chép: " or "Job ID: ") .. jobId, 4)
end
})
end)
Tabs.Settings:CreateSection("Language / Ngôn ngữ")
local LanguageDropdownObj
LanguageDropdownObj = Tabs.Settings:CreateDropdown({
Flag = "LanguageDropdown",
Name = "Language / Ngôn ngữ",
Options = {"Tiếng Việt", "English"},
CurrentOption = Library.Language,
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
if type(Value) == "table" then Value = Value[1] end
Library:SetLanguage(Value)
Config.Language = Library.Language
SaveConfig()
task.defer(function()
if LanguageDropdownObj then
LanguageDropdownObj:Set(Library.Language, true)
end
end)
end
})
Tabs.Main:CreateSection("Nhiệm vụ hàng ngày")
Tabs.Main:CreateToggle({
Flag = "AutoDailyQuestToggle",
Name = "Tự nhận nhiệm vụ hàng ngày",
Description = "Tự tương tác với NPC nhiệm vụ hàng ngày và nhận thưởng",
CurrentValue = Config.AutoDailyQuest,
Callback = function(Value)
Config.AutoDailyQuest = Value
SaveConfig()
end
})
Tabs.Main:CreateSection("Nhiệm vụ vé tự động")
Tabs.Main:CreateToggle({
Flag = "AutoTicketQuestToggle",
Name = "Tự nhận vé nhiệm vụ",
CurrentValue = Config.AutoTicketQuest,
Callback = function(Value)
Config.AutoTicketQuest = Value
SaveConfig()
end
})
Tabs.Main:CreateDropdown({
Flag = "TicketQuestModeDropdown",
Name = "Chế độ nhiệm vụ",
Options = {"Hard", "Easy"},
CurrentOption = Config.TicketQuestMode or "Hard",
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.TicketQuestMode = Value or "Hard"
SaveConfig()
end
})
do
local MAX_LIMIT = 2000000
local DUMB_GUY = "Dumb guy"
local function Notify(content, duration)
pcall(function()
Library:Notify({ Title = "Dump Guy", Content = content, Duration = duration or 4 })
end)
end
local lastWarn = 0
local function Warn(content)
if os.clock() - lastWarn < 3 then return end
lastWarn = os.clock()
Notify(content, 4)
end
local function GetSlot()
return math.clamp(math.floor(tonumber(Config.DumpGuyHotbarSlot) or 4), 1, 10)
end
local function WeightOf(name)
local text = tostring(name or ""):match("|%s*([%d,.]+)%s*$")
if not text then return nil end
return tonumber((text:gsub(",", "")))
end
local function SlotState(slot)
local hotbar = PlayerData:FindFirstChild("Hotbar")
local entry = hotbar and hotbar:FindFirstChild(tostring(slot))
local valueName = entry and entry:FindFirstChild("ValueName")
local quantity = entry and entry:FindFirstChild("Quantity")
if not valueName or not quantity then return nil end
return {
Name = tostring(valueName.Value or ""),
Quantity = tonumber(quantity.Value) or 0,
Weight = WeightOf(valueName.Value),
}
end
local function FishOverWeight(limit)
local list = {}
local inventory = PlayerData:FindFirstChild("Inventory")
if not inventory then return list end
for _, entry in ipairs(inventory:GetChildren()) do
local weight = WeightOf(entry.Name)
if entry:IsA("NumberValue") and weight and limit < weight and entry.Value > 0 then
table.insert(list, { Name = entry.Name, Weight = weight })
end
end
table.sort(list, function(a, b) return a.Weight > b.Weight end)
return list
end
local function MoveFishToInventory(slot)
local moveItems = Events:FindFirstChild("MoveItems")
if not moveItems then return false end
if not pcall(function() moveItems:FireServer("Hotbar", tonumber(slot)) end) then
return false
end
for _ = 1, 20 do
task.wait(0.1)
local state = SlotState(slot)
if state and state.Quantity <= 0 and (state.Name == "" or state.Name == "Inventory") then
return true
end
end
return false
end
local function MoveFishToHotbar(name, slot)
local moveItems = Events:FindFirstChild("MoveItems")
if not moveItems or not name or not slot then return false end
if not pcall(function() moveItems:FireServer("Inventory", name, slot) end) then
return false
end
for _ = 1, 10 do
task.wait(0.15)
local hotbar = PlayerData:FindFirstChild("Hotbar")
local entry = hotbar and hotbar:FindFirstChild(slot)
local valueName = entry and entry:FindFirstChild("ValueName")
local quantity = entry and entry:FindFirstChild("Quantity")
if valueName and quantity and tostring(valueName.Value) == tostring(name)
and (tonumber(quantity.Value) or 0) > 0 then
return true
end
end
return false
end
local function HoldingFish()
local char = LocalPlayer.Character
return char ~= nil and char:GetAttribute("Type") == "Fish"
end
local function SelectSlot(slot, expectedName)
if not pcall(function() SafeInvoke(ToggleHotbar, 5, tonumber(slot), nil) end) then
return false
end
for _ = 1, 12 do
task.wait(0.1)
if HoldingFish() then
local char = LocalPlayer.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if not tool or not expectedName or tool.Name == expectedName
or tool:GetAttribute("ValueName") == expectedName
or tostring(tool:GetAttribute("FishName") or "") == expectedName then
return true
end
end
end
return false
end
local function FindDumbGuy()
local npc = workspace:FindFirstChild("NPC")
local functions = npc and npc:FindFirstChild("Function")
local direct = functions and functions:FindFirstChild(DUMB_GUY)
if direct then return direct end
local function norm(text)
return string.lower((tostring(text or ""):gsub("[%s_%-]+", "")))
end
local wanted = { dumbguy = true, dumpguy = true }
for _, root in ipairs({ npc, workspace }) do
if root then
for _, inst in ipairs(root:GetDescendants()) do
if (inst:IsA("Model") or inst:IsA("BasePart")) and wanted[norm(inst.Name)] then
return inst
end
end
end
end
return nil
end
local function TeleportToDumpGuy()
local npc = FindDumbGuy()
local part = npc and GetModelPart(npc)
local char = LocalPlayer.Character
local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
if not part or not hrp then return false end
hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
task.wait(0.4)
return true
end
local function InteractWithDumpGuy()
local choose = Events:FindFirstChild("ChooseDialogueOption")
if not choose then
Notify("Remote ChooseDialogueOption not found!", 3)
return false
end
local npc = FindDumbGuy()
if not npc then
Notify("Dumb guy not found in workspace!", 3)
return false
end
if pcall(function() choose:FireServer(DUMB_GUY, 1, "GiveFish", { npc }) end) then
return true
end
local prompt = npc:FindFirstChild("ProximityPrompt", true)
if prompt and fireproximityprompt then
pcall(fireproximityprompt, prompt)
return true
end
return false
end
local function GiveFish()
local slot = GetSlot()
local slotText = tostring(slot)
local state = SlotState(slot)
if state and state.Weight and MAX_LIMIT <= state.Weight then
if not SelectSlot(slotText) then
return false, "Could not equip fish from hotbar slot " .. slotText
end
task.wait(0.3)
if not HoldingFish() then return false, "Not holding a fish!" end
if not TeleportToDumpGuy() then return false, "Could not reach Dump Guy." end
if not InteractWithDumpGuy() then return false, "Could not interact with Dump Guy." end
return true, state.Name ~= "" and state.Name or "Fish"
end
if state and state.Name ~= "" and state.Name ~= "Inventory" then
MoveFishToInventory(slot)
task.wait(0.3)
end
local list = FishOverWeight(MAX_LIMIT - 1)
if #list == 0 then
return false, "No fish at least 2,000,000 kg found."
end
local fish = list[1]
if not MoveFishToHotbar(fish.Name, slotText) then
return false, "Could not move " .. fish.Name .. " to hotbar"
end
task.wait(0.3)
if not SelectSlot(slotText, fish.Name) then
return false, "Could not equip " .. fish.Name
end
task.wait(0.3)
if not HoldingFish() then return false, "Not holding a fish!" end
if not TeleportToDumpGuy() then return false, "Could not reach Dump Guy." end
if not InteractWithDumpGuy() then return false, "Could not interact with Dump Guy." end
return true, fish.Name
end
task.spawn(function()
while true do
pcall(function()
if Config.AutoGiveFish then
local ok, success, message = pcall(GiveFish)
if ok and success then
task.wait(1)
elseif ok and message and not string.find(message, "No fish at least", 1, true) then
Warn(message)
end
end
task.wait(1)
end)
end
end)
Tabs.Main:CreateSection("Dump Guy")
Tabs.Main:CreateParagraph({
Title = "Give fish at least 2,000,000 kg",
Content = "Uses an eligible fish already in the selected slot, or moves a fish of at least 2M kg from the inventory. Default: slot 4."
})
Tabs.Main:CreateSlider({
Flag = "DumpGuyHotbarSlotSlider",
Name = "Hotbar slot for fish",
CurrentValue = GetSlot(),
Range = {1, 10},
Increment = 1,
Callback = function(Value)
Config.DumpGuyHotbarSlot = math.clamp(math.floor(tonumber(Value) or 4), 1, 10)
SaveConfig()
end
})
Tabs.Main:CreateButton({
Name = "Give 1 Fish >= 2M kg",
Callback = function()
task.spawn(function()
local ok, success, message = pcall(GiveFish)
if ok and success then
Notify("Fish removed from hotbar: " .. tostring(message), 4)
else
Notify(tostring(ok and message or "Could not give fish."), 4)
end
end)
end
})
Tabs.Main:CreateButton({
Name = "Teleport to Dump Guy",
Callback = function()
task.spawn(function()
Notify(TeleportToDumpGuy() and "Teleported to Dump Guy." or "Dump Guy NPC was not found.", 3)
end)
end
})
Tabs.Main:CreateToggle({
Flag = "AutoGiveFishToggle",
Name = "Auto Give Fish >= 2M kg",
CurrentValue = Config.AutoGiveFish,
Callback = function(Value)
Config.AutoGiveFish = Value
SaveConfig()
end
})
end
do
local BOSS_FALLBACK = {
"Azure Carp",
"Jiaolong Dragonfish",
"Chainbound Shark",
"Adult Jiaolong Dragonfish",
"Elder Chainbound Shark",
"Elder Jiaolong Dragonfish",
"Trueform Jiaolongfish",
"Trueform Perch",
"Ascended Perch",
"Primordial Kunfish",
"Primordial Kunfish Overlord",
"Warbringer Shark",
"Dreadscale Grouper",
"Mutated Koid Whale",
"Radiant Goldfish",
"Serpent Fish",
"Dreadmare Eel",
"Chromatic Koi",
"Toxic Chromatic Koi",
"Crimson Bream Sovereign",
"Silver Bream Sovereign",
"Golden Guardian Fish",
"Colossal Tigerfish",
"Mountain Fish",
"Tiger Mirefish",
"Octoparasitic Fish",
"Dark kingfish",
"Golden Shark",
"Darkness Shark",
"White Heaven Kunfish",
"Crimson Bonefiend",
"Dragonfish Devourer",
"Yangfish Sovereign",
"Yangfish Empress",
"Yinfish Sovereign",
"Demon Bladefish",
"Apollo Swordfish",
"Killer Sawshark",
"Thunder Fish",
"Wind Fish",
"Intuitive Fish King",
"Aquatic Fish",
"Flame Fish",
"Verdant Alligator Gar",
"Verdant Grouper",
"Verdant Bonefang",
"Scarlet Fish",
"Mountain Dragonwhale",
"Flying Fish Emperor",
"Crimson Bonefang",
"Elder ScarletFish",
"Colossal Bull Shark",
"Flying Fish Empress",
"Draconic Koi",
"Tigerfang Whale",
"Golden Dragonfish",
"Crimson Electric Eel",
"Reborn Puffer Beast",
"Heavenpiercer Turtle",
"Sanguine Fish",
"Frost Kingfish",
"Dark Lionfish",
"Rainbow Dragonfish",
"Mirage lanternfish",
"Nameless Octoparasite",
"Frost QueenFish",
"Thunder Bull Shark",
"Black Tortoise Bloodline",
"Vermilion Birdblood"
}
local function trim(s)
return (tostring(s or ""):gsub("^%s*(.-)%s*$", "%1"))
end
local function GetFishNameFromItem(itemName)
if not itemName or itemName == "" then return "" end
local clean = string.split(tostring(itemName), "| Favorite")[1]
clean = string.split(clean, "|")[1]
clean = trim(clean)
local clientMod = ReplicatedStorage:FindFirstChild("ClientModule")
local gs = clientMod and clientMod:FindFirstChild("GameService")
if gs then
local ok, res = pcall(function()
local mod = require(gs)
return mod and mod.DestringFish and mod.DestringFish(clean)
end)
if ok and res and res.FishName then
return res.FishName
end
end
local parts = string.split(clean, ",")
if #parts >= 1 and parts[1] ~= "" then
return parts[1]
end
return clean
end
local function GetEventBossList()
local list, seen = {}, {}
pcall(function()
local inventory = Info:FindFirstChild("Inventory")
if not inventory then return end
for _, child in ipairs(inventory:GetChildren()) do
if not seen[child.Name] then
local data = GetModuleData(child)
if data and data.Boss == true then
seen[child.Name] = true
table.insert(list, child.Name)
end
end
end
end)
if #list == 0 then
for _, name in ipairs(BOSS_FALLBACK) do
if not seen[name] then
seen[name] = true
table.insert(list, name)
end
end
end
table.sort(list)
return list
end
local bossListItems = GetEventBossList()
local function ExtractSelected(raw)
local selected = {}
if type(raw) == "table" then
for k, v in pairs(raw) do
local name
if type(k) == "string" and v == true then
name = k
elseif type(v) == "string" and v ~= "" then
name = v
end
if name and table.find(bossListItems, name) and not table.find(selected, name) then
table.insert(selected, name)
end
end
elseif type(raw) == "string" and table.find(bossListItems, raw) then
table.insert(selected, raw)
end
return selected
end
Config.AutoGiveEventFishTarget = ExtractSelected(Config.AutoGiveEventFishTarget)
local function GetTargetSet()
local set, hasAny = {}, false
local raw = Config.AutoGiveEventFishTarget
if type(raw) == "table" then
for k, v in pairs(raw) do
local name
if type(k) == "string" and v == true then
name = k
elseif type(v) == "string" and v ~= "" then
name = v
end
if name then
local clean = string.lower(trim(name))
if clean ~= "" then
set[clean] = true
hasAny = true
end
end
end
end
return set, hasAny
end
local noroCache, lastNoroSearch = nil, 0
local function normName(text)
return string.lower((tostring(text or ""):gsub("[%s_%-]+", "")))
end
local function GetNoro()
if noroCache and noroCache.Parent then
return noroCache
end
noroCache = nil
local npc = workspace:FindFirstChild("NPC")
local fn = npc and npc:FindFirstChild("Function")
local noro = fn and fn:FindFirstChild("Noro Derasu")
if not noro and os.clock() - lastNoroSearch > 3 then
lastNoroSearch = os.clock()
noro = workspace:FindFirstChild("Noro Derasu", true)
if not noro then
for _, inst in ipairs(workspace:GetDescendants()) do
if (inst:IsA("Model") or inst:IsA("BasePart")) and normName(inst.Name) == "noroderasu" then
noro = inst
break
end
end
end
end
noroCache = noro
return noro
end
local function MatchesEventFish(itemName, targets)
if not itemName or itemName == "" then return false end
if string.find(itemName, "Favorite", 1, true) or string.find(itemName, "Lock", 1, true) then
return false
end
if not targets or next(targets) == nil then return false end
local clean = string.lower(trim(GetFishNameFromItem(itemName)))
if clean ~= "" and targets[clean] then return true end
local stripped = trim(string.gsub(clean, "%s*[%(%[].-$", ""))
return stripped ~= "" and targets[stripped] == true
end
local function FindFreeHotbarSlot()
local hotbar = PlayerData:FindFirstChild("Hotbar")
if not hotbar then return "4" end
for i = 4, 10 do
local slot = hotbar:FindFirstChild(tostring(i))
if slot then
local valName = slot:FindFirstChild("ValueName")
local qty = slot:FindFirstChild("Quantity")
if (not valName or valName.Value == "") or (qty and qty.Value <= 0) then
return tostring(i)
end
end
end
return "4"
end
local function FindEventFish(targets)
local hotbar = PlayerData:FindFirstChild("Hotbar")
if hotbar then
for i = 2, 10 do
local slot = hotbar:FindFirstChild(tostring(i))
local valName = slot and slot:FindFirstChild("ValueName")
local qty = slot and slot:FindFirstChild("Quantity")
if valName and valName.Value ~= "" and (not qty or (tonumber(qty.Value) or 0) > 0)
and MatchesEventFish(valName.Value, targets) then
return tostring(i), nil, "H" .. i .. valName.Value .. "#" .. tostring(qty and qty.Value or 1)
end
end
end
local inv = PlayerData:FindFirstChild("Inventory")
if inv then
for _, child in ipairs(inv:GetChildren()) do
if child.Name ~= "" and (not child:IsA("ValueBase") or (tonumber(child.Value) or 0) > 0)
and MatchesEventFish(child.Name, targets) then
local amount = child:IsA("ValueBase") and tostring(child.Value) or "1"
return nil, child, "I" .. child.Name .. "#" .. amount
end
end
end
return nil
end
local function NoroPart(noro)
if not noro then return nil end
if noro:IsA("BasePart") then return noro end
return noro.PrimaryPart or noro:FindFirstChild("HumanoidRootPart")
or noro:FindFirstChildWhichIsA("BasePart", true)
end
local function HoldingFish()
local char = LocalPlayer.Character
return char ~= nil and char:GetAttribute("Type") == "Fish"
end
local lastNotify = 0
local function Notify(content)
if os.clock() - lastNotify < 6 then return end
lastNotify = os.clock()
pcall(function()
Library:Notify({ Title = "Limited Event", Content = content, Duration = 4 })
end)
end
local blockedUntil = 0
local pendingCache, pendingAt = false, 0
function UzexFilter.HasPendingEventFish()
if not Config.AutoGiveEventFish then return false end
local now = os.clock()
if now < blockedUntil then return false end
if now - pendingAt < 0.5 then return pendingCache end
pendingAt = now
pendingCache = false
local targets, hasAny = GetTargetSet()
if hasAny and GetNoro() then
local _, _, pendingKey = FindEventFish(targets)
pendingCache = pendingKey ~= nil
end
return pendingCache
end
local lastGiveTick, stuckKey, stuckCount = 0, nil, 0
local function StepAutoGiveEventFish()
if not Config.AutoGiveEventFish then return end
local now = os.clock()
if now < blockedUntil or now - lastGiveTick < 1.5 then return end
local targets, hasAny = GetTargetSet()
if not hasAny then return end
local slot, item, key = FindEventFish(targets)
if not key then
stuckKey, stuckCount = nil, 0
return
end
local noro = GetNoro()
if not noro then
Notify("Không tìm thấy NPC Noro Derasu.")
return
end
if key == stuckKey then
stuckCount = stuckCount + 1
else
stuckKey, stuckCount = key, 1
end
if stuckCount > 4 then
stuckKey, stuckCount = nil, 0
blockedUntil = os.clock() + 60
Notify("Không đưa được cá cho Noro Derasu, tạm dừng 60 giây.")
return
end
lastGiveTick = now
if not slot then
local free = FindFreeHotbarSlot()
local moveItems = Events:FindFirstChild("MoveItems")
if not moveItems then return end
pcall(function()
moveItems:FireServer("Inventory", item.Name, free)
end)
for _ = 1, 10 do
task.wait(0.15)
local hotbar = PlayerData:FindFirstChild("Hotbar")
local entry = hotbar and hotbar:FindFirstChild(free)
local valName = entry and entry:FindFirstChild("ValueName")
local qty = entry and entry:FindFirstChild("Quantity")
if valName and tostring(valName.Value) == item.Name and (not qty or (tonumber(qty.Value) or 0) > 0) then
slot = free
break
end
end
if not slot then return end
end
do
local _, _, hotbarKey = FindEventFish(targets)
if hotbarKey then key = hotbarKey end
end
local origin
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local part = NoroPart(noro)
if Config.EventGiveTeleport ~= false and hrp and part and (hrp.Position - part.Position).Magnitude > 8 then
origin = hrp.CFrame
hrp.CFrame = part.CFrame + Vector3.new(0, 3, 0)
task.wait(0.5)
end
local function restore()
if origin then
local c2 = LocalPlayer.Character
local h2 = c2 and c2:FindFirstChild("HumanoidRootPart")
if h2 then h2.CFrame = origin end
end
end
for attempt = 1, 2 do
pcall(function()
SafeInvoke(ToggleHotbar, 5, tonumber(slot), nil)
end)
for _ = 1, 12 do
task.wait(0.1)
if HoldingFish() then break end
end
if HoldingFish() then break end
end
if not HoldingFish() then
Notify("Không cầm được cá ở ô " .. tostring(slot) .. ".")
restore()
return
end
local function fishGone()
local _, _, k2 = FindEventFish(targets)
return k2 ~= key
end
local choose = ChooseDialogueOption or Events:FindFirstChild("ChooseDialogueOption")
local given = false
if choose then
pcall(function()
choose:FireServer("Noro Derasu", 1, "GiveFish", { noro })
end)
for _ = 1, 8 do
task.wait(0.1)
if fishGone() then given = true break end
end
if not given and noro.Name ~= "Noro Derasu" then
pcall(function()
choose:FireServer(noro.Name, 1, "GiveFish", { noro })
end)
for _ = 1, 8 do
task.wait(0.1)
if fishGone() then given = true break end
end
end
end
if not given then
local prompt = noro:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt and fireproximityprompt then
pcall(fireproximityprompt, prompt)
for _ = 1, 10 do
task.wait(0.1)
if fishGone() then given = true break end
end
end
end
if not given then
print("[Uzex] Noro Derasu: GiveFish did not remove the fish. NPC =", noro:GetFullName(), "| slot =", slot)
Notify("Gửi cá cho Noro Derasu chưa thành công (" .. noro:GetFullName() .. ").")
end
restore()
end
task.spawn(function()
while task.wait(0.25) do
pcall(function()
if Config.AutoGiveEventFish then
pcall(StepAutoGiveEventFish)
end
end)
end
end)
Tabs.LimitedEvent:CreateSection("Tự động đưa cá")
Tabs.LimitedEvent:CreateToggle({
Flag = "AutoGiveEventFishToggle",
Name = "Tự động đưa cá",
CurrentValue = Config.AutoGiveEventFish,
Callback = function(Value)
Config.AutoGiveEventFish = Value
SaveConfig()
end
})
Tabs.LimitedEvent:CreateToggle({
Flag = "EventGiveTeleportToggle",
Name = "Tự dịch chuyển tới NPC",
CurrentValue = Config.EventGiveTeleport ~= false,
Callback = function(Value)
Config.EventGiveTeleport = Value
SaveConfig()
end
})
UzexFilter.CreateFishSearchDropdown({
Tab = Tabs.LimitedEvent,
Flag = "AutoGiveEventFishDropdown",
Name = "Chọn cá boss",
Options = bossListItems,
Multi = true,
Current = table.clone(Config.AutoGiveEventFishTarget),
GetSelected = function()
return Config.AutoGiveEventFishTarget
end,
SetSelected = function(list)
Config.AutoGiveEventFishTarget = ExtractSelected(list)
SaveConfig()
end,
})
end
Tabs.Settings:CreateSection("Chung")
Tabs.Settings:CreateToggle({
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
Tabs.Settings:CreateSection("Di chuyển")
Tabs.Settings:CreateToggle({
Flag = "LoopSpeedToggle",
Name = "Tốc độ đi bộ",
CurrentValue = Config.LoopSpeedEnabled,
Callback = function(Value)
Config.LoopSpeedEnabled = Value
SaveConfig()
end
})
Tabs.Settings:CreateSlider({
Flag = "WalkSpeedSlider",
Name = "Tốc độ",
CurrentValue = Config.WalkSpeed,
Range = {16, 250},
Increment = 1,
Callback = function(Value)
Config.WalkSpeed = Value
SaveConfig()
end
})
Tabs.Settings:CreateToggle({
Flag = "FlyToggle",
Name = "Bay",
CurrentValue = Config.FlyEnabled,
Callback = function(Value)
Config.FlyEnabled = Value
SaveConfig()
if Value then
startFly()
else
stopFly()
end
end
})
Tabs.Settings:CreateSlider({
Flag = "FlySpeedSlider",
Name = "Tốc độ bay",
CurrentValue = Config.FlySpeed,
Range = {1, 20},
Increment = 0.1,
Callback = function(Value)
Config.FlySpeed = Value
SaveConfig()
end
})
Tabs.Settings:CreateToggle({
Flag = "NoclipToggle",
Name = "Đi xuyên vật thể",
CurrentValue = Config.NoclipEnabled,
Callback = function(Value)
Config.NoclipEnabled = Value
SaveConfig()
end
})
Tabs.Settings:CreateToggle({
Flag = "InfJumpToggle",
Name = "Nhảy vô hạn",
CurrentValue = Config.InfJumpEnabled,
Callback = function(Value)
Config.InfJumpEnabled = Value
SaveConfig()
end
})
Tabs.Teleport:CreateSection("Đảo")
do
local islandList = GetIslandList()
if (Config.SelectedIsland == "" or not table.find(islandList, Config.SelectedIsland)) and #islandList > 0 then
Config.SelectedIsland = islandList[1]
end
Tabs.Teleport:CreateDropdown({
Flag = "SelectIslandDropdown",
Name = "Chọn đảo",
Options = islandList,
CurrentOption = Config.SelectedIsland ~= "" and Config.SelectedIsland or islandList[1],
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.SelectedIsland = Value or ""
SaveConfig()
end
})
end
Tabs.Teleport:CreateButton({
Name = "Dịch chuyển đến đảo",
Callback = function()
TeleportToIsland(Config.SelectedIsland)
end
})
Tabs.Teleport:CreateSection("NPC")
do
local npcList = GetNPCList()
if (Config.SelectedNPC == "" or not table.find(npcList, Config.SelectedNPC)) and #npcList > 0 then
Config.SelectedNPC = npcList[1]
end
local NPCDropdown = Tabs.Teleport:CreateDropdown({
Flag = "SelectNPCDropdown",
Name = "Chọn NPC",
Options = npcList,
CurrentOption = Config.SelectedNPC ~= "" and Config.SelectedNPC or npcList[1],
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.SelectedNPC = Value or ""
SaveConfig()
end
})
Tabs.Teleport:CreateButton({
Name = "Dịch chuyển đến NPC",
Callback = function()
local chosen = (NPCDropdown and NPCDropdown:Get()) or Config.SelectedNPC
TeleportToNPC(chosen)
end
})
end
Tabs.Teleport:CreateSection("Người chơi")
do
local playerList = GetPlayerList()
if #playerList == 0 then
playerList = {"None"}
end
if (Config.SelectedPlayer == "" or not table.find(playerList, Config.SelectedPlayer)) and #playerList > 0 then
Config.SelectedPlayer = playerList[1]
end
local PlayerDropdown = Tabs.Teleport:CreateDropdown({
Flag = "SelectPlayerDropdown",
Name = "Chọn người chơi",
Options = playerList,
CurrentOption = Config.SelectedPlayer ~= "" and Config.SelectedPlayer or playerList[1],
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.SelectedPlayer = Value or ""
SaveConfig()
end
})
local function RefreshDropdownPlayers()
local updated = GetPlayerList()
if #updated == 0 then
updated = {"None"}
end
if PlayerDropdown then
PlayerDropdown:Refresh(updated, true, true)
if not table.find(updated, Config.SelectedPlayer) then
PlayerDropdown:Set(updated[1])
end
end
end
Players.PlayerAdded:Connect(function()
task.wait(0.5)
RefreshDropdownPlayers()
end)
Players.PlayerRemoving:Connect(function()
task.wait(0.5)
RefreshDropdownPlayers()
end)
Tabs.Teleport:CreateButton({
Name = "Dịch chuyển đến người chơi",
Callback = function()
local chosen = (PlayerDropdown and PlayerDropdown:Get()) or Config.SelectedPlayer
if chosen and chosen ~= "None" then
TeleportToPlayer(chosen)
end
end
})
end
Tabs.Shop:CreateSection("Index")
Tabs.Shop:CreateButton({
Name = "Unlock all fish (Risk)",
Description = "Sets every fish in your Index data to unlocked",
Callback = function()
local index = PlayerData and PlayerData:FindFirstChild("Index")
if not index then
pcall(function()
Library:Notify({
Title = "Index",
Content = "Index folder not found!",
Type = "warning",
Duration = 2,
})
end)
return
end
local counter = 0
for _, entry in ipairs(index:GetChildren()) do
if entry:IsA("NumberValue") or entry:IsA("IntValue") then
entry.Value = 1
counter = counter + 1
elseif entry:IsA("BoolValue") then
entry.Value = true
counter = counter + 1
end
end
pcall(function()
Library:Notify({
Title = "Index",
Content = "Unlocked " .. counter .. " fish!",
Type = "success",
Duration = 3,
})
end)
end
})
Tabs.Shop:CreateSection("Mua mồi")
do
local buyBaitList = GetBuyableBaits()
if Config.SelectedBuyBait == "" and #buyBaitList > 0 then
Config.SelectedBuyBait = buyBaitList[1]
end
Tabs.Shop:CreateDropdown({
Flag = "SelectBuyBaitDropdown",
Name = "Chọn mồi",
Options = buyBaitList,
CurrentOption = Config.SelectedBuyBait ~= "" and Config.SelectedBuyBait or buyBaitList[1],
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.SelectedBuyBait = Value or ""
SaveConfig()
end
})
end
Tabs.Shop:CreateInput({
Flag = "BuyBaitAmountInput",
Name = "Số lượng mua",
CurrentValue = tostring(Config.BuyBaitAmount or 1),
Numeric = true,
Finished = false,
Placeholder = "1",
Callback = function(Value)
Config.BuyBaitAmount = math.max(1, math.floor(tonumber(Value) or 1))
SaveConfig()
end
})
Tabs.Shop:CreateInput({
Flag = "BuyBaitDelayInput",
Name = "Độ trễ mua (phút)",
CurrentValue = tostring(Config.BuyBaitDelay or 1),
Numeric = true,
Finished = false,
Placeholder = "1",
Callback = function(Value)
Config.BuyBaitDelay = math.max(1, math.floor(tonumber(Value) or 1))
SaveConfig()
end
})
Tabs.Shop:CreateToggle({
Flag = "AutoBuyBaitToggle",
Name = "Tự động mua mồi",
CurrentValue = Config.AutoBuyBait,
Callback = function(Value)
Config.AutoBuyBait = Value
if not Value then
lastBuyBaitTime = 0
end
SaveConfig()
end
})
Tabs.Shop:CreateButton({
Name = "Mua mồi",
Callback = function()
DoBuyBait(Config.SelectedBuyBait, Config.BuyBaitAmount)
end
})
Tabs.Shop:CreateSection("Chế tạo mồi")
do
local baitList = GetCraftableBaits()
if Config.SelectedBait == "" and #baitList > 0 then
Config.SelectedBait = baitList[1]
end
Tabs.Shop:CreateDropdown({
Flag = "SelectBaitDropdown",
Name = "Chọn mồi",
Options = baitList,
CurrentOption = Config.SelectedBait ~= "" and Config.SelectedBait or baitList[1],
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.SelectedBait = Value or ""
SaveConfig()
end
})
end
Tabs.Shop:CreateInput({
Flag = "BaitAmountInput",
Name = "Số lượng chế tạo",
CurrentValue = tostring(Config.BaitAmount or 1),
Numeric = true,
Finished = false,
Placeholder = "1",
Callback = function(Value)
Config.BaitAmount = math.max(1, math.floor(tonumber(Value) or 1))
SaveConfig()
end
})
Tabs.Shop:CreateToggle({
Flag = "AutoCraftBaitToggle",
Name = "Tự động chế tạo mồi",
CurrentValue = Config.AutoCraftBait,
Callback = function(Value)
Config.AutoCraftBait = Value
SaveConfig()
end
})
Tabs.Shop:CreateButton({
Name = "Chế tạo mồi",
Callback = function()
if Config.SelectedBait ~= "" then
CraftBaitEvent:FireServer(Config.SelectedBait, math.max(1, math.floor(tonumber(Config.BaitAmount) or 1)))
end
end
})
Tabs.Shop:CreateSection("Chế tạo cần câu")
do
local rodList = GetCraftableRods()
if Config.SelectedRod == "" and #rodList > 0 then
Config.SelectedRod = rodList[1]
end
Tabs.Shop:CreateDropdown({
Flag = "SelectRodDropdown",
Name = "Chọn cần câu",
Options = rodList,
CurrentOption = Config.SelectedRod ~= "" and Config.SelectedRod or rodList[1],
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.SelectedRod = Value or ""
SaveConfig()
end
})
end
Tabs.Shop:CreateToggle({
Flag = "AutoCraftRodToggle",
Name = "Tự động chế tạo cần câu",
CurrentValue = Config.AutoCraftRod,
Callback = function(Value)
Config.AutoCraftRod = Value
SaveConfig()
end
})
Tabs.Shop:CreateButton({
Name = "Chế tạo cần câu",
Callback = function()
if Config.SelectedRod ~= "" then
CraftRodEvent:FireServer(Config.SelectedRod)
end
end
})
Tabs.Settings:CreateSection("ESP")
Tabs.Settings:CreateToggle({
Flag = "ESPPlayers",
Name = "ESP người chơi",
CurrentValue = Config.ESPEnabled,
Callback = function(Value)
Config.ESPEnabled = Value
SaveConfig()
if not Value then
clearPlayerESP()
end
end
})
do
local CARD_NAME = "UZEXPvpCard"
local CARD_DISTANCE = 1000
local PURPLE = Color3.fromRGB(255, 255, 255)
local KEYS = { "Z", "X", "C", "V", "R", "T" }
local WHITE = Color3.fromRGB(255, 255, 255)
local KEY_COLORS = { Z = WHITE, X = WHITE, C = WHITE, V = WHITE, R = WHITE, T = WHITE }
local ROWS = { { "Z", "X", "C", "V" }, { "R", "T" } }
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
for k, v in pairs(IconIndex) do idx[k] = v end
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
task.spawn(function()
while task.wait(2) do
pcall(function()
local frame = SkillBtnFrame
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
slot.Txt.Text = ""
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
pcall(function()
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
end)
end
end)
Tabs.PVP:CreateSection("ESP")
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
do
local UPGRADE_OPTIONS = { "Cash", "Level", "Crystal", "Ticket" }
local UPGRADE_NEEDED = { Cash = 5000000000, Level = 500, Crystal = 1000, Ticket = 200 }
local upgradeState = { oldPosition = nil, teleported = false }
local function GetUpgradeRemote()
return Events:FindFirstChild("UpgradeCharacter")
end
local function NormalizeOptions(list)
local picked = {}
if type(list) ~= "table" then return picked end
for _, v in ipairs(list) do
if UPGRADE_NEEDED[v] and not table.find(picked, v) then
table.insert(picked, v)
end
end
while #picked > 2 do table.remove(picked, 1) end
return picked
end
local function GetResource(name)
local node = PlayerData:FindFirstChild(name)
if name == "Level" and node and not node:IsA("ValueBase") then
node = node:FindFirstChild("Level")
end
if node and node:IsA("ValueBase") then
return tonumber(node.Value) or 0
end
return 0
end
local function CheckResources(option1, option2)
local need1, need2 = UPGRADE_NEEDED[option1], UPGRADE_NEEDED[option2]
if not need1 or not need2 then return false, "Invalid option" end
local val1, val2 = GetResource(option1), GetResource(option2)
if val1 >= need1 and val2 >= need2 then
return true, "Enough"
end
return false, string.format("Not enough: %s (%s/%s) | %s (%s/%s)",
option1, tostring(val1), tostring(need1), option2, tostring(val2), tostring(need2))
end
local function RestorePosition()
if upgradeState.teleported and upgradeState.oldPosition then
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if root then
root.CFrame = CFrame.new(upgradeState.oldPosition)
end
end
upgradeState.oldPosition = nil
upgradeState.teleported = false
end
local function TeleportToShadow()
upgradeState.teleported = false
upgradeState.oldPosition = nil
local npc = workspace:FindFirstChild("NPC")
local func = npc and npc:FindFirstChild("Function")
local shadow = func and func:FindFirstChild("The Shadow")
if typeof(shadow) == "Instance" and shadow:IsA("Model") then
local hrp = shadow:FindFirstChild("HumanoidRootPart")
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if hrp and root then
upgradeState.oldPosition = root.Position
root.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 3, 0))
upgradeState.teleported = true
task.wait(0.3)
end
end
if not upgradeState.teleported then
pcall(function()
Library:Notify({
Title = "Tự động tái sinh",
Content = "Không tìm thấy The Shadow, dịch chuyển thất bại. Vẫn tiếp tục.",
Type = "warning",
Duration = 3,
})
end)
end
end
local function RunUpgradeOnce()
local options = NormalizeOptions(Config.UpgradeOptions)
if #options ~= 2 then
pcall(function()
Library:Notify({ Title = "Tự động tái sinh", Content = "Hãy chọn đúng 2 mục nâng cấp!", Type = "warning", Duration = 2 })
end)
task.wait(2)
return
end
local ok, msg = CheckResources(options[1], options[2])
if not ok then
if math.random(1, 5) == 1 then
pcall(function()
Library:Notify({ Title = "Tự động tái sinh", Content = msg, Duration = 3 })
end)
end
return
end
local remote = GetUpgradeRemote()
if not remote then
pcall(function()
Library:Notify({ Title = "Tự động tái sinh", Content = "Không tìm thấy chức năng tái sinh trong game này", Type = "warning", Duration = 5 })
end)
task.wait(5)
return
end
if Config.UpgradeMethod == "Teleport" then
TeleportToShadow()
end
local success, result = pcall(function()
if remote:IsA("RemoteFunction") then
return SafeInvoke(remote, 5, table.clone(options))
end
remote:FireServer(table.clone(options))
return { ok = true }
end)
if success and type(result) == "table" and result.ok then
pcall(function()
Library:Notify({ Title = "Tự động tái sinh", Content = "Nâng cấp thành công!", Type = "success", Duration = 2 })
end)
else
local reason = (success and type(result) == "table" and result.msg) or "unknown error"
pcall(function()
Library:Notify({ Title = "Tự động tái sinh", Content = "Nâng cấp thất bại: " .. tostring(reason), Type = "error", Duration = 3 })
end)
end
RestorePosition()
end
Tabs.Upgrade:CreateSection("Nâng cấp nhân vật")
local upgradeOptionsDropdown
upgradeOptionsDropdown = Tabs.Upgrade:CreateDropdown({
Flag = "UpgradeOptionsDropdown",
Name = "Chọn 2 mục nâng cấp",
Options = UPGRADE_OPTIONS,
CurrentOption = NormalizeOptions(type(Config.UpgradeOptions) == "table" and Config.UpgradeOptions or { "Cash", "Level" }),
MultipleOptions = true,
Callback = function(Value)
if type(Value) ~= "table" then return end
local tooMany = #Value > 2
local picked = NormalizeOptions(Value)
Config.UpgradeOptions = picked
SaveConfig()
if tooMany then
pcall(function()
Library:Notify({ Title = "Nâng cấp", Content = "Chỉ được chọn tối đa 2 mục!", Type = "warning", Duration = 2 })
end)
if upgradeOptionsDropdown then
pcall(function() upgradeOptionsDropdown:Set(picked, true) end)
end
end
end
})
Tabs.Upgrade:CreateDropdown({
Flag = "UpgradeMethodDropdown",
Name = "Phương thức nâng cấp",
Options = { "Instant", "Teleport" },
CurrentOption = (Config.UpgradeMethod == "Teleport") and "Teleport" or "Instant",
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
if type(Value) == "table" then Value = Value[1] end
Config.UpgradeMethod = (Value == "Teleport") and "Teleport" or "Instant"
SaveConfig()
end
})
Tabs.Upgrade:CreateToggle({
Flag = "AutoRebirthToggle",
Name = "Tự động tái sinh",
CurrentValue = Config.AutoRebirth,
Callback = function(Value)
Config.AutoRebirth = Value
SaveConfig()
if not Value then
RestorePosition()
pcall(function()
Library:Notify({ Title = "Tự động tái sinh", Content = "Đã dừng", Duration = 2 })
end)
end
end
})
Tabs.Upgrade:CreateButton({
Name = "Kiểm tra tài nguyên",
Callback = function()
local cash, level = GetResource("Cash"), GetResource("Level")
local crystal, ticket = GetResource("Crystal"), GetResource("Ticket")
pcall(function()
Library:Notify({
Title = "Tài nguyên",
Content = string.format("Cash: %.2fB | Level: %d | Crystal: %d | Ticket: %d", cash / 1e9, level, crystal, ticket),
Duration = 4,
})
end)
end
})
task.spawn(function()
while true do
pcall(function()
if Config.AutoRebirth then
pcall(RunUpgradeOnce)
task.wait(2)
else
task.wait(0.5)
end
end)
end
end)
end
Tabs.Misc:CreateSection("Hiển thị")
Tabs.Misc:CreateToggle({
Flag = "AntiAFKToggle",
Name = "Chống AFK",
CurrentValue = Config.AntiAFK,
Callback = function(Value)
Config.AntiAFK = Value
SaveConfig()
end
})
Tabs.Misc:CreateToggle({
Flag = "AntiStaffToggle",
Name = "Chống quản trị viên",
Description = "Leaves the server when a staff member is in it",
CurrentValue = Config.AntiStaff,
Callback = function(Value)
Config.AntiStaff = Value
if Value then
table.clear(UzexFilter.AntiChecked)
end
SaveConfig()
end
})
do
local hiddenGuis = {}
function UzexFilter.ApplyHideName()
local char = LocalPlayer.Character
if not char then return end
local hum = char:FindFirstChildOfClass("Humanoid")
if hum then
hum.DisplayDistanceType = Config.HideName
and Enum.HumanoidDisplayDistanceType.None
or Enum.HumanoidDisplayDistanceType.Viewer
end
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("BillboardGui") then
if Config.HideName then
if hiddenGuis[d] == nil then hiddenGuis[d] = d.Enabled end
d.Enabled = false
elseif hiddenGuis[d] ~= nil then
d.Enabled = hiddenGuis[d]
hiddenGuis[d] = nil
end
end
end
end
LocalPlayer.CharacterAdded:Connect(function()
task.wait(1)
if Config.HideName then pcall(UzexFilter.ApplyHideName) end
end)
task.spawn(function()
while task.wait(2) do
pcall(function()
if Config.HideName then pcall(UzexFilter.ApplyHideName) end
end)
end
end)
end
Tabs.Misc:CreateToggle({
Flag = "FullBrightToggle",
Name = "Tăng sáng tối đa",
CurrentValue = Config.FullBright,
Callback = function(Value)
Config.FullBright = Value
SaveConfig()
if Value then
ApplyLightingSettings()
else
RestoreFullBright()
if Config.NoFog then
ApplyLightingSettings()
end
end
end
})
Tabs.Misc:CreateToggle({
Flag = "NoFogToggle",
Name = "Tắt sương mù",
CurrentValue = Config.NoFog,
Callback = function(Value)
Config.NoFog = Value
SaveConfig()
if Value then
ApplyLightingSettings()
else
RestoreNoFog()
if Config.FullBright then
ApplyLightingSettings()
end
end
end
})
do
local weak = { __mode = "k" }
local savedParts = setmetatable({}, weak)
local savedDecals = setmetatable({}, weak)
local savedFx = setmetatable({}, weak)
local savedAtmos = setmetatable({}, weak)
local savedExplosions = setmetatable({}, weak)
local savedAppearance = {}
local savedPerf = nil
local descConn = nil
local optimized = 0
local FX_CLASSES = {
ParticleEmitter = true, Trail = true, Beam = true, Smoke = true,
Fire = true, Sparkles = true, BloomEffect = true, BlurEffect = true,
SunRaysEffect = true, DepthOfFieldEffect = true, Clouds = true,
PointLight = true, SpotLight = true, SurfaceLight = true, Highlight = true,
ColorCorrectionEffect = true,
}
local PERF_QUALITY = 8
local PERF_FPS_CAP = 120
local function measureFps(seconds)
local frames = 0
local started = os.clock()
local connection = RunService.Heartbeat:Connect(function()
frames = frames + 1
end)
task.wait(seconds)
connection:Disconnect()
return frames / math.max(os.clock() - started, 0.01)
end
local function optimize(inst)
local class = inst.ClassName
if inst:GetAttribute("UzexFake") or inst:FindFirstAncestor("UzexFakeVisual") then return end
if FX_CLASSES[class] then
if inst.Enabled then
savedFx[inst] = true
inst.Enabled = false
optimized = optimized + 1
end
elseif inst:IsA("BasePart") then
if savedParts[inst] == nil then
local fidelity, textureId
if inst:IsA("MeshPart") then
fidelity = inst.RenderFidelity
textureId = inst.TextureID
end
savedParts[inst] = { inst.Material, inst.Reflectance, inst.CastShadow, fidelity, textureId }
inst.Material = Enum.Material.SmoothPlastic
inst.Reflectance = 0
inst.CastShadow = false
if fidelity then
inst.RenderFidelity = Enum.RenderFidelity.Performance
if textureId and textureId ~= "" then
inst.TextureID = ""
end
end
optimized = optimized + 1
end
elseif class == "Explosion" then
if savedExplosions[inst] == nil then
savedExplosions[inst] = inst.Visible
inst.Visible = false
optimized = optimized + 1
end
elseif inst:IsA("Decal") then
if savedDecals[inst] == nil then
savedDecals[inst] = inst.Transparency
inst.Transparency = 1
optimized = optimized + 1
end
elseif class == "SurfaceAppearance" then
if savedAppearance[inst] == nil and inst.Parent then
savedAppearance[inst] = inst.Parent
inst.Parent = nil
optimized = optimized + 1
end
elseif class == "Atmosphere" then
if savedAtmos[inst] == nil then
savedAtmos[inst] = inst.Density
inst.Density = 0
optimized = optimized + 1
end
end
end
local function applyPerformance(on)
if on then
if savedPerf then return end
local mine = {}
savedPerf = mine
optimized = 0
task.spawn(function()
local before = measureFps(1)
if savedPerf ~= mine then return end
pcall(function()
local rendering = settings().Rendering
mine.quality = rendering.QualityLevel
mine.meshDetail = rendering.MeshPartDetailLevel
rendering.QualityLevel = Enum.QualityLevel:FromValue(PERF_QUALITY)
rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
end)
pcall(function()
local ugs = UserSettings():GetService("UserGameSettings")
mine.saved = ugs.SavedQualityLevel
ugs.SavedQualityLevel = Enum.SavedQualitySetting["QualityLevel" .. PERF_QUALITY]
end)
pcall(function()
if type(setfpscap) == "function" then
mine.fpsCap = (type(getfpscap) == "function" and getfpscap()) or 60
setfpscap(PERF_FPS_CAP)
end
end)
pcall(function()
mine.lighting = {
Lighting.GlobalShadows, Lighting.EnvironmentDiffuseScale,
Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness,
Lighting.Technology,
}
Lighting.GlobalShadows = false
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0
Lighting.ShadowSoftness = 0
Lighting.Technology = Enum.Technology.Compatibility
end)
pcall(function()
local materials = game:GetService("MaterialService")
mine.materials2022 = materials.Use2022Materials
materials.Use2022Materials = false
end)
pcall(function()
local terrain = workspace:FindFirstChildOfClass("Terrain")
if terrain then
mine.terrain = {
terrain.WaterWaveSize, terrain.WaterWaveSpeed,
terrain.WaterReflectance, terrain.Decoration,
}
terrain.WaterWaveSize = 0
terrain.WaterWaveSpeed = 0
terrain.WaterReflectance = 0
terrain.Decoration = false
end
end)
descConn = workspace.DescendantAdded:Connect(function(d)
pcall(optimize, d)
end)
local n = 0
for _, root in ipairs({ workspace, Lighting }) do
for _, d in ipairs(root:GetDescendants()) do
if savedPerf ~= mine then return end
pcall(optimize, d)
n = n + 1
if n % 300 == 0 then task.wait() end
end
end
task.wait(1.5)
local after = measureFps(2)
if savedPerf ~= mine then return end
local content
if before >= 58 then
content = string.format("%d objects optimized. FPS is at the cap (%d), so only GPU load and heat drop.", optimized, math.floor(after + 0.5))
elseif after > before + 1 then
content = string.format("FPS %d -> %d (%d objects optimized)", math.floor(before + 0.5), math.floor(after + 0.5), optimized)
else
content = string.format("%d objects optimized. FPS stayed near %d, the limit is elsewhere (CPU or network).", optimized, math.floor(after + 0.5))
end
pcall(function()
Library:Notify({ Title = "Chế độ hiệu năng", Content = content, Type = "success", Duration = 5 })
end)
end)
else
if not savedPerf then return end
if descConn then descConn:Disconnect() descConn = nil end
local snapshot = savedPerf
savedPerf = nil
pcall(function()
if snapshot.quality then settings().Rendering.QualityLevel = snapshot.quality end
if snapshot.meshDetail then settings().Rendering.MeshPartDetailLevel = snapshot.meshDetail end
end)
pcall(function()
if snapshot.fpsCap and type(setfpscap) == "function" then setfpscap(snapshot.fpsCap) end
end)
pcall(function()
if snapshot.materials2022 ~= nil then
game:GetService("MaterialService").Use2022Materials = snapshot.materials2022
end
end)
pcall(function()
if snapshot.saved then
UserSettings():GetService("UserGameSettings").SavedQualityLevel = snapshot.saved
end
end)
pcall(function()
local l = snapshot.lighting
if l then
Lighting.GlobalShadows, Lighting.EnvironmentDiffuseScale = l[1], l[2]
Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness = l[3], l[4]
if l[5] then Lighting.Technology = l[5] end
end
end)
pcall(function()
local terrain = workspace:FindFirstChildOfClass("Terrain")
local t = snapshot.terrain
if terrain and t then
terrain.WaterWaveSize, terrain.WaterWaveSpeed = t[1], t[2]
terrain.WaterReflectance, terrain.Decoration = t[3], t[4]
end
end)
task.spawn(function()
local n = 0
for inst, v in pairs(savedParts) do
pcall(function()
inst.Material, inst.Reflectance, inst.CastShadow = v[1], v[2], v[3]
if v[4] then inst.RenderFidelity = v[4] end
if v[5] then inst.TextureID = v[5] end
end)
savedParts[inst] = nil
n = n + 1
if n % 300 == 0 then task.wait() end
end
for inst, v in pairs(savedDecals) do
pcall(function() inst.Transparency = v end)
savedDecals[inst] = nil
end
for inst in pairs(savedFx) do
pcall(function() inst.Enabled = true end)
savedFx[inst] = nil
end
for inst, visible in pairs(savedExplosions) do
pcall(function() inst.Visible = visible end)
savedExplosions[inst] = nil
end
for inst, density in pairs(savedAtmos) do
pcall(function() inst.Density = density end)
savedAtmos[inst] = nil
end
for inst, parent in pairs(savedAppearance) do
pcall(function()
if parent and parent.Parent then inst.Parent = parent end
end)
savedAppearance[inst] = nil
end
end)
end
end
Tabs.Misc:CreateToggle({
Flag = "PerformanceModeToggle",
Name = "Chế độ hiệu năng",
Description = "Fast Mode: quality level 8, FPS cap 120, flat materials, no shadows/effects/lights/textures",
CurrentValue = Config.PerformanceMode,
Callback = function(Value)
Config.PerformanceMode = Value
SaveConfig()
applyPerformance(Value)
end
})
end
Tabs.Misc:CreateToggle({
Flag = "EnableNotificationsToggle",
Name = "Bật thông báo",
Description = "Show or hide the pop-up notifications",
CurrentValue = Config.NotificationsEnabled,
Callback = function(Value)
Config.NotificationsEnabled = Value
Library.NotificationsEnabled = Value
SaveConfig()
if Value then
pcall(function()
Library:Notify({
Title = "Thông báo",
Content = "Đã bật thông báo",
Type = "success",
Duration = 2,
})
end)
end
end
})
Tabs.Fishing:CreateSection("Câu cá")
Tabs.Fishing:CreateToggle({
Flag = "AutoReelToggle",
Name = "Khóa thanh bắt cá",
CurrentValue = Config.AutoReel,
Callback = function(Value)
Config.AutoReel = Value
SaveConfig()
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoCastToggle",
Name = "Tự động thả câu",
CurrentValue = Config.AutoCast,
Callback = function(Value)
Config.AutoCast = Value
SaveConfig()
end
})
Tabs.Fishing:CreateToggle({
Flag = "FilterBossFishToggle",
Name = "Tự động câu cá Boss",
CurrentValue = Config.FilterBossFish,
Callback = function(Value)
Config.FilterBossFish = Value
if Value then Config.AutoCast = false end
SaveConfig()
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoFarmSecretBossToggle",
Name = "Tự động câu cá Secret Boss",
CurrentValue = Config.AutoFarmSecretBoss,
Callback = function(Value)
Config.AutoFarmSecretBoss = Value
if Value then
Config.AutoCast = false
end
SaveConfig()
end
})
Tabs.Fishing:CreateDropdown({
Flag = "AutoCastMethodDropdown",
Name = "Cách thả câu",
Options = {"Instant", "Delay"},
CurrentOption = Config.AutoCastMethod or "Instant",
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.AutoCastMethod = Value or "Instant"
SaveConfig()
end
})
Tabs.Fishing:CreateSlider({
Flag = "CastDelaySlider",
Name = "Độ trễ thả câu",
CurrentValue = Config.CastDelay or 1,
Range = {0, 10},
Increment = 0.1,
Callback = function(Value)
Config.CastDelay = Value
SaveConfig()
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoEquipBestBaitToggle",
Name = "Tự trang bị mồi tốt nhất",
CurrentValue = Config.AutoEquipBestBait,
Callback = function(Value)
Config.AutoEquipBestBait = Value
if Value then
task.spawn(function()
StepAutoEquipBestBait(true)
end)
end
SaveConfig()
end
})
do
local lastRodEquip = 0
local function EquipRodNow()
lastRodEquip = os.clock()
task.spawn(UzexFilter.EquipRod, false, "Tự trang bị cần câu")
end
task.spawn(function()
while task.wait(0.5) do
pcall(function()
if Config.AutoEquipRod and not UzexFilter.Busy and not UzexFilter.NeedRod then
local char = LocalPlayer.Character
if char and char:FindFirstChild("HumanoidRootPart")
and char:GetAttribute("Type") ~= "Fishing Rod"
and os.clock() - lastRodEquip > 1.5 then
EquipRodNow()
end
end
end)
end
end)
Tabs.Fishing:CreateToggle({
Flag = "AutoEquipRodToggle",
Name = "Tự trang bị cần câu",
CurrentValue = Config.AutoEquipRod,
Callback = function(Value)
Config.AutoEquipRod = Value
SaveConfig()
if Value then
task.spawn(function()
local char = LocalPlayer.Character
if char and char:GetAttribute("Type") ~= "Fishing Rod" then
EquipRodNow()
end
end)
end
end
})
end
Tabs.Fishing:CreateSection("Kỹ năng")
Tabs.Fishing:CreateToggle({
Flag = "AutoSkillToggle",
Name = "Tự động dùng kỹ năng",
CurrentValue = Config.AutoSkill,
Callback = function(Value)
Config.AutoSkill = Value
if Value and LocalPlayer.Character then
ApplyAntiConfuse(LocalPlayer.Character)
end
SaveConfig()
end
})
do
local allSkillKeys = {"Z", "X", "C", "V"}
local SkillDropdown
local function OrderedSkillOptions()
local options = table.clone(Config.SkillOrder)
for _, key in ipairs(allSkillKeys) do
if not table.find(options, key) then
table.insert(options, key)
end
end
return options
end
SkillDropdown = Tabs.Fishing:CreateDropdown({
Flag = "SelectSkillDropdown",
Name = "Chọn kỹ năng",
Options = OrderedSkillOptions(),
CurrentOption = table.clone(Config.SkillOrder),
MultipleOptions = true,
Callback = function(Value)
if type(Value) ~= "table" then return end
local selected = {}
for _, key in ipairs(Value) do
selected[key] = true
end
for i = #Config.SkillOrder, 1, -1 do
if not selected[Config.SkillOrder[i]] then
table.remove(Config.SkillOrder, i)
end
end
for _, key in ipairs(allSkillKeys) do
if selected[key] and not table.find(Config.SkillOrder, key) then
table.insert(Config.SkillOrder, key)
end
end
if SkillDropdown then
SkillDropdown:Refresh(OrderedSkillOptions(), true, true)
end
SaveConfig()
end
})
end
Tabs.Fishing:CreateSection("Bán cá")
Tabs.Fishing:CreateToggle({
Flag = "AutoSellToggle",
Name = "Tự động bán cá",
CurrentValue = Config.AutoSell,
Callback = function(Value)
Config.AutoSell = Value
if not Value then
lastSellTime = 0
end
SaveConfig()
end
})
Tabs.Fishing:CreateDropdown({
Flag = "AutoSellMethodDropdown",
Name = "Cách bán cá #1",
Options = {"Spam", "When full", "x2 Spam", "x2 When full"},
CurrentOption = Config.AutoSellMethod or "Spam",
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.AutoSellMethod = Value or "Spam"
SaveConfig()
end
})
Tabs.Fishing:CreateSection("Boss")
do
local bossModes = {"Normal", "Hard", "Nightmare"}
if not table.find(bossModes, Config.BossMode) then
Config.BossMode = "Normal"
end
Tabs.Fishing:CreateDropdown({
Flag = "SelectBossModeDropdown",
Name = "Chọn chế độ Boss",
Options = bossModes,
CurrentOption = Config.BossMode,
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.BossMode = Value or "Normal"
SaveConfig()
end
})
end
Tabs.Fishing:CreateToggle({
Flag = "AutoBossToggle",
Name = "Tự động Enzo",
CurrentValue = Config.AutoBoss,
Callback = function(Value)
Config.AutoBoss = Value
SaveConfig()
if Value then
task.spawn(function()
CheckBossStatusOnToggle(false)
end)
end
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoSecretBossToggle",
Name = "Tự động Long DiaoHai",
CurrentValue = Config.AutoSecretBoss,
Callback = function(Value)
Config.AutoSecretBoss = Value
SaveConfig()
if Value then
task.spawn(function()
CheckBossStatusOnToggle(true)
end)
end
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoVajraToggle",
Name = "Auto Join Wrathful Vajra",
CurrentValue = Config.AutoVajra,
Callback = function(Value)
Config.AutoVajra = Value
SaveConfig()
local wv = UzexFilter.WrathfulVajra
if Value and wv and not wv.GetTicket() then
Library:Notify({ Title = "Wrathful Vajra", Content = "Bạn không có vé Wrathful Trial (T1/T2/T3)!", Duration = 3 })
end
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoWhiteTigerTrialToggle",
Name = "Auto Join Trial White Tiger",
CurrentValue = Config.AutoWhiteTigerTrial,
Callback = function(Value)
Config.AutoWhiteTigerTrial = Value
SaveConfig()
local wt = UzexFilter.WhiteTiger
if wt then
wt.fails = 0
wt.pendingUntil = 0
if Value then
if not wt.HasItem() then
Library:Notify({ Title = "White Tiger Trial", Content = "Bạn không có vé White Tiger Trial!", Duration = 3 })
elseif os.clock() < wt.cooldownUntil then
Library:Notify({ Title = "White Tiger Trial", Content = "Đang hồi, còn " .. math.ceil(wt.cooldownUntil - os.clock()) .. " giây.", Duration = 3 })
end
end
end
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoMiniGameToggle",
Name = "Tự động chơi mini game",
CurrentValue = Config.AutoMiniGame,
Callback = function(Value)
Config.AutoMiniGame = Value
if Value and LocalPlayer.Character then
ApplyAntiConfuse(LocalPlayer.Character)
end
SaveConfig()
end
})
Tabs.Fishing:CreateSlider({
Flag = "TigerFinishTimeSlider",
Name = "Thời gian về đích (hổ)",
Range = { 40, 150 },
Increment = 1,
CurrentValue = tonumber(Config.TigerFinishTime) or 85,
Suffix = "giây",
Callback = function(Value)
Config.TigerFinishTime = tonumber(Value) or 85
SaveConfig()
end
})
Tabs.Fishing:CreateSlider({
Flag = "BlackTortoiseBandSlider",
Name = "Black Tortoise Bloodline - vùng an toàn",
CurrentValue = tonumber(Config.BlackTortoiseBand) or 0.12,
Range = {0.03, 0.17},
Increment = 0.01,
Callback = function(Value)
Config.BlackTortoiseBand = math.clamp(tonumber(Value) or 0.12, 0.03, 0.17)
SaveConfig()
end
})
Tabs.Fishing:CreateSection("Cá yêu thích")
do
local favNames = UzexFilter.FishNames()
table.insert(favNames, 1, "No Selection")
UzexFilter.CreateFishSearchDropdown({
Tab = Tabs.Fishing,
Flag = "FavoriteFishDropdown",
Name = "Chọn cá",
Options = favNames,
Pinned = { "No Selection" },
Multi = false,
Current = (type(Config.FavoriteFish) == "string" and Config.FavoriteFish ~= "") and Config.FavoriteFish or "No Selection",
GetSelected = function()
local cur = (type(Config.FavoriteFish) == "string" and Config.FavoriteFish ~= "") and Config.FavoriteFish or "No Selection"
return { cur }
end,
SetSelected = function(list)
local v = list[1]
Config.FavoriteFish = (v == nil or v == "No Selection") and "" or v
SaveConfig()
end,
})
end
Tabs.Fishing:CreateToggle({
Flag = "AutoFavoriteFishToggle",
Name = "Tự động yêu thích cá đã chọn",
CurrentValue = Config.AutoFavoriteFish,
Callback = function(Value)
Config.AutoFavoriteFish = Value
SaveConfig()
end
})
Tabs.Fishing:CreateSection("Tự động bỏ qua cá")
UzexFilter.CreateFishSearchDropdown({
Tab = Tabs.Fishing,
Flag = "SkipFishListDropdown",
Name = "Cá cần bỏ qua",
Options = UzexFilter.FishNames(),
Multi = true,
Current = table.clone(type(Config.SkipFishList) == "table" and Config.SkipFishList or {}),
GetSelected = function()
return type(Config.SkipFishList) == "table" and Config.SkipFishList or {}
end,
SetSelected = function(list)
Config.SkipFishList = list
SaveConfig()
end,
})
Tabs.Fishing:CreateToggle({
Flag = "AutoSkipFishToggle",
Name = "Tự động bỏ qua cá đã chọn",
CurrentValue = Config.AutoSkipFish,
Callback = function(Value)
Config.AutoSkipFish = Value
SaveConfig()
end
})
Tabs.Fishing:CreateSection("Sacred Beast")
Tabs.Fishing:CreateToggle({
Flag = "SacredBeastESPToggle",
Name = "ESP đảo có Sacred Beast",
CurrentValue = Config.SacredBeastESP,
Callback = function(Value)
Config.SacredBeastESP = Value
SaveConfig()
local m = UzexFilter.SacredESP
if m then
if Value then pcall(m.Check) end
m.Refresh()
end
end
})
Tabs.Fishing:CreateSection("Vị trí")
Tabs.Fishing:CreateButton({
Name = "Lưu vị trí",
Callback = function()
local char = LocalPlayer.Character
local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
if hrp then
Config.SavedPos = {hrp.CFrame:GetComponents()}
SaveConfig()
pcall(function()
Library:Notify({
Title = "Vị trí",
Content = "Đã lưu vị trí!",
Duration = 3
})
end)
end
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoTPPosToggle",
Name = "Tự dịch chuyển đến vị trí",
CurrentValue = Config.AutoTPPos,
Callback = function(Value)
Config.AutoTPPos = Value
SaveConfig()
if Value then
StepAutoTPPos(LocalPlayer.Character)
end
end
})
Tabs.Fishing:CreateButton({
Name = "Xóa vị trí",
Callback = function()
Config.SavedPos = false
SaveConfig()
pcall(function()
Library:Notify({
Title = "Vị trí",
Content = "Đã xóa vị trí!",
Duration = 3
})
end)
end
})
Tabs.Misc:CreateSection("Mã quà tặng")
Tabs.Misc:CreateButton({
Name = "Nhập tất cả mã",
Callback = function()
RedeemAllCodes()
end
})
Tabs.Misc:CreateSection("Menu tiện ích")
Tabs.Misc:CreateButton({
Name = "Mở nâng cấp kỹ năng",
Callback = function()
local state = OpenMenuFrameRemotely("SkillUpgrade")
Library:Notify({
Title = "Giao diện tiện ích",
Content = state and "Opened Skill Upgrade" or "Closed Skill Upgrade",
Duration = 2
})
end
})
Tabs.Misc:CreateButton({
Name = "Mở học kỹ năng",
Callback = function()
local state = OpenMenuFrameRemotely("LearnSkill")
Library:Notify({
Title = "Giao diện tiện ích",
Content = state and "Opened Learn Skill" or "Closed Learn Skill",
Duration = 2
})
end
})
Tabs.Misc:CreateButton({
Name = "Mở giao diện trao đổi",
Callback = function()
local state = OpenMenuFrameRemotely("Exchange")
Library:Notify({
Title = "Giao diện tiện ích",
Content = state and "Opened Item Exchange" or "Closed Item Exchange",
Duration = 2
})
end
})
Tabs.Misc:CreateButton({
Name = "Mở đặc tính",
Callback = function()
local state = OpenMenuFrameRemotely("Trait")
Library:Notify({
Title = "Giao diện tiện ích",
Content = state and "Opened Trait" or "Closed Trait",
Duration = 2
})
end
})
do
local FakeSkin = { Saved = nil, Busy = false, Input = tostring(Config.FakeSkinName or "") }
local CLOTHING = { Shirt = true, Pants = true, ShirtGraphic = true, BodyColors = true, CharacterMesh = true }
local SPECIAL_PROPS = { "MeshId", "TextureId", "Scale", "Offset", "MeshType" }
local LIMBS = {
LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
RightUpperArm = true, RightLowerArm = true, RightHand = true,
LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}
local DESC_BODY = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
local function notify(text)
pcall(function()
Library:Notify({ Title = "Giả lập skin", Content = text, Duration = 3 })
end)
end
local function getParts()
local char = LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
return char, hum
end
local function resolveUserId(text)
text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
if text == "" then return nil end
local id = tonumber(text)
if id and id > 0 then return math.floor(id) end
local ok, uid = pcall(function()
return Players:GetUserIdFromNameAsync(text)
end)
if ok and type(uid) == "number" and uid > 0 then return uid end
return nil
end
local function isLook(v)
return v:IsA("Accessory") or CLOTHING[v.ClassName] == true
end
local function faceDecal(char)
local head = char and char:FindFirstChild("Head")
local f = head and head:FindFirstChild("face")
if f and f:IsA("Decal") then return f end
return nil
end
local function sameMesh(a, b)
local na, nb = tostring(a or ""):match("%d+"), tostring(b or ""):match("%d+")
if na and nb then return na == nb end
return tostring(a or "") == tostring(b or "")
end
local function cleanClone(v)
local ok, c = pcall(function() return v:Clone() end)
if not (ok and c) then return nil end
for _, d in ipairs(c:GetDescendants()) do
if d.Name == "AccessoryWeld" then pcall(function() d:Destroy() end) end
end
return c
end
local function attachAccessory(char, acc)
acc.Parent = char
local handle = acc:FindFirstChild("Handle")
if not (handle and handle:IsA("BasePart")) then return end
pcall(function()
handle.Anchored = false
handle.CanCollide = false
handle.Massless = true
end)
local accAtt
for _, d in ipairs(handle:GetChildren()) do
if d:IsA("Attachment") then accAtt = d break end
end
local weld = Instance.new("Weld")
weld.Name = "AccessoryWeld"
if accAtt then
local target
for _, part in ipairs(char:GetChildren()) do
if part:IsA("BasePart") then
local a = part:FindFirstChild(accAtt.Name)
if a and a:IsA("Attachment") then target = a break end
end
end
if target then
weld.Part0 = target.Parent
weld.Part1 = handle
weld.C0 = target.CFrame
weld.C1 = accAtt.CFrame
weld.Parent = handle
return
end
end
local head = char:FindFirstChild("Head")
if head then
local hat = head:FindFirstChild("HatAttachment")
weld.Part0 = head
weld.Part1 = handle
weld.C0 = (hat and hat:IsA("Attachment")) and hat.CFrame or CFrame.new(0, head.Size.Y / 2, 0)
weld.C1 = acc.AttachmentPoint
weld.Parent = handle
end
end
local function swapPart(char, old, src)
local ok, err = pcall(function()
local new = src:Clone()
for _, c in ipairs(new:GetChildren()) do
if not (c:IsA("SurfaceAppearance") or c:IsA("SpecialMesh")) then c:Destroy() end
end
for _, c in ipairs(old:GetChildren()) do
if not (c:IsA("SurfaceAppearance") or c:IsA("SpecialMesh") or c:IsA("TouchTransmitter")) then
c.Parent = new
end
end
new.Name = old.Name
new.Size = old.Size
new.CFrame = old.CFrame
pcall(function() new.Anchored = false end)
pcall(function() new.CanCollide = old.CanCollide end)
pcall(function() new.Massless = old.Massless end)
pcall(function() new.CollisionGroup = old.CollisionGroup end)
pcall(function() new.Transparency = old.Transparency end)
new.Parent = char
for _, j in ipairs(char:GetDescendants()) do
if j:IsA("JointInstance") then
if j.Part0 == old then j.Part0 = new end
if j.Part1 == old then j.Part1 = new end
end
end
old:Destroy()
end)
if not ok then warn("[Uzex] FakeSkin swapPart " .. tostring(old.Name) .. ": " .. tostring(err)) end
return ok
end
local function readBody(char)
local snap = {}
for _, part in ipairs(char:GetChildren()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
local e = {}
pcall(function() e.Color = part.Color end)
if part:IsA("MeshPart") then
pcall(function() e.MeshId = part.MeshId end)
pcall(function() e.TextureID = part.TextureID end)
if LIMBS[part.Name] then e.clone = cleanClone(part) end
end
local sm = part:FindFirstChildOfClass("SpecialMesh")
if sm then
e.sm = {}
for _, k in ipairs(SPECIAL_PROPS) do
pcall(function() e.sm[k] = sm[k] end)
end
end
snap[part.Name] = e
end
end
return snap
end
local function matchPart(char, part, src)
if not (src and src:IsA("BasePart")) then return "không có nguồn", false end
pcall(function() part.Color = src.Color end)
if part:IsA("MeshPart") and src:IsA("MeshPart") then
if sameMesh(part.MeshId, src.MeshId) then
pcall(function() part.TextureID = src.TextureID end)
return "đã giống sẵn", true
end
pcall(function() part.MeshId = src.MeshId end)
if not sameMesh(part.MeshId, src.MeshId) and part.ApplyMesh then
pcall(function() part:ApplyMesh(src) end)
end
if sameMesh(part.MeshId, src.MeshId) then
pcall(function() part.TextureID = src.TextureID end)
return "đã ghi mesh", true
end
if LIMBS[part.Name] then
if swapPart(char, part, src) then return "đã thay part", true end
return "thay part lỗi", false
end
return "executor không cho ghi MeshId", false
end
local sm = part:FindFirstChildOfClass("SpecialMesh")
local ssm = src:FindFirstChildOfClass("SpecialMesh")
if sm and ssm then
local good = true
for _, k in ipairs(SPECIAL_PROPS) do
if not pcall(function() sm[k] = ssm[k] end) then good = false end
end
return good and "đã ghi SpecialMesh" or "ghi SpecialMesh lỗi", good
elseif ssm and part.Name == "Head" then
local ok = pcall(function() ssm:Clone().Parent = part end)
return ok and "đã thêm SpecialMesh" or "thêm SpecialMesh lỗi", ok
end
if part:IsA("MeshPart") ~= src:IsA("MeshPart") then return "khác loại part", false end
return "chỉ đổi màu", true
end
local function restoreBody(char, snap)
for name, e in pairs(snap or {}) do
local part = char:FindFirstChild(name)
if part and part:IsA("BasePart") then
if e.Color then pcall(function() part.Color = e.Color end) end
if part:IsA("MeshPart") and e.MeshId then
if not sameMesh(part.MeshId, e.MeshId) then
pcall(function() part.MeshId = e.MeshId end)
if not sameMesh(part.MeshId, e.MeshId) and e.clone and LIMBS[name] then
if swapPart(char, part, e.clone) then
part = char:FindFirstChild(name) or part
end
end
end
if e.TextureID then pcall(function() part.TextureID = e.TextureID end) end
end
local sm = part:FindFirstChildOfClass("SpecialMesh")
if sm and e.sm then
for _, k in ipairs(SPECIAL_PROPS) do
if e.sm[k] ~= nil then pcall(function() sm[k] = e.sm[k] end) end
end
end
end
end
end
local function snapshot(char)
local snap = { items = {}, face = nil, body = readBody(char) }
for _, v in ipairs(char:GetChildren()) do
if isLook(v) then
local c = cleanClone(v)
if c then table.insert(snap.items, c) end
end
end
local f = faceDecal(char)
if f then snap.face = f.Texture end
return snap
end
local function stripLook(char)
for _, v in ipairs(char:GetChildren()) do
if isLook(v) then pcall(function() v:Destroy() end) end
end
end
local function putOn(char, items, faceTexture)
for _, it in ipairs(items) do
local c = cleanClone(it)
if c then
if c:IsA("Accessory") then
attachAccessory(char, c)
else
c.Parent = char
end
end
end
if faceTexture and faceTexture ~= "" then
local f = faceDecal(char)
if f then f.Texture = faceTexture end
end
end
local function loadBundleParts(desc)
local lookup = {}
for _, key in ipairs(DESC_BODY) do
local id = tonumber(desc and desc[key]) or 0
if id > 0 then
local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
if ok and type(objs) == "table" then
for _, o in ipairs(objs) do
if o:IsA("BasePart") and not lookup[o.Name] then lookup[o.Name] = o end
for _, d in ipairs(o:GetDescendants()) do
if d:IsA("BasePart") and not lookup[d.Name] then lookup[d.Name] = d end
end
end
end
end
end
return lookup
end
local function applySkin(userId, silent)
if FakeSkin.Busy then return false end
local char, hum = getParts()
if not (char and hum) then
if not silent then notify("Chưa có nhân vật") end
return false
end
FakeSkin.Busy = true
local matched, total = 0, 0
local ok, err = pcall(function()
local appearance = Players:GetCharacterAppearanceAsync(userId)
if not appearance then error("GetCharacterAppearanceAsync returned nothing") end
if not FakeSkin.Saved then FakeSkin.Saved = snapshot(char) end
local desc, rig, rigHow
pcall(function() desc = Players:GetHumanoidDescriptionFromUserId(userId) end)
if desc then
local r = pcall(function()
rig = Players:CreateHumanoidModelFromDescription(desc, hum.RigType)
end)
if r and rig then rigHow = "CreateHumanoidModelFromDescription" end
end
if not rig then
local r = pcall(function() rig = Players:CreateHumanoidModelFromUserId(userId) end)
if r and rig then rigHow = "CreateHumanoidModelFromUserId" end
end
local items, face = {}, nil
local hasMesh, hasColors = false, false
for _, v in ipairs(appearance:GetChildren()) do
if isLook(v) then
table.insert(items, v)
if v:IsA("CharacterMesh") then hasMesh = true end
if v:IsA("BodyColors") then hasColors = true end
end
end
if rig then
for _, v in ipairs(rig:GetChildren()) do
if (v:IsA("CharacterMesh") and not hasMesh) or (v:IsA("BodyColors") and not hasColors) then
table.insert(items, v)
end
end
end
local head = appearance:FindFirstChild("Head")
local fd = head and head:FindFirstChild("face")
if fd and fd:IsA("Decal") then face = fd.Texture end
stripLook(char)
putOn(char, items, face)
local bundle
local function getSource(name)
local src = (rig and rig:FindFirstChild(name)) or appearance:FindFirstChild(name)
if src then return src end
if bundle == nil then bundle = loadBundleParts(desc) end
return bundle[name]
end
print("[Uzex] FakeSkin: nguồn nhân vật mẫu = " .. tostring(rigHow or "không có (dùng appearance / bundle)")
.. ", rig = " .. tostring(hum.RigType))
for _, part in ipairs(char:GetChildren()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
local name = part.Name
local status, good = matchPart(char, part, getSource(name))
if status ~= "không có nguồn" then
total = total + 1
if good then matched = matched + 1 end
end
print(string.format("[Uzex] FakeSkin  %-16s %s", name, status))
end
end
pcall(function() appearance:Destroy() end)
if rig then pcall(function() rig:Destroy() end) end
if bundle then
for _, v in pairs(bundle) do pcall(function() v:Destroy() end) end
end
end)
FakeSkin.Busy = false
if not ok then
warn("[Uzex] FakeSkin: " .. tostring(err))
if not silent then notify("Không áp dụng được skin") end
return false
end
return true, matched, total
end
local function restoreSkin()
Config.FakeSkinUserId = 0
SaveConfig()
local char, hum = getParts()
if not (char and hum and FakeSkin.Saved) then
notify("Chưa đổi skin nào")
return
end
if FakeSkin.Busy then return end
FakeSkin.Busy = true
local saved = FakeSkin.Saved
local ok, err = pcall(function()
stripLook(char)
putOn(char, saved.items, saved.face)
restoreBody(char, saved.body)
end)
FakeSkin.Busy = false
if ok then
FakeSkin.Saved = nil
notify("Đã khôi phục skin gốc")
else
warn("[Uzex] FakeSkin restore: " .. tostring(err))
notify("Không áp dụng được skin")
end
end
Tabs.Misc:CreateSection("Giả lập skin")
Tabs.Misc:CreateInput({
Flag = "FakeSkinNameInput",
Name = "Tên hoặc ID người chơi",
CurrentValue = tostring(Config.FakeSkinName or ""),
Numeric = false,
Finished = false,
Placeholder = "Roblox / 1",
Callback = function(Value)
FakeSkin.Input = tostring(Value or "")
end
})
Tabs.Misc:CreateButton({
Name = "Áp dụng skin",
Callback = function()
task.spawn(function()
local text = FakeSkin.Input
if tostring(text):match("^%s*$") then
notify("Nhập tên hoặc ID người chơi trước")
return
end
notify("Đang tải skin...")
local userId = resolveUserId(text)
if not userId then
notify("Không tìm thấy người chơi: " .. tostring(text))
return
end
local ok, matched, total = applySkin(userId)
if ok then
Config.FakeSkinName = text
Config.FakeSkinUserId = userId
SaveConfig()
if (matched or 0) >= (total or 0) then
notify("Đã đổi skin: " .. tostring(text))
else
notify("Đã đổi skin (một số bộ phận chưa khớp, xem console)")
end
end
end)
end
})
Tabs.Misc:CreateButton({
Name = "Khôi phục skin gốc",
Callback = function()
task.spawn(restoreSkin)
end
})
Tabs.Misc:CreateToggle({
Flag = "FakeSkinKeepToggle",
Name = "Giữ skin khi hồi sinh",
CurrentValue = Config.FakeSkinKeep,
Callback = function(Value)
Config.FakeSkinKeep = Value
SaveConfig()
end
})
local function reapply(wait0)
if not Config.FakeSkinKeep then return end
local uid = tonumber(Config.FakeSkinUserId) or 0
if uid <= 0 then return end
task.wait(wait0)
local t = 0
while not select(2, getParts()) and t < 6 do
task.wait(0.25)
t = t + 0.25
end
applySkin(uid, true)
end
LocalPlayer.CharacterAdded:Connect(function()
FakeSkin.Saved = nil
task.spawn(reapply, 1.5)
end)
task.spawn(reapply, 3)
end
Tabs.Settings:CreateKeybind({
Flag = "ToggleUIKeybind",
Name = "Phím thu nhỏ giao diện",
CurrentKeybind = "LeftControl",
OnChanged = function(NewKey)
local keyCode = typeof(NewKey) == "EnumItem" and NewKey or Enum.KeyCode[tostring(NewKey)] or Enum.KeyCode.LeftControl
Window:SetKeybind(keyCode)
end
})
Tabs.Settings:CreateSlider({
Flag = "UITransparency",
Name = "Độ trong suốt giao diện",
Range = { 0, 90 },
Increment = 5,
CurrentValue = 30,
Suffix = "%",
Callback = function(Value)
Window:SetTransparency(Value / 100)
end
})
do
local function HopLowServer()
task.spawn(function()
local placeId = game.PlaceId
local curJobId = game.JobId
local requestFn = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
local targetServer = nil
pcall(function()
Library:Notify({
Title = "Đổi máy chủ",
Content = "Đang tìm máy chủ ít người...",
Duration = 4
})
end)
local cursor = ""
local attempts = 0
while attempts < 5 and not targetServer do
attempts = attempts + 1
local url = "https://games.roblox.com/v1/games/" .. tostring(placeId) .. "/servers/Public?sortOrder=Asc&limit=100"
if cursor ~= "" then
url = url .. "&cursor=" .. cursor
end
local raw = nil
if requestFn then
local res = requestFn({ Url = url, Method = "GET" })
if res and res.Body then
raw = res.Body
end
else
local ok, res = pcall(game.HttpGet, game, url)
if ok then raw = res end
end
if raw then
local data = nil
pcall(function() data = HttpService:JSONDecode(raw) end)
if data and data.data then
local servers = {}
for _, s in ipairs(data.data) do
if type(s) == "table" and s.id and s.id ~= curJobId then
local playing = tonumber(s.playing) or 0
local maxP = tonumber(s.maxPlayers) or 1
if playing < maxP and playing > 0 then
table.insert(servers, s)
end
end
end
table.sort(servers, function(a, b)
return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0)
end)
if #servers > 0 then
targetServer = servers[1]
break
end
if data.nextPageCursor and data.nextPageCursor ~= "" then
cursor = data.nextPageCursor
else
break
end
else
break
end
else
break
end
task.wait(0.5)
end
if targetServer and targetServer.id then
pcall(function()
Library:Notify({
Title = "Đổi máy chủ",
Content = "Đã tìm thấy máy chủ có " .. tostring(targetServer.playing) .. " người chơi! Đang dịch chuyển...",
Duration = 4
})
end)
task.wait(0.5)
UzexFilter.HopTo(targetServer.id)
pcall(function()
Library:Notify({
Title = "Đổi máy chủ",
Content = "Không vào được server này.",
Duration = 4
})
end)
else
pcall(function()
Library:Notify({
Title = "Đổi máy chủ",
Content = "Không tìm thấy máy chủ ít người. Đang chuyển đến máy chủ ngẫu nhiên...",
Duration = 4
})
end)
task.wait(0.5)
TeleportService:Teleport(placeId, LocalPlayer)
end
end)
end
Tabs.Misc:CreateSection("Máy chủ")
Tabs.Misc:CreateButton({
Name = "Vào lại máy chủ",
Callback = function()
pcall(function()
Library:Notify({
Title = "Rejoin",
Content = "Đang vào lại máy chủ hiện tại...",
Duration = 3
})
end)
task.wait(0.3)
TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end
})
Tabs.Misc:CreateButton({
Name = "Đổi máy chủ ít người",
Callback = function()
HopLowServer()
end
})
end
do
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local sessionStart = os.time()
local fishCaught = 0
local lastFish = ""
local lastReport = os.clock()
local lastSend = 0
local gameName = tostring(game.PlaceId)
task.spawn(function()
pcall(function()
gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)
end)
local COLOR_INFO = 14083839
local COLOR_GOOD = 8574880
local COLOR_WARN = 15773804
local function validWebhook(url)
url = tostring(url or "")
for _, host in ipairs({ "discord.com", "discordapp.com", "ptb.discord.com", "canary.discord.com" }) do
local prefix = "https://" .. host .. "/api/webhooks/"
if url:sub(1, #prefix) == prefix and url:match("^%d+/[%w%-_]+", #prefix + 1) then
return true
end
end
return false
end
local function uptime()
local t = os.time() - sessionStart
return string.format("%dh %dm", t // 3600, (t % 3600) // 60)
end
local currencyCache = {}
local function findCurrency(keys, exclude)
local best, bestScore
for _, root in ipairs({ PlayerData, LocalPlayer:FindFirstChild("leaderstats") }) do
if root then
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("ValueBase") then
local n = string.lower((string.gsub(d.Name, "[%s_%-]", "")))
local rank
for i, key in ipairs(keys) do
if n == key then
rank = i
break
end
end
if not rank then
for i, key in ipairs(keys) do
if string.find(n, key, 1, true) and not (exclude and string.find(n, exclude, 1, true)) then
rank = 100 + i
break
end
end
end
if rank then
local depth, p = 0, d.Parent
while p and p ~= root do
depth = depth + 1
p = p.Parent
end
local score = rank * 100 + depth
if not bestScore or score < bestScore then
best, bestScore = d, score
end
end
end
end
end
end
return best
end
local function readCurrency(slot, keys, exclude)
local inst = currencyCache[slot]
if not (inst and inst.Parent) then
inst = findCurrency(keys, exclude)
currencyCache[slot] = inst
end
local value = inst and tonumber(inst.Value)
if not value then
return "-"
end
local s, k = string.format("%d", math.floor(value + 0.5)), nil
repeat
s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
until k == 0
return s
end
local function sendWebhook(title, description, color, extra, bypassToggle)
if not (Config.WebhookEnabled or bypassToggle) then
return false, "disabled"
end
local url = Config.WebhookUrl
if not validWebhook(url) then
return false, "invalid"
end
local req = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
if not req then
return false, "no request function"
end
local wait = 1.2 - (os.clock() - lastSend)
if wait > 0 then
task.wait(wait)
end
lastSend = os.clock()
local fields = {
{ name = "Player", value = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")", inline = true },
{ name = "Uptime", value = uptime(), inline = true },
}
if Library.Tier then
table.insert(fields, 2, { name = "Tier", value = tostring(Library.Tier), inline = true })
end
pcall(function()
fields[#fields + 1] = { name = "Money", value = readCurrency("cash", { "cash", "money", "balance", "coins", "gold" }), inline = true }
fields[#fields + 1] = { name = "Tickets", value = readCurrency("ticket", { "tickets", "ticket" }, "quest"), inline = true }
fields[#fields + 1] = { name = "Gems", value = readCurrency("gem", { "gems", "gem", "crystals", "crystal" }), inline = true }
end)
for _, field in ipairs(extra or {}) do
fields[#fields + 1] = field
end
local ok, res = pcall(function()
return req({
Url = url,
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = HttpService:JSONEncode({
username = "UZEX Hub",
embeds = {
{
title = title,
description = description,
color = color or COLOR_INFO,
fields = fields,
footer = { text = "UZEX Hub" },
timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
},
},
}),
})
end)
local code = ok and type(res) == "table" and (res.StatusCode or res.status_code) or nil
return ok and (code == nil or (code >= 200 and code < 300)), code
end
pcall(function()
local ev = Events:FindFirstChild("ReplicateFishCaught")
if ev and ev:IsA("RemoteEvent") then
ev.OnClientEvent:Connect(function(charModel, fishName)
if charModel ~= LocalPlayer.Character then
return
end
fishCaught = fishCaught + 1
Library.Session = Library.Session or {}
Library.Session.fish = fishCaught
lastFish = tostring(fishName or "")
if Config.WebhookOnCatch then
task.spawn(
sendWebhook,
"Fish caught",
lastFish ~= "" and lastFish or "A fish",
COLOR_GOOD,
{ { name = "Total this session", value = tostring(fishCaught), inline = true } }
)
end
end)
end
end)
task.spawn(function()
task.wait(4)
sendWebhook("UZEX Hub", "The script is running.", COLOR_INFO, {})
end)
task.spawn(function()
while true do
pcall(function()
task.wait(30)
local minutes = tonumber(Config.WebhookInterval) or 0
if Config.WebhookEnabled and minutes >= 1 and os.clock() - lastReport >= minutes * 60 then
lastReport = os.clock()
sendWebhook(gameName, "", COLOR_INFO, {
{ name = "Fish caught", value = tostring(fishCaught), inline = true },
})
end
end)
end
end)
local GUARD_FILE = SAVE_FOLDER .. "/rejoin.log"
local FLAG_FILE = SAVE_FOLDER .. "/rejoin.flag"
local MAX_REJOINS = 4
local rejoining = false
local function recentRejoins()
local list = {}
pcall(function()
if isfile and isfile(GUARD_FILE) then
for stamp in readfile(GUARD_FILE):gmatch("%d+") do
local t = tonumber(stamp)
if t and os.time() - t < 600 then
list[#list + 1] = t
end
end
end
end)
return list
end
local function recordRejoin(list)
list[#list + 1] = os.time()
pcall(function()
if not isfolder(SAVE_FOLDER) then
makefolder(SAVE_FOLDER)
end
writefile(GUARD_FILE, table.concat(list, ","))
end)
end
local function RejoinNow(reason)
if rejoining or not Config.AutoRejoin then
return
end
local history = recentRejoins()
if #history >= MAX_REJOINS then
pcall(function()
Library:Notify({
Title = "Tạm dừng tự vào lại",
Content = "Đã vào lại quá nhiều lần trong 10 phút. Vui lòng vào lại thủ công.",
Type = "error",
Duration = 8,
})
end)
return
end
rejoining = true
recordRejoin(history)
task.spawn(function()
reason = tostring(reason or "")
if reason == "" then
reason = "Disconnected from the server."
end
pcall(function()
Library:Notify({
Title = "Mất kết nối",
Content = "Đang tự động kết nối lại...",
Type = "warning",
Duration = 6,
})
end)
local sent = false
task.spawn(function()
sendWebhook("Mất kết nối", reason, COLOR_WARN, {
{ name = "Action", value = "Rejoining", inline = true },
})
sent = true
end)
local waited = 0
while not sent and waited < 4 do
task.wait(0.25)
waited = waited + 0.25
end
pcall(function()
if not isfolder(SAVE_FOLDER) then
makefolder(SAVE_FOLDER)
end
writefile(FLAG_FILE, tostring(os.time()))
end)
QueueAutoExecute(true)
task.wait(2)
for attempt = 1, 4 do
pcall(function()
if attempt == 1 then
TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
else
TeleportService:Teleport(game.PlaceId, LocalPlayer)
end
end)
task.wait(10)
end
rejoining = false
end)
end
task.spawn(function()
pcall(function()
local gui = CoreGui:WaitForChild("RobloxPromptGui", 60)
local overlay = gui and gui:WaitForChild("promptOverlay", 60)
if not overlay then
return
end
overlay.ChildAdded:Connect(function(child)
if child.Name ~= "ErrorPrompt" then
return
end
-- Hop lỗi (server đầy...) cũng hiện hộp này nhưng vẫn còn trong server: đừng rejoin
local t0 = os.clock()
while true do
if UzexFilter.HopFailAt and os.clock() - UzexFilter.HopFailAt < 4 then
pcall(function() game:GetService("GuiService"):ClearError() end)
return
end
if not UzexFilter.HopActive or os.clock() - t0 > 1.5 then break end
task.wait(0.1)
end
local reason = ""
pcall(function()
reason = child.MessageArea.ErrorFrame.ErrorMessage.Text
end)
RejoinNow(reason)
end)
end)
end)
local STAFF_MIN_RANK = 200
local staffChecked = UzexFilter.AntiChecked
local staffHandled = false
local function isStaffPlayer(plr)
if plr == LocalPlayer then return false end
local found = false
pcall(function()
for _, a in ipairs({ "Staff", "IsStaff", "Admin", "IsAdmin", "Moderator", "IsModerator" }) do
if plr:GetAttribute(a) == true then found = true end
end
end)
if found then return true end
pcall(function()
if game.CreatorType == Enum.CreatorType.Group
and plr:GetRankInGroup(game.CreatorId) >= STAFF_MIN_RANK then
found = true
end
end)
return found
end
local function LeaveForStaff(plr)
if staffHandled or not Config.AntiStaff then return end
staffHandled = true
pcall(function()
Library:Notify({
Title = "Anti Staff",
Content = "Phát hiện quản trị viên: " .. plr.Name .. " - đang rời máy chủ",
Type = "warning",
Duration = 6,
})
end)
local sent = false
task.spawn(function()
sendWebhook("Staff detected", plr.Name .. " is in the server.", COLOR_WARN, {
{ name = "Action", value = "Leaving server", inline = true },
})
sent = true
end)
local waited = 0
while not sent and waited < 3 do
task.wait(0.25)
waited = waited + 0.25
end
rejoining = true
QueueAutoExecute(true)
pcall(function()
TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
task.wait(8)
pcall(function()
LocalPlayer:Kick("Anti Staff: " .. plr.Name)
end)
staffHandled = false
end
local function checkStaff(plr)
if staffChecked[plr] then return end
staffChecked[plr] = true
task.spawn(function()
if Config.AntiStaff and isStaffPlayer(plr) then
LeaveForStaff(plr)
end
end)
end
game:GetService("Players").PlayerAdded:Connect(checkStaff)
task.spawn(function()
while task.wait(5) do
pcall(function()
if Config.AntiStaff then
for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
checkStaff(plr)
end
end
end)
end
end)
Tabs.Settings:CreateSection("Tự vào lại")
Tabs.Settings:CreateToggle({
Flag = "AutoRejoinToggle",
Name = "Tự vào lại khi mất kết nối",
Description = "Rejoins and restarts the hub after a disconnect or kick",
CurrentValue = Config.AutoRejoin,
Callback = function(Value)
Config.AutoRejoin = Value
SaveConfig()
end
})
Tabs.Settings:CreateSection("Thông báo Discord Webhook")
Tabs.Settings:CreateToggle({
Flag = "WebhookEnabledToggle",
Name = "Thông báo qua Webhook",
CurrentValue = Config.WebhookEnabled,
Callback = function(Value)
Config.WebhookEnabled = Value
SaveConfig()
end
})
Tabs.Settings:CreateInput({
Flag = "WebhookUrlInput",
Name = "Đường dẫn Webhook",
CurrentValue = Config.WebhookUrl,
PlaceholderText = "https://discord.com/api/webhooks/...",
Callback = function(Value)
local text = (tostring(Value or ""):gsub("%s+", ""))
if text == "" then
Config.WebhookUrl = ""
SaveConfig()
elseif validWebhook(text) then
Config.WebhookUrl = text
SaveConfig()
Library:Notify({ Title = "Webhook", Content = "Đã lưu URL Webhook.", Type = "success", Duration = 3 })
else
Library:Notify({ Title = "Webhook", Content = "Đây không phải liên kết Discord Webhook.", Type = "error", Duration = 4 })
end
end
})
Tabs.Settings:CreateInput({
Flag = "WebhookIntervalInput",
Name = "Báo cáo trạng thái (phút, 0 = tắt)",
CurrentValue = tostring(Config.WebhookInterval or 0),
PlaceholderText = "0",
Numeric = true,
Callback = function(Value)
Config.WebhookInterval = math.max(0, math.floor(tonumber(Value) or 0))
SaveConfig()
end
})
Tabs.Settings:CreateToggle({
Flag = "WebhookOnCatchToggle",
Name = "Thông báo mỗi lần câu được cá",
Description = "Sends a message for each fish caught",
CurrentValue = Config.WebhookOnCatch,
Callback = function(Value)
Config.WebhookOnCatch = Value
SaveConfig()
end
})
Tabs.Settings:CreateButton({
Name = "Gửi thử Webhook",
Callback = function()
task.spawn(function()
local ok, info = sendWebhook("Test message", "Your webhook is working.", COLOR_GOOD, nil, true)
Library:Notify({
Title = "Webhook",
Content = ok and "Test message sent." or (info == "invalid" and "Set a valid webhook URL first." or "Could not send the message."),
Type = ok and "success" or "error",
Duration = 4,
})
end)
end
})
end
do
local CoreGui = game:GetService("CoreGui")
local realName = LocalPlayer.Name
local realDisplay = LocalPlayer.DisplayName
local realId = tostring(LocalPlayer.UserId)
local function digitsOnly(text)
return (tostring(text or ""):gsub("%D", ""))
end
if digitsOnly(Config.FakeId) == "" then
local digits = { "1" }
for _ = 1, 10 do
digits[#digits + 1] = tostring(math.random(0, 9))
end
Config.FakeId = table.concat(digits)
SaveConfig()
end
local function fakeName()
local text = tostring(Config.FakeName or "")
return text ~= "" and text or "Player"
end
local function fakeId()
local digits = digitsOnly(Config.FakeId)
return digits ~= "" and digits or "10000000001"
end
local function replacePlain(text, target, replacement)
local out, from = {}, 1
while true do
local s, e = string.find(text, target, from, true)
if not s then
break
end
out[#out + 1] = string.sub(text, from, s - 1)
out[#out + 1] = replacement
from = e + 1
end
out[#out + 1] = string.sub(text, from)
return table.concat(out)
end
local names = { realName, realDisplay }
if #realDisplay > #realName then
names = { realDisplay, realName }
end
local function disguise(text)
local out = text
if Config.FakeNameEnabled then
local fake = fakeName()
for _, name in ipairs(names) do
if name ~= "" and name ~= fake and not string.find(fake, name, 1, true) then
out = replacePlain(out, name, fake)
end
end
end
if Config.FakeIdEnabled then
local fake = fakeId()
if realId ~= fake and not string.find(fake, realId, 1, true) then
out = replacePlain(out, realId, fake)
end
end
return out
end
local tracked = setmetatable({}, { __mode = "k" })
local hidden = setmetatable({}, { __mode = "k" })
local watched = setmetatable({}, { __mode = "k" })
local roots = setmetatable({}, { __mode = "k" })
local function refresh(label)
local entry = tracked[label]
local source = label.Text
if entry and source == entry.shown then
source = entry.original
end
local hasId = string.find(source, realId, 1, true) ~= nil
if Config.HideId and hasId then
if hidden[label] == nil then
hidden[label] = label.Visible
end
if label.Visible then
label.Visible = false
end
elseif hidden[label] ~= nil then
label.Visible = hidden[label]
hidden[label] = nil
end
local want = source
if Config.FakeNameEnabled or Config.FakeIdEnabled then
want = disguise(source)
end
if want ~= source then
if entry and entry.original == source then
entry.shown = want
else
tracked[label] = { original = source, shown = want }
end
if label.Text ~= want then
label.Text = want
end
else
if entry and label.Text == entry.shown then
label.Text = entry.original
end
tracked[label] = nil
end
end
local function isOurs(inst)
return inst:FindFirstAncestor("UZEXHubUI") ~= nil or inst:FindFirstAncestor("UzexKeyPrompt") ~= nil
end
local function watch(inst)
if watched[inst] or not (inst:IsA("TextLabel") or inst:IsA("TextButton")) or isOurs(inst) then
return
end
watched[inst] = true
refresh(inst)
inst:GetPropertyChangedSignal("Text"):Connect(function()
refresh(inst)
end)
inst:GetPropertyChangedSignal("Visible"):Connect(function()
if hidden[inst] ~= nil and inst.Visible then
refresh(inst)
end
end)
end
local function watchRoot(root)
if not root or roots[root] then
return
end
roots[root] = true
for _, descendant in ipairs(root:GetDescendants()) do
watch(descendant)
end
root.DescendantAdded:Connect(watch)
end
local function applyDisplay(char)
local humanoid = char and char:FindFirstChildOfClass("Humanoid")
if humanoid then
pcall(function()
humanoid.DisplayName = Config.FakeNameEnabled and fakeName() or realDisplay
end)
end
end
local function applyAll()
for label in pairs(watched) do
if label.Parent then
refresh(label)
end
end
applyDisplay(LocalPlayer.Character)
end
pcall(function()
watchRoot(LocalPlayer:WaitForChild("PlayerGui"))
end)
task.spawn(function()
pcall(function()
watchRoot(CoreGui:WaitForChild("PlayerList", 60))
end)
end)
task.spawn(function()
pcall(function()
watchRoot(CoreGui:WaitForChild("ExperienceChat", 60))
end)
end)
local function onCharacter(char)
watchRoot(char)
task.wait(0.5)
applyDisplay(char)
end
LocalPlayer.CharacterAdded:Connect(function(char)
task.spawn(onCharacter, char)
end)
if LocalPlayer.Character then
task.spawn(onCharacter, LocalPlayer.Character)
end
Tabs.Misc:CreateSection("Quyền riêng tư")
applyAll()
Tabs.Misc:CreateToggle({
Flag = "HideIdToggle",
Name = "Ẩn ID",
Description = "Hides any text that shows your ID",
CurrentValue = Config.HideId,
Callback = function(Value)
Config.HideId = Value
SaveConfig()
applyAll()
end
})
Tabs.Misc:CreateToggle({
Flag = "FakeIdToggle",
Name = "ID giả",
Description = "Shows another number instead of your ID",
CurrentValue = Config.FakeIdEnabled,
Callback = function(Value)
Config.FakeIdEnabled = Value
SaveConfig()
applyAll()
end
})
Tabs.Misc:CreateInput({
Flag = "FakeIdInput",
Name = "Số ID giả",
CurrentValue = fakeId(),
PlaceholderText = "12345678901",
Numeric = true,
Callback = function(Value)
local digits = string.sub(digitsOnly(Value), 1, 16)
if digits ~= "" then
Config.FakeId = digits
SaveConfig()
applyAll()
end
end
})
Tabs.Misc:CreateToggle({
Flag = "HideNameToggle",
Name = "Ẩn tên",
Description = "Hides your name tag above your character",
CurrentValue = Config.HideName,
Callback = function(Value)
Config.HideName = Value
SaveConfig()
pcall(UzexFilter.ApplyHideName)
end
})
Tabs.Misc:CreateToggle({
Flag = "FakeNameToggle",
Name = "Tên giả",
Description = "Shows another name for you on your own screen",
CurrentValue = Config.FakeNameEnabled,
Callback = function(Value)
Config.FakeNameEnabled = Value
SaveConfig()
applyAll()
end
})
Tabs.Misc:CreateInput({
Flag = "FakeNameInput",
Name = "Nội dung tên giả",
CurrentValue = Config.FakeName,
PlaceholderText = "Player",
Callback = function(Value)
local text = (tostring(Value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
Config.FakeName = string.sub(text, 1, 20)
SaveConfig()
applyAll()
end
})
end
do
local sessionStart = os.time()
local values = {}
local lastScan = -1e9
local function norm(name)
return (string.lower(tostring(name)):gsub("[%s_%-]", ""))
end
local function scan()
lastScan = os.clock()
local list = {}
if PlayerData then
for _, d in ipairs(PlayerData:GetDescendants()) do
if d:IsA("ValueBase") then
local depth, p = 0, d.Parent
while p and p ~= PlayerData do
depth = depth + 1
p = p.Parent
end
list[#list + 1] = { inst = d, depth = depth, name = norm(d.Name) }
end
end
end
table.sort(list, function(a, b)
return a.depth < b.depth
end)
values = list
end
local function resolve(keys, exclude)
for _, key in ipairs(keys) do
for _, v in ipairs(values) do
if v.name == key and v.inst.Parent then
return v.inst
end
end
end
for _, key in ipairs(keys) do
for _, v in ipairs(values) do
if v.inst.Parent and string.find(v.name, key, 1, true)
and not (exclude and string.find(v.name, exclude, 1, true)) then
return v.inst
end
end
end
return nil
end
local function fmtNumber(n)
n = tonumber(n)
if not n then
return nil
end
if n ~= math.floor(n) then
return string.format("%.1f", n)
end
local s, k = string.format("%d", n), nil
repeat
s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
until k == 0
return s
end
local function fmtTime(seconds)
return string.format("%02d:%02d:%02d", seconds // 3600, (seconds % 3600) // 60, seconds % 60)
end
local STATS = {
{ key = "Level", keys = { "level" } },
{ key = "Balance", keys = { "cash", "money", "balance", "coins", "gold" } },
{ key = "Crystal", keys = { "crystals", "crystal" } },
{ key = "Essence", keys = { "essence" } },
{ key = "Ticket", keys = { "tickets", "ticket" }, exclude = "quest" },
{ key = "TraitReroll", keys = { "traitrerolls", "traitreroll", "reroll" } },
{ key = "FishCaught", keys = { "fishcaught", "totalfishcaught", "caught", "fishcount" } },
{ key = "HeaviestFish", keys = { "heaviestfish", "heaviest", "biggestfish", "maxfishweight" } },
{ key = "BaseHP", keys = { "basehp", "basehealth" } },
}
local function readBait()
local hotbar = PlayerData and PlayerData:FindFirstChild("Hotbar")
local baitInfo = Info and Info:FindFirstChild("Bait")
if hotbar then
for _, slot in ipairs(hotbar:GetChildren()) do
local nameValue = slot:FindFirstChild("ValueName")
local name = nameValue and tostring(nameValue.Value) or ""
if name ~= "" and ((baitInfo and baitInfo:FindFirstChild(name)) or string.find(string.lower(name), "bait", 1, true)) then
local qty = slot:FindFirstChild("Quantity")
local count = qty and fmtNumber(qty.Value)
return count and (name .. " x" .. count) or name
end
end
end
local equipped = PlayerData and (PlayerData:FindFirstChild("EquippedBait") or PlayerData:FindFirstChild("CurrentBait"))
if equipped and tostring(equipped.Value) ~= "" then
return tostring(equipped.Value)
end
return "None"
end
local function update()
local stats = Window.Stats
if not stats then
return
end
if os.clock() - lastScan > 20 then
scan()
end
stats:Set("Session", fmtTime(os.time() - sessionStart))
for _, def in ipairs(STATS) do
local inst = resolve(def.keys, def.exclude)
local shown = "-"
if inst then
shown = fmtNumber(inst.Value) or tostring(inst.Value)
end
stats:Set(def.key, shown)
end
local session = Library.Session
if session and session.fish and not resolve(STATS[7].keys) then
stats:Set("FishCaught", fmtNumber(session.fish))
end
if not resolve(STATS[9].keys) then
local char = LocalPlayer.Character
local humanoid = char and char:FindFirstChildOfClass("Humanoid")
if humanoid then
stats:Set("BaseHP", fmtNumber(humanoid.MaxHealth))
end
end
local rod = PlayerData and PlayerData:FindFirstChild("FishingRod")
stats:Set("Rod", (rod and tostring(rod.Value) ~= "") and tostring(rod.Value) or "None")
stats:Set("Bait", readBait())
end
task.spawn(function()
while true do
pcall(update)
task.wait(1)
end
end)
end
;(function()
local char, originals, titles = nil, {}, {}
local rodClone, rodSource, rodFake
local hiddenParts = {}
local function set(inst, prop, value)
originals[inst] = originals[inst] or {}
if originals[inst][prop] == nil then originals[inst][prop] = inst[prop] end
if inst[prop] ~= value then inst[prop] = value end
end
local function restore(inst)
for prop, value in pairs(originals[inst] or {}) do
pcall(function() inst[prop] = value end)
end
originals[inst] = nil
end
local function has(name, word) return string.find(string.lower(name), word, 1, true) ~= nil end
local function modelOf(name)
local folder = ReplicatedStorage:FindFirstChild("Model")
if not folder or name == "" then return nil end
return folder:FindFirstChild(name) or folder:FindFirstChild(name, true)
end
local missingModels = {}
local function rodList()
local list, seen = {}, {}
table.clear(missingModels)
local function add(name)
if seen[name] then return end
seen[name] = true
if modelOf(name) then list[#list + 1] = name else missingModels[#missingModels + 1] = name end
end
local inv = Info:FindFirstChild("Inventory")
for _, m in ipairs(inv and inv:GetChildren() or {}) do
local data = GetModuleData(m)
if data and data.Type == "Fishing Rod" then add(m.Name) end
end
local skins = Info:FindFirstChild("Skin")
for _, d in ipairs(skins and skins:GetDescendants() or {}) do
if d:IsA("ModuleScript") then add(d.Name) end
end
local exist = ReplicatedStorage:FindFirstChild("SkinExist")
for _, d in ipairs(exist and exist:GetChildren() or {}) do add(d.Name) end
local models = ReplicatedStorage:FindFirstChild("Model")
for _, d in ipairs(models and models:GetDescendants() or {}) do
if d:FindFirstChild("Stick") then add(d.Name) end
end
table.sort(list)
table.sort(missingModels)
return list
end
local function titleList()
local list = {}
local folder = Info:FindFirstChild("Player_Title") or Info:WaitForChild("Player_Title", 10)
for _, c in ipairs(folder and folder:GetChildren() or {}) do
if c.Name ~= "Default" and string.lower(c.Name) ~= "none" then
titles[c.Name] = c
list[#list + 1] = c.Name
end
end
table.sort(list)
return list
end
local function findRealRod()
local value = PlayerData:FindFirstChild("FishingRod")
local name = value and tostring(value.Value) or ""
local tool = char:FindFirstChild("Tool")
if tool and tool:FindFirstChildWhichIsA("BasePart", true) then return tool end
local fallback
for _, d in ipairs(char:GetDescendants()) do
if d ~= rodClone and not (rodClone and d:IsDescendantOf(rodClone))
and (d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart") or d:IsA("Folder"))
and (d:IsA("BasePart") or d:FindFirstChildWhichIsA("BasePart", true)) then
if d.Name == name then return d end
if not fallback and has(d.Name, "rod") and not has(d.Name, "humanoid") then fallback = d end
end
end
return fallback
end
local function anchorOf(model)
if model:IsA("BasePart") then return model end
local stick = model:FindFirstChild("Stick", true)
if stick and stick:IsA("BasePart") then return stick end
return model:FindFirstChild("Handle", true) or model:FindFirstChild("Grip", true)
or (model:IsA("Model") and model.PrimaryPart) or model:FindFirstChildWhichIsA("BasePart", true)
end
local rodConns, watchedRod = {}, nil
local lineClones = setmetatable({}, { __mode = "k" })
local lineWatched = setmetatable({}, { __mode = "k" })
local lineStyle = setmetatable({}, { __mode = "k" })
local rodVFXHook
local vfxAnchor, vfxDone
local tintHook
local rodVFXHook_scanAt, dumpedRod = 0, setmetatable({}, { __mode = "k" })
local function mapTree(orig, copy, map)
map[orig] = copy
local a, b = orig:GetDescendants(), copy:GetDescendants()
for i = 1, #a do
if b[i] then map[a[i]] = b[i] end
end
end
local function relink(map, copies)
for _, copy in ipairs(copies) do
local all = copy:GetDescendants()
all[#all + 1] = copy
for _, d in ipairs(all) do
if d:IsA("Beam") or d:IsA("Trail") then
local a0, a1 = d.Attachment0, d.Attachment1
if a0 and map[a0] then d.Attachment0 = map[a0] end
if a1 and map[a1] then d.Attachment1 = map[a1] end
end
end
end
end
local function countFx(root)
local n = 0
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then n = n + 1 end
end
return n
end
local function tryVFX()
if vfxDone or not (rodVFXHook and vfxAnchor and vfxAnchor.Parent) then return end
local ok, res = pcall(rodVFXHook, vfxAnchor)
if not ok then
warn("[Uzex] RodVFX: " .. tostring(res))
vfxDone = true
elseif res then
vfxDone = true
end
end
local auraModel, auraAnchor
local function removeRod()
for _, c in ipairs(rodConns) do c:Disconnect() end
table.clear(rodConns)
watchedRod = nil
if auraModel then auraModel:Destroy() end
auraModel, auraAnchor = nil, nil
vfxAnchor, vfxDone = nil, nil
for real, fake in pairs(lineClones) do
fake:Destroy()
pcall(restore, real)
lineClones[real] = nil
end
if rodClone then rodClone:Destroy() end
for inst in pairs(hiddenParts) do restore(inst) end
table.clear(hiddenParts)
rodClone, rodSource, rodFake = nil, nil, nil
end
local function isEffect(d)
if d:IsA("Beam") then
local n = string.lower(d.Name)
if has(n, "line") or has(n, "rope") or has(n, "playerbeam") then return false end
if d:FindFirstAncestor("Buoy") or d:FindFirstAncestor("RopeJoint") then return false end
local a0, a1 = d.Attachment0, d.Attachment1
local tool = d:FindFirstAncestor("Tool")
if tool and a0 and a1 and not (a0:IsDescendantOf(tool) and a1:IsDescendantOf(tool)) then
return false
end
return true
end
return d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Light")
or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles")
end
local function hideOne(real, d)
local body = real:FindFirstChild("Stick") or real
if isEffect(d) then
set(d, "Enabled", false)
if d:IsA("ParticleEmitter") then set(d, "Transparency", NumberSequence.new(1)) end
if not hiddenParts[d] then
hiddenParts[d] = true
rodConns[#rodConns + 1] = d:GetPropertyChangedSignal("Enabled"):Connect(function()
if d.Enabled then d.Enabled = false end
end)
end
elseif (d:IsA("BasePart") or d:IsA("Decal")) and (d == body or d:IsDescendantOf(body)) then
set(d, "Transparency", 1); hiddenParts[d] = true
end
end
local function hideReal(real)
hideOne(real, real)
for _, d in ipairs(real:GetDescendants()) do hideOne(real, d) end
if watchedRod ~= real then
watchedRod = real
rodConns[#rodConns + 1] = real.DescendantAdded:Connect(function(d)
task.defer(function()
if watchedRod == real and d.Parent then hideOne(real, d) end
end)
end)
end
end
local function feetCFrame(fallback)
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (root and hum) then return fallback, nil end
return root.CFrame, root
end
local function addAura(holder, realAnchor)
local folder = ReplicatedStorage:FindFirstChild("RodAura")
local source = folder and folder:FindFirstChild(Config.FakeRodName)
if not source then
for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
if d.Name == Config.FakeRodName and not d:IsDescendantOf(DataFolder)
and d.Parent and has(d.Parent.Name, "aura") then
source = d
break
end
end
end
if not source then return end
local aura = source:Clone()
for _, d in ipairs(aura:GetChildren()) do
if string.sub(d.Name, 1, 5) == "Skill" then d:Destroy() end
end
local all = aura:GetDescendants()
all[#all + 1] = aura
local feet, root = feetCFrame(realAnchor.CFrame)
realAnchor = root or realAnchor
for _, d in ipairs(all) do
if d:IsA("BasePart") then
d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, false, true
d.CFrame = feet
local weld = Instance.new("WeldConstraint")
weld.Part0, weld.Part1 = realAnchor, d
weld.Parent = d
elseif d:IsA("LuaSourceContainer") then
d:Destroy()
end
end
auraModel, auraAnchor = aura, realAnchor
end
local hookedAnimator, animConn
local lastThrow = 0
local biteAt = 0
local function animationsOf(name)
local folder = ReplicatedStorage:FindFirstChild("Animations")
return folder and folder:FindFirstChild(name)
end
local function onAnimation(animator, track)
if not Config.FakeRodEnabled then return end
local all = ReplicatedStorage:FindFirstChild("Animations")
local id = track.Animation and track.Animation.AnimationId
for _, a in ipairs(id and all and all:GetDescendants() or {}) do
if a:IsA("Animation") and a.AnimationId == id then
if has(a.Name, "throw") then
lastThrow = os.clock()
elseif has(a.Name, "pull") or has(a.Name, "reel") or has(a.Name, "catch") then
biteAt = os.clock()
end
break
end
end
local fakeSet = animationsOf(Config.FakeRodName)
if not (fakeSet and track.Animation) then return end
local trackId = track.Animation.AnimationId
local matched
for _, a in ipairs(all and all:GetDescendants() or {}) do
if a:IsA("Animation") and a.AnimationId == trackId then
if a:IsDescendantOf(fakeSet) then return end
matched = matched or a
end
end
if not matched or matched.Name == "Idle" then return end
local other = fakeSet:FindFirstChild(matched.Name, true)
if other and other:IsA("Animation") and other.AnimationId ~= trackId then
local new = animator:LoadAnimation(other)
new.Priority, new.Looped = track.Priority, track.Looped
new:Play()
task.defer(function() track:AdjustWeight(0.01, 0) end)
track.Stopped:Once(function() new:Stop() end)
end
end
local stance, stanceKey, warned = nil, nil, {}
local dimmed = {}
local function restoreIdle()
for track in pairs(dimmed) do
if track.IsPlaying then track:AdjustWeight(1, 0.15) end
end
table.clear(dimmed)
end
local function stopStance()
if stance then stance:Stop(0.15) stance:Destroy() end
stance, stanceKey = nil, nil
restoreIdle()
end
local function isMoving()
local character = LocalPlayer.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local root = character and character:FindFirstChild("HumanoidRootPart")
if not (humanoid and root) then return false end
local state = humanoid:GetState()
if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall
or state == Enum.HumanoidStateType.Swimming then
return true
end
local v = root.AssemblyLinearVelocity
return humanoid.MoveDirection.Magnitude > 0.1 or Vector3.new(v.X, 0, v.Z).Magnitude > 1.5
end
local function idsOf(set, ids)
for _, a in ipairs(set and set:GetDescendants() or {}) do
if a:IsA("Animation") then ids[a.AnimationId] = a.Name end
end
end
local knownIds, knownAt = nil, 0
local function knownRodIds()
if not knownIds or os.clock() - knownAt > 15 then
knownIds, knownAt = {}, os.clock()
idsOf(ReplicatedStorage:FindFirstChild("Animations"), knownIds)
end
return knownIds
end
local function updateStance()
if not (Config.FakeRodEnabled and rodClone and rodClone.Parent and hookedAnimator) then
stopStance()
return
end
local fakeSet = animationsOf(Config.FakeRodName)
local idle = fakeSet and fakeSet:FindFirstChild("Idle", true)
if not (idle and idle:IsA("Animation")) then
if not warned[Config.FakeRodName] then
warned[Config.FakeRodName] = true
print("[Uzex] no Idle animation for " .. Config.FakeRodName)
end
stopStance()
return
end
local key = Config.FakeRodName .. tostring(hookedAnimator)
if stanceKey ~= key then
stopStance()
stance, stanceKey = hookedAnimator:LoadAnimation(idle), key
stance.Looped = true
end
if isMoving() then
if stance.IsPlaying then stance:Stop(0.15) end
restoreIdle()
return
end
local ids = knownRodIds()
idsOf(fakeSet, ids)
local generic = ReplicatedStorage:FindFirstChild("RodIdle")
if generic and generic:IsA("Animation") then ids[generic.AnimationId] = "Idle" end
local fakeIds = {}
idsOf(fakeSet, fakeIds)
local busyRod = false
for _, track in ipairs(hookedAnimator:GetPlayingAnimationTracks()) do
local id = track.Animation and track.Animation.AnimationId
local kind = id and ids[id]
if track ~= stance and kind then
local lower = string.lower(kind)
local standing = kind == "Idle" or string.find(lower, "wait", 1, true)
or string.find(lower, "stand", 1, true) or string.find(lower, "hold", 1, true)
if standing then
if id ~= idle.AnimationId then
if kind ~= "Idle" and fakeIds[id] then
busyRod = true
else
stance.Priority = track.Priority
dimmed[track] = true
track:AdjustWeight(0.01, 0.1)
end
end
else
busyRod = true
end
end
end
if busyRod then
if stance.IsPlaying then stance:Stop(0.1) end
elseif not stance.IsPlaying then
stance:Play(0.15)
end
end
task.spawn(function()
while task.wait(0.1) do
pcall(function()
local ok, err = pcall(updateStance)
if not ok and not warned.error then
warned.error = true
warn("[Uzex] FakeStance: " .. tostring(err))
end
end)
end
end)
local function hookAnimator()
local humanoid = char:FindFirstChildOfClass("Humanoid")
local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
if animator == hookedAnimator then return end
if animConn then animConn:Disconnect() end
hookedAnimator = animator
animConn = animator and animator.AnimationPlayed:Connect(function(track)
pcall(onAnimation, animator, track)
end)
end
local function updateRod()
local template = Config.FakeRodEnabled and modelOf(Config.FakeRodName)
local real = template and findRealRod()
if not real then removeRod() return end
if rodClone and rodClone.Parent and rodSource == real and rodFake == Config.FakeRodName then
hideReal(real)
tryVFX()
return
end
removeRod()
if real.Name == "Tool" and not real:FindFirstChild("Stick") then return end
local realAnchor = anchorOf(real)
if not realAnchor then return end
local holder = Instance.new("Model")
holder.Name = "UzexFakeVisual"
local stickTemplate = template:FindFirstChild("Stick") or template
local copy = stickTemplate:Clone()
if not copy then return end
copy.Parent = holder
local extraEffects = {}
if stickTemplate ~= template then
for _, c in ipairs(template:GetChildren()) do
if c ~= stickTemplate then
if c:IsA("Attachment") or isEffect(c) then
extraEffects[#extraEffects + 1] = c
elseif c:IsA("BasePart") or c:IsA("Model") or c:IsA("Folder") then
for _, inner in ipairs(c:GetDescendants()) do
if isEffect(inner) then
local extra = c:Clone()
extra.Parent = holder
break
end
end
end
end
end
end
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end
end
local anchor = anchorOf(copy)
if not anchor then holder:Destroy() return end
do
local map, copies = {}, {}
for _, c in ipairs(extraEffects) do
local extra = c:Clone()
mapTree(c, extra, map)
copies[#copies + 1] = extra
extra.Parent = anchor
end
relink(map, copies)
end
local base = anchor.CFrame
local parts = {}
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("BasePart") then parts[#parts + 1] = { d, base:ToObjectSpace(d.CFrame) } end
end
local keepJoint, driven = {}, {}
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("Motor6D") and d.Part0 and d.Part1
and d.Part0:IsDescendantOf(holder) and d.Part1:IsDescendantOf(holder) then
keepJoint[d] = true
driven[d.Part1] = true
end
end
for _, d in ipairs(holder:GetDescendants()) do
if (d:IsA("JointInstance") or d:IsA("WeldConstraint")) and not keepJoint[d] then d:Destroy() end
end
for _, item in ipairs(parts) do
local part = item[1]
part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, false, true
if not driven[part] then
part.CFrame = realAnchor.CFrame * item[2]
local weld = Instance.new("WeldConstraint")
weld.Part0, weld.Part1 = realAnchor, part
weld.Parent = part
end
end
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("AnimationController") and not d:FindFirstChildOfClass("Animator") then
Instance.new("Animator").Parent = d
end
end
addAura(holder, realAnchor)
if tintHook then tintHook(holder:GetDescendants()) end
hideReal(real)
holder.Parent = char
rodClone, rodSource, rodFake = holder, real, Config.FakeRodName
vfxAnchor, vfxDone = anchor, false
do
local e, en, b, t, l = 0, 0, 0, 0, 0
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("ParticleEmitter") then e = e + 1 if d.Enabled then en = en + 1 end
elseif d:IsA("Beam") then b = b + 1
elseif d:IsA("Trail") then t = t + 1
elseif d:IsA("Light") then l = l + 1 end
end
print(string.format("[Uzex] fake rod %s clone fx: emitters=%d (enabled=%d) beams=%d trails=%d lights=%d", Config.FakeRodName, e, en, b, t, l))
if e > 0 and en == 0 and b == 0 and t == 0 then
local SKIPN = { Slash = true, Break = true, Buoy = true, Hit = true }
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("ParticleEmitter") and not d.Enabled and not d:GetAttribute("EmitCount") then
local skip, par = false, d.Parent
while par and par ~= holder do
if SKIPN[par.Name] or string.sub(par.Name, 1, 5) == "Skill" then skip = true break end
par = par.Parent
end
if not skip then d.Enabled = true end
end
end
end
end
tryVFX()
task.spawn(function()
local SKIP = { Slash = true, Break = true, Buoy = true, Skill = true }
while holder.Parent and rodClone == holder do
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("ParticleEmitter") and not d.Enabled and d:GetAttribute("EmitCount") then
local skip, p = false, d.Parent
while p and p ~= holder do
if SKIP[p.Name] then skip = true break end
p = p.Parent
end
if not skip then pcall(d.Emit, d, tonumber(d:GetAttribute("EmitCount")) or 10) end
end
end
task.wait(1)
end
end)
rodConns[#rodConns + 1] = realAnchor.AncestryChanged:Connect(function()
if not realAnchor:IsDescendantOf(char) then removeRod() end
end)
end
local fakeObject, fakeName, hiddenFrame, hiddenGuild
local raisedGuild
local function unraiseGuild()
local guild = raisedGuild
raisedGuild = nil
local o = guild and originals[guild]
if o and o.Position ~= nil then
pcall(function() guild.Position = o.Position end)
o.Position = nil
end
end
local titleConn
local hiddenContent = {}
local nameLabel, nameGradient, offGradient
local function restoreName()
if nameGradient then nameGradient:Destroy() end
if offGradient then restore(offGradient) end
if nameLabel then restore(nameLabel) end
nameLabel, nameGradient, offGradient = nil, nil, nil
end
local function colorName(equipped, template)
local label = equipped and equipped:FindFirstChild("PlayerName", true)
if not (label and label:IsA("TextLabel")) then restoreName() return end
local style = template:FindFirstChild("PlayerName", true)
if not style then
local frame = template:FindFirstChild("Frame")
style = frame and frame:FindFirstChild("Title")
end
if not (style and style:IsA("TextLabel")) then return end
if nameLabel ~= label then restoreName() nameLabel = label end
set(label, "TextColor3", style.TextColor3)
local gradient = style:FindFirstChildWhichIsA("UIGradient")
local own = label:FindFirstChildWhichIsA("UIGradient")
if own and own ~= nameGradient then offGradient = own set(own, "Enabled", false) end
if gradient and not (nameGradient and nameGradient.Parent) then
nameGradient = gradient:Clone()
nameGradient.Parent = label
end
if gradient and nameGradient then
nameGradient.Color, nameGradient.Offset, nameGradient.Rotation = gradient.Color, gradient.Offset, gradient.Rotation
end
end
local function removeTitle()
restoreName()
unraiseGuild()
if fakeObject then fakeObject:Destroy() end
if hiddenFrame then restore(hiddenFrame) end
local list = {}
for inst in pairs(hiddenContent) do list[#list + 1] = inst end
table.clear(hiddenContent)
for _, inst in ipairs(list) do restore(inst) end
if titleConn then titleConn:Disconnect() titleConn = nil end
fakeObject, fakeName, hiddenFrame = nil, nil, nil
end
local function isNoneText(label)
return label:IsA("TextLabel") and string.lower((string.gsub(label.Text, "%s+", ""))) == "none"
end
local function clearNone(obj, titleName, equipped)
local realName = equipped and equipped:FindFirstChild("PlayerName", true)
for _, d in ipairs(obj:GetDescendants()) do
if d.Name == "PlayerName" and realName and d ~= realName and not realName:IsDescendantOf(obj) then
d:Destroy()
elseif isNoneText(d) then
if d.Name == "PlayerName" then
d.Text = LocalPlayer.DisplayName
else
d.Text = titleName
end
end
end
if isNoneText(obj) then obj.Text = titleName end
end
local watchedGui = setmetatable({}, { __mode = "k" })
local function hideOneGui(d)
if not fakeObject or d == fakeObject or d:IsDescendantOf(fakeObject) then return end
local props
if d:IsA("GuiObject") then
props = { "BackgroundTransparency" }
if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
props[2], props[3] = "TextTransparency", "TextStrokeTransparency"
elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
props[2] = "ImageTransparency"
end
elseif d:IsA("UIStroke") then
props = { "Transparency" }
else
return
end
hiddenContent[d] = true
for _, prop in ipairs(props) do
set(d, prop, 1)
if not watchedGui[d] then
d:GetPropertyChangedSignal(prop):Connect(function()
if hiddenContent[d] and fakeObject and d[prop] ~= 1 then d[prop] = 1 end
end)
end
end
watchedGui[d] = true
end
local function updateTags()
local root = char:FindFirstChild("HumanoidRootPart")
if not root then return end
local equipped = root:FindFirstChild("EquippedTitle")
local guild = equipped and equipped:FindFirstChild("GuildFrame")
if hiddenGuild and (not Config.HideGuild or hiddenGuild ~= guild) then
restore(hiddenGuild)
hiddenGuild = nil
end
if Config.HideGuild and guild then
set(guild, "Visible", false)
hiddenGuild = guild
end
local name = Config.FakeTitleName
local source = Config.FakeTitleEnabled and titles[name]
local template = source and source:FindFirstChildWhichIsA("BillboardGui", true)
if not (template and template:FindFirstChild("Frame")) then removeTitle() return end
local real = equipped and equipped:FindFirstChild("Frame")
if fakeObject and (not fakeObject.Parent or fakeName ~= name or hiddenFrame ~= real) then
removeTitle()
end
if not fakeObject then
if real then
fakeObject = template.Frame:Clone()
fakeObject.Name = "UzexFakeTitle"
fakeObject.AnchorPoint = Vector2.zero
fakeObject.Position, fakeObject.Size = UDim2.new(0, 0, 0, 0), UDim2.fromScale(1, 1)
fakeObject.Visible = true
fakeObject.Parent = real
elseif equipped then
fakeObject = template.Frame:Clone()
fakeObject.Name = "UzexFakeTitle"
fakeObject.Visible = true
fakeObject.Parent = equipped
else
fakeObject = template:Clone()
fakeObject.Name = "UzexFakeTitle"
fakeObject.Adornee = root
fakeObject.Parent = root
end
fakeName, hiddenFrame = name, real
end
if real then
hideOneGui(real)
for _, d in ipairs(real:GetDescendants()) do hideOneGui(d) end
if not titleConn then
titleConn = real.DescendantAdded:Connect(function(d)
task.defer(function() if fakeObject then hideOneGui(d) end end)
end)
end
end
pcall(clearNone, fakeObject, name, equipped)
local layout = equipped and (equipped:FindFirstChildWhichIsA("UIListLayout") or equipped:FindFirstChildWhichIsA("UIGridLayout"))
if not real and guild and not layout and fakeObject.Parent == equipped and fakeObject:IsA("GuiObject") then
local base = (originals[guild] and originals[guild].Position) or guild.Position
fakeObject.AnchorPoint = guild.AnchorPoint
fakeObject.Position = base
if not Config.HideGuild then
local h = fakeObject.AbsoluteSize.Y
if h <= 0 then h = fakeObject.Size.Y.Offset end
if h <= 0 then h = 30 end
set(guild, "Position", base + UDim2.fromOffset(0, h))
raisedGuild = guild
elseif raisedGuild then
unraiseGuild()
end
elseif raisedGuild then
unraiseGuild()
end
colorName(equipped, template)
end
local busy = false
local function apply()
if busy then return end
busy = true
local ok, err = pcall(function()
if LocalPlayer.Character ~= char then
removeRod() removeTitle()
hiddenGuild = nil
char = LocalPlayer.Character
end
if char then
pcall(hookAnimator)
local rodOk, rodErr = pcall(updateRod)
if not rodOk then warn("[Uzex] FakeRod: " .. tostring(rodErr)) end
updateTags()
end
end)
busy = false
if not ok then warn("[Uzex] FakeCosmetic: " .. tostring(err)) end
end
local CAST_EFFECTS = { Slash = true, Break = true, Buoy = true, RodVFX = true }
local function fakeActive()
local value = PlayerData:FindFirstChild("FishingRod")
return Config.FakeRodEnabled and Config.FakeRodName ~= "" and value
and tostring(value.Value) ~= Config.FakeRodName
end
local function mute(d)
if d:GetAttribute("UzexFake") or not isEffect(d) then return end
if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
d.Transparency = NumberSequence.new(1)
end
d.Enabled = false
d:GetPropertyChangedSignal("Enabled"):Connect(function()
if d.Enabled then d.Enabled = false end
end)
end
local castCache, castMissAt, castPrinted = {}, {}, {}
local function castTemplate(name)
local key = Config.FakeRodName .. "/" .. name
local hit = castCache[key]
if hit then
if hit.Parent then return hit end
castCache[key] = nil
elseif castMissAt[key] and os.clock() - castMissAt[key] < 3 then
return nil
end
local result, bestScore = false, -1
for _, rod in ipairs(ReplicatedStorage:GetDescendants()) do
if rod.Name == name and not rod:IsDescendantOf(DataFolder) then
local d = rod:FindFirstChild(Config.FakeRodName)
if d and (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Folder")) then
local score = countFx(d)
if score > bestScore then result, bestScore = d, score end
end
end
if rod.Name == Config.FakeRodName and not rod:IsDescendantOf(DataFolder) then
for _, d in ipairs(rod:GetDescendants()) do
if d.Name == name and (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Folder")) then
local score = 0
for _, inner in ipairs(d:GetDescendants()) do
if inner:IsA("ParticleEmitter") or inner:IsA("Beam") or inner:IsA("Trail") then
score = score + 1
end
end
if score > bestScore then result, bestScore = d, score end
end
end
end
end
if result then
castCache[key], castMissAt[key] = result, nil
else
castMissAt[key] = os.clock()
end
local shown = result and result:GetFullName() or "none"
if castPrinted[key] ~= shown then
castPrinted[key] = shown
print("[Uzex] cast VFX " .. key .. " = " .. shown)
end
return result or nil
end
local function emitOnce(all)
if tintHook then tintHook(all) end
for _, d in ipairs(all) do
if d:IsA("ParticleEmitter") and not d.Enabled then
d:Emit(tonumber(d:GetAttribute("EmitCount")) or 10)
end
end
end
local function inBuoy(inst)
return inst.Name == "Buoy" or inst:FindFirstAncestor("Buoy") ~= nil
end
local function markFake(copy)
local all = copy:GetDescendants()
all[#all + 1] = copy
for _, d in ipairs(all) do d:SetAttribute("UzexFake", true) end
return all
end
local function graft(src, child, dst, map, copies)
if not dst:IsA("BasePart") then return end
local copy = child:Clone()
if map then
mapTree(child, copy, map)
copies[#copies + 1] = copy
end
local all = markFake(copy)
for _, d in ipairs(all) do
if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
d:Destroy()
end
end
all = markFake(copy)
for _, d in ipairs(all) do
if d:IsA("BasePart") then
local offset = src:IsA("BasePart") and src.CFrame:ToObjectSpace(d.CFrame) or CFrame.new()
if offset.Position.Magnitude > 30 then offset = CFrame.new() end
if inBuoy(dst) then offset = offset - offset.Position end
d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, false, true
d.CFrame = dst.CFrame * offset
local weld = Instance.new("WeldConstraint")
weld.Part0, weld.Part1 = dst, d
weld.Parent = d
end
end
copy.Parent = dst
emitOnce(all)
end
local function sameChild(dst, c)
for _, m in ipairs(dst:GetChildren()) do
if m.Name == c.Name and m.ClassName == c.ClassName and not m:GetAttribute("UzexFake") then
return m
end
end
end
local function transplant(src, dst, map, copies)
local top = map == nil
if top then map, copies = {}, {} end
for _, c in ipairs(src:GetChildren()) do
if c:IsA("Attachment") or isEffect(c) then
local copy = c:Clone()
mapTree(c, copy, map)
copies[#copies + 1] = copy
local all = markFake(copy)
if copy:IsA("Attachment") and inBuoy(dst) then
local same = sameChild(dst, c)
copy.Position = same and same.Position or Vector3.zero
if same then copy.Orientation = same.Orientation end
end
copy.Parent = dst
emitOnce(all)
elseif c:IsA("Sound") then
local sound = sameChild(dst, c)
if sound then
local playing = sound.IsPlaying
sound.SoundId = c.SoundId
if playing then sound:Stop() sound:Play() end
end
else
local match = sameChild(dst, c)
if match then
transplant(c, match, map, copies)
elseif c:IsA("BasePart") or c:IsA("Model") or c:IsA("Folder") then
graft(src, c, dst, map, copies)
end
end
end
if top then relink(map, copies) end
end
rodVFXHook = function(anchor)
local template = castTemplate("RodVFX")
if template then
transplant(template, anchor)
print("[Uzex] RodVFX applied from " .. template:GetFullName() .. " (fx=" .. countFx(template) .. ")")
return true
end
local folder = ReplicatedStorage:FindFirstChild("VFX")
local rod = folder and folder:FindFirstChild(Config.FakeRodName)
if rod then
local temp = rod:Clone()
for _, c in ipairs(temp:GetChildren()) do
if CAST_EFFECTS[c.Name] or string.sub(c.Name, 1, 5) == "Skill" then c:Destroy() end
end
transplant(temp, anchor)
print("[Uzex] RodVFX applied from VFX/" .. Config.FakeRodName .. " (fx=" .. countFx(temp) .. ")")
temp:Destroy()
return true
end
if os.clock() - (rodVFXHook_scanAt or 0) < 3 then return false end
rodVFXHook_scanAt = os.clock()
local modelFolder = ReplicatedStorage:FindFirstChild("Model")
local temp = Instance.new("Folder")
local used = {}
for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
if r.Name == Config.FakeRodName and not r:IsDescendantOf(DataFolder)
and not (modelFolder and r:IsDescendantOf(modelFolder))
and not (r.Parent and has(r.Parent.Name, "aura"))
and not string.find(r:GetFullName(), "NPC", 1, true)
and (r:IsA("Folder") or r:IsA("Model") or r:IsA("BasePart") or r:IsA("Configuration")) then
if not dumpedRod[r] then
dumpedRod[r] = true
local names = {}
for i, c in ipairs(r:GetChildren()) do
if i > 40 then names[#names + 1] = "..." break end
local n = countFx(c)
names[#names + 1] = c.Name .. "(" .. c.ClassName .. (n > 0 and (",fx=" .. n) or "") .. ")"
end
print("[Uzex] " .. r:GetFullName() .. " -> " .. table.concat(names, ", "))
end
for _, c in ipairs(r:GetChildren()) do
local skip = CAST_EFFECTS[c.Name] or string.sub(c.Name, 1, 5) == "Skill" or c.Name == "Stick"
or c.Name == "RopeJoint" or c:IsA("JointInstance") or c:IsA("Constraint")
or c:IsA("Animation") or c:IsA("LuaSourceContainer") or c:IsA("ValueBase")
if not skip and (c:IsA("Attachment") or isEffect(c) or countFx(c) > 0) then
c:Clone().Parent = temp
used[#used + 1] = c:GetFullName()
end
end
end
end
if #used == 0 then
temp:Destroy()
dumpedRod.fails = (dumpedRod.fails or 0) + 1
if dumpedRod.fails >= 4 then
dumpedRod.fails = 0
print("[Uzex] RodVFX: no extra effects found for " .. Config.FakeRodName)
return true
end
return false
end
transplant(temp, anchor)
print("[Uzex] RodVFX fallback applied: " .. table.concat(used, "; ") .. " (fx=" .. countFx(temp) .. ")")
temp:Destroy()
return true
end
local function burst(template, real)
if not real.Parent then return end
local copy = template:Clone()
copy.Name = "UzexFakeSlash"
local all = markFake(copy)
for _, d in ipairs(all) do
if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
d:Destroy()
end
end
all = markFake(copy)
local anchor = real.CFrame
local character = LocalPlayer.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if root and humanoid then
anchor = CFrame.new(root.Position) * (real.CFrame - real.CFrame.Position)
end
local base = copy.CFrame
for _, d in ipairs(all) do
if d:IsA("BasePart") then
local offset = base:ToObjectSpace(d.CFrame)
if offset.Position.Magnitude > 30 then offset = CFrame.new() end
d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
d.CFrame = anchor * offset
end
end
if tintHook then tintHook(all) end
copy.Parent = workspace
for _, d in ipairs(all) do
if d:IsA("ParticleEmitter") then
task.delay(tonumber(d:GetAttribute("EmitDelay")) or 0.1, function()
if d.Parent then d:Emit(tonumber(d:GetAttribute("EmitCount")) or 10) end
end)
if d.Enabled then task.delay(0.6, function() d.Enabled = false end) end
elseif d:IsA("Sound") then
d:Play()
end
end
task.delay(5, function() copy:Destroy() end)
end
local castConn, ownBuoy
local function hookCast(character)
if castConn then castConn:Disconnect() end
castConn = character.DescendantAdded:Connect(function(d)
if not fakeActive() then return end
local top, p = nil, d
while p and p ~= character do
if p.Name == "Tool" or p.Name == "UzexFakeVisual" then return end
if CAST_EFFECTS[p.Name] then top = p end
p = p.Parent
end
if not top then return end
if top.Name == "Buoy" and top:IsA("BasePart") then ownBuoy = top end
pcall(mute, d)
if d:IsA("Sound") and top.Name == "Slash" then d.Volume = 0 end
if d == top then
for _, inner in ipairs(d:GetDescendants()) do pcall(mute, inner) end
local template = top.Name ~= "RodVFX" and castTemplate(top.Name)
if template and top.Name == "Slash" and top:IsA("BasePart") and template:IsA("BasePart") then
task.delay(0.05, function()
if os.clock() - lastThrow > 3 then return end
for _, inner in ipairs(top:GetDescendants()) do
if inner:IsA("Sound") then inner.Volume = 0 end
end
local ok, err = pcall(burst, template, top)
if not ok then warn("[Uzex] FakeSlash: " .. tostring(err)) end
end)
elseif template then
task.defer(pcall, transplant, template, top)
end
end
end)
end
LocalPlayer.CharacterAdded:Connect(hookCast)
if LocalPlayer.Character then hookCast(LocalPlayer.Character) end
local auraHook = { on = false, at = -100, tail = 0.3 }
local biteBuoy
do
local minigame = Events:FindFirstChild("FishingMinigame")
if minigame then
minigame.OnClientEvent:Connect(function(target, second)
if target and second then auraHook.on, auraHook.since = true, os.clock() end
end)
end
local function watchCast(character)
character:GetAttributeChangedSignal("Fishing"):Connect(function()
auraHook.on = false
if character:GetAttribute("Fishing") then auraHook.at = -100 end
end)
end
LocalPlayer.CharacterAdded:Connect(watchCast)
if LocalPlayer.Character then watchCast(LocalPlayer.Character) end
local caught = Events:FindFirstChild("ReplicateFishCaught")
if caught then
caught.OnClientEvent:Connect(function(charModel)
if charModel == LocalPlayer.Character and auraHook.on then
auraHook.on, auraHook.at = false, os.clock()
end
end)
end
end
local function isFishing()
local now = os.clock()
if lastThrow > (auraHook.since or 0) then
auraHook.on, auraHook.at = false, -100
end
if auraHook.on then
local character = LocalPlayer.Character
local bar = MainGui and MainGui:FindFirstChild("Fishing")
local inGame = (bar and bar.Visible) or now - (auraHook.since or 0) < 1
if inGame and character and character:GetAttribute("Fishing") then
auraHook.at = now
return true
end
auraHook.on = false
end
return now - auraHook.at < auraHook.tail
end
local function setAura(show)
if not (auraModel and rodClone and rodClone.Parent) then return end
local shown = auraModel.Parent ~= nil
if show == shown then return end
do
local c = LocalPlayer.Character
local bar = MainGui and MainGui:FindFirstChild("Fishing")
print(string.format("[Uzex] aura %s fishing=%s bar=%s hook=%s sinceBite=%.1f sinceThrow=%.1f always=%s",
show and "ON" or "OFF", tostring(c and c:GetAttribute("Fishing")), tostring(bar and bar.Visible),
tostring(auraHook.on), os.clock() - (auraHook.since or 0), os.clock() - lastThrow, tostring(Config.FakeAuraAlways)))
end
if show then
if not (auraAnchor and auraAnchor.Parent) then return end
local all = auraModel:GetDescendants()
all[#all + 1] = auraModel
local feet = feetCFrame(auraAnchor.CFrame)
for _, d in ipairs(all) do
if d:IsA("BasePart") then d.CFrame = feet end
end
auraModel.Parent = rodClone
if tintHook then tintHook(all) end
else
auraModel.Parent = nil
end
end
local BITE_WORDS = { "bite", "hook", "strike", "catch", "pull", "reel", "fight" }
local biteTrack
local function playBiteAnim()
if not (Config.FakeRodEnabled and hookedAnimator) then return end
local set = animationsOf(Config.FakeRodName)
if not set then return end
local pickAnim
for _, word in ipairs(BITE_WORDS) do
for _, a in ipairs(set:GetDescendants()) do
if a:IsA("Animation") and has(a.Name, word) then pickAnim = a break end
end
if pickAnim then break end
end
if not pickAnim then
if not warned.bite then
warned.bite = true
print("[Uzex] no bite animation for " .. Config.FakeRodName)
end
return
end
if biteTrack then biteTrack:Stop(0.1) end
biteTrack = hookedAnimator:LoadAnimation(pickAnim)
biteTrack.Priority = Enum.AnimationPriority.Action
biteTrack.Looped = false
biteTrack:Play(0.1)
end
task.spawn(function()
while task.wait(0.1) do
pcall(function()
local character = LocalPlayer.Character
local skills = character and character:FindFirstChild("Skills")
local usingSkill = false
for _, v in ipairs(skills and skills:GetChildren() or {}) do
if v:IsA("NumberValue") and (v:GetAttribute("UsingSkill") or 0) > 0 then usingSkill = true break end
end
if usingSkill then auraHook.since = os.clock() end
setAura(Config.FakeRodEnabled and not usingSkill and (Config.FakeAuraAlways or isFishing()))
end)
end
end)
local function isMyBuoy(buoy)
local mine = "PlayerBeam_" .. LocalPlayer.UserId .. "_"
local foreign = false
local scope = buoy.Parent
if not scope or scope == workspace:FindFirstChild("Fishes") then scope = buoy end
for _, d in ipairs(scope:GetDescendants()) do
if d:IsA("Beam") and string.sub(d.Name, 1, 11) == "PlayerBeam_" then
if string.sub(d.Name, 1, #mine) == mine then return true end
foreign = true
end
end
if foreign then return false end
if ownBuoy and ownBuoy.Parent and (buoy.Position - ownBuoy.Position).Magnitude < 30 then return true end
return buoy.Position.Magnitude < 5 and os.clock() - lastThrow < 3
end
local dressed = setmetatable({}, { __mode = "k" })
local function dressBuoy(buoy)
if dressed[buoy] then return end
dressed[buoy] = true
task.delay(0.1, function()
local template = fakeActive() and castTemplate("Buoy")
if not (template and buoy.Parent) then return end
local ok, err = pcall(transplant, template, buoy)
if not ok then warn("[Uzex] FakeBuoy: " .. tostring(err)) return end
while task.wait(0.6) and buoy.Parent and fakeActive() do
pcall(function()
for _, d in ipairs(buoy:GetDescendants()) do
if d:IsA("ParticleEmitter") and d:GetAttribute("UzexFake") and not d.Enabled then
d:Emit(tonumber(d:GetAttribute("EmitCount")) or 3)
end
end
end)
end
end)
end
task.spawn(function()
local fishes = workspace:WaitForChild("Fishes", 30)
if not fishes then return end
fishes.DescendantAdded:Connect(function(d)
if not fakeActive() then return end
if d.Name == "Model" and d:IsA("Model") and d.Parent and d.Parent.Parent == fishes then
task.defer(function()
local mine = d.Parent:FindFirstChild("Buoy")
if mine and mine:IsA("BasePart") and isMyBuoy(mine) then
biteBuoy, biteAt = d, os.clock()
pcall(playBiteAnim)
end
end)
end
local buoy = d
while buoy and buoy ~= fishes and buoy.Name ~= "Buoy" do buoy = buoy.Parent end
if not (buoy and buoy ~= fishes and buoy:IsA("BasePart") and isMyBuoy(buoy)) then return end
pcall(mute, d)
for _, inner in ipairs(d:GetDescendants()) do pcall(mute, inner) end
dressBuoy(buoy)
end)
end)
local USE_SKIN_ATTACHMENT = false
local function mapRodAttachment(realAtt, styleAtt)
if not USE_SKIN_ATTACHMENT and realAtt then
if realAtt:FindFirstAncestor("Buoy") then return realAtt end
return realAtt
end
if not (rodClone and rodClone.Parent) then return realAtt end
if (realAtt and realAtt:FindFirstAncestor("Buoy")) or (styleAtt and styleAtt:FindFirstAncestor("Buoy")) then
return realAtt
end
for _, att in ipairs({ styleAtt or false, realAtt or false }) do
if att then
local m = rodClone:FindFirstChild(att.Name, true)
if m and m:IsA("Attachment") and m ~= att then return m end
end
end
return realAtt
end
local function styleLine(line, template, name)
local style = template:FindFirstChild(name, true)
if not (style and style:IsA("Beam")) then style = template:FindFirstChild("Beam", true) end
if not (style and style:IsA("Beam")) then return end
if not line.Parent then return end
local fake = lineClones[line]
if not (fake and fake.Parent) then
if fake then fake:Destroy() end
fake = style:Clone()
for _, d in ipairs(fake:GetDescendants()) do
if d:IsA("LuaSourceContainer") then d:Destroy() end
end
fake.Name = "UzexFakeLine"
fake:SetAttribute("UzexFake", true)
fake.Parent = line.Parent
lineClones[line] = fake
lineStyle[fake] = style
if tintHook then tintHook({ fake }) end
end
fake.Attachment0 = mapRodAttachment(line.Attachment0, style.Attachment0)
fake.Attachment1 = mapRodAttachment(line.Attachment1, style.Attachment1)
fake.Enabled = true
set(line, "Enabled", false)
hiddenParts[line] = true
if not lineWatched[line] then
lineWatched[line] = true
line:GetPropertyChangedSignal("Enabled"):Connect(function()
if line.Enabled and lineClones[line] and fakeActive() then line.Enabled = false end
end)
end
end
local function updateLines()
local character = LocalPlayer.Character
local template = fakeActive() and character and castTemplate("Buoy")
if not template then
for real, fake in pairs(lineClones) do
fake:Destroy()
pcall(restore, real)
lineClones[real] = nil
end
return
end
local mine = "PlayerBeam_" .. LocalPlayer.UserId .. "_"
local function scan(container, inBuoy)
for _, d in ipairs(container and container:GetDescendants() or {}) do
if d:IsA("Beam") and not d:GetAttribute("UzexFake") then
if string.sub(d.Name, 1, #mine) == mine then
styleLine(d, template, string.sub(d.Name, #mine + 1))
elseif inBuoy then
local buoy = d:FindFirstAncestor("Buoy")
if buoy and (container == character or (buoy:IsA("BasePart") and isMyBuoy(buoy))) then
styleLine(d, template, d.Name)
end
end
end
end
end
scan(character, true)
scan(workspace:FindFirstChild("Fishes"), true)
scan(workspace:FindFirstChild("Trash"), false)
end
task.spawn(function()
local warned = false
while task.wait(0.2) do
pcall(function()
local ok, err = pcall(updateLines)
if not ok and not warned then
warned = true
warn("[Uzex] FakeLine: " .. tostring(err))
end
end)
end
end)
local tinted = setmetatable({}, { __mode = "k" })
local function baseOf(d, prop)
local o = originals[d]
if o and o[prop] ~= nil then return o[prop] end
return d[prop]
end
local function shade(c, color)
local th, ts, tv = color:ToHSV()
local _, _, v = c:ToHSV()
return Color3.fromHSV(th, ts, math.clamp(v * tv, 0, 1))
end
local function recolor(d, prop, color)
local base = baseOf(d, prop)
local value
if typeof(base) == "ColorSequence" then
local points = {}
for _, k in ipairs(base.Keypoints) do
points[#points + 1] = ColorSequenceKeypoint.new(k.Time, shade(k.Value, color))
end
value = ColorSequence.new(points)
elseif typeof(base) == "Color3" then
value = shade(base, color)
else
return
end
set(d, prop, value)
tinted[d] = true
end
local TINT_PROPS = {
ParticleEmitter = { "Color" }, Trail = { "Color" }, Beam = { "Color" },
Fire = { "Color", "SecondaryColor" }, Smoke = { "Color" }, Sparkles = { "SparkleColor" },
Highlight = { "FillColor", "OutlineColor" },
Decal = { "Color3" }, Texture = { "Color3" },
}
local function tint(d, color)
if d:IsA("Light") then
recolor(d, "Color", color)
elseif d:IsA("BasePart") then
recolor(d, "Color", color)
else
local props = TINT_PROPS[d.ClassName]
for _, prop in ipairs(props or {}) do recolor(d, prop, color) end
end
end
local function tintTree(root, color)
if not root then return end
tint(root, color)
for _, d in ipairs(root:GetDescendants()) do tint(d, color) end
end
local function tintOnlyFake(root, color)
for _, d in ipairs(root and root:GetDescendants() or {}) do
if d:GetAttribute("UzexFake") then tint(d, color) end
end
end
tintHook = function(list)
if not (Config.FakeRodEnabled and Config.FakeColorEnabled) then return end
local color = Color3.fromRGB(Config.FakeColorR or 255, Config.FakeColorG or 255, Config.FakeColorB or 255)
for _, d in ipairs(list) do pcall(tint, d, color) end
end
task.spawn(function()
while task.wait(0.1) do
pcall(function()
if Config.FakeRodEnabled and Config.FakeColorEnabled then
local color = Color3.fromRGB(Config.FakeColorR or 255, Config.FakeColorG or 255, Config.FakeColorB or 255)
tintTree(rodClone, color)
tintTree(auraModel, color)
for _, fake in pairs(lineClones) do tint(fake, color) end
end
end)
end
end)
task.spawn(function()
while task.wait(0.5) do
pcall(function()
if Config.FakeRodEnabled and Config.FakeColorEnabled then
local color = Color3.fromRGB(Config.FakeColorR or 255, Config.FakeColorG or 255, Config.FakeColorB or 255)
tintTree(rodClone, color)
tintTree(auraModel, color)
for _, fake in pairs(lineClones) do tint(fake, color) end
tintOnlyFake(LocalPlayer.Character, color)
tintOnlyFake(workspace:FindFirstChild("Fishes"), color)
else
for d in pairs(tinted) do
pcall(restore, d)
tinted[d] = nil
end
end
end)
end
end)
local equipConn
local function hookEquip(character)
if equipConn then equipConn:Disconnect() end
equipConn = character.ChildAdded:Connect(function(child)
if child.Name ~= "Tool" or not Config.FakeRodEnabled then return end
task.spawn(function()
for _ = 1, 60 do
if child.Parent ~= character then return end
apply()
if rodClone and rodSource == child then return end
task.wait()
end
end)
end)
end
LocalPlayer.CharacterAdded:Connect(hookEquip)
if LocalPlayer.Character then hookEquip(LocalPlayer.Character) end
local function pick(v) return tostring((type(v) == "table" and v[1]) or v or "") end
Tabs.Misc:CreateSection("Giả lập cần / danh hiệu")
local function toggle(flag, key, name)
Tabs.Misc:CreateToggle({ Flag = flag, Name = name, CurrentValue = Config[key],
Callback = function(v) Config[key] = v SaveConfig() apply() end })
end
local function dropdown(flag, key, name, list)
if list[1] and not table.find(list, Config[key]) then Config[key] = list[1] end
return Tabs.Misc:CreateDropdown({ Flag = flag, Name = name, Options = list,
CurrentOption = Config[key] ~= "" and Config[key] or nil,
Callback = function(v) Config[key] = pick(v) SaveConfig() apply() end })
end
local rodDropdown = dropdown("FakeRodSelect", "FakeRodName", "Chọn cần giả", rodList())
Tabs.Misc:CreateButton({ Name = "Làm mới danh sách cần", Callback = function()
local list = rodList()
rodDropdown:Refresh(list, true)
print("[Uzex] skin/rod without model: " .. table.concat(missingModels, ", "))
Library:Notify({ Title = "Fake Rod", Content = #list .. " rods/skins, " .. #missingModels .. " without model (F9)", Duration = 5 })
end })
toggle("FakeRodToggle", "FakeRodEnabled", "Cần giả")
toggle("FakeAuraToggle", "FakeAuraAlways", "Aura cần giả luôn hiện")
toggle("FakeColorToggle", "FakeColorEnabled", "Immortal Rod ss1 Color")
for _, ch in ipairs({ { "R", "Đỏ (R)" }, { "G", "Xanh lá (G)" }, { "B", "Xanh dương (B)" } }) do
local key = "FakeColor" .. ch[1]
Tabs.Misc:CreateSlider({ Flag = key .. "Slider", Name = ch[2], CurrentValue = Config[key],
Range = { 0, 255 }, Increment = 1,
Callback = function(v) Config[key] = math.clamp(math.floor(tonumber(v) or 255), 0, 255) SaveConfig() end })
end
local titleDropdown = dropdown("FakeTitleSelect", "FakeTitleName", "Chọn danh hiệu giả", titleList())
Tabs.Misc:CreateButton({ Name = "Làm mới danh sách danh hiệu", Callback = function()
local list = titleList()
titleDropdown:Refresh(list, true)
Library:Notify({ Title = "Fake Title", Content = #list .. " titles (Info.Player_Title)", Duration = 4 })
end })
Tabs.Misc:CreateToggle({ Flag = "FakeTitleToggle", Name = "Danh hiệu giả", CurrentValue = Config.FakeTitleEnabled,
Callback = function(v)
Config.FakeTitleEnabled = v
SaveConfig()
apply()
if not v then return end
local root = char and char:FindFirstChild("HumanoidRootPart")
local status = "OK: " .. Config.FakeTitleName
if not titles[Config.FakeTitleName] then
status = "No title data: " .. tostring(Config.FakeTitleName)
elseif not (root and root:FindFirstChild("EquippedTitle")) then
status = "EquippedTitle not found"
elseif not fakeObject then
status = "Error, check console (F9)"
end
Library:Notify({ Title = "Fake Title", Content = status, Duration = 5 })
end })
toggle("HideGuildToggle", "HideGuild", "Ẩn guild")
task.spawn(function()
while task.wait(0.5) do
pcall(function()
if Config.FakeRodEnabled or Config.FakeTitleEnabled or Config.HideGuild then apply() end
end)
end
end)
end)()
Window:SelectTab(Tabs.Main)
