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
end)
print("[Uzex] UZEX Hub 2026-12-29.2 | " .. tostring(type(identifyexecutor) == "function" and identifyexecutor() or "?")
.. " | file=" .. tostring(type(writefile) == "function") .. " | getconnections=" .. tostring(type(getconnections) == "function"))
-- Chạy lại script hoặc đóng hub thì bản đang chạy phải dừng hẳn,
-- nếu không hai bản cùng thả câu, cùng bán cá và máy nặng gấp đôi
local Env = type(getgenv) == "function" and getgenv() or _G
if type(Env.UzexStop) == "function" then pcall(Env.UzexStop) end
local Threads, OnStop = setmetatable({ [coroutine.running()] = true }, { __mode = "k" }), {}
local task = table.clone(task)
for _, name in ipairs({ "spawn", "defer", "delay" }) do
local raw = task[name]
task[name] = function(...)
local thread = raw(...)
Threads[thread] = true
return thread
end
end
function Env.UzexStop()
Env.UzexStop = nil
local running = {}
for thread in pairs(Threads) do table.insert(running, thread) end
for _, fn in ipairs(OnStop) do pcall(fn) end
for _, thread in ipairs(running) do
if thread ~= coroutine.running() then pcall(task.cancel, thread) end
end
end
local Library = (function()
local UI = { Language = "English", Flags = {}, NotificationsEnabled = true }
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
local Theme = {
Card = Color3.fromRGB(8, 8, 10),
Field = Color3.fromRGB(38, 38, 42),
Panel = Color3.fromRGB(15, 15, 18),
Line = Color3.fromRGB(62, 62, 68),
Text = Color3.fromRGB(243, 243, 246),
Sub = Color3.fromRGB(172, 172, 180),
Dark = Color3.fromRGB(10, 10, 12),
}
-- ===== Hai ngôn ngữ: tiếng Việt (chữ gốc) = tiếng Anh =====
local EN = {
-- các mục và nhóm
["Trang chủ"] = "Home", ["Câu cá"] = "Fishing", ["Nhiệm vụ"] = "Quests", ["Sự kiện giới hạn"] = "Limited Event",
["Dịch chuyển"] = "Teleport", ["Chuyển server"] = "Server Hop", ["Cửa hàng"] = "Shop", ["Nâng cấp"] = "Upgrade",
["Khác"] = "Misc", ["Cài đặt"] = "Settings", ["Chung"] = "General", ["Giao diện"] = "Interface", ["Di chuyển"] = "Movement",
["Kỹ năng"] = "Skills", ["Bán cá"] = "Sell Fish", ["Cá yêu thích"] = "Favourite Fish", ["Tự động bỏ qua cá"] = "Auto Skip Fish",
["Vị trí"] = "Position", ["Đảo"] = "Islands", ["NPC"] = "NPCs", ["Người chơi"] = "Players", ["Kaitun mồi"] = "Bait Kaitun",
["Chế tạo cần câu"] = "Craft Rod", ["Nâng cấp nhân vật"] = "Character Upgrade", ["Hiển thị"] = "Visuals", ["Mã quà tặng"] = "Gift Codes",
["Menu tiện ích"] = "Utility Menu", ["Giả lập skin"] = "Fake Skin", ["Máy chủ"] = "Server", ["Quyền riêng tư"] = "Privacy",
["Giả lập cần / danh hiệu"] = "Fake Rod / Title", ["Tự vào lại"] = "Auto Rejoin", ["Nhiệm vụ hàng ngày"] = "Daily Quest",
["Nhiệm vụ vé tự động"] = "Auto Ticket Quest", ["Danh sách Server Hop"] = "List Server Hop", ["Thông báo Discord Webhook"] = "Discord Webhook Notifications",
-- trang chủ
["Cấp độ"] = "Level", ["Tiền"] = "Balance", ["Thời gian chơi"] = "Play Time", ["Cần câu"] = "Rod", ["Mồi"] = "Bait",
["Cá đã câu"] = "Fish Caught", ["Vé"] = "Ticket", ["Cá nặng nhất"] = "Heaviest Fish", ["Máu"] = "Base HP",
["Đã chép link mời Discord"] = "Invite link copied to clipboard",
-- câu cá
["Khóa thanh bắt cá"] = "Lock Catch Bar", ["Tự động thả câu"] = "Auto Cast", ["Tự động câu cá Boss"] = "Auto Farm Boss",
["Tự động câu cá Secret Boss"] = "Auto Farm Secret Boss", ["Cách thả câu"] = "Cast Method", ["Độ trễ thả câu"] = "Cast Delay",
["Tự trang bị mồi tốt nhất"] = "Auto Equip Best Bait", ["Tự trang bị mồi"] = "Auto Equip Bait", ["Tự trang bị cần câu"] = "Auto Equip Rod",
["Không tìm thấy mồi trong túi đồ"] = "No bait found in inventory", ["Tự động dùng kỹ năng"] = "Auto Use Skills", ["Chọn kỹ năng"] = "Select Skills",
["Tự động bán cá"] = "Auto Sell Fish", ["Cách bán cá #1"] = "Sell Method #1",
["Không đọc được sức chứa túi cá, phương thức này sẽ bán cá mỗi 60 giây."] = "Could not read fish bag capacity; this method will sell fish every 60 seconds.",
["Chọn chế độ Boss"] = "Select Boss Mode", ["Tự động Enzo"] = "Auto Enzo", ["Tự động Long DiaoHai"] = "Auto Long DiaoHai",
["Tự động chơi mini game"] = "Auto Play Minigame", ["Thời gian về đích (hổ)"] = "Tiger Finish Time", ["giây"] = "s",
["Black Tortoise Bloodline - vùng an toàn"] = "Black Tortoise Bloodline - Safe Band",
["Chọn cá"] = "Select Fish", ["Tự động yêu thích cá đã chọn"] = "Auto Favourite Selected Fish",
["Bỏ qua cá"] = "Skip Fish", ["Cá cần bỏ qua"] = "Fishes to Skip", ["Tự động bỏ qua cá đã chọn"] = "Auto Skip Selected Fish",
["ESP đảo có Sacred Beast"] = "Sacred Beast Island ESP", ["Lưu vị trí"] = "Save Position", ["Đã lưu vị trí!"] = "Position saved!",
["Tự dịch chuyển đến vị trí"] = "Auto Teleport to Position", ["Xóa vị trí"] = "Delete Position", ["Đã xóa vị trí!"] = "Position deleted!",
["Bạn không có vé White Tiger Trial!"] = "You have no White Tiger Trial ticket!",
["Bạn không có vé Wrathful Trial (T1/T2/T3)!"] = "You have no Wrathful Trial ticket (T1/T2/T3)!",
["Mất nút câu cá, đang bật lại"] = "Fishing button lost - restoring",
-- nhiệm vụ, đưa cá
["Tự nhận nhiệm vụ hàng ngày"] = "Auto Claim Daily Quest", ["Tự nhận vé nhiệm vụ"] = "Auto Claim Quest Tickets", ["Chế độ nhiệm vụ"] = "Quest Mode",
["Đưa cá từ 2,000,000 kg trở lên"] = "Give fish at least 2,000,000 kg",
["Dùng con cá đủ nặng đang ở ô đã chọn, không có thì lấy một con từ 2M kg trong túi đồ ra. Mặc định: ô 4."] = "Uses an eligible fish already in the selected slot, or moves a fish of at least 2M kg from the inventory. Default: slot 4.",
["Ô để cá trên hotbar"] = "Hotbar slot for fish", ["Đưa 1 con cá >= 2M kg"] = "Give 1 Fish >= 2M kg", ["Dịch chuyển đến Dump Guy"] = "Teleport to Dump Guy",
["Tự động đưa cá >= 2M kg"] = "Auto Give Fish >= 2M kg", ["Đã tới chỗ Dump Guy."] = "Teleported to Dump Guy.",
["Không tìm thấy Dump Guy."] = "Dump Guy NPC was not found.", ["Không có con cá nào từ 2,000,000 kg."] = "No fish at least 2,000,000 kg found.",
["Tay chưa cầm cá!"] = "Not holding a fish!", ["Không tới được chỗ Dump Guy."] = "Could not reach Dump Guy.",
["Không nói chuyện được với Dump Guy."] = "Could not interact with Dump Guy.", ["Không đưa được cá."] = "Could not give fish.",
["Tự động đưa cá"] = "Auto Give Fish", ["Tự dịch chuyển tới NPC"] = "Auto Teleport to NPC", ["Chọn cá boss"] = "Select Boss Fish",
["Không tìm thấy NPC Noro Derasu."] = "Noro Derasu NPC not found.",
["Không đưa được cá cho Noro Derasu, tạm dừng 60 giây."] = "Could not give the fish to Noro Derasu, pausing for 60 seconds.",
-- dịch chuyển, server
["Chọn đảo"] = "Select Island", ["Dịch chuyển đến đảo"] = "Teleport to Island", ["Chọn NPC"] = "Select NPC", ["Dịch chuyển đến NPC"] = "Teleport to NPC",
["Chọn người chơi"] = "Select Player", ["Dịch chuyển đến người chơi"] = "Teleport to Player", ["Dịch chuyển người chơi"] = "Teleport Player",
["Loại sự kiện"] = "Event Type", ["Mục tiêu thời tiết"] = "Weather Target", ["Tự động hop server sự kiện đã xác nhận"] = "Auto Hop Confirmed Events",
["Làm mới danh sách server"] = "Refresh Server List", ["Nhập Job ID..."] = "Enter Job ID...", ["Vào server theo Job ID"] = "Join Job ID",
["Sao chép Job ID hiện tại"] = "Copy Current Job ID", ["Hãy nhập Job ID hợp lệ."] = "Enter a valid Job ID.", ["Không vào được server này."] = "Could not join this server.",
["Vào lại máy chủ"] = "Rejoin Server", ["Đổi máy chủ ít người"] = "Join Low-Population Server", ["Đổi máy chủ"] = "Change Server",
["Đang tìm máy chủ ít người..."] = "Searching for a low-population server...", ["Đang vào lại máy chủ hiện tại..."] = "Rejoining the current server...",
["Không tìm thấy máy chủ ít người. Đang chuyển đến máy chủ ngẫu nhiên..."] = "No low-population server found. Moving to a random server...",
["Tự vào lại khi mất kết nối"] = "Auto Rejoin on Disconnect", ["Tạm dừng tự vào lại"] = "Auto Rejoin Paused", ["Mất kết nối"] = "Disconnected",
["Đã vào lại quá nhiều lần trong 10 phút. Vui lòng vào lại thủ công."] = "Rejoined too many times in 10 minutes. Please rejoin manually.",
["Đang tự động kết nối lại..."] = "Reconnecting automatically...",
-- cửa hàng
["Mở khóa tất cả cá (rủi ro)"] = "Unlock all fish (Risk)", ["Không tìm thấy dữ liệu Index!"] = "Index folder not found!",
["Mua mồi"] = "Buy Bait", ["Chọn mồi"] = "Select Bait", ["Số lượng mua"] = "Purchase Amount", ["Độ trễ mua (phút)"] = "Purchase Delay (minutes)",
["Tự động mua mồi"] = "Auto Buy Bait", ["Chế tạo mồi"] = "Craft Bait", ["Số lượng chế tạo"] = "Craft Amount", ["Tự động chế tạo mồi"] = "Auto Craft Bait",
["Tự động chế tạo tất cả mồi"] = "Auto Craft All Bait", ["Mồi cần farm"] = "Bait to farm", ["Tất cả"] = "All",
["Cá đánh dấu yêu thích không chế được, sẽ câu con khác"] = "Favorite fish cannot be used for crafting, catching new ones", ["Kaitun mồi (tự farm nguyên liệu + chế)"] = "Bait Kaitun (farm materials + craft)", ["Tự hop server tìm nguyên liệu"] = "Auto Hop Server for Materials", ["Chọn cần câu"] = "Select Rod", ["Tự động chế tạo cần câu"] = "Auto Craft Rod",
-- nâng cấp
["Chọn 2 mục nâng cấp"] = "Select 2 Upgrade Stats", ["Phương thức nâng cấp"] = "Upgrade Method", ["Tự động tái sinh"] = "Auto Rebirth",
["Kiểm tra tài nguyên"] = "Check Resources", ["Tài nguyên"] = "Resources", ["Chỉ được chọn tối đa 2 mục!"] = "You can only select 2 options!",
["Hãy chọn đúng 2 mục nâng cấp!"] = "Please select exactly 2 options!", ["Nâng cấp thành công!"] = "Upgraded successfully!", ["Đã dừng"] = "Stopped",
["Không tìm thấy The Shadow, dịch chuyển thất bại. Vẫn tiếp tục."] = "Could not find The Shadow, teleport failed. Continuing anyway.",
["Không tìm thấy chức năng tái sinh trong game này"] = "Rebirth feature not found in this game",
-- khác
["ESP skill"] = "Skill ESP", ["Chống AFK"] = "Anti-AFK", ["Chống quản trị viên"] = "Anti-Admin", ["Tăng sáng tối đa"] = "Full Bright", ["Tắt sương mù"] = "Disable Fog",
["Chế độ hiệu năng"] = "Performance Mode", ["Bật thông báo"] = "Enable Notifications", ["Thông báo"] = "Notification", ["Đã bật thông báo"] = "Notifications enabled",
["Nhập tất cả mã"] = "Redeem All Codes", ["Mở nâng cấp kỹ năng"] = "Open Skill Upgrade", ["Mở học kỹ năng"] = "Open Skill Learning",
["Mở giao diện trao đổi"] = "Open Trade UI", ["Mở đặc tính"] = "Open Traits", ["Giao diện tiện ích"] = "Utility UI",
["Tên hoặc ID người chơi"] = "Username or User ID", ["Áp dụng skin"] = "Apply Skin", ["Khôi phục skin gốc"] = "Restore Original Skin",
["Giữ skin khi hồi sinh"] = "Keep Skin After Respawn", ["Nhập tên hoặc ID người chơi trước"] = "Enter a username or User ID first",
["Đang tải skin..."] = "Loading skin...", ["Không áp dụng được skin"] = "Could not apply the skin", ["Chưa có nhân vật"] = "No character yet",
["Đã khôi phục skin gốc"] = "Original skin restored", ["Chưa đổi skin nào"] = "No fake skin is active",
["Đã đổi skin (một số bộ phận chưa khớp)"] = "Skin changed (some body parts did not match)",
["Ẩn ID"] = "Hide ID", ["ID giả"] = "Fake ID", ["Số ID giả"] = "Fake ID Number", ["Ẩn tên"] = "Hide Name", ["Tên giả"] = "Fake Name", ["Nội dung tên giả"] = "Fake Name Text",
["Cần giả"] = "Fake Rod", ["Aura cần giả luôn hiện"] = "Always Show Fake Rod Aura", ["Màu Immortal Rod ss1"] = "Immortal Rod ss1 Color",
["Đỏ (R)"] = "Red (R)", ["Xanh lá (G)"] = "Green (G)", ["Xanh dương (B)"] = "Blue (B)", ["Chọn cần giả"] = "Select Fake Rod",
["Danh hiệu giả"] = "Fake Title", ["Chọn danh hiệu giả"] = "Select Fake Title", ["Ẩn guild"] = "Hide Guild",
["Làm mới danh sách cần"] = "Refresh Rod List", ["Làm mới danh sách danh hiệu"] = "Refresh Title List",
-- cài đặt
["Tự chạy script"] = "Auto Execute", ["Phím thu nhỏ giao diện"] = "UI Minimize Key", ["Độ trong suốt giao diện"] = "UI Transparency",
["Tốc độ đi bộ"] = "Walk Speed", ["Tốc độ"] = "Speed", ["Bay"] = "Fly", ["Tốc độ bay"] = "Fly Speed", ["Đi xuyên vật thể"] = "Noclip", ["Nhảy vô hạn"] = "Infinite Jump",
["ESP người chơi"] = "Player ESP", ["Thông báo qua Webhook"] = "Webhook Notifications", ["Đường dẫn Webhook"] = "Webhook URL",
["Báo cáo trạng thái (phút, 0 = tắt)"] = "Status Report (minutes, 0 = off)", ["Thông báo mỗi lần câu được cá"] = "Notify on Every Catch",
["Gửi thử Webhook"] = "Test Webhook", ["Đã lưu URL Webhook."] = "Webhook URL saved.", ["Đây không phải liên kết Discord Webhook."] = "This is not a Discord Webhook URL.",
["Đã gửi tin nhắn thử."] = "Test message sent.", ["Hãy nhập đường dẫn Webhook trước."] = "Set a valid webhook URL first.", ["Không gửi được tin nhắn."] = "Could not send the message.",
-- chữ của giao diện
["Chạy"] = "Run", ["Chọn..."] = "Select...", ["Tìm cá..."] = "Search fish...",
}
-- câu ghép (có tên cá, số...) thì dịch từng đoạn, đoạn dài dịch trước
local PARTS = {
{ "Trạng thái: Tắt", "Status: Off" }, { "Trạng thái: ", "Status: " }, { "Tạm dừng: ", "Paused: " }, { "Chờ thời tiết: ", "Waiting for weather: " },
{ "đang bật Auto Boss Enzo/Long Điếu Hải", "Auto Boss Enzo/Long DiaoHai is on" }, { "đang trong Trial", "in a Trial" },
{ "đang hỏi NPC / chuyển server", "asking the NPC / changing server" }, { "đang đánh boss", "fighting a boss" },
{ "Không đọc được công thức mồi", "Could not read the bait recipe" }, { "Đang tìm server có ", "Looking for a server with " }, { "Đang sang server có ", "Joining a server with " },
{ "Chưa ai báo server có ", "Nobody reported a server with " }, { ", đang thử server khác", ", trying another server" }, { ", chờ server có ", ", waiting for a server with " }, { ", xong sẽ tìm server có ", ", then looking for a server with " }, { "chỗ đang đứng", "current spot" }, { " ở ", " at " },
{ "Đang chế ", "Crafting " }, { "Không thấy cá cắn câu ở ", "No fish is biting at " }, { "Không thấy cá cắn câu", "No fish is biting" }, { ", kiểm tra sức mạnh cần câu", ", check your rod power" }, { ": đủ nguyên liệu, lát nữa chế lại", ": materials ready, crafting again soon" }, { ": game chưa nhận, lát nữa chế lại", ": the game did not accept it, trying again soon" }, { "Đã chế ", "Crafted " }, { ": chưa đủ nguyên liệu, farm thêm (cần mỗi loại ", ": not enough materials, farming more (each needs " }, { " con)", ")" },
{ "Đang farm Nguyên liệu: ", "Farming material: " }, { "Đang farm ", "Farming " }, { "Đang bỏ qua: ", "Skipping: " },
{ "Đã trả nhiệm vụ. Chờ 10:00 rồi tự nhận ", "Quest turned in. Waiting 10:00 before taking " }, { "Chưa nhận được, thử lại sau ", "Not accepted, trying again in " },
{ "Đã nhận ", "Accepted " }, { "Đang hồi, thử lại sau ", "On cooldown, trying again in " }, { "Đang hồi, còn ", "On cooldown, " }, { " giây.", " s." },
{ "Đã trang bị ", "Equipped " }, { " đang ở ", " is at " }, { "Người chơi ", "Player " }, { " không tìm thấy!", " not found!" },
{ " chưa xuất hiện trên bản đồ!", " has not spawned on the map yet!" }, { " chưa có nhân vật!", " has no character spawned!" },
{ "Nâng cấp thất bại: ", "Upgrade failed: " }, { "Không đủ: ", "Not enough: " }, { "Không cầm được cá ở ô ", "Could not hold the fish in slot " }, { "Không cầm được ", "Could not equip " },
{ "Gửi cá cho Noro Derasu chưa thành công (", "Giving the fish to Noro Derasu was not successful (" },
{ "Đã đưa cá: ", "Fish given: " }, { "Không chuyển được ", "Could not move " }, { " lên hotbar", " to hotbar" },
{ "Đã tìm thấy máy chủ có ", "Found a server with " }, { " người chơi! Đang dịch chuyển...", " players! Teleporting..." },
{ "Phát hiện quản trị viên: ", "Admin detected: " }, { " - đang rời máy chủ", " - leaving the server" }, { "Đã sao chép: ", "Copied: " },
{ "Không tìm thấy người chơi: ", "Player not found: " }, { "Đã đổi skin: ", "Skin changed: " }, { "Đã mở khóa ", "Unlocked " }, { " con cá!", " fish!" },
{ "Đã tối ưu ", "Optimized " }, { " vật thể. FPS đã chạm trần (", " objects. FPS is at the cap (" }, { "), máy chỉ mát hơn.", "), so only heat and GPU load drop." },
{ " vật thể. FPS vẫn quanh mức ", " objects. FPS stayed near " }, { ", nghẽn ở CPU hoặc mạng.", ", the limit is the CPU or the network." }, { " vật thể)", " objects)" },
{ "Đã mở ", "Opened " }, { "Đã đóng ", "Closed " }, { "Không tìm thấy ", "Could not find " }, { "Không có dữ liệu danh hiệu: ", "No title data: " }, { "Game vừa đổi, mấy chức năng này tạm nghỉ: ", "The game changed, these features are off for now: " },
{ " cần / skin, ", " rods / skins, " }, { " không có mô hình", " without a model" }, { " danh hiệu", " titles" },
}
table.sort(PARTS, function(a, b) return #a[1] > #b[1] end)
for _, p in ipairs(PARTS) do
p[1], p[2] = p[1]:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"), p[2]:gsub("%%", "%%%%")
end
local function Translate(text)
if UI.Language ~= "English" then return text == "None" and "Không có" or text end -- chữ gốc trong code là tiếng Việt, trừ mỗi "None"
if EN[text] then return EN[text] end
if string.find(text, "[\128-\255]") then -- có dấu tiếng Việt: câu ghép
for _, p in ipairs(PARTS) do text = string.gsub(text, p[1], p[2]) end
end
return text
end
local Texts = setmetatable({}, { __mode = "k" }) -- nhãn -> { source = chữ gốc, shown = chữ đang hiện, prop }
local function Show(o, rec)
rec.shown = Translate(rec.source)
if o[rec.prop] ~= rec.shown then o[rec.prop] = rec.shown end
end
local function Track(o, prop) -- tự dịch, kể cả khi chữ được đổi sau này
local rec = { source = o[prop], prop = prop }
Texts[o] = rec
o:GetPropertyChangedSignal(prop):Connect(function()
if o[prop] == rec.shown then return end
rec.source = o[prop]
Show(o, rec)
end)
Show(o, rec)
end
-- ===== Đồ nghề vẽ giao diện =====
local function New(class, parent, props)
local o = Instance.new(class)
if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
for k, v in pairs(props or {}) do o[k] = v end
o.Parent = parent
return o
end
local function Corner(o, r)
New("UICorner", o, { CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) })
end
local function Stroke(o, transparency, thickness)
return New("UIStroke", o, { Color = WHITE, Transparency = transparency, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
UI.New, UI.Corner, UI.Stroke = New, Corner, Stroke -- thẻ ESP skill vẽ bằng cùng đồ nghề
local function Label(parent, props) -- raw: chữ không cần dịch (số, tên...)
local raw = props.raw
props.raw = nil
props.BackgroundTransparency = 1
props.Font = props.Font or MEDIUM
props.TextSize = props.TextSize or 14
props.TextColor3 = props.TextColor3 or Theme.Text
props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
local l = New("TextLabel", parent, props)
if not raw then Track(l, "Text") end
return l
end
local function Button(parent, props)
props.Text, props.AutoButtonColor = "", false
return New("TextButton", parent, props)
end
local function Ease(time, style, direction) return TweenInfo.new(time, Enum.EasingStyle[style], Enum.EasingDirection[direction or "Out"]) end
local FAST, GLIDE, BOUNCE, LEAVE = Ease(0.15, "Quad"), Ease(0.34, "Quint"), Ease(0.24, "Back"), Ease(0.15, "Quad", "In")
local CALM = false -- máy đang bật "giảm chuyển động" thì đổi ngay, không chạy hiệu ứng
pcall(function() CALM = game:GetService("GuiService").ReducedMotionEnabled end)
local function Tween(o, props, info)
if not CALM then TweenService:Create(o, info or FAST, props):Play() return end
for k, v in pairs(props) do o[k] = v end
end
-- Chất kim loại lấy từ logo, dành cho tên hub
local function Steps(class, list) -- { vị trí, giá trị, vị trí, giá trị... }
local keys, key = {}, class == ColorSequence and ColorSequenceKeypoint or NumberSequenceKeypoint
for i = 1, #list, 2 do
local v = list[i + 1]
keys[#keys + 1] = key.new(list[i], class == ColorSequence and Color3.fromRGB(v, v, math.min(v + 3, 255)) or v)
end
return class.new(keys)
end
local CHROME = Steps(ColorSequence, { 0, 252, 0.49, 224, 0.51, 186, 1, 238 }) -- hai mặt vát như lưỡi thép trong logo
local function Metal(o, rotation) return New("UIGradient", o, { Color = CHROME, Rotation = rotation }) end
local function Rim(o, top, bottom, thickness) -- viền kính: mép trên bắt sáng, mép dưới chìm
New("UIGradient", Stroke(o, 0, thickness), { Rotation = 90, Transparency = NumberSequence.new(top, bottom) })
end
local Glasses = {}
local Opacity = 0.7
local function Glass(o, k) -- nền kính: chỉ là nền trong suốt nên không nặng máy
Glasses[o] = k
o.BackgroundTransparency = math.clamp(1 - Opacity * k, 0, 1)
end
local MOUSE = UserInputService.MouseEnabled
local function Hover(o, target, prop, on, off) -- chỉ khi có chuột, điện thoại thì khỏi tốn
if not MOUSE then return end
o.MouseEnter:Connect(function() Tween(target, { [prop] = on }) end)
o.MouseLeave:Connect(function() Tween(target, { [prop] = off }) end)
end
local function TextWidth(text, size, font)
local ok, s = pcall(function() return TextService:GetTextSize(text, size, font, Vector2.new(2000, 100)) end)
return ok and s.X or (utf8.len(text) or #text) * size * 0.6
end
-- Logo, icon (bộ Lucide, giấy phép ISC), dấu sao và bóng nằm chung trong một ảnh nhỏ
local ART_FILE = "uzex_ui_1.png"
local ART_B64 = [[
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
]]
local ART
pcall(function()
if not isfile(ART_FILE) then
local chars, codes, out = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", {}, {}
for i = 1, #chars do codes[string.byte(chars, i)] = i - 1 end
local data = ART_B64:gsub("%s", "")
for i = 1, #data, 4 do
local a, b, c, d = string.byte(data, i, i + 3)
local v = codes[a] * 262144 + codes[b] * 4096 + (codes[c] or 0) * 64 + (codes[d] or 0)
out[#out + 1] = string.char(v // 65536, v // 256 % 256, v % 256):sub(1, codes[d] and 3 or codes[c] and 2 or 1)
end
writefile(ART_FILE, table.concat(out))
end
ART = getcustomasset(ART_FILE)
end)
if ART == "" then ART = nil end
local CELLS = {}
for i, name in ipairs(string.split("house,fishing-hook,scroll-text,gift,map-pin,server,shopping-bag,chevrons-up,swords,layout-grid,settings,medal,coins,timer,fishing-rod,gem,flask-conical,worm,fish,ticket,dices,weight,heart,minus,x,check,triangle-alert,circle-x,info,search", ",")) do CELLS[name] = i - 1 end
local function Art(parent, x, y, w, h, props) -- một mẩu của ảnh; executor không hỗ trợ ảnh thì để trống
props.Image, props.BackgroundTransparency = ART or "", 1
props.ImageRectOffset, props.ImageRectSize = Vector2.new(x, y), Vector2.new(w, h)
return New("ImageLabel", parent, props)
end
local function Icon(parent, name, size, props)
local i = CELLS[name]
props.AnchorPoint, props.Size = props.AnchorPoint or Vector2.new(0, 0.5), UDim2.fromOffset(size, size)
return Art(parent, i % 6 * 48, i // 6 * 48, 48, 48, props)
end
local function Logo(parent, size, props)
props.Size = UDim2.fromOffset(size, size)
return Art(parent, 0, 240, 144, 144, props)
end
local function Shadow(o, k) -- bóng mềm, bên trong rỗng nên kính vẫn trong
Art(o, 148, 340, 92, 92, {
ImageColor3 = BLACK, ImageTransparency = 0.3, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(44, 44, 48, 48), SliceScale = k, ZIndex = 0,
Position = UDim2.fromOffset(-24 * k, -24 * k), Size = UDim2.new(1, 48 * k, 1, 48 * k),
})
end
local function Star(parent, props) return Art(parent, 248, 244, 32, 32, props) end
local function Chevron(parent, x, color)
local c = New("Frame", parent, {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, x, 0.5, 0),
Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1,
})
for _, s in ipairs({ { 4.2, 45 }, { 9.8, -45 } }) do
Corner(New("Frame", c, {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(s[1], 6.3),
Size = UDim2.fromOffset(8, 2), Rotation = s[2], BackgroundColor3 = color,
}), 1)
end
return c
end
local Gui
local function View() -- vùng vẽ được của giao diện, đã trừ tai thỏ của điện thoại
if Gui.AbsoluteSize.X > 0 then return Gui.AbsoluteSize end
local cam = workspace.CurrentCamera
return cam and cam.ViewportSize or Vector2.new(1280, 720)
end
-- Kéo bằng chuột hoặc ngón tay. Mỗi ngón chỉ điều khiển đúng cái nó chạm vào,
-- nên vừa giữ cần di chuyển vừa chỉnh menu không bị nhảy
local Conns, Drags = {}, {}
local function OnDrag(handle, start, move, stop)
handle.InputBegan:Connect(function(i)
local touch = i.UserInputType == Enum.UserInputType.Touch
if not touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local key = touch and i or "mouse"
Drags[key] = move
start(i.Position, touch)
local c
local function Check()
local state = i.UserInputState
if state ~= Enum.UserInputState.End and state ~= Enum.UserInputState.Cancel then return end
c:Disconnect()
if Drags[key] == move then Drags[key] = nil end
if stop then stop(i.Position, state == Enum.UserInputState.Cancel) end
end
c = i.Changed:Connect(Check)
Check() -- máy đang giật thì có khi ngón tay đã nhấc lên trước khi chạy tới đây
end)
end
local function MoveTo(o, x, y) -- luôn chừa một phần trong màn hình, không kéo mất được
local v, s, a = View(), o.AbsoluteSize, o.AnchorPoint
x = math.clamp(x, 60 - s.X * (1 - a.X), v.X - 60 + s.X * a.X)
y = math.clamp(y, s.Y * a.Y, v.Y - 40 + s.Y * a.Y)
o.Position = UDim2.fromOffset(x, y)
end
local function PosOf(o)
local p, v = o.Position, View()
return p.X.Scale * v.X + p.X.Offset, p.Y.Scale * v.Y + p.Y.Offset
end
local function GuiParent()
local ok, ui = pcall(function()
local ui = gethui and gethui() or game:GetService("CoreGui")
local probe = Instance.new("Folder") -- có executor không cho đặt gì vào đây
probe.Parent = ui
probe:Destroy()
return ui
end)
return ok and ui or Players.LocalPlayer:WaitForChild("PlayerGui")
end
function UI:SetLanguage(language)
self.Language = language == "English" and "English" or "Tiếng Việt"
for o, rec in pairs(Texts) do Show(o, rec) end
if self.Current then self.Current:Layout() end
end
function UI:Notify(o)
if self.Current and self.NotificationsEnabled then self.Current:Notify(o) end
end
function UI.Covers(p) -- menu hoặc viên thuốc có đang che điểm này không
for _, o in ipairs(Gui and Gui:GetChildren() or {}) do
local a, s = o.AbsolutePosition, o.AbsoluteSize
if o.Visible and (o.Active or o:IsA("GuiButton")) and o ~= UI.Blank and p.X >= a.X and p.Y >= a.Y and p.X <= a.X + s.X and p.Y <= a.Y + s.Y then return true end
end
return false
end
-- ===== Cửa sổ =====
function UI:CreateWindow(opts)
Opacity = math.clamp(1 - opts.Transparency, 0.05, 1)
local parent = GuiParent()
local old = parent:FindFirstChild(opts.Name)
if old then old:Destroy() end
Gui = New("ScreenGui", parent, {
Name = opts.Name, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
})
UI.Blank = Button(Gui, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(4, 4), BackgroundTransparency = 1 }) -- chỗ trống ở góc để chống AFK chạm vào
local Main = New("Frame", Gui, { Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, Active = true })
Corner(Main, 18)
Glass(Main, 1.1)
New("UIGradient", Main, { Rotation = 90, Color = Steps(ColorSequence, { 0, 38, 0.25, 22, 1, 13 }) })
Rim(Main, 0.4, 0.88)
Shadow(Main, 1)
local Scale = New("UIScale", Main)
-- cột trái: logo (màn hình cao) và khung danh sách mục; mục đang mở có ô trắng trượt theo
local Brand = New("Frame", Main, { Position = UDim2.fromOffset(18, 8), Size = UDim2.fromOffset(140, 40), BackgroundTransparency = 1 })
Logo(Brand, 36, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -2, 0.5, 0) })
Metal(Label(Brand, { Text = opts.Name, raw = true, Font = BOLD, TextSize = 16, TextColor3 = WHITE, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -42, 1, 0) }), 75)
local Side = New("ScrollingFrame", Main, {
BackgroundColor3 = BLACK, ScrollBarThickness = 2, ScrollBarImageColor3 = WHITE, ScrollBarImageTransparency = 0.7,
ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(),
})
Corner(Side, 12)
Glass(Side, 0.45)
local Plate = New("Frame", Side, { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE })
Corner(Plate, 9)
-- cột phải: tên mục, nút thu nhỏ / đóng, nội dung
local Top = New("Frame", Main, { BackgroundTransparency = 1 })
local TabName = Label(Top, {
Text = "", Font = BOLD, TextSize = 18, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(16, 1), Size = UDim2.new(1, -110, 1, 0),
})
local Edge = New("Frame", Top, { Position = UDim2.new(0, 12, 1, -1), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1 })
local Content = New("Frame", Main, { BackgroundTransparency = 1, ClipsDescendants = true })
local Fade = New("Frame", Main, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 100, Visible = false })
Corner(Fade, 18)
local Window = { Visible = true, Key = opts.Key }
local fits, toggles = {}, {} -- hàm xếp lại hàng khi cửa sổ đổi cỡ; các nút bật/tắt
UI.Current = Window
local W, H, rowW, moved = 0, 0, 0, false
local touch = UserInputService.TouchEnabled
local ROW = touch and 38 or 36 -- ngón tay cần hàng cao hơn chuột
local function FitScale()
local v = View()
return math.clamp(math.min(v.X * 0.96 / W, (v.Y - 64) / H), 0.5, 1)
end
local function TopButton(icon, text, x, color, press)
local b = Button(Top, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 1), Size = UDim2.fromOffset(32, 28), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92 })
Corner(b, 9)
if ART then
Icon(b, icon, 15, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Theme.Text })
else
Label(b, { Text = text, raw = true, Font = BOLD, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1) })
end
if MOUSE then
b.MouseEnter:Connect(function() Tween(b, { BackgroundColor3 = color, BackgroundTransparency = 0 }) end)
b.MouseLeave:Connect(function() Tween(b, { BackgroundColor3 = WHITE, BackgroundTransparency = 0.92 }) end)
end
b.MouseButton1Click:Connect(press)
end
do
local x, y, from
OnDrag(Top, function(p) from = p x, y = PosOf(Main) end, function(p)
moved = true
MoveTo(Main, x + p.X - from.X, y + p.Y - from.Y)
end)
end
function Window:Layout()
local v = View()
W, H = math.clamp(math.floor(v.X * 0.7), 460, 680), math.clamp(math.floor(v.Y - 64), 290, 450)
local tall = H >= 400 -- màn hình thấp thì bỏ logo ở cột trái, nhường chỗ cho danh sách mục
local side, top, first = W >= 600 and 166 or 146, tall and 48 or 42, tall and 54 or 9
rowW = W - side - 26
Main.Size = UDim2.fromOffset(W, H)
Brand.Visible = tall
Side.Position, Side.Size = UDim2.fromOffset(9, first), UDim2.new(0, side - 9, 1, -first - 9)
Top.Position, Top.Size = UDim2.fromOffset(side + 1, 0), UDim2.new(1, -side - 1, 0, top)
Content.Position, Content.Size = UDim2.fromOffset(side + 1, top), UDim2.new(1, -side - 6, 1, -top - 6)
if Main.Visible and not Fade.Visible then Scale.Scale = FitScale() end
if moved then
MoveTo(Main, PosOf(Main))
else
Main.Position = UDim2.new(0.5, 0, 0, math.max(v.Y / 2, 57 + H * FitScale() / 2)) -- nằm dưới viên thuốc, không bị che
end
for _, fit in ipairs(fits) do fit() end
end
local function Fit(fn)
table.insert(fits, fn)
fn()
end
-- ===== Thông báo =====
local Notes = New("Frame", Gui, { AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(268, 300), BackgroundTransparency = 1 })
Fit(function() -- điện thoại thì nằm phía trên nút nhảy, không che nó
local v = View()
Notes.Position = UDim2.new(1, -14, 1, not touch and -14 or math.min(v.X, v.Y) <= 500 and -100 or -220)
end)
New("UIListLayout", Notes, {
Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right,
SortOrder = Enum.SortOrder.LayoutOrder,
})
local KINDS = {
error = { "circle-x", Color3.fromRGB(240, 100, 100) }, warning = { "triangle-alert", Color3.fromRGB(240, 196, 88) },
success = { "check", Color3.fromRGB(118, 214, 132) }, info = { "info", Theme.Text },
}
local notes, noteN = {}, 0
function Window:Notify(o)
local title, content = tostring(o.Title or "Thông báo"), tostring(o.Content or "")
local key, hold = title .. "\n" .. content, o.Duration or 3
for _, n in ipairs(notes) do
if n.key == key then n.till = os.clock() + hold return end -- đang hiện sẵn thì chỉ giữ lâu thêm
end
noteN = noteN + 1
local kind = KINDS[o.Type] or KINDS.info
local slot = New("Frame", Notes, { BackgroundTransparency = 1, LayoutOrder = noteN })
local card = New("Frame", slot, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(24, 0), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 1 })
Corner(card, 12)
local edge = Stroke(card, 1)
local icon = Icon(card, kind[1], 18, { AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(12, 11), ImageColor3 = kind[2], ImageTransparency = 1 })
local head = Label(card, {
Text = title, Font = BOLD, Position = UDim2.fromOffset(40, 9), Size = UDim2.new(1, -52, 0, 16), TextTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
})
local text = Label(card, {
Text = content, TextSize = 13, TextColor3 = Theme.Sub, Position = UDim2.fromOffset(40, 28), Size = UDim2.new(1, -52, 1, -36),
TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 1,
})
local ok, size = pcall(function() return TextService:GetTextSize(text.Text, 13, MEDIUM, Vector2.new(214, 1000)) end)
slot.Size = UDim2.fromOffset(268, 40 + math.max(13, ok and size.Y or 28))
local function Fading(on)
local t = on and 0 or 1
Tween(card, { Position = UDim2.fromOffset(on and 0 or 24, 0), BackgroundTransparency = t }, GLIDE)
Tween(edge, { Transparency = on and 0.82 or 1 })
Tween(icon, { ImageTransparency = t })
Tween(head, { TextTransparency = t })
Tween(text, { TextTransparency = t })
end
Fading(true)
local note = { key = key, till = os.clock() + hold, tall = slot.Size.Y.Offset + 7 }
table.insert(notes, note)
local room = View().Y + Notes.Position.Y.Offset
for i = #notes, 1, -1 do -- nhiều quá hoặc hết chỗ thì bỏ cái cũ
room = room - notes[i].tall
if i < #notes and (room < 0 or #notes - i >= (touch and 3 or 4)) then notes[i].till = 0 end
end
task.spawn(function()
while os.clock() < note.till do task.wait(0.1) end
local at = table.find(notes, note)
if at then table.remove(notes, at) end
Fading(false)
task.wait(0.25)
slot:Destroy()
end)
end
-- ===== Đóng / mở =====
local flip = 0
function Window:Toggle(v)
if v == nil then v = not self.Visible end
if v == self.Visible or self.Destroyed then return end
self.Visible = v
Tween(self.Arrow, { Rotation = v and 180 or 0 }, BOUNCE)
flip = flip + 1
local id = flip
self.CloseList()
Main.Visible, Fade.Visible = true, true
if v then
Scale.Scale, Fade.BackgroundTransparency = 0.9 * FitScale(), 0.35
Tween(Scale, { Scale = FitScale() }, GLIDE)
Tween(Fade, { BackgroundTransparency = 1 }, GLIDE)
else
Tween(Scale, { Scale = 0.92 * FitScale() }, LEAVE)
Tween(Fade, { BackgroundTransparency = 0.35 }, LEAVE)
end
task.delay(v and 0.34 or 0.15, function()
if flip ~= id or self.Destroyed then return end
Main.Visible, Fade.Visible, Fade.BackgroundTransparency = v, false, 1
end)
end
function Window:Destroy() -- tắt mọi nút đang bật (trả lại ánh sáng, tốc độ, bay...) rồi gỡ menu
if self.Destroyed then return end
self.Destroyed = true
for _, t in ipairs(toggles) do
if t.on() then task.spawn(t.run, false) end
end
for _, c in ipairs(Conns) do c:Disconnect() end
table.clear(Conns)
table.clear(Glasses)
UI.Current = nil
Gui:Destroy()
end
function Window:SetTransparency(v)
Opacity = math.clamp(1 - v, 0.05, 1)
for o, k in pairs(Glasses) do Glass(o, k) end
end
TopButton("minus", "–", -48, Color3.fromRGB(72, 72, 80), function() Window:Toggle(false) end)
TopButton("x", "×", -10, Color3.fromRGB(214, 66, 76), opts.OnClose)
table.insert(Conns, UserInputService.InputChanged:Connect(function(i)
local move = Drags[i.UserInputType == Enum.UserInputType.Touch and i or i.UserInputType == Enum.UserInputType.MouseMovement and "mouse" or 0]
if move then move(i.Position) end
end))
table.insert(Conns, UserInputService.InputBegan:Connect(function(i, typing)
if not typing and i.KeyCode == Window.Key and i.KeyCode ~= Enum.KeyCode.Unknown then Window:Toggle() end
end))
-- ===== Viên thuốc đóng / mở menu ở trên cùng =====
do
local pill = Button(Gui, {
AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(330, 40), Position = UDim2.new(0.5, 0, 0, 12), BackgroundColor3 = WHITE,
})
Corner(pill)
Glass(pill, 1.15)
local dark, light = Color3.fromRGB(38, 38, 44), Color3.fromRGB(56, 56, 62)
New("UIGradient", pill, { Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, light), ColorSequenceKeypoint.new(0.5, dark), ColorSequenceKeypoint.new(1, light),
}) })
New("UIGradient", Stroke(pill, 0, 1.5), { Transparency = Steps(NumberSequence, { 0, 0.25, 0.5, 0.7, 1, 0.25 }) })
if ART then Corner(Art(pill, 148, 240, 96, 96, { Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0) }), 7) end
Label(pill, { Text = opts.Name, raw = true, Font = BOLD, TextSize = 15, TextColor3 = WHITE, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(0, 110, 1, 0) })
local stat = Label(pill, {
Text = "-- fps · --ms", raw = true, TextSize = 13, TextColor3 = Color3.fromRGB(214, 214, 221),
TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0, 0), Size = UDim2.new(0, 130, 1, 0),
})
Window.Arrow = Chevron(pill, -22, Color3.fromRGB(210, 210, 215))
Window.Arrow.Rotation = 180
local frames, last = 0, os.clock()
table.insert(Conns, game:GetService("RunService").RenderStepped:Connect(function()
frames = frames + 1
local now = os.clock()
if now - last < 0.5 then return end
local ok, ping = pcall(function() return math.floor(Players.LocalPlayer:GetNetworkPing() * 1000 + 0.5) end)
stat.Text = math.floor(frames / (now - last) + 0.5) .. " fps · " .. (ok and ping or 0) .. "ms"
frames, last = 0, now
end))
local size = New("UIScale", pill)
local x, y, from, at, dragged, flipAt = 0, 0, nil, 0, false, 0
OnDrag(pill, function(p)
from, at, dragged = p, os.clock(), false
x, y = PosOf(pill)
Tween(size, { Scale = 0.96 })
end, function(p)
local d = p - from
if not dragged and d.Magnitude < 10 then return end
dragged = true
MoveTo(pill, x + d.X, y + d.Y)
end, function(_, cancelled)
Tween(size, { Scale = 1 }, BOUNCE)
if cancelled or dragged or os.clock() - at > 0.5 or os.clock() - flipAt < 0.3 then return end
flipAt = os.clock()
Window:Toggle()
end)
Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() -- xoay máy, đổi cỡ cửa sổ game
Window.CloseList()
Window:Layout()
if pill.Position.X.Scale == 0 then MoveTo(pill, PosOf(pill)) end
end)
end
-- ===== Bảng chọn, dùng chung cho mọi ô chọn =====
local OpenList
do
local LINE = touch and 34 or 30
local STEP, PANEL_W = LINE + 2, 210
local list, back, panel, size, scroll, search, finder, filling
local lines = {}
local function Mark(l) -- mục đang chọn có vạch kim loại nhỏ ở mép trái
local on = list.has(l.value)
if on and not l.bar then
l.bar = New("Frame", l.button, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -14, 0.5, 0), Size = UDim2.fromOffset(3, 18), BackgroundColor3 = WHITE })
Corner(l.bar)
end
if l.bar then l.bar.Visible = on end
l.button.TextColor3 = on and WHITE or Theme.Sub
end
local function Matches(v)
local word = string.lower((search.Text:gsub("^%s+", ""):gsub("%s+$", "")))
return word == "" or string.find(string.lower(tostring(v)), word, 1, true) ~= nil
end
local function Fill() -- mấy trăm con cá thì mỗi khung hình vẽ một ít, mở ra không bị khựng
local options, mine = list.options(), {}
filling = mine
for i, v in ipairs(options) do
local l = lines[i]
if not l then
l = { button = New("TextButton", scroll, {
Size = UDim2.new(1, -5, 0, LINE), BackgroundColor3 = WHITE, BackgroundTransparency = 1, AutoButtonColor = false, LayoutOrder = i,
Font = MEDIUM, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}) }
Corner(l.button, 8)
New("UIPadding", l.button, { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 8) })
Hover(l.button, l.button, "BackgroundTransparency", 0.93, 1)
l.button.MouseButton1Click:Connect(function()
local now = list
if not now then return end
if not now.multi then Window.CloseList() end
now.pick(l.value)
if list == now then Mark(l) end
end)
lines[i] = l
end
l.value, l.button.Text, l.button.Visible = v, Translate(tostring(v)), Matches(v)
Mark(l)
if i % 40 == 0 then
task.wait()
if filling ~= mine then return end
end
end
for i = #options + 1, #lines do lines[i].value, lines[i].button.Visible = nil, false end
end
function Window.CloseList()
if not list then return end
Tween(list.arrow, { Rotation = 0 }, BOUNCE)
Tween(list.edge, { Transparency = 0.86 })
list, filling = nil, nil
back.Visible, panel.Visible = false, false
end
function Window.ListChanged(l) -- danh sách đang mở mà đổi thì vẽ lại
if list and list == l then task.spawn(Fill) end
end
local function Build()
back = Button(Main, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 49, Visible = false })
back.MouseButton1Click:Connect(Window.CloseList)
panel = New("Frame", Main, { AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Theme.Panel, ZIndex = 50, Visible = false, Active = true })
Corner(panel, 13)
Rim(panel, 0.62, 0.88)
Shadow(panel, 0.8)
size = New("UIScale", panel)
finder = New("Frame", panel, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, LINE), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92 })
Corner(finder, 8)
Icon(finder, "search", 14, { Position = UDim2.new(0, 10, 0.5, 0), ImageColor3 = Theme.Sub })
search = New("TextBox", finder, {
Position = UDim2.fromOffset(ART and 32 or 10, 0), Size = UDim2.new(1, ART and -40 or -20, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Tìm cá...",
PlaceholderColor3 = Theme.Sub, TextColor3 = Theme.Text, TextSize = 14, Font = MEDIUM, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
})
Track(search, "PlaceholderText")
scroll = New("ScrollingFrame", panel, {
BackgroundTransparency = 1, ScrollBarThickness = 2, ScrollBarImageColor3 = WHITE, ScrollBarImageTransparency = 0.6,
ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
New("UIListLayout", scroll, { Padding = UDim.new(0, STEP - LINE), SortOrder = Enum.SortOrder.LayoutOrder })
search:GetPropertyChangedSignal("Text"):Connect(function()
if not list then return end
for _, l in ipairs(lines) do
if l.value ~= nil then l.button.Visible = Matches(l.value) end
end
scroll.CanvasPosition = Vector2.zero
end)
end
function OpenList(l) -- l = { box, edge, arrow, options, has, pick, multi, search }
if not back then Build() end
Window.CloseList()
search.Text = ""
list = l
finder.Visible = l.search == true
local head, sc = l.search and LINE + 4 or 0, Scale.Scale
local at, main = l.box.AbsolutePosition, Main.AbsolutePosition
local top = (at.Y - main.Y) / sc
local bottom, right = top + l.box.AbsoluteSize.Y / sc, (at.X - main.X + l.box.AbsoluteSize.X) / sc
local below, above = H - bottom - 12, top - 12
local want = math.max(1, math.min(#l.options(), 6)) * STEP + 10 + head
local up = want > below and above > below -- bên dưới không đủ chỗ thì mở lên trên
panel.AnchorPoint = Vector2.new(1, up and 1 or 0)
panel.Position = UDim2.fromOffset(math.max(right, PANEL_W + 6), up and top - 6 or bottom + 6)
panel.Size = UDim2.fromOffset(PANEL_W, math.min(want, up and above or below))
scroll.Position, scroll.Size = UDim2.fromOffset(6, 6 + head), UDim2.new(1, -9, 1, -12 - head)
scroll.CanvasPosition = Vector2.zero
size.Scale = 0.92
back.Visible, panel.Visible = true, true
Tween(size, { Scale = 1 }, GLIDE)
Tween(l.arrow, { Rotation = 180 }, BOUNCE)
Tween(l.edge, { Transparency = 0.45 })
task.spawn(Fill)
end
end
-- ===== Các mục =====
local tabN, TAB = 0, 32
function Window:CreateTab(name, icon)
local Tab = {}
tabN = tabN + 1
local mid = 5 + (tabN - 0.5) * TAB
Side.CanvasSize = UDim2.fromOffset(0, 10 + tabN * TAB)
local button = Button(Side, { Position = UDim2.fromOffset(5, mid - TAB / 2), Size = UDim2.new(1, -10, 0, TAB), BackgroundTransparency = 1, ZIndex = 2 })
local mark = icon and ART and Icon(button, icon, 16, { Position = UDim2.new(0, 8, 0.5, 0), ImageColor3 = Theme.Sub })
local title = Label(button, {
Text = name, TextColor3 = Theme.Sub, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(mark and 31 or 10, 0), Size = UDim2.new(1, mark and -33 or -13, 1, 0),
})
local function Tint(color)
Tween(title, { TextColor3 = color })
if mark then Tween(mark, { ImageColor3 = color }) end
end
local Page = New("ScrollingFrame", Content, {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ScrollBarThickness = 2, ScrollBarImageColor3 = WHITE,
ScrollBarImageTransparency = 0.7, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
New("UIListLayout", Page, { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder })
New("UIPadding", Page, {
PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 9),
})
local function Scrolled() Edge.BackgroundTransparency = Page.CanvasPosition.Y > 4 and 0.88 or 1 end -- cuộn xuống thì hiện vạch ngăn dưới tên mục
Page:GetPropertyChangedSignal("CanvasPosition"):Connect(Scrolled)
function Tab.Shown() return Window.Visible and Page.Visible and not Window.Destroyed end
local function Active(on)
Page.Visible = on
title.Font = on and BOLD or MEDIUM
Tint(on and Theme.Dark or Theme.Sub)
end
function Tab.Select()
if Window.Tab == Tab then return end
Window.CloseList()
if Window.Tab then
Window.Tab.Active(false)
local far = math.abs(mid - Plate.Position.Y.Offset) -- ô trắng trượt tới mục mới, đi càng xa càng dãn ra
Plate.Size = UDim2.new(1, -10 - math.min(far * 0.05, 8), 0, TAB - 2 + math.min(far * 0.3, 24))
Tween(Plate, { Position = UDim2.new(0.5, 0, 0, mid), Size = UDim2.new(1, -10, 0, TAB - 2) }, GLIDE)
else
Plate.Position, Plate.Size = UDim2.new(0.5, 0, 0, mid), UDim2.new(1, -10, 0, TAB - 2)
end
Window.Tab = Tab
Active(true)
TabName.Text = name
Scrolled()
Page.Position = UDim2.fromOffset(14, 0)
Tween(Page, { Position = UDim2.new() }, GLIDE)
-- kéo danh sách mục cho nút vừa chọn nằm trọn trong khung
local y, h = Side.CanvasPosition.Y, Side.AbsoluteSize.Y / Scale.Scale
if mid - TAB < y then y = mid - TAB elseif mid + TAB > y + h then y = mid + TAB - h end
Tween(Side, { CanvasPosition = Vector2.new(0, math.max(0, y)) }, GLIDE)
end
Tab.Active = Active
button.MouseButton1Click:Connect(Tab.Select)
if MOUSE then
button.MouseEnter:Connect(function() if Window.Tab ~= Tab then Tint(WHITE) end end)
button.MouseLeave:Connect(function() if Window.Tab ~= Tab then Tint(Theme.Sub) end end)
end
if not Window.Tab then Tab.Select() end
-- mỗi nhóm là một khung khắc chìm vào kính, các hàng cách nhau bằng một vạch mảnh
local order, card, rows = 0, nil, 0
local function Put(o)
order = order + 1
o.LayoutOrder = order
return o
end
local function Card(where, props)
props.BackgroundColor3 = Theme.Card
local c = New("Frame", where, props)
Corner(c, 12)
Glass(c, 0.72)
Rim(c, 0.95, 0.86)
return c
end
local function Row(height, press)
if not card then
card, rows = Put(Card(Page, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })), 0
New("UIListLayout", card, { SortOrder = Enum.SortOrder.LayoutOrder })
end
rows = rows + 1
local r = press and Button(card, {}) or New("Frame", card)
r.Size, r.BackgroundColor3, r.BackgroundTransparency, r.LayoutOrder = UDim2.new(1, 0, 0, height), WHITE, 1, rows
if rows > 1 then
New("Frame", r, { Position = UDim2.fromOffset(13, 0), Size = UDim2.new(1, -26, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.93 })
end
if press then
Corner(r, 12)
Hover(r, r, "BackgroundTransparency", 0.95, 1)
r.MouseButton1Click:Connect(function() -- nháy nhẹ cả hàng cho biết đã bấm trúng
r.BackgroundTransparency = 0.88
Tween(r, { BackgroundTransparency = 1 }, Ease(0.4, "Quad"))
end)
end
return r
end
local function Name(r, text, right) -- tên dài quá thì tự xuống dòng
return Label(r, {
Text = text, Position = UDim2.fromOffset(13, 0), Size = UDim2.new(1, -right - 26, 1, 0), TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd,
})
end
local function Field(class, r, width, props) -- ô bấm / ô nhập ở bên phải hàng
props.AnchorPoint, props.Position = Vector2.new(1, 0.5), UDim2.new(1, -10, 0.5, 0)
props.BackgroundColor3, props.BackgroundTransparency = WHITE, 0.92
local f = New(class, r, props)
Corner(f, 9)
local edge = Stroke(f, 0.86)
Fit(function() f.Size = UDim2.fromOffset(math.min(width, math.floor(rowW * 0.46)), 27) end)
return f, edge
end
local function Element(o, el)
if o.Flag then UI.Flags[o.Flag] = el end
return el
end
local function Run(fn, ...)
if fn then task.spawn(fn, ...) end
end
function Tab:CreateSection(text)
card = nil
if text == name then return end -- trùng tên mục thì khỏi lặp lại
local head = Put(New("Frame", Page, { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }))
if ART then Star(head, { Position = UDim2.fromOffset(2, 8), Size = UDim2.fromOffset(10, 10), ImageColor3 = Color3.fromRGB(206, 206, 214) }) end
Label(head, { Text = text, Font = BOLD, TextSize = 13, TextColor3 = Theme.Sub, Position = UDim2.fromOffset(ART and 17 or 2, 2), Size = UDim2.new(1, -20, 1, 0) })
end
function Tab:AddLabel(text) -- dòng trạng thái
local l = Name(Row(ROW - 2), text, 0)
l.TextSize, l.TextColor3 = 13, Theme.Sub
return { Set = function(_, t) l.Text = t end }
end
function Tab:CreateParagraph(o)
local r = Row(0)
r.AutomaticSize = Enum.AutomaticSize.Y
New("UIPadding", r, { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13) })
New("UIListLayout", r, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
Label(r, { Text = o.Title, Font = BOLD, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1 })
Label(r, {
Text = o.Content, TextSize = 13, TextColor3 = Theme.Sub, TextWrapped = true, LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
})
end
local function Press(parent, text, props) -- nút chữ ở cuối hàng, bấm vào thì sáng trắng rồi dịu lại
props.BackgroundColor3, props.BackgroundTransparency = WHITE, 0.9
local pill = New("Frame", parent, props)
Corner(pill, 8)
Stroke(pill, 0.84)
local label = Label(pill, { Text = text, Font = BOLD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1) })
Fit(function() pill.Size = UDim2.fromOffset(TextWidth(label.Text, 12, BOLD) + 26, 24) end)
return function()
pill.BackgroundTransparency, label.TextColor3 = 0, Theme.Dark
Tween(pill, { BackgroundTransparency = 0.9 }, Ease(0.35, "Quad"))
Tween(label, { TextColor3 = Theme.Text }, Ease(0.35, "Quad"))
end
end
function Tab:CreateBanner(o) -- khung chào ở Trang chủ: logo lớn, tên hub, một nút
card = nil
local r = Row(68, true)
local logo = Logo(r, 62, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 2) })
local title = Label(r, { Text = o.Title, raw = true, Font = BOLD, TextSize = 21, TextColor3 = WHITE })
Metal(title, 80)
local text = Label(r, { Text = o.Content, TextSize = 13, TextColor3 = Theme.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
Fit(function() -- điện thoại thì khung thấp lại, để đủ 12 chỉ số bên dưới nằm gọn một màn hình
local low = H < 400
r.Size = UDim2.new(1, 0, 0, low and 58 or 68)
local side = not ART and -6 or rowW < 360 and 46 or low and 56 or 62
logo.Size = UDim2.fromOffset(math.max(side, 0), math.max(side, 0))
title.Position, title.Size = UDim2.new(0, side + 19, 0.5, -20), UDim2.new(1, -side - 116, 0, 22)
text.Position, text.Size = UDim2.new(0, side + 19, 0.5, 4), UDim2.new(1, -side - 116, 0, 15)
end)
local flash = Press(r, o.Button, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -13, 0.5, 0) })
r.MouseButton1Click:Connect(function()
flash()
Run(o.Callback)
end)
end
function Tab:CreateButton(o)
local r = Row(ROW, true)
Name(r, o.Name, 64)
local flash = Press(r, "Chạy", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0) })
r.MouseButton1Click:Connect(function()
flash()
Run(o.Callback)
end)
end
function Tab:CreateToggle(o)
local on = o.CurrentValue == true
local r = Row(ROW, true)
Name(r, o.Name, 38)
local pill = New("Frame", r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(36, 20) })
Corner(pill)
local knob = New("Frame", pill, { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(16, 16) })
Corner(knob)
local function Look()
return { BackgroundColor3 = on and WHITE or Theme.Line },
{ Position = UDim2.new(on and 1 or 0, on and -18 or 2, 0.5, 0), BackgroundColor3 = on and Theme.Dark or Theme.Text }
end
do
local a, b = Look()
pill.BackgroundColor3, knob.Position, knob.BackgroundColor3 = a.BackgroundColor3, b.Position, b.BackgroundColor3
end
local el = {}
function el:Get() return on end
function el:Set(v, quiet)
if (v == true) == on then return end
on = v == true
local a, b = Look()
Tween(pill, a)
Tween(knob, b)
if not quiet then Run(o.Callback, on) end
end
r.MouseButton1Click:Connect(function() el:Set(not on) end)
table.insert(toggles, { on = el.Get, run = o.Callback })
if on then Run(o.Callback, true) end
return Element(o, el)
end
function Tab:CreateSlider(o)
local min, max, step = o.Range[1], o.Range[2], o.Increment
local value = math.clamp(tonumber(o.CurrentValue) or min, min, max)
local function Short(v) return tostring(math.floor(v * 1000 + 0.5) / 1000) end
local r = Row(ROW)
local name = Name(r, o.Name, 0)
-- ô số: dài ngắn theo con số, bấm vào để gõ
local box = Button(r, { AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Theme.Field })
Corner(box)
local edge = Stroke(box, 0.82)
Hover(box, edge, "Transparency", 0.45, 0.82)
local number = Label(box, {
Text = "", raw = true, RichText = true, Font = BOLD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1),
})
local typing = New("TextBox", r, {
AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Theme.Field, Font = BOLD, TextSize = 12, TextColor3 = Theme.Text, Text = "",
ClearTextOnFocus = false, Visible = false, ZIndex = 3,
})
Corner(typing)
Stroke(typing, 0.3)
local track = New("Frame", r, { AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Theme.Line })
Corner(track)
local fill = New("Frame", track, { BackgroundColor3 = WHITE })
Corner(fill)
local knob = New("Frame", track, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = WHITE })
Corner(knob)
local hit = New("Frame", track, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 14, 0, 32), BackgroundTransparency = 1 })
local function Draw()
local a = (value - min) / (max - min)
fill.Size, knob.Position = UDim2.fromScale(a, 1), UDim2.fromScale(a, 0.5)
local unit = o.Suffix and Translate(o.Suffix)
number.Text = Short(value) .. (unit and ' <font color="#A0A0A8">' .. unit .. "</font>" or "")
local w = math.max(28, TextWidth(Short(value) .. (unit and " " .. unit or ""), 12, BOLD) + 17)
box.Size, typing.Size = UDim2.fromOffset(w, 20), UDim2.fromOffset(math.max(w, 46), 20)
end
Fit(function() -- màn hình hẹp: thanh kéo xuống dòng dưới cho dài, dễ chỉnh bằng ngón tay
local two = rowW < 420
r.Size = UDim2.new(1, 0, 0, two and 56 or ROW)
name.Size = UDim2.new(1, two and -96 or -254, 0, two and 36 or ROW)
track.Position = two and UDim2.new(1, -15, 0, 42) or UDim2.new(1, -15, 0.5, 0)
track.Size = two and UDim2.new(1, -30, 0, 5) or UDim2.fromOffset(142, 5)
local at = two and UDim2.new(1, -12, 0, 18) or UDim2.new(1, -170, 0.5, 0)
box.Position, typing.Position = at, at
Draw()
end)
local el = {}
function el:Get() return value end
function el:Set(v, quiet)
v = tonumber(v)
if not v then return end
v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
if v == value then return end
value = v
Draw()
if not quiet then Run(o.Callback, v) end
end
box.MouseButton1Click:Connect(function()
box.Visible, typing.Visible, typing.Text = false, true, Short(value)
typing:CaptureFocus()
typing.CursorPosition = #typing.Text + 1
end)
typing:GetPropertyChangedSignal("Text"):Connect(function()
local clean = typing.Text:gsub("[^%d%.%-,]", "")
if clean ~= typing.Text then typing.Text = clean end
end)
typing.FocusLost:Connect(function()
box.Visible, typing.Visible = true, false
el:Set((typing.Text:gsub(",", ".")))
end)
local from, sliding
local function Slide(p)
el:Set(min + (max - min) * math.clamp((p.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))
end
OnDrag(hit, function(p, touch)
from, sliding = p, not touch
if sliding then Slide(p) end
end, function(p)
if not sliding then -- ngón tay vuốt dọc là đang cuộn trang, vuốt ngang mới là chỉnh số
local d = p - from
if math.abs(d.X) < 6 or math.abs(d.X) < math.abs(d.Y) then return end
sliding, Page.ScrollingEnabled = true, false
end
Slide(p)
end, function(p, cancelled)
if not sliding and not cancelled and (p - from).Magnitude < 6 then Slide(p) end
sliding, Page.ScrollingEnabled = false, true
end)
return Element(o, el)
end
function Tab:CreateDropdown(o)
local options, multi, chosen, current = o.Options, o.MultipleOptions == true, {}, nil
local r = Row(ROW)
local box, edge = Field("TextButton", r, 172, { Text = "", AutoButtonColor = false })
local name = Name(r, o.Name, 0)
Fit(function() name.Size = UDim2.new(1, -box.Size.X.Offset - 32, 1, 0) end)
Hover(box, box, "BackgroundTransparency", 0.86, 0.92)
local text = Label(box, { Text = "", TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -34, 1, 0) })
local el, list = {}, nil
function el:Get()
if not multi then return current end
local out = {}
for _, v in ipairs(options) do
if chosen[v] then table.insert(out, v) end
end
return out
end
local function Draw()
local v = el:Get()
if multi then
local names = {}
for i, x in ipairs(v) do names[i] = tostring(x) end
v = #names > 0 and table.concat(names, ", ") or nil
end
text.Text = v ~= nil and tostring(v) or "Chọn..."
text.TextColor3 = v ~= nil and Theme.Text or Theme.Sub
end
local function Take(v)
if multi then
chosen = {}
for _, x in ipairs(type(v) == "table" and v or { v }) do chosen[x] = true end
else
current = v
end
end
list = {
box = box, edge = edge, arrow = Chevron(box, -15, Color3.fromRGB(190, 190, 198)), multi = multi, search = o.Search,
options = function() return options end,
has = function(v)
if multi then return chosen[v] == true end
return v == current
end,
pick = function(v)
if multi then chosen[v] = not chosen[v] or nil elseif v == current then return else current = v end
Draw()
Run(o.Callback, el:Get())
end,
}
function el:Set(v, quiet)
Take(v)
Draw()
Window.ListChanged(list)
if not quiet then Run(o.Callback, el:Get()) end
end
function el:Refresh(new, keep, quiet) -- keep: giữ lựa chọn cũ nếu vẫn còn trong danh sách
options = table.clone(new)
if multi then
for v in pairs(chosen) do
if not keep or not table.find(options, v) then chosen[v] = nil end
end
elseif not keep or not table.find(options, current) then
current = options[1]
end
Draw()
Window.ListChanged(list)
if not quiet then Run(o.Callback, el:Get()) end
end
local first = o.CurrentOption
if not multi and not table.find(options, first) then first = options[1] end
Take(first)
Draw()
box.MouseButton1Click:Connect(function() OpenList(list) end)
return Element(o, el)
end
function Tab:CreateInput(o)
local r = Row(ROW)
local box, edge = Field("TextBox", r, 172, {
Font = MEDIUM, TextSize = 13, TextColor3 = Theme.Text, PlaceholderText = o.PlaceholderText or "", PlaceholderColor3 = Theme.Sub, ClearTextOnFocus = false,
ClipsDescendants = true, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(o.CurrentValue or ""),
})
Track(box, "PlaceholderText")
New("UIPadding", box, { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 8) })
local name = Name(r, o.Name, 0)
Fit(function() name.Size = UDim2.new(1, -box.Size.X.Offset - 32, 1, 0) end)
box.Focused:Connect(function() Tween(edge, { Transparency = 0.3 }) end)
box.FocusLost:Connect(function()
Tween(edge, { Transparency = 0.86 })
Run(o.Callback, box.Text)
end)
if o.Numeric then
box:GetPropertyChangedSignal("Text"):Connect(function()
local clean = box.Text:gsub("[^%d%.]", "")
if clean ~= box.Text then box.Text = clean end
end)
end
return Element(o, {
Get = function() return box.Text end,
Set = function(_, v, quiet)
box.Text = tostring(v)
if not quiet then Run(o.Callback, box.Text) end
end,
})
end
function Tab:CreateKeybind(o) -- chỉ hiện khi máy có bàn phím
if not UserInputService.KeyboardEnabled then return end
local r = Row(ROW)
local key, waiting = o.CurrentKeybind, nil
local box = Field("TextButton", r, 110, { Text = key.Name, AutoButtonColor = false, Font = BOLD, TextSize = 13, TextColor3 = Theme.Text })
Name(r, o.Name, 110)
box.MouseButton1Click:Connect(function()
if waiting then return end
box.Text = "..."
waiting = UserInputService.InputBegan:Connect(function(i)
if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
waiting:Disconnect()
waiting = nil
if i.KeyCode ~= Enum.KeyCode.Escape then key = i.KeyCode end
box.Text = key.Name
task.defer(Run, o.OnChanged, key)
end)
end)
end
function Tab:CreateStatGrid(items) -- mỗi chỉ số một ô: icon màu riêng, số trắng cho dễ đọc
local grid = Put(New("Frame", Page, { BackgroundTransparency = 1 }))
local layout = New("UIGridLayout", grid, { SortOrder = Enum.SortOrder.LayoutOrder })
Fit(function()
local across, low = rowW < 360 and 2 or 3, H < 400
local tall, gap = low and 44 or 46, low and 6 or 7
grid.Size = UDim2.new(1, 0, 0, math.ceil(#items / across) * (tall + gap) - gap)
layout.CellSize, layout.CellPadding = UDim2.new(1 / across, -5, 0, tall), UDim2.fromOffset(7, gap)
end)
local cells = {}
for _, it in ipairs(items) do
local c = Card(grid, {})
local icon = it.Icon and ART and Icon(c, it.Icon, 14, { Position = UDim2.fromOffset(10, 14), ImageColor3 = it.Color })
Label(c, { Text = it.Label, TextColor3 = Theme.Sub, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(icon and 29 or 10, 7), Size = UDim2.new(1, icon and -34 or -16, 0, 14) })
cells[it.Key] = Label(c, {
Text = "-", Font = BOLD, TextSize = 15, TextColor3 = icon and Theme.Text or it.Color, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -16, 0, 17),
})
end
return { Set = function(_, key, value) cells[key].Text = tostring(value) end }
end
function Tab:AddServerList(o)
local lines = {}
for i = 1, o.Max do
local r = Row(ROW - 2, true)
r.Visible = false
local text = Name(r, "", 14)
text.TextSize = 13
local arrow = Chevron(r, -19, Color3.fromRGB(150, 150, 158))
arrow.Rotation = -90
local l = { row = r, text = text, arrow = arrow, at = 0 }
lines[i] = l
r.MouseButton1Click:Connect(function()
Run(l.old and os.clock() - l.at < 0.5 and l.old or l.press) -- dòng vừa đổi đúng lúc bấm: vào server người chơi vừa nhìn thấy
end)
end
return {
Set = function(_, items, empty)
for i, l in ipairs(lines) do
local it = items[i]
if l.key ~= (it and it.Key) then l.old, l.at, l.key = l.press, os.clock(), it and it.Key end
l.press = it and it.Callback
l.row.Visible = it ~= nil or (i == 1 and empty ~= nil)
l.arrow.Visible = it ~= nil
l.text.Text = it and it.Text or i == 1 and empty or ""
l.text.TextColor3 = it and Theme.Text or Theme.Sub
end
end,
Shown = Tab.Shown,
}
end
return Tab
end
Window:Layout()
Scale.Scale = 0.9 * FitScale()
Tween(Scale, { Scale = FitScale() }, GLIDE)
return Window
end
return UI
end)()
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
-- Phím và chuột giả làm Roblox tưởng đang cắm bàn phím, nó giấu luôn cần di chuyển và nút nhảy.
-- Nên trên điện thoại thì chạm bằng ngón tay giả, hết cách mới dùng phím hay chuột
local Finger = { keys = UserInputService.KeyboardEnabled, id = 0, missed = 0, fake = -1e9, last = os.clock() } -- keys: đang đi bằng bàn phím thật
Finger.phone = UserInputService.TouchEnabled and not Finger.keys
pcall(function()
local platform = UserInputService:GetPlatform()
Finger.phone = platform == Enum.Platform.Android or platform == Enum.Platform.IOS
end)
local WALK = { [Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true, [Enum.KeyCode.S] = true, [Enum.KeyCode.D] = true }
UserInputService.InputBegan:Connect(function(input, used)
Finger.last = os.clock()
if WALK[input.KeyCode] and Finger.last - Finger.fake > 0.5 and not UserInputService:GetFocusedTextBox() then
if Finger.OnTouch() and Finger.UseKeys then Finger.UseKeys() end -- chơi bằng giả lập trên máy tính: để yên cho Roblox
Finger.keys = true
elseif input.UserInputType == Enum.UserInputType.Touch and not used then
local screen = workspace.CurrentCamera.ViewportSize
if input.Position.X < screen.X * 0.4 and input.Position.Y > screen.Y / 3 then Finger.keys = false end -- chạm vào chỗ cần di chuyển
end
end)
function Finger.OnTouch()
return Finger.phone and not Finger.keys
end
function Finger.Shown(gui)
while gui and gui:IsA("GuiObject") do
if not gui.Visible then return false end
gui = gui.Parent
end
return gui ~= nil and gui:IsA("LayerCollector") and gui.Enabled
end
function Finger.At(gui) -- tâm của nút trên cả màn hình, nil nếu nút đang ẩn hoặc bị menu của hub che
if not gui or not Finger.Shown(gui) then return nil end
local at, service = gui.AbsolutePosition + gui.AbsoluteSize / 2, game:GetService("GuiService")
if Library.Covers(at) then return nil end
local ok, screen = pcall(function() return service:GetInsetArea(Enum.ScreenInsets.None) end) -- AbsolutePosition chưa tính thanh trên cùng và tai thỏ
return ok and at - screen.Min or at + (service:GetGuiInset())
end
function Finger.Tap(gui) -- false: máy tính, không tới được nút, hoặc executor không chạm được
local at = Finger.phone and Finger.At(gui)
if not at then return false end
Finger.id = Finger.id % 9 + 1
local id = 700 + Finger.id
if not pcall(function() VirtualInputManager:SendTouchEvent(id, 0, at.X, at.Y) end) then return false end
task.delay(0.03, function() VirtualInputManager:SendTouchEvent(id, 2, at.X, at.Y) end)
return true
end
function Finger.Click(at)
Finger.fake = os.clock()
pcall(function()
VirtualInputManager:SendMouseMoveEvent(at.X, at.Y, game)
VirtualInputManager:SendMouseButtonEvent(at.X, at.Y, 0, true, game, 0)
task.delay(0.02, function() VirtualInputManager:SendMouseButtonEvent(at.X, at.Y, 0, false, game, 0) end)
end)
end
function Finger.Key(key)
Finger.fake = os.clock()
pcall(function()
VirtualInputManager:SendKeyEvent(true, key, false, game)
task.delay(0.02, function() VirtualInputManager:SendKeyEvent(false, key, false, game) end)
end)
end
function Finger.Note(note, button, key) -- nốt nhạc: chạm nút của làn, chạm hai lần mà nốt vẫn trôi thì quay về bấm phím
local y = note.Position.Y.Scale
if Finger.missed >= 2 or not Finger.Tap(button) then Finger.Key(key) return end
task.delay(0.07, function()
local slipped = note.Parent and note.Position.Y.Scale > y + 0.02
Finger.missed = slipped and Finger.missed + 1 or math.max(0, Finger.missed - 0.25)
if slipped then Finger.Key(key) end
end)
end
local LocalPlayer = Players.LocalPlayer
local Events = ReplicatedStorage:WaitForChild("Events")
local Info = ReplicatedStorage:WaitForChild("Info")
local DataFolder = ReplicatedStorage:WaitForChild("Data")
local PlayerData = DataFolder:WaitForChild(LocalPlayer.UserId)
local lostRemotes = {}
local function Remote(name) -- game cập nhật mà mất một remote thì chỉ chức năng đó nghỉ, hub vẫn mở bình thường
local remote = Events:WaitForChild(name, 10)
if remote then return remote end
table.insert(lostRemotes, name)
local function none() end
return { Name = name, FireServer = none, InvokeServer = none, IsA = none, OnClientEvent = { Connect = none } }
end
local ToggleHotbar = Remote("ToggleHotbar")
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
local FishingEvent = Remote("Fishing")
local UpdateFishProgression = Remote("UpdateFishProgression")
local UseSkill = Remote("UseSkill")
local SellFish = Remote("SellFish")
local CraftBaitEvent = Remote("CraftBait")
local CraftRodEvent = Remote("CraftRod")
local RedeemCodeEvent = Remote("RedeemCode")
local EquipBaitEvent = Remote("EquipBait")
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
FavoriteFish = {},
AutoFavoriteFish = false,
SkipFishList = {},
AutoSkipFish = false,
BlackTortoiseBand = 0.12,
DumpGuyHotbarSlot = 4,
AutoGiveFish = false,
AutoGiveEventFish = false,
AutoGiveEventFishTarget = {},
EventGiveTeleport = true,
HopWeatherResumeAt = 0,
HopListEvent = "Taoist",
HopListWeather = "Thunderstorm",
AutoHopConfirmed = false,
HopFeedReport = true,
HopFeedUrl = "",
HopAskNpc = true,
HopNpcNear = 0,
HopJoin = "",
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
AutoCraftAllBait = false,
KaitunBait = false,
KaitunBaitName = "Tất cả",
KaitunHop = false,
KaitunNoFav = false,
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
Language = "English",
UITransparency = 30,
UIKey = "LeftControl"
}
local SAVE_FOLDER = "UZEXHub"
local SAVE_FILE = SAVE_FOLDER .. "/HeavyweighFishingConfig.json"
local canSave, unsaved = true, false
local function WriteConfig()
unsaved = false
pcall(function()
if not isfolder(SAVE_FOLDER) then makefolder(SAVE_FOLDER) end
writefile(SAVE_FILE, HttpService:JSONEncode(Config))
end)
end
local function SaveConfig(now) -- kéo thanh số gọi hàm này mấy chục lần một giây, nên gom lại nửa giây mới ghi file một lần
if not canSave then return end
if now then return WriteConfig() end
if unsaved then return end
unsaved = true
task.delay(0.5, function()
if unsaved then WriteConfig() end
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
do -- vừa tự hop tới server này thì giữ mốc giờ, lâu rồi thì bỏ
local age = os.time() - (tonumber(Config.HopWeatherResumeAt) or 0)
if age < 0 or age >= 120 then Config.HopWeatherResumeAt = 0 end
end
if type(Config.FavoriteFish) ~= "table" then -- bản trước chỉ lưu được một con
Config.FavoriteFish = Config.FavoriteFish ~= "" and { Config.FavoriteFish } or {}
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
if unsaved then WriteConfig() end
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
local tapped = -1e9
local function AntiAfkPulse()
if os.clock() - tapped > 100 and Finger.Tap(Library.Blank) then -- chạm rồi mà vẫn bị tính là đứng yên thì lần sau dùng chuột
tapped = os.clock()
return
end
Finger.fake = os.clock()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new(0, 0))
end)
if Finger.phone then return end
pcall(function()
VirtualInputManager:SendMouseMoveEvent(1, 1, game)
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
task.wait(0.05)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
end)
end
LocalPlayer.Idled:Connect(function()
if Config.AntiAFK then AntiAfkPulse() end
end)
task.spawn(function()
while true do
pcall(function()
task.wait(1)
if Config.AntiAFK then
if os.clock() - Finger.last >= 240 then
Finger.last = os.clock()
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
local BarFrame = FishingGui:WaitForChild("BarFrame", 10)
local FishingBar = BarFrame and BarFrame:WaitForChild("Bar", 10)
local SkillBtnFrame = FishingGui:WaitForChild("SkillButton", 10)
SkillBtnFrame = SkillBtnFrame and SkillBtnFrame:WaitForChild("Frame", 10)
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
local function stopFlyLoop()
if jumpStateConnection then jumpStateConnection:Disconnect() end
if flyConnection then flyConnection:Disconnect() end
jumpStateConnection, flyConnection = nil, nil
end
local function startFly()
stopFlyLoop()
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
stopFlyLoop()
local char = LocalPlayer.Character
if not char then return end
local hrp = char:FindFirstChild("HumanoidRootPart")
local humanoid = char:FindFirstChildOfClass("Humanoid")
if humanoid then humanoid.PlatformStand = false end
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
local UzexFilter -- khai báo ở đây để hàm dưới dùng được
local function StepAutoTPPos(char)
if not Config.AutoTPPos or (UzexFilter and UzexFilter.Asking) then return end
if UzexFilter and UzexFilter.Kaitun and UzexFilter.Kaitun.On() then return end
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
local IsGameAllowingSkill, IsSkillSlotAvailable, IsSkillOnCooldown, IsSkillKeyReady, TriggerGuiButton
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
local function ScanSkillButton(key)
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
local skillButtons = {}
local function FindSkillButton(key)
if not SkillBtnFrame then return nil end
local hit = skillButtons[key]
if not hit or os.clock() > hit.till or (hit.button and hit.button.Parent ~= SkillBtnFrame) then
hit = { button = ScanSkillButton(key), till = os.clock() + 1 }
skillButtons[key] = hit
end
return hit.button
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
UzexFilter = { Cache = {}, LastNotify = 0, AntiChecked = {} }
if Config.AutoHopConfirmed and Config.HopAskNpc ~= false then UzexFilter.HoldCast = os.clock() + 12 end -- vừa hop tới: hỏi NPC xong mới thả câu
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
if UzexFilter.SkippingFish then return end
if UzexFilter.SecretFarmAllowed() and not UzexFilter.SecretFarmShouldLock() then return end
if not FishingGui or not FishingGui.Visible or not FishingBar then return end
if not (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss or (UzexFilter.Kaitun and UzexFilter.Kaitun.On())) then return end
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
local function AsButton(btn)
if not btn or btn:IsA("GuiButton") then return btn end
return btn:FindFirstChildWhichIsA("GuiButton", true) or (btn.Parent and btn.Parent:IsA("GuiButton") and btn.Parent) or nil
end
function TriggerGuiButton(btn, real) -- real: bấm thật vào giữa nút trước, nút còn đó thì mới bắn tín hiệu
btn = AsButton(btn)
if not btn then return false end
local triggered = false
local at = real and Finger.At(btn)
if at then
if not Finger.Tap(btn) then Finger.Click(at) end
for _ = 1, 8 do -- bấm ăn thì nút biến mất, khỏi bấm thêm lần nữa
task.wait(0.05)
if not Finger.Shown(btn) then return true end
end
triggered = true
end
local names = { "MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up" }
for _, name in ipairs(getconnections and names or {}) do
pcall(function()
for _, conn in pairs(getconnections(btn[name])) do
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
for _, name in ipairs(firesignal and names or {}) do
pcall(function()
firesignal(btn[name])
triggered = true
end)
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
if not clicked and not Finger.Tap(MobileFishingBtn) then Finger.Click(Vector2.zero) end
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
if targetNote.Parent ~= nil then Finger.Note(targetNote, btn, rhythmKeyMap[lane]) end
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
Finger.Key(Enum.KeyCode.Space)
return false
end

local function FireBlockPress(trialState, inputFn, button)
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
if not Finger.Tap(button) then Finger.Key(Enum.KeyCode.Space) end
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
local at = Finger.At(btn)
if at and not Finger.Tap(btn) then Finger.Click(at) end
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
-- bấm chậm lại một chút (+0.04s mỗi lần) khi còn đủ thời gian, gần hết giờ thì tăng tốc lại
local slowCd = cd + 0.04
local safeCd
if remainTime > remainClicks * (slowCd + 0.006) + 0.6 then
safeCd = slowCd
elseif remainTime > remainClicks * (cd + 0.006) + 0.4 then
safeCd = cd + 0.004
else
safeCd = cd
end
if (now - last) >= safeCd and (now - ultraBlockLastClick) >= math.max(safeCd * 0.8, 0.02) then
ultraBlockLastClick = now
FireBlockPress(trialState, trialInputFn, clickBtn)
end
end
else
local chargeLbl = clickBtn:FindFirstChild("Charge")
local chargeTxt = chargeLbl and tostring(chargeLbl.Text or "") or ""
if chargeTxt ~= "100%" and (now - ultraBlockLastClick) >= 0.06 then
ultraBlockLastClick = now
FireBlockPress(nil, nil, clickBtn)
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
local frameConns = {}
for signal, rhythm in pairs({ RenderStepped = false, Stepped = false, Heartbeat = true }) do
frameConns[signal] = RunService[signal]:Connect(function() StepFishingFrame(rhythm) end)
end
pcall(function()
RunService:BindToRenderStep("UzexBarLockLast", Enum.RenderPriority.Last.Value + 1, function()
StepFishingFrame(false)
end)
end)
table.insert(OnStop, function()
for _, c in pairs(frameConns) do c:Disconnect() end
end)
end
do
local SBE = {}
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
local function NearestIsland(pos)
local best, bd = nil, math.huge
for n, p in pairs(ISLANDS) do
local d = (Vector3.new(p.X, 0, p.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
if d < bd then best, bd = n, d end
end
return best
end
local function PosOf(o)
if o:IsA("BasePart") then return o.Position end
local ok, cf = pcall(function() return o:GetPivot() end)
return ok and cf.Position or nil
end
local COLORS = { ["Vermilion Birdblood"] = Color3.fromRGB(255, 120, 70), ["Black Tortoise Bloodline"] = Color3.fromRGB(90, 220, 140) }
local shown, checking = {}, false -- shown: tên thánh thú -> { inst, island, anchor, bill }
local function Draw(name, island, inst)
local a = Instance.new("Part")
a.Name = "UzexSacredAnchor"
a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch = true, false, false, false
a.Transparency = 1
a.Size = Vector3.one
a.Position = ISLANDS[island] + Vector3.new(0, 40, 0)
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
t.TextColor3 = COLORS[name]
t.Text = name .. "\n" .. island
t.Parent = bill
pcall(function() bill.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not bill.Parent then bill.Parent = LocalPlayer:FindFirstChild("PlayerGui") end
shown[name] = { inst = inst, island = island, anchor = a, bill = bill }
end
function SBE.Check() -- ESP đang bật thì ghi tên thánh thú lên đảo của nó, tắt thì dọn
if checking then return end
checking = true
pcall(function()
local now = {}
for name, inst in pairs(Config.SacredBeastESP and SBE.Bosses() or {}) do
local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
local pos, old = part and PosOf(inst:IsA("PVInstance") and inst or part), shown[name]
local island = pos and NearestIsland(pos) or old and old.inst == inst and old.island -- ở xa chưa tải hình thì giữ đảo đã thấy
if island then now[name] = { island, inst } end
end
for name, e in pairs(shown) do
if not now[name] or now[name][1] ~= e.island then
e.bill:Destroy()
e.anchor:Destroy()
shown[name] = nil
end
end
for name, e in pairs(now) do
if not shown[name] then
Draw(name, e[1], e[2])
Library:Notify({ Title = "Sacred Beast", Content = name .. " đang ở " .. e[1] .. "!", Duration = 6 })
end
end
end)
checking = false
end
SBE.PosOf, SBE.NearestIsland = PosOf, NearestIsland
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
-- Vermilion Birdblood và Black Tortoise Bloodline là boss nằm trong workspace.WorldBoss (hoặc các thư mục boss khác),
-- lúc đang có người câu thì là con cá trong workspace.Fishes.
-- Tên ghi ở Name, ở thuộc tính FishName hoặc ở StringValue FishName bên trong
local bossOfName = UzexFilter.ByName(function(name)
local n = string.gsub(string.lower(tostring(name)), "%A", "")
return string.find(n, "blacktortoisebloodline", 1, true) and "Black Tortoise Bloodline"
or string.find(n, "vermill?ionbirdblood") and "Vermilion Birdblood" or nil
end)
function SBE.BossOf(d)
if d.Name == "FishName" and d:IsA("StringValue") then return bossOfName(d.Value), d.Parent end
local fish = d:GetAttribute("FishName")
return bossOfName(d.Name) or (fish ~= nil and bossOfName(fish)), d
end
local bosses, scanAt = {}, -1e9
function SBE.Rescan() scanAt = -1e9 end
function SBE.Bosses() -- tên boss -> vật thể đang có trong server
for name, inst in pairs(bosses) do
if not inst:IsDescendantOf(workspace) then bosses[name], scanAt = nil, -1e9 end
end
if os.clock() - scanAt < 10 then return bosses end
scanAt = os.clock()
local list = workspace:GetChildren()
for _, place in ipairs({ { workspace, "WorldBoss" }, { workspace, "Boss" }, { workspace:FindFirstChild("Ocean"), "Boss" },
{ workspace:FindFirstChild("NPC"), "Boss" }, { workspace, "Fishes" } }) do
local folder = place[1] and place[1]:FindFirstChild(place[2])
for _, d in ipairs(folder and (place[2] == "Fishes" and folder:GetChildren() or folder:GetDescendants()) or {}) do table.insert(list, d) end
end
local found = {} -- Fishes xếp cuối, nên có cả hai thì lấy con trong WorldBoss
for i, d in ipairs(list) do
local name, inst = SBE.BossOf(d)
if name and not found[name] and not Players:FindFirstChild(d.Name) then found[name] = inst end
if i % 1500 == 0 then task.wait() end
end
bosses = found
return bosses
end
function SBE.IsFish(inst)
local fishes = workspace:FindFirstChild("Fishes")
return fishes ~= nil and inst:IsDescendantOf(fishes)
end
SBE.Islands = ISLANDS
UzexFilter.SacredESP = SBE
task.spawn(function()
while task.wait(2) do
if Config.SacredBeastESP or next(shown) then SBE.Check() end
end
end)
end
do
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
if UzexFilter.Asking then return true end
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
local listeners = {}
function UzexFilter.OnText(key, fn) -- key: tên cài đặt, đang bật thì mới nghe
table.insert(listeners, { key = key, fn = fn })
end
UzexFilter.OnText("AutoWhiteTigerTrial", WT.CheckText)
LocalPlayer:WaitForChild("PlayerGui").DescendantAdded:Connect(function(d)
local needed = false
for _, l in ipairs(listeners) do needed = needed or Config[l.key] end
if not needed or not d:IsA("TextLabel") then return end
local function Tell()
for _, l in ipairs(listeners) do
if Config[l.key] then pcall(l.fn, d.Text) end
end
end
Tell()
d:GetPropertyChangedSignal("Text"):Connect(Tell)
end)
local function BusyWithBoss(char)
if UzexFilter.Asking then return true end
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
local Sprint = { track = nil, conn = nil, animScript = nil, id = nil }
local function FindSprintAnimId(char)
local found = nil
local runFallback = nil
local function check(inst)
if found then return end
local n = string.lower(inst.Name)
if inst:IsA("Animation") and inst.AnimationId ~= "" and string.find(n, "sprint", 1, true) then
found = inst.AnimationId
return
end
if not runFallback and inst:IsA("Animation") and inst.AnimationId ~= "" and (n == "run" or n == "running" or n == "runanim" or string.find(n, "run", 1, true) == 1) then
runFallback = inst.AnimationId
end
if inst:IsA("StringValue") and string.find(n, "sprint", 1, true) and string.find(inst.Value, "%d") then
found = inst.Value
return
end
for k, v in pairs(inst:GetAttributes()) do
if type(v) == "string" and string.find(string.lower(k), "sprint", 1, true) and string.find(v, "%d") then
found = v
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
function UzexFilter.EquipRod()
if UzexFilter.HoldingRod() then return true end
if UzexFilter.EquipLock then return false end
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
UzexFilter.EquipLock = false
return ok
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
UzexFilter.GetBossFarmCFrame = GetBossFarmCFrame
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
if child:IsA("Frame") and child.Visible and child.Name ~= "Info" and child.Name ~= "Black" and child.Name ~= "Dialogue" then -- khung đang ẩn thì khỏi dò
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
if TriggerGuiButton(desc, true) then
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
TriggerGuiButton(modeBtn)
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
TriggerGuiButton(fightBtn)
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
TriggerGuiButton(chosenBtn, true)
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
local function SecretOn()
return Config.AutoFarmSecretBoss == true
end
SecretFarmAllowed = function()
if Config.AutoBoss or Config.AutoSecretBoss then return false end
local kt = UzexFilter.Kaitun
if kt and kt.On() then return kt.CastOK == true end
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
info.Name = info.Name ~= "???" and info.Name or entry:GetAttribute("FishName") or info.Name or entry.Name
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
local function SecretFarmIsSecret(info)
info = info or SecretFarmCurrentTarget()
local kt = UzexFilter.Kaitun
if kt and kt.On() then
return info.Name == "???" or kt.Targets[string.lower(tostring(info.Name or ""))] == true, "Nguyên liệu"
end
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
if not SecretFarmAllowed() or os.clock() - SecretFarm.LastCast < 0.35 or os.clock() < (UzexFilter.HoldCast or 0) then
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
Title = kind == "Nguyên liệu" and "Kaitun mồi" or "Boss Farm",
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
if UzexFilter.Kaitun then UzexFilter.Kaitun.Bite() end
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
MultipleOptions = true,
Search = true,
Callback = o.SetSelected
})
end
local function FavoriteSelectedFish()
local picked, want = Config.FavoriteFish, {}
for _, name in ipairs(picked) do want[name] = true end
for _, entry in ipairs(PlayerData.Inventory:GetChildren()) do
if not Config.AutoFavoriteFish or Config.FavoriteFish ~= picked then return end -- vừa tắt, hoặc vừa chọn lại cá
if want[string.match(entry.Name, "^(.-) | ")] and not (Config.KaitunNoFav and UzexFilter.Kaitun and UzexFilter.Kaitun.On()) and not string.find(entry.Name, " | Favorite$") then
Events.FavoriteItem:FireServer(entry.Name)
task.wait(0.12)
end
end
end
task.spawn(function()
while task.wait(1) do
if Config.AutoFavoriteFish and #Config.FavoriteFish > 0 then pcall(FavoriteSelectedFish) end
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
if not Config.AutoSkipFish or token == nil or (UzexFilter.Kaitun and UzexFilter.Kaitun.On()) then return end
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
if FishingGui and FishingGui.Visible then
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
connections = {},
}
local function IsBlackTortoise(name)
return string.find(string.lower(tostring(name or "")), "black tortoise", 1, true) ~= nil
end
local function IsBadNote(note)
local c = note.BackgroundColor3
return c.R > 0.65 and c.G * 1.5 < c.R and c.B * 1.5 < c.R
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
if now - (bt.lastPress[lane] or 0) >= 0.12 then
bt.lastPress[lane] = now
Finger.Note(note, laneFrame:FindFirstChild("Button"), keyMap[lane])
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
local lineOutSince = nil
local lastReelFire = 0
while task.wait(0.05) do
pcall(function()
local now = os.clock()
RefreshGuiCache()
local isMinigame = FishingGui and FishingGui.Visible or false
do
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
and not UzexFilter.SecretFarmAllowed()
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
local secretFarmOn = UzexFilter.SecretFarmAllowed()
local kaitunOn = UzexFilter.Kaitun and UzexFilter.Kaitun.On() and not (Config.AutoBoss or Config.AutoSecretBoss)
local activeReel = (Config.AutoReel or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss) and not UzexFilter.SkippingFish and not secretFarmOn and not kaitunOn
local activeCast = Config.AutoCast and not secretFarmOn and not kaitunOn
and not (UzexFilter.HasPendingEventFish and UzexFilter.HasPendingEventFish())
local activeSkill = Config.AutoSkill or Config.AutoBoss or Config.AutoSecretBoss or (kaitunOn and UzexFilter.SecretFarmShouldLock())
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
and now >= math.max(UzexFilter.NextCastAt or 0, UzexFilter.HoldCast or 0) then
local minCastInterval = (Config.AutoCastMethod == "Instant") and 0.05 or math.clamp(tonumber(Config.CastDelay) or 1, 0, 10)
if (now - lastMinigameEndTick >= minCastInterval) and (now - lastCastTry >= math.max(minCastInterval, 0.5)) then
local char = cachedChar
if char and not char:GetAttribute("Fishing") then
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
task.spawn(function() -- canh cần di chuyển và nút nhảy, bị mất hoặc bị khóa thì trả lại
local GuiService = game:GetService("GuiService")
local module, controls, api -- bộ điều khiển của Roblox
local normal, last = {}, {} -- tốc độ chạy và sức nhảy lúc bình thường, và lần đo trước
local stuckSince, frozenSince, shownSince, hooked = nil, nil, nil, nil
local lastFix, gap = 0, 1.5
local function Controls()
if controls then return controls end
pcall(function()
local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
local main = scripts and scripts:FindFirstChild("PlayerModule") or game:GetService("StarterPlayer"):FindFirstChild("PlayerModule")
module = main and main:FindFirstChild("ControlModule")
if module then controls, api = require(module), require(main).ControlModule end
end)
return controls
end
function Finger.UseKeys() -- vừa bấm phím đi thật: để Roblox chuyển sang bàn phím
local c = Controls()
if c and c.UpdateMovementMode then pcall(c.UpdateMovementMode, c) end
end
local function Wrong(c) -- Roblox đã chuyển sang kiểu bàn phím
local want = c.humanoid and c:SelectTouchModule()
return want and c.activeControlModule ~= want
end
local function BackToTouch(c)
if c.OnLastInputTypeChanged then -- bản cũ của Roblox
c:OnLastInputTypeChanged(Enum.UserInputType.Touch)
return
end
local want = c:SelectTouchModule()
if not want then return end
if not c.touchGui then c:CreateTouchGuiContainer() end
c.touchGui.Enabled = GuiService.TouchControlsEnabled
c:SwitchToController(want)
c:UpdateActiveControlModuleEnabled()
local jump = c.touchAbilitiesController or c.touchJumpController
if not jump then
local Jump = require(module.TouchJump)
jump = Jump.new(c.data)
c.controllers[Jump], c.touchJumpController = jump, jump
end
jump:Enable(c.activeController.enabled, c.touchControlFrame)
end
local function Parts()
local char, gui = LocalPlayer.Character, LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
local frame = gui and gui:FindFirstChild("TouchControlFrame")
return char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart"), gui, frame,
frame and (frame:FindFirstChild("DynamicThumbstickFrame") or frame:FindFirstChild("ThumbstickFrame")), frame and frame:FindFirstChild("JumpButton")
end
local function CanJump(hum)
return hum ~= nil and (hum.UseJumpPower and hum.JumpPower or not hum.UseJumpPower and hum.JumpHeight or 0) > 0
end
local function Unscript(fix) -- game tắt cần di chuyển bằng cách đổi kiểu di chuyển sang Scriptable
local off = false
for _, k in ipairs({ "DevTouchMovementMode", "DevComputerMovementMode" }) do
if LocalPlayer[k].Name ~= "Scriptable" then
normal[k] = LocalPlayer[k]
elseif normal[k] then
off = true
if fix then LocalPlayer[k] = normal[k] end
end
end
return off
end
local function IsStuck()
if Unscript() then return true end
local hum, root, gui, frame, stick, jump = Parts()
local c = Controls()
if c and (c.controlsEnabled == false or api and api.Enabled == false) then return true end
if Finger.OnTouch() then
if not GuiService.TouchControlsEnabled or c and hum and c.activeController and not c.activeController.enabled then return true end
if gui and not (gui.Enabled and frame and frame.Visible and (not stick or stick.Visible) and (not jump or jump.Visible or not CanJump(hum))) then return true end
end
if hum and not hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) then return true end
return not Config.FlyEnabled and (root and root.Anchored or hum and hum.PlatformStand) or false
end
local function Restore()
lastFix = os.clock()
local c = Controls()
GuiService.TouchControlsEnabled = true
Unscript(true)
pcall(function()
if api then api.Enabled = true end
if c and c.controlsEnabled == false then c:Enable(true) end
if c and Finger.OnTouch() then BackToTouch(c) end
end)
local hum, root, gui, frame, stick, jump = Parts()
if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
if frame and Finger.OnTouch() then
gui.Enabled, frame.Visible = true, true
if stick then stick.Visible = true end
if jump and CanJump(hum) then jump.Visible = true end
end
if Config.FlyEnabled then return end
if root and root.Anchored then root.Anchored = false end
if hum and hum.PlatformStand then hum.PlatformStand = false end
end
local function Frozen(hum, fix) -- game khóa chân lúc bận rồi quên mở
local zero = false
for _, k in ipairs({ "WalkSpeed", "JumpPower", "JumpHeight" }) do
if hum[k] > 0 then
if last[k] == hum[k] then normal[k] = hum[k] end -- hai lần đo giống nhau mới tin
last[k] = hum[k]
elseif normal[k] then
zero = true
if fix then hum[k] = normal[k] end
end
end
return zero
end
local function Playing()
if not (FishingGui and FishingGui.Visible) then shownSince = nil return false end
shownSince = shownSince or os.clock()
local char = LocalPlayer.Character
return char ~= nil and char:GetAttribute("Fishing") == true or LocalPlayer:GetAttribute("FishID") ~= nil or os.clock() - shownSince < 4
end
if Finger.phone then
UserInputService.LastInputTypeChanged:Connect(function()
task.wait() -- chờ Roblox giấu xong rồi mới trả lại
local c = Finger.OnTouch() and Controls()
if c and Wrong(c) then pcall(BackToTouch, c) end
end)
end
while task.wait(0.5) do
pcall(function()
if FishingGui and FishingGui ~= hooked then
hooked = FishingGui
FishingGui:GetPropertyChangedSignal("Visible"):Connect(function() -- vừa xong mini game thì kiểm tra ngay
for _, t in ipairs(FishingGui.Visible and {} or { 0.35, 1.2 }) do
task.delay(t, function()
if not FishingGui.Visible and IsStuck() then Restore() end
end)
end
end)
end
local c = Finger.OnTouch() and Controls()
if c and Wrong(c) then BackToTouch(c) end
if Playing() or UzexFilter.InTrial and UzexFilter.InTrial() then
stuckSince, frozenSince = nil, nil
return
end
local now, char = os.clock(), LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local menu = MainGui:FindFirstChild("Menu")
local talk = menu and menu:FindFirstChild("Dialogue")
if hum and hum.Health > 0 and not char:GetAttribute("Fishing") and not (talk and talk.Visible) and Frozen(hum) then
frozenSince = frozenSince or now
if now - frozenSince >= 3 then Frozen(hum, true) end
else
frozenSince = nil
end
if not IsStuck() then
stuckSince, gap = nil, 1.5
return
end
stuckSince = stuckSince or now
if now - stuckSince >= 1 and now - lastFix >= gap then
gap = math.min(gap * 1.5, 3)
Restore()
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
if btn then
lastRestore = os.clock()
forceShow(btn)
end
if os.clock() - lastNotify > 30 then
lastNotify = os.clock()
pcall(function()
Library:Notify({ Title = "Câu cá", Content = "Mất nút câu cá, đang bật lại", Duration = 2 })
end)
end
end)
end
end)
Remote("Slam").OnClientEvent:Connect(function(remote)
if (Config.AutoMiniGame or Config.AutoReel or Config.AutoBoss or Config.AutoSecretBoss) and remote then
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
Remote("Charge").OnClientEvent:Connect(function(remote)
if (Config.AutoMiniGame or Config.AutoReel or Config.AutoBoss or Config.AutoSecretBoss) and remote then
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
local lastCounterScan, counterGap = 0, 5
local lastMessageScan = 0
local messageSeen = false
local warnedFallback = false
local function SellAllFish()
lastSellTime = os.clock()
if string.sub(tostring(Config.AutoSellMethod or ""), 1, 2) == "x2" then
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
local function FullMessageVisible(root)
for _, d in ipairs(root:GetChildren()) do
if not (d:IsA("GuiObject") and not d.Visible) and not (d:IsA("LayerCollector") and not d.Enabled) then -- khung đang ẩn thì bỏ qua cả bên trong
if d:IsA("TextLabel") and d.TextTransparency < 0.9 then
local t = string.lower(d.Text)
if string.find(t, "full", 1, true) and HasStorageWord(t) then return true end
end
if FullMessageVisible(d) then return true end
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
if not (counterLabel and counterLabel.Parent) and now - lastCounterScan >= counterGap then
lastCounterScan, counterGap = now, math.min(counterGap * 2, 60) -- không thấy thì dò thưa dần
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
local kt = UzexFilter.Kaitun
if Config.AutoSell and not (kt and (kt.On() or os.clock() - kt.OffAt < 6)) then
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
local ChooseDialogueOption = Remote("ChooseDialogueOption")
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
UzexFilter.Hush()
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
UzexFilter.Hush()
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
if now - lastQuestStep < 5 then return end
lastQuestStep = now
if now < questCooldownUntil then return end
local giver = GetTicketQuestGiverPart()
if not giver then return end
local state = GetTicketQuestState()
local mode = (Config.TicketQuestMode == "Easy") and "Easy Quest" or "Hard Quest"
if state == "completed" then
TurnInTicketQuest(giver)
AfterTicketClaim()
questCooldownUntil = os.clock() + 600
pcall(function() Library:Notify({ Title = "Nhiệm vụ", Content = "Đã trả nhiệm vụ. Chờ 10:00 rồi tự nhận " .. mode, Duration = 4 }) end)
elseif state == "in_progress" then
return
else
AcceptTicketQuest(giver)
task.delay(3, function()
if GetTicketQuestState() == "none" then
if os.clock() >= questCooldownUntil then questCooldownUntil = os.clock() + 600 end
local left = math.max(0, math.floor(questCooldownUntil - os.clock()))
pcall(function() Library:Notify({ Title = "Nhiệm vụ", Content = string.format("Chưa nhận được, thử lại sau %d:%02d", left // 60, left % 60), Duration = 4 }) end)
else
pcall(function() Library:Notify({ Title = "Nhiệm vụ", Content = "Đã nhận " .. mode, Duration = 2 }) end)
end
end)
end
end
UzexFilter.OnText("AutoTicketQuest", CheckAndSetCooldown)
pcall(function()
for _, ev in ipairs(Events:GetChildren()) do
if ev:IsA("RemoteEvent") then
ev.OnClientEvent:Connect(function(...)
if not Config.AutoTicketQuest then return end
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
UzexFilter.Hush()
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
local lastEquipTime, lastLook = 0, 0
function StepAutoEquipBestBait(force)
if not Config.AutoEquipBestBait and not force then return end
local now = os.clock()
if not force and now - math.max(lastEquipTime, lastLook) < 2 then return end
lastLook = now
local bestBait, _, bestLuck, bestCount = GetBestOwnedBait()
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
local claimRemote
local function TryClaimDaily()
if claimRemote == nil then -- dò cả ReplicatedStorage khá nặng nên chỉ làm một lần
claimRemote = findRemote({
"ClaimDailyQuest", "ClaimDailyReward", "ClaimDaily",
"DailyQuestClaim", "DailyRewardClaim", "ClaimDailyTask",
"DailyQuest", "DailyReward",
}) or false
end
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
TriggerGuiButton(btn)
task.wait(0.15)
end
end
end
clickButton(questMenu, { "DailyQuest", "Daily Quest", "Daily", "DailyTab" })
task.wait(0.3)
local function tryClaimButtons(root)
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
TriggerGuiButton(descendant)
task.wait(0.2)
end
end
end
end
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
TriggerGuiButton(claimBtn)
end
end
end
function UzexFilter.StepDailyQuest()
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
UzexFilter.StepDailyQuest()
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
-- ===== Tự động chế tạo TẤT CẢ mồi =====
do
local itemCache = {}
local function FindOwned(name)
local items = PlayerData and PlayerData:FindFirstChild("Items")
local it = items and items:FindFirstChild(name)
if not it then
local c = itemCache[name]
if c and c.Parent then it = c else
it = PlayerData and PlayerData:FindFirstChild(name, true)
itemCache[name] = it
end
end
if not it then return nil end
if it:IsA("ValueBase") then return tonumber(it.Value) end
local q = it:FindFirstChild("Quantity") or it:FindFirstChild("Amount") or it:FindFirstChild("Count")
if q and q:IsA("ValueBase") then return tonumber(q.Value) end
local a = it:GetAttribute("Quantity") or it:GetAttribute("Amount")
return tonumber(a)
end
-- đọc công thức: { Tên = số } / { {Name=..., Amount=...} } / { "Tên" }
local function ParseIngredients(ing)
local out = {}
if type(ing) == "string" then
table.insert(out, { ing, 1 })
elseif type(ing) == "table" then
for k, v in pairs(ing) do
if type(k) == "string" and type(v) == "number" then
table.insert(out, { k, v })
elseif type(v) == "table" then
local n = v.Name or v.Item or v.ItemName or v[1]
local a = v.Amount or v.Quantity or v.Count or v[2] or 1
if type(n) == "string" then table.insert(out, { n, tonumber(a) or 1 }) end
elseif type(k) == "number" and type(v) == "string" then
table.insert(out, { v, 1 })
end
end
end
return out
end
-- số lượng tối đa chế được; nil = không đọc được nguyên liệu
local function MaxCraft(baitName)
local folder = Info:FindFirstChild("Bait")
local mod = folder and folder:FindFirstChild(baitName)
local data = GetModuleData(mod)
if not (data and data.Ingredient) then return 0 end
local list = ParseIngredients(data.Ingredient)
if #list == 0 then return nil end
local best = math.huge
for _, p in ipairs(list) do
local have = FindOwned(p[1])
if have == nil then return nil end
best = math.min(best, math.floor(have / math.max(p[2], 1)))
end
if best == math.huge then return nil end
return best
end
task.spawn(function()
while task.wait(3) do
pcall(function()
if not Config.AutoCraftAllBait then return end
for _, name in ipairs(GetCraftableBaits()) do
if not Config.AutoCraftAllBait then break end
local n = MaxCraft(name)
local amt
if n == nil then
amt = math.max(1, math.floor(tonumber(Config.BaitAmount) or 1))
else
amt = math.min(n, 500)
end
if amt >= 1 then
pcall(function() CraftBaitEvent:FireServer(name, amt) end)
task.wait(0.3)
end
end
end)
end
end)
end
-- ===== Kaitun mồi: tự đi farm nguyên liệu (cá) rồi tự chế mồi =====
do
local K = { Targets = {}, CastOK = false, Status = "Tắt", NeedMul = {}, Made = {}, Refused = {}, RetryAt = {}, Dry = {}, Bites = 0, Quiet = 0, OffAt = -1e9, Crafting = false, LastTP = 0, LastWaitNotify = 0,
LineAt = -1e9, LookAt = 0, NextHop = os.clock() + 8 } -- vừa tới server mới thì chờ game tải xong rồi mới tính chuyện đi tiếp
UzexFilter.Kaitun = K
local KT_ISLANDS = {
["Beginning Isle"] = CFrame.new(-311.57, 8.08, 60.39, -0.11, 0, 0.99, 0, 1, 0, -0.99, 0, -0.11),
["Bamboo Isle"] = CFrame.new(-1404.80, 8.08, -94.20, -1, 0, 0.07, 0, 1, 0, -0.07, 0, -1),
["Fallout Isle"] = CFrame.new(76.47, 9.28, 1265.92, -1, 0, 0.01, 0, 1, 0, -0.01, 0, -1),
["Sovereign Isle"] = CFrame.new(-1254.18, 9.28, 1301.79, -1, 0, -0.07, 0, 1, 0, 0.07, 0, -1),
["Perch Isle"] = CFrame.new(-38.55, 9.28, -1343.82, 0.99, 0, -0.12, 0, 1, 0, 0.12, 0, 0.99),
["Frost Isle"] = CFrame.new(-1348.71, 9.28, -1446.51, -1, 0, -0.03, 0, 1, 0, 0.03, 0, -1),
["Coconut Isle"] = CFrame.new(1431.00, 9.28, -1430.22, -0.17, 0, 0.98, 0, 1, 0, -0.98, 0, -0.17),
["Amber Isle"] = CFrame.new(1122.07, 9.28, 1414.54, 0.03, 0, 1, 0, 1, 0, -1, 0, 0.03),
["Battlefield Isle"] = CFrame.new(1706.70, 6.56, 68.73, 0.86, 0, -0.52, 0, 1, 0, 0.52, 0, 0.86),
["Mistpeak Isle"] = CFrame.new(2549.02, 9.28, -80.77, -0.03, 0, 1, 0, 1, 0, -1, 0, -0.03),
["World Angler Isle"] = CFrame.new(-2345.67, 9.28, -203.65, -0.09, 0, -1, 0, 1, 0, 1, 0, -0.09),
["Weather Isle"] = CFrame.new(-2886.12, 6.76, 1199.79, -0.04, 0, -1, 0, 1, 0, 1, 0, -0.04),
["Mystic Reef Isle"] = CFrame.new(-2561.58, 9.28, -1288.64, -0.07, 0, -1, 0, 1, 0, 1, 0, -0.07),
}
local KT_SPOTS2 = {
["Bamboo Isle"] = CFrame.new(-1311.77, 9.28, 27.10, -0.5, 0, 0.87, 0, 1, 0, -0.87, 0, -0.5),
["Perch Isle"] = CFrame.new(163.36, 22.55, -1667.13, 0.98, 0, -0.18, 0, 1, 0, 0.18, 0, 0.98),
["Frost Isle"] = CFrame.new(-1127.13, 13.54, -1541.18, 0.10, 0, -0.99, 0, 1, 0, 0.99, 0, 0.10),
["Coconut Isle"] = CFrame.new(1372.05, 9.28, -1458.41),
["Battlefield Isle"] = CFrame.new(1678.84, 12.06, -106.83, 0.37, 0, -0.93, 0, 1, 0, 0.93, 0, 0.37),
["Mistpeak Isle"] = CFrame.new(3013.15, 15.53, -124.57, 0.54, 0, -0.84, 0, 1, 0, 0.84, 0, 0.54),
["Weather Isle"] = CFrame.new(-3005.76, 9.28, 1352.46, -1, 0, 0.01, 0, 1, 0, -0.01, 0, -1),
["Mystic Reef Isle"] = CFrame.new(-2606.95, 9.28, -1509.54, 0.02, 0, -1, 0, 1, 0, 1, 0, 0.02),
}
local KT_RECIPES = { -- dự phòng khi không đọc được dữ liệu game: mỗi con một
["Rainbow Bait"] = { "Colossal Tigerfish", "Heavenpiercer Turtle", "Golden Guardian Fish", "Crimson Electric Eel" },
["Frost Bait"] = { "Frost Kingfish", "Ascended Perch", "Primordial Kunfish Overlord", "Warbringer Shark" },
["Intuitive Bait"] = { "Aquatic Fish", "Flame Fish", "Thunder Fish", "Wind Fish" },
["Nameless Bait"] = { "Mountain Fish", "Tiger Mirefish", "Mirage lanternfish", "Octoparasitic Fish" },
["Thunder Bait"] = { "Apollo Swordfish", "Killer Sawshark", "Demon Bladefish", "Colossal Bull Shark" },
}
local KT_FISH_ISLAND = {
["Colossal Tigerfish"] = "Battlefield Isle", ["Golden Guardian Fish"] = "Battlefield Isle",
["Heavenpiercer Turtle"] = "Coconut Isle", ["Crimson Electric Eel"] = "Bamboo Isle",
["Frost Kingfish"] = "Frost Isle", ["Ascended Perch"] = "Perch Isle",
["Primordial Kunfish Overlord"] = "Frost Isle", ["Primordial Kunfish"] = "Frost Isle",
["Warbringer Shark"] = "Coconut Isle", ["Aquatic Fish"] = "Weather Isle",
["Flame Fish"] = "Weather Isle", ["Thunder Fish"] = "Weather Isle", ["Wind Fish"] = "Weather Isle",
["Mountain Fish"] = "Mistpeak Isle", ["Tiger Mirefish"] = "Mistpeak Isle",
["Mirage lanternfish"] = "Mistpeak Isle", ["Octoparasitic Fish"] = "Mistpeak Isle",
["Apollo Swordfish"] = "Mystic Reef Isle", ["Killer Sawshark"] = "Mystic Reef Isle",
["Demon Bladefish"] = "Mystic Reef Isle", ["Colossal Bull Shark"] = "Mystic Reef Isle",
}
local KT_WEATHER = {}
for name, req in pairs({ -- con nào chỉ cắn câu khi đúng thời tiết
["Frost Kingfish"] = { words = { "snow", "frost" }, island = "Frost Isle", label = "Snowy" },
["Heavenpiercer Turtle"] = { words = { "fog" }, island = "Coconut Isle", label = "Foggy" },
["Crimson Electric Eel"] = { words = { "thunder", "storm" }, island = "Bamboo Isle", label = "Thunderstorm" },
["Aquatic Fish"] = { words = { "rain" }, island = "Weather Isle", label = "Rainy" },
["Flame Fish"] = { words = { "blazing", "sun" }, island = "Weather Isle", label = "Blazing Sun" },
["Thunder Fish"] = { words = { "thunder", "storm" }, island = "Weather Isle", label = "Thunderstorm" },
["Wind Fish"] = { words = { "wind" }, island = "Weather Isle", label = "Windy" },
["Mirage lanternfish"] = { words = { "fog" }, island = "Mistpeak Isle", label = "Foggy" },
["Colossal Bull Shark"] = { words = { "thunder", "storm" }, island = "Mystic Reef Isle", label = "Thunderstorm" },
}) do KT_WEATHER[string.lower(name)] = req end
local function trim(x) return (tostring(x or ""):gsub("^%s*(.-)%s*$", "%1")) end
local function num(x)
if type(x) == "number" then return x end
if type(x) == "string" then return tonumber((x:gsub("[,%s]", ""))) end
return nil
end
local function ReadRecipe(ing)
if type(ing) ~= "table" then return nil end
local out = {}
for k, v in pairs(ing) do
local name, amt, mn
if type(k) == "string" and type(v) == "number" then
name, amt = k, v
elseif type(v) == "table" then
name = (type(k) == "string" and k) or v.Name or v.FishName or v.Fish or v.Item or v[1]
amt = v.Amount or v.Quantity or v.Count or v.Required or (type(v[2]) == "number" and v[2]) or 1
mn = v.MinKg or v.MinWeight or v.Min or v.minKg or v.MinimumWeight
elseif type(v) == "string" then
name, amt = v, 1
end
if type(name) == "string" and name ~= "" then
table.insert(out, { name = name, amt = math.max(1, math.floor(num(amt) or 1)), min = num(mn) })
end
end
return #out > 0 and out or nil
end
local recipeCache = {}
local function Recipe(bait)
if recipeCache[bait] == nil then
local folder = Info:FindFirstChild("Bait")
local data = GetModuleData(folder and folder:FindFirstChild(bait))
recipeCache[bait] = ReadRecipe(data and data.Ingredient) or ReadRecipe(KT_RECIPES[bait]) or false
end
return recipeCache[bait] or nil
end
function K.BaitOptions()
local list, seen = { "Tất cả" }, {}
for _, b in ipairs(GetCraftableBaits()) do
if Recipe(b) and not seen[b] then seen[b] = true table.insert(list, b) end
end
for b in pairs(KT_RECIPES) do
if not seen[b] then seen[b] = true table.insert(list, b) end
end
return list
end
-- đọc cá trong túi: tên + cân nặng (hỗ trợ cả 2 kiểu lưu của game)
local gsMod = nil
local function Destring(x)
if gsMod == nil then
gsMod = false
pcall(function()
local cm = ReplicatedStorage:FindFirstChild("ClientModule")
local gs = cm and cm:FindFirstChild("GameService")
if gs then gsMod = require(gs) end
end)
end
if gsMod and type(gsMod.DestringFish) == "function" then
local ok, r = pcall(gsMod.DestringFish, x)
if ok and type(r) == "table" then return r end
end
return nil
end
local entryCache = setmetatable({}, { __mode = "k" })
local function EntryInfo(e)
local key = e.Name .. "\0" .. (e:IsA("StringValue") and e.Value or "")
local c = entryCache[e]
if c and c.key == key then return c end
local noFav = trim(string.split(e.Name, "| Favorite")[1])
local name = trim(string.split(trim(string.split(noFav, "|")[1]), ",")[1])
local kg = nil
local d = Destring(noFav)
if d and d.FishName then
name = tostring(d.FishName)
kg = num(d.Weight or d.Kg or d.KG or d.Mass or d.Size)
end
if not kg and e:IsA("StringValue") then
local parts = string.split(e.Value, "|")
if #parts >= 2 then kg = num(trim(parts[2])) end
end
if not kg then kg = num(e:GetAttribute("Weight") or e:GetAttribute("Kg")) end
c = { key = key, name = string.lower(name), kg = kg, fav = noFav ~= trim(e.Name) }
entryCache[e] = c
return c
end
local function Snapshot()
local list = {}
local inv = PlayerData and PlayerData:FindFirstChild("Inventory")
if inv then
for _, e in ipairs(inv:GetChildren()) do
local amount = (e:IsA("NumberValue") or e:IsA("IntValue")) and e.Value or 1
if amount > 0 then table.insert(list, { fish = EntryInfo(e), amount = amount < 1000 and amount or 1 }) end
end
end
return list
end
local function Have(snap, it)
local want, n = string.lower(it.name), 0
for _, e in ipairs(snap) do
local f = e.fish
if f.name == want and not (f.fav and Config.KaitunNoFav) and not (it.min and f.kg and f.kg < it.min) then n = n + e.amount end
end
return n
end
local function Stock(bait) -- đang có bao nhiêu mồi này
local folder = PlayerData and PlayerData:FindFirstChild("Bait")
local b = folder and folder:FindFirstChild(bait)
local q = b and (b:IsA("ValueBase") and b or b:FindFirstChildWhichIsA("ValueBase"))
return math.max(q and num(q.Value) or 0, K.Made[bait] or 0)
end
local function WeatherNow()
local w = workspace:GetAttribute("Weather")
local txt = w ~= nil and tostring(w) or ""
if txt == "" then
pcall(function()
local i1 = MainGui:FindFirstChild("Info")
local i2 = i1 and i1:FindFirstChild("Info")
local wf = i2 and i2:FindFirstChild("Weather")
local v = wf and wf:FindFirstChild("Value")
if v then txt = (v:IsA("TextLabel") or v:IsA("TextButton")) and v.Text or tostring(v.Value) end
end)
end
return string.lower((txt:gsub("[Ww]eather:%s*", "")))
end
function K.WeatherOK(text, words)
text = string.lower(tostring(text or ""))
for _, word in ipairs(words) do
if string.find(text, word, 1, true) then return true end
end
return false
end
local areaMod = nil
local function IslandFor(name)
local req = KT_WEATHER[string.lower(name)]
if req then return req.island end
if KT_FISH_ISLAND[name] then return KT_FISH_ISLAND[name] end
if areaMod == nil then
areaMod = false
pcall(function()
local m = Info:FindFirstChild("FishingAreaRarity")
local d = m and require(m)
if type(d) == "table" then areaMod = d end
end)
end
if areaMod then
for island, fish in pairs(areaMod) do
if KT_ISLANDS[island] and type(fish) == "table" and fish[name] ~= nil then return island end
end
end
local low = string.lower(name)
for k, v in pairs(KT_FISH_ISLAND) do
local lk = string.lower(k)
if string.find(low, lk, 1, true) or string.find(lk, low, 1, true) then return v end
end
return nil
end
local function Retract()
local c = LocalPlayer.Character
local hrp = c and c:FindFirstChild("HumanoidRootPart")
if c and hrp and c:GetAttribute("Fishing") == true then
pcall(function() FishingEvent:FireServer(hrp.CFrame) end)
task.wait(0.25)
end
end
local function Notify(t, d)
pcall(function() Library:Notify({ Title = "Kaitun mồi", Content = t, Duration = d or 3 }) end)
end
function K.On() return Config.KaitunBait == true end
function K.Bite() K.Bites, K.Quiet, K.Bit = K.Bites + 1, 0, true end -- có con vừa cắn câu
local function Busy()
if Config.AutoBoss or Config.AutoSecretBoss then return "đang bật Auto Boss Enzo/Long Điếu Hải" end
if UzexFilter.InTrial and UzexFilter.InTrial() then return "đang trong Trial" end
if UzexFilter.Asking or UzexFilter.HopActive then return "đang hỏi NPC / chuyển server" end
local c = LocalPlayer.Character
if c and c:GetAttribute("Phase2") == true and not (FishingGui and FishingGui.Visible) then return "đang đánh boss" end -- cá đang cắn câu mà sang pha 2 thì vẫn phải kéo
return nil
end
local function Craft(bait, rec, mul, make)
K.Crafting, K.CastOK = true, false
K.Status = "Đang chế " .. make .. " " .. bait
pcall(function()
Retract()
local before, stock, used = Snapshot(), Stock(bait), nil
for _, n in ipairs(make > 1 and { make, 1 } or { 1 }) do -- chế nhiều mà game không nhận thì thử từng cái
pcall(function() CraftBaitEvent:FireServer(bait, n) end)
local sent = os.clock()
repeat
task.wait(0.25)
local after = Snapshot()
if Stock(bait) > stock then used = n end
for _, it in ipairs(rec) do
if Have(after, it) < Have(before, it) then used = n end
end
until used or os.clock() - sent > 5
if used then break end
end
if used then
K.Made[bait], K.Refused[bait] = stock + used, nil
Notify("Đã chế " .. used .. " " .. bait)
return
end
local fav
for _, e in ipairs(before) do
for _, it in ipairs(rec) do fav = fav or (e.fish.fav and e.fish.name == string.lower(it.name)) end
end
K.Refused[bait] = (K.Refused[bait] or 0) + 1
if fav and not Config.KaitunNoFav then
Config.KaitunNoFav = true
SaveConfig()
Notify("Cá đánh dấu yêu thích không chế được, sẽ câu con khác", 5)
elseif K.Refused[bait] < 3 then
K.RetryAt[bait] = os.clock() + 20
Notify(bait .. ": game chưa nhận, lát nữa chế lại", 4)
else -- game không nhận mấy lần liền: chắc công thức cần nhiều cá hơn
K.NeedMul[bait], K.Refused[bait] = mul + 1, nil
Notify(bait .. ": chưa đủ nguyên liệu, farm thêm (cần mỗi loại " .. K.NeedMul[bait] .. " con)", 4)
end
end)
K.Crafting = false
end
local function Look(wants, idle) -- hỏi xem server nào đang có thời tiết cần, trong lúc đó vẫn câu tiếp
K.Looking, K.LookAt = true, os.clock()
local ok, job, label = pcall(UzexFilter.BaitServer, wants, idle)
K.Found, K.Looking = ok and job and { job = job, label = label, at = os.clock() } or nil, false
end
local function Step()
if not K.On() then
K.CastOK = false
table.clear(K.Targets)
K.Status = "Tắt"
return
end
if K.Crafting or UzexFilter.Asking then return end
local why = Busy()
if why then
K.CastOK = false
K.Status = "Tạm dừng: " .. why
return
end
local c = LocalPlayer.Character
local hrp = c and c:FindFirstChild("HumanoidRootPart")
local hum = c and c:FindFirstChildOfClass("Humanoid")
if not hrp or (hum and hum.Health <= 0) then K.CastOK = false return end
if K.CastOK then K.LineAt = os.clock() end
if FishingGui and FishingGui.Visible then -- cá cắn đúng lúc đang đổi chỗ thì vẫn phải kéo hoặc thả nó, không thì đứng im
K.CastOK = os.clock() - K.LineAt < 15
return
end
local sel = Config.KaitunBaitName or "Tất cả"
local baits = {}
if sel == "Tất cả" or sel == "All" then
for i, b in ipairs(K.BaitOptions()) do if i > 1 then table.insert(baits, b) end end
else
baits = { sel }
end
local snap, weather = Snapshot(), WeatherNow()
local jobs, ready = {}, nil
for i, bait in ipairs(baits) do
local rec = Recipe(bait)
if rec then
local mul = K.NeedMul[bait] or 1
local job = { bait = bait, i = i, hard = mul > 1, stock = Stock(bait), got = 0, missing = {} }
local make, known = math.huge, true
for _, it in ipairs(rec) do
local have, need, req = Have(snap, it), it.amt * mul, KT_WEATHER[string.lower(it.name)]
make, job.got = math.min(make, math.floor(have / need)), job.got + math.min(have / need, 1)
known = known and IslandFor(it.name) ~= nil
if have < need then
table.insert(job.missing, { it = it, have = have, need = need, req = req, now = req ~= nil and K.WeatherOK(weather, req.words) })
end
end
if #job.missing > 0 then
if known or #baits == 1 then table.insert(jobs, job) end -- có con không biết câu ở đâu thì "Tất cả" bỏ qua mồi đó
elseif os.clock() >= (K.RetryAt[bait] or 0) then
task.spawn(Craft, bait, rec, mul, math.clamp(make, 1, 50))
return
else
ready = bait
end
end
end
table.sort(jobs, function(a, b) -- mồi đang có ít nhất làm trước, bằng nhau thì tới mồi sắp đủ nguyên liệu
if a.hard ~= b.hard then return b.hard end -- mồi mà game không nhận thì để sau cùng, khỏi kẹt mấy mồi khác
if a.stock ~= b.stock then return a.stock < b.stock end
if a.got ~= b.got then return a.got > b.got end
return a.i < b.i
end)
local chosen
for _, job in ipairs(jobs) do
table.sort(job.missing, function(a, b) return a.have / a.need < b.have / b.need end)
for _, m in ipairs(job.missing) do
if (m.now or not m.req) and (K.Dry[IslandFor(m.it.name) or ""] or 0) < os.clock() and (not chosen or m.now and not chosen.m.now) then chosen = { job = job, m = m } end -- trời đang đúng thì câu con đó trước, kẻo trời đổi
end
end
local wants, names = {}, {}
for i, job in ipairs(jobs) do -- ở đây còn cá để câu thì chỉ tìm server cho mồi đang làm, hết cá rồi thì trời nào cũng được
for _, m in ipairs(job.missing) do
if m.req and not m.now and (i == 1 or not chosen) and not table.find(names, m.req.label) then
table.insert(wants, m.req)
table.insert(names, m.req.label)
end
end
end
names = table.concat(names, ", ")
local hop = Config.KaitunHop and not Config.AutoHopConfirmed and #wants > 0 and K.NextHop - os.clock() < 30 -- vừa vào server này vì sự kiện thì ở lại đã
local stay = chosen and (chosen.m.now or chosen.job == jobs[1]) -- mồi đang làm còn cá câu được ở đây thì chưa đi
local go = hop and not stay and os.clock() >= K.NextHop
local found = K.Found
K.Found = nil
if go and found and os.clock() - found.at < 15 then
K.CastOK = false
Retract()
if FishingGui and FishingGui.Visible then -- cá vừa cắn đúng lúc này: lo cho nó xong đã
K.Found = found
return
end
K.Status = found.label and "Đang sang server có " .. found.label or "Chưa ai báo server có " .. names .. ", đang thử server khác"
UzexFilter.EnterServer(found.job)
K.NextHop = os.clock() + 3 -- còn chạy tới đây là chưa đi được
return
end
if go and weather ~= "" and os.clock() - K.LookAt >= (K.Looking and 60 or chosen and 20 or 4) then
task.spawn(Look, wants, not chosen)
end
if not chosen then
K.CastOK = false
table.clear(K.Targets)
Retract()
K.Status = #wants == 0 and (ready and ready .. ": đủ nguyên liệu, lát nữa chế lại" or #jobs > 0 and "Không thấy cá cắn câu, kiểm tra sức mạnh cần câu" or "Không đọc được công thức mồi") or (hop and "Đang tìm server có " or "Chờ thời tiết: ") .. names
if os.clock() - K.LastWaitNotify > 30 then
K.LastWaitNotify = os.clock()
Notify(K.Status, 4)
end
return
end
local name = chosen.m.it.name
local island = IslandFor(name)
table.clear(K.Targets)
for _, job in ipairs(jobs) do -- giữ luôn mấy con khác đang thiếu ở cùng đảo
for _, m in ipairs(job.missing) do
if (not m.req or m.now) and IslandFor(m.it.name) == island then K.Targets[string.lower(m.it.name)] = true end
end
end
K.Targets[string.lower(name)] = true
K.Status = string.format("%s: farm %s ở %s (%d/%d)", chosen.job.bait, name, island or "chỗ đang đứng", chosen.m.have, chosen.m.need)
.. (hop and (stay and ", xong sẽ tìm server có " or ", chờ server có ") .. names or "")
if K.Isle ~= island then K.Isle, K.Side, K.Bit, K.Bites, K.Quiet = island, false, false, 0, 0 end
if island and (K.Bites >= 60 or K.Quiet > 45) then -- câu hoài không ra con cần, hoặc 45 giây không con nào cắn: đổi chỗ khác trên đảo
if K.Side and not K.Bit then -- cả hai chỗ đều không cắn (cần chưa đủ sức mạnh?): để đảo này lại sau
K.Dry[island], K.Isle = os.clock() + 600, nil
Notify("Không thấy cá cắn câu ở " .. island .. ", kiểm tra sức mạnh cần câu", 6)
return
end
K.Side, K.Bites, K.Quiet = not K.Side, 0, 0
end
local spot = island and (K.Side and KT_SPOTS2[island] or KT_ISLANDS[island])
if spot and (hrp.Position - spot.Position).Magnitude > 12 then
K.CastOK = false
Retract()
hrp.CFrame = spot
K.LastTP = os.clock()
return
end
if not UzexFilter.HoldingRod() then -- vừa vào server hay vừa hồi sinh thì tay chưa cầm cần
K.CastOK = false
task.spawn(UzexFilter.EquipRod)
return
end
K.CastOK = os.clock() - K.LastTP > 0.6
K.Quiet = K.Quiet + 1
end
task.spawn(function()
while task.wait(1) do
pcall(Step)
end
end)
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
local safeCF = UzexFilter.GetBossFarmCFrame and UzexFilter.GetBossFarmCFrame(string.find(lowerNpc, "longdiaohai") ~= nil)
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
Content = npcName .. " chưa xuất hiện trên bản đồ!",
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
Content = targetPlr.Name .. " chưa có nhân vật!",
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
if not menu then return nil end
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
if not target then return nil end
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
local function KeyOf(name)
local ok, key = pcall(function() return Enum.KeyCode[name] end)
return ok and key or Enum.KeyCode.LeftControl
end
local Window = Library:CreateWindow({
Name = "UZEX Hub", Transparency = (tonumber(Config.UITransparency) or 30) / 100, Key = KeyOf(Config.UIKey),
OnClose = function() Env.UzexStop() end,
})
table.insert(OnStop, function()
if unsaved then WriteConfig() end
canSave = false -- tắt các nút để dừng thôi, cài đặt đã lưu vẫn giữ nguyên cho lần mở sau
Window:Destroy()
for key, value in pairs(Config) do
if value == true then Config[key] = false end
end
RunService:UnbindFromRenderStep("UzexUltraMiniGame")
RunService:UnbindFromRenderStep("UzexBarLockLast")
end)
local Tabs = { Home = Window:CreateTab("Trang chủ", "house") }
for _, t in ipairs({
{ "Fishing", "Câu cá", "fishing-hook" }, { "Main", "Nhiệm vụ", "scroll-text" }, { "LimitedEvent", "Sự kiện giới hạn", "gift" }, { "Teleport", "Dịch chuyển", "map-pin" }, { "Hop", "Chuyển server", "server" },
{ "Shop", "Cửa hàng", "shopping-bag" }, { "Upgrade", "Nâng cấp", "chevrons-up" }, { "PVP", "PVP", "swords" }, { "Misc", "Khác", "layout-grid" }, { "Settings", "Cài đặt", "settings" },
}) do Tabs[t[1]] = Window:CreateTab(t[2], t[3]) end
Tabs.Home:CreateBanner({
Title = "UZEX Hub", Content = "Heavyweight Fishing", Button = "Discord",
Callback = function()
local invite = "https://discord.gg/QPux5hHVY"
local copied = type(setclipboard) == "function" and pcall(setclipboard, invite)
Library:Notify({ Title = "UZEX Hub Discord", Content = copied and "Đã chép link mời Discord" or invite, Duration = 3 })
end
})
local HomeStats = Tabs.Home:CreateStatGrid({
{ Key = "Level", Label = "Cấp độ", Icon = "medal", Color = Color3.fromRGB(206, 172, 108) },
{ Key = "Balance", Label = "Tiền", Icon = "coins", Color = Color3.fromRGB(130, 172, 178) },
{ Key = "Session", Label = "Thời gian chơi", Icon = "timer", Color = Color3.fromRGB(150, 182, 150) },
{ Key = "Rod", Label = "Cần câu", Icon = "fishing-rod", Color = Color3.fromRGB(240, 212, 60) },
{ Key = "Crystal", Label = "Crystal", Icon = "gem", Color = Color3.fromRGB(92, 190, 240) },
{ Key = "Essence", Label = "Essence", Icon = "flask-conical", Color = Color3.fromRGB(240, 100, 190) },
{ Key = "Bait", Label = "Mồi", Icon = "worm", Color = Color3.fromRGB(120, 200, 120) },
{ Key = "FishCaught", Label = "Cá đã câu", Icon = "fish", Color = Color3.fromRGB(212, 170, 72) },
{ Key = "Ticket", Label = "Vé", Icon = "ticket", Color = Color3.fromRGB(172, 132, 222) },
{ Key = "TraitReroll", Label = "Trait Reroll", Icon = "dices", Color = Color3.fromRGB(232, 132, 132) },
{ Key = "HeaviestFish", Label = "Cá nặng nhất", Icon = "weight", Color = Color3.fromRGB(236, 166, 50) },
{ Key = "BaseHP", Label = "Máu", Icon = "heart", Color = Color3.fromRGB(226, 90, 90) },
})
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
local feedFn -- cách gửi request đã dùng được lần trước
local feedWhy -- vì sao lần gọi feed gần nhất không được
local function FeedCall(method, path, body) -- path là link đầy đủ thì gọi thẳng link đó
local base = string.find(path, "^https://") and "" or FeedBase()
if not base then return nil end
local payload = body and HttpService:JSONEncode(body) or nil
local function Read(text)
local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
return ok and type(data) == "table" and data or nil
end
local t0, tried, why = os.clock(), {}, nil
for _, fn in ipairs({ feedFn or RequestFn() or false, request or false, http_request or false }) do
if fn and not tried[fn] and os.clock() - t0 < 6 then
tried[fn] = true
local ok, res = pcall(fn, {
Url = base .. path,
Method = method,
Headers = { ["Content-Type"] = "application/json", ["ngrok-skip-browser-warning"] = "1" },
Body = payload,
})
if ok and type(res) == "table" then
local code = tonumber(res.StatusCode or res.Status) or 0
local data = (code == 0 or (code >= 200 and code < 300)) and Read(res.Body)
if data then
feedFn, feedWhy = fn, nil
return data
end
if code >= 100 then -- máy chủ có trả lời rồi, gọi cách khác cũng vậy
feedWhy = "HTTP " .. code
return nil
end
why = tostring(res.StatusMessage or res.Body or "")
else
why = tostring(res)
end
end
end
if method == "GET" and os.clock() - t0 < 6 then
local ok, text = pcall(function() return game:HttpGet(base .. path) end)
local data = ok and Read(text)
if data then
feedWhy = nil
return data
end
if not why or why == "" then why = tostring(text) end
end
why = tostring(why or ""):gsub("^.-:%d+: ", "")
feedWhy = why ~= "" and string.sub(why, 1, 160) or "request"
return nil
end
local BIRD, TURTLE = "Vermilion Birdblood", "Black Tortoise Bloodline"
local ANY = "Sacred Beast" -- NPC chỉ nói "One of the Four Sacred Beasts", chưa biết là chim hay rùa
local NPC_EVENTS = { Taoist = true, Maoshan = true, Spirit = true, [BIRD] = true, [TURTLE] = true, [ANY] = true } -- đứng ở một chỗ
local BEAST_EVENTS = { ["Vermilion Birdblood"] = "vermilion", ["Black Tortoise Bloodline"] = "tortoise" }
local dirtyAt, dirtyFirst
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
local function SureGone(k)
if k.fish then return os.clock() - k.at > 90 end -- con cá sổng rồi có thể được câu lại ngay
if streaming == false or k.bare or os.clock() - k.at > 600 then return true end
local dist = DistanceTo(k.pos)
return dist ~= nil and dist < math.max(200, (k.dist or 0) + 50)
end
local Chat = { heard = {}, lines = {}, sent = {}, total = 0 }
do
local STAY = 600 -- Taoist, Maoshan và Spirit ở lại khoảng 10 phút rồi đi
local NAMES = { -- chữ trong câu -> event
{ " taoist", "Taoist" }, { " mao ?shan", "Maoshan" }, { " spirits? ", "Spirit" },
{ " tortoise", TURTLE }, { " vermilion", BIRD }, { " birdblood", BIRD }, { " sacred beast", ANY },
}
local LEFT = { " has left ", " has gone ", " is gone ", " has vanished ", " has disappeared ", " has despawned ", " has departed " }
local CAME = { " appeared ", " spawned ", " arrived ", " emerged ", " descended ", " awakened ", " awoken ", " has come ", " is here ", " are here ", " s here ", " showed up " }
local GONE = { " left ", " leav", " gone ", " vanish", " disappear", " despawn", " depart", " expire", " ended ", " defeated ", " slain ", " killed " }
local GENERAL = { " will ", " soon ", " about to ", " going to ", " next ", " every ", " each ", " any ", " can ", " may ", " if ", " when ", " except ", " chance ", " tip ", " tips " }
local SOMEONE = { " caught ", " catch", " obtain", " bought ", " purchas", " summon", " unlock", " rolled ", " hooked ", " kg ", " bless", " pray", " reward", " receiv", " quest" }
local COMMON = " god spirit spirits yellow blue green taoist maoshan merchant black tortoise bloodline vermilion birdblood the has have appeared arrived spawned left isle island beginning bamboo fallout sovereign perch frost coconut amber battlefield mistpeak world angler weather mystic reef one of four sacred beast beasts hurry there before it gets away "
local function HasAny(text, words)
for _, w in ipairs(words) do
if string.find(text, w, 1, true) then return true end
end
return false
end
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
function Chat.Read(text)
local t = Words(text):gsub(" have ", " has "):gsub(" before .*", " "):gsub("(%d+ %a+) left ", "%1 ")
t = t:gsub(" %a+ orb ", " orb "):gsub(" %a+ rod ", " rod ")
local foreign = string.find(text, "[\195-\225\227-\233]") ~= nil -- có chữ tiếng Việt, tiếng Trung...
local came = HasAny(t, CAME) and not HasAny(t, { " every ", " tip ", " tips " })
if AboutPlayer(text, t) or (not came and HasAny(t, SOMEONE)) then return nil end
local got, first = { colors = {}, island = UzexFilter.SacredESP.IslandIn(t) }, nil
for _, n in ipairs(NAMES) do
local at = string.find(t, n[1])
if at and (not first or (at < first and n[2] ~= ANY)) then got.event, first = n[2], at end -- ANY xếp cuối: có tên thì lấy tên
end
if not got.event then
return (got.island or foreign or string.find(t, " merchant", 1, true)) and got or nil
end
for _, c in ipairs(got.event == "Spirit" and { "Yellow", "Blue", "Green" } or {}) do
if string.find(t, " " .. string.lower(c) .. " ", 1, true) then table.insert(got.colors, c) end
end
local timed = string.find(t, " in %d") ~= nil -- "leaves in 10 minutes": còn đó, "spawns in 5 minutes": chưa ra
if HasAny(t, LEFT) then
got.kind, got.clear = "stop", true
elseif came then
got.kind, got.clear = "start", true
elseif HasAny(t, GENERAL) then
got.kind = nil
elseif HasAny(t, GONE) then
got.kind = not timed and "stop" or got.island and "start" or nil
elseif got.island and not timed and not foreign then
got.kind = "start"
end
return got
end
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
local SAID = { start = "có ", stop = "hết ", none = "chưa có " }
local function Note(line, got) -- mỗi kiểu câu gửi feed một lần, để biết game nói thế nào
local key = string.lower(line):gsub("%d+", "#")
if got.island then key = key:gsub((string.lower(got.island):gsub(" isle$", "")), "@") end
for _, c in ipairs(got.colors) do key = key:gsub(string.lower(c), "$") end
if not Chat.sent[key] and #Chat.lines < 3 and Chat.total < 30 then
Chat.sent[key], Chat.total = true, Chat.total + 1
table.insert(Chat.lines, { text = Cut(line), key = Cut(key), read = got.kind and SAID[got.kind]
.. (#got.colors > 0 and table.concat(got.colors, "+") .. " " or "") .. got.event .. (got.island and " @ " .. got.island or "") or nil })
end
end
local function Told(name, island, by) -- có câu báo thánh thú đã ra
local still = false
if name == ANY then -- con ở đảo đó đã biết là con nào thì ghi tên con đó
for _, event in ipairs({ BIRD, TURTLE }) do
local h, k = Chat.heard[event], known[event]
local pos = k and k.pos
if h and (not island or not h.island or h.island == island) then
name, by, still = event, h.by, true
elseif pos and (not island or UzexFilter.SacredESP.NearestIsland(pos) == island) then
name, by, still = event, "WorldBoss", true
end
end
end
local h = Chat.heard[name]
local same = h and (not island or not h.island or h.island == island)
Chat.heard[name] = { event = name, island = island or same and h.island or nil, at = os.clock(), by = by,
looked = same and h.looked or nil, peeked = same and h.peeked or nil, told = same and h.told or nil }
if not still then
known[name] = nil -- lần xuất hiện mới, quên chỗ cũ
elseif known[name] then
known[name].at = os.clock()
end
return name
end
function Chat.Look() -- đảo đang có thánh thú mà chưa biết là con nào, cần ghé xem
local h = Chat.heard[ANY]
return h and not h.looked and os.clock() - h.at < STAY and h.island or nil
end
function Chat.Waiting() -- sắp ghé xem, chờ một chút sẽ biết con nào
return Chat.Look() ~= nil and Config.HopAskNpc ~= false and os.clock() - Chat.heard[ANY].at < 40
end
function Chat.Tell() -- báo cho người chơi, mỗi con một lần
if Config.AutoHopConfirmed then return end
for _, event in ipairs({ BIRD, TURTLE, ANY }) do
local h = Chat.heard[event]
if h and h.by and not h.told then
h.told = true
Notify(event, (event == ANY and BIRD .. L(" hoặc ", " or ") .. TURTLE .. " " or "")
.. (h.island and L("đang ở ", "is at ") .. h.island .. "!" or L("đã xuất hiện trong server này!", "has appeared in this server!")), 8)
end
end
end
Chat.Note = Note
local function Hear(line, onScreen)
local got = Chat.Read(line)
if not got or (onScreen and not got.clear) then return end -- chữ trên màn hình có cả nhiệm vụ, mẹo: chỉ nhận câu nói rõ
Note(line, got)
if not got.kind then return end
if got.event == ANY then
if got.kind == "start" then
Told(ANY, got.island, nil)
else -- nó đi rồi, dù là con nào
for _, event in ipairs({ BIRD, TURTLE, ANY }) do Forget(event) end
end
return Touch()
end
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
local function HearAll(text, onScreen)
for line in string.gmatch((text:gsub("<br%s*/?>", "\n"):gsub("<[^>]->", "")), "[^\r\n]+") do Hear(line, onScreen) end
end
pcall(function()
game:GetService("TextChatService").MessageReceived:Connect(function(msg)
if msg.TextSource == nil then pcall(HearAll, msg.Text) end
end)
end)
pcall(function()
Events:FindFirstChild("Notification").OnClientEvent:Connect(function(text)
if type(text) == "string" then pcall(HearAll, text, true) end
end)
end)
-- NPC Chu Tianjiao biết thánh thú đã ra chưa và ở đảo nào, dù nó ở quá xa nên máy chưa tải hình:
-- "One of the Four Sacred Beasts has appeared at Battlefield Isle! Hurry there before it gets away!"
local NOTYET = { " i can feel it ", " approaching ", " don t have any quests ", " maybe you ll find " }
function Chat.Npc(lines, chu) -- chu = false: NPC khác, chỉ nhận đúng câu báo thánh thú
local text, t, kind
for _, line in ipairs(lines) do -- hộp thoại có cả nút bấm, nhiệm vụ: tìm đúng câu cần nghe
line = tostring(line):gsub("<[^>]->", ""):gsub("%s+", " ")
local w = Words(line)
local beast = HasAny(w, { " sacred beast", " tortoise", " vermilion", " birdblood" })
local hurry, isle = string.find(w, " hurry ", 1, true) ~= nil, UzexFilter.SacredESP.IslandIn(w) ~= nil
local now
if string.find(w, " appeared ", 1, true) and ((chu and hurry) or (beast and (hurry or isle))) then
now = "start"
elseif chu and HasAny(w, NOTYET) then
now = "none"
elseif chu and hurry and isle then
now = "start"
end
if not text or (now and not kind) or (now == "start" and kind == "none") then text, t, kind = line, w, now end
end
if not text or (not chu and kind ~= "start") then return nil end
local got = { colors = {}, kind = kind, island = UzexFilter.SacredESP.IslandIn(t), event = ANY }
if kind == "start" then
got.event = string.find(t, " tortoise", 1, true) and TURTLE or HasAny(t, { " vermilion", " birdblood" }) and BIRD or ANY
end
if not AboutPlayer(text, t) then Note((chu and (Chat.far and "Chu Tianjiao (Instant): " or "Chu Tianjiao: ") or "NPC: ") .. text, got) end
local seen = UzexFilter.SacredESP.Bosses()
Chat.saidNo = kind == "none" and os.clock() or kind == nil and Chat.saidNo or nil
if kind == "start" then
Chat.beat = true -- báo lại cho feed ngay là nó còn đó
local name = Told(got.event, got.island, chu and got.event == BIRD and "Dialogue" or "NPC")
for _, event in ipairs({ BIRD, TURTLE, ANY }) do -- NPC nói về con đang có, nên tin cũ về con khác, đảo khác là hết đúng
if event ~= name and not seen[event] then Forget(event) end
end
if not UzexFilter.Asking then Chat.Tell() end
elseif kind == "none" then
local had = os.clock() - (Chat.noneAt or -1e9) > 290 -- hỏi liên tục nhưng "chưa có" thì 5 phút mới nhắc feed một lần
for _, event in ipairs({ BIRD, TURTLE, ANY }) do
if not seen[event] then
had = had or Chat.heard[event] ~= nil or known[event] ~= nil
Forget(event)
end
end
if next(seen) == nil and had then Chat.none, Chat.noneAt = true, os.clock() end
end
if kind then Touch() end
return kind
end
function Chat.IsChu(who)
local name = typeof(who) == "Instance" and tostring(who:GetAttribute("Name") or "") .. " " .. who.Name or tostring(who or "")
return string.find(Norm(name), "chu tianjiao", 1, true) ~= nil
end
local function Strings(v, out, depth)
if type(v) == "string" then
table.insert(out, v)
elseif type(v) == "table" and depth < 3 then
for _, x in pairs(v) do Strings(x, out, depth + 1) end
end
return out
end
function Chat.Listen(name, npc, data)
local chu = Chat.IsChu(name) or Chat.IsChu(npc)
if chu then Chat.npcAt = os.clock() end
pcall(Chat.Npc, Strings(data, {}, 0), chu)
end
pcall(function() Events:FindFirstChild("StartDialogue").OnClientEvent:Connect(Chat.Listen) end)
function Chat.IslandOf(name)
local h = Chat.heard[name]
return h and os.clock() - h.at < STAY and h.island or nil
end
function Chat.Add(events)
local here, spirits = {}, nil
local any = Chat.heard[ANY]
for _, e in ipairs(events) do
if any and BEAST_EVENTS[e.event] and not e.sky and (not e.island or not any.island or e.island == any.island) then
Forget(ANY) -- thấy tận mắt rồi: con NPC báo là con này
Chat.heard[e.event] = { event = e.event, island = any.island or e.island, at = any.at,
by = e.by or (e.event == BIRD and any.by and "Dialogue") or "WorldBoss", told = any.told }
any = nil
end
if BEAST_EVENTS[e.event] and not e.sky and Chat.heard[e.event] then Chat.heard[e.event].at = os.clock() end -- đang thấy nó thì tin còn đúng
if e.event == BIRD and known[BIRD] and known[BIRD].trip and Chat.heard[BIRD] then e.by = Chat.heard[BIRD].by end -- nhờ hỏi Chu Tianjiao mà thấy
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
if os.clock() - h.at >= STAY or (not here[name] and k and (k.pos or k.bare) and not k.fish and SureGone(k)) then
Forget(h.event, h.color) -- hết giờ, hoặc đã thấy tận mắt mà giờ đứng gần đó không còn
elseif not here[name] then
if h.event ~= "Spirit" then
table.insert(events, { event = h.event, island = h.island, heard = math.floor(os.clock() - h.at), by = h.by })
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
local isleOf = setmetatable({}, { __mode = "k" }) -- boss đi ra ngoài tầm tải thì vẫn nhớ nó ở đảo nào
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
local boss = {}
for name, inst in pairs(UzexFilter.SacredESP.Bosses()) do
local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
local pos, island
if part then pos, island = Where(inst:IsA("PVInstance") and inst or part) end
isleOf[inst] = island or isleOf[inst]
boss[name] = true
Chat.seenAt = os.clock()
local fish = UzexFilter.SacredESP.IsFish(inst)
table.insert(events, { event = name, pos = pos, island = isleOf[inst], bare = not part, fish = fish, -- bare: ở xa nên chưa tải hình
by = fish and name == TURTLE and "Fishes" or nil })
end
local key = WeatherNow()
if key then
local beast
for name, word in pairs(BEAST_EVENTS) do
if string.find(key, word, 1, true) then beast = name end
end
if beast ~= Chat.skyOf then Chat.skyOf, Chat.skyAt = beast, os.clock() end
if beast then -- trời còn màu của nó mà NPC đã nói là không có thì nó bị câu rồi
if not boss[beast] and not (Chat.saidNo and Chat.saidNo > Chat.skyAt) then table.insert(events, { event = beast, sky = true }) end
elseif key ~= "clear" and #key >= 3 then
table.insert(events, { event = "Weather", detail = weatherPretty[key] or key })
end
end
return Chat.Add(events)
end
local function SignOf(events)
local parts = {}
for _, e in ipairs(events) do
for _, g in ipairs(e.spirits or { e }) do
table.insert(parts, e.event .. ":" .. tostring(e.detail or g.color or "") .. (g.island and "@" or "") .. (g.heard and "?" .. tostring(g.island) or ""))
end
end
table.sort(parts)
return table.concat(parts, "|")
end
local hooks = {}
local function Hook(key, inst, signals, fn)
local old = hooks[key]
if old and old.inst == inst then return end
if old then
for _, c in ipairs(old.conns) do pcall(function() c:Disconnect() end) end
hooks[key] = nil
end
if not inst then return end
local conns = {}
for _, signal in ipairs(signals(inst)) do table.insert(conns, signal:Connect(fn or Touch)) end
hooks[key] = { inst = inst, conns = conns }
if fn then fn() end
end
local function HookAll()
local children = function(f) return { f.ChildAdded, f.ChildRemoved } end
local npc = workspace:FindFirstChild("NPC")
pcall(Hook, "god", workspace:FindFirstChild("God"), children)
pcall(Hook, "npc", npc, children)
pcall(Hook, "npcGod", npc and npc:FindFirstChild("God"), children)
pcall(Hook, "npcFunction", npc and npc:FindFirstChild("Function"), children)
pcall(Hook, "weather", workspace, function(w) return { w:GetAttributeChangedSignal("Weather") } end)
local boss, ocean = UzexFilter.SacredESP, workspace:FindFirstChild("Ocean")
local function BossCame(d)
if not d or boss.BossOf(d) then
boss.Rescan()
Touch()
end
end
local added = function(f) return { f.DescendantAdded } end
pcall(Hook, "worldBoss", workspace:FindFirstChild("WorldBoss"), added, BossCame)
pcall(Hook, "boss", workspace:FindFirstChild("Boss"), added, BossCame)
pcall(Hook, "oceanBoss", ocean and ocean:FindFirstChild("Boss"), added, BossCame)
pcall(Hook, "fishes", workspace:FindFirstChild("Fishes"), function(f) return { f.ChildAdded } end, BossCame)
local okL, label = pcall(WeatherLabel)
pcall(Hook, "weatherLabel", okL and label or nil, function(v)
return { v:IsA("ValueBase") and v.Changed or v:GetPropertyChangedSignal("Text") }
end)
end
local goal -- vừa bấm một dòng trong danh sách để vào server này tìm event đó
do
local job, event, at = string.match(tostring(Config.HopJoin or ""), "^(.-)|(.-)|(%d+)$")
if job then
Config.HopJoin = ""
SaveConfig()
if string.lower(job) == string.lower(tostring(game.JobId)) and os.time() - tonumber(at) < 180 then
goal, UzexFilter.Kaitun.NextHop = event, os.clock() + 600
end
end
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
local AskNpc
do -- hỏi Chu Tianjiao xem thánh thú đã ra chưa.
-- Instant: gửi thẳng remote cho ông ấy từ chỗ đang đứng, hộp thoại không hiện, 30 giây một lần.
-- Máy chủ không trả lời từ xa thì mới nhảy tới hỏi rồi về đúng chỗ cũ: khoảng 1 giây, camera đứng yên.
-- Ông ấy báo có mà không nói con nào thì tải hình đảo đó về xem, không thấy mới ghé tối đa 4 giây
local SPOT = CFrame.new(-2569.92, 15.74, -1405.49) -- chỗ ông ấy đứng, ở Mystic Reef Isle
local EVERY, QUICK = 480, 30
local due, fails, missed, freeAt, heldAt = bootAt + 20, 0, 0, nil, nil
local far, near, late = false, false, 0 -- far: máy chủ này trả lời từ xa được, near: lần này phải tới tận nơi
local mute -- executor tắt tạm được hộp thoại của game hay không
local leave -- đang hỏi dở mà hub bị đóng thì gọi hàm này để trả mọi thứ về như cũ
table.insert(OnStop, function() if leave then leave() end end)
local askedAt, safe -- phòng hờ: hỏi từ xa xong mà không thả câu được nữa thì bỏ cách này
local function TryFar() -- hai lần liền phải tới tận nơi mới được trả lời thì thôi, 20 lần hỏi mới thử lại
local n = tonumber(Config.HopNpcNear) or 0
return n < 2 or n % 20 == 0
end
local function Prompt()
local npc = workspace:FindFirstChild("NPC")
local chu = FindAtPath({ "NPC", "Function", "Chu Tianjiao" })
local prompt = chu and chu:FindFirstChildWhichIsA("ProximityPrompt", true)
for _, d in ipairs(not prompt and npc and npc:GetDescendants() or {}) do
if d:IsA("ProximityPrompt") and (Chat.IsChu(d.ObjectText) or Chat.IsChu(d:FindFirstAncestorOfClass("Model"))) then return d end
end
return prompt
end
local function Chu() -- model của ông ấy, nil là máy chưa tải
local prompt = Prompt()
return FindAtPath({ "NPC", "Function", "Chu Tianjiao" }) or prompt and prompt:FindFirstAncestorOfClass("Model") or nil
end
local function Beside(prompt)
local model = prompt:FindFirstAncestorOfClass("Model")
local part = model and model:FindFirstChild("HumanoidRootPart") or prompt.Parent
return part and part:IsA("BasePart") and part.CFrame * CFrame.new(0, 0, -5) or SPOT
end
local function Talk()
local menu = MainGui:FindFirstChild("Menu")
return menu and menu:FindFirstChild("Dialogue"), menu
end
local function Floor(char, cf)
local params = RaycastParams.new()
params.FilterDescendantsInstances = { char }
return workspace:Raycast(cf.Position, Vector3.new(0, -12, 0), params) ~= nil
end
local function Blocked(still) -- nil: đang rảnh, "fishing": chỉ vướng con cá đang câu, "busy": đang làm việc khác. still: không phải di chuyển
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hrp or not hum or hum.Health <= 0 or UzexFilter.HopActive or UzexFilter.InTrial()
or (UzexFilter.WhiteTiger and UzexFilter.WhiteTiger.invoking) or char:GetAttribute("Phase2") == true
or Config.AutoBoss or Config.AutoSecretBoss or (Config.FlyEnabled and not still)
or (UzexFilter.HasPendingEventFish and UzexFilter.HasPendingEventFish())
or (UzexFilter.Kaitun and UzexFilter.Kaitun.Crafting) then return "busy" end
if char:GetAttribute("Fishing") == true or FishingGui.Visible or UzexFilter.SkippingFish then return "fishing" end
local talk, v = Talk(), hrp.AssemblyLinearVelocity
if talk and talk.Visible then return "busy" end
if still then return nil end
if hum.SeatPart or hrp.Anchored or hum.MoveDirection.Magnitude > 0.05 or math.abs(v.X) + math.abs(v.Z) > 3
or math.abs(v.Y) > 10 then return "busy" end
return nil
end
local function CloseTalk(done) -- bấm nút Close của game để nó tự dọn, một lần thôi
local talk = Talk()
done.opened = done.opened or (talk ~= nil and talk.Visible)
if not done.opened then return end
local frame = talk:FindFirstChild("ButtonFrame")
for _, b in ipairs(not done.closed and frame and frame:GetChildren() or {}) do
if b:IsA("GuiButton") and b.Name ~= "Template" then
local title = b:FindFirstChild("Title")
local text = title and title:IsA("TextLabel") and title.Text or b:IsA("TextButton") and b.Text or ""
if string.find(string.lower(text), "close", 1, true) then
done.closed = true
done.pressed = type(firesignal) == "function" and pcall(firesignal, b.MouseButton1Click)
break
end
end
end
talk.Visible = false
end
function UzexFilter.Hush() -- vừa tự nói chuyện với NPC: hộp thoại mở ra thì đóng giúp, không thì game giấu nút hoài
task.spawn(function()
local done = {}
for _ = 1, 15 do
if UzexFilter.Asking then return end
pcall(CloseTalk, done)
task.wait(0.1)
end
end)
end
local function ReadTalk()
local talk, out = Talk(), {}
for _, d in ipairs(talk and talk.Visible and talk:GetDescendants() or {}) do
if d:IsA("TextLabel") and d.Visible then table.insert(out, d.Text) end
end
return out
end
local function CanMute() -- thử trên tín hiệu của riêng mình: tắt rồi bật lại được thì mới đụng tới hộp thoại của game
local ok, works = pcall(function()
local ev, n = Instance.new("BindableEvent"), 0
ev.Event:Connect(function() n = n + 1 end)
local c = getconnections(ev.Event)[1]
c:Disable()
ev:Fire()
task.wait(0.1)
local quiet = n == 0
c:Enable()
ev:Fire()
task.wait(0.1)
ev:Destroy()
return quiet and n == 1
end)
return ok and works == true
end
local function AskFar() -- true: ông ấy đã trả lời
local remote, chu = Events:FindFirstChild("StartDialogue"), Chu()
if not remote or not chu then return false end
local t0, off, ear, shown = os.clock(), {}, nil, false
local function Answered() return Chat.npcAt ~= nil and Chat.npcAt >= t0 end
local function Unmute()
for _, c in ipairs(off) do pcall(function() c:Enable() end) end
table.clear(off)
end
UzexFilter.Asking, UzexFilter.HoldCast, Chat.far = true, t0 + 3, true
leave = Unmute
pcall(function()
for _, c in ipairs(getconnections(remote.OnClientEvent)) do -- giấu hộp thoại của game
if c.Enabled ~= false and pcall(function() c:Disable() end) then table.insert(off, c) end
end
ear = remote.OnClientEvent:Connect(Chat.Listen) -- máy nghe của mình cũng vừa bị tắt, nối tạm cái khác
remote:FireServer(chu)
repeat
task.wait(0.03)
local talk = Talk()
shown = shown or (talk ~= nil and talk.Visible)
until shown or Answered() or os.clock() - t0 > 1.2
end)
if ear then ear:Disconnect() end
Unmute()
leave = nil
UzexFilter.Asking, UzexFilter.HoldCast, Chat.far = false, os.clock(), nil
local ok = Answered()
if shown then mute = false end -- không giấu được hộp thoại: từ nay hỏi theo cách cũ
if shown or not ok then
task.spawn(function() -- hộp thoại hiện ra, hoặc trả lời trễ: đóng giúp người chơi
local done = {}
for _ = 1, 40 do
if UzexFilter.Asking then return end
if Answered() and not ok then far, near = true, false end
if shown or Answered() then pcall(CloseTalk, done) end
task.wait(0.05)
end
end)
end
if ok then Touch() end
return ok
end
local function LookAround(there, max, peek) -- đứng ở đảo NPC báo (peek: đứng xa), chờ máy tải hình con thánh thú
local t0, again = os.clock(), 1
repeat
task.wait(0.1)
if os.clock() - t0 > again then
again = again + 1
UzexFilter.SacredESP.Rescan()
end
local ok, events = pcall(CurrentEvents) -- thấy là tự ghép với câu của NPC
for _, e in ipairs(ok and events or {}) do
if BEAST_EVENTS[e.event] and e.pos and DistanceTo(e.pos) then
known[e.event] = { pos = e.pos, dist = peek and 0 or DistanceTo(e.pos), at = os.clock(), fish = e.fish or nil, trip = true }
end
end
until not Chat.Look() or not there() or os.clock() - t0 > max
local h = Chat.heard[ANY]
if h then
if not peek then h.looked = true end
local folder, names = workspace:FindFirstChild("WorldBoss"), {}
for i, d in ipairs(folder and folder:GetChildren() or {}) do
if i <= 4 then table.insert(names, d.Name .. (d:GetAttribute("FishName") and "/" .. tostring(d:GetAttribute("FishName")) or "")) end
end
Chat.Note("WorldBoss @ " .. h.island .. (peek and " (Instant): " or ": ") .. (#names > 0 and table.concat(names, ", ") or "-"), { colors = {}, island = h.island, event = ANY })
end
end
local function Go(look) -- true: đã nghe trả lời, false: không hỏi được, nil: đang bận, để lát nữa. look: khỏi hỏi, chỉ ghé đảo xem
local prompt = Prompt()
if not prompt and not look then
if streaming == false then return false end
pcall(function() LocalPlayer:RequestStreamAroundAsync(SPOT.Position, 3) end)
prompt = Prompt()
end
if Blocked() or (not look and prompt and not prompt.Enabled) then return nil end
local char, cam = LocalPlayer.Character, workspace.CurrentCamera
local hrp, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
local home, view, kind, speed = hrp.CFrame, cam.CFrame, cam.CameraType, hum.WalkSpeed
local freeze = kind ~= Enum.CameraType.Scriptable -- game đang tự lái camera thì để yên cho nó
local okF, stood = pcall(Floor, char, home)
local done, t0 = {}, os.clock()
local talk, menu = Talk()
local function Shown(root) -- những khung đang mở
local list = {}
for _, g in ipairs(root and root:GetChildren() or {}) do
if g:IsA("GuiObject") and g.Visible and g ~= talk and g.Name ~= "Black" and g.Name ~= "Info" then table.insert(list, g) end
end
return list
end
local function ShowAgain(list)
for _, g in ipairs(list) do
if g.Parent and not g.Visible then g.Visible = true end
end
end
local windows, hud = Shown(menu), Shown(MainGui)
local remote, chu = Events:FindFirstChild("StartDialogue"), Chu()
local here = not look and not near and remote and chu and TryFar() -- executor không giấu được hộp thoại: vẫn hỏi từ xa trước
local function Isle() return CFrame.new(UzexFilter.SacredESP.Islands[Chat.Look()] + Vector3.new(0, 4, 0)) end
local place = look and Isle() or here and home or prompt and Beside(prompt) or SPOT
UzexFilter.Asking, UzexFilter.HoldCast = true, t0 + 14
local hold = RunService.Heartbeat:Connect(function()
if not hrp.Parent or hum.Health <= 0 or UzexFilter.InTrial() then place = nil end
if not place then return end
hrp.CFrame = place
hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
if freeze then cam.CFrame = view end
end)
function leave()
hold:Disconnect()
hrp.CFrame = home
if freeze then cam.CameraType, cam.CFrame = kind, view end
end
local function Answered() return Chat.npcAt ~= nil and Chat.npcAt >= t0 end
pcall(function()
if freeze then cam.CameraType = Enum.CameraType.Scriptable end
if look then return end
local function Hear()
local t1, last = os.clock(), ""
repeat
task.wait(0.05)
if not Answered() and os.clock() - t1 > 0.5 then -- không nhận được qua remote thì đọc chữ trên hộp thoại
local lines = ReadTalk()
local text = table.concat(lines, " ")
if #text > 10 and text == last and Chat.Npc(lines, true) then Chat.npcAt = os.clock() end
last = text
end
until Answered() or not place or os.clock() - t1 > 0.9
end
if here then
Chat.far = true
pcall(function() remote:FireServer(chu) end)
Hear()
Chat.far = nil
if Answered() then return end
here, t0 = nil, os.clock()
UzexFilter.HoldCast = t0 + 14
place = place and (prompt and Beside(prompt) or SPOT)
end
repeat
task.wait(0.2) -- cho máy chủ kịp thấy mình đã tới
prompt = prompt or Prompt()
local at = prompt and Beside(prompt)
if at and place and (at.Position - place.Position).Magnitude > 8 then
place = at
elseif at and place then
pcall(function()
local press = prompt.HoldDuration
prompt.HoldDuration = 0
pcall(fireproximityprompt, prompt)
prompt.HoldDuration = press
end)
Hear()
end
until Answered() or not place or os.clock() - t0 > 3.5
end)
pcall(CloseTalk, done)
pcall(CurrentEvents) -- có khi đã thấy tên nó từ xa rồi
if place and Chat.Look() then
pcall(function()
place = Isle()
LookAround(function() pcall(CloseTalk, done) return place end, 4)
end)
end
if place then
place = home
local t2 = os.clock()
repeat
task.wait(0.05)
pcall(CloseTalk, done)
local okN, now = pcall(Floor, char, home)
until not place or os.clock() - t2 > 3 or (os.clock() - t2 > 0.3 and (not okF or not stood or not okN or now)) -- đợi mặt đất tải lại
end
hold:Disconnect()
leave = nil
pcall(function()
if freeze then
cam.CameraType = kind
cam.CFrame = view
end
ShowAgain(windows)
end)
UzexFilter.Asking, UzexFilter.HoldCast = false, os.clock() + 0.3
Chat.Tell()
Touch()
task.spawn(function()
for _ = 1, 20 do -- hộp thoại mở trễ thì vẫn đóng nốt
task.wait(0.05)
pcall(CloseTalk, done)
end
if done.pressed then return end -- game đã tự dọn
pcall(ShowAgain, hud)
if hum.WalkSpeed == 0 and speed > 0 then hum.WalkSpeed = speed end
end)
return Answered(), not here
end
local function Peek(idle) -- nhờ game tải hình đảo đó về máy xem là con nào, khỏi tới nơi
local isle = Chat.Look()
Chat.heard[ANY].peeked, Chat.peeking = true, true
if idle then UzexFilter.HoldCast = os.clock() + 4 end
task.spawn(function()
pcall(function() LocalPlayer:RequestStreamAroundAsync(UzexFilter.SacredESP.Islands[isle], 2) end)
end)
pcall(LookAround, function() return true end, 2.5, true)
if not (idle and Chat.Look()) then
if idle then UzexFilter.HoldCast = os.clock() end
Chat.Tell()
elseif not Blocked() then -- không thấy gì: ghé tới nơi luôn
pcall(Go, true)
end
Chat.peeking = nil
Touch()
end
local function Settled() -- đang biết con nào ở đảo nào rồi thì khỏi hỏi
for name, inst in pairs(UzexFilter.SacredESP.Bosses()) do
if isleOf[inst] or Chat.IslandOf(name) then return true end
end
return false
end
local function Lost() -- vừa thấy tận mắt mà giờ không thấy nữa, từ lúc đó chưa hỏi lại: hỏi xem nó còn không
local seen, at = UzexFilter.SacredESP.Bosses(), Chat.seenAt or 0
for _, event in ipairs({ BIRD, TURTLE }) do
local k = known[event]
if k and (k.pos or k.bare) and not k.trip and not seen[event] and os.clock() - at > 20 and Chat.npcAt < at then return true end
end
return false
end
function AskNpc()
local now = os.clock()
local hunting = Config.AutoHopConfirmed
local idle = hunting or Config.AutoCast or UzexFilter.SecretFarmAllowed() -- đang treo máy
if Config.HopAskNpc == false or serverType == "Private" or not (LocalPlayer.Character and game:IsLoaded()) then return end
if mute == nil then mute = CanMute() end
if askedAt and not safe then
if LocalPlayer.Character:GetAttribute("Fishing") == true then
safe = true
elseif not Config.AutoCast or Blocked(true) then
askedAt = now
elseif now - askedAt > 30 then -- hộp thoại chưa đóng nên máy chủ không cho câu? tới tận nơi hỏi, đóng đàng hoàng
askedAt, near, due, Chat.npcAt = nil, true, now, nil
Config.HopNpcNear = 2
SaveConfig()
end
end
local look = Chat.Look() -- biết đảo mà chưa biết là con nào
if look and streaming ~= false and not Chat.heard[ANY].peeked and Blocked(true) ~= "busy" then return Peek(idle) end
look = idle and look
local still = mute and not look and not near and TryFar() -- hỏi từ xa: không nhảy, không hiện gì, nên đang chơi cũng hỏi được
if not look then
if fails >= 3 then return end
if Chat.npcAt then -- nhảy tới thì hỏi lại chỉ khi đang treo máy, hoặc để xem con đã báo còn không
local on = Chat.heard[BIRD] or Chat.heard[TURTLE] or Chat.heard[ANY]
if now - Chat.npcAt < (still and QUICK or on and idle and EVERY / 4 or EVERY) and not Lost() then return end
if not (still or idle or on) then return end
elseif still or hunting then -- đang tự hop, không ở lại lâu: hỏi sớm, khoan thả câu
due = near and due or math.min(due, bootAt + (goal and 2 or 5))
if hunting and now - bootAt < 25 then UzexFilter.HoldCast = now + 0.6 end
end
if Settled() then return end
end
if now < due and not (look and missed == 0) then return end
local function GoThere() -- không hỏi từ xa được, lần này phải tới tận nơi
near = true
due = hunting and now or math.max(now, bootAt + 20)
end
if still then
local prompt = Prompt()
if prompt and not prompt.Enabled then
due = now + 60
return
end
if not Chu() then -- máy chưa tải ông ấy
if hunting then UzexFilter.HoldCast = now + 4 end
if streaming ~= false then pcall(function() LocalPlayer:RequestStreamAroundAsync(SPOT.Position, 3) end) end
if not Chu() then return GoThere() end
end
end
local why = Blocked(still)
freeAt = not why and (freeAt or now) or nil
if heldAt and (why == "fishing" or now - heldAt > 4) then -- cứ rảnh rồi lại bận: để người ta câu tiếp, lát nữa thử lại
missed = math.min(missed + 1, 8)
due, freeAt, heldAt = now + 60 * missed, nil, nil
return
end
heldAt = heldAt or freeAt
if why ~= "busy" then UzexFilter.HoldCast = now + 0.6 end -- câu xong con này thì khoan thả tiếp
if why or (not still and now - freeAt < 1) then return end -- vừa câu xong thì chờ 1 giây cho game dọn màn hình
freeAt, heldAt = nil, nil
if still then
if AskFar() then
far, fails, missed, late = true, 0, 0, 0
askedAt = askedAt or now
if Config.HopNpcNear ~= 0 then
Config.HopNpcNear = 0
SaveConfig()
end
if Chat.Look() then Peek(idle) else Chat.Tell() end
elseif far then -- lúc nãy được mà giờ không: máy chủ đang chậm, lát nữa hỏi lại
late = math.min(late + 1, 10)
due = os.clock() + 30 * late
elseif mute then
GoThere()
freeAt = now
if idle and due <= os.clock() then UzexFilter.HoldCast = os.clock() + 1 end
end
return
end
local answer, there = Go(look)
if look then
missed = 0
return
end
near = false
if answer then
fails, missed = 0, 0
local n = there and (tonumber(Config.HopNpcNear) or 0) + 1 or 0
if n ~= Config.HopNpcNear then
Config.HopNpcNear = n
SaveConfig()
end
elseif answer == false then
fails = fails + 1
due = os.clock() + 60 * fails
else
due = os.clock() + 60
end
end
end
local function EventPresent(eventName, weatherTarget)
for _, e in ipairs(CurrentEvents()) do
if e.event == ANY and BEAST_EVENTS[eventName] then return true, e.island, true end -- không biết con nào thì cứ ở lại xem
if e.event == eventName then
if eventName ~= "Weather" then return true, e.island or (e.spirits and e.spirits[1].island) end
return CanonicalWeather(e.detail) == CanonicalWeather(weatherTarget)
end
end
return false
end
if goal and BEAST_EVENTS[goal] then
task.spawn(function() -- cho người chơi biết con đó còn ở đây không
while os.clock() - bootAt < 60 do
task.wait(0.5)
local sure = Chat.npcAt or UzexFilter.SacredESP.Bosses()[goal] or os.clock() - bootAt > 25
if sure and not UzexFilter.Asking and not Chat.peeking then
local ok, present, island = pcall(EventPresent, goal)
if ok and present then
if not Chat.heard[goal] and not Chat.heard[ANY] then -- NPC báo thì đã có thông báo rồi
Notify(goal, island and L("đang ở ", "is at ") .. island .. "!" or L("đang có trong server này!", "is in this server!"), 8)
end
return
elseif ok and Chat.saidNo then
Notify(goal, L("ở server này vừa hết rồi, bạn chọn server khác nhé.", "is already gone from this server, please pick another one."), 8)
return
end
end
end
end)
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
local function Doubt(s) return (s.maybe and 2 or 0) + (s.by == "Fishes" and 1 or 0) end
table.sort(out, function(a, b)
if BEAST_EVENTS[eventName] then -- thánh thú có thể bị câu bất cứ lúc nào: chắc chắn hơn, mới thấy hơn thì lên đầu
local da, db = Doubt(a), Doubt(b)
if da ~= db then return da < db end
local ta, tb = tonumber(a.age) or 0, tonumber(b.age) or 0
if ta ~= tb then return ta < tb end
end
local pa, pb = tonumber(a.players) or 0, tonumber(b.players) or 0
if pa ~= pb then return pa < pb end
return (tonumber(a.age) or 0) < (tonumber(b.age) or 0)
end)
return out
end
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
if job == "" then -- để Roblox tự chọn server
TeleportService:Teleport(game.PlaceId, LocalPlayer)
else
TeleportService:TeleportToPlaceInstance(game.PlaceId, tostring(job), LocalPlayer)
end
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
local RefreshList
local joining = false
local function JoinJob(job, eventName)
job = tostring(job)
if job == tostring(game.JobId) then
Notify("Server Hop", L("Bạn đang ở server này rồi.", "You are already in this server."), 3)
return
end
if joining then
Notify("Server Hop", HopErrorText("IsTeleporting"), 3)
return
end
joining = true
if eventName then -- hỏi lại feed ngay trước khi đi, danh sách trên màn hình có thể đã cũ
Notify("Server Hop", L("Đang kiểm tra server...", "Checking the server..."), 2)
local servers = FetchList(eventName)
local still = not servers or #servers >= 50 -- feed chỉ gửi 50 server đầu
for _, s in ipairs(still and {} or FilterServers(servers, eventName, Config.HopListWeather)) do
if tostring(s.job) == job then still = true break end
end
if not still then
joining = false
Notify("Server Hop", eventName .. L(" ở server đó vừa hết, đã làm mới danh sách.", " is gone from that server, the list is refreshed."), 4)
return RefreshList()
end
Config.HopJoin = job .. "|" .. eventName .. "|" .. os.time()
SaveConfig(true)
end
Notify("Server Hop", L("Đang vào server ", "Joining server ") .. string.sub(job, 1, 8) .. "...", 3)
local reason = HopTo(job)
joining = false
if eventName then -- còn chạy tới đây là chưa đi được
Config.HopJoin = ""
SaveConfig()
end
Notify("Server Hop", HopErrorText(reason), 4)
end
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
local function SkipIds() -- server đã ghé trong giờ này, hoặc vừa vào không được
local ids = LoadVisited().ids
for job, at in pairs(retryAt) do
if os.clock() < at then table.insert(ids, job) else retryAt[job] = nil end
end
return ids
end
local function Enter(job) -- qua server mới hub tự chạy tiếp, nên chạy được tới cuối hàm này là chưa đi được
local visited = LoadVisited()
table.insert(visited.ids, job)
SaveVisited(visited)
Config.HopWeatherResumeAt = os.time()
SaveConfig(true)
QueueAutoExecute(false, true)
Notify("Server Hop", L("Đang vào server ", "Joining server ") .. string.sub(job, 1, 8) .. "...", 3)
local reason = HopTo(job)
if reason ~= "GameEnded" and reason ~= "GameNotFound" and reason ~= "Unauthorized" then
table.remove(visited.ids)
SaveVisited(visited)
retryAt[job] = os.clock() + 60
end
Notify("Server Hop", HopErrorText(reason) .. L(" Đang thử server khác...", " Trying another server..."), 3)
task.wait((reason == "Flooded" or reason == "IsTeleporting") and 10 or 1)
end
UzexFilter.EnterServer = Enter
local function HopToEvent(eventName, target)
local tried = false
for _ = 1, 4 do
if not Config.AutoHopConfirmed or Config.HopListEvent ~= eventName then return true, false end
local pick, offline, here = NextServer(eventName, target, SkipIds())
if not pick then return tried, offline, here end
tried = true
Enter(pick)
end
return tried, false
end
function UzexFilter.PublicServers(seen) -- server công khai còn chỗ, ít người xếp trước; rỗng: không lấy được hoặc đã ghé hết
local cursor = ""
for _ = 1, 5 do
local data = FeedCall("GET", "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100" .. cursor)
local open = {}
for _, s in ipairs(data and type(data.data) == "table" and data.data or {}) do
s.playing = tonumber(s.playing) or 0
if s.id and s.id ~= game.JobId and not seen[s.id] and s.playing > 0 and s.playing < (tonumber(s.maxPlayers) or 1) then table.insert(open, s) end
end
table.sort(open, function(a, b) return a.playing < b.playing end)
if #open > 0 then return open end
if not data or (data.nextPageCursor or "") == "" then break end
cursor = "&cursor=" .. data.nextPageCursor
task.wait(0.5)
end
return {}
end
-- Kaitun mồi hỏi server đang có một trong các thời tiết này. any: ở đây hết con để câu rồi,
-- không ai báo thì thử server chưa ghé ("" là để Roblox tự chọn)
function UzexFilter.BaitServer(wants, any)
local seen, servers, t0 = {}, nil, os.clock()
for _, id in ipairs(SkipIds()) do seen[id] = true end
task.spawn(function() servers = FetchList("Weather") or {} end)
while not servers and os.clock() - t0 < 6 do task.wait(0.1) end -- feed treo thì khỏi chờ
for _, want in ipairs(wants) do
local jobs = {}
for _, s in ipairs(servers or {}) do
if s.job and s.job ~= game.JobId and not seen[s.job] and UzexFilter.Kaitun.WeatherOK(s.detail, want.words) then table.insert(jobs, s.job) end
end
if #jobs > 0 then return jobs[math.random(math.min(#jobs, 4))], want.label end -- nhiều người cùng tìm thì không dồn hết vào một server
end
if not any then return nil end
local open = UzexFilter.PublicServers(seen)
return #open > 0 and open[math.random(math.ceil(#open / 2), #open)].id or "" -- server một hai người thường mới mở, chưa kịp có thời tiết
end
local listStatus, serverList
local refreshing, lastRefresh, listed = false, -1e9, 0
function RefreshList(byHand)
if refreshing then return end
refreshing, lastRefresh = true, os.clock()
task.spawn(function()
local eventName = Config.HopListEvent
local target = Config.HopListWeather
local servers = FetchList(eventName)
refreshing = false
if not (serverList and listStatus) then return end
if servers == nil then
listStatus:Set(L("Trạng thái: feed lỗi, đang tự thử lại | ", "Status: feed offline, retrying | ") .. eventName)
if byHand or listed == 0 then
listed = 0
serverList:Set({}, L("Lý do: ", "Reason: ") .. (feedWhy or "?"))
end
if byHand then
Notify("Server Hop", L("Không nối được máy chủ danh sách ", "Cannot reach the list server ") .. tostring(FeedBase())
.. L("\nLý do: ", "\nReason: ") .. (feedWhy or "?"), 12)
end
return
end
local found = FilterServers(servers, eventName, target)
local items = {}
for _, s in ipairs(found) do
local job = tostring(s.job)
local label = (eventName == "Weather") and ("Weather: " .. tostring(s.detail or target))
or tostring(BEAST_EVENTS[eventName] and s.island or eventName) .. (s.maybe and "?" or "")
.. (s.by == "Fishes" and L(" (đang có người câu)", " (being fished)") or "")
table.insert(items, {
Key = job,
Text = string.format("%s | %d/%d | %s%ds | %s", label, tonumber(s.players) or 0,
tonumber(s.max) or 0, s.confirms and ("✓" .. tostring(s.confirms) .. " | ") or "",
tonumber(s.age) or 0, string.sub(job, 1, 8)),
Callback = function() JoinJob(job, eventName) end,
})
end
listStatus:Set(string.format(L("Trạng thái: %d server | %s", "Status: %d server(s) | %s"), #found, eventName))
listed = #items
serverList:Set(items, string.format(L("Chưa ai dùng hub thấy %s ở server khác.",
"No hub user sees %s in another server yet."), eventName))
end)
end
Tabs.Hop:CreateSection("Danh sách Server Hop")
Tabs.Hop:CreateDropdown({
Flag = "HopListEventDropdown",
Name = "Loại sự kiện",
Options = LIST_EVENTS,
CurrentOption = Config.HopListEvent,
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
Callback = function() RefreshList(true) end
})
serverList = Tabs.Hop:AddServerList({ Max = 12 })
serverList:Set({}, L("Đang tải danh sách server...", "Loading the server list..."))
Config.HopFeedReport = true
local lastListFetch, lastWaitNote = 0, 0
task.spawn(function()
while true do
pcall(function()
task.wait(2)
if os.clock() - lastRefresh > 15 and serverList:Shown() then RefreshList() end
local eventName, target = Config.HopListEvent, Config.HopListWeather
local age = os.clock() - bootAt
local first = workspace:GetAttribute("Weather") ~= nil and 4 or 8
local settle = NPC_EVENTS[eventName] and not (BEAST_EVENTS[eventName] and Chat.npcAt) and 20 or 8
local looking = UzexFilter.Asking or Chat.peeking or Chat.Waiting()
if Config.AutoHopConfirmed and not UzexFilter.HopActive and not looking and age > first
and LocalPlayer.Character and game:IsLoaded() then
local function Found(island, maybe)
Config.AutoHopConfirmed = false
Config.HopWeatherResumeAt = 0
UzexFilter.Kaitun.NextHop = os.clock() + 600 -- tìm được sự kiện rồi thì Kaitun mồi khoan hop đi
SaveConfig()
local flag = Library.Flags["AutoHopConfirmedToggle"]
if flag and flag.Set then
pcall(flag.Set, flag, false, true)
end
island = tostring(island or "")
Notify(eventName .. (maybe and "?" or " Found!"), L("Đã dừng tự động hop - ", "Auto hop stopped - ")
.. (maybe and BIRD .. L(" hoặc ", " or ") .. TURTLE or eventName)
.. (island ~= "" and L(" đang ở ", " is at ") .. island .. "!" or L(" đang ở đây!", " is here!")), 6)
end
local present, island, maybe = EventPresent(eventName, target)
if present then
Found(island, maybe)
elseif age > settle and os.clock() - lastListFetch > 4 then
local tried, offline, here = HopToEvent(eventName, target)
lastListFetch = os.clock()
if here then
Found(here.island, here.maybe)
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
local run = string.format("%04x%04x", math.random(0, 65535), math.random(0, 65535))
local function BuildReport(events)
local list, here, unsure = {}, {}, {}
local function Seen(key, pos, bare, fish)
here[key] = true
local k, dist = known[key], DistanceTo(pos)
if not k or (pos and not (k.trip and dist and dist > k.dist + 50)) then -- trip: về chỗ cũ rồi, máy sắp gỡ hình nó
known[key] = { pos = pos, dist = dist, at = os.clock() }
elseif pos then
k.at = os.clock()
end
if bare then known[key].bare = true end -- thấy được từ xa, nên mất là hết thật
if pos or bare then known[key].fish = fish or nil end
if fish then known[key].at = os.clock() end
end
for _, e in ipairs(events) do
local item = { event = e.event, detail = e.detail, island = e.island, heard = e.heard, by = e.by }
for _, g in ipairs(e.spirits or {}) do
if g.color then
item.spirits = item.spirits or {}
table.insert(item.spirits, { color = g.color, island = g.island, heard = g.heard })
else
item.island, item.heard = g.island, g.heard
end
Seen(g.color and "Spirit:" .. g.color or "Spirit", g.pos)
end
if NPC_EVENTS[e.event] and e.event ~= "Spirit" and not e.sky then Seen(e.event, e.pos, e.bare, e.fish) end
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
none = Chat.none and { BIRD, TURTLE } or nil, -- NPC vừa nói là chưa có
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
local ready = dirtyFirst and (now - dirtyAt >= 0.5 or now - dirtyFirst >= 1.5)
if not ready and now - lastLook < 3 then return end
lastLook, dirtyFirst = now, nil
if not CanReport() then return end
if UzexFilter.Asking or Chat.peeking then return Touch() end -- đang xem là con nào, về rồi báo một lần cho đúng
local events = CurrentEvents()
local sign, gap = SignOf(events), now - lastSend
if gap > 15 then minGap = 1.5 end
if sign ~= lastSign or Chat.none then
if gap < minGap then return Touch() end -- vừa gửi xong: lát nữa xem lại
minGap = math.min(minGap * 1.5, 6) -- đổi liên tục thì gửi thưa dần
elseif gap < (Chat.beat and 2 or 45) then
return
end
Chat.beat = nil
lastSign, lastSend = sign, now
if #events == 0 and not reported and #Chat.lines == 0 and not Chat.none then return end
local report = BuildReport(events)
table.clear(Chat.lines)
Chat.none = nil
if FeedCall("POST", "/hop/report", report) then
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
task.spawn(function()
while true do
task.wait(0.25)
pcall(AskNpc)
end
end)
Tabs.Hop:CreateSection("Job ID")
local targetJobId = ""
Tabs.Hop:CreateInput({
Flag = "JobIdInput",
Name = "Job ID",
PlaceholderText = "Nhập Job ID...",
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
Tabs.Settings:CreateSection("Giao diện")
Tabs.Settings:CreateDropdown({
Flag = "LanguageDropdown",
Name = "Language / Ngôn ngữ",
Options = {"Tiếng Việt", "English"},
CurrentOption = Library.Language,
Callback = function(Value)
Library:SetLanguage(Value)
Config.Language = Library.Language
SaveConfig()
end
})
Tabs.Settings:CreateSlider({
Flag = "UITransparency",
Name = "Độ trong suốt giao diện",
Range = {0, 90},
Increment = 5,
CurrentValue = Config.UITransparency,
Suffix = "%",
Callback = function(Value)
Config.UITransparency = Value
SaveConfig()
Window:SetTransparency(Value / 100)
end
})
Tabs.Settings:CreateKeybind({
Name = "Phím thu nhỏ giao diện",
CurrentKeybind = Window.Key,
OnChanged = function(Key)
Window.Key = Key
Config.UIKey = Key.Name
SaveConfig()
end
})
Tabs.Main:CreateSection("Nhiệm vụ hàng ngày")
Tabs.Main:CreateToggle({
Flag = "AutoDailyQuestToggle",
Name = "Tự nhận nhiệm vụ hàng ngày",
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
return false
end
local npc = FindDumbGuy()
if not npc then
Notify("Không tìm thấy Dump Guy.", 3)
return false
end
UzexFilter.Hush()
return (pcall(function() choose:FireServer(DUMB_GUY, 1, "GiveFish", { npc }) end))
end
local function GiveFish()
local slot = GetSlot()
local slotText = tostring(slot)
local state = SlotState(slot)
if state and state.Weight and MAX_LIMIT <= state.Weight then
if not SelectSlot(slotText) then
return false, "Không cầm được cá ở ô " .. slotText
end
task.wait(0.3)
if not HoldingFish() then return false, "Tay chưa cầm cá!" end
if not TeleportToDumpGuy() then return false, "Không tới được chỗ Dump Guy." end
if not InteractWithDumpGuy() then return false, "Không nói chuyện được với Dump Guy." end
return true, state.Name ~= "" and state.Name or "Fish"
end
if state and state.Name ~= "" and state.Name ~= "Inventory" then
MoveFishToInventory(slot)
task.wait(0.3)
end
local list = FishOverWeight(MAX_LIMIT - 1)
if #list == 0 then
return false, "Không có con cá nào từ 2,000,000 kg."
end
local fish = list[1]
if not MoveFishToHotbar(fish.Name, slotText) then
return false, "Không chuyển được " .. fish.Name .. " lên hotbar"
end
task.wait(0.3)
if not SelectSlot(slotText, fish.Name) then
return false, "Không cầm được " .. fish.Name
end
task.wait(0.3)
if not HoldingFish() then return false, "Tay chưa cầm cá!" end
if not TeleportToDumpGuy() then return false, "Không tới được chỗ Dump Guy." end
if not InteractWithDumpGuy() then return false, "Không nói chuyện được với Dump Guy." end
return true, fish.Name
end
task.spawn(function()
while true do
pcall(function()
if Config.AutoGiveFish and not UzexFilter.Asking and not (UzexFilter.Kaitun and UzexFilter.Kaitun.On()) then
local ok, success, message = pcall(GiveFish)
if ok and success then
task.wait(1)
elseif ok and message and not string.find(message, "Không có con cá", 1, true) then
Warn(message)
end
end
task.wait(1)
end)
end
end)
Tabs.Main:CreateSection("Dump Guy")
Tabs.Main:CreateParagraph({
Title = "Đưa cá từ 2,000,000 kg trở lên",
Content = "Dùng con cá đủ nặng đang ở ô đã chọn, không có thì lấy một con từ 2M kg trong túi đồ ra. Mặc định: ô 4."
})
Tabs.Main:CreateSlider({
Flag = "DumpGuyHotbarSlotSlider",
Name = "Ô để cá trên hotbar",
CurrentValue = GetSlot(),
Range = {1, 10},
Increment = 1,
Callback = function(Value)
Config.DumpGuyHotbarSlot = math.clamp(math.floor(tonumber(Value) or 4), 1, 10)
SaveConfig()
end
})
Tabs.Main:CreateButton({
Name = "Đưa 1 con cá >= 2M kg",
Callback = function()
task.spawn(function()
local ok, success, message = pcall(GiveFish)
if ok and success then
Notify("Đã đưa cá: " .. tostring(message), 4)
else
Notify(tostring(ok and message or "Không đưa được cá."), 4)
end
end)
end
})
Tabs.Main:CreateButton({
Name = "Dịch chuyển đến Dump Guy",
Callback = function()
task.spawn(function()
Notify(TeleportToDumpGuy() and "Đã tới chỗ Dump Guy." or "Không tìm thấy Dump Guy.", 3)
end)
end
})
Tabs.Main:CreateToggle({
Flag = "AutoGiveFishToggle",
Name = "Tự động đưa cá >= 2M kg",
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
if not Config.AutoGiveEventFish or UzexFilter.Asking or (UzexFilter.Kaitun and UzexFilter.Kaitun.On()) then return end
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
local choose = Events:FindFirstChild("ChooseDialogueOption")
local given = false
if choose then
pcall(function()
choose:FireServer("Noro Derasu", 1, "GiveFish", { noro })
end)
UzexFilter.Hush()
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
UzexFilter.Hush()
for _ = 1, 10 do
task.wait(0.1)
if fishGone() then given = true break end
end
end
end
if not given then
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
Current = table.clone(Config.AutoGiveEventFishTarget),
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
Name = "Mở khóa tất cả cá (rủi ro)",
Callback = function()
local index = PlayerData and PlayerData:FindFirstChild("Index")
if not index then
pcall(function()
Library:Notify({
Title = "Index",
Content = "Không tìm thấy dữ liệu Index!",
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
Content = "Đã mở khóa " .. counter .. " con cá!",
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
PlaceholderText = "1",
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
PlaceholderText = "1",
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
PlaceholderText = "1",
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
Tabs.Shop:CreateToggle({
Flag = "AutoCraftAllBaitToggle",
Name = "Tự động chế tạo tất cả mồi",
CurrentValue = Config.AutoCraftAllBait,
Callback = function(Value)
Config.AutoCraftAllBait = Value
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
Tabs.Shop:CreateSection("Kaitun mồi")
do
local kt = UzexFilter.Kaitun
local opts = kt and kt.BaitOptions() or { "Tất cả" }
Tabs.Shop:CreateDropdown({
Flag = "KaitunBaitDropdown",
Name = "Mồi cần farm",
Options = opts,
CurrentOption = Config.KaitunBaitName or "Tất cả",
Callback = function(Value)
Config.KaitunBaitName = Value or "Tất cả"
SaveConfig()
end
})
local farm = Tabs.Shop:CreateToggle({
Flag = "KaitunBaitToggle",
Name = "Kaitun mồi (tự farm nguyên liệu + chế)",
CurrentValue = Config.KaitunBait,
Callback = function(Value)
Config.KaitunBait = Value
SaveConfig()
if not Value and kt then
kt.CastOK, kt.OffAt = false, os.clock()
table.clear(kt.Targets)
end
end
})
Tabs.Shop:CreateToggle({
Flag = "KaitunHopToggle",
Name = "Tự hop server tìm nguyên liệu",
CurrentValue = Config.KaitunHop,
Callback = function(Value)
local pressed = Value and not Config.KaitunHop -- mở hub mà nút đã bật sẵn thì không tính là vừa bấm
Config.KaitunHop = Value
SaveConfig()
if pressed then
kt.NextHop = 0
farm:Set(true)
end
end
})
local status = Tabs.Shop:AddLabel("Trạng thái: Tắt")
task.spawn(function()
local opened = false
while task.wait(1) do
local shown = Tabs.Shop.Shown()
if shown and not opened then kt.NextHop = math.max(kt.NextHop, os.clock() + 10) end -- vừa mở mục này: khoan đi, để kịp tắt nút
opened = shown
pcall(function() status:Set("Trạng thái: " .. tostring(kt and kt.Status or "")) end)
end
end)
end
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
local CARD_DISTANCE = 1000
local KEYS = { "Z", "X", "C", "V", "R", "T" }
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local New, Corner, Stroke = Library.New, Library.Corner, Library.Stroke
local function Text(parent, size, stroke, props)
props.BackgroundTransparency, props.Font, props.TextSize = 1, Enum.Font.GothamBold, size
props.TextColor3, props.TextStrokeTransparency = WHITE, stroke
return New("TextLabel", parent, props)
end
local function buildCard(head) -- tên ở trên, sáu kỹ năng xếp một hàng ở dưới; thẻ nằm ở nửa trên của khung nên xa gần gì cũng không che đầu
local gui = New("BillboardGui", nil, {
Name = "UZEXPvpCard", Adornee = head, Size = UDim2.fromOffset(170, 96), AlwaysOnTop = true, MaxDistance = CARD_DISTANCE,
})
local box = New("Frame", gui, {
Name = "Card", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = BLACK, BackgroundTransparency = 0.55,
})
Corner(box, 12)
Stroke(box, 0.82)
local title = Text(box, 10, 0.75, {
Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 11), TextTransparency = 0.1, TextTruncate = Enum.TextTruncate.AtEnd,
})
local slots = {}
for i, key in ipairs(KEYS) do
local image = New("ImageLabel", box, {
Name = "Slot" .. key, Position = UDim2.fromOffset(8 + (i - 1) * 25 + (i > 4 and 6 or 0), 18), Size = UDim2.fromOffset(21, 21),
BackgroundColor3 = BLACK, BackgroundTransparency = 0.5, ScaleType = Enum.ScaleType.Crop, Image = "",
})
Corner(image)
slots[key] = {
image = image, ring = Stroke(image, 0.5), label = Text(image, 10, 0.4, { Name = "Txt", Text = "", Size = UDim2.fromScale(1, 1) }),
key = Text(image, 8, 0, { Text = key, Position = UDim2.new(0, 0, 1, -5), Size = UDim2.new(1, 0, 0, 8) }),
}
end
gui.Parent = head
return { gui = gui, head = head, box = box, scale = New("UIScale", box), title = title, slots = slots, readAt = -1, skills = {}, cooldowns = {} }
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
local indexed = false -- quét tìm icon khá nặng: bật ESP skill mới quét, một lần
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
if not Config.PvpCardESP or not frame then return end
if not indexed then
indexed = true
buildIconIndex()
end
local mine = getSkills(LocalPlayer.UserId)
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
local function Short(name) -- chưa tìm được hình kỹ năng thì viết tắt: "Dragon Slash" -> "DS"
local a, b = string.match(name, "(%w)%w*%W+(%w)")
return a and string.upper(a .. b) or string.sub(name, 1, 3)
end
local function setSlot(s, name, cd)
local has = name ~= nil and name ~= ""
local cooling = has and cd ~= nil and cd > 0
local icon = has and skillIcon(name) or ""
local text = cooling and (cd >= 3 and tostring(math.ceil(cd)) or string.format("%.1f", cd)) or has and icon == "" and Short(name) or ""
local look = cooling and "cooling" or has and "ready" or "empty"
if s.icon ~= icon then s.icon, s.image.Image = icon, icon end
if s.text ~= text then s.text, s.label.Text = text, text end
if s.look ~= look then
s.look = look
s.image.ImageTransparency = cooling and 0.65 or 0.08
s.ring.Transparency = look == "ready" and 0.45 or 0.82
s.key.TextTransparency = has and 0.1 or 0.6
s.key.TextStrokeTransparency = has and 0.2 or 0.8
end
end
local function TagTop(char) -- thẻ nằm ngay trên tên của game, ai có danh hiệu hay guild thì nhấc lên thêm (stud)
local root = char:FindFirstChild("HumanoidRootPart")
local tag, top = root and root:FindFirstChild("EquippedTitle"), 2.6
for name, height in pairs({ GuildFrame = 1.4, Frame = 0.9 }) do
local f = tag and tag:FindFirstChild(name)
if f and f:IsA("GuiObject") and f.Visible then top = top + height end
end
return top
end
local cards = {} -- người chơi -> thẻ kỹ năng trên đầu
local function dropCard(player)
pcall(function() cards[player].gui:Destroy() end)
cards[player] = nil
end
local function stepCard(player, eye)
local char = player.Character
local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
local card = cards[player]
if card and card.head ~= head then
dropCard(player)
card = nil
end
local dist = head and (head.Position - eye).Magnitude or math.huge
if dist > CARD_DISTANCE then return end
if not card then
card = buildCard(head)
cards[player] = card
end
local size = math.clamp(math.floor((1.1 - dist / 400) * 20) / 20, 0.7, 1) -- người ở xa thì thẻ nhỏ bớt cho đỡ rối
if card.size ~= size then card.size, card.scale.Scale = size, size end
local now = os.clock()
if now - card.readAt > 1 then -- kỹ năng ít đổi: mỗi giây đọc lại một lần
card.readAt, card.skills = now, getSkills(player.UserId)
card.title.Text = player.DisplayName
table.clear(card.cooldowns)
local folder = char:FindFirstChild("Skills")
for _, v in ipairs(folder and folder:GetChildren() or {}) do
local key = v:IsA("NumberValue") and tostring(v:GetAttribute("Key") or v.Name):upper()
if key and card.slots[key] and not card.cooldowns[key] then card.cooldowns[key] = v end
end
local more = (card.skills.R or "") ~= "" or (card.skills.T or "") ~= "" -- không có kỹ năng hỗ trợ thì thẻ ngắn lại
if card.more ~= more then
card.more = more
card.box.Size = UDim2.fromOffset(more and 168 or 112, 46)
card.slots.R.image.Visible, card.slots.T.image.Visible = more, more
end
local top = TagTop(char)
if card.top ~= top then card.top, card.gui.StudsOffset = top, Vector3.new(0, top, 0) end
end
for _, k in ipairs(KEYS) do
local cd = card.cooldowns[k]
setSlot(card.slots[k], card.skills[k], cd and cd.Value)
end
end
task.spawn(function()
while task.wait(0.1) do
if Config.PvpCardESP then
local cam = workspace.CurrentCamera
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LocalPlayer and cam then pcall(stepCard, p, cam.CFrame.Position) end
end
end
for p in pairs(cards) do
if not Config.PvpCardESP or not p.Parent then dropCard(p) end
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
return false, string.format("Không đủ: %s (%s/%s) | %s (%s/%s)",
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
local was, now = math.floor(before + 0.5), math.floor(after + 0.5)
if before >= 58 then
content = string.format("Đã tối ưu %d vật thể. FPS đã chạm trần (%d), máy chỉ mát hơn.", optimized, now)
elseif after > before + 1 then
content = string.format("FPS %d -> %d (%d vật thể)", was, now, optimized)
else
content = string.format("Đã tối ưu %d vật thể. FPS vẫn quanh mức %d, nghẽn ở CPU hoặc mạng.", optimized, now)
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
function UzexFilter.CastOff()
Config.AutoCast = false
Library.Flags.AutoCastToggle:Set(false, true)
end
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
if Value then UzexFilter.CastOff() end
SaveConfig()
end
})
Tabs.Fishing:CreateToggle({
Flag = "AutoFarmSecretBossToggle",
Name = "Tự động câu cá Secret Boss",
CurrentValue = Config.AutoFarmSecretBoss,
Callback = function(Value)
Config.AutoFarmSecretBoss = Value
if Value then UzexFilter.CastOff() end
SaveConfig()
end
})
Tabs.Fishing:CreateDropdown({
Flag = "AutoCastMethodDropdown",
Name = "Cách thả câu",
Options = {"Instant", "Delay"},
CurrentOption = Config.AutoCastMethod or "Instant",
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
task.spawn(UzexFilter.EquipRod)
end
task.spawn(function()
while task.wait(0.5) do
pcall(function()
if Config.AutoEquipRod then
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
UzexFilter.CreateFishSearchDropdown({
Tab = Tabs.Fishing,
Flag = "FavoriteFishDropdown",
Name = "Chọn cá",
Options = UzexFilter.FishNames(),
Current = Config.FavoriteFish,
SetSelected = function(list)
Config.FavoriteFish = list
SaveConfig()
end,
})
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
Current = table.clone(type(Config.SkipFishList) == "table" and Config.SkipFishList or {}),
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
task.spawn(UzexFilter.SacredESP.Check)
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
for _, b in ipairs({
{ "Mở nâng cấp kỹ năng", "SkillUpgrade", "Skill Upgrade" }, { "Mở học kỹ năng", "LearnSkill", "Learn Skill" },
{ "Mở giao diện trao đổi", "Exchange", "Item Exchange" }, { "Mở đặc tính", "Trait", "Trait" },
}) do
Tabs.Misc:CreateButton({
Name = b[1],
Callback = function()
local open = OpenMenuFrameRemotely(b[2]) -- nil: game không có bảng này
Library:Notify({ Title = "Giao diện tiện ích", Content = (open and "Đã mở " or open == nil and "Không tìm thấy " or "Đã đóng ") .. b[3], Duration = 2 })
end
})
end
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
local function matchPart(char, part, src) -- true: đã giống, false: chưa khớp, nil: không có bộ phận mẫu
if not (src and src:IsA("BasePart")) then return nil end
pcall(function() part.Color = src.Color end)
if part:IsA("MeshPart") and src:IsA("MeshPart") then
if not sameMesh(part.MeshId, src.MeshId) then
pcall(function() part.MeshId = src.MeshId end)
end
if not sameMesh(part.MeshId, src.MeshId) and part.ApplyMesh then
pcall(function() part:ApplyMesh(src) end)
end
if sameMesh(part.MeshId, src.MeshId) then
pcall(function() part.TextureID = src.TextureID end)
return true
end
return LIMBS[part.Name] == true and swapPart(char, part, src)
end
local sm = part:FindFirstChildOfClass("SpecialMesh")
local ssm = src:FindFirstChildOfClass("SpecialMesh")
if sm and ssm then
local good = true
for _, k in ipairs(SPECIAL_PROPS) do
if not pcall(function() sm[k] = ssm[k] end) then good = false end
end
return good
elseif ssm and part.Name == "Head" then
return (pcall(function() ssm:Clone().Parent = part end))
end
return part:IsA("MeshPart") == src:IsA("MeshPart")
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
local desc, rig
pcall(function() desc = Players:GetHumanoidDescriptionFromUserId(userId) end)
if desc then
pcall(function() rig = Players:CreateHumanoidModelFromDescription(desc, hum.RigType) end)
end
if not rig then
pcall(function() rig = Players:CreateHumanoidModelFromUserId(userId) end)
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
for _, part in ipairs(char:GetChildren()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
local good = matchPart(char, part, getSource(part.Name))
if good ~= nil then
total = total + 1
if good then matched = matched + 1 end
end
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
PlaceholderText = "Roblox / 1",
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
notify("Đã đổi skin (một số bộ phận chưa khớp)")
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
do
local function HopLowServer()
local function Tell(text) Library:Notify({ Title = "Đổi máy chủ", Content = text, Duration = 4 }) end
Tell("Đang tìm máy chủ ít người...")
local best = UzexFilter.PublicServers({})[1]
Tell(best and "Đã tìm thấy máy chủ có " .. best.playing .. " người chơi! Đang dịch chuyển..."
or "Không tìm thấy máy chủ ít người. Đang chuyển đến máy chủ ngẫu nhiên...")
task.wait(0.5)
UzexFilter.HopTo(best and best.id or "")
Tell("Không vào được server này.")
end
Tabs.Misc:CreateSection("Máy chủ")
Tabs.Misc:CreateButton({
Name = "Vào lại máy chủ",
Callback = function()
pcall(function()
Library:Notify({
Title = "Vào lại máy chủ",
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
Callback = HopLowServer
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
Content = ok and "Đã gửi tin nhắn thử." or (info == "invalid" and "Hãy nhập đường dẫn Webhook trước." or "Không gửi được tin nhắn."),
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
return inst:FindFirstAncestor("UZEX Hub") ~= nil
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
local function onCharacter(char)
watchRoot(char)
task.wait(0.5)
applyDisplay(char)
end
local started = false
local function applyAll()
if not started then
if not (Config.HideId or Config.FakeIdEnabled or Config.FakeNameEnabled) then return end
started = true
task.spawn(function() watchRoot(LocalPlayer:WaitForChild("PlayerGui")) end)
for _, name in ipairs({ "PlayerList", "ExperienceChat" }) do
task.spawn(function()
pcall(function() watchRoot(CoreGui:WaitForChild(name, 60)) end)
end)
end
LocalPlayer.CharacterAdded:Connect(onCharacter)
if LocalPlayer.Character then task.spawn(onCharacter, LocalPlayer.Character) end
end
for label in pairs(watched) do
if label.Parent then refresh(label) end
end
applyDisplay(LocalPlayer.Character)
end
Tabs.Misc:CreateSection("Quyền riêng tư")
applyAll()
Tabs.Misc:CreateToggle({
Flag = "HideIdToggle",
Name = "Ẩn ID",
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
local values, found = {}, {}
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
table.clear(found)
end
local function search(keys, exclude)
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
local function resolve(def) -- nhớ chỗ đã tìm, khỏi dò lại cả kho dữ liệu mỗi giây
local hit = found[def.key]
if hit == nil or (hit and not hit.Parent) then
hit = search(def.keys, def.exclude) or false
found[def.key] = hit
end
return hit or nil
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
local stats = HomeStats
if os.clock() - lastScan > 20 then
scan()
end
stats:Set("Session", fmtTime(os.time() - sessionStart))
for _, def in ipairs(STATS) do
local inst = resolve(def)
local shown = "-"
if inst then
shown = fmtNumber(inst.Value) or tostring(inst.Value)
end
stats:Set(def.key, shown)
end
local session = Library.Session
if session and session.fish and not resolve(STATS[7]) then
stats:Set("FishCaught", fmtNumber(session.fish))
end
if not resolve(STATS[9]) then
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
if Tabs.Home.Shown() then
pcall(update)
task.wait(0.7)
end
task.wait(0.3)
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
local missing = 0 -- số cần không có mô hình để hiện
local function rodList()
local list, seen = {}, {}
missing = 0
local function add(name)
if seen[name] then return end
seen[name] = true
if modelOf(name) then list[#list + 1] = name else missing = missing + 1 end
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
local rodVFXHook
local vfxAnchor, vfxDone
local tintHook
local rodVFXHook_scanAt, vfxFails = 0, 0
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
local function animationsOf(name)
local folder = ReplicatedStorage:FindFirstChild("Animations")
return folder and folder:FindFirstChild(name)
end
local function onAnimation(animator, track)
if not Config.FakeRodEnabled then return end
local all = ReplicatedStorage:FindFirstChild("Animations")
local id = track.Animation and track.Animation.AnimationId
local fakeSet, matched, own = animationsOf(Config.FakeRodName), nil, false
for _, a in ipairs(id and all and all:GetDescendants() or {}) do
if a:IsA("Animation") and a.AnimationId == id then
if not matched and has(a.Name, "throw") then lastThrow = os.clock() end
matched = matched or a
own = own or (fakeSet ~= nil and a:IsDescendantOf(fakeSet))
end
end
if not fakeSet or own then return end
if not matched or matched.Name == "Idle" then return end
local other = fakeSet:FindFirstChild(matched.Name, true)
if other and other:IsA("Animation") and other.AnimationId ~= id then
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
local emitters, alive = 0, 0
for _, d in ipairs(holder:GetDescendants()) do
if d:IsA("ParticleEmitter") then
emitters = emitters + 1
if d.Enabled then alive = alive + 1 end
elseif d:IsA("Beam") or d:IsA("Trail") then
alive = alive + 1
end
end
if emitters > 0 and alive == 0 then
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
local castCache, castMiss = {}, {}
local function castTemplate(name)
local key = Config.FakeRodName .. "/" .. name
local hit = castCache[key]
if hit then
if hit.Parent then return hit end
castCache[key] = nil
elseif castMiss[key] and os.clock() < castMiss[key].till then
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
castCache[key], castMiss[key] = result, nil
else -- không có thì tìm thưa dần, vì mỗi lần tìm là quét cả ReplicatedStorage
local gap = math.min((castMiss[key] and castMiss[key].gap or 1.5) * 2, 60)
castMiss[key] = { gap = gap, till = os.clock() + gap }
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
temp:Destroy()
return true
end
if os.clock() - (rodVFXHook_scanAt or 0) < 3 then return false end
rodVFXHook_scanAt = os.clock()
local modelFolder = ReplicatedStorage:FindFirstChild("Model")
local temp = Instance.new("Folder")
for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
if r.Name == Config.FakeRodName and not r:IsDescendantOf(DataFolder)
and not (modelFolder and r:IsDescendantOf(modelFolder))
and not (r.Parent and has(r.Parent.Name, "aura"))
and not string.find(r:GetFullName(), "NPC", 1, true)
and (r:IsA("Folder") or r:IsA("Model") or r:IsA("BasePart") or r:IsA("Configuration")) then
for _, c in ipairs(r:GetChildren()) do
local skip = CAST_EFFECTS[c.Name] or string.sub(c.Name, 1, 5) == "Skill" or c.Name == "Stick"
or c.Name == "RopeJoint" or c:IsA("JointInstance") or c:IsA("Constraint")
or c:IsA("Animation") or c:IsA("LuaSourceContainer") or c:IsA("ValueBase")
if not skip and (c:IsA("Attachment") or isEffect(c) or countFx(c) > 0) then
c:Clone().Parent = temp
end
end
end
end
if #temp:GetChildren() == 0 then
temp:Destroy()
vfxFails = vfxFails + 1
if vfxFails < 4 then return false end
vfxFails = 0
return true
end
transplant(temp, anchor)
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
local linesNew = true -- vừa có dây câu mới, cần quét lại
local function hookCast(character)
if castConn then castConn:Disconnect() end
castConn = character.DescendantAdded:Connect(function(d)
if not fakeActive() then return end
if d:IsA("Beam") then linesNew = true end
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
if not pickAnim then return end
if biteTrack then biteTrack:Stop(0.1) end
biteTrack = hookedAnimator:LoadAnimation(pickAnim)
biteTrack.Priority = Enum.AnimationPriority.Action
biteTrack.Looped = false
biteTrack:Play(0.1)
end
task.spawn(function()
while task.wait(0.1) do
pcall(function()
if not Config.FakeRodEnabled then return end
local character = LocalPlayer.Character
local skills = character and character:FindFirstChild("Skills")
local usingSkill = false
for _, v in ipairs(skills and skills:GetChildren() or {}) do
if v:IsA("NumberValue") and (v:GetAttribute("UsingSkill") or 0) > 0 then usingSkill = true break end
end
if usingSkill then auraHook.since = os.clock() end
setAura(not usingSkill and (Config.FakeAuraAlways or isFishing()))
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
if d:IsA("Beam") then linesNew = true end
if d.Name == "Model" and d:IsA("Model") and d.Parent and d.Parent.Parent == fishes then
task.defer(function()
local mine = d.Parent:FindFirstChild("Buoy")
if mine and mine:IsA("BasePart") and isMyBuoy(mine) then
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
local function lineEnd(realAtt, styleAtt) -- dây thật chưa gắn vào đâu thì lấy tạm điểm cùng tên trên cần giả
if realAtt or not styleAtt or not (rodClone and rodClone.Parent) or styleAtt:FindFirstAncestor("Buoy") then return realAtt end
local m = rodClone:FindFirstChild(styleAtt.Name, true)
return m and m:IsA("Attachment") and m or nil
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
if tintHook then tintHook({ fake }) end
end
fake.Attachment0, fake.Attachment1 = lineEnd(line.Attachment0, style.Attachment0), lineEnd(line.Attachment1, style.Attachment1)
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
local lines, linesAt = {}, 0 -- lines: dây câu của mình -> tên kiểu dây
local function updateLines()
local character = LocalPlayer.Character
local template = fakeActive() and character and castTemplate("Buoy")
if not template then
for real, fake in pairs(lineClones) do
fake:Destroy()
pcall(restore, real)
lineClones[real] = nil
end
linesNew = true
return
end
local mine = "PlayerBeam_" .. LocalPlayer.UserId .. "_"
local function scan(container, inBuoy)
for _, d in ipairs(container and container:GetDescendants() or {}) do
if d:IsA("Beam") and not d:GetAttribute("UzexFake") then
if string.sub(d.Name, 1, #mine) == mine then
lines[d] = string.sub(d.Name, #mine + 1)
elseif inBuoy then
local buoy = d:FindFirstAncestor("Buoy")
if buoy and (container == character or (buoy:IsA("BasePart") and isMyBuoy(buoy))) then
lines[d] = d.Name
end
end
end
end
end
if linesNew or os.clock() - linesAt > 2 then
linesNew, linesAt = false, os.clock()
table.clear(lines)
scan(character, true)
scan(workspace:FindFirstChild("Fishes"), true)
scan(workspace:FindFirstChild("Trash"), false)
end
for line, name in pairs(lines) do styleLine(line, template, name) end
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
Library:Notify({ Title = "Cần giả", Content = #list .. " cần / skin, " .. missing .. " không có mô hình", Duration = 5 })
end })
toggle("FakeRodToggle", "FakeRodEnabled", "Cần giả")
toggle("FakeAuraToggle", "FakeAuraAlways", "Aura cần giả luôn hiện")
toggle("FakeColorToggle", "FakeColorEnabled", "Màu Immortal Rod ss1")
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
Library:Notify({ Title = "Danh hiệu giả", Content = #list .. " danh hiệu", Duration = 4 })
end })
Tabs.Misc:CreateToggle({ Flag = "FakeTitleToggle", Name = "Danh hiệu giả", CurrentValue = Config.FakeTitleEnabled,
Callback = function(v)
Config.FakeTitleEnabled = v
SaveConfig()
apply()
if v and not titles[Config.FakeTitleName] then
Library:Notify({ Title = "Danh hiệu giả", Content = "Không có dữ liệu danh hiệu: " .. tostring(Config.FakeTitleName), Type = "warning", Duration = 5 })
end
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
Tabs.Main.Select()
if #lostRemotes > 0 then
Library:Notify({ Title = "UZEX Hub", Content = "Game vừa đổi, mấy chức năng này tạm nghỉ: " .. table.concat(lostRemotes, ", "), Type = "warning", Duration = 10 })
end
