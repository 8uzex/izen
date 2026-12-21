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
["Tự động câu cá Boss"] = "Auto Farm Boss", ["Tự động câu cá Secret Boss"] = "Auto Farm Secret Boss", ["Kích hoạt Secret Boss"] = "Secret Boss Activation", ["Chuyển server"] = "Server Hop", ["Tự động kiểm tra trạng thái"] = "Auto Check Status", ["Tự động chuyển server tìm God Spirit"] = "Auto Hop to God Spirit Server", ["Tự động chuyển server tìm Maoshan"] = "Auto Hop to Maoshan Server", ["Tự động chuyển server tìm Taoist"] = "Auto Hop to Taoist Server", ["Chuyển server ngay (God Spirit)"] = "Hop Now (God Spirit)", ["Chuyển server ngay (Maoshan)"] = "Hop Now (Maoshan)", ["Chuyển server ngay (Taoist)"] = "Hop Now (Taoist)", ["Tìm cá"] = "Search Fish", ["Nhiệm vụ"] = "Quests", ["Giả lập"] = "Cosmetics", ["Kiểm tra thời tiết hiện tại"] = "Check Current Weather", ["Cá yêu thích"] = "Favourite Fish", ["Chọn cá"] = "Select Fish", ["Tự động yêu thích cá đã chọn"] = "Auto Favourite Selected Fish", ["Tự động bỏ qua cá"] = "Auto Skip Fish", ["Cá cần bỏ qua"] = "Fishes to Skip", ["Tự động bỏ qua cá đã chọn"] = "Auto Skip Selected Fish", ["Black Tortoise Bloodline - vùng an toàn"] = "Black Tortoise Bloodline - Safe Band",
["Cách thả câu"] = "Cast Method", ["Độ trễ thả câu"] = "Cast Delay", ["Tự trang bị mồi tốt nhất"] = "Auto Equip Best Bait",
["Tự trang bị cần câu"] = "Auto Equip Rod", ["Kỹ năng"] = "Skills", ["Tự động dùng kỹ năng"] = "Auto Use Skills",
["Chọn kỹ năng"] = "Select Skills", ["Boss"] = "Boss", ["Chọn chế độ Boss"] = "Select Boss Mode",
["Tự động Enzo"] = "Auto Enzo", ["Quét data Sacred Beast (F9)"] = "Scan Sacred Beast Data (F9)", ["Thời gian về đích (hổ)"] = "Tiger Finish Time", ["Tự động Long DiaoHai"] = "Auto Long DiaoHai",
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
["Đổi logo"] = "Change logo",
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
local LOGO_FILE = "uzex_logo_v6.png"
local LOGO_B64 = [[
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
]]
local LOGO_FILE_OLD = "uzex_logo_btn_v7.png"
local LOGO_B64_OLD = [[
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
local TOGGLE_STYLE_FILE = "uzex_toggle_style.txt"
local function GetToggleStyle()
local ok, v = pcall(function() return isfile and isfile(TOGGLE_STYLE_FILE) and readfile(TOGGLE_STYLE_FILE) end)
return (ok and v == "logo") and "logo" or "pill"
end
local function LoadLogo(custom, style)
if custom and custom ~= "" then return custom end
style = style or "new"
local ok, asset = pcall(function()
if isfile and delfile then
for _, old in ipairs({ "uzex_logo.png", "uzex_logo_v2.png", "uzex_logo_v3.png", "uzex_logo_v4.png", "uzex_logo_v5.png" }) do
if isfile(old) then pcall(delfile, old) end
end
end
local file, b64 = LOGO_FILE, LOGO_B64
if style == "old" then file, b64 = LOGO_FILE_OLD, LOGO_B64_OLD end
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
function UzexUI:SetToggleStyle(style)
style = (style == "logo") and "logo" or "pill"
pcall(function() if writefile then writefile(TOGGLE_STYLE_FILE, style) end end)
local w = UzexUI._current
if w and w.ApplyToggleStyle then w.ApplyToggleStyle(style) end
return style
end
function UzexUI:GetToggleStyle()
return GetToggleStyle()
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
local function FitScale()
local cam = workspace.CurrentCamera
if not cam then return 1 end
local v = cam.ViewportSize
return math.clamp(math.min(v.X * 0.94 / 600, v.Y * 0.88 / 390), 0.5, 1)
end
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
Position = UDim2.fromOffset(0, 46), Size = UDim2.new(0, 150, 1, -46),
BackgroundTransparency = 1, BorderSizePixel = 0,
ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
Parent = Main,
})
New("UIListLayout", { Padding = UDim.new(0, 6), Parent = Side })
New("UIPadding", {
PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8),
PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = Side,
})
local Content = New("Frame", {
Position = UDim2.fromOffset(150, 46), Size = UDim2.new(1, -150, 1, -46),
BackgroundTransparency = 1, Parent = Main,
})
New("Frame", {
Position = UDim2.fromOffset(150, 46), Size = UDim2.new(0, 1, 1, -46),
BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Main,
})
local NotifyHolder = New("Frame", {
AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
Size = UDim2.fromOffset(250, 300), BackgroundTransparency = 1, Parent = Gui,
})
New("UIListLayout", {
Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
HorizontalAlignment = Enum.HorizontalAlignment.Right,
SortOrder = Enum.SortOrder.LayoutOrder, Parent = NotifyHolder,
})
local Window = { Gui = Gui, Main = Main, Tabs = {}, Active = nil, ToggleList = {} }
UzexUI._current = Window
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
-- Nút logo đóng/mở menu (nằm bên trái màn hình)
local oldAsset = LoadLogo(opts.Logo, "old")
local logoBtn
if oldAsset then
logoBtn = New("ImageButton", {
Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 14, 0.5, -24),
BackgroundTransparency = 1, Image = oldAsset, AutoButtonColor = false,
Visible = false, Parent = Gui,
})
Corner(logoBtn, 12)
else
logoBtn = New("TextButton", {
Text = "U", Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Theme.OnAccent,
Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 14, 0.5, -26),
BackgroundColor3 = Theme.Accent, AutoButtonColor = false,
Visible = false, Parent = Gui,
})
Corner(logoBtn, 26)
end
local glow = Stroke(logoBtn, Color3.new(1, 1, 1), 1.5)
glow.Transparency = 0.8
Tween(glow, { Transparency = 0.15 }, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))
local logoPop = AttachToggle(logoBtn, 1.12, 0.88, 0)
function Window.ApplyToggleStyle(style)
local useLogo = style == "logo"
pill.Visible = not useLogo
logoBtn.Visible = useLogo
Window.Fab = useLogo and logoBtn or pill
Window.FabPop = useLogo and logoPop or pillPop
Window.FabPop()
end
Window.ApplyToggleStyle(GetToggleStyle())
end
function Window:AddTab(name)
local Tab = {}
local btn = New("TextButton", {
Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Element,
Text = "", AutoButtonColor = false, Parent = Side,
})
Corner(btn, 10)
Glass(btn, 0.85)
local txt = Label({
Text = name, TextColor3 = Theme.SubText,
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -16, 1, 0), Parent = btn,
})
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
Label({
Text = string.upper(title), Font = Enum.Font.GothamBold, TextSize = 11,
TextColor3 = Theme.SubText, Position = UDim2.fromOffset(14, 0),
Size = UDim2.new(1, -14, 1, 0), Parent = f,
})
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
return suffix ~= "" and (t .. " " .. suffix) or t
end
local r = Row(36)
Label({
Text = o.Name, Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -216, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
})
local valLbl = Label({
Text = fmt(value), TextColor3 = Theme.SubText, TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Right,
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -144, 0.5, 0),
Size = UDim2.fromOffset(60, 16), Parent = r,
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
Size = UDim2.fromOffset(64, 22), BackgroundColor3 = Theme.ElementHover,
BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
TextColor3 = Theme.Text, Text = "", ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Center, Visible = false, Parent = r,
})
Corner(valBox, 6)
Stroke(valBox, Theme.Accent).Transparency = 0.6
local valBtn = New("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -140, 0.5, 0),
Size = UDim2.fromOffset(64, 22), BackgroundTransparency = 1,
Text = "", AutoButtonColor = false, Parent = r,
})
valBtn.MouseEnter:Connect(function() Tween(valLbl, { TextColor3 = Theme.Text }) end)
valBtn.MouseLeave:Connect(function() Tween(valLbl, { TextColor3 = Theme.SubText }) end)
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
AutoSecretBossMode = "Always Active",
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
HopFeedUrl = "http://78.154.103.15:17017",
CastDelay = 0.3,
AutoReel = false,
AutoMiniGame = false,
AutoWhiteTigerTrial = false,
SacredBeastESP = true,
TigerFinishTime = 85,
MashRate = 30,
BuddhaBarLead = 0,
ERingTolerance = 6,
EClickMethod = "Tự động",
ELog = false,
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
local fast = UzexFilter.BuddhaUntil ~= nil and os.clock() < UzexFilter.BuddhaUntil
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
local function posAt(t)
local v91 = (t - u27) % u26 * u1
if u25 < v91 then
v91 = u25 * 2 - v91
end
return u23 + v91
end
local inZone = false
-- Bấm chính xác: chỉ bấm khi CẢ vị trí thanh đang hiện trên màn hình (GUI)
-- VÀ vị trí tính theo công thức của game tại đúng lúc bấm đều nằm trong
-- phần giữa ô xanh. Không chắc trúng thì bỏ lượt, không bấm hụt.
if not UzexFilter.P2Locked and (now - u14 >= hitDelay or u14 == 0) and now - lastPhase2HitTick >= hitDelay then
local lead = (tonumber(Config.BuddhaBarLead) or 0) / 1000
local zc = u15 + u2 * 0.5
local safe = u2 * (fast and 0.3 or 0.35)
if math.abs(barCenter - zc) <= safe then
local hitT, bestD = nil, math.huge
for i = 0, 40 do
local t = now + i * 0.001
local d = math.abs(posAt(t + lead) - zc)
if d < bestD then bestD, hitT = d, t end
end
if hitT and bestD <= safe then
while os.clock() < hitT do end
local tc = os.clock()
if math.abs(posAt(tc + lead) - zc) <= safe and math.abs(posAt(tc - 0.033) - zc) <= u2 * 0.5 then
lastPhase2HitTick = tc
UzexFilter.P2Locked = true
UzexFilter.P2LockTick = tc
fn(false)
end
end
end
end
if UzexFilter.P2Locked and now - UzexFilter.P2LockTick > 0.12 then
local p = posAt(now)
if p < u15 or p > u15 + u2 then UzexFilter.P2Locked = false end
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
local pad = hbW * 0.2
if fast then
local h1 = phase2BarHistory[1]
local vel = (h1 and now - h1.t > 0.004) and (barCenter - h1.x) / (now - h1.t) or 0
local lead = (tonumber(Config.BuddhaBarLead) or 0) / 1000
evalX = barCenter + vel * lead
local nextX = evalX + vel * 0.008
local zc = hbLeft + hbW * 0.5
if (evalX - zc) * (nextX - zc) < 0 then evalX = zc end
pad = -hbW * 0.3
if barCenter < hbLeft + hbW * 0.25 or barCenter > hbLeft + hbW * 0.75 then return end
else
local targetTime = now - 0.041
for i = #phase2BarHistory, 1, -1 do
if phase2BarHistory[i].t <= targetTime then
evalX = phase2BarHistory[i].x
break
end
end
end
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
local GuiSvc = game:GetService("GuiService")
local EC = { notes = {}, addTick = setmetatable({}, { __mode = "k" }), conns = {}, lastClick = 0, avgLife = nil,
stats = { PERFECT = 0, MISS = 0, OTHER = 0 }, lastInfo = "" }
UzexFilter.EClick = EC
local RESULT_WORDS = { PERFECT = true, MISS = true, GOOD = true, GREAT = true, BAD = true, LATE = true, EARLY = true, OK = true }
local function ecLog(...)
if Config.ELog then print("[Uzex][Buddha]", ...) end
end
local function CleanText(g)
return string.upper((string.gsub(g.Text or "", "%s", "")))
end
local function IsSkillArea(obj)
local p = obj
for _ = 1, 8 do
if not p then break end
if SkillBtnFrame and p == SkillBtnFrame then return true end
local n = string.lower(p.Name)
if string.find(n, "skill", 1, true) or string.find(n, "hotbar", 1, true) or string.find(n, "inventory", 1, true) then
return true
end
p = p.Parent
end
return false
end
local function IsShown(g)
local p = g
while p and p:IsA("GuiObject") do
if not p.Visible then return false end
p = p.Parent
end
if p and p:IsA("ScreenGui") and not p.Enabled then return false end
return true
end
local function IsRound(g)
local s = g.AbsoluteSize
return s.X > 2 and s.Y > 2 and math.abs(s.X - s.Y) / math.max(s.X, s.Y) <= 0.35
end
local function IsFaded(g)
local ok, faded = pcall(function()
local bgGone = g.BackgroundTransparency >= 0.98
local imgGone = true
if g:IsA("ImageLabel") or g:IsA("ImageButton") then imgGone = g.ImageTransparency >= 0.98 end
local stroke = g:FindFirstChildWhichIsA("UIStroke")
local strokeGone = not stroke or stroke.Transparency >= 0.98 or not stroke.Enabled
return bgGone and imgGone and strokeGone
end)
return ok and faded
end
local function AddNote(label)
if not Config.AutoMiniGame then return end
if not label.Parent or EC.notes[label] then return end
local txt = CleanText(label)
local isNum = txt ~= "E" and string.match(txt, "^%d%d?$") ~= nil
if txt ~= "E" and not isNum then return end
if IsSkillArea(label) then return end
local lw = math.max(label.AbsoluteSize.X, label.AbsoluteSize.Y, 1)
if lw > 200 then return end
local nodes, set = {}, {}
local function add(g)
if g and g:IsA("GuiObject") and not set[g] then
set[g] = true
table.insert(nodes, g)
end
end
add(label)
local top, p = label, label.Parent
for _ = 1, 4 do
if not p or not p:IsA("GuiObject") then break end
local s = p.AbsoluteSize
if s.X > 400 or s.Y > 400 then break end
add(p)
top = p
p = p.Parent
end
local desc = top:GetDescendants()
if #desc <= 60 then
for _, d in ipairs(desc) do add(d) end
end
local now = os.clock()
local chain = label
while chain do
local par = chain.Parent
if par then
for _, sib in ipairs(par:GetChildren()) do
local at = EC.addTick[sib]
if at and math.abs(now - at) < 0.25 then add(sib) end
end
end
if chain == top then break end
chain = par
end
if isNum then
local hasCircle = false
for _, g in ipairs(nodes) do
if g ~= label and IsRound(g) and g.AbsoluteSize.X >= lw then hasCircle = true break end
end
if not hasCircle then return end
end
local last = {}
for _, g in ipairs(nodes) do last[g] = g.AbsoluteSize.X end
EC.notes[label] = { label = label, top = top, nodes = nodes, last = last, shrunk = {}, born = now, lastT = now,
labelW = lw, ring = nil, speed = 0, stop = 0, everShrink = false, done = false, isNum = isNum }
ecLog(string.format("phát hiện %s | chữ \"%s\" %dpx | %d phần tử theo dõi", top:GetFullName(), txt, lw, #nodes))
end
local function FireOneSignal(btn)
if not (getconnections and btn) then return false end
for _, sName in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up" }) do
local okSig, sig = pcall(function() return btn[sName] end)
if okSig and sig then
local okC, conns = pcall(getconnections, sig)
if okC and conns and #conns > 0 then
local fired = false
for _, c in pairs(conns) do
if c.Function then
task.spawn(c.Function)
fired = true
elseif c.Fire then
pcall(function() c:Fire() end)
fired = true
end
end
if fired then return true, sName end
end
end
end
return false
end
local function ClickNote(n, why, ratio)
if n.done then return end
n.done = true
local now = os.clock()
EC.lastClick = now
local life = now - n.born
if n.everShrink then
UzexFilter.BuddhaUntil = now + 45
EC.avgLife = EC.avgLife and (EC.avgLife * 0.7 + life * 0.3) or life
end
local label, top = n.label, n.top
local method = tostring(Config.EClickMethod or "Tự động")
local ok, how = false, method
if method == "Phím E" and not n.isNum then
ok = pcall(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
task.delay(0.02, function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
end)
else
if method == "Tự động" then
local btn = nil
local q = label
while q and q:IsA("GuiObject") do
if q:IsA("GuiButton") then btn = q break end
if q == top then break end
q = q.Parent
end
btn = btn or top:FindFirstChildWhichIsA("GuiButton", true)
local fired, sName = FireOneSignal(btn)
if fired then ok, how = true, "tín hiệu " .. tostring(sName) end
end
if not ok then
ok = pcall(function()
local pos = label.AbsolutePosition + label.AbsoluteSize / 2
local sg = label:FindFirstAncestorWhichIsA("ScreenGui")
if not (sg and sg.IgnoreGuiInset) then
pos = pos + GuiSvc:GetGuiInset()
end
VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
task.delay(0.02, function() VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0) end)
end)
how = "chạm màn hình"
end
end
EC.lastInfo = string.format("%s, %.0fms, vòng/lõi=%s", why, life * 1000, ratio and string.format("%.2f", ratio) or "?")
ecLog(string.format("bấm [%s] lý do=%s sau %.0fms vòng/lõi=%s ok=%s", how, why, life * 1000,
ratio and string.format("%.2f", ratio) or "?", tostring(ok)))
end
local function StepNote(key, n, now)
local label = n.label
if n.done or not label.Parent or now - n.born > 4 then
EC.notes[key] = nil
return
end
if not IsShown(label) then return end
local dt = now - n.lastT
if dt <= 0 then return end
n.lastT = now
local shrinking, maxW, spd = nil, -1, 0
for _, g in ipairs(n.nodes) do
if g.Parent then
local w = g.AbsoluteSize.X
local prev = n.last[g] or w
if w < prev - 0.3 then
n.shrunk[g] = true
if w > maxW then
maxW = w
shrinking = g
spd = (prev - w) / dt
end
end
n.last[g] = w
end
end
if shrinking then
n.ring = shrinking
n.speed = spd
n.stop = 0
n.everShrink = true
elseif n.ring then
n.stop = n.stop + 1
end
if not n.everShrink then
local buddha = UzexFilter.BuddhaUntil and now < UzexFilter.BuddhaUntil
if buddha and EC.avgLife and now - n.born >= EC.avgLife then
ClickNote(n, "đoán theo nhịp đã học")
elseif now - n.born > 2 then
EC.notes[key] = nil
end
return
end
local ring = n.ring
if not ring.Parent or not IsShown(ring) or IsFaded(ring) then
ClickNote(n, "vòng biến mất")
return
end
local ringW = ring.AbsoluteSize.X
local core = nil
for _, g in ipairs(n.nodes) do
if g ~= ring and g.Parent and not n.shrunk[g] and g.Visible and IsRound(g) then
local w = g.AbsoluteSize.X
if w >= n.labelW * 0.8 and w < ringW + 0.5 and (not core or w > core) then core = w end
end
end
if core then
local target = core * (1 + (tonumber(Config.ERingTolerance) or 6) / 100)
local ratio = ringW / core
if ringW <= target then
ClickNote(n, "vòng chạm lõi", ratio)
return
end
local nextW = ringW - n.speed * dt
if nextW < target and (ringW - target) <= (target - nextW) then
ClickNote(n, "đoán khung hình tới", ratio)
return
end
end
if n.stop >= 2 then
ClickNote(n, "vòng ngừng thu", core and ringW / core or nil)
end
end
local function StepNotes()
if next(EC.notes) == nil then return end
local now = os.clock()
for key, n in pairs(EC.notes) do
pcall(StepNote, key, n, now)
end
end
local function CheckResult(lbl)
local t = CleanText(lbl)
if not RESULT_WORDS[t] then return end
if os.clock() - EC.lastClick > 0.8 then
if t == "MISS" then
EC.stats.MISS = EC.stats.MISS + 1
ecLog("MISS (không bấm kịp / không thấy nút)")
end
return
end
if t == "PERFECT" then
EC.stats.PERFECT = EC.stats.PERFECT + 1
elseif t == "MISS" then
EC.stats.MISS = EC.stats.MISS + 1
else
EC.stats.OTHER = EC.stats.OTHER + 1
end
ecLog(string.format("kết quả %s (%s) | tổng Perfect=%d Miss=%d khác=%d", t, EC.lastInfo, EC.stats.PERFECT, EC.stats.MISS, EC.stats.OTHER))
end
local function OnAdded(d)
if not Config.AutoMiniGame then return end
if d:IsA("GuiObject") then EC.addTick[d] = os.clock() end
if d:IsA("TextLabel") or d:IsA("TextButton") then
task.defer(function()
pcall(AddNote, d)
pcall(CheckResult, d)
end)
end
end
function EC.Bind()
for _, c in ipairs(EC.conns) do pcall(function() c:Disconnect() end) end
table.clear(EC.conns)
local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
if not pg then return end
table.insert(EC.conns, pg.DescendantAdded:Connect(OnAdded))
table.insert(EC.conns, RunService.RenderStepped:Connect(function()
if Config.AutoMiniGame then StepNotes() end
end))
end
function EC.Scan()
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local found = 0
if not pg then return 0 end
for _, d in ipairs(pg:GetDescendants()) do
local ct = (d:IsA("TextLabel") or d:IsA("TextButton")) and CleanText(d) or ""
local par = d.Parent
if ct == "E" or (string.match(ct, "^%d%d?$") and par and par:IsA("GuiObject") and IsRound(par) and IsShown(d)) then
found = found + 1
print(string.format("[Uzex][Buddha] %s | %s | hiện=%s | cỡ=%dx%d | vùng kỹ năng=%s",
d:GetFullName(), d.ClassName, tostring(IsShown(d)), d.AbsoluteSize.X, d.AbsoluteSize.Y, tostring(IsSkillArea(d))))
end
end
print(string.format("[Uzex][Buddha] thống kê: Perfect=%d Miss=%d khác=%d", EC.stats.PERFECT, EC.stats.MISS, EC.stats.OTHER))
return found
end
task.spawn(EC.Bind)
end
do
local BB = { vajra = nil }
UzexFilter.BuddhaBar = BB
local function Shown(g)
local p = g
while p and p:IsA("GuiObject") do
if not p.Visible then return false end
p = p.Parent
end
if p and p:IsA("ScreenGui") and not p.Enabled then return false end
return true
end
local function HookVajra(d)
if not d:IsA("TextLabel") then return end
local function check()
if string.find(string.lower(d.Text or ""), "wrathful vajra", 1, true) then BB.vajra = d end
end
check()
d:GetPropertyChangedSignal("Text"):Connect(check)
end
task.spawn(function()
local pg = LocalPlayer:WaitForChild("PlayerGui", 30)
if not pg then return end
for _, d in ipairs(pg:GetDescendants()) do pcall(HookVajra, d) end
pg.DescendantAdded:Connect(function(d) pcall(HookVajra, d) end)
end)
task.spawn(function()
while true do
task.wait(0.25)
pcall(function()
local l = BB.vajra
if l and l.Parent and Shown(l) and string.find(string.lower(l.Text or ""), "wrathful vajra", 1, true) then
UzexFilter.BuddhaUntil = math.max(UzexFilter.BuddhaUntil or 0, os.clock() + 3)
end
end)
end
end)
end
do
local MS = { label = nil, last = 0, count = 0, active = false }
UzexFilter.BuddhaMash = MS
local GuiSvc = game:GetService("GuiService")
local function mLog(...)
if Config.ELog then print("[Uzex][BuddhaMash]", ...) end
end
local function Shown(g)
local p = g
while p and p:IsA("GuiObject") do
if not p.Visible then return false end
p = p.Parent
end
if p and p:IsA("ScreenGui") and not p.Enabled then return false end
return true
end
local function IsPressText(t)
local u = string.upper(string.gsub(t or "", "^%s+", ""))
return string.match(u, "^PRESS!?%s*%d+%.?%d*%s*S%s*$") ~= nil
end
local function Hook(d)
if not d:IsA("TextLabel") then return end
if IsPressText(d.Text) then MS.label = d end
d:GetPropertyChangedSignal("Text"):Connect(function()
if IsPressText(d.Text) then MS.label = d end
end)
end
task.spawn(function()
local pg = LocalPlayer:WaitForChild("PlayerGui", 30)
if not pg then return end
for _, d in ipairs(pg:GetDescendants()) do pcall(Hook, d) end
pg.DescendantAdded:Connect(function(d) pcall(Hook, d) end)
end)
local function MashOnce(target)
local ok = false
if MobileFishingBtn and getconnections then
pcall(function()
for _, conn in pairs(getconnections(MobileFishingBtn.MouseButton1Down)) do
if conn.Function then
task.spawn(conn.Function)
ok = true
end
end
end)
end
if not ok and target then
pcall(function()
local pos = target.AbsolutePosition + target.AbsoluteSize / 2
local sg = target:FindFirstAncestorWhichIsA("ScreenGui")
if not (sg and sg.IgnoreGuiInset) then pos = pos + GuiSvc:GetGuiInset() end
VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
ok = true
end)
end
return ok
end
local function Step()
local l = MS.label
local on = Config.AutoMiniGame and l and l.Parent and IsPressText(l.Text) and Shown(l)
if not on then
if MS.active then
mLog("xong lượt bấm nhanh, đã bấm", MS.count, "lần")
MS.active = false
end
return
end
if not MS.active then
MS.active = true
MS.count = 0
mLog("bắt đầu bấm siêu nhanh:", l:GetFullName())
end
local now = os.clock()
local rate = math.clamp(tonumber(Config.MashRate) or 30, 5, 60)
if now - MS.last < 1 / rate then return end
MS.last = now
local target = l.Parent and l.Parent:IsA("GuiObject") and l.Parent or l
if MashOnce(target) then MS.count = MS.count + 1 end
end
RunService.Heartbeat:Connect(function() pcall(Step) end)
RunService.RenderStepped:Connect(function() pcall(Step) end)
end
do
local SB = { beasts = {
{ name = "Vermilion Birdblood", words = { "vermilion", "birdblood" } },
{ name = "Black Tortoise Bloodline", words = { "black tortoise", "tortoise" } },
}, esp = {}, worldHits = {}, lastScan = 0 }
UzexFilter.SacredBeast = SB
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
local function Has(text, words)
local l = string.lower(tostring(text or ""))
for _, w in ipairs(words) do
if string.find(l, w, 1, true) then return true end
end
return false
end
local function Fmt(sec)
sec = math.max(0, math.floor(sec))
local h, m, s = math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60
if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
return string.format("%02d:%02d", m, s)
end
local function NearestIsland(pos)
local best, bd = nil, math.huge
for n, p in pairs(ISLANDS) do
local d = (Vector3.new(p.X, 0, p.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bd then best, bd = n, d end
end
local sp = workspace:FindFirstChild("Spawnpoint")
if sp then
for _, c in ipairs(sp:GetChildren()) do
local part = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart", true)
if part then
local d = (Vector3.new(part.Position.X, 0, part.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bd then best, bd = c.Name, d end
end
end
end
return best, bd
end
local function WeatherText()
local parts = {}
local attr = workspace:GetAttribute("Weather")
if attr ~= nil then table.insert(parts, tostring(attr)) end
pcall(function()
local i1 = MainGui and MainGui:FindFirstChild("Info")
local i2 = i1 and i1:FindFirstChild("Info")
local w = i2 and i2:FindFirstChild("Weather")
local v = w and w:FindFirstChild("Value")
if v then table.insert(parts, tostring((v:IsA("TextLabel") or v:IsA("TextButton")) and v.Text or v.Value)) end
end)
return table.concat(parts, " | ")
end
local function TimeFromValue(v)
if type(v) == "number" then
if v > 1e9 then
local d = v - os.time()
if d > 0 then return d, "còn" end
return -d, "đã"
elseif v > 0 and v < 864000 then
return v, "còn"
end
elseif type(v) == "string" then
local h, m, s = string.match(v, "(%d+):(%d+):(%d+)")
if h then return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s), "còn" end
m, s = string.match(v, "(%d+):(%d+)")
if m then return tonumber(m) * 60 + tonumber(s), "còn" end
end
return nil
end
local function ScanData(b)
local found = {}
local function consider(path, name, value)
if Has(name, b.words) or Has(path, b.words) then
local t, kind = TimeFromValue(value)
if t then table.insert(found, { path = path, t = t, kind = kind }) end
end
end
local roots = { ReplicatedStorage, workspace }
for _, root in ipairs(roots) do
for k, v in pairs(root:GetAttributes()) do consider(root.Name .. "@" .. k, k, v) end
end
local data = ReplicatedStorage:FindFirstChild("Data")
for _, root in ipairs({ data, ReplicatedStorage }) do
if root then
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("ValueBase") then
if not (PlayerData and d:IsDescendantOf(PlayerData)) then
consider(d:GetFullName(), d.Name, d.Value)
end
end
if #found > 0 then break end
end
end
if #found > 0 then break end
end
local pg = LocalPlayer:FindFirstChild("PlayerGui")
if #found == 0 and pg then
for _, d in ipairs(pg:GetDescendants()) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and Has(d.Text, b.words) then
local t, kind = TimeFromValue(d.Text)
if t then table.insert(found, { path = d:GetFullName(), t = t, kind = kind, text = d.Text }) break end
end
end
end
return found[1]
end
local function WorldMatch(d)
if not (d:IsA("Model") or d:IsA("BasePart")) then return end
if LocalPlayer.Character and d:IsDescendantOf(LocalPlayer.Character) then return end
for _, b in ipairs(SB.beasts) do
if Has(d.Name, b.words) then
local m = d
if d:IsA("BasePart") and d.Parent and d.Parent:IsA("Model") and d.Parent ~= workspace then m = d.Parent end
b.worldObj = m
end
end
end
task.spawn(function()
local list = workspace:GetDescendants()
for i, d in ipairs(list) do
pcall(WorldMatch, d)
if i % 3000 == 0 then task.wait() end
end
workspace.DescendantAdded:Connect(function(d) pcall(WorldMatch, d) end)
end)
local function FindInWorld(b)
local o = b.worldObj
if o and o.Parent and o:IsDescendantOf(workspace) then return o end
b.worldObj = nil
return nil
end
local function PosOf(obj)
if obj:IsA("BasePart") then return obj.Position end
local ok, cf = pcall(function() return obj:GetPivot() end)
return ok and cf.Position or nil
end
local function ClearESP(b)
if b.bill then pcall(function() b.bill:Destroy() end) b.bill = nil end
if b.hl then pcall(function() b.hl:Destroy() end) b.hl = nil end
end
local function UpdateESP(b, obj, island)
if not Config.SacredBeastESP or not obj then ClearESP(b) return end
local adornee = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
if not adornee then ClearESP(b) return end
if not b.bill or b.bill.Adornee ~= adornee then
ClearESP(b)
local bill = Instance.new("BillboardGui")
bill.Name = "UzexSacredESP"
bill.AlwaysOnTop = true
bill.Size = UDim2.fromOffset(240, 46)
bill.StudsOffset = Vector3.new(0, 8, 0)
bill.MaxDistance = 1e6
bill.Adornee = adornee
local t = Instance.new("TextLabel")
t.BackgroundTransparency = 1
t.Size = UDim2.fromScale(1, 1)
t.Font = Enum.Font.GothamBold
t.TextSize = 14
t.TextStrokeTransparency = 0.3
t.TextColor3 = (b.words[1] == "vermilion") and Color3.fromRGB(255, 120, 70) or Color3.fromRGB(90, 220, 140)
t.Parent = bill
pcall(function() bill.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not bill.Parent then bill.Parent = LocalPlayer:FindFirstChild("PlayerGui") end
b.bill, b.billText = bill, t
local hl = Instance.new("Highlight")
hl.Name = "UzexSacredHL"
hl.FillTransparency = 0.7
hl.FillColor = t.TextColor3
hl.OutlineColor = t.TextColor3
hl.Adornee = obj
pcall(function() hl.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
b.hl = hl
end
b.billText.Text = b.name .. "\n" .. (island or "?")
end
function SB.Status(b)
local s = b.name .. ": "
if b.present then
s = s .. "ĐANG CÓ"
if b.island then s = s .. " · " .. b.island end
else
s = s .. "chưa có"
end
if b.timeInfo then
s = s .. " · " .. (b.timeInfo.kind == "đã" and "đã " or (b.present and "còn " or "xuất hiện sau ")) .. Fmt(b.timeInfo.t)
elseif not b.present then
s = s .. " · chưa đọc được giờ"
end
return s
end
function SB.Dump()
print("[Uzex][SacredBeast] thời tiết:", WeatherText())
for _, b in ipairs(SB.beasts) do
local n = 0
for _, root in ipairs({ ReplicatedStorage, workspace }) do
for k, v in pairs(root:GetAttributes()) do
if Has(k, b.words) then print("[Uzex][SacredBeast]", root.Name .. "@" .. k, "=", tostring(v)) n = n + 1 end
end
for _, d in ipairs(root:GetDescendants()) do
if Has(d.Name, b.words) and not (PlayerData and d:IsDescendantOf(PlayerData)) then
local val = d:IsA("ValueBase") and (" = " .. tostring(d.Value)) or ""
print("[Uzex][SacredBeast]", d.ClassName, d:GetFullName() .. val)
n = n + 1
if n > 40 then break end
end
end
end
local pg = LocalPlayer:FindFirstChild("PlayerGui")
for _, d in ipairs(pg and pg:GetDescendants() or {}) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and Has(d.Text, b.words) then
print("[Uzex][SacredBeast] chữ:", d:GetFullName(), "=", d.Text)
end
end
end
end
task.spawn(function()
local tick = 0
while true do
task.wait(1)
tick = tick + 1
pcall(function()
local weather = WeatherText()
for _, b in ipairs(SB.beasts) do
local wasPresent = b.present
local obj = FindInWorld(b)
b.present = Has(weather, b.words) or obj ~= nil
if obj then
local p = PosOf(obj)
if p then b.island = NearestIsland(p) end
elseif not b.present then
b.island = nil
end
if tick % 10 == 1 then
b.timeInfo = ScanData(b)
elseif b.timeInfo then
b.timeInfo.t = b.timeInfo.kind == "đã" and b.timeInfo.t + 1 or math.max(0, b.timeInfo.t - 1)
end
if b.present and not wasPresent then
pcall(function() Library:Notify({ Title = "Sacred Beast", Content = b.name .. " đã xuất hiện" .. (b.island and (" ở " .. b.island) or "") .. "!", Duration = 5 }) end)
end
UpdateESP(b, obj, b.island)
if b.label then b.label:Set(SB.Status(b)) end
end
end)
end
end)
end
do
local WT = { cooldownUntil = 0, pendingUntil = 0, invoking = false, fails = 0, lastMissing = 0, lastTry = 0 }
UzexFilter.WhiteTiger = WT
local function wLog(...)
if Config.ELog then print("[Uzex][WhiteTiger]", ...) end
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
pcall(function() ToggleHotbar:InvokeServer("1") end)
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
return Events:WaitForChild("JoinTrial", 10):InvokeServer("White Tiger Trial")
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
task.wait(0.5)
pcall(Step)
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
local function check(inst)
if found then return end
local n = string.lower(inst.Name)
if inst:IsA("Animation") and inst.AnimationId ~= "" and string.find(n, "sprint", 1, true) then
found, from = inst.AnimationId, inst:GetFullName()
return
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
if found and not string.find(found, "rbxassetid://", 1, true) and not string.find(found, "http", 1, true) then
found = "rbxassetid://" .. string.match(found, "%d+")
end
if Config.ELog then print("[Uzex][Tiger] animation sprint:", found or "không tìm thấy", from or "") end
return found
end
local function StartSprintAnim(char, hum)
if Sprint.track then return end
local animator = hum:FindFirstChildOfClass("Animator")
if not animator then return end
Sprint.id = Sprint.id or FindSprintAnimId(char)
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
ToggleHotbar:InvokeServer("1")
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
ToggleHotbar:InvokeServer("1")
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
function FindBossTarget(wantSecret)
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
ToggleHotbar:InvokeServer("1")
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
ev:InvokeServer(targetMode)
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
ToggleHotbar:InvokeServer("1")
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
ToggleHotbar:InvokeServer("1")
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
local SecretFarmWeather = {
foggy = true,
["blazing sun"] = true,
snowy = true,
windy = true,
rainy = true,
thunderstorm = true,
}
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
local function SecretFarmLoadNames()
local set = {}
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
if ok and type(data) == "table" and data.SecretBoss == true then
set[string.lower(tostring(data.FishName or entry.Name))] = true
end
end
end
end
end)
SecretFarmNames = set
end
task.spawn(function()
while true do
SecretFarmLoadNames()
task.wait(30)
end
end)
local function SecretFarmGetWeather()
local weather = "Clear"
pcall(function()
local gui = MainGui and MainGui.Parent and MainGui
or LocalPlayer.PlayerGui:FindFirstChild("MainGui")
local i1 = gui and gui:FindFirstChild("Info")
local i2 = i1 and i1:FindFirstChild("Info")
local w = i2 and i2:FindFirstChild("Weather")
local v = w and w:FindFirstChild("Value")
if v then
local raw = v:IsA("TextLabel") and v.Text or v.Value
weather = tostring(raw):gsub("Weather:%s*", "")
end
end)
return weather
end
SecretFarmAllowed = function()
if not Config.AutoFarmSecretBoss then
return false
end
if Config.AutoBoss or Config.AutoSecretBoss then
return false
end
if Config.AutoSecretBossMode ~= "Only When Weather" then
return true
end
local name = string.lower(SecretFarmGetWeather())
name = name:gsub("^weather:%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
return SecretFarmWeather[name] == true
end
UzexFilter.SecretFarmAllowed = SecretFarmAllowed
local function SecretFarmCurrentTarget()
local current = SecretFarm.CurrentTarget
local info = { Name = nil, SecretBoss = false }
if type(current) == "table" then
info.Name = current.FishName or current.Name or current.fishName
info.SecretBoss = current.SecretBoss == true
elseif typeof(current) == "Instance" then
info.Name = current:GetAttribute("FishName") or current.Name
info.SecretBoss = current:GetAttribute("SecretBoss") == true
elseif type(current) == "string" then
info.Name = current
end
local fishId = LocalPlayer:GetAttribute("FishID")
local fishes = workspace:FindFirstChild("Fishes")
local entry = fishId and fishes and fishes:FindFirstChild(tostring(fishId))
if entry then
info.Name = info.Name or entry:GetAttribute("FishName") or entry.Name
info.SecretBoss = info.SecretBoss or entry:GetAttribute("SecretBoss") == true
end
local fishing = MainGui and MainGui:FindFirstChild("Fishing")
local bar = fishing and fishing:FindFirstChild("ProgressionBar")
local label = bar and bar:FindFirstChild("FishName")
if (not info.Name or info.Name == "" or info.Name == "???") and label and label.Text ~= "" then
info.Name = label.Text
end
return info
end
local function SecretFarmIsSecret(info)
info = info or SecretFarmCurrentTarget()
local lower = string.lower(tostring(info.Name or ""))
return info.SecretBoss == true or SecretFarmNames[lower] == true or SecretFarmHasKeyword(lower)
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
if not SecretFarmAllowed() or not SecretFarmIsSecret(info) then return end
local key = "Secret Boss" .. tostring(info.Name)
if SecretFarm.LastNotify ~= key then
SecretFarm.LastNotify = key
pcall(function()
Library:Notify({
Title = "Secret Boss",
Content = "Đang farm Secret Boss: " .. tostring(info.Name or "Unknown"),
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
print("[Uzex] Secret Boss farm loop started")
while true do
if Config.AutoFarmSecretBoss and os.clock() - (SecretFarm.LastDbg or 0) > 10 then
SecretFarm.LastDbg = os.clock()
pcall(function()
local c = LocalPlayer.Character
local fg = MainGui and MainGui:FindFirstChild("Fishing")
print(string.format(
"[Uzex] SecretFarm allowed=%s mode=%s weather=%s rod=%s fishing=%s retractable=%s hooked=%s minigame=%s lastCast=%.1fs ago",
tostring(SecretFarmAllowed()), tostring(Config.AutoSecretBossMode), tostring(SecretFarmGetWeather()),
tostring(UzexFilter.HoldingRod()), tostring(c and c:GetAttribute("Fishing")),
tostring(c and c:GetAttribute("Retractable")), tostring(SecretFarm.HasHooked),
tostring(fg and fg.Visible), os.clock() - SecretFarm.LastCast))
end)
end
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
if UzexFilter.HoldingRod() then
SecretFarm.NoRodSince = nil
task.wait(0.1)
SecretFarmCast()
else
SecretFarm.NoRodSince = SecretFarm.NoRodSince or os.clock()
if os.clock() - SecretFarm.NoRodSince > 3 and os.clock() - (SecretFarm.NoRodNotify or 0) > 20 then
SecretFarm.NoRodNotify = os.clock()
Library:Notify({ Title = "Secret Boss", Content = "Hold the fishing rod to start casting", Duration = 3 })
end
end
end
end)
end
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
print("[Uzex] SecretFarm hooked fish: " .. tostring(info.Name or "unknown"))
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
if Config.AutoFavoriteFish then
pcall(FavoriteSelectedFish)
end
task.wait(1)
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
local now = os.clock()
RefreshGuiCache()
local isMinigame = FishingGui and FishingGui.Visible or false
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
local filterOn = Config.FilterBossFish
and not (Config.AutoBoss or Config.AutoSecretBoss or UzexFilter.SecretFarmAllowed())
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
if not Config.FilterBossFish or UzexFilter.HoldingRod() then
UzexFilter.NeedRod = false
elseif now - (UzexFilter.LastEquip or 0) > 0.3 then
UzexFilter.LastEquip = now
task.spawn(UzexFilter.EquipRod, false, "NeedRod (Tự động câu cá Boss)")
end
end
local secretFarmOn = UzexFilter.SecretFarmAllowed()
local activeReel = (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss) and not UzexFilter.Skip and not UzexFilter.SkippingFish and not secretFarmOn
local activeCast = (Config.AutoCast or Config.FilterBossFish) and not secretFarmOn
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
if (now - lastMinigameEndTick >= minCastInterval) and (now - lastCastTry >= minCastInterval) then
local char = cachedChar
if char then
if char:GetAttribute("Type") ~= "Fishing Rod" then
elseif not char:GetAttribute("Fishing") then
local hrp = cachedHrp or char:FindFirstChild("HumanoidRootPart")
if hrp then
lastCastTry = now
pcall(function()
FishingEvent:FireServer(hrp.CFrame)
end)
end
end
end
end
end
end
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
local function autoIsOn()
return Config.AutoBoss or Config.AutoSecretBoss or Config.AutoFarmSecretBoss
or Config.FilterBossFish or Config.AutoSkipFish or Config.AutoMiniGame or Config.AutoReel
or Config.AutoCast or Config.AutoSkill or Config.AutoEquipRod
end
local hookedGui = nil
local function hookGui()
local g = FishingGui
if g and g ~= hookedGui then
hookedGui = g
g:GetPropertyChangedSignal("Visible"):Connect(function()
if g.Visible then return end
for _, d in ipairs({0.35, 1.2}) do
task.delay(d, function()
if not g.Visible and autoIsOn() and isStuck() then
lastFix = os.clock()
restoreControls()
end
end)
end
end)
end
end
local function inMinigame()
if not (FishingGui and FishingGui.Visible) then return false end
if not Config.AutoFarmSecretBoss then return true end
local char = LocalPlayer.Character
return (char and char:GetAttribute("Fishing") and true)
or LocalPlayer:GetAttribute("FishID") ~= nil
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
if not autoIsOn() or inMinigame() or busy then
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
gap = math.min(gap * 1.5, 20)
print("[Uzex] movement controls were hidden - restoring")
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
if Config.ESPEnabled then
updateESP()
end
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
ev:InvokeServer(unpack(args))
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
if Config.AutoSell then
local now = os.clock()
if Config.AutoSellMethod == "When full" then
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
end
end)
end
task.spawn(function()
while task.wait(0.8) do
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
return workspace:WaitForChild("NPC", 9e9):WaitForChild("Function", 9e9):WaitForChild("Ticket Quest Giver", 9e9)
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
local acceptIndex = (Config.TicketQuestMode == "Easy") and 1 or 2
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
function StepSmartTicketQuest()
local now = os.clock()
if now < questCooldownUntil then
return
end
local giver = GetTicketQuestGiverPart()
if not giver then return end
local state = GetTicketQuestState()
if state == "completed" then
if now - lastTurnInAttempt >= 1.5 then
TurnInTicketQuest(giver)
AfterTicketClaim()
task.wait(0.5)
AcceptTicketQuest(giver)
end
elseif state == "in_progress" then
return
else
if now >= questCooldownUntil and (now - lastAcceptAttempt >= 2) then
TurnInTicketQuest(giver)
task.wait(0.4)
AcceptTicketQuest(giver)
end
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
local ev = EquipBaitEvent or (Events and Events:FindFirstChild("EquipBait")) or (Events and Events:WaitForChild("EquipBait", 9e9))
if ev then
pcall(function()
if ev:IsA("RemoteFunction") then
ev:InvokeServer(bestBait)
elseif ev:IsA("RemoteEvent") then
ev:FireServer(bestBait)
else
ev:InvokeServer(bestBait)
end
end)
task.delay(0.3, function()
local checkEq = GetEquippedBaitName()
local checkQ = GetSlot2Quantity()
if checkQ <= 0 and checkEq ~= bestBait then
pcall(function()
if ev:IsA("RemoteFunction") then
ev:InvokeServer(bestBait)
elseif ev:IsA("RemoteEvent") then
ev:FireServer(bestBait)
else
ev:InvokeServer(bestBait)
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
pcall(function() claimRemote:InvokeServer() end)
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
if Config.AutoTicketQuest then
StepSmartTicketQuest()
end
if type(_G.StepDailyQuest) == "function" then
_G.StepDailyQuest()
end
if Config.AutoEquipBestBait then
StepAutoEquipBestBait()
end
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
do
local bootAt = os.clock()
local hopping = false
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
}
local cache, cacheAt = {}, {}
local function FindAtPath(path)
local node = workspace
for _, name in ipairs(path) do
node = node and node:FindFirstChild(name)
if not node then return nil end
end
return node
end
local function FindTracker(kind)
local now = os.clock()
if cacheAt[kind] and now - cacheAt[kind] < 10 then
local hit = cache[kind]
if hit == false then return nil end
if hit and hit.Parent then return hit end
end
local found
for _, path in ipairs(trackerPaths[kind]) do
found = FindAtPath(path)
if found then break end
end
if not found then
local roots = {}
local npc = workspace:FindFirstChild("NPC")
if npc then table.insert(roots, npc) end
local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("World")
if map then table.insert(roots, map) end
if #roots == 0 then table.insert(roots, workspace) end
for _, root in ipairs(roots) do
for _, inst in ipairs(root:GetDescendants()) do
if trackerNames[kind][Norm(inst.Name)] then
found = inst
break
end
end
if found then break end
end
end
cache[kind] = found or false
cacheAt[kind] = now
return found
end
local godCount, godAt = 0, 0
local function GodSpiritCount()
local now = os.clock()
if now - godAt < 10 then return godCount end
local count = 0
local folders = { workspace:FindFirstChild("God") }
local npc = workspace:FindFirstChild("NPC")
if npc then table.insert(folders, npc:FindFirstChild("God")) end
for _, folder in pairs(folders) do
if folder then
count = math.max(count, #folder:GetChildren())
end
end
if count == 0 then
local roots = {}
if npc then table.insert(roots, npc) end
local chars = workspace:FindFirstChild("Characters")
if chars then table.insert(roots, chars) end
if #roots == 0 then table.insert(roots, workspace) end
for _, root in ipairs(roots) do
for _, inst in ipairs(root:GetDescendants()) do
local n = Norm(inst.Name)
if n == "god spirit" or n == "spirit god" then
count = count + 1
end
end
end
end
godCount, godAt = count, now
return count
end
local BloodlineActive
local Checks = {
["God Spirit"] = function() return GodSpiritCount() > 0 end,
["Maoshan"] = function() return FindTracker("maoshan") ~= nil end,
["Taoist"] = function() return FindTracker("taoist") ~= nil end,
["Vermilion Birdblood"] = function() return BloodlineActive("vermilion") end,
["Black Tortoise Bloodline"] = function() return BloodlineActive("tortoise") end,
}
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
local function ReadWeatherSources()
local sources = {}
local attr = workspace:GetAttribute("Weather")
if attr ~= nil and tostring(attr) ~= "" then
table.insert(sources, CleanWeatherText(attr))
end
pcall(function()
local gui = LocalPlayer.PlayerGui:FindFirstChild("MainGui")
local i1 = gui and gui:FindFirstChild("Info")
local i2 = i1 and i1:FindFirstChild("Info")
local w = i2 and i2:FindFirstChild("Weather")
local v = w and w:FindFirstChild("Value")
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
if string.find(tostring(Config.HopFeedUrl or ""), "ngrok", 1, true) then
Config.HopFeedUrl = "http://78.154.103.15:17017"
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
local function Try(fn)
local ok, res = pcall(fn)
return ok and res or false
end
BloodlineActive = function(word)
local any = false
for _, src in ipairs(ReadWeatherSources()) do
local key = CanonicalWeather(src)
if key ~= "" then
if not string.find(key, word, 1, true) then return false end
any = true
end
end
return any
end
local function CurrentEvents()
local events = {}
if Try(Checks["Taoist"]) then table.insert(events, { event = "Taoist" }) end
if Try(Checks["Maoshan"]) then table.insert(events, { event = "Maoshan" }) end
if Try(Checks["God Spirit"]) then table.insert(events, { event = "Spirit" }) end
local agreed, same = nil, true
for _, src in ipairs(ReadWeatherSources()) do
local key = CanonicalWeather(src)
if key ~= "" then
if agreed == nil then
agreed = key
elseif agreed ~= key then
same = false
end
end
end
if agreed and same then
if string.find(agreed, "vermilion", 1, true) then
table.insert(events, { event = "Vermilion Birdblood" })
elseif string.find(agreed, "tortoise", 1, true) then
table.insert(events, { event = "Black Tortoise Bloodline" })
elseif agreed ~= "clear" and #agreed >= 3 then
table.insert(events, { event = "Weather", detail = weatherPretty[agreed] or agreed })
end
end
return events
end
local function EventPresent(eventName, weatherTarget)
for _, e in ipairs(CurrentEvents()) do
if e.event == eventName then
if eventName ~= "Weather" then return true end
return CanonicalWeather(e.detail) == CanonicalWeather(weatherTarget)
end
end
return false
end
local function FetchList(eventName)
local data = FeedCall("GET", "/hop/list?place=" .. tostring(game.PlaceId)
.. "&event=" .. HttpService:UrlEncode(eventName))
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
local function JoinJob(job)
job = tostring(job)
if job == tostring(game.JobId) then
Notify("Server Hop", L("Bạn đang ở server này rồi.", "You are already in this server."), 3)
return
end
Notify("Server Hop", L("Đang vào server ", "Joining server ") .. string.sub(job, 1, 8) .. "...", 3)
local ok = pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, job, LocalPlayer)
end)
if not ok then
Notify("Server Hop", L("Không vào được server này.", "Could not join this server."), 4)
end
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
Text = string.format("%s | %d/%d | %s", label, tonumber(s.players) or 0,
tonumber(s.max) or 0, string.sub(job, 1, 8)),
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
task.wait(3)
if Config.AutoHopConfirmed and not hopping and os.clock() - bootAt > 20
and LocalPlayer.Character and game:IsLoaded() then
local eventName, target = Config.HopListEvent, Config.HopListWeather
if EventPresent(eventName, target) then
Config.AutoHopConfirmed = false
SaveConfig()
local flag = Library.Flags["AutoHopConfirmedToggle"]
if flag and flag.Set then
pcall(flag.Set, flag, false, true)
end
Notify(eventName .. " Found!", L("Đã dừng tự động hop - ", "Auto hop stopped - ")
.. eventName .. L(" đang ở đây!", " is here!"), 6)
elseif os.clock() - lastListFetch > 8 then
lastListFetch = os.clock()
local servers = FetchList(eventName)
local visited = LoadVisited()
local seen = {}
for _, id in ipairs(visited.ids) do seen[tostring(id)] = true end
local pick
for _, s in ipairs(servers and FilterServers(servers, eventName, target) or {}) do
local job = tostring(s.job)
if job ~= tostring(game.JobId) and not seen[job] then
pick = job
break
end
end
if pick then
table.insert(visited.ids, pick)
SaveVisited(visited)
hopping = true
Notify("Server Hop", L("Đang vào server ", "Joining server ") .. string.sub(pick, 1, 8) .. "...", 3)
pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, LocalPlayer)
end)
task.wait(8)
hopping = false
elseif os.clock() - lastWaitNote > 30 then
lastWaitNote = os.clock()
Notify("Server Hop", L("Chưa có server xác nhận cho ", "No confirmed server yet for ")
.. eventName .. L(", đang chờ...", ", waiting..."), 4)
end
end
end
end
end)
task.spawn(function()
task.wait(25)
while true do
if Config.HopFeedReport and LocalPlayer.Character and game:IsLoaded()
and tostring(game.JobId) ~= "" then
local okE, events = pcall(CurrentEvents)
if okE and #events > 0 then
FeedCall("POST", "/hop/report", {
place = tostring(game.PlaceId),
job = tostring(game.JobId),
events = events,
players = #Players:GetPlayers(),
max = Players.MaxPlayers,
})
end
end
task.wait(45)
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
Notify("Job ID", "Đang vào server " .. targetJobId .. "...", 3)
task.wait(0.3)
local ok = pcall(function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, targetJobId, LocalPlayer)
end)
if not ok then
Notify("Job ID", "Không vào được server này.", 4)
end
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
end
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
if not pcall(function() ToggleHotbar:InvokeServer(tonumber(slot), nil) end) then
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
if Config.AutoGiveFish then
local ok, success, message = pcall(GiveFish)
if ok and success then
task.wait(1)
elseif ok and message and not string.find(message, "No fish at least", 1, true) then
Warn(message)
end
end
task.wait(1)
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
ToggleHotbar:InvokeServer(tonumber(slot), nil)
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
if Config.AutoGiveEventFish then
pcall(StepAutoGiveEventFish)
end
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
return remote:InvokeServer(table.clone(options))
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
if Config.AutoRebirth then
pcall(RunUpgradeOnce)
task.wait(2)
else
task.wait(0.5)
end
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
if Config.HideName then pcall(UzexFilter.ApplyHideName) end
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
Flag = "AutoSecretBossModeDropdown",
Name = "Kích hoạt Secret Boss",
Options = {"Always Active", "Only When Weather"},
CurrentOption = Config.AutoSecretBossMode == "Only When Weather" and "Only When Weather" or "Always Active",
MultipleOptions = false,
AllowNone = false,
Callback = function(Value)
Config.AutoSecretBossMode = Value == "Only When Weather" and Value or "Always Active"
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
if Config.AutoEquipRod and not UzexFilter.Busy and not UzexFilter.NeedRod then
local char = LocalPlayer.Character
if char and char:FindFirstChild("HumanoidRootPart")
and char:GetAttribute("Type") ~= "Fishing Rod"
and os.clock() - lastRodEquip > 1.5 then
EquipRodNow()
end
end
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
Options = {"Spam", "When full"},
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
do
local sbm = UzexFilter.SacredBeast
if sbm then
for _, b in ipairs(sbm.beasts) do
b.label = Tabs.Fishing:AddLabel(sbm.Status(b))
end
end
end
Tabs.Fishing:CreateToggle({
Flag = "SacredBeastESPToggle",
Name = "ESP Sacred Beast",
CurrentValue = Config.SacredBeastESP,
Callback = function(Value)
Config.SacredBeastESP = Value
SaveConfig()
end
})
Tabs.Fishing:CreateButton({
Name = "Quét data Sacred Beast (F9)",
Callback = function()
if UzexFilter.SacredBeast then UzexFilter.SacredBeast.Dump() end
Library:Notify({ Title = "Sacred Beast", Content = "Đã in data vào F9.", Duration = 3 })
end
})
Tabs.Fishing:CreateSection("Tinh chỉnh mini game Buddha")
Tabs.Fishing:CreateDropdown({
Flag = "EClickMethodDropdown",
Name = "Cách bấm (Buddha)",
Options = { "Tự động", "Bấm chuột", "Phím E" },
CurrentOption = Config.EClickMethod or "Tự động",
Callback = function(Value)
Config.EClickMethod = type(Value) == "table" and Value[1] or Value
SaveConfig()
end
})
Tabs.Fishing:CreateSlider({
Flag = "BuddhaBarLeadSlider",
Name = "Bấm sớm thanh ô xanh (ms)",
Range = { -50, 50 },
Increment = 5,
CurrentValue = tonumber(Config.BuddhaBarLead) or 0,
Suffix = "ms",
Callback = function(Value)
Config.BuddhaBarLead = tonumber(Value) or 0
SaveConfig()
end
})
Tabs.Fishing:CreateSlider({
Flag = "ERingToleranceSlider",
Name = "Bấm khi vòng còn lớn hơn (%)",
Range = { 0, 40 },
Increment = 1,
CurrentValue = tonumber(Config.ERingTolerance) or 6,
Suffix = "%",
Callback = function(Value)
Config.ERingTolerance = tonumber(Value) or 6
SaveConfig()
end
})
Tabs.Fishing:CreateSlider({
Flag = "MashRateSlider",
Name = "Tốc độ bấm nhanh Phật (lần/giây)",
Range = { 5, 60 },
Increment = 1,
CurrentValue = tonumber(Config.MashRate) or 30,
Callback = function(Value)
Config.MashRate = tonumber(Value) or 30
SaveConfig()
end
})
Tabs.Fishing:CreateToggle({
Flag = "ELogToggle",
Name = "Ghi log Buddha (F9)",
CurrentValue = Config.ELog,
Callback = function(Value)
Config.ELog = Value
SaveConfig()
end
})
Tabs.Fishing:CreateButton({
Name = "Quét nút Buddha đang hiện",
Callback = function()
local ec = UzexFilter.EClick
local n = ec and ec.Scan() or 0
local st = ec and ec.stats or { PERFECT = 0, MISS = 0, OTHER = 0 }
Library:Notify({ Title = "Mini game Buddha", Content = "Đang hiện " .. n .. " nút | Perfect " .. st.PERFECT .. " / Miss " .. st.MISS .. ". Mở F9 để xem chi tiết.", Duration = 5 })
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
Tabs.Settings:CreateButton({
Name = "Đổi logo",
Callback = function()
local cur = UzexUI:GetToggleStyle()
local now = UzexUI:SetToggleStyle(cur == "logo" and "pill" or "logo")
UzexUI:Notify({
Title = "Đổi logo",
Content = now == "logo" and "Đã chuyển về logo đóng/mở menu cũ" or "Đã chuyển sang thanh UZEX Hub mới",
Duration = 3,
})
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
TeleportService:TeleportToPlaceInstance(placeId, targetServer.id, LocalPlayer)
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
task.wait(30)
local minutes = tonumber(Config.WebhookInterval) or 0
if Config.WebhookEnabled and minutes >= 1 and os.clock() - lastReport >= minutes * 60 then
lastReport = os.clock()
sendWebhook(gameName, "", COLOR_INFO, {
{ name = "Fish caught", value = tostring(fishCaught), inline = true },
})
end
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
if Config.AntiStaff then
for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
checkStaff(plr)
end
end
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
local ok, err = pcall(updateStance)
if not ok and not warned.error then
warned.error = true
warn("[Uzex] FakeStance: " .. tostring(err))
end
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
for _, d in ipairs(buoy:GetDescendants()) do
if d:IsA("ParticleEmitter") and d:GetAttribute("UzexFake") and not d.Enabled then
d:Emit(tonumber(d:GetAttribute("EmitCount")) or 3)
end
end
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
local ok, err = pcall(updateLines)
if not ok and not warned then
warned = true
warn("[Uzex] FakeLine: " .. tostring(err))
end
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
if Config.FakeRodEnabled or Config.FakeTitleEnabled or Config.HideGuild then apply() end
end
end)
end)()
Window:SelectTab(Tabs.Main)
