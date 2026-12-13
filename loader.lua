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
print("[Uzex] build 2026-12-13-r52 (fake rod / title, line 0 stud)")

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
    ["Tự động câu cá Boss"] = "Auto Farm Boss", ["Tự động câu cá Secret Boss"] = "Auto Farm Secret Boss", ["Kích hoạt Secret Boss"] = "Secret Boss Activation", ["Chuyển server"] = "Server Hop", ["Tự động kiểm tra trạng thái"] = "Auto Check Status", ["Tự động chuyển server tìm God Spirit"] = "Auto Hop to God Spirit Server", ["Tự động chuyển server tìm Maoshan"] = "Auto Hop to Maoshan Server", ["Tự động chuyển server tìm Taoist"] = "Auto Hop to Taoist Server", ["Chuyển server ngay (God Spirit)"] = "Hop Now (God Spirit)", ["Chuyển server ngay (Maoshan)"] = "Hop Now (Maoshan)", ["Chuyển server ngay (Taoist)"] = "Hop Now (Taoist)", ["Tìm cá"] = "Search Fish", ["Kiểm tra thời tiết hiện tại"] = "Check Current Weather", ["Cá yêu thích"] = "Favourite Fish", ["Chọn cá"] = "Select Fish", ["Tự động yêu thích cá đã chọn"] = "Auto Favourite Selected Fish", ["Tự động bỏ qua cá"] = "Auto Skip Fish", ["Cá cần bỏ qua"] = "Fishes to Skip", ["Tự động bỏ qua cá đã chọn"] = "Auto Skip Selected Fish", ["Black Tortoise Bloodline - vùng an toàn"] = "Black Tortoise Bloodline - Safe Band",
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
    Corner(o, r or 9)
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
hZeSIinXqqYOh9oNvGAsMLBB3gz7itLHv5hMZoauXcrgEU0bD14pygnfOeC4x+VSKZ/JFDZL5TrHK+qgZHzxuwUZQ6Wj/IRA5ep1XtaFQpnnuaf7+3t1HN4c2EOQsEEE
6eXCMBB38NLr9uCtAl8KoFTfqNdXA+yL0RB7ovf8OdeslkormXxx60EVTNWfHe2hrwBmmiZuyz8C0CVAwClKPb9aanL7EEz1+m69/ngP/kF0m9m2v7/f5DoHPH94AuaB
gQEBAvVaOZWv+pcDQADxoChijz9oP34Eobi6VdwqNzhBHc22v9yzZa4Px4Pjyk820M7B7Aq397i4XijtQFrvVncBwV4DAAAX8Ac8x3e6PJjh7Fy+XPjj9kbuQdwdnilX
p6e/K+qVieDmUpGFbgdsUISxtbUNQXA91IXaXeRZ+mgKCKR97VsugHsM9ZJ/Lqhy74CrP4RU3oQ/3liMYrkKRtjdqdbq1cbTNvjlxckJ0ICg9KdTlduTtcurq9Mr9fKm
Dwgm+q2qSkKX3wcvYAgQBIJye/t292yBwNLR0GQ8vpJk/dP32agKyjNe7uMQ73b3axBEpc2Nwmo+v5JfXV8vFDCrACXsQWR0+S7wEHhfhPj+uJtv/zEe9wcAQ7vECKZA
audwFe4xtsHWdqXJS+q7mViemLFv4Tl9DpaST4fvf3CCciM9F5Tra0Xg9veq1fIWhr+xZVqiUCiao1wuV3f39iFHBEkdjfq/K4I441cLR+PB4Fa96utXw9Fk8udowQpc
vQw2gDzoCP3b2e1uR8N3DEQk6cBk4ytxpC/Mfzc+Gyf82aUq9Z419nbLwP6F9cK6OVbxN2yE4tZOuQo24LqSrILBX6tDiddnRz1wKhihb2j90X8nwFkT9eLshIcasrW1
tQN5cHlr6PKe+srAMdBXgEyG46kiTszJ7xB8RugW4hpboLm/C9gLMNa/DvwfoNadrSoEJQ9uvXw9wkGvKb3hbITfjq/6b2dmKvyh6Vpf7HUPmrs7DwBAi1e0ORrygBoA
3FybqSzKKmbcH0gZyPjwEIzXbgKA0oY5/1cMYA8ITSh51TrHgbMgEbDHL8DaJk+PR33traH2hxiL9la9EkWBb+4sSqo8+YR0QepL75DlE55JUyQgnMd7AO0HBBIP/hJ6
T+tQWqGqLRywurKUN02AfQAAgF15YABVg/ueqoomKdPRG+DB4xtNV69MAIDoptdu80KzXAKn8Zh750p7Kl3qlsuL8wsVU+rkzYt6sbBRxbXy05dc4LuNM0UE25kATASr
uK6sYAtALELFL+/UmzwvKMrAnEvWJEnV8LtjRddHmAwgDHQJPlgqbrfrWzuVPRMA0lviSFYtCuYwHsYLCahbqBZWVqu4UhkQBLqu8HzzXD7kdne+AljHAmNpbXUNO8HM
BdME8nXfJB6IRlF+g4PgiAcOuLr6LwTkVNpp8kLnWaUEYVABlp/hGeQe1BALCA9FhiQWOtwzuI4ocNv5bJ6DKPxrPtVG551nzYuTTgMri63ixp0R8qtrq6vYBCYfgBN4
4VxWNSCUgaQOpDP5ajyYHu9rmnw1+C+OzXoXSLLTatZ2mjvYBZBwc6SJQN0W09e6DrVdVWT8mVaHr+Qz2bI2/0uTBqrQ2Wud9zrNemV7y7RCAdIQEnFtzYwDgGB6lZcu
Ly9VMIDyeiQL4hVk9rFwiwHAmLY6uIJBZa5UajX4tIKD/dNMeCEBAGMx4BWUhaaIXK1arVdXM5lNeYp0oEKuwUs9UFl7u9vbWxtARAVz+tXVtQUdYG4x5YCijsZntze3
snB8BVwkX2galAXQN/3OqQi1imtDRag29jrCovLMhZogWb7yvzmwElWFZ6Apy1C/y0Feg7g4qJ/JkEPt/XrtIY4FMxgKqws2wAB29ppcmxcVddiXjNFUFE6vwAeyMpwo
x7N0eN6UwdFAxjDq1UeQDItcM8QiL1i+454vMD4ZmvS0XC4tVUg3koeKyDchUAT89/t7uw+37urSwgHYAEBGOMcg+oXXBlR3vj8eDweyOpIBuIMxeJj/8gSkxTOOqz3k
jmUD8xz6Syx2BMsPef+dKRQAW8/aGSSPFIV/CmJLEl5wB80n9Ycgtxe1oICLY+nBI5gfyvPZtar20FtDO+CNKSBQQOnwyEV8PFNxpOOSyHeAj4XzG5NogWbKvTPLXQSg
H4wAQsswhodl1efI7L2cvD5vCkO4ysUZhBJ4og4e2tkpP4BiVN599Kj5lOs85y+u1ZEwQbpx+FhF0/HgajQQW4iyJRVwgKrKypkIyd5pPJKVj4upJnJNFC14Kizs8Osi
Fk07mD+4uc04qEyxeo1QU4Kacd1XxIXgbjWfYOEP4mgf9yodYMI32ujqHBlz5akADNK/QtOrI8RaPWsaTnRZuQDK7/K9erM/urvX0Xl5kYaLmzYlrgbv3i0qAjhTQ4Lf
wWZKzWwK7b0aghR93VdeCiZvgernoBOC4OPbMD3o8dHgFLcQPCgMYyiheKP3PmO1R1sDWZaPIQ1Oj3s9vlvrqXdayOiLxf4dgLlpdlNkq9otYFlYYaoaScKV2D7IEynE
ae+0mxtNfaVeYP0HDoW5e6CauyeQgUCDf8gjzPC8iFsKRBH9o7rNGkwa4umxOU5FQHBQU0bzOwBir3ipfBeE2BPYGecQzVAd3kNfNkE52h6OVlHIvvxe0ifaCIY21YZ9
WToDaqjvNzrHx1L/ZggV+AoY3HjLn2ho0EOsPY82nRaS2RiJvd4CAbig12xqCwOAh8VWUelbfuoIDGjFoDYCBEV9D/9T45SDDddHdmL5Wpnpt1OsP6HW/TEEyS13dra3
T2QFF5/puA8lbHJ4com0IxS3BVHFZbHR0RkPkq13DHd/DOHTqQjTRa5pkjGoFF+plkXkfQ/iL+z/3xVtdAnlDKUSdjLse+O1BlId/v3tCE2wHf47noDY++O/s0ymoi70
B05uY4bU97MeStmJ5CZpsVKRzJSDgOkKxyLogRN+rzadfelLDz9sPFBVMwbeGD+zAcghWdG0vmLU2Yg17PU4LG4m1Sz/PqTF2VsNCux08uef0ytExWf1GUz/pwiSUp9t
RnT9DCWd1qjXYbEQkchht9OBUBF60MJInVb15bd5hEKB6w8tmPhS+k9+MJlahwb9g4KiMafVbrFYXNFgen/JIAPolTadTsaTsT4bIJJF5dl0OlNwCVfnzgDqzOOExeK1
WSx2fySud4STF3yv1xPF4/aJUv9GuqgU/U9LuQUe0BCV/84JagJuZQEDIGgoHWHhYhaLj46E0y8vIvYskM0H7HXj01vkCqMqbmRweVGBdpaHL+NO+LTdZrW76dCysldY
2RJANvO9hlFPql/n0Y2Ed4YBaNoQkQy6/foLFCWeoCEujqoGEDSBjhJWm9XmpsN0ODGLWX159AF+/Re2EnL6DZBQugAX1lDKSmT/GwfbW6xOl8ftoeneSjabu8cBcxzW
UcaZRF9tDbdNvemZFpihkGumf2cbjz2Nrs3bEhRjiKIRXyjotttcdJjx0rSFjGzffXCOXtkpFcAIOsTtX2sOGxsNYHPZ3G4/G/H5Y4VM7t79+08BQBUyw48md3epIKNq
pyeScmN5UCqrCTsLiO46I8OYUfYoUkxmOOcllPKHPL54wGEnwkG71Woh2bAg30FYt5Mt6OY1NBteHZNWawrfPsxPhkJeyu9P3c/eu3dvlX/eriPaHpjpd3VHWS8gnz19
qqoDy+9HlVbG6VgG49wZQZ+v0zYfAneBmXV+uBzyu4hIxuO0O51WuLw3FYw2yjrGh9I29xo6UZE+lhG+dxf+gJ0k/Sm/2+2NZGD6e7ktYb+JKHtwCUH7hyf5MO20Mzbn
xpGq/scyHVxNt112Qha/KHJjpqdZK4leQxS+RfPJBhPxkJk06yQcDpvVamOScW+6ss7rOF5s7jSSP00Gp58TOFXsdpudcJPexGoi4PEz93P37mVXuo87yO2go3PNuCPB
+VQnbKTculFvLM3R4OrK63R6EJSJL2nYjIetbtRvQhwY6AMbZNJ0PE06CYIAFGQ0zvrExnqRk1DY5o6jqTY4nS47F7Z3w/BEVpORFBuMrYMBdneKrWPCzoR6X+b/iPPF
6Qh+bmrqreXJdl+cs4TPQQOC5+/ufJuJuMAGmWAK2iMUC40hEnN+hxOGwx3x+2N0GMnVwrrigeRA0qA/3YZMcQVoN+FyuT1UJB2K15YDiUJu5YQN5AWnjQpkkPaFZRQc
EERq1p5ot5arxoYwT5MBrz2OuAtOuUPAuq3WCEo7XOdISyfQZY1OBTEAhyvqc5Okjwwbr6Una06b24ugM6677YSHIhmWcIEBPCE2uLGyQadXt5YIIoMoq83DoMHdpT+/
QjGbP+Kp9A+00VvLsVxev2oFwyG3LY54qLPGwgRuq8WRR2WH3URuoCgbcDqcDkcozZBUOBzypOBG0nYr6arOJoj2BAIRksqkSMLtplyeUPQRiNb8edLu3ERJu8XuzqA7
lfFWR4zNzYQjSBRG2tBy3BPX11AszPpIuw+hFsebNKhRNos1pKGszRqFYJuhFO11AACCSUfJNMTGs8pIhitZKXdKev6qcfrus5F0JtI+MIHHSfjS1cLG+suozZ7pFSir
xe65a72FPkLgt2DCBzcgDgHAUavTWmpUKF8s7LM7gIZnoo75MAzkR53resBhjYFaR9mwBwNwhxLemM71P0A5k5ouq5Xy0GK+1AK2b6OgO+0HC3gcTl/uYal4wNqI8Npm
xg2Xohd2hEHbHX46SXnPjaF4MfyPBcQVX8p1133+JBN0WB30SkvTIcPjdivIICgFAWcUaTO0EsIAnG5PkHp2zR+Jg5sPRsBqsXrpUOI/oI9LtTq/RjJeJ0SIwxncrFSr
Bu0IJxvb7xjCCgGmG3OkZHw2KxFiE1SAB+7qiVcDS4drcY31+zczNpxiKCeAtbnQSEMZu81TxBUh7PKgwY2xESbtGIDLFTTOeketo/lnFljHGkolAok3r5ol6JnqPi8J
AMACoWatvNVxOcPjFy9nWdLmyKBXOnICkdpIH5P0xnA2DHpHsgYuaO3VqvnVUxRjEiHCjqkGYkHPOOzuDWS8Q0m3IwmsXwy77Q6CcDkc0YWmTntM1nPFEtFIfA1Ifn7z
Z5h0Ojwk6XSGajsb7aDdk0aSOE0TDiILROvG1wYaSQYTwC/GZNDjTi7BBe293WppqSQmo8Ew/owVyCyBEm6nM23oM10mXcQsVW9CPXK6CMLhCqWTUfAHnt5idzgIXyjk
JsgAm0pnnDa7nfJ4nM6gupw6cpA+VX6j/F+KcJFJlDBvzmr3MQE2jTkJALQ6ZxjAfr1aLi5VWjTlo4IBvwfo1BZOEn6CNLmDdjsiSRfvA74mwQReyg3ZCMPppjyYmtxe
ygOewQOo2u7zeginFxGsx+FhYJ6+RhJed9Zvs1kdPp8/QHlJBq/WA4ATjju0gGZs1aul8npWj7n8fpphWNptd7kg2/0QhZm1T8tuyuG00T7CwcbDLocr3iuvZ5JskPL4
E17C7fVRwH9eOpHe3I66rEQsFnE5/XGwRcidRZkMijopN0U7gbMYhqYjXi+UD0i0T8OB1Oa6luddvlkvQ4e5tCoQZDASYSJUkHaRhNMTDhPpJIH0SACiiKQcXgYqrMOV
6OjG53edTNzvZhJuT9jnIpk0h5O8yNqsXr836XFSpMPmY9jZmiMbd4GkdBIuZ9DnjUTDwYDbs1Bco4HCAwDc5OxVSqXyRkbxExRTe9FKeOhogCa8dDjonjuDCKVDPqfH
64hEnF7gWrqqKVjca+lIMkWRwIwpLGJvlH7Wa7XFKFc85ATrBWMbCBFky8UEAh5nMBgNUOnnaDMYIGImgNlgeLEA0OX2dsugS/JLG34IW/EWJT1MMBBno1HGa7DAxWgj
RMFdhBNuJgZMC6GtaRMoKmkm7vfHPQl0o82RcTNNOS1EmvEnIw6Pn4pUdBSxLW94WAb8GqAjZAYNWgjubiF6p4PhpSCcWPDSTX23XC5tlbLrDV8QydcdRLsiUW8qk6Jp
9Nzhrumzpz6P2+GJxhNxEmodlMiRps8MzR8KhSkKqdDNAVlKoF696VgiRgFhhmvDv9I276sZpH0mQSUjBINapxPkC96pv8l4MFQUSMMOz9XNpeCtjUypHUqOBVHsUdtK
kkql4sD6IXu4NZqXPC4HEX2Wj0Kp8xYAwVCbzVDcGwq54kibaO+nyjzrsVjpxFqNgZoZ3DbUbbs99QEl2FQSbj5Hzk5PRyjpmy4MACLmz9Fg8B8Lh5+xVXfwKvT2eqYx
TVc4/nhQedmbR0KZRA6hjMPJTk8RXNXBdKosJJGfBifiZwRonfL7wEC6oQ216WkQql40dtrx2xxEEt28cVv84L40m/Yy6K20pR+dIjX7dT0GL6yOByPsgsaT8mrBXMhe
zTSRuNXk1JmqjDe86QQUp3zQ7qURikMxjhRfMSE3zfpy6COCBlZ/5/V5KIxFHx+hhMsCgjU6b3lshDNl9CMWZ7SIpvFYAhwBHXH/+HT6/VLMaDKbzQxLh+9wzdVsFqh8
q1xezbGd/9uoC5J600J0NOVTUCfhcvp8+Qio4mBuHmXcvniUxkymK0MU9LmDAKA/HE6XoRmysmEW5QgbMN8kYbVGYwaqB+I0CxbTteHxEXqZ/tYBfTLXYy3cAcfVV3K5
XLEImVAux6DaSzKaX8nDVCjpys1QImYDFrSDqoEanmD9BEOTIZxJhoAYr5tFxoe+Ik+CWBQn/XEUs9vcbBIEDYVDKEOxwSwW0HgkqKwZAX996wMtHAQBBpBdKeH5yzdR
uyeTi2ZQT85QjCNtGEtxnw3LfZufin7O0FEfSI6IaUUNRT1AAqDfhxOBBZ3JpDzZWQRUStoLdSLBthBKEhFvFRqRZKKUdjnS6OeHlBZz8Q5bILtRKlWru/Ud6D6A0iFa
TtwBewIpKpPCitviCFAhoRqJMsFENG3m0gcUJ8mF1tKNeDIToln3rEqBSom5rLZwFIQEYqE6we+TZiEKo4luPm3Ubm4/LhZFAECn83glCwhWtvCSX/UsxXrg03aWjVME
dFMKirFR/ANgfW92TjMROhps6TxMC0KN9Cx/MIkVZelEmPH4UAb0scfjIf1xGgsaUKsBOkpjneGlU580HRoRWZYHg4EsYEI1LfAELLC0lF0tFUvV3doZy4TtoHVsNFzK
kdVmWTruCwChU34qhhKhMMtG5sZlG69rZDzebUMy1ZYciTEMkZpH7VZ7yBcE2RVpGCBI7TanDxo6K5lkQBZ9fKf/CdknHwH7NnGvbDnotFqt1VzuHnzhPQK1+p7OBki7
xWr3gy+caelcYOJ0kGag+nn92nIwwtBxTAQcVooef2ekyfIcK3kQzq5hETwAfbmfYuJRNJonHXabjQbtYPcGkpC8xmwyvjrt1B/s7J+bT8ksB61Wu7OeW8phJ+DF/2q9
csv6QNgSuLrbY3IZxVmQACGa9PrJzLtAmAll0cxAGjdFm1RgZPS1V7jrSbFRkkIph9UaZP1uwsumoQNiwQI2ggQ5542jdzheJ6P+72eHJ5eLaDQsPAeJWMzdBwhLuVXz
AUjtcStEOCNxr9Nhd2R65YtMkCIciTSYgKRRxM+Gy+Yqis4ZT7whuJA60nsCWqJjrgiCu7UzqbjL7WOezK8Bj81J+KNhhyP4STc3DczxDoAvbDASLeaiY2Xl/m9LS2CF
9dI2mODhLOZ2RjKRAHRjTK+8vx30e33pdNDjpUg96mOYD4sGSu8/8UUWb3RZLkXirkSZsFjdTCYKQcB+huxnHA5/kM6HnQQ2wM9P6a/lAa4FUA1WIQjxV66wvVOr1bkS
44lB4QiDFoqPShIbyWbjST+EIZlI++kYdGOLR3tPfPTiUoqmcUzUnWGsFpsvkma2U/4k6qEo4fCGAjkU9kQE4+/bFGRNN8txG3ywtECwYj4arna3WSqtp7wht4v6jZOT
dGM7Cr2T1+WksnQoZa5JYAATP3NXXFRIV9q34gE69AbZJFr15w0jDWoVchflvPTuz/s0dEno65pq4XsdGPX8IgxzSys7EIfVaqsXDm/KMXfQTYX6J1n6JReFyAp6/HSG
DeeAQITFZYKMufJu0mIqFFmORagQ6Q/F50/CkvHCS5JBF+ilcET9cX68GKpMp5pmYD2AV5637t1fwpG4dH+1XN6pViudBp1ZfkJ5GV8gjgrxw32W8ZF0IhGvMBEB+gRF
MRepoPgo6GtPzxaioGJIXzBmCEkd0T5vDKolSke0Tx++XxPGS9JAh6MPhmo5PjoCYczV8rl797AFlpbWsQ3qtePN7OYyNKIJxpeaV7j/i7FeDx2PJjWGxXdjnONyhCIx
pJ7rCwAcHWtGk3HokqEk6VAovEwi6U6N1DReyJovFgfwkjh0JfqbW3h5q2qWK/Goxx9wLcjE+0smgvuFSrlSr9c6vc5mhg3FkzSowH4yGPNSkRibQnQSDWfGfKJ8gkkZ
UJi6pC0uzkZVEGQRDxXyZ8EjZDTN0tE3JxIy9LvHINri8fBcv1VvdF3VwQJDVTzqdjvcY5wI9+/nAMf9jUp5tw6U2OC2N9OeeJwhGeR3J73eEE2nEXwpN5OpId8CH7Jw
r3OIQDPFE1GUjLERiqLdYcS6oyCYn6DZ7NPM+HlJXB9q+o0GkVS1jId9sQuB2Cov3b+3dM8EsLJR2qnUqtVatVncjHrSUYZw2L1x6GsgBhGTnyv9fn806uNVqgT6COmu
SXgHRjqKUlE6DJYioXGiwf5rCMTr1yfBX8TQbNSH23+PtGZVsWjauC/wbb7T3Fj67T5eVru3tHK/YEZitVJ/WqoG6WwsDH1F3O+jPJEMYmsf+/0BeFKBmRMpQKEpQARQ
WZZjKMUEcANCOYlILOeN/a38mwmoQlG+NQyhDCXVouvjkQwWaLfra7n793IYAdig8KBkpmO92cpTiVQsHo3E/F63K5jV4xJMPnyj4aVcY8GqEm8uFzeSKAmtl88HdJ1I
pBnvP8+v4UdUSNvfg9jULLPpn8Mbsdfj+WY1n8NVEeaHUdwqVbdLjyAdpkl/KBxmoSZ7XQ4qM9fOzV0zEFffnvU3OawRsUUCpMcLPVWMjtC+9J1W+SkC8PSG1MRrzBoA
mI2Hg9PecY9//qS8DIG4MMF98EJJmkFpqNe1RnYpEw1BDLjsrsQnVVWgKzBl6bcF5g0O87GBohRBAoBgfBmjw0utPzMwzG8YCneIdaqmKZbpbAzq5BQ/CuPaZZh46bff
MIJ791e7MWZ+Ui7X6zyXX14LRv1+t80emMmDKchgTfthw4WwdAHB9e6Zj7B7fN5Q5O75jwY1I5JCH7/NfgumUzlO/YwNoSmqxZgboJL6It6R1t7fgplzOA4gGe4V0tBg
POs2q8328+2EN+oLeG12Z8FQ1TkS1bfT729uvryLl1NShM0W8rn9flx6PuLfM3ZnxeRMwPNOG93OZn2eU4y/9Kk+u1HUc4vZI0y0/ku8y6TVAD5awnFwLwdZWdwgbWRq
U2xVytO4K075Ig4nAUrTKGfQhTq9S6vFQyjEHkM5CID2i3sdLnduhuPv95jdSlbkzcb5Vf8aIgcm7Xea5/onfTyZasq5IgkmADQDgpTFEyiMTzZMAHjcu38vvxwCLRlb
E2oo7Ay7vQzpDgbXkVZ2Qq/Rf61/vnu8A5O5CV0FQWqxOBM+kIHQUnVyUafVwSyjV8Uiz0vXqq6PhP2GPMWEONaGkiiLXG0BwHxqiTcb9bj9jUVZNGMxl0/HHVaHm07T
TpvNEYmEPDQT7E3nGSL6CkFDqGMAxi16TjgqE1T0gviLMCGHnaQS6QhhtfqS6b8uzs9eXl5DxCideusC7/eDcY23vx03inmL8SU0h0NFhEh8Vl8gMCnp/ko+lSVBUdvw
kpSLCTG+cJyOCAqK2JkMTgPDvP2UDa8irPmgOXLGQxHS5UuQDpAm8Xjir87JuTwE4uPrTUH7YG7HfK1IPVGRuHIhv2IZz0x6nGMvSCIU51a9tIKjEIfBysrKaiLLmA+t
4HJsNMFS0SRNN5Bgc0bj1+h29uEtehmGNlCCJgxQ2tIsS/s9dN4FQjzNxqCv0Q1d6T6ucwq8mY4nEG8XQk+WhHppo7C+Zun3hxNzEyt+ei1J/AHPP32YN8Pg/gpGsBJN
pwg8fyxB+30R2h9LRT30MmFNsvQy0iYo6YT7pqpR/LTExkZCIRYoi/E4wykolR//0i+4epVT3uIJ9OkfpqdFwdx3Wy2XKxag0KvB2ICiNR1r/VMJJCJw4mpuwQWAIb8U
TaYiLjLBeihQyW5fOJZi8aOTQMTvzcyMJAHtQ4AksZkcQQ/pcrr9CT/pY5kQ+w5yuFrnf8dbBDRzi4pgDrxdEprSTrt7YtHRJ1WURlO8X1abDMzNsM8buwU8+xIu0Eur
mSgbYmPRoNNNEoTTRfrCuBO2Bhg6V9JeF9PxJBGn8LM6ivb5vB63w5WIBCnKz3RqDVF5+wmXnzcQeOrZoSCdy6LQ5jihx7UPut0T2dLBTabQEgdjbTKdjgeqjHcoPKlu
rIAL7q+sADGtggykQAvTbjZOky6CICknqH+3M4x+125HKBJwkdCMuoIhnzfApPyuGCgIF0ULn4Akbt++fm1u4cA7psyXXovj8RaEDi+cyX1Lzawo2tM9WQeRONWhaeyB
TGzWS3lIAgwAEKRBDwa9Xm9GPF2LQJfk8kcYj4PwbbfL5dtll91GMpGAl6J88e3+PEkzAa/TE+kZI009Pzk/PDwzd//ijRSiABq8jXuRTqcnSoqqWjT+botztX49ux1N
Zn/0JaGDFw8frC6ZQXDvXnY1TXs8LrtnuV3pvcwwpNPpplnS5wu/GnXXfdB5xkMe0uNjC7p2+DkFH3S5QvXZFciWi/MTAHCp9PH8wlGnhbfBmkMQL/BamwULelPiG1yx
qc/wDswbBSzU5varhWXwwv2FDWi3x0Emnj2slNtcJuginJ6QPxqk4wlMPqTX7fGyOVylFD3utHsI/9pcHmrDm8sL6Uw4EM5x6D3nQPe0+fZzvtvFe6W111BSLeaTuTtl
/6ikoBkEwhCHInyyUVpdMqvT0r3VdMDtdtJrD8qQO3sF1uUEBNFU1I3XLpxhEAHJUnl9o1TmigGbi/BtIuiVrm9ev75+BRAOTyTh5ORFr9vluyfdEwHv+sB8iNvz7/cx
IaUk4OeWb1+ritjlcT4WVoAPlpZWwAYU6aTSBegeSzWE8h6nNxGKRnHy2Vk/FcnDXwudxk495bC7PRmhdtjdb7dbTx8/evSYe3pwdmbuO5ZfwvcTSbp8pb19qy82Nv+o
Fjh50TlAzAqHkA97W+vARlgmrCdJNxFdX86vNZO+FMoGk+loEJMvwcZT8VdPkpEVVZBEAQxAZqRSqbRVKNxtuMNbvx486nRN10MyXOLTC3fF3PKzYuvri8fbIt5+BunS
hIRcAhtAYYpDo5jNL62srvjx46MIHU+yPl804acp0u9yRXHoyhmHk0zpHVHo7jUePdh5sLNVxBuvzG131fYhOONcXdQw9M8A7jSUrgiKuVsbSLO8BpHwWy67zsIs67ml
5RUhQ9ptVJhNJtPpZNTnI13ucAXB/T3VfXZ3fN4G7Adg/Ie7D3d3iuYuwGJho1h+zB0c8r2epE6/AVD1n7eP3P1AwVvFAYIInFBcvY+rQyFCUMtAj0vZ9c241+UigqlE
MuEPej2+5ETc5/mWknEQ0XmnB8APH+893t19tIt30uIteFt4z1tjv8PBL/EW9LvYtxjql/MFX8zyRWnpQqtzfi5IJ4dcs7Kxivv3fIiIbmRxG38vnwoSDoc/HfMFPGQ4
q7Xb4OIGohyM3u0dwST8/t7e3qNHe48ePnyw9QC+dgFAs3XAC5AAkOx9DMLcRaN2pC97iO60wRf7qPv1tnyB5WKrvlNYWcot5b2e5Vwum8ULmxnW7XAC6ZOe6Ha/hamV
0zKO8KCLt8286PG99t7e48d7eyaAra0K3gfefHogQIG+fY8Xj809cxbQ6DOe0/++i2bxpLXe7ImiAG0Dt19ez+dWlj10IZM1B0h10kl43WR0bXO9WAQFv2OEg7MO3r7Z
5eEv+N5TDADc8PBhtVLd22u2WvyhpI6H+uxru2hR1RE0+w0Z/fPQOtW9rrDYEbpXLqysZQIZvKwKRjAREBTJ5lZyS1i/ZFfSkZX8Sn69CkY7gZDs8TD/owcPHz581KhX
63tNKAAXqjaaGN+6RYuOj2YgvckZv4Cg7u80hZMz8yBJo7ZZxPY3V3OWYEKa8NCZe1kTUi6bS2fgdanIYROA2XrH/N4+JMOjvXq9/rjZ7vAnitlTfb9WjEDmD/rQWdSV
XyD43N9/2MRhLfAdjnvcKK3jaFgyF5Uybir7G54/l70bq9UX5kZlqHUXsiw93cdcCAKk3np2APn3t+3jFggGTcYnbbRa81dGQNePyy0M4RA3UJ1mtbSxmsdratkCHV3N
fJn7Xr5QbpvkAWQrQ/WHf8LT9v7+U77VbOGNt6qq/Tg9BOGCdSS8FatV6f8KgSHVKpwkC4cQ3ODcA/OsQGE1D6yIV1WWV/JrG5V9YUFd8PK7Yu5NxAJQeMHz3Ta3mF/9
8MMpCvUrE6rAOTMkb3Po1xDqVV4BCDD/IT57w7UaTby7dBesi88B4QM3PEyHz9vATDeQ432QAeZ5pwOu3RGla02bfOcBQ1C/o2JdUUQV6ZXtW/TDRt/vIYgPqx0RFFsX
A3jeuTuCxOHtclBkIO4O8c2fSydQbQDDjXp5KV/gisIDNZj777XZ5NteLk77oRYYyql8/Am1i8I/EMLdG50rbXfUvsBxXXOXHojHDtwbZD7eM9gDANKZJJ6ImONub281
FW+CFcEA/BE0IoORNvvG+eod93xXjIbiaW+E1M2K8cPGwi/9pzlu6hslYSQfwqT8c4gFvMiJ7x5KxokIt6uc48Mei1NYWIuqommA7rEynIyn8y8XMpDEGz9Xw09I7/WO
QJBUNhX066GUC2VxpEAwdviDFois3rEgCWe4zEuy8vul+nrxTAZUuHarvnqBM/JcAfWnfXeszxCkfy7HJy2upaOjQutfEBjC5vqO9FbFzgWK7vXMnfN4pz6+4xv1bnoY
QxDk4lHPdD7Q/vyrXXVBRb/QA0qjVZORWqzo/wJBbxYKNeXDG+lEAAv3YHJRBNJRMAbty8CrsdfX+PzZ6AfygXc8/93VLT/Fu1pr1aFXqW1e/gsCpNULG00VhJuMTzcB
4Yn4lOPFNSSfNn371rQ/hvAa/0DT3n387m+FDf6Hx3Z/v73HjYaGhO+z4R/GxYONIg/t3M0lPl5p2l+70W5G2AEmANMW+J35oP8b9GpR/ZGK/35tvtKqSGhSfWog419C
oVMsVFVz/VfF2gIPvHI1wUciF/Pr5vHI77lf46rCDyRj/M0FZiDsdBrgBq6m/RsCuJlCUdLN0yF4xpubL4cg714xEWj6h++PLXF/zy/Lz/uJ8evtbqfTMJBYG/6Nkb59
GIJaKBU5QDABq6vaG5gYe2D05Tjm7e0PwQdsr/9wgV+6ABNPvXOyq6F+S/6lB+6CcaPWn44h8r6kHkzdH5qHtn6cXtf0f6Z4yy8m6LSVioImLfHfIhEaSr60Leq3t+/v
jp9OJ9qbxVHU98ZX8a+Nxm9/6ctfAUBia1gT0EdRmv9rNkDelngIA5zsb/HBurujsNpXjd0/Ph1MPhr/aEEDB+GvsJ03tXoPfVIk498R6J0qp+ngg4m+cMNoAn0XWGBx
RmGkDadT49eetPwL67dmHR4/j/sfNjCUZgtuWFucTsCnoM1xd2fz2Xg8+f8DgNSW0ergBwH/wwbGsCfAfKMP5sR38+sfF1E3xgcB/p5q/zsGFsePjV4PixX9fyCYXPbH
hv4lADTtzgZ4/hEA+vEc0Q9ojH8FgPrCJ17Gi1x/i6EffvBpNuj3B8Z0NAL/382OAcz0yXg81o35fG6e34F25IczRfhn/w/MXyr24VdYjAAAAABJRU5ErkJggg==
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
            Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.Element,
            Text = "", AutoButtonColor = false, Parent = Side,
        })
        Corner(btn, 8)
        local txt = Label({
            Text = name, TextColor3 = Color3.fromRGB(140, 140, 140),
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
            Tween(txt, { TextColor3 = on and Theme.OnAccent or Color3.fromRGB(140, 140, 140) })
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
                Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10),
                BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                ScrollBarImageColor3 = Theme.Accent, ScrollBarImageTransparency = 0.6,
                CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = panel,
            })
            New("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

            local items = {}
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
                local h = n * ITEM_H + (n - 1) * GAP + 10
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
                else
                    if Window.OpenDD == closeSelf then Window.OpenDD = nil end
                    blocker.Visible = false
                    if instant then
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

            local function rebuild()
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
                paint()
            end
            rebuild()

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
                rebuild()
                if open then place() end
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
    function tab:CreateServerList(o)
        return tab:AddServerList(o or {})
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
    HopAutoCheck = false,
    AutoHopGodSpirit = false,
    AutoHopMaoshan = false,
    AutoHopTaoist = false,
    AutoHopVermilion = false,
    AutoHopTortoise = false,
    AutoHopWeather = false,
    SelectedWeather = "Thunderstorm",
    HopWeatherDelay = 5,
    HopWeatherResumeAt = 0,
    HopListEvent = "Taoist",
    HopListWeather = "Thunderstorm",
    AutoHopConfirmed = false,
    HopFeedReport = true,
    HopFeedUrl = "http://78.154.103.15:17017",
    CastDelay = 0.3,
    AutoReel = false,
    AutoMiniGame = false,
    BossHitDelay = 35,
    BossMode = "Normal",
    AutoBoss = false,
    AutoSecretBoss = false,
    AutoSkill = false,
    SkillOrder = {"Z", "X", "C", "V"},
    AutoSell = false,
    AutoSellMethod = "Spam",
    SellDelay = 1,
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
    PvpShowSkills = true,
    PvpShowItems = true,
    AntiAFK = true,
    FullBright = false,
    NoFog = false,
    LoopSpeedEnabled = false,
    WalkSpeed = 30,
    NoclipEnabled = false,
    InfJumpEnabled = false,
    FlyEnabled = false,
    FlySpeed = 2,
    FlyKeybind = "F",
    FlyKeybindEnabled = true,
    NoclipKeybind = "J",
    NoclipKeybindEnabled = true,
    DisableAllKeybinds = false,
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

local lastCaughtBossTick = 0
local lastCaughtFishName = ""

do
    local repEv = Events:FindFirstChild("ReplicateFishCaught")
    if repEv and repEv:IsA("RemoteEvent") then
        repEv.OnClientEvent:Connect(function(charModel, fishName)
            if charModel == LocalPlayer.Character then
                lastCaughtBossTick = os.clock()
                lastCaughtFishName = tostring(fishName or "")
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
        local hpObj = fishObj:FindFirstChild(LocalPlayer.UserId .. "_PlayerHealth")

        local lastScale = 0.5
        local lastHp = hpObj and hpObj.Value or 100
        local lastFishVal = fishObj:IsA("ValueBase") and fishObj.Value or 0
        local hadFinalPhase = false
        local lastFinalHp = 1

        while fishObj.Parent and (FishingGui and FishingGui.Visible) do
            bossSummonTick = os.clock()
            if hpObj then
                lastHp = hpObj.Value
            end
            if fishObj:IsA("ValueBase") then
                lastFishVal = fishObj.Value
            end
            if fishObj:GetAttribute("FinalPhase") == true then
                hadFinalPhase = true
            end
            if fishObj:GetAttribute("FinalPhaseHP") ~= nil then
                lastFinalHp = tonumber(fishObj:GetAttribute("FinalPhaseHP")) or lastFinalHp
            end
            if FishingBar then
                lastScale = FishingBar.Position.X.Scale
            end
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
        local all = o.Options
        local filter = ""
        local dropdown

        local function toList(value)
            local out = {}
            if type(value) == "table" then
                for _, v in ipairs(value) do out[#out + 1] = v end
            elseif type(value) == "string" and value ~= "" then
                out[1] = value
            end
            return out
        end

        local function visibleOptions()
            if filter == "" then return all end
            local pinned, out = {}, {}
            for _, n in ipairs(o.Pinned or {}) do pinned[n] = true end
            for _, n in ipairs(all) do
                if pinned[n] or string.find(string.lower(n), filter, 1, true) then
                    out[#out + 1] = n
                end
            end
            return out
        end

        o.Tab:CreateInput({
            Flag = o.Flag .. "Search",
            Name = "Tìm cá",
            Placeholder = "Nhập tên cá...",
            Finished = false,
            Callback = function(Value)
                filter = string.lower((tostring(Value or ""):gsub("^%s+", ""):gsub("%s+$", "")))
                if not dropdown then return end
                local visible = visibleOptions()
                dropdown:Refresh(visible, true, true)

                local chosen, inVisible = {}, {}
                for _, n in ipairs(visible) do inVisible[n] = true end
                for _, n in ipairs(o.GetSelected()) do
                    if inVisible[n] then chosen[#chosen + 1] = n end
                end
                if o.Multi then
                    dropdown:Set(chosen, true)
                else
                    dropdown:Set(chosen[1] or visible[1], true)
                end
            end
        })

        dropdown = o.Tab:CreateDropdown({
            Flag = o.Flag,
            Name = o.Name,
            Options = all,
            CurrentOption = o.Current,
            MultipleOptions = o.Multi == true,
            AllowNone = false,
            Callback = function(Value)
                local picked = toList(Value)
                if o.Multi then

                    local shown = {}
                    for _, n in ipairs(visibleOptions()) do shown[n] = true end
                    local merged = {}
                    for _, n in ipairs(o.GetSelected()) do
                        if not shown[n] then merged[#merged + 1] = n end
                    end
                    for _, n in ipairs(picked) do merged[#merged + 1] = n end
                    picked = merged
                end
                o.SetSelected(picked)
            end
        })
        return dropdown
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
    local pendingSkillKey = nil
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
            pendingSkillKey = nil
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
                        pendingSkillKey = currentKey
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

local lastTicketQuestTime, GetBuyableBaits
do
lastTicketQuestTime = 0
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

local function GetZengTianguoPart()
    local npcFolder = workspace:FindFirstChild("NPC")
    local funcFolder = npcFolder and npcFolder:FindFirstChild("Function")
    local giver = funcFolder and funcFolder:FindFirstChild("Zeng Tianguo")
    if giver then return giver end
    return workspace:WaitForChild("NPC", 9e9):WaitForChild("Function", 9e9):WaitForChild("Zeng Tianguo", 9e9)
end

local function GetActiveZengTianguoQuest()
    local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
    if not pData then return nil end
    local qFolder = pData:FindFirstChild("Quest")
    local mainFolder = qFolder and qFolder:FindFirstChild("Main")
    local containers = {
        mainFolder,
        qFolder,
        pData
    }
    for _, c in ipairs(containers) do
        if c then
            for _, child in ipairs(c:GetChildren()) do
                if child:IsA("Folder") or child:IsA("Configuration") then
                    local lower = string.lower(child.Name)
                    if string.find(lower, "zeng", 1, true) and string.find(lower, "tianguo", 1, true) then
                        return child
                    end
                end
            end
        end
    end
    local mg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
    local mq = mg and mg:FindFirstChild("Menu") and mg.Menu:FindFirstChild("Quest") and mg.Menu.Quest:FindFirstChild("Menu") and mg.Menu.Quest.Menu:FindFirstChild("Main_Quest")
    if mq then
        for _, child in ipairs(mq:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible and child.Name ~= "Template" then
                local lower = string.lower(child.Name)
                if string.find(lower, "zeng", 1, true) and string.find(lower, "tianguo", 1, true) then
                    if mainFolder then
                        return mainFolder:FindFirstChild(child.Name) or child
                    end
                    return child
                end
            end
        end
    end
    return nil
end

local function IsZengTianguoQuestCompleted(zq)
    if not zq then return false end
    local infoMain = Info and Info:FindFirstChild("MainQuest")
    local questInfo = nil
    if infoMain then
        local qMod = infoMain:FindFirstChild(zq.Name) or infoMain:FindFirstChild("Zeng Tianguo") or infoMain:FindFirstChild("Zeng Tianguo Quest")
        if qMod then
            pcall(function()
                questInfo = require(qMod)
            end)
        end
    end

    local hasObjectives = false
    for _, child in ipairs(zq:GetChildren()) do
        if child:IsA("NumberValue") then
            hasObjectives = true
            local targetVal = nil
            if questInfo and questInfo[tonumber(child.Name)] then
                targetVal = tonumber(questInfo[tonumber(child.Name)][2])
            elseif zq:FindFirstChild("Objective") then
                local objVal = zq.Objective:FindFirstChild(child.Name)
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

    if not hasObjectives then
        local mg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
        local mq = mg and mg:FindFirstChild("Menu") and mg.Menu:FindFirstChild("Quest") and mg.Menu.Quest:FindFirstChild("Menu") and mg.Menu.Quest.Menu:FindFirstChild("Main_Quest")
        local frame = mq and (mq:FindFirstChild(zq.Name) or mq:FindFirstChild("Zeng Tianguo") or mq:FindFirstChild("Zeng Tianguo Quest"))
        if frame then
            local qFrame = frame:FindFirstChild("Quest")
            if qFrame then
                local allGreen = true
                local foundStats = false
                for _, stat in ipairs(qFrame:GetChildren()) do
                    if stat:IsA("TextLabel") and stat.Name ~= "Title" and stat.Visible then
                        foundStats = true
                        if stat.TextColor3 ~= Color3.fromRGB(144, 255, 110) then
                            allGreen = false
                            break
                        end
                    end
                end
                if foundStats then
                    return allGreen
                end
            end
        end
    end

    return hasObjectives
end

local function HideZengTianguoDialogueUI()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local mg = pg and pg:FindFirstChild("MainGui")
    local menu = mg and mg:FindFirstChild("Menu")
    local dialogue = menu and menu:FindFirstChild("Dialogue")
    if dialogue and dialogue.Visible then
        local nameLabel = dialogue:FindFirstChild("Name", true) or dialogue:FindFirstChild("NPCName", true) or dialogue:FindFirstChild("Title", true)
        local dName = nameLabel and tostring(nameLabel.Text) or ""
        if dName == "" or string.find(dName, "Zeng", 1, true) or string.find(dName, "Tianguo", 1, true) then
            dialogue.Visible = false
        end
    end
end

local StepSmartZengTianguoQuest
do
    local lastActionTick = 0

    local function InteractZengTianguo(giver)
        local g = giver or GetZengTianguoPart()
        if not g then return end
        local args1 = {
            [1] = "Zeng Tianguo",
            [2] = 1,
            [3] = "Quest",
            [4] = {
                [1] = g
            }
        }
        local args2 = {
            [1] = "Zeng Tianguo",
            [2] = 1,
            [3] = "AcceptQuest",
            [4] = {
                [1] = g,
                [2] = "Zeng Tianguo Quest"
            }
        }
        pcall(function()
            ChooseDialogueOption:FireServer(unpack(args1))
        end)
        task.wait(0.3)
        pcall(function()
            ChooseDialogueOption:FireServer(unpack(args2))
        end)
        HideZengTianguoDialogueUI()
        lastActionTick = os.clock()
    end

    function StepSmartZengTianguoQuest()
        local now = os.clock()
        if now - lastActionTick < 3 then
            return
        end

        local zq = GetActiveZengTianguoQuest()
        if zq then
            if IsZengTianguoQuestCompleted(zq) then
                local giver = GetZengTianguoPart()
                if giver then
                    InteractZengTianguo(giver)
                end
            end
            return
        end

        local giver = GetZengTianguoPart()
        if giver then
            InteractZengTianguo(giver)
        end
    end

    pcall(function()
        local startDialogueEvent = Events:FindFirstChild("StartDialogue")
        if startDialogueEvent and startDialogueEvent:IsA("RemoteEvent") then
            startDialogueEvent.OnClientEvent:Connect(function(dialogueName, npcModel)
                if not Config.AutoZengTianguoQuest then return end
                if tostring(dialogueName) == "Zeng Tianguo" or (npcModel and npcModel.Name == "Zeng Tianguo") then
                    HideZengTianguoDialogueUI()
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
    Main = Window:CreateTab({ Name = "Chính", Icon = "home" }),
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
                and game.PrivateServerId == "" and tostring(game.JobId) ~= "" then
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

local FlyToggleObj, NoclipToggleObj

Tabs.Main:CreateSection("Bán cá")

Tabs.Main:CreateToggle({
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

Tabs.Main:CreateDropdown({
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
        if not Value then
            lastTicketQuestTime = 0
        end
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

FlyToggleObj = Tabs.Settings:CreateToggle({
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

NoclipToggleObj = Tabs.Settings:CreateToggle({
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
        if inst:GetAttribute("UzexFake") or inst:FindFirstAncestor("UzexFakeVisual") then return end -- hiệu ứng cần giả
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

Tabs.Main:CreateSection("Câu cá")

Tabs.Main:CreateToggle({
    Flag = "AutoReelToggle",
    Name = "Khóa thanh bắt cá",
    CurrentValue = Config.AutoReel,
    Callback = function(Value)
        Config.AutoReel = Value
        SaveConfig()
    end
})

Tabs.Main:CreateToggle({
    Flag = "AutoCastToggle",
    Name = "Tự động thả câu",
    CurrentValue = Config.AutoCast,
    Callback = function(Value)
        Config.AutoCast = Value
        SaveConfig()
    end
})

Tabs.Main:CreateToggle({
    Flag = "FilterBossFishToggle",
    Name = "Tự động câu cá Boss",
    CurrentValue = Config.FilterBossFish,
    Callback = function(Value)
        Config.FilterBossFish = Value
        SaveConfig()
    end
})

Tabs.Main:CreateToggle({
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

Tabs.Main:CreateDropdown({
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

Tabs.Main:CreateDropdown({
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

Tabs.Main:CreateSlider({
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

Tabs.Main:CreateToggle({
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

    Tabs.Main:CreateToggle({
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

Tabs.Main:CreateSection("Cá yêu thích")

do
    local favNames = UzexFilter.FishNames()
    table.insert(favNames, 1, "No Selection")
    UzexFilter.CreateFishSearchDropdown({
        Tab = Tabs.Main,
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

Tabs.Main:CreateToggle({
    Flag = "AutoFavoriteFishToggle",
    Name = "Tự động yêu thích cá đã chọn",
    CurrentValue = Config.AutoFavoriteFish,
    Callback = function(Value)
        Config.AutoFavoriteFish = Value
        SaveConfig()
    end
})

Tabs.Main:CreateSection("Tự động bỏ qua cá")

UzexFilter.CreateFishSearchDropdown({
    Tab = Tabs.Main,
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

Tabs.Main:CreateToggle({
    Flag = "AutoSkipFishToggle",
    Name = "Tự động bỏ qua cá đã chọn",
    CurrentValue = Config.AutoSkipFish,
    Callback = function(Value)
        Config.AutoSkipFish = Value
        SaveConfig()
    end
})

Tabs.Main:CreateSection("Kỹ năng")

Tabs.Main:CreateToggle({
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

    SkillDropdown = Tabs.Main:CreateDropdown({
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

Tabs.Main:CreateSection("Boss")

do
    local bossModes = {"Normal", "Hard", "Nightmare"}
    if not table.find(bossModes, Config.BossMode) then
        Config.BossMode = "Normal"
    end

    Tabs.Main:CreateDropdown({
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

Tabs.Main:CreateToggle({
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

Tabs.Main:CreateToggle({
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

Tabs.Main:CreateToggle({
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

Tabs.Main:CreateSlider({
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

Tabs.Main:CreateSection("Vị trí")

Tabs.Main:CreateButton({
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

Tabs.Main:CreateToggle({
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

Tabs.Main:CreateButton({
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

    -- Lưu giá trị gốc để khôi phục khi tắt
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

    -- ===== Đọc dữ liệu từ game =====
    local function modelOf(name)
        local folder = ReplicatedStorage:FindFirstChild("Model")
        if not folder or name == "" then return nil end
        return folder:FindFirstChild(name) or folder:FindFirstChild(name, true)
    end

    -- Gộp: cần trong Info.Inventory, skin trong Info.Skin / SkinExist, và mọi model có Stick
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

    -- Lấy mọi title trong Info.Player_Title (chờ tối đa 10s nếu chưa tải xong)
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

    -- ===== Cần giả =====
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
    local lineClones = setmetatable({}, { __mode = "k" }) -- dây thật -> dây giả theo skin
    local lineWatched = setmetatable({}, { __mode = "k" })
    local rodVFXHook -- gắn hiệu ứng quanh cần của skin (gán sau khi có castTemplate/transplant)
    local vfxAnchor, vfxDone
    local tintHook -- tô màu ngay cho hiệu ứng vừa tạo (gán ở phần chỉnh màu bên dưới)

    -- Clone từng con riêng lẻ thì Beam/Trail vẫn trỏ về Attachment GỐC trong ReplicatedStorage => không hiện.
    -- mapTree ghi nhớ gốc -> bản sao, relink trỏ lại Attachment0/1 sang bản sao.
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
    local auraModel, auraAnchor -- hiệu ứng aura của cần giả: chỉ gắn vào cần khi đang câu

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
            -- dây câu: không bao giờ ẩn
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

    -- Ẩn thân cần thật (Stick) + mọi hiệu ứng trong Tool; giữ phao và dây câu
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
            -- hiệu ứng được thêm lúc ném cần cũng bị ẩn ngay
            rodConns[#rodConns + 1] = real.DescendantAdded:Connect(function(d)
                task.defer(function()
                    if watchedRod == real and d.Parent then hideOne(real, d) end
                end)
            end)
        end
    end

    -- Hiệu ứng (aura) của cần giả lấy từ ReplicatedStorage.RodAura, gắn vào thân cần
    -- Vị trí mặt đất dưới chân nhân vật (tâm RootPart trừ độ cao hông), kèm RootPart để hàn
    local function feetCFrame(fallback)
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (root and hum) then return fallback, nil end
        return root.CFrame, root -- tâm thân người chơi (không còn dưới chân)
    end

    local function addAura(holder, realAnchor)
        local folder = ReplicatedStorage:FindFirstChild("RodAura")
        local source = folder and folder:FindFirstChild(Config.FakeRodName)
        if not source then
            -- không có RodAura: tìm mục cùng tên cần giả nằm trong thư mục có chữ "aura"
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
        -- Skill2 là hiệu ứng chiêu, không hiện khi chỉ cầm cần
        for _, d in ipairs(aura:GetChildren()) do
            if string.sub(d.Name, 1, 5) == "Skill" then d:Destroy() end
        end
        local all = aura:GetDescendants()
        all[#all + 1] = aura
        -- vòng xoáy/aura nằm dưới chân người chơi, không gắn vào cần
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
        -- mặc định ẩn: chỉ gắn lên cần (setAura) khi đang câu cá
        auraModel, auraAnchor = aura, realAnchor
    end

    -- Đổi animation ném/kéo cần sang animation cùng tên của cần giả
    local hookedAnimator, animConn
    local lastThrow = 0
    local biteAt = 0 -- lần cuối cá cắn / kéo cá (bật aura cần)
    local function animationsOf(name)
        local folder = ReplicatedStorage:FindFirstChild("Animations")
        return folder and folder:FindFirstChild(name)
    end
    local function onAnimation(animator, track)
        if not Config.FakeRodEnabled then return end
        -- nhận ra animation ném theo mọi bộ Animations trong game, kể cả khi cần thật không có bộ riêng
        local all = ReplicatedStorage:FindFirstChild("Animations")
        local id = track.Animation and track.Animation.AnimationId
        for _, a in ipairs(id and all and all:GetDescendants() or {}) do
            if a:IsA("Animation") and a.AnimationId == id then
                if has(a.Name, "throw") then
                    lastThrow = os.clock()
                elseif has(a.Name, "pull") or has(a.Name, "reel") or has(a.Name, "catch") then
                    biteAt = os.clock() -- kéo cá: giữ aura
                end
                break
            end
        end
        local fakeSet = animationsOf(Config.FakeRodName)
        if not (fakeSet and track.Animation) then return end
        local trackId = track.Animation.AnimationId
        -- tên animation (Throw / Pull / Waiting...) tìm trong mọi bộ Animations, kể cả khi cần thật không có bộ riêng
        local matched
        for _, a in ipairs(all and all:GetDescendants() or {}) do
            if a:IsA("Animation") and a.AnimationId == trackId then
                if a:IsDescendantOf(fakeSet) then return end -- đã là animation của cần giả
                matched = matched or a
            end
        end
        if not matched or matched.Name == "Idle" then return end
        local other = fakeSet:FindFirstChild(matched.Name, true)
        if other and other:IsA("Animation") and other.AnimationId ~= trackId then
            local new = animator:LoadAnimation(other)
            new.Priority, new.Looped = track.Priority, track.Looped
            new:Play()
            -- giữ track gốc chạy (game vẫn nhận sự kiện) nhưng gần như vô hình
            task.defer(function() track:AdjustWeight(0.01, 0) end)
            track.Stopped:Once(function() new:Stop() end)
        end
    end
    -- Tướng đứng: phát Animations.<cần giả>.Idle khi đang cầm cần và không ném/kéo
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

    -- Đang đi / nhảy / rơi / bơi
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

    -- id animation của mọi cần trong Animations (làm mới mỗi 15s, tránh quét liên tục)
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

        -- Đi thì dùng animation bình thường, đứng mới phát tư thế của skin
        if isMoving() then
            if stance.IsPlaying then stance:Stop(0.15) end
            restoreIdle()
            return
        end

        local ids = knownRodIds()
        idsOf(fakeSet, ids)
        local generic = ReplicatedStorage:FindFirstChild("RodIdle")
        if generic and generic:IsA("Animation") then ids[generic.AnimationId] = "Idle" end

        local busyRod = false
        for _, track in ipairs(hookedAnimator:GetPlayingAnimationTracks()) do
            local id = track.Animation and track.Animation.AnimationId
            local kind = id and ids[id]
            if track ~= stance and kind then
                if kind == "Idle" then
                    if id ~= idle.AnimationId then
                        stance.Priority = track.Priority
                        dimmed[track] = true
                        track:AdjustWeight(0.01, 0.1)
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
        -- Part/Model chứa hiệu ứng nằm cạnh Stick (không nằm trong Stick) cũng phải mang theo
        local extraEffects = {}
        if stickTemplate ~= template then
            for _, c in ipairs(template:GetChildren()) do
                if c ~= stickTemplate then
                    if c:IsA("Attachment") or isEffect(c) then
                        extraEffects[#extraEffects + 1] = c
                    elseif c:IsA("BasePart") or c:IsA("Model") or c:IsA("Folder") then
                        for _, inner in ipairs(c:GetDescendants()) do
                            if isEffect(inner) then
                                -- chỉ chép khối chứa hiệu ứng, bỏ qua phần thân cần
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
        for _, d in ipairs(holder:GetDescendants()) do
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
        end
        for _, item in ipairs(parts) do
            local part = item[1]
            part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, false, true
            part.CFrame = realAnchor.CFrame * item[2]
            local weld = Instance.new("WeldConstraint")
            weld.Part0, weld.Part1 = realAnchor, part
            weld.Parent = part
        end
        addAura(holder, realAnchor)
        if tintHook then tintHook(holder:GetDescendants()) end
        hideReal(real)
        holder.Parent = char
        rodClone, rodSource, rodFake = holder, real, Config.FakeRodName
        vfxAnchor, vfxDone = anchor, false
        tryVFX()
        -- Script của skin đã bị xoá nên emitter kiểu "Enabled=false + EmitCount" không tự phát nữa: phát lại định kỳ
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

    -- ===== Danh hiệu giả + ẩn guild =====
    -- Game: HumanoidRootPart.EquippedTitle { PlayerName, Frame.Title, GuildFrame.Title }
    local fakeObject, fakeName, hiddenFrame, hiddenGuild
    local raisedGuild -- guild được nâng lên khi danh hiệu fake đứng riêng (không có danh hiệu thật)
    local function unraiseGuild()
        local guild = raisedGuild
        raisedGuild = nil
        local o = guild and originals[guild]
        if o and o.Position ~= nil then
            pcall(function() guild.Position = o.Position end)
            o.Position = nil -- chỉ trả vị trí, không đụng các thuộc tính khác (vd. Visible của "Ẩn guild")
        end
    end
    local titleConn
    local hiddenContent = {} -- phần tử của danh hiệu thật được làm trong suốt (giữ nguyên chỗ trong layout)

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

    -- Mẫu danh hiệu của game để chữ "None" làm placeholder: đừng để nó đè lên tên/danh hiệu
    local function isNoneText(label)
        return label:IsA("TextLabel") and string.lower((string.gsub(label.Text, "%s+", ""))) == "none"
    end
    local function clearNone(obj, titleName, equipped)
        local realName = equipped and equipped:FindFirstChild("PlayerName", true)
        for _, d in ipairs(obj:GetDescendants()) do
            if d.Name == "PlayerName" and realName and d ~= realName and not realName:IsDescendantOf(obj) then
                d:Destroy() -- bản sao tên trong mẫu, tên thật đã có sẵn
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
    local GUI_HIDE_PROPS = { "BackgroundTransparency", "TextTransparency", "TextStrokeTransparency", "ImageTransparency", "Transparency" }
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
                -- game đặt lại độ trong suốt (ví dụ khi cập nhật chữ) thì ép ẩn lại ngay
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
                -- đặt đè lên khung thật (không chiếm thêm chỗ trong layout) để tên không bị đẩy lên
                fakeObject.AnchorPoint = Vector2.zero
                fakeObject.Position, fakeObject.Size = UDim2.new(0, 0, 0, 0), UDim2.fromScale(1, 1)
                fakeObject.Visible = true
                fakeObject.Parent = real
            elseif equipped then
                -- chưa trang bị title: chèn khung title vào EquippedTitle để tên - title - guild xếp như khi có title thật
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
            -- không tắt Visible (khung biến mất làm layout co lại, tên bị đẩy lên): chỉ làm trong suốt nội dung
            hideOneGui(real)
            for _, d in ipairs(real:GetDescendants()) do hideOneGui(d) end
            if not titleConn then
                -- phần tử mới được game thêm vào danh hiệu thật cũng bị ẩn ngay
                titleConn = real.DescendantAdded:Connect(function(d)
                    task.defer(function() if fakeObject then hideOneGui(d) end end)
                end)
            end
        end
        pcall(clearNone, fakeObject, name, equipped)
        -- Không có title thật: nếu EquippedTitle xếp bằng Position (không có UIListLayout) thì title chiếm chỗ cũ của guild,
        -- guild đẩy xuống dưới title (đúng thứ tự tên - title - guild). Có UIListLayout thì layout tự xếp.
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

    -- ===== Hiệu ứng ném cần: nằm ngay trong nhân vật (Slash, Break, Buoy, RodVFX) =====
    local CAST_EFFECTS = { Slash = true, Break = true, Buoy = true, RodVFX = true }

    local function fakeActive()
        local value = PlayerData:FindFirstChild("FishingRod")
        return Config.FakeRodEnabled and Config.FakeRodName ~= "" and value
            and tostring(value.Value) ~= Config.FakeRodName
    end

    -- :Emit() vẫn bắn hạt khi Enabled=false, nên phải làm trong suốt luôn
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

    -- Tìm hiệu ứng cùng tên trong mọi mục mang tên cần giả (Animations, RodAura, Model...)
    local castCache, castMissAt, castPrinted = {}, {}, {}
    local function castTemplate(name)
        local key = Config.FakeRodName .. "/" .. name
        local hit = castCache[key]
        if hit then
            if hit.Parent then return hit end
            castCache[key] = nil
        elseif castMissAt[key] and os.clock() - castMissAt[key] < 3 then
            return nil -- vừa quét mà chưa thấy: thử lại sau 3s thay vì nhớ "không có" mãi
        end
        local result, bestScore = false, -1
        for _, rod in ipairs(ReplicatedStorage:GetDescendants()) do
            if rod.Name == Config.FakeRodName and not rod:IsDescendantOf(DataFolder) then
                for _, d in ipairs(rod:GetDescendants()) do
                    if d.Name == name and (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Folder")) then
                        -- cùng tên có thể nằm ở Model (không có hiệu ứng) và Animations (có hiệu ứng): lấy bản nhiều hiệu ứng nhất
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
        if tintHook then tintHook(all) end -- có màu ngay từ hạt đầu tiên
        for _, d in ipairs(all) do
            if d:IsA("ParticleEmitter") and not d.Enabled then
                d:Emit(tonumber(d:GetAttribute("EmitCount")) or 10)
            end
        end
    end

    -- Hiệu ứng phao: đặt đúng tâm phao thật (giống cần thường), không dùng độ lệch của mẫu skin
    local function inBuoy(inst)
        return inst.Name == "Buoy" or inst:FindFirstAncestor("Buoy") ~= nil
    end

    local function markFake(copy)
        local all = copy:GetDescendants()
        all[#all + 1] = copy
        for _, d in ipairs(all) do d:SetAttribute("UzexFake", true) end
        return all
    end

    -- Part/Model của cần giả không có ở cần thật (vd. Slash.2, Slash.Sonic): chép cả khối và hàn vào dst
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

    -- Hiệu ứng quanh cần: mỗi skin một kiểu, lấy từ mục RodVFX của skin (hoặc ReplicatedStorage.VFX.<cần>)
    rodVFXHook = function(anchor)
        local template = castTemplate("RodVFX")
        if template then
            transplant(template, anchor)
            print("[Uzex] RodVFX applied from " .. template:GetFullName() .. " (fx=" .. countFx(template) .. ")")
            return true
        end
        local folder = ReplicatedStorage:FindFirstChild("VFX")
        local rod = folder and folder:FindFirstChild(Config.FakeRodName)
        if not rod then return false end
        local temp = rod:Clone()
        for _, c in ipairs(temp:GetChildren()) do
            if CAST_EFFECTS[c.Name] or string.sub(c.Name, 1, 5) == "Skill" then c:Destroy() end
        end
        transplant(temp, anchor)
        print("[Uzex] RodVFX applied from VFX/" .. Config.FakeRodName .. " (fx=" .. countFx(temp) .. ")")
        temp:Destroy()
        return true
    end

    -- Hiệu ứng ném cần: dựng nguyên khối Slash của skin tại chỗ Slash thật rồi tự phát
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
        -- vòng xoáy đặt dưới chân: lấy vị trí mặt đất dưới nhân vật, giữ hướng của Slash thật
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
            -- hiệu ứng có thể nằm sâu (vd. HumanoidRootPart.Break)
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
                -- aura (RodVFX) đã gắn sẵn trên cần giả
                local template = top.Name ~= "RodVFX" and castTemplate(top.Name)
                if template and top.Name == "Slash" and top:IsA("BasePart") and template:IsA("BasePart") then
                    task.delay(0.05, function()
                        if os.clock() - lastThrow > 3 then return end -- chỉ cầm cần: không phát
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

    -- Aura của cần giả chỉ hiện khi đang câu (ném cần / thả câu / kéo cá), cầm cần bình thường thì ẩn
    local AURA_TAIL = 2.5 -- giây giữ aura sau khi cá hết cắn / kéo xong
    local biteBuoy
    local function isFishing()
        local now = os.clock()
        if biteBuoy and biteBuoy.Parent then
            biteAt = now
            return true
        end
        if char and char:GetAttribute("Fishing") then return true end -- dây đang thả
        return now - biteAt < AURA_TAIL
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

    -- Animation lúc cá cắn: lấy từ Animations.<cần giả> trong data game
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
                setAura(Config.FakeRodEnabled and (Config.FakeAuraAlways or isFishing()))
            end)
        end
    end)

    -- Hiệu ứng nước lúc cá cắn: workspace.Fishes.<id>.Buoy (chỉ ẩn phao gần mình)
    local function isMyBuoy(buoy)
        -- 1) dây của phao mang tên PlayerBeam_<UserId>_...: nhìn là biết của ai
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
        -- 2) sát phao của chính mình (phao trong nhân vật)
        if ownBuoy and ownBuoy.Parent and (buoy.Position - ownBuoy.Position).Magnitude < 30 then return true end
        -- 3) phao vừa tạo chưa được đặt vị trí (gần gốc toạ độ): chỉ tính là của mình khi mình vừa ném cần
        return buoy.Position.Magnitude < 5 and os.clock() - lastThrow < 3
    end
    -- Đang câu: gắn hiệu ứng phao của cần giả lên phao và phát lại liên tục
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
            -- cá cắn: Model con cá xuất hiện trong Fishes.<id> (cùng id với phao của mình)
            if d.Name == "Model" and d:IsA("Model") and d.Parent and d.Parent.Parent == fishes then
                task.defer(function()
                    local mine = d.Parent:FindFirstChild("Buoy")
                    if mine and mine:IsA("BasePart") and isMyBuoy(mine) then
                        biteBuoy, biteAt = d, os.clock() -- bật aura cần + animation cá cắn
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

    -- ===== Dây câu theo skin: lấy kiểu Beam trong Buoy của cần giả =====
    -- Mỗi skin đặt điểm gắn dây ở chỗ khác nhau: đầu dây phía cần lấy Attachment cùng tên trên cần giả
    -- Dây gắn đúng điểm Attachment của skin (0 stud, không hạ/không dịch)
    local function lowered(att) return att end

    local function mapRodAttachment(realAtt, styleAtt)
        if not (rodClone and rodClone.Parent) then return realAtt end
        if (realAtt and realAtt:FindFirstAncestor("Buoy")) or (styleAtt and styleAtt:FindFirstAncestor("Buoy")) then
            return realAtt
        end
        for _, att in ipairs({ styleAtt or false, realAtt or false }) do
            if att then
                local m = rodClone:FindFirstChild(att.Name, true)
                if m and m:IsA("Attachment") and m ~= att then return lowered(m) end
            end
        end
        return lowered(realAtt)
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
        fake.Attachment0 = mapRodAttachment(line.Attachment0, style.Attachment0)
        fake.Attachment1 = mapRodAttachment(line.Attachment1, style.Attachment1)
        fake.Enabled = true
        -- ẩn dây của cần thật, chỉ hiện dây của skin
        set(line, "Enabled", false)
        hiddenParts[line] = true -- removeRod sẽ khôi phục dây gốc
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

    -- ===== Chỉnh màu hiệu ứng + dây của cần giả =====
    local tinted = setmetatable({}, { __mode = "k" })
    -- Đổi tông màu theo màu đã chọn nhưng giữ độ sáng/gradient gốc của skin (luôn tính từ màu gốc, không cộng dồn)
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
    -- cần/aura/dây: kiểm tra mỗi 0.1s để đổi màu gần như tức thì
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

    -- Áp dụng ngay khi cầm cần lên
    local equipConn
    local function hookEquip(character)
        if equipConn then equipConn:Disconnect() end
        equipConn = character.ChildAdded:Connect(function(child)
            if child.Name ~= "Tool" or not Config.FakeRodEnabled then return end
            task.spawn(function()
                -- thử mỗi khung hình trong lúc các phần của cần đang được thêm vào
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

    -- ===== Giao diện =====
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
