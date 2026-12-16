-- UZEX Hub - Mechs vs Kaiju's (UzexUI)
local UzexUI = (function()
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
["Tự động Enzo"] = "Auto Enzo", ["Tự động Long DiaoHai"] = "Auto Long DiaoHai",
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
local function Card(o, r)
Corner(o, r or 11)
if HasBg then o.BackgroundTransparency = 0.25 end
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
local LOGO_FILE = "uzex_logo_v5.png"
local LOGO_B64 = [[
iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAABgFBMVEXz8/XKy86xsrWgoqSSlJWJiouBg4R5entyc3Rsbm5mZ2dgYWFaXFxWWFhTU1NPUVNNT09LTEtI
SktFRkdBQ0M9Pz86Ozs1NjcyMzMvMTEsLS4oKiolJiYgISEbGxsYGBgXFxcXFhYXFxUWFhYWFhQVFhYVFRQTFBQTExISExMSEhERERAQEBAPEBAPDw8ODg4ODg0ODQ0N
Dg4NDQ0NDQwMDQ0NDAwMDAwMDAsMCwsLDAsLCwsLCwoLCgoKCwoKCgsKCgoKCgkJCgkKCQkJCQoJCQkJCQgJCAgICQgICAkICAgICAcIBwcHCQgHCAcGCAcHBwgHBwcH
BwYGBwYFBwYHBgYGBgcGBgYGBgUGBQUFBgUFBQYFBQUFBQQEBgUEBQQFBAQEBAUEBAQEBAMEAwMDBQQDBAQDBAMDBAICBAQCBAMCBAIBBAMDAwQDAwMDAwICAwMCAwIC
AwEDAgICAgMCAgICAgECAQIBAgEBAQIBAQEBAQAAAQEBAAAAAAEAAADjK/w1AAAq1klEQVR42p17i1va2PY210AId5Jwv0ytoqJgRYoFS5E2SINiY7TRTBQbC5zDTCP8
2rQ0Q7v/9W/tYK8znfM8336sUMXsN+vyrnft7G1BhoH+NqZ9VdMNY9rv7hZW7y+t5Nc3Nkql8sPdJsdxzWa1XCys53PZbCabzS2vForlWrPR2N9/1sRjr1bfrVarO+Xy
Vqm0VSyswMcymQxcolhpto56+9KXaQxJMCz6PyCYz6aaqii6MZ/pw1P+UXF9BWbL4st8G9lcfr24s9fiBVGCcY6/iS+F3otulweQzXq9XqlWdrYAQs78/MbGZqna6PTk
7a8IkMRZ+v+AYDr7hAxNleUrVTf+MpCh31ye99rNR+Xt7e3y7m6t0ex0pUtFUV69Ul6pynAwGI3H8DUY9QdXigJgBB5s1d5vPq6WiqViHmNfAStuP27xp6ebnSFMac6q
WHRpgn4GMB7BpIbKw3VOzhQF3KHr72f65FafzuCtNtK0iaZpt/BPewc/mE71qXYzgNFXBwBDhaEABr7becrtVcvbO5s50wnF0i7XOu4fb7Za6t1cFqOv6D+7QJOuNR3p
G1WB7wknJ4IgSJev3qjqSIUZR9pYe6O/0/R3uqaZUwkC3+Y4XlKGqqL2lavBeDgavoJfiCc9cEersbdTKq6ACTaLpWqTEySt0lJ57QuAaV+a/gTAEDhOukHCelPscObg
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
for _, old in ipairs({ "uzex_logo.png", "uzex_logo_v2.png", "uzex_logo_v3.png", "uzex_logo_v4.png", "uzex_logo_v5.png" }) do
if old ~= LOGO_FILE and isfile(old) then pcall(delfile, old) end
end
end
if not (isfile and isfile(LOGO_FILE)) then
writefile(LOGO_FILE, B64Decode(LOGO_B64))
end
return getcustomasset(LOGO_FILE)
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
Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Theme.Sidebar,
BorderSizePixel = 0, Parent = Main,
})
Corner(Top, 12)
New("Frame", {
Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Top,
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
Position = UDim2.fromOffset(0, 46), Size = UDim2.new(0, 150, 1, -92),
BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0,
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
local Footer = New("Frame", {
Position = UDim2.new(0, 0, 1, -46), Size = UDim2.fromOffset(150, 46),
BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Main,
})
Corner(Footer, 14)
New("Frame", {
Size = UDim2.new(1, 0, 0, 16), BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Footer,
})
New("Frame", {
Size = UDim2.new(0, 16, 1, 0), Position = UDim2.new(1, -16, 0, 0),
BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Footer,
})
New("Frame", {
Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 0),
BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Footer,
})
local lp = Players.LocalPlayer
local avatar = New("ImageLabel", {
Size = UDim2.fromOffset(32, 32), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 1),
BackgroundColor3 = Theme.Element, BorderSizePixel = 0, Parent = Footer,
})
Corner(avatar, 16)
task.spawn(function()
if not lp then return end
local ok, img = pcall(function()
return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if ok and avatar.Parent then avatar.Image = img end
end)
if HasBg then
Top.BackgroundTransparency = 0.35
for _, f in ipairs(Top:GetChildren()) do
if f:IsA("Frame") and f.BackgroundColor3 == Theme.Sidebar then
f.BackgroundTransparency = 0.35
end
end
Side.BackgroundTransparency = 0.45
Footer.BackgroundTransparency = 0.45
end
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
local fab
if logoAsset then
fab = New("ImageButton", {
Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 14, 0.5, -24),
BackgroundTransparency = 1, Image = logoAsset, AutoButtonColor = false,
Visible = true, Parent = Gui,
})
Corner(fab, 12)
else
fab = New("TextButton", {
Text = "U", Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Theme.OnAccent,
Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 14, 0.5, -26),
BackgroundColor3 = Theme.Accent, AutoButtonColor = false,
Visible = true, Parent = Gui,
})
Corner(fab, 26)
end
Window.Fab = fab
local fabDrag = MakeDraggable(fab, fab, 8)
local fabScale = New("UIScale", { Scale = 1, Parent = fab })
local glow = Stroke(fab, Color3.new(1, 1, 1), 1.5)
glow.Transparency = 0.8
Tween(glow, { Transparency = 0.15 },
TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))
function Window.FabPop()
fabScale.Scale = 0
Tween(fabScale, { Scale = 1 }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end
fab.MouseEnter:Connect(function() Tween(fabScale, { Scale = 1.12 }) end)
fab.MouseLeave:Connect(function() Tween(fabScale, { Scale = 1 }) end)
local press = nil
local lastToggle, lastDragAt = 0, 0
fab.InputBegan:Connect(function(i)
if not IsPress(i) then return end
if press and os.clock() - press.at < 2 then return end
local cur = { input = i, pos = i.Position, at = os.clock(), dragged = false }
press = cur
Tween(fabScale, { Scale = 0.88 }, TweenInfo.new(0.08))
i.Changed:Connect(function()
local st = i.UserInputState
if st ~= Enum.UserInputState.End and st ~= Enum.UserInputState.Cancel then return end
if press ~= cur then return end
press = nil
Tween(fabScale, { Scale = 1 }, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
local now = os.clock()
if st == Enum.UserInputState.Cancel then return end
if cur.dragged or fabDrag.moved or (i.Position - cur.pos).Magnitude >= 10 then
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
end
function Window:AddTab(name)
local Tab = {}
local btn = New("TextButton", {
Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Element,
Text = "", AutoButtonColor = false, Parent = Side,
})
Corner(btn, 10)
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
ToggleKey = o.ToggleUIKeybind,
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

-- =====================================================
--            UZEX Hub - Mechs vs Kaiju's
-- =====================================================
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local VIM = game:GetService("VirtualInputManager")
local lp = Players.LocalPlayer

-- ================== CÀI ĐẶT ==================
local S = {
	AutoFarm = false, AutoAbilities = false, AutoVictory = false,
	PunchRate = 10, Position = "Front", Distance = 8, TweenSpeed = 130,
	Range = 1000, TargetMode = "Nearest", VictoryMenu = "Continue",
	AutoPlay = false, AutoRoll = false, AutoEquipBest = false,
	SpeedOn = false, WalkSpeed = 50, JumpOn = false, JumpPower = 100,
	InfJump = false, Noclip = false, Spy = false,
	NoCooldown = false, NoStamina = false, KillAura = false, KillAuraRange = 60,
	HideMouse = true, FixTouch = true, FpsBoost = false, AntiAFK = true,
	PunchMethod = "Remote", PunchType = "hook", AuraSkills = false, SpyHideAim = true, LearnSkills = true, GodMode = false,
}


-- Chữ để nhận ra các nút trong game (sửa nếu không bấm được)
local WORDS = {
	Punch = {"punch", "đấm", "dam", "fist", "attack"},
	Skill = {"skill", "ability", "kỹ năng", "kĩ năng", "ky nang", "ult", "special"},
	Continue = {"continue", "tiếp tục", "tiep tuc", "next"},
	Replay = {"replay", "chơi lại", "choi lai", "retry", "again"},
	Lobby = {"lobby", "sảnh", "sanh", "leave", "rời"},
	Play = {"chơi", "play"}, -- phải trùng hẳn chữ
	Roll = {"roll", "quay"},
	EquipBest = {"equip best", "trang bị tốt nhất", "trang bi tot nhat"},
}

-- ================== TẠO WINDOW ==================
local Window = UzexUI:CreateWindow({
	Name = "UZEX Hub",
	Subtitle = "Mechs vs Kaiju's",
	Home = {
		Name = "Info",
		Title = "UZEX Hub - Mechs vs Kaiju's",
		Desc = "Bấm logo để ẩn/hiện menu. Kéo thanh tiêu đề để di chuyển.",
	},
})
local gui = Window.Gui
local function alive() return gui.Parent ~= nil end
-- ================== LOG ==================
local LOG_MAX = 300
local logLines = {}
local logBox -- ô log trong tab Tools (tạo ở dưới)
local logRender

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
	local line = os.date("[%H:%M:%S] ") .. table.concat(parts, " ")
	print(line)
	table.insert(logLines, line)
	if #logLines > LOG_MAX then table.remove(logLines, 1) end
	if logRender then logRender(line) end
end

local function notify(text, dur)
	log("[!]", text)
	UzexUI:Notify({ Title = "UZEX Hub", Content = text, Duration = dur or 4 })
end

-- ================== HÀM CHUNG ==================
-- Viết thường cả chữ tiếng Việt (string.lower không đổi được Ơ, Ư, Đ...)
local function vlower(s)
	local okk, res = pcall(function()
		local out = {}
		for _, c in utf8.codes(s) do
			if c >= 65 and c <= 90 then c += 32
			elseif c >= 192 and c <= 222 and c ~= 215 then c += 32
			elseif ((c >= 256 and c <= 311) or (c >= 330 and c <= 375) or (c >= 0x1EA0 and c <= 0x1EF9)) and c % 2 == 0 then c += 1
			elseif c == 416 then c = 417
			elseif c == 431 then c = 432
			end
			table.insert(out, utf8.char(c))
		end
		return table.concat(out)
	end)
	return okk and res or s:lower()
end

local function isShown(o)
	if o.AbsoluteSize.X < 1 then return false end
	local pg = lp:FindFirstChild("PlayerGui")
	while o and o ~= pg do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("LayerCollector") and not o.Enabled then return false end
		o = o.Parent
	end
	return o ~= nil
end

local function buttonTexts(b)
	local t = {vlower(b.Name)}
	if b:IsA("TextButton") then table.insert(t, vlower(b.Text)) end
	for _, d in ipairs(b:GetDescendants()) do
		if d:IsA("TextLabel") then table.insert(t, vlower(d.Text)) end
	end
	return t
end

local function findButtons(words, exact)
	local found = {}
	local pg = lp:FindFirstChild("PlayerGui")
	if not pg then return found end
	for _, b in ipairs(pg:GetDescendants()) do
		if b:IsA("GuiButton") and not b:IsDescendantOf(gui) and isShown(b) then
			local hit = false
			for _, s in ipairs(buttonTexts(b)) do
				for _, w in ipairs(words) do
					if (exact and s == w) or (not exact and s:find(w, 1, true)) then
						hit = true
						break
					end
				end
				if hit then break end
			end
			if hit then table.insert(found, b) end
		end
	end
	return found
end

-- Giữ nút di chuyển (joystick/nhảy) trên điện thoại
-- Giả lập bấm chuột làm Roblox tưởng đang dùng chuột nên ẩn nút di chuyển
local touchControls
local function fixTouchControls()
	if not S.FixTouch or not UIS.TouchEnabled then return end
	pcall(function() UIS.ModalEnabled = false end)
	local pg = lp:FindFirstChild("PlayerGui")
	local tg = pg and pg:FindFirstChild("TouchGui")
	if tg then
		if not tg.Enabled then tg.Enabled = true end
		local f = tg:FindFirstChild("TouchControlFrame")
		if f and not f.Visible then f.Visible = true end
	end
	if UIS:GetLastInputType() ~= Enum.UserInputType.Touch then
		pcall(function()
			if not touchControls then
				local ps = lp:FindFirstChild("PlayerScripts")
				local pm = ps and ps:FindFirstChild("PlayerModule")
				if pm then touchControls = require(pm):GetControls() end
			end
			if touchControls and touchControls.OnLastInputTypeChanged then
				touchControls:OnLastInputTypeChanged(Enum.UserInputType.Touch)
			end
		end)
	end
end

local touchId = 0
local function press(b)
	if getconnections then
		for _, sig in ipairs({b.Activated, b.MouseButton1Click, b.MouseButton1Down}) do
			local cons = getconnections(sig)
			if #cons > 0 then
				for _, c in ipairs(cons) do pcall(function() c:Fire() end) end
				if sig == b.MouseButton1Down then
					for _, c in ipairs(getconnections(b.MouseButton1Up)) do pcall(function() c:Fire() end) end
				end
				return
			end
		end
	end
	local p = b.AbsolutePosition + b.AbsoluteSize / 2 + GuiService:GetGuiInset()
	-- Điện thoại: giả lập CHẠM thay vì chuột (không làm mất nút di chuyển)
	if UIS.TouchEnabled then
		touchId = (touchId % 8) + 1
		local ok = pcall(function()
			VIM:SendTouchEvent(100 + touchId, 0, p.X, p.Y)
			task.wait()
			VIM:SendTouchEvent(100 + touchId, 2, p.X, p.Y)
		end)
		if ok then return end
	end
	VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
	task.wait()
	VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
	fixTouchControls()
end

local function topModel(inst)
	local m = inst and inst:FindFirstAncestorOfClass("Model")
	if not m then return end
	while m.Parent and m.Parent:IsA("Model") do m = m.Parent end
	return m
end

-- Mecha mà nhân vật đang lái
local function vehicleOf(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.SeatPart then return topModel(hum.SeatPart) end
	for _, w in ipairs(char:GetDescendants()) do
		if w:IsA("JointInstance") or w:IsA("WeldConstraint") then
			for _, p in ipairs({w.Part0, w.Part1}) do
				if p and not p:IsDescendantOf(char) then
					local m = topModel(p)
					if m and m ~= char then return m end
				end
			end
		end
	end
end

local function myBody()
	local c = lp.Character
	return c and (vehicleOf(c) or c)
end

-- ================== REMOTE GAME (MVK) ==================
-- Lấy từ Remote Spy:
--   Input:FireServer("Aim", hướng)
--   Input:FireServer("Hand", "L"/"R", true, hướng, nil, "hook"/"upper"/"slam") -> nhấn đấm
--   Input:FireServer("Hand", "L"/"R", false, hướng)                -> thả tay
--   KaijuStrikeMe:FireServer(kaiju, part bị trúng, vị trí)        -> client báo bị kaiju đánh
--   MegaDrillAction:FireServer("Twin"/"Cutter"/"Piercer", hướng)   -> skill Drill Mech
--   MegaDrillAction:FireServer("CutterThrow", hướng ngang)
--   MegaDrillAction:FireServer("PierceShot", từ, tới, part trúng)
local function getRemotes()
	local mvk = game:GetService("ReplicatedStorage"):FindFirstChild("MVK")
	return mvk and mvk:FindFirstChild("Remotes")
end
local function getRemote(name)
	local r = getRemotes()
	return r and r:FindFirstChild(name)
end

local function hitPart(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
		or (hum and hum.RootPart) or model:FindFirstChildWhichIsA("BasePart", true)
end

-- Hướng từ mecha tới kaiju
local function aimInfo(body, target)
	local my = body:GetPivot()
	local size = body:GetExtentsSize()
	local from = my.Position + Vector3.new(0, size.Y * 0.35, 0)
	local part = hitPart(target)
	local to = part and part.Position or target:GetPivot().Position
	local dir = (to - from)
	if dir.Magnitude < 0.01 then dir = my.LookVector end
	return dir.Unit, from, to, part
end

local function remoteAim(dir)
	local r = getRemote("Input")
	if r then r:FireServer("Aim", dir) end
end

local punchSide = "L"
local function remotePunch(body, target)
	local r = getRemote("Input")
	if not r then return false end
	local dir = aimInfo(body, target)
	r:FireServer("Aim", dir)
	local ptype = S.PunchType
	if ptype == "Random" then
		local types = {"hook", "upper", "slam"}
		ptype = types[math.random(1, #types)]
	end
	local side = punchSide
	r:FireServer("Hand", side, true, dir, nil, ptype)
	task.delay(0.08, function()
		-- game thả tay chỉ gửi 4 tham số
		pcall(function() r:FireServer("Hand", side, false, dir) end)
	end)
	punchSide = (punchSide == "L") and "R" or "L"
	return true
end

-- ========= SKILL HỌC TỪ GAME =========
-- Khi bạn tự dùng skill, script đọc lệnh game gửi lên server (Remote "...Action")
-- rồi lưu lại thành mẫu. Sau đó Auto Abilities / Kill Aura gửi lại đúng lệnh đó
-- nhưng đổi hướng/vị trí/mục tiêu thành kaiju. Lưu vào file nên chỉ cần học 1 lần.
local HttpService = game:GetService("HttpService")
local SKILL_FILE = "uzex_mvk_skills.json"
local learned = {} -- [tên mecha][tên skill] = {remote=, n=, args={...}, order=}
local learnOrder = 0
local firingSelf = false -- đang tự gửi lệnh thì không học
local onLearned

local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	return f.Magnitude > 0 and f.Unit or Vector3.new(0, 0, -1)
end

local function mechName()
	local body = myBody()
	if not body then return "?" end
	return tostring(body:GetAttribute("MechName") or body:GetAttribute("Mech") or body.Name)
end

pcall(function()
	if isfile and isfile(SKILL_FILE) then
		learned = HttpService:JSONDecode(readfile(SKILL_FILE)) or {}
		for _, skills in pairs(learned) do
			for _, t in pairs(skills) do learnOrder = math.max(learnOrder, t.order or 0) end
		end
	end
end)

local function saveLearned()
	pcall(function()
		if writefile then writefile(SKILL_FILE, HttpService:JSONEncode(learned)) end
	end)
end

-- Mẫu có sẵn cho Drill Mech (lấy từ log), dùng khi chưa học
local SEED = {
	drill = {
		{"Twin", "MegaDrillAction", {{t = "string", v = "Twin"}, {t = "dir"}}},
		{"Cutter", "MegaDrillAction", {{t = "string", v = "Cutter"}, {t = "dir"}}},
		{"CutterThrow", "MegaDrillAction", {{t = "string", v = "CutterThrow"}, {t = "flatdir"}}},
		{"Piercer", "MegaDrillAction", {{t = "string", v = "Piercer"}, {t = "dir"}}},
		{"PierceShot", "MegaDrillAction", {{t = "string", v = "PierceShot"}, {t = "pos"}, {t = "pos"}, {t = "inst"}}},
	},
}

-- Ghi nhận 1 lệnh skill (gọi từ hook)
local function learnCall(remote, args)
	local action = args[1]
	if type(action) ~= "string" or action == "" then return end
	local tpl = {remote = remote.Name, n = args.n, args = {}}
	for i = 1, args.n do
		local v = args[i]
		local ty = typeof(v)
		if ty == "string" or ty == "number" or ty == "boolean" then
			tpl.args[i] = {t = ty, v = v}
		elseif ty == "Vector3" then
			local m = v.Magnitude
			if m > 0.9 and m < 1.1 then
				tpl.args[i] = {t = (v.Y == 0) and "flatdir" or "dir"}
			else
				tpl.args[i] = {t = "pos"}
			end
		elseif ty == "Instance" then
			tpl.args[i] = {t = "inst"}
		elseif ty == "CFrame" then
			tpl.args[i] = {t = "cframe"}
		else
			tpl.args[i] = {t = "nil"}
		end
	end
	local mech = mechName()
	learned[mech] = learned[mech] or {}
	local isNew = learned[mech][action] == nil
	if isNew then
		learnOrder += 1
		tpl.order = learnOrder
	else
		tpl.order = learned[mech][action].order
	end
	learned[mech][action] = tpl
	saveLearned()
	if isNew then
		if onLearned then task.spawn(onLearned) end
		task.spawn(function()
			log("[!]", "Đã học skill: " .. action .. " (" .. remote.Name .. ") cho " .. mech)
		end)
	end
end

-- Danh sách skill của mecha đang dùng (đã học, hoặc mẫu có sẵn)
local function skillTemplates()
	local mech = mechName()
	local list = {}
	if learned[mech] then
		for name, tpl in pairs(learned[mech]) do
			table.insert(list, {name = name, tpl = tpl})
		end
	end
	if #list == 0 then
		local lm = vlower(mech)
		for key, seeds in pairs(SEED) do
			if lm:find(key, 1, true) then
				for i, sd in ipairs(seeds) do
					table.insert(list, {name = sd[1], tpl = {remote = sd[2], n = #sd[3], args = sd[3], order = i}})
				end
			end
		end
	end
	table.sort(list, function(a, b) return (a.tpl.order or 0) < (b.tpl.order or 0) end)
	return list
end

local function remoteSkillList()
	local out = {}
	for _, it in ipairs(skillTemplates()) do table.insert(out, it.name) end
	return out
end

local function buildArgs(tpl, dir, from, to, part)
	local out, posCount = {}, 0
	for i = 1, tpl.n do
		local a = tpl.args[i] or tpl.args[tostring(i)]
		local t = a and a.t
		if t == "string" or t == "number" or t == "boolean" then out[i] = a.v
		elseif t == "dir" then out[i] = dir
		elseif t == "flatdir" then out[i] = flat(dir)
		elseif t == "pos" then
			posCount += 1
			out[i] = (posCount == 1) and from or to
		elseif t == "inst" then out[i] = part
		elseif t == "cframe" then out[i] = CFrame.lookAt(from, to)
		else out[i] = nil end
	end
	return out
end

local function useRemoteSkill(name, body, target)
	for _, it in ipairs(skillTemplates()) do
		if it.name == name then
			local r = getRemote(it.tpl.remote)
			if not r then return false end
			local dir, from, to, part = aimInfo(body, target)
			remoteAim(dir)
			local args = buildArgs(it.tpl, dir, from, to, part)
			firingSelf = true
			pcall(function() r:FireServer(table.unpack(args, 1, it.tpl.n)) end)
			firingSelf = false
			return true
		end
	end
	return false
end

-- ================== AUTO FARM ==================
local kaijuCache, lastCache = {}, 0

local function refreshKaiju()
	local excl = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c then
			excl[c] = true
			local v = vehicleOf(c)
			if v then excl[v] = true end
		end
	end
	local list, seen = {}, {}
	for _, hum in ipairs(workspace:GetDescendants()) do
		if hum:IsA("Humanoid") and hum.Health > 0 then
			local m = topModel(hum)
			if m and not excl[m] and not seen[m] then
				seen[m] = true
				table.insert(list, {model = m, hum = hum})
			end
		end
	end
	kaijuCache = list
	lastCache = tick()
end

local function findKaiju(fromPos, range)
	if tick() - lastCache > 1 then refreshKaiju() end
	local best, bestScore
	for _, k in ipairs(kaijuCache) do
		local m, hum = k.model, k.hum
		if m.Parent and hum.Parent and hum.Health > 0 then
			local d = (m:GetPivot().Position - fromPos).Magnitude
			if d <= (range or S.Range) then
				local score
				if S.TargetMode == "Lowest HP" then score = hum.Health
				elseif S.TargetMode == "Highest HP" then score = -hum.Health
				else score = d end
				if not bestScore or score < bestScore then best, bestScore = m, score end
			end
		end
	end
	return best
end

local function goalFor(k, body)
	local kcf = k:GetPivot()
	local size = k:GetExtentsSize()
	local r = math.max(size.X, size.Z) / 2
	local my = body:GetPivot()
	if S.Position == "Above" then
		return CFrame.new(kcf.Position + Vector3.new(0, size.Y / 2 + S.Distance, 0)) * my.Rotation
	end
	local dir = (S.Position == "Behind") and -kcf.LookVector or kcf.LookVector
	local pos = kcf.Position + dir * (r + S.Distance)
	pos = Vector3.new(pos.X, my.Position.Y, pos.Z)
	return CFrame.lookAt(pos, Vector3.new(kcf.Position.X, pos.Y, kcf.Position.Z))
end

local function stopVel(model)
	local r = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if r then r.AssemblyLinearVelocity = Vector3.zero end
end

local function moveTo(model, goal)
	local start = model:GetPivot()
	local dist = (goal.Position - start.Position).Magnitude
	local cv = Instance.new("CFrameValue")
	cv.Value = start
	local conn = cv.Changed:Connect(function(v)
		model:PivotTo(v)
		stopVel(model)
	end)
	local tw = TweenService:Create(cv, TweenInfo.new(dist / math.max(S.TweenSpeed, 1), Enum.EasingStyle.Linear), {Value = goal})
	tw:Play()
	while tw.PlaybackState == Enum.PlaybackState.Playing do
		if not S.AutoFarm or not alive() then tw:Cancel() break end
		task.wait()
	end
	conn:Disconnect()
	cv:Destroy()
end

local currentTarget, auraTarget

-- Vòng di chuyển
task.spawn(function()
	while alive() do
		if S.AutoFarm then
			local body = myBody()
			if body then
				local myPos = body:GetPivot().Position
				currentTarget = findKaiju(myPos)
				if currentTarget then
					local goal = goalFor(currentTarget, body)
					if (goal.Position - myPos).Magnitude > 15 then
						moveTo(body, goal)
					else
						body:PivotTo(goal)
						stopVel(body)
					end
				end
			end
		else
			currentTarget = nil
		end
		task.wait(0.1)
	end
end)

-- Vòng đấm
task.spawn(function()
	local btns, last, warned = {}, 0, false
	while alive() do
		local tgt = (S.AutoFarm and currentTarget) or (S.KillAura and auraTarget)
		local body = tgt and myBody()
		if tgt and body and S.PunchMethod == "Remote" and getRemote("Input") then
			pcall(remotePunch, body, tgt)
			task.wait(1 / math.max(S.PunchRate, 1))
		elseif tgt then
			if #btns == 0 or tick() - last > 3 then
				btns = findButtons(WORDS.Punch)
				last = tick()
			end
			if #btns == 0 then
				if not warned then
					notify("Không thấy nút đấm! Vào tab Tools > In tên nút", 6)
					warned = true
				end
				task.wait(0.5)
			end
			for _, b in ipairs(btns) do
				if not (S.AutoFarm or S.KillAura) then break end
				if b.Parent then press(b) end
				task.wait(1 / math.max(S.PunchRate, 1))
			end
		else
			task.wait(0.2)
		end
	end
end)

-- Kill Aura: kaiju vào gần thì tự quay mặt và đấm (không bay tới)
task.spawn(function()
	while alive() do
		auraTarget = nil
		if S.KillAura and not S.AutoFarm then
			local body = myBody()
			if body then
				local my = body:GetPivot()
				auraTarget = findKaiju(my.Position, S.KillAuraRange)
				if auraTarget then
					local kp = auraTarget:GetPivot().Position
					local look = Vector3.new(kp.X, my.Position.Y, kp.Z)
					if (look - my.Position).Magnitude > 1 then
						body:PivotTo(CFrame.lookAt(my.Position, look))
					end
				end
			end
		end
		task.wait(0.15)
	end
end)

-- Kill Aura dùng skill (bắn PierceShot... vào kaiju)
task.spawn(function()
	while alive() do
		if S.KillAura and S.AuraSkills and auraTarget then
			for _, name in ipairs(remoteSkillList()) do
				if not (S.KillAura and S.AuraSkills and auraTarget) then break end
				pcall(useSkill, name)
				task.wait(0.3)
			end
		end
		task.wait(0.5)
	end
end)

-- No Cooldown / No Stamina Cost: sửa chỉ số phía client
local maxSeen = {}
local function statRoots()
	local list = {}
	for _, ch in ipairs(lp:GetChildren()) do
		if not (ch:IsA("PlayerGui") or ch:IsA("PlayerScripts") or ch:IsA("Backpack") or ch:IsA("StarterGear")) then
			table.insert(list, ch)
		end
	end
	local c = lp.Character
	if c then
		table.insert(list, c)
		local v = vehicleOf(c)
		if v then table.insert(list, v) end
	end
	return list
end

local function isCd(n) return n:find("cooldown", 1, true) or n == "cd" or n:find("_cd", 1, true) end
local function isSt(n)
	return (n:find("stamina", 1, true) or n:find("energy", 1, true)) and not n:find("max", 1, true)
end

local function patchObj(o)
	-- Thuộc tính (Attribute)
	for name, val in pairs(o:GetAttributes()) do
		local n = vlower(name)
		if S.NoCooldown and isCd(n) then
			if type(val) == "number" and val ~= 0 then o:SetAttribute(name, 0)
			elseif val == true then o:SetAttribute(name, false) end
		elseif S.NoStamina and isSt(n) and type(val) == "number" then
			local key = o:GetFullName() .. "@" .. name
			local mx = o:GetAttribute("Max" .. name) or o:GetAttribute("max" .. name)
			maxSeen[key] = math.max(maxSeen[key] or 0, val)
			local target = mx or maxSeen[key]
			if val < target then o:SetAttribute(name, target) end
		end
	end
	-- NumberValue / IntValue / BoolValue
	if o:IsA("ValueBase") then
		local n = vlower(o.Name)
		if S.NoCooldown and isCd(n) then
			if o:IsA("BoolValue") then o.Value = false
			elseif o:IsA("NumberValue") or o:IsA("IntValue") then o.Value = 0 end
		elseif S.NoStamina and isSt(n) and (o:IsA("NumberValue") or o:IsA("IntValue")) then
			local key = o:GetFullName()
			local mxObj = o.Parent and (o.Parent:FindFirstChild("Max" .. o.Name) or o.Parent:FindFirstChild("max" .. o.Name))
			maxSeen[key] = math.max(maxSeen[key] or 0, o.Value)
			local target = (mxObj and mxObj:IsA("ValueBase") and tonumber(mxObj.Value)) or maxSeen[key]
			if o.Value < target then o.Value = target end
		end
	end
end

task.spawn(function()
	while alive() do
		if S.NoCooldown or S.NoStamina then
			for _, root in ipairs(statRoots()) do
				pcall(patchObj, root)
				for _, o in ipairs(root:GetDescendants()) do pcall(patchObj, o) end
			end
		end
		task.wait(0.2)
	end
end)

-- ================== SKILLS (lấy từ data game) ==================
local selectedSkills = {"All"}
local skillSource = {} -- tên skill -> lấy từ đâu (để in ra F9)

local function scanSkills()
	local found, seen = {}, {}
	local function add(name, from)
		if type(name) ~= "string" or name == "" or #name > 40 or seen[name] then return end
		seen[name] = true
		skillSource[name] = from
		table.insert(found, name)
	end
	local function isSkillName(n)
		n = vlower(n)
		return n:find("skill", 1, true) or n:find("abilit", 1, true) or n:find("kỹ năng", 1, true)
	end

	local roots = {game:GetService("ReplicatedStorage")}
	for _, ch in ipairs(lp:GetChildren()) do
		if not (ch:IsA("PlayerGui") or ch:IsA("PlayerScripts")) then table.insert(roots, ch) end
	end
	local body = myBody()
	if body then table.insert(roots, body) end
	if lp.Character and lp.Character ~= body then table.insert(roots, lp.Character) end

	for _, root in ipairs(roots) do
		for _, o in ipairs(root:GetDescendants()) do
			-- Folder "Skills"/"Abilities": con của nó là skill
			if isSkillName(o.Name) then
				if o:IsA("ModuleScript") then
					local ok, data = pcall(require, o)
					if ok and type(data) == "table" then
						for k, v in pairs(data) do
							if type(k) == "string" then add(k, o:GetFullName())
							elseif type(v) == "table" and type(v.Name) == "string" then add(v.Name, o:GetFullName()) end
						end
					end
				elseif o:IsA("Folder") or o:IsA("Configuration") or o:IsA("Model") then
					for _, ch in ipairs(o:GetChildren()) do add(ch.Name, o:GetFullName()) end
				elseif o:IsA("StringValue") then
					add(o.Value, o:GetFullName())
				end
			end
			-- Attribute kiểu Ability1 = "Laser"
			for name, val in pairs(o:GetAttributes()) do
				if type(val) == "string" and isSkillName(name) then add(val, o:GetFullName() .. "@" .. name) end
			end
		end
	end
	-- Skill dạng Tool trong túi đồ
	local bp = lp:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then add(t.Name, "Backpack") end
		end
	end
	table.sort(found)
	return found
end

local function useSkill(name)
	-- 0) Skill gọi thẳng Remote (Drill Mech...)
	local tgt = currentTarget or auraTarget
	local body = myBody()
	if tgt and body and useRemoteSkill(name, body, tgt) then return end
	-- 1) Nút trên màn hình có tên skill
	local hit = findButtons({vlower(name)})
	if #hit > 0 then
		press(hit[1])
		return
	end
	-- 2) Skill là Tool
	local c = lp.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	local bp = lp:FindFirstChildOfClass("Backpack")
	local tool = (c and c:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
	if hum and tool and tool:IsA("Tool") then
		if tool.Parent ~= c then hum:EquipTool(tool) end
		tool:Activate()
	end
end

-- Vòng kỹ năng
task.spawn(function()
	while alive() do
		if S.AutoAbilities and (currentTarget or auraTarget) then
			if #selectedSkills == 0 or table.find(selectedSkills, "All") then
				local rs = remoteSkillList()
				if #rs > 0 then
					for _, name in ipairs(rs) do
						if not S.AutoAbilities then break end
						pcall(useSkill, name)
						task.wait(0.3)
					end
				else
					for _, b in ipairs(findButtons(WORDS.Skill)) do press(b) end
				end
			else
				for _, name in ipairs(selectedSkills) do
					if name ~= "All" then pcall(useSkill, name) end
					task.wait(0.1)
				end
			end
		end
		task.wait(0.5)
	end
end)

-- Vòng menu thắng + lobby
task.spawn(function()
	while alive() do
		if S.AutoVictory then
			for _, b in ipairs(findButtons(WORDS[S.VictoryMenu])) do press(b) end
		end
		if S.AutoPlay then
			for _, b in ipairs(findButtons(WORDS.Play, true)) do press(b) end
		end
		if S.AutoRoll then
			for _, b in ipairs(findButtons(WORDS.Roll)) do press(b) end
		end
		if S.AutoEquipBest then
			for _, b in ipairs(findButtons(WORDS.EquipBest)) do press(b) end
		end
		task.wait(1)
	end
end)

-- ================== PLAYER ==================
task.spawn(function()
	while alive() do
		local c = lp.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if hum then
			if S.SpeedOn then hum.WalkSpeed = S.WalkSpeed end
			if S.JumpOn then
				hum.UseJumpPower = true
				hum.JumpPower = S.JumpPower
			end
		end
		task.wait(0.2)
	end
end)

local jumpConn = UIS.JumpRequest:Connect(function()
	if S.InfJump then
		local c = lp.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

local noclipConn = RunService.Stepped:Connect(function()
	if S.Noclip then
		local body = myBody()
		if body then
			for _, p in ipairs(body:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end
end)

task.spawn(function()
	while alive() do
		fixTouchControls()
		task.wait(0.3)
	end
end)

-- Ẩn con chuột (hiện ra do giả lập chạm/bấm)
local mouseConn = RunService.RenderStepped:Connect(function()
	if S.HideMouse and UIS.MouseIconEnabled then
		UIS.MouseIconEnabled = false
	end
end)

-- ================== FPS BOOST ==================
local Lighting = game:GetService("Lighting")
local fpsChanged = {} -- lưu giá trị cũ để tắt thì trả lại
local fpsAddConn

local function setProp(o, prop, val)
	local ok, old = pcall(function() return o[prop] end)
	if ok and old ~= val then
		table.insert(fpsChanged, {o, prop, old})
		pcall(function() o[prop] = val end)
	end
end

local function boostObj(o)
	if o:IsDescendantOf(gui) then return end
	if o:IsA("BasePart") then
		setProp(o, "Material", Enum.Material.SmoothPlastic)
		setProp(o, "Reflectance", 0)
		setProp(o, "CastShadow", false)
	elseif o:IsA("Decal") or o:IsA("Texture") then
		setProp(o, "Transparency", 1)
	elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam")
		or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then
		setProp(o, "Enabled", false)
	elseif o:IsA("PostEffect") then
		setProp(o, "Enabled", false)
	end
end

local function fpsBoost(on)
	if on then
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		setProp(Lighting, "GlobalShadows", false)
		setProp(Lighting, "FogEnd", 9e9)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			setProp(terrain, "WaterWaveSize", 0)
			setProp(terrain, "WaterReflectance", 0)
			setProp(terrain, "WaterTransparency", 1)
			setProp(terrain, "Decoration", false)
		end
		for _, o in ipairs(Lighting:GetChildren()) do boostObj(o) end
		local all = workspace:GetDescendants()
		for i, o in ipairs(all) do
			if not S.FpsBoost then return end
			boostObj(o)
			if i % 800 == 0 then task.wait() end
		end
		if setfpscap then pcall(setfpscap, 240) end
		fpsAddConn = workspace.DescendantAdded:Connect(function(o)
			if S.FpsBoost then task.defer(boostObj, o) end
		end)
		notify("Đã bật FPS Boost", 3)
	else
		if fpsAddConn then fpsAddConn:Disconnect() fpsAddConn = nil end
		for i = #fpsChanged, 1, -1 do
			local c = fpsChanged[i]
			if c[1] and c[1].Parent ~= nil or c[1] == Lighting then
				pcall(function() c[1][c[2]] = c[3] end)
			end
		end
		table.clear(fpsChanged)
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
		if setfpscap then pcall(setfpscap, 60) end
	end
end

-- ================== ANTI AFK ==================
local function afkHandler()
	if not S.AntiAFK then return end
	pcall(function()
		local vu = game:GetService("VirtualUser")
		vu:CaptureController()
		vu:ClickButton2(Vector2.new())
	end)
	task.wait(0.1)
	fixTouchControls()
end
local afkConn = lp.Idled:Connect(afkHandler)

local function antiAfk(on)
	-- Tắt luôn bộ đếm AFK của Roblox (nếu executor hỗ trợ)
	if getconnections then
		for _, c in ipairs(getconnections(lp.Idled)) do
			if c.Function ~= afkHandler then
				pcall(function()
					if on then c:Disable() else c:Enable() end
				end)
			end
		end
	end
end

gui.AncestryChanged:Connect(function()
	if not alive() then
		afkConn:Disconnect()
		if S.FpsBoost then S.FpsBoost = false fpsBoost(false) end
		antiAfk(false)
		mouseConn:Disconnect()
		UIS.MouseIconEnabled = true
		jumpConn:Disconnect()
		noclipConn:Disconnect()
		for k, v in pairs(S) do
			if v == true then S[k] = false end
		end
	end
end)

-- ================== REMOTE SPY ==================
local hooked = false
local lastLog = {}
local function startSpy()
	if hooked then return end
	if not hookmetamethod or not getnamecallmethod then
		notify("Executor không hỗ trợ hookmetamethod", 5)
		return
	end
	hooked = true
	local old
	local function handler(self, ...)
		-- God Mode: chặn lệnh "kaiju đánh trúng tôi"
		if S.GodMode and getnamecallmethod() == "FireServer" then
			local okk, isStrike = pcall(function() return self.Name == "KaijuStrikeMe" end)
			if okk and isStrike then return nil end
		end
		if S.LearnSkills and not firingSelf and getnamecallmethod() == "FireServer" then
			local okk, isAction = pcall(function()
				local rem = getRemotes()
				return rem and self.Parent == rem and self.Name:sub(-6) == "Action"
			end)
			if okk and isAction then
				local remote, args = self, table.pack(...)
				task.spawn(pcall, learnCall, remote, args)
			end
		end
		if S.Spy then
			local m = getnamecallmethod()
			if m == "FireServer" or m == "InvokeServer" then
				local remote = self
				local args = table.pack(...)
				task.spawn(function()
					local name = remote:GetFullName()
					local first = tostring(args[1])
					if S.SpyHideAim and (first == "Aim") then return end
					-- chống spam: mỗi remote + lệnh đầu tiên + tham số bool chỉ log 1 lần/0.5s
					local key = name .. "|" .. first .. "|" .. tostring(args[3])
					if lastLog[key] and tick() - lastLog[key] < 0.5 then return end
					lastLog[key] = tick()
					local parts = {}
					for i = 1, args.n do
						local v = args[i]
						local str = typeof(v) == "Instance" and v:GetFullName() or tostring(v)
						parts[i] = typeof(v) .. ":" .. str
					end
					log("[SPY]", m, name, "|", table.concat(parts, ", "))
				end)
			end
		end
		return old(self, ...)
	end
	old = hookmetamethod(game, "__namecall", newcclosure and newcclosure(handler) or handler)
end

-- ================== TẠO TAB ==================
local function Toggle(tab, name, key, extra)
	return tab:CreateToggle({
		Name = name, CurrentValue = S[key],
		Callback = function(v)
			S[key] = v
			if extra then extra(v) end
		end,
	})
end

local function Slider(tab, name, key, min, max, step, suffix)
	return tab:CreateSlider({
		Name = name, Range = {min, max}, Increment = step, CurrentValue = S[key], Suffix = suffix,
		Callback = function(v) S[key] = v end,
	})
end

local function Dropdown(tab, name, key, options)
	return tab:CreateDropdown({
		Name = name, Options = options, CurrentOption = S[key],
		Callback = function(v) S[key] = v end,
	})
end

-- Main
local Main = Window:CreateTab({ Name = "Main" })
Main:CreateSection("Game")
Toggle(Main, "Auto Farm", "AutoFarm")
Toggle(Main, "Auto Abilities", "AutoAbilities")
local skillDD = Main:CreateDropdown({
	Name = "Skills", Options = {"All"}, CurrentOption = {"All"},
	MultipleOptions = true, Search = true, Pinned = {"All"},
	Callback = function(list) selectedSkills = list end,
})
local function refreshSkills(show)
	local list = scanSkills()
	local opts = {"All"}
	for _, n in ipairs(remoteSkillList()) do
		if not table.find(opts, n) then table.insert(opts, n) end
	end
	for _, n in ipairs(list) do
		if not table.find(opts, n) then table.insert(opts, n) end
	end
	skillDD:Refresh(opts, true, true)
	selectedSkills = skillDD:Get()
	if #selectedSkills == 0 then
		skillDD:Set({"All"}, true)
		selectedSkills = {"All"}
	end
	if show then
		notify(#list > 0 and ("Tìm thấy " .. #list .. " skill") or "Không thấy skill trong data game", 4)
	end
end
Main:CreateButton({ Name = "Refresh Skills", Callback = function() refreshSkills(true) end })
onLearned = function() pcall(refreshSkills, false) end
Toggle(Main, "Tự học skill (dùng skill 1 lần)", "LearnSkills", function(on)
	if on then startSpy() end
end)
Main:CreateButton({
	Name = "Xóa skill đã học (mecha này)",
	Callback = function()
		learned[mechName()] = nil
		saveLearned()
		refreshSkills(true)
	end,
})
task.delay(2, function() pcall(refreshSkills, false) end)
Toggle(Main, "Auto Victory", "AutoVictory")
Toggle(Main, "No Cooldown", "NoCooldown")
Toggle(Main, "No Stamina Cost", "NoStamina")
Slider(Main, "Punch Rate", "PunchRate", 1, 30, 1, "/s")
Dropdown(Main, "Punch Method", "PunchMethod", {"Remote", "Button"})
Dropdown(Main, "Punch Type", "PunchType", {"hook", "upper", "slam", "Random"})
Toggle(Main, "God Mode (chặn kaiju đánh)", "GodMode", function(on)
	if on then
		startSpy()
		if not hookmetamethod then notify("Executor không hỗ trợ, God Mode không chạy", 5) end
	end
end)
Toggle(Main, "Kill Aura", "KillAura")
Slider(Main, "Kill Aura Range", "KillAuraRange", 10, 500, 5)
Toggle(Main, "Kill Aura dùng Skill", "AuraSkills")
Main:CreateSection("Config")
Dropdown(Main, "Position", "Position", {"Front", "Behind", "Above"})
Slider(Main, "Distance", "Distance", 0, 30, 0.5)
Slider(Main, "Tween Speed", "TweenSpeed", 10, 300, 10)
Slider(Main, "Range", "Range", 100, 5000, 100)
Dropdown(Main, "Target Mode", "TargetMode", {"Nearest", "Lowest HP", "Highest HP"})
Dropdown(Main, "Victory Menu", "VictoryMenu", {"Continue", "Replay", "Lobby"})

-- Lobby
local Lobby = Window:CreateTab({ Name = "Lobby" })
Lobby:CreateSection("Lobby")
Toggle(Lobby, "Auto Play", "AutoPlay")
Toggle(Lobby, "Auto Roll", "AutoRoll")
Toggle(Lobby, "Auto Equip Best", "AutoEquipBest")

-- Player
local PlayerTab = Window:CreateTab({ Name = "Player" })
PlayerTab:CreateSection("Movement")
Toggle(PlayerTab, "WalkSpeed", "SpeedOn")
Slider(PlayerTab, "Speed", "WalkSpeed", 16, 200, 1)
Toggle(PlayerTab, "JumpPower", "JumpOn")
Slider(PlayerTab, "Jump", "JumpPower", 50, 300, 5)
Toggle(PlayerTab, "Infinite Jump", "InfJump")
Toggle(PlayerTab, "Noclip", "Noclip")
PlayerTab:CreateSection("Khác")
Toggle(PlayerTab, "Ẩn con chuột", "HideMouse", function(on)
	if not on then UIS.MouseIconEnabled = true end
end)
Toggle(PlayerTab, "Giữ nút di chuyển", "FixTouch")
Toggle(PlayerTab, "FPS Boost", "FpsBoost", function(on) fpsBoost(on) end)
Toggle(PlayerTab, "Anti AFK", "AntiAFK", function(on) antiAfk(on) end)

-- Tools
local Tools = Window:CreateTab({ Name = "Tools" })
Tools:CreateSection("Debug")
Tools:CreateParagraph({
	Title = "Tìm nút / Remote",
	Content = "Bấm nút bên dưới, kết quả hiện ở ô Log cuối tab này.",
})
Tools:CreateButton({
	Name = "In tên nút trên màn hình",
	Callback = function()
		log("===== CÁC NÚT =====")
		local pg = lp:FindFirstChild("PlayerGui")
		for _, b in ipairs(pg:GetDescendants()) do
			if b:IsA("GuiButton") and not b:IsDescendantOf(gui) and isShown(b) then
				log(b:GetFullName(), "|", table.concat(buttonTexts(b), " / "))
			end
		end
		notify("Đã in tên nút, xem ô Log bên dưới")
	end,
})
Tools:CreateButton({
	Name = "In tất cả Remote",
	Callback = function()
		log("===== REMOTES =====")
		for _, r in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
			if r:IsA("RemoteEvent") or r:IsA("RemoteFunction") or r:IsA("UnreliableRemoteEvent") then
				log(r.ClassName, r:GetFullName())
			end
		end
		notify("Đã in Remote, xem ô Log bên dưới")
	end,
})
Tools:CreateButton({
	Name = "In data Skills",
	Callback = function()
		log("===== SKILLS =====")
		for _, n in ipairs(scanSkills()) do
			log(n, "<-", skillSource[n])
		end
		notify("Đã in skill, xem ô Log bên dưới")
	end,
})
Tools:CreateButton({
	Name = "In data MVK + mecha",
	Callback = function()
		local function dump(o, depth, maxDepth)
			local attrs = {}
			for k, v in pairs(o:GetAttributes()) do table.insert(attrs, k .. "=" .. tostring(v)) end
			log(string.rep("  ", depth) .. o.Name .. " [" .. o.ClassName .. "]"
				.. (#attrs > 0 and (" {" .. table.concat(attrs, ", ") .. "}") or ""))
			if depth < maxDepth then
				for _, c in ipairs(o:GetChildren()) do dump(c, depth + 1, maxDepth) end
			end
		end
		local mvk = game:GetService("ReplicatedStorage"):FindFirstChild("MVK")
		log("===== MVK =====")
		if mvk then dump(mvk, 0, 2) else log("Không thấy ReplicatedStorage.MVK") end
		local body = myBody()
		log("===== MECHA: " .. mechName() .. " =====")
		if body then dump(body, 0, 1) end
		log("===== SKILL ĐÃ HỌC =====")
		for _, it in ipairs(skillTemplates()) do
			local t = {}
			for i = 1, it.tpl.n do
				local a = it.tpl.args[i] or it.tpl.args[tostring(i)]
				t[i] = a and (a.v ~= nil and tostring(a.v) or a.t) or "nil"
			end
			log(it.name, "<-", it.tpl.remote, "(" .. table.concat(t, ", ") .. ")")
		end
	end,
})
Toggle(Tools, "Spy: ẩn lệnh Aim", "SpyHideAim")
Toggle(Tools, "Remote Spy", "Spy", function(on)
	if on then startSpy() end
end)

-- Ô LOG
Tools:CreateSection("Log")
Tools:CreateButton({
	Name = "Copy Log",
	Callback = function()
		local text = table.concat(logLines, "\n")
		if setclipboard then
			pcall(setclipboard, text)
			notify("Đã copy " .. #logLines .. " dòng log", 3)
		else
			notify("Executor không hỗ trợ copy", 3)
		end
	end,
})
Tools:CreateButton({
	Name = "Xóa Log",
	Callback = function()
		table.clear(logLines)
		if logBox then
			for _, c in ipairs(logBox:GetChildren()) do
				if c:IsA("TextLabel") then c:Destroy() end
			end
		end
	end,
})

do
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 220)
	holder.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	holder.BorderSizePixel = 0
	holder.Parent = Tools.Page
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", holder)
	st.Color = Color3.fromRGB(255, 255, 255)
	st.Transparency = 0.9

	logBox = Instance.new("ScrollingFrame")
	logBox.Size = UDim2.new(1, -12, 1, -12)
	logBox.Position = UDim2.fromOffset(6, 6)
	logBox.BackgroundTransparency = 1
	logBox.BorderSizePixel = 0
	logBox.ScrollBarThickness = 4
	logBox.CanvasSize = UDim2.new()
	logBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
	logBox.Parent = holder
	local layout = Instance.new("UIListLayout", logBox)
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	local n = 0
	logRender = function(line)
		if not logBox.Parent then return end
		n += 1
		local l = Instance.new("TextLabel")
		l.LayoutOrder = n
		l.Size = UDim2.new(1, -6, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.Code
		l.TextSize = 12
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = line:find("[SPY]", 1, true) and Color3.fromRGB(120, 200, 255)
			or line:find("[!]", 1, true) and Color3.fromRGB(236, 190, 80)
			or Color3.fromRGB(220, 220, 220)
		l.Text = line
		l.Parent = logBox
		local labels = {}
		for _, c in ipairs(logBox:GetChildren()) do
			if c:IsA("TextLabel") then table.insert(labels, c) end
		end
		if #labels > LOG_MAX then
			table.sort(labels, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
			labels[1]:Destroy()
		end
		task.defer(function()
			logBox.CanvasPosition = Vector2.new(0, math.max(0, logBox.AbsoluteCanvasSize.Y - logBox.AbsoluteSize.Y))
		end)
	end
	for _, line in ipairs(logLines) do logRender(line) end
end

task.defer(function()
	if S.LearnSkills then startSpy() end
end)
notify("Đã tải xong!", 3)

-- ===== THÊM CHỨC NĂNG CỦA BẠN Ở DƯỚI =====
-- Toggle(Main, "Tên", "TenBien")          (thêm TenBien = false vào bảng S)
-- Slider(Main, "Tên", "TenBien", min, max, step)
-- Dropdown(Main, "Tên", "TenBien", {"A", "B"})
-- Main:CreateButton({ Name = "Tên nút", Callback = function() end })
