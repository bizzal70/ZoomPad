local addonName, ns = ...

-- A button on the game's Settings page that closes the Settings window and
-- then does `after`. It presses the Settings window's own Close button as a
-- secure click, so the close is the player's own, as if they had pressed it.
-- Closing it from addon code (HideUIPanel) can leave the controller stuck.
local function CloseSettingsThen(button, after)
    button:RegisterForClicks("AnyUp", "AnyDown")
    local function Arm()
        if InCombatLockdown and InCombatLockdown() then return end
        local close = SettingsPanel and SettingsPanel.CloseButton
        button:SetAttribute("type", close and "click" or nil)
        button:SetAttribute("clickbutton", close)
    end
    Arm()
    button:HookScript("OnShow", Arm)
    local last = -1
    button:SetScript("PostClick", function(...)
        local now = GetTime and GetTime() or 0
        if now - last < 0.3 then return end
        last = now
        after(...)
    end)
end

-- A small options window, drawn from plain colours so it needs no texture
-- files. Everything here can also be set with /zoompad.

local ACCENT_R, ACCENT_G, ACCENT_B = 0.50, 0.78, 1.00

local window
local controls = {}

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, a)
    return texture
end

local function Outline(frame, alpha)
    local function Edge(point1, point2, isVertical)
        local edge = frame:CreateTexture(nil, "BORDER")
        edge:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, alpha)
        edge:SetPoint(point1)
        edge:SetPoint(point2)
        if isVertical then edge:SetWidth(1) else edge:SetHeight(1) end
    end
    Edge("TOPLEFT", "TOPRIGHT", false)
    Edge("BOTTOMLEFT", "BOTTOMRIGHT", false)
    Edge("TOPLEFT", "BOTTOMLEFT", true)
    Edge("TOPRIGHT", "BOTTOMRIGHT", true)
end

-- A row that reads its text and tick from the saved settings each time it
-- is refreshed, and changes them when clicked.
local function CreateRow(parent, y, isCheckbox, getText, isTicked, onClick)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(300, 24)
    row:SetPoint("TOPLEFT", 14, y)
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.07)

    local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    local tick
    if isCheckbox then
        local box = CreateFrame("Frame", nil, row)
        box:SetSize(14, 14)
        box:SetPoint("LEFT", 2, 0)
        Fill(box, 0, 0, 0, 0.5)
        Outline(box, 0.7)
        tick = box:CreateTexture(nil, "ARTWORK")
        tick:SetPoint("TOPLEFT", 3, -3)
        tick:SetPoint("BOTTOMRIGHT", -3, 3)
        tick:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 1)
        label:SetPoint("LEFT", box, "RIGHT", 8, 0)
    else
        Fill(row, 1, 1, 1, 0.06)
        Outline(row, 0.35)
        label:SetPoint("CENTER")
    end

    function row.Refresh()
        label:SetText(getText())
        if tick then
            tick:SetShown(isTicked() and true or false)
        end
    end
    row:SetScript("OnClick", function()
        onClick()
        ns.RefreshOptions()
        ns.RefreshPad()
        ns.UpdateMinimapButton()
    end)
    controls[#controls + 1] = row
    return row
end

local function CreateWindow()
    window = CreateFrame("Frame", addonName .. "Options", UIParent)
    window:SetSize(328, 338)
    -- Where you last put it, or the middle.
    local saved = ns.db.optionsPoint
    if type(saved) == "table" and saved[1] then
        window:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
    else
        window:SetPoint("CENTER")
    end
    window:SetFrameStrata("HIGH")
    window:SetToplevel(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        ns.db.optionsPoint = { point, relativePoint, x, y }
    end)
    window:Hide()
    Fill(window, 0.05, 0.05, 0.06, 1)
    Outline(window, 0.55)
    -- Lets Escape close the window.
    tinsert(UISpecialFrames, addonName .. "Options")

    ns.CloseWithPadB(_G[addonName .. "Options"], addonName .. "Options")
    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("ZoomPad")

    local close = CreateFrame("Button", nil, window)
    close:SetSize(30, 30)
    close:SetPoint("TOPRIGHT", -2, -2)
    local closeHover = close:CreateTexture(nil, "HIGHLIGHT")
    closeHover:SetAllPoints()
    closeHover:SetColorTexture(0.9, 0.2, 0.2, 0.45)
    local closeLabel = close:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    closeLabel:SetPoint("CENTER")
    closeLabel:SetText("x")
    close:SetScript("OnClick", function() window:Hide() end)
    window.how = ns.HowToButton(window, "How to use", 92, 24)
    window.how:SetPoint("RIGHT", close, "LEFT", -4, 0)
    window.how:SetScript("OnClick", function() ns.ShowHowTo(window) end)

    -- Whether the buttons are on screen and, if not, why not and what
    -- brings them back: "Show the zoom buttons" ticked while they wait for
    -- a controller looked broken.
    local status = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    status:SetPoint("TOPLEFT", 16, -44)
    status:SetWidth(296)
    status:SetJustifyH("LEFT")
    window.status = status
    controls[#controls + 1] = { Refresh = function() status:SetText(ns.PadStatus()) end }

    CreateRow(window, -82, true,
        function() return "Show the zoom buttons" end,
        function() return ns.db.shown end,
        function() ns.db.shown = not ns.db.shown end)
    CreateRow(window, -110, true,
        function() return "Only once I use a controller" end,
        function() return ns.db.onlyController end,
        function() ns.db.onlyController = not ns.db.onlyController end)
    CreateRow(window, -138, true,
        function() return "Lock them in place" end,
        function() return ns.db.locked end,
        function()
            ns.db.locked = not ns.db.locked
            -- As /zoompad lock: unlocking by hand means "let me move them",
            -- so the next drag doesn't lock them again by itself.
            ns.db.autoLocked = true
        end)
    CreateRow(window, -166, true,
        function() return "Show the minimap button" end,
        function() return ns.db.minimapButton end,
        function() ns.db.minimapButton = not ns.db.minimapButton end)
    -- Each of these steps to the next choice.
    CreateRow(window, -202, false,
        function() return "Button size: " .. ns.Size().label end,
        nil,
        function() ns.db.size = ns.NextKey(ns.SIZES, ns.db.size) end)
    CreateRow(window, -234, false,
        function() return "Zoom per tap: " .. ns.Step().label end,
        nil,
        function() ns.db.step = ns.NextKey(ns.STEPS, ns.db.step) end)
    CreateRow(window, -266, false,
        function() return "Put the buttons back where they started" end,
        nil,
        function() ns.db.point = nil end)

    -- Readable on a handheld: the grey small font was too faint there.
    local hint = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 16, -298)
    hint:SetWidth(296)
    hint:SetJustifyH("LEFT")
    hint:SetText("Tap + or - to zoom one step; hold to keep zooming. While unlocked, drag either button to move them.")
end

function ns.RefreshOptions()
    for _, control in ipairs(controls) do
        control.Refresh()
    end
end

function ns.OptionsShown()
    return window ~= nil and window:IsShown() and true or false
end

-- The steps "How to use" shows (HowTo.lua): they follow the settings, and
-- whether a controller is used.
ns.HOWTO = {
    title = "How to use ZoomPad",
    back = "To open ZoomPad's options: the game's Options > AddOns > ZoomPad, or type /zoompad. How to use is at the top.",
    steps = function()
        local steps, db, pad = {}, ns.db, ns.PadHints.PadUI()
        local function Step(icon, head, text)
            steps[#steps + 1] = { icon = "Interface\\Icons\\" .. icon, head = head, text = text }
        end
        Step("INV_Misc_Spyglass_02", "Tap + or -",
            "The camera zooms in or out one step. Hold the button to keep zooming.")
        if not db.shown then
            Step("INV_Misc_QuestionMark", "Can't see the buttons?",
                "They're hidden now. Tick Show the zoom buttons in ZoomPad's options.")
        elseif db.onlyController then
            Step("INV_Misc_QuestionMark", "Can't see the buttons?",
                "They show once you use a controller. To always have them, untick Only once I use a controller.")
        end
        Step("INV_Misc_Map_01", "Put them where you like", db.locked
            and "Untick Lock them in place in ZoomPad's options. Then drag either button: both move."
            or "Drag either button: both move." .. (db.autoLocked and "" or " They lock there, so a tap can't move them."))
        Step("INV_Misc_Gear_01", "Too small, or too slow?",
            "Change Button size and Zoom per tap in ZoomPad's options.")
        return steps
    end,
}

function ns.ToggleOptions()
    if not window then CreateWindow() end
    if window:IsShown() then
        window:Hide()
    elseif not ns.HowToFirst(window) then
        ns.RefreshOptions()
        window:Show()
    end
end

-- Listed in the game's own Options > AddOns, with a button that opens this
-- window: that's where many players look first.
local function RegisterSettings()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("ZoomPad")
    local text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetWidth(520)
    text:SetJustifyH("LEFT")
    text:SetText("Big + and - buttons on screen that zoom the camera in and out, for a handheld's touchscreen. They appear once you use a controller.")
    local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate,SecureActionButtonTemplate")
    open:SetSize(220, 26)
    -- A secure button can't be anchored to a line of text (the game refuses
    -- and the page is never listed): to the page, just below the text.
    open:SetPoint("TOPLEFT", text:GetParent(), "TOPLEFT", 16, -58 - math.max(15, text.GetStringHeight and tonumber((text:GetStringHeight())) or 30))
    open:SetText("Open ZoomPad's options")
    CloseSettingsThen(open, function()
        ns.ToggleOptions()
    end)
    ns.settingsButton = open
    local category = Settings.RegisterCanvasLayoutCategory(panel, "ZoomPad")
    Settings.RegisterAddOnCategory(category)
end
ns.Try("RegisterSettings", RegisterSettings)
