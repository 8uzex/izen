local ProtectionConfig = {
    SecretKey = "2009",
    
    -- The name of your Hub (shown in the kick message if they try to bypass)
    HubName = "UZEX Hub"
}

-------------------------------------------------------------------------------
-- Arceus X compatibility layer (added). Fills in missing executor functions
-- with safe fallbacks so the rest of the script never errors on them.
-------------------------------------------------------------------------------
pcall(function()
    local G = (type(getgenv) == "function" and getgenv()) or getfenv(0)
    local function def(name, value)
        if G[name] == nil and value ~= nil then
            G[name] = value
        end
    end

    -- HTTP request: Arceus X usually exposes request / http_request
    def("request", http_request or (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request))
    def("http_request", request)

    -- Clipboard
    def("setclipboard", toclipboard or (Clipboard and Clipboard.set) or set_clipboard)

    -- Queue on teleport (script already handles it being nil)
    def("queue_on_teleport", queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport))

    -- firesignal fallback built on getconnections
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

    -- fireproximityprompt fallback
    if G.fireproximityprompt == nil then
        G.fireproximityprompt = function(prompt)
            if prompt and prompt:IsA("ProximityPrompt") then
                prompt:InputHoldBegin()
                task.wait((prompt.HoldDuration or 0) + 0.05)
                prompt:InputHoldEnd()
            end
        end
    end

    -- Tell the user which executor/features were detected
    local name = (type(identifyexecutor) == "function" and select(1, identifyexecutor())) or "Unknown"
    print(("[Uzex] Executor: %s | file=%s | getconnections=%s | request=%s"):format(
        tostring(name),
        tostring(type(writefile) == "function"),
        tostring(type(getconnections) == "function"),
        tostring(type(G.request) == "function")
    ))
end)

-------------------------------------------------------------------------------
-- 👇 YOUR MAIN SCRIPT CODE STARTS HERE 👇
-------------------------------------------------------------------------------

print(ProtectionConfig.HubName .. " Loaded Successfully!")
print("[Uzex] build 2026-11-29-r9 (rod equip only by Auto Equip Rod / Boss modes)")


-------------------------------------------------------------------------------
-- Uzex UI: a small, smooth, dependency-free UI library.
-- Same Library / Window / Tab API the rest of this script already uses.
-- Colours live in Library.Theme below.
-------------------------------------------------------------------------------
local Library = (function()
--[[
    UzexUI - UI library nhẹ, đẹp, ít lag (PC + Mobile)
    - Không dùng RenderStepped/Heartbeat loop
    - Chỉ tween ngắn khi tương tác, kéo thả chỉ xử lý khi đang kéo
    - Tab chỉ bật/tắt Visible, không tạo lại
]]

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
-- Runtime UI language support. Internal game values (Normal/Nightmare, item IDs,
-- remote arguments, etc.) are intentionally not translated.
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
    ["Ẩn ID của tôi (góc trên phải)"] = "Hide My ID (top-right)", ["ID giả"] = "Fake ID",
    ["Số ID giả"] = "Fake ID Number", ["Ẩn tên"] = "Hide Name", ["Tên giả"] = "Fake Name",
    ["Nội dung tên giả"] = "Fake Name Text", ["Language / Ngôn ngữ"] = "Language / Ngôn ngữ",
    ["Tiếng Việt"] = "Tiếng Việt", ["English"] = "English", ["None"] = "None", ["Không có"] = "None",
    ["Bật"] = "Enabled", ["Tắt"] = "Disabled", ["Đang tải..."] = "Loading...",
    ["Đang tìm máy chủ ít người..."] = "Searching for a low-population server...",
    ["Đang tự động kết nối lại..."] = "Reconnecting automatically...",
    ["Đã lưu URL Webhook."] = "Webhook URL saved.", ["Đây không phải liên kết Discord Webhook."] = "This is not a Discord Webhook URL.",
}
-- Extra English translations (whole strings).
local EXTRA_EN_TRANSLATIONS = {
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

-- Pieces of messages that are built at runtime ("Đang vào server " .. id .. "..."):
-- translated inside the text when the language is English. Longest piece first.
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

    -- Build reverse lookup too, so English-created/dynamically updated labels
    -- can always return to Vietnamese when the user switches back.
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

    -- English mode: translate the known pieces inside text built at runtime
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
            -- Defer resetting the guard until Roblox has delivered the property-change signal.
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

local HasBg = false -- bật khi có ảnh nền, để các hàng hơi trong suốt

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
    -- state.moved: đã kéo quá ngưỡng trong lần nhấn hiện tại (dùng để chặn click sau khi kéo)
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
            -- with a threshold the target stays put until the press really turns into a drag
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

-- ========================= LOGO =========================
-- Logo nhúng sẵn (PNG base64). Cần executor có writefile + getcustomasset.
-- Nếu executor không hỗ trợ thì dùng opts.Logo = "rbxassetid://ID" hoặc tự về thanh trắng nhỏ.
local LOGO_FILE = "uzex_logo_v3.png"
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
        if not (isfile and isfile(LOGO_FILE)) then
            writefile(LOGO_FILE, B64Decode(LOGO_B64))
        end
        return getcustomasset(LOGO_FILE)
    end)
    if ok and asset and asset ~= "" then return asset end
    return nil
end

-- ========================= BACKGROUND (ảnh tĩnh) =========================
-- Mặc định dùng ảnh nền nhúng sẵn (JPG base64), không cần video hay file ngoài.
-- opts.Background:
--   (bỏ trống)         -> không nền (mặc định)
--   "rbxassetid://ID"  -> ảnh đã upload lên Roblox
--   "ten_file.png"     -> file ảnh trong thư mục workspace của executor
--   false              -> tắt nền ảnh

local function LoadBackground(src)
    if type(src) == "string" and src ~= "" then
        if src:find("^rbxasset") then return src end
        local ok, asset = pcall(function() return getcustomasset(src) end)
        return ok and asset or nil
    end
    return nil -- mặc định: không dùng ảnh nền
end

-- ========================= WINDOW =========================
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
    -- Tự co menu cho vừa màn hình (điện thoại màn nhỏ sẽ nhỏ lại, PC giữ 100%)
    local function FitScale()
        local cam = workspace.CurrentCamera
        if not cam then return 1 end
        local v = cam.ViewportSize
        return math.clamp(math.min(v.X * 0.94 / 600, v.Y * 0.88 / 390), 0.5, 1)
    end
    local introScale = New("UIScale", { Scale = 0.92 * FitScale(), Parent = Main })
    -- Lớp phủ mờ dùng cho hiệu ứng đóng/mở (chỉ hiện trong lúc chạy hiệu ứng)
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

    -- Ảnh nền (tạo trước để nằm dưới mọi thứ khác)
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
    New("Frame", { -- che góc bo dưới của topbar
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
        BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Top,
    })
    New("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Top,
    })
    local logoAsset = LoadLogo(opts.Logo) -- chỉ dùng cho nút mở menu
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

    -- Sidebar + content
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

    -- Footer (chỉ avatar)
    local Footer = New("Frame", {
        Position = UDim2.new(0, 0, 1, -46), Size = UDim2.fromOffset(150, 46),
        BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Main,
    })
    Corner(Footer, 14)
    New("Frame", { -- che góc bo phía trên
        Size = UDim2.new(1, 0, 0, 16), BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Parent = Footer,
    })
    New("Frame", { -- che góc bo phía phải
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

    -- Notifications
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

    -- Tắt hẳn script UI: tắt các toggle đang bật, ngắt sự kiện, xoá menu + logo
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

    -- Hiện/ẩn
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
            -- MỞ: phóng to bật nhẹ + mờ dần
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
            -- ĐÓNG: thu nhỏ nhanh + tối dần, rồi hiện nút logo (bật ra)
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

    -- Nút logo: chỉ hiện khi menu đang ẩn, bấm để mở menu (kéo được, kéo xong không mở)
    do
        local fab
        if logoAsset then
            fab = New("ImageButton", {
                Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 14, 0.5, -17),
                BackgroundTransparency = 1, Image = logoAsset, AutoButtonColor = false,
                Visible = true, Parent = Gui,
            })
            Corner(fab, 9)
        else
            fab = New("TextButton", {
                Text = "U", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Theme.OnAccent,
                Size = UDim2.fromOffset(40, 40), Position = UDim2.new(0, 14, 0.5, -20),
                BackgroundColor3 = Theme.Accent, AutoButtonColor = false,
                Visible = true, Parent = Gui,
            })
            Corner(fab, 20)
        end
        Window.Fab = fab
        local fabDrag = MakeDraggable(fab, fab, 8)

        -- Hiệu ứng logo: viền sáng nhấp nháy, bật ra khi hiện, phóng nhẹ khi rê chuột, nhấn thì co lại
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

        local downPos, downAt
        fab.InputBegan:Connect(function(i)
            if IsPress(i) then
                downPos, downAt = i.Position, os.clock()
                Tween(fabScale, { Scale = 0.88 }, TweenInfo.new(0.08))
            end
        end)
        fab.InputEnded:Connect(function(i)
            if IsPress(i) then
                Tween(fabScale, { Scale = 1 }, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
                -- Chỉ mở menu khi là cú chạm thật: không kéo (cả theo cờ moved lẫn khoảng cách nhả)
                -- Bấm giữ (>0.3s) hoặc kéo (kể cả kéo nhanh) thì KHÔNG mở menu, chỉ chạm nhanh mới mở
                if downPos and downAt and not fabDrag.moved
                    and (i.Position - downPos).Magnitude < 10 and os.clock() - downAt < 0.3 then
                    Window:Toggle() -- logo luôn hiện: chạm nhanh để mở / đóng menu
                end
            end
            downPos, downAt = nil, nil
        end)
    end

    -- ========================= TAB =========================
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

        -- Dropdown: ô giá trị + mũi tên, bấm mở bảng nổi (chọn 1 hoặc nhiều bằng Multi = true)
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
            -- Mũi tên ⌄ / ⌃ vẽ bằng 2 thanh (không dùng ký tự nên không bị ô vuông lỗi font)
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

            -- Bảng nổi (nằm trên cùng cửa sổ nên không bị cuộn/cắt theo trang)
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
                    -- bước 1: thẻ mờ đi, chỉ còn chữ; bước 2: cả bảng mờ rồi ẩn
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

        -- Danh sách động (List Server Hop): pool hàng cố định, chỉ bật/tắt Visible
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
            -- items = { {Text = "...", Callback = fn}, ... }; emptyText hiện khi danh sách trống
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


-- ====================== LỚP TƯƠNG THÍCH API CŨ ======================
-- Giữ nguyên các hàm Create* / Flags / Notify / Home mà script đang dùng,
-- chuyển sang UI mới. Set(value, quiet) kiểu cũ -> Set(value, fire) kiểu mới.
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

--------------------------------------------------------------------------------
-- UZEX Hub application
--------------------------------------------------------------------------------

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
    CastDelay = 1,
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
    PvpCardESP = true,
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
    HideId = true,
    FakeNameEnabled = false,
    FakeName = "Player",
    FakeIdEnabled = false,
    FakeId = "",
    AutoTicketQuest = false,
    AutoDailyQuest = false,
    TicketQuestMode = "Hard",
    AutoEquipBestBait = false,
    AutoEquipRod = false,
    Language = "English"
}

local SAVE_FOLDER = "UZEXHub"
local SAVE_FILE = SAVE_FOLDER .. "/HeavyweighFishingConfig.json"

local function SaveConfig()
    pcall(function()
        if not isfolder(SAVE_FOLDER) then makefolder(SAVE_FOLDER) end
        -- Auto Hop Weather is never saved, so joining a server never starts a hop by itself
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
-- Auto Hop Weather is not saved as ON, but a hop started by the script itself must carry on
-- in the next server: it resumes only if the last hop was less than 2 minutes ago.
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
Library.Language = (Config.Language == "Tiếng Việt") and "Tiếng Việt" or "English" -- saved language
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

-- Anti-AFK: Roblox kicks after 20 minutes idle (error 278), which Auto Rejoin then
-- turns into a server change. Old Roblox Idled handlers are disabled FIRST, and only
-- then do we connect our own (before, the loop below disabled our own handler too).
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
        -- fallback: tiny real input so the idle timer always resets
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
            if now - lastAfkTick >= 240 then -- every 4 minutes (kick is at 20)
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

-- Fish filter: Auto Cast keeps casting until a Boss / Secret Boss fish bites
UzexFilter = { Skip = false, Cache = {}, LastNotify = 0, AntiChecked = {} }
UzexFilter.SecretFarmAllowed = function() return false end
UzexFilter.SecretFarmShouldLock = function() return false end

-- Re-resolve the live fishing bar every time. Event fish (Vermilion Birdblood Alert /
-- Black Tortoise Encounter) can rebuild or replace the GUI, which left FishingBar pointing
-- at a dead Instance so the lock silently did nothing (worked sometimes, not others).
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
    -- safety: never stay stuck in "skipping" once Auto Skip is off
    if UzexFilter.SkippingFish and not Config.AutoSkipFish then UzexFilter.SkippingFish = false end
    if UzexFilter.Skip or UzexFilter.SkippingFish then return end
    -- Auto Farm Secret Boss drops normal fish by pushing the bar off screen, so the lock stays off
    -- for those; it only locks once the hooked fish is confirmed as a Secret Boss.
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

    -- never click faster than every 35ms (older saved configs may hold 15ms, which spams misses)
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
                            -- one click per pass: wait until the bar has left the zone (or 0.6s) before clicking again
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

-- run after every other render-step so the game cannot move the bar after we centred it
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

-- Secret Boss list from the game (Info.FishingAreaRarity["Secret Boss"]), refreshed every 30s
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

-- returns isBoss, isSecret, shownName for the fish currently on the line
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
                    -- secret only when the game says so (no guessing from drop chance)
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

-- Drop the rod (cancels a normal fish), equip it again, then cast
function UzexFilter.HoldingRod()
    local c = LocalPlayer.Character
    return c ~= nil and c:GetAttribute("Type") == "Fishing Rod"
end

UzexFilter.EquipLock = false
UzexFilter.LastToggle = 0
-- The one place that puts the rod in hand. ToggleHotbar is a toggle: if two loops call it close
-- together the rod is equipped and then unequipped again. This takes a lock, never toggles twice
-- within 1.2s, and waits for the server to confirm before trying again.
function UzexFilter.EquipRod(force, reason)
    if UzexFilter.HoldingRod() then return true end
    if UzexFilter.EquipLock then return false end
    if UzexFilter.Busy and not force then return false end
    -- debug: say who asked for the rod, so an unwanted equip can be traced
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
        -- 1) drop the rod (cancels the normal fish); the invoke already waits for the server
        if UzexFilter.HoldingRod() then
            toggle()
            waitFor(false, 0.6)
        end
        -- 2) equip it again right away, retry until the rod is really in hand
        UzexFilter.EquipRod(true, "Recycle (Tự động câu cá Boss)")
        -- 3) cast as soon as the old line is gone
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

    -- Secret boss (Long DiaoHai) can live in several folders, so check all of them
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
    -- last resort: search by name inside the NPC folders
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
        -- Allow the selected difficulty to replicate before starting the fight.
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
                -- The mode button is selected above. Do not send multiple incompatible
                -- argument layouts: later calls can overwrite Nightmare with Normal.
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
            -- boss summoned and rod in hand: cast so the boss fight starts
            local castHrp = cachedHrp or char:FindFirstChild("HumanoidRootPart")
            if castHrp then
                pcall(function()
                    FishingEvent:FireServer(castHrp.CFrame)
                end)
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Auto Farm Secret Boss (ported from NNVN)
-- Casts the rod, drops every fish that is not a Secret Boss, and auto-reels the
-- Secret Boss once it is hooked. Mode: "Always Active" / "Only When Weather".
-------------------------------------------------------------------------------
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
    -- the summon based boss modes drive the rod themselves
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

-- Used by LockFishingBar (Khóa thanh bắt cá): true only while a confirmed Secret Boss is being reeled
UzexFilter.SecretFarmShouldLock = function()
    if not SecretFarmAllowed() then return false end
    if SecretFarm.PendingCancel or not SecretFarm.HasHooked then return false end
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
        -- debug: one status line every 10s while the toggle is on, to see why it is not casting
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
                -- Stuck line: the line has been out for a long time with no bite and no minigame
                -- (lost cast / long idle). Retract it so the next cast can go out.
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
                    elseif SecretFarm.HasHooked and fishing and fishing.Visible then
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
                    -- the rod is never equipped here: use "Tự trang bị cần câu" or hold it yourself
                    if UzexFilter.HoldingRod() then
                        SecretFarm.NoRodSince = nil
                        task.wait(0.1)
                        SecretFarmCast()
                    else
                        -- tell the user why nothing is being cast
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
        local info = SecretFarmCurrentTarget()
        if not SecretFarmIsSecret(info) then
            SecretFarm.PendingCancel = true
            task.delay(0.15, SecretFarmDropFish)
            return
        end
        task.spawn(function()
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

-------------------------------------------------------------------------------
-- Favourite Fish / Auto Skip Fish / Black Tortoise Bloodline minigame
-- (ported from NNVN)
-------------------------------------------------------------------------------
do
    -- fish name list used by the Favourite / Skip dropdowns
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

    ---------------------------------------------------------------------------
    -- Fish search box: type part of a fish name and the dropdown below only lists
    -- the matching fish. Selections of fish hidden by the filter are never lost.
    -- o.Tab, o.Flag, o.Name, o.Options (all names), o.Multi, o.Pinned (names always
    -- shown, e.g. "No Selection"), o.GetSelected() -> list, o.SetSelected(list)
    ---------------------------------------------------------------------------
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
                -- put the stored selection back on whatever is visible now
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
                    -- keep the selected fish that the filter is hiding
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

    ---------------------------------------------------------------------------
    -- Favourite Fish: favourites every inventory item of the selected fish
    ---------------------------------------------------------------------------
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

    ---------------------------------------------------------------------------
    -- Auto Skip Fish: gives up a hooked fish that is in the skip list
    ---------------------------------------------------------------------------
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

    -- Every place the game exposes the name of the fish on the line.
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
                -- the fish name can show up a moment after the event, so look for ~0.6s (checked fast)
                local matched
                for _ = 1, 20 do
                    if not Config.AutoSkipFish or myId ~= skipRequestId then return end
                    matched = MatchesSkip(HookedNames(data), set)
                    if matched then break end
                    task.wait(0.03)
                end
                if not matched then return end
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
                -- Cleanup: after a skip the game can be left with the line still out (the "Fishing"
                -- attribute stays true) or with the minigame GUI still open. Auto Cast does not
                -- cast in either state, so it would hang. Finish both here (the rod is never
                -- equipped here).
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
                        -- the fish is abandoned: a minigame GUI that is still open would block
                        -- every later cast, so close it
                        if guiOpen then
                            pcall(function() FishingGui.Visible = false end)
                        end
                    end
                end)
                -- only the newest skip thread may clear the flag (an older thread must not
                -- clear it while a newer one is still skipping)
                if activeSkipId == myId then
                    UzexFilter.SkippingFish = false
                end
            end)
        end)
    end)

    ---------------------------------------------------------------------------
    -- Black Tortoise Bloodline rhythm (Hard mode) - runs inside Auto Mini Game.
    -- Hits the good notes only and never presses the red "Bad" notes.
    ---------------------------------------------------------------------------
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
    -- 0.05s tick (was 0.08s) so the next cast goes out sooner; the reel remote below keeps its old rate
    while task.wait(0.05) do
        local now = os.clock()
        RefreshGuiCache()
        local isMinigame = FishingGui and FishingGui.Visible or false
        -- Watchdog (long idle): the line is out but nothing happens (no bite / lost cast /
        -- stuck after a skipped fish). Retract it so Auto Cast can throw the rod again.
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
        -- Fish filter: only fight Boss / Secret Boss fish, drop every other fish and recast
        local filterOn = Config.FilterBossFish
            and not (Config.AutoBoss or Config.AutoSecretBoss or UzexFilter.SecretFarmAllowed())
        local curFishId = LocalPlayer:GetAttribute("FishID")
        if filterOn and (isMinigame or curFishId ~= nil) then
            -- every new fish on the line starts a new decision (decided as soon as the fish is known)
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
                -- One recycle attempt per fish only; repeated recycle calls can cancel
                -- the next cast and skip a Secret Boss bite.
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
        -- after a skipped fish the rod must end up in hand again (only for that case, never otherwise)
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
            if activeCast and not isMinigame then
                local minCastInterval = (Config.AutoCastMethod == "Instant") and 0.05 or math.clamp(tonumber(Config.CastDelay) or 1, 0, 10)
                if (now - lastMinigameEndTick >= minCastInterval) and (now - lastCastTry >= minCastInterval) then
                    local char = cachedChar
                    if char then
                        if char:GetAttribute("Type") ~= "Fishing Rod" then
                            -- Auto Cast never equips the rod by itself (equip it manually,
                            -- or use the Auto Equip Rod toggle).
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

-- Restore movement controls. Dropping / recycling a fish while the minigame is open (Boss fish
-- filter, Auto Skip, Secret Boss) can skip the game's own "end of minigame" code, which leaves the
-- thumbstick / jump buttons hidden (or the character stuck). Only acts while an auto-fishing
-- feature is on, outside the minigame, and only after the problem lasted 2 seconds.
task.spawn(function()
    local stuckSince, lastFix = nil, 0

    local function getParts()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local tg = pg and pg:FindFirstChild("TouchGui")
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        return tg, hum, hrp
    end

    local function isStuck()
        local tg, hum, hrp = getParts()
        if tg then
            if not tg.Enabled then return true end
            local frame = tg:FindFirstChild("TouchControlFrame")
            if frame and not frame.Visible then return true end
        end
        if not Config.FlyEnabled then
            if hrp and hrp.Anchored then return true end
            if hum and hum.PlatformStand then return true end
        end
        return false
    end

    local restoreControls
    restoreControls = function()
        pcall(function()
            local ps = LocalPlayer:FindFirstChild("PlayerScripts")
            local pm = ps and ps:FindFirstChild("PlayerModule")
            if pm then require(pm):GetControls():Enable() end
        end)
        local tg, hum, hrp = getParts()
        pcall(function()
            if tg then
                tg.Enabled = true
                local frame = tg:FindFirstChild("TouchControlFrame")
                if frame then frame.Visible = true end
            end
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
    end

    -- Auto Farm Secret Boss cancels fish through the remote, so the game's own end-of-minigame code can
    -- be skipped. The moment the minigame frame hides, check the controls and bring them back.
    local hookedGui = nil
    local function hookGui()
        local g = FishingGui
        if g and g ~= hookedGui then
            hookedGui = g
            g:GetPropertyChangedSignal("Visible"):Connect(function()
                if g.Visible then return end
                for _, d in ipairs({0.35, 1.2}) do
                    task.delay(d, function()
                        if not g.Visible and Config.AutoFarmSecretBoss and autoIsOn() and isStuck() then
                            lastFix = os.clock()
                            restoreControls()
                        end
                    end)
                end
            end)
        end
    end

    -- while Auto Farm Secret Boss runs, a Fishing GUI left open after the line is gone is not a real minigame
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
            local autoOn = autoIsOn()
            if not autoOn or inMinigame() or UzexFilter.Busy then
                stuckSince = nil
                return
            end
            if not isStuck() then
                stuckSince = nil
                return
            end
            stuckSince = stuckSince or os.clock()
            local needStuck = Config.AutoFarmSecretBoss and 1 or 2
            local fixGap = Config.AutoFarmSecretBoss and 1.5 or 3
            if os.clock() - stuckSince >= needStuck and os.clock() - lastFix >= fixGap then
                lastFix = os.clock()
                print("[Uzex] movement controls were hidden after a fish - restoring")
                restoreControls()
            end
        end)
    end
end)

-- Keep the mobile "Fishing" button on screen. The game can hide the button, one of its parents,
-- or rebuild the whole Mobile folder (a new button object) after a long idle or a respawn.
-- v3: no instant re-show hook (it fought the game's own hide/show and made the button flicker).
-- It only restores a button that stayed lost for several seconds, never while the line is out,
-- and backs off when the game hides the button again right after a restore.
task.spawn(function()
    local UserInputService = game:GetService("UserInputService")
    local isTouch = UserInputService.TouchEnabled
    local trackedBtn, seenShown = nil, false
    local lastNotify, badTicks = 0, 0
    local lastRestore, backoff = 0, 5
    local LOST_TICKS = 4 -- seconds the button must stay lost before acting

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
        if not (isTouch or seenShown) then return false end -- never turn it on for PC
        if not UzexFilter.HoldingRod() then return false end
        if FishingGui and FishingGui.Visible then return false end
        if UzexFilter.Busy then return false end
        local char = LocalPlayer.Character
        -- while the line is out the game hides/changes the button on purpose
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
                -- stayed visible for a while after our restore: reset the back-off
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
            -- the game hid it again right after our last restore: stop fighting, wait longer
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

-------------------------------------------------------------------------------
-- Auto Sell Fish
--   Spam      : sells all fish again and again
--   When full : sells all fish once the fish storage is full
-------------------------------------------------------------------------------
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

    -- a label such as "45/50" that sits inside the inventory / backpack / storage UI
    local function FindCounter(playerGui)
        for _, d in ipairs(playerGui:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and ParseFraction(d.Text)
                and InStorageGui(d, playerGui) and not (FishingGui and d:IsDescendantOf(FishingGui)) then
                return d
            end
        end
        return nil
    end

    -- an on-screen message such as "Inventory is full"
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

    -- true = full, false = not full, nil = cannot tell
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
                -- Fish storage UI may show 999 or 1999 as the cap; sell at 998/1998
                -- so the next catch cannot fill the inventory before the check runs.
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
                            -- could not read the storage at all: sell on a timer so fish never pile up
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

    -- after the ticket quest reward is claimed: buy bait, then equip the best bait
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

-------------------------------------------------------------------------------
-- Auto Claim Daily Quest (menu-based, not NPC)
-- Clicks the checkmark button on each completed daily quest task in the Quest
-- menu, then claims the Daily Reward if it's ready.
-- Works by firing the same remote that the game's own claim button fires.
-------------------------------------------------------------------------------
do
    local lastDailyAttempt = 0
    local DAILY_COOLDOWN = 30  -- seconds between full sweeps

    -- Best-effort remote discovery: the game may use different names.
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

    -- Try to claim via known remote patterns, then via GUI buttons.
    local function TryClaimDaily()
        -- ---- 1) RemoteEvent / RemoteFunction approach ----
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

        -- ---- 2) GUI button approach: find the Quest menu and click all
        --         visible claim / checkmark buttons inside Daily Quest tab ----
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local mg = pg and pg:FindFirstChild("MainGui")
        local menu = mg and mg:FindFirstChild("Menu")
        local questMenu = menu and menu:FindFirstChild("Quest")
        if not questMenu then return end

        -- Navigate to the Daily Quest sub-tab if needed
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

        -- Now scan for completed task claim buttons
        local function tryClaimButtons(root)
            if not root then return end
            local claimed = 0
            for _, descendant in ipairs(root:GetDescendants()) do
                if descendant:IsA("GuiButton") and descendant.Visible then
                    local name = string.lower(descendant.Name)
                    -- Buttons named Claim, ClaimBtn, CheckMark, Done, Collect etc.
                    if name == "claim" or name == "claimbtn" or name == "claimbutton"
                        or name == "checkmark" or name == "done" or name == "collect"
                        or name == "collectbtn" or name == "completebtn"
                        or string.find(name, "claim", 1, true)
                        or string.find(name, "collect", 1, true) then
                        -- Only click if the parent frame looks like a completed task
                        -- (has a progress label showing the goal is met, or is just enabled)
                        local parent = descendant.Parent
                        local completed = false
                        if parent then
                            for _, child in ipairs(parent:GetDescendants()) do
                                if child:IsA("TextLabel") then
                                    local t = child.Text
                                    -- "10/10" or "25/25" pattern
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

        -- Try inside daily quest panel
        local dailyPanel = questMenu:FindFirstChild("DailyQuest", true)
            or questMenu:FindFirstChild("Daily Quest", true)
            or questMenu:FindFirstChild("Daily", true)
        tryClaimButtons(dailyPanel or questMenu)

        -- Also try to claim the Daily Reward (calendar tab)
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

    -- Expose step function to the main 1-second loop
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

-- Looser NPC lookup used when the normal lookups find nothing, mainly for the Spirit
-- (God) NPCs: matches by name, by Name attribute, by colour (Blue / Green / Yellow) and
-- by the word "spirit", then picks the one closest to the player.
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
        -- Go to the fixed safe fishing spot (the same one Auto Boss uses). Teleporting
        -- right next to the boss itself makes it damage the player every time.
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

-- Window built on Uzex UI. The existing JSON config
-- remains authoritative; Uzex UI keeps no settings of its own.
-- Replace this placeholder with the real UZEX Hub Discord invite when it is available.
-- The Home tab exposes this URL and copies it when its link button is pressed.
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

-- (Nút logo cũ đã được thay bằng nút logo của UI mới.)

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

-------------------------------------------------------------------------------
-- Hop Server tab: God Spirit / Maoshan / Taoist (ported from NNVN Server Hop)
-------------------------------------------------------------------------------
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

    ---------------------------------------------------------------------------
    -- detection
    ---------------------------------------------------------------------------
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

    local BloodlineActive -- gán ở phần thời tiết bên dưới
    local Checks = {
        ["God Spirit"] = function() return GodSpiritCount() > 0 end,
        ["Maoshan"] = function() return FindTracker("maoshan") ~= nil end,
        ["Taoist"] = function() return FindTracker("taoist") ~= nil end,
        ["Vermilion Birdblood"] = function() return BloodlineActive("vermilion") end,
        ["Black Tortoise Bloodline"] = function() return BloodlineActive("tortoise") end,
    }

    ---------------------------------------------------------------------------
    -- hop to a fresh public server (never the same one twice within the hour)
    ---------------------------------------------------------------------------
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


    ---------------------------------------------------------------------------
    -- UI
    ---------------------------------------------------------------------------
    ---------------------------------------------------------------------------
    -- Weather hop: keeps changing server until the chosen weather is active
    ---------------------------------------------------------------------------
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

    -- Reads the weather from every place the game exposes it (workspace attribute
    -- and the on-screen Weather label). The two can use different wording.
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

    -- lower-case words only; drops (...) / [...] parts, digits and timers ("Rain (02:15)" -> "rain")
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

    -- Turns any wording into the game's own weather name. The weather has to be at the START
    -- of the text, so "Rain" never matches "Rainbow" and a text like "Clear (Rain in 5m)" is Clear.
    local function CanonicalWeather(text)
        local words = WordsOf(text)
        if words == "" then return "" end
        for _, e in ipairs(weatherEntries) do
            if words == e.words or string.sub(words, 1, #e.words + 1) == e.words .. " " then
                return e.key
            end
        end
        -- short suffix on the first word only (Rain/Rainy, Snow/Snowy, Fog/Foggy)
        local first = words:match("^(%a+)")
        for _, e in ipairs(weatherEntries) do
            if not e.words:find(" ", 1, true) and #e.words >= 3 and first
                and (first == e.words .. "y" or first == e.words .. "gy" or first == e.words .. "ing") then
                return e.key
            end
        end
        return (words:gsub("%s+", ""))
    end

    -- true only when EVERY weather source that has a value shows the chosen weather

    ---------------------------------------------------------------------------
    -- List Server Hop: servers whose event was CONFIRMED by a player standing in
    -- them. Every player running the hub reports the events of his own server to
    -- the feed (POST /hop/report) and reads the list back (GET /hop/list).
    ---------------------------------------------------------------------------
    local function L(vi, en)
        return (Library.Language == "English") and en or vi
    end

    local LIST_EVENTS = { "Taoist", "Maoshan", "Spirit", "Weather", "Vermilion Birdblood", "Black Tortoise Bloodline" }
    local function IsListEvent(name)
        return table.find(LIST_EVENTS, name) ~= nil
    end
    -- move old saved ngrok feed link to the Wispbyte feed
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

    -- true when every weather source shows a weather containing `word` (vermilion / tortoise)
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

    -- every event that is active in THIS server right now
    local function CurrentEvents()
        local events = {}
        if Try(Checks["Taoist"]) then table.insert(events, { event = "Taoist" }) end
        if Try(Checks["Maoshan"]) then table.insert(events, { event = "Maoshan" }) end
        if Try(Checks["God Spirit"]) then table.insert(events, { event = "Spirit" }) end

        -- weather / bloodline weathers: only when every weather source shows the same thing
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

    -- Auto Hop Confirmed Events: join a confirmed server, verify the event is really
    -- there, stop when it is, otherwise move to the next one (visited ones are skipped
    -- for the hour, same file as the other hops).
    Config.HopFeedReport = true -- toggle hidden: always share (so the list has data)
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

    -- Report the events of the server you are standing in (public servers only)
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

    ---------------------------------------------------------------------------
    -- Join / copy Job ID
    ---------------------------------------------------------------------------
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

-------------------------------------------------------------------------------
-- Dump Guy (ported from NNVN): hand in a fish of at least 2,000,000 kg
-------------------------------------------------------------------------------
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

    -- returns ok, fishName | errorMessage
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

-------------------------------------------------------------------------------
-- Limited Event tab: Auto Give Fish to Noro Derasu (ported from star.lua)
-------------------------------------------------------------------------------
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

    -- Noro Derasu NPC (cached; the slow recursive search is throttled)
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
                -- tolerant search: ignores case / spaces / underscores (e.g. "NoroDerasu", "Noro_Derasu")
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

    -- only a fish that is exactly one of the selected boss fish counts (favorited / locked ones are kept)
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

    -- returns slotName, itemInstance, key (the key changes when a fish is handed in)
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

    -- Used by the auto-cast loop to stop casting while a fish is waiting to be handed in.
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

        -- the same fish still there after several tries -> pause so Auto Cast is not blocked forever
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

        -- move the fish from the inventory to a free hotbar slot and wait until it is there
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

        -- the fish now sits in the hotbar: take its key again so "fish is gone" is measured from here
        do
            local _, _, hotbarKey = FindEventFish(targets)
            if hotbarKey then key = hotbarKey end
        end

        -- go next to the NPC (the server can ignore far away requests), come back afterwards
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

        -- the fish must really be in hand, otherwise the NPC rejects the request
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

        -- 1) dialogue remote (same call the Dump Guy uses)
        if choose then
            pcall(function()
                choose:FireServer("Noro Derasu", 1, "GiveFish", { noro })
            end)
            for _ = 1, 8 do
                task.wait(0.1)
                if fishGone() then given = true break end
            end
            -- 1b) same call with the real instance name (in case it differs from "Noro Derasu")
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

        -- 2) fallback: trigger the NPC's ProximityPrompt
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

-------------------------------------------------------------------------------
-- Index (ported from NNVN): marks every fish entry in the player's Index data as unlocked
-------------------------------------------------------------------------------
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


-------------------------------------------------------------------------------
-- PVP tab: Player Card ESP (giao diện 6 ô tròn · dữ liệu theo NNVN Skills ESP)
--   Z X C V = Data[UserId].FishingRodInventory[<cần đang cầm>].Skill
--   R T     = Data[UserId].PVP.SupportR / SupportT
-------------------------------------------------------------------------------
do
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

-------------------------------------------------------------------------------
-- Upgrade tab
-------------------------------------------------------------------------------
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
        -- more than 2 selected: keep the 2 most recent picks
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
    local savedParts = setmetatable({}, weak)       -- BasePart -> { Material, Reflectance, CastShadow, RenderFidelity }
    local savedDecals = setmetatable({}, weak)      -- Decal/Texture -> Transparency
    local savedFx = setmetatable({}, weak)          -- effect -> true
    local savedAtmos = setmetatable({}, weak)       -- Atmosphere -> Density
    local savedExplosions = setmetatable({}, weak)  -- Explosion -> Visible
    local savedAppearance = {}                      -- SurfaceAppearance -> original parent (strong: it is unparented)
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
    local PERF_QUALITY = 8   -- graphics quality level while Performance Mode is on
    local PERF_FPS_CAP = 120 -- FPS cap while Performance Mode is on

    -- average frames per second over a short window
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
                -- Fast Mode: unlock FPS up to 120 (needs an executor with setfpscap)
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

    -- keeps the fishing rod in hand only when the "Tự trang bị cần câu" toggle is on
    -- (Auto Farm Secret Boss no longer forces it; it only equips right before casting)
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
                -- keepSelection, silent: avoid recursively invoking Callback.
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

-------------------------------------------------------------------------------
-- Giả lập skin (Fake Skin): chỉ đổi hiển thị trên máy bạn, người khác không thấy.
-- Nhập tên hoặc UserId của một tài khoản Roblox. Script lấy diện mạo của tài khoản đó
-- (Players:GetCharacterAppearanceAsync) rồi tự thay quần áo, áo thun, màu da, mặt và phụ kiện
-- trên nhân vật của bạn. Không dùng Humanoid:ApplyDescription vì client gọi không có tác dụng.
-------------------------------------------------------------------------------
do
    local FakeSkin = { Saved = nil, Busy = false, Input = tostring(Config.FakeSkinName or "") }
    local CLOTHING = { Shirt = true, Pants = true, ShirtGraphic = true, BodyColors = true, CharacterMesh = true }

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

    -- clone without the old accessory weld, Humanoid:AddAccessory welds it again
    local function cleanClone(v)
        local ok, c = pcall(function() return v:Clone() end)
        if not (ok and c) then return nil end
        for _, d in ipairs(c:GetDescendants()) do
            if d.Name == "AccessoryWeld" then pcall(function() d:Destroy() end) end
        end
        return c
    end

    local function snapshot(char)
        local snap = { items = {}, face = nil }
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

    local function putOn(char, hum, items, faceTexture)
        for _, it in ipairs(items) do
            local c = cleanClone(it)
            if c then
                if c:IsA("Accessory") then
                    local ok = pcall(function() hum:AddAccessory(c) end)
                    if not ok then c.Parent = char end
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

    local function applySkin(userId, silent)
        if FakeSkin.Busy then return false end
        local char, hum = getParts()
        if not (char and hum) then
            if not silent then notify("Chưa có nhân vật") end
            return false
        end
        FakeSkin.Busy = true
        local ok, err = pcall(function()
            local model = Players:GetCharacterAppearanceAsync(userId)
            if not model then error("GetCharacterAppearanceAsync returned nothing") end
            if not FakeSkin.Saved then FakeSkin.Saved = snapshot(char) end
            local items, face = {}, nil
            for _, v in ipairs(model:GetChildren()) do
                if isLook(v) then table.insert(items, v) end
            end
            local head = model:FindFirstChild("Head")
            local fd = head and head:FindFirstChild("face")
            if fd and fd:IsA("Decal") then face = fd.Texture end
            stripLook(char)
            putOn(char, hum, items, face)
            pcall(function() model:Destroy() end)
        end)
        FakeSkin.Busy = false
        if not ok then
            warn("[Uzex] FakeSkin: " .. tostring(err))
            if not silent then notify("Không áp dụng được skin") end
        end
        return ok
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
            putOn(char, hum, saved.items, saved.face)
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
                if applySkin(userId) then
                    Config.FakeSkinName = text
                    Config.FakeSkinUserId = userId
                    SaveConfig()
                    notify("Đã đổi skin: " .. tostring(text))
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

-------------------------------------------------------------------------------
-- Auto rejoin + Discord webhook
-------------------------------------------------------------------------------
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

    ---------------------------------------------------------------- webhook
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

    -- Money / ticket / gem numbers added to every webhook message.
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

    ---------------------------------------------------------------- auto rejoin
    local GUARD_FILE = SAVE_FOLDER .. "/rejoin.log"
    local FLAG_FILE = SAVE_FOLDER .. "/rejoin.flag"
    local MAX_REJOINS = 4 -- per 10 minutes, so a ban cannot cause an endless loop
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

            -- Tell the queued loader to start the hub again after the teleport.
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

    ---------------------------------------------------------------- anti staff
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
        rejoining = true -- stop Auto Rejoin from going back to this server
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

    ---------------------------------------------------------------- settings UI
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

-------------------------------------------------------------------------------
-- Privacy: hide or fake the ID number shown in the top-right corner, and show
-- a fake name. Everything here is client-side: only your own screen changes.
-------------------------------------------------------------------------------
do
    local CoreGui = game:GetService("CoreGui")
    local realName = LocalPlayer.Name
    local realDisplay = LocalPlayer.DisplayName
    local realId = tostring(LocalPlayer.UserId)

    local function digitsOnly(text)
        return (tostring(text or ""):gsub("%D", ""))
    end

    -- A fake ID is generated once and saved, so it stays the same between runs.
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

    -- Longest name first so "Bob123" is not half-replaced by "Bob".
    local names = { realName, realDisplay }
    if #realDisplay > #realName then
        names = { realDisplay, realName }
    end

    local function disguise(text)
        local out = text
        if Config.FakeNameEnabled then
            local fake = fakeName()
            for _, name in ipairs(names) do
                -- Skipping names that appear inside the fake one keeps a label from growing forever.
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

    local tracked = setmetatable({}, { __mode = "k" })   -- label -> { original, shown }
    local hidden = setmetatable({}, { __mode = "k" })    -- label -> its Visible before we hid it
    local watched = setmetatable({}, { __mode = "k" })
    local roots = setmetatable({}, { __mode = "k" })

    local function refresh(label)
        local entry = tracked[label]
        local source = label.Text
        if entry and source == entry.shown then
            source = entry.original
        end

        -- 1) hide any label that shows your real ID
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

        -- 2) swap your name / ID for the fake ones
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
        -- The game may show a hidden label again; keep it hidden.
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

    ---------------------------------------------------------------- fake display name above the head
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

    ---------------------------------------------------------------- start watching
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

    ---------------------------------------------------------------- settings UI
    Tabs.Settings:CreateSection("Quyền riêng tư")

    Tabs.Settings:CreateToggle({
        Flag = "HideIdToggle",
        Name = "Ẩn ID của tôi (góc trên phải)",
        Description = "Hides the number that shows your user ID",
        CurrentValue = Config.HideId,
        Callback = function(Value)
            Config.HideId = Value
            SaveConfig()
            applyAll()
        end
    })

    Tabs.Settings:CreateToggle({
        Flag = "FakeIdToggle",
        Name = "ID giả",
        Description = "Shows another number instead of your ID (turn Hide off to see it)",
        CurrentValue = Config.FakeIdEnabled,
        Callback = function(Value)
            Config.FakeIdEnabled = Value
            SaveConfig()
            applyAll()
        end
    })

    Tabs.Settings:CreateInput({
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

    Tabs.Settings:CreateToggle({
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

    Tabs.Settings:CreateToggle({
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

    Tabs.Settings:CreateInput({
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

-------------------------------------------------------------------------------
-- Home: live Session panel (level, balance, rod, bait, fish ...)
-------------------------------------------------------------------------------
do
    local sessionStart = os.time()
    local values = {}        -- cached ValueBase objects of the player data, shallow ones first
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

        -- fall-backs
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

Window:SelectTab(Tabs.Main)
