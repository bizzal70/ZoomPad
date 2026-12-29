-- ZoomPad: two on-screen buttons that zoom the camera.
local ns = LoadAddon(ADDON_DIR, "ZoomPad")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

Fire("ADDON_LOADED", "SomeOtherAddon")
check(ZoomPadDB == nil, "another addon loading does not set it up")
Fire("ADDON_LOADED", "ZoomPad")
check(ns.db == ZoomPadDB and ns.db.shown and not ns.db.locked and ns.db.step == "medium" and ns.db.size == "medium",
    "settings start with their defaults")

local pad, buttons = ns.Pad()
local plus, minus = buttons[1], buttons[2]
check(pad:IsShown() and plus.direction == "in" and minus.direction == "out", "the pad is shown with + above -")
check(pad.__point[1] == "RIGHT" and pad.__point[4] == -40, "it starts on the right edge of the screen")

local function Down(b) b.__scripts.OnMouseDown(b, "LeftButton") end
local function Up(b) b.__scripts.OnMouseUp(b, "LeftButton") end
local function Wait(b, seconds) local t = 0; while t < seconds - 1e-9 do b.__scripts.OnUpdate(b, 0.02); t = t + 0.02 end end

-- a tap
CAMERA = 15
Down(plus); Up(plus)
check(CAMERA == 13, "a tap on + zooms in one medium step (2 yards)")
Down(minus); Up(minus)
check(CAMERA == 15, "a tap on - zooms back out one step")

-- a press that is a little slow is still one tap
Down(plus); Wait(plus, 0.3); Up(plus)
check(CAMERA == 13, "a press shorter than the hold delay counts as one tap")

-- holding
CAMERA = 20; ZOOM_CALLS = 0
Down(minus); Wait(minus, 0.35 + 0.08 * 4 + 0.01); Up(minus)
check(ZOOM_CALLS == 5, "holding - keeps zooming out: one step at the delay, then one every 0.08 s (" .. ZOOM_CALLS .. ")")
check(CAMERA == 30, "and lifting the finger stops it, with no extra step for the release")
ZOOM_CALLS = 0
Wait(minus, 1)
check(ZOOM_CALLS == 0, "nothing happens after release")

-- dragging moves, never zooms
CAMERA = 15
Down(plus); plus.__scripts.OnDragStart(plus); Wait(plus, 1); plus.__scripts.OnDragStop(plus); Up(plus)
check(CAMERA == 15, "dragging a button moves the pad and does not zoom")
check(ns.db.point and ns.db.point[1] == "CENTER", "the new place is saved")
check(ns.db.locked and ns.db.autoLocked and PRINTED[#PRINTED]:find("Locked in place", 1, true),
    "the first placement locks them there, and says how to move them again")

-- locked: a drag does not move, and the press still behaves as a press
ns.db.locked = true
local moved = 0
pad.StartMoving = function() moved = moved + 1 end
CAMERA = 15
Down(plus); plus.__scripts.OnDragStart(plus); Up(plus)
check(moved == 0, "a locked pad does not move when dragged")
check(CAMERA == 13, "and the press still zooms like a tap")
ns.db.locked = false
Down(plus); plus.__scripts.OnDragStart(plus); plus.__scripts.OnDragStop(plus)
check(moved == 1, "unlocked, a drag moves it")

-- only with a controller
check(ns.db.onlyController, "by default the buttons only appear with a controller")
check(pad:IsShown(), "a client without controller support shows them")
C_GamePad = {}
ns.RefreshPad(); ns.UpdateMinimapButton()
check(not pad:IsShown(), "until a controller is used the buttons are hidden, even with one connected")
check(not ns.MinimapButton():IsShown(), "and the minimap button is hidden too")
Fire("GAME_PAD_ACTIVE_CHANGED", false)
check(not pad:IsShown(), "switching to mouse and keyboard keeps them hidden")
Fire("GAME_PAD_ACTIVE_CHANGED", true)
check(pad:IsShown() and ns.MinimapButton():IsShown(), "using a controller (or a Steam Deck's controls) brings them and the minimap button out")
Fire("GAME_PAD_ACTIVE_CHANGED", false)
check(pad:IsShown(), "and a touchscreen tap (the mouse) does not hide them again")
ns.controllerUsed = false
SlashCmdList.ZOOMPAD("always")
check(not ns.db.onlyController and pad:IsShown(), "/zoompad always shows them without a controller")
SlashCmdList.ZOOMPAD("always")
check(ns.db.onlyController and not pad:IsShown(), "and again goes back to only with one")
C_GamePad = nil
ns.RefreshPad(); ns.UpdateMinimapButton()

-- size and step choices
-- "How to use": first, once, for a new player (HowTo.lua).
do
    local page
    local function Heads() local all = {} for _, s in ipairs(page.steps) do local t = s.head:GetText() if t and t ~= "" then all[#all + 1] = t end end return table.concat(all, " / ") end
    local function Text(at) return page.steps[at].text:GetText() end
    local function Close() page:Hide(); page.__scripts.OnHide(page) end      -- the game says so when a window closes
    local function Pad(on, run) local old = ns.PadHints.PadUI; ns.PadHints.PadUI = function() return on end; run(); ns.PadHints.PadUI = old end
    check(ns.db.howToDue == true, "how to use: due for a new install")
    Pad(false, function() SlashCmdList.ZOOMPAD("") end)
    page = ns.howToPage
    check(page and page:IsShown() and not ns.OptionsShown() and not ns.db.howToDue, "how to use: first, before the options")
    check(Heads() == "Tap + or - / Can't see the buttons? / Put them where you like / Too small, or too slow?", "how to use: its steps: " .. Heads())
    Close()
    check(ZoomPadOptions:IsShown(), "how to use: Got it goes on to the options")
    local how = ZoomPadOptions.how
    local function Press() how.__scripts.OnClick(how) end
    ns.db.locked, ns.db.onlyController = true, false
    Press()
    check(Heads() == "Tap + or - / Put them where you like / Too small, or too slow?" and Text(2):find("^Untick Lock"), "how to use: follows the settings")
    ns.db.locked, ns.db.onlyController = false, true
    Close()
    SlashCmdList.ZOOMPAD("")
    check(not ns.OptionsShown() and not page:IsShown(), "how to use: closed, both")
end
SlashCmdList.ZOOMPAD("")
check(ZoomPadOptions:IsShown(), "/zoompad opens the options")
local rows = {}
for _, f in ipairs(Frames()) do
    if rawget(f, "Refresh") and f.__scripts.OnClick then rows[#rows + 1] = f end
end
check(#rows == 7, "the options have seven controls")
rows[1].__scripts.OnClick(rows[1]); check(not ns.db.shown and not pad:IsShown(), "the first hides the buttons")
rows[1].__scripts.OnClick(rows[1]); check(ns.db.shown and pad:IsShown(), "and shows them again")
rows[2].__scripts.OnClick(rows[2]); check(not ns.db.onlyController, "the second shows them with or without a controller")
rows[2].__scripts.OnClick(rows[2]); check(ns.db.onlyController, "and back to only with one")
rows[3].__scripts.OnClick(rows[3]); check(ns.db.locked, "the third locks them")
rows[3].__scripts.OnClick(rows[3])
rows[4].__scripts.OnClick(rows[4]); check(not ns.db.minimapButton and not ns.MinimapButton():IsShown(), "the fourth hides the minimap button")
rows[4].__scripts.OnClick(rows[4]); check(ns.db.minimapButton and ns.MinimapButton():IsShown(), "and shows it again")
rows[5].__scripts.OnClick(rows[5]); check(ns.db.size == "large", "the fifth makes the buttons bigger")
rows[5].__scripts.OnClick(rows[5]); check(ns.db.size == "small", "and comes round to small")
rows[6].__scripts.OnClick(rows[6]); check(ns.db.step == "large", "the sixth makes each tap zoom further")
CAMERA = 15; Down(plus); Up(plus)
check(CAMERA == 11, "a large step is 4 yards")
ns.db.point = { "TOPLEFT", "TOPLEFT", 10, -10 }
rows[7].__scripts.OnClick(rows[7]); check(ns.db.point == nil and pad.__point[1] == "RIGHT", "the seventh puts the pad back where it started")
ZoomPad_OnAddonCompartmentClick()
check(not ZoomPadOptions:IsShown(), "the minimap addon list entry toggles the options")

-- the minimap button
local mb = ns.MinimapButton()
local desaturated
mb.icon.SetDesaturated = function(_, v) desaturated = v end
check(mb:IsShown() and ns.db.minimapAngle == -1.9, "the minimap button is shown on the rim, below-left")
mb.__scripts.OnClick(mb, "LeftButton")
check(not ns.db.shown and not pad:IsShown() and desaturated == true, "clicking it hides the zoom buttons and grays its icon")
mb.__scripts.OnClick(mb, "LeftButton")
check(ns.db.shown and pad:IsShown() and desaturated == false, "clicking again brings them back in color")
mb.__scripts.OnClick(mb, "RightButton")
check(ZoomPadOptions:IsShown() and ns.db.shown, "right-click opens the options and leaves the zoom buttons alone")
mb.__scripts.OnClick(mb, "RightButton")
mb.__scripts.OnEnter(mb)
mb.__scripts.OnDragStart(mb); mb.__scripts.OnUpdate(mb); mb.__scripts.OnDragStop(mb)
check(ns.db.minimapAngle ~= -1.9, "dragging slides it to a new place on the rim, which is saved")
-- the game never sends OnDragStop: the button stops by itself once the mouse button is up
mb.__scripts.OnDragStart(mb)
check(mb.__scripts.OnUpdate ~= nil, "while dragging, the button follows the cursor")
MOUSE_DOWN = false
mb.__scripts.OnUpdate(mb)
check(mb.__scripts.OnUpdate == nil, "once the mouse button is up it stops following, even without OnDragStop")
MOUSE_DOWN = true
SlashCmdList.ZOOMPAD("button"); check(not mb:IsShown(), "/zoompad button hides the minimap button")
SlashCmdList.ZOOMPAD("button"); check(mb:IsShown(), "and brings it back")
SlashCmdList.ZOOMPAD("hide"); check(desaturated == true, "hiding the zoom buttons any other way grays the icon too")
SlashCmdList.ZOOMPAD("show")

-- slash commands
SlashCmdList.ZOOMPAD("hide"); check(not pad:IsShown(), "/zoompad hide")
SlashCmdList.ZOOMPAD("show"); check(pad:IsShown(), "/zoompad show")
CAMERA = 15; SlashCmdList.ZOOMPAD("out"); check(CAMERA == 19, "/zoompad out zooms, for a macro")
SlashCmdList.ZOOMPAD("help")

-- a game that refuses
local said = #PRINTED
CameraZoomIn = function() error("blocked") end
Down(plus); Up(plus); Down(plus); Up(plus)
check(#PRINTED == said + 1, "if the game refuses to zoom, it says so once, without an error")

-- saved choices kept, missing ones filled in
ZoomPadDB = { size = "large", shown = false }
local ns2 = LoadAddon(ADDON_DIR, "ZoomPad")
Fire("ADDON_LOADED", "ZoomPad")
check(ns2.db.size == "large" and ns2.db.shown == false and ns2.db.step == "medium", "saved choices are kept and new settings get defaults")

-- a button left where 0.2.0 put it moves; one the player dragged stays
ZoomPadDB = { minimapAngle = 3.6, placed023 = true }
local ns3 = LoadAddon(ADDON_DIR, "ZoomPad"); Fire("ADDON_LOADED", "ZoomPad")
check(ns3.db.minimapAngle == -1.9, "a minimap button never moved from 0.2.0's spot goes to the new one")
ZoomPadDB = { minimapAngle = 1.2, placed023 = true }
local ns4 = LoadAddon(ADDON_DIR, "ZoomPad"); Fire("ADDON_LOADED", "ZoomPad")
check(ns4.db.minimapAngle == 1.2, "a minimap button the player placed stays put")

-- texture paths keep their backslashes (lost once, which made the button invisible)
local h = io.open(ADDON_DIR .. "/MinimapButton.lua"); local src = h:read("*a"); h:close()
local B = string.char(92)
check(not src:find('"Interface' .. B .. "%a") and src:find('"Interface' .. B .. B .. "Icons"), "texture paths in MinimapButton.lua use doubled backslashes")
ZoomPadDB = { minimapAngle = 2.88 }
local ns5 = LoadAddon(ADDON_DIR, "ZoomPad"); Fire("ADDON_LOADED", "ZoomPad")
check(ns5.db.minimapAngle == -1.9 and ns5.db.placed023, "a button from before 0.2.3 is put back at the start once")

-- The controller's B button closes the addon's windows while they are shown.
do
    local bound = {}
    SetOverrideBinding = function(owner, _, key, command) bound[owner] = { key = key, command = command } end
    ClearOverrideBindings = function(owner) bound[owner] = nil end
    local w = CreateFrame("Frame", "PadCloseTestWindow", UIParent)
    w.HookScript = function(self, event, fn)
        local previous = self.__scripts[event]
        self.__scripts[event] = previous and function(...) previous(...); fn(...) end or fn
    end
    w:Hide()
    ns.CloseWithPadB(w, "PadCloseTestWindow")
    w:Show(); w.__scripts.OnShow(w)
    check(bound[w] and bound[w].key == "PAD2" and bound[w].command == "CLICK PadCloseTestWindowPadClose:LeftButton",
        "while a window is shown, the controller's B button is set to close it")
    w.padClose.__scripts.OnClick(w.padClose)
    check(not w:IsShown(), "pressing B closes it")
    w.__scripts.OnHide(w)
    check(bound[w] == nil, "and B gets its usual job back once it is closed")
end

-- When a fight starts, B is handed back at once, even with the window open.
do
    local bound = {}
    SetOverrideBinding = function(owner, _, key) bound[owner] = key end
    ClearOverrideBindings = function(owner) bound[owner] = nil end
    local w = CreateFrame("Frame", "PadFightTestWindow", UIParent)
    w.HookScript = function(self, event, fn)
        local previous = self.__scripts[event]
        self.__scripts[event] = previous and function(...) previous(...); fn(...) end or fn
    end
    w.GetName = function() return "PadFightTestWindow" end
    w:Hide()
    ns.CloseWithPadB(w, "PadFightTestWindow")
    w:Show(); w.__scripts.OnShow(w)
    check(bound[w] == "PAD2", "with the window open, B closes it")
    Fire("PLAYER_REGEN_DISABLED")
    check(bound[w] == nil, "when a fight starts, B is handed back at once")
    Fire("PLAYER_REGEN_ENABLED")
    check(bound[w] == "PAD2", "and borrowed again once the fight is over")
    w:Hide(); w.__scripts.OnHide(w)
end

-- 0.4.0: after a /reload on a handheld, the buttons are back straight away;
-- and unlocking by hand stops the locking by itself.
do
    SlashCmdList.ZOOMPAD("lock")
    check(ns.db.autoLocked and ns.db.locked == false, "/zoompad lock unlocks them")
    local pad1 = ns.Pad()
    pad1.StartMoving = function() end
    local plus1 = select(2, ns.Pad())[1]
    plus1.__scripts.OnMouseDown(plus1, "LeftButton"); plus1.__scripts.OnDragStart(plus1); plus1.__scripts.OnDragStop(plus1)
    check(not ns.db.locked, "and after that a move doesn't lock them again")

    -- The /reload: the saved settings say the controller was last used here.
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    check(type(ZoomPadDB.lastPadAt) == "number", "when the controller was last used is remembered")
    ZoomPadDB.onlyController = true
    for _, f in ipairs(Frames()) do f.__events = {} end
    local saved = ZoomPadDB
    local ns2 = LoadAddon(ADDON_DIR, "ZoomPad")
    ZoomPadDB = saved
    C_GamePad = {}
    Fire("ADDON_LOADED", "ZoomPad")
    check(ns2.controllerUsed and ns2.Pad():IsShown(), "after a /reload with the controller last used, the buttons show at once")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
    check(ns2.Pad():IsShown(), "a tap afterwards doesn't hide them this session")
    for _, f in ipairs(Frames()) do f.__events = {} end
    local ns3 = LoadAddon(ADDON_DIR, "ZoomPad")
    ZoomPadDB = saved
    Fire("ADDON_LOADED", "ZoomPad")
    check(ns3.controllerUsed and ns3.Pad():IsShown(), "nor at the next login: a tap on + or - is not giving up the controller")
    ZoomPadDB.lastPadAt = time() - 8 * 86400
    for _, f in ipairs(Frames()) do f.__events = {} end
    local ns4 = LoadAddon(ADDON_DIR, "ZoomPad")
    ZoomPadDB = saved
    Fire("ADDON_LOADED", "ZoomPad")
    check(not ns4.controllerUsed and not ns4.Pad():IsShown(), "but after a week with no controller, they wait for one")
end

-- 0.4.1: a welcome line, once, for a new install only.
do
    for _, f in ipairs(Frames()) do f.__events = {} end
    ZoomPadDB = nil
    local fresh = LoadAddon(ADDON_DIR, "ZoomPad")
    Fire("ADDON_LOADED", "ZoomPad")
    check(fresh.Welcome() and PRINTED[#PRINTED]:find("zoom the camera", 1, true) and not fresh.Welcome(), "a new install gets one welcome line")
    for _, f in ipairs(Frames()) do f.__events = {} end
    ZoomPadDB = { shown = true }
    local old = LoadAddon(ADDON_DIR, "ZoomPad")
    Fire("ADDON_LOADED", "ZoomPad")
    check(not old.Welcome(), "an existing install doesn't")
end

-- 0.7.0: an Options > AddOns page, a status line that says why the buttons
-- are hidden, the lock row acting like /zoompad lock, a remembered place.
do
    for _, f in ipairs(Frames()) do f.__events = {} end
    local categories, attributes = {}, {}
    Settings = {
        RegisterCanvasLayoutCategory = function(panel, name) return { panel = panel, name = name } end,
        RegisterAddOnCategory = function(category) categories[#categories + 1] = category end,
    }
    SettingsPanel = { CloseButton = {} }
    local realCreateFrame = CreateFrame
    CreateFrame = function(kind, name, parent, template)
        local f = realCreateFrame(kind, name, parent, template)
        if template and template:find("SecureActionButtonTemplate", 1, true) then
            f.SetAttribute = function(_, key, value) attributes[key] = value end
        end
        return f
    end
    ZoomPadDB = { shown = true, onlyController = true, welcomed = true }
    C_GamePad = {}
    local first = #Frames()
    local ns5 = LoadAddon(ADDON_DIR, "ZoomPad")
    CreateFrame = realCreateFrame
    Fire("ADDON_LOADED", "ZoomPad")
    check(#categories == 1 and categories[1].name == "ZoomPad", "ZoomPad has a page in Options > AddOns")
    check(attributes.type == "click" and attributes.clickbutton == SettingsPanel.CloseButton,
        "its button closes the game's Settings with a secure click on the game's own Close (never HideUIPanel)")
    ns5.settingsButton.__scripts.PostClick(ns5.settingsButton, "LeftButton", false)
    check(ZoomPadOptions:IsShown(), "and then opens ZoomPad's options")
    NOW = NOW + 0.1
    ns5.settingsButton.__scripts.PostClick(ns5.settingsButton, "LeftButton", true)
    check(ZoomPadOptions:IsShown(), "the down and up of one press open it once, not open and close")

    local status = ZoomPadOptions.status
    check(not ns5.Pad():IsShown() and status:GetText():find("Hidden until you use a controller", 1, true)
        and status:GetText():find("Only once I use a controller", 1, true),
        "while they wait for a controller, the options say so and which row shows them now")
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    check(ns5.Pad():IsShown() and status:GetText():find("On screen", 1, true), "once a controller is used, the line says they're on screen")
    ns5.db.shown = false; ns5.RefreshOptions()
    check(status:GetText():find("Show the zoom buttons", 1, true), "switched off, it names the row that brings them back")
    ns5.db.shown = true

    local rows = {}
    for index = first + 1, #Frames() do
        local f = Frames()[index]
        if rawget(f, "Refresh") and f.__scripts.OnClick then rows[#rows + 1] = f end
    end
    check(#rows == 7, "still seven controls")
    ns5.db.locked, ns5.db.autoLocked = true, false
    rows[3].__scripts.OnClick(rows[3])
    check(not ns5.db.locked and ns5.db.autoLocked, "unlocking from the options works like /zoompad lock: the next drag doesn't lock them again")
    check(status:GetText():find("Drag either button", 1, true), "and the line says they can be dragged")

    ZoomPadOptions.__scripts.OnDragStop(ZoomPadOptions)
    check(type(ns5.db.optionsPoint) == "table" and ns5.db.optionsPoint[1] == "CENTER", "moving the options window saves where it is")
    ZoomPadDB.optionsPoint = { "TOPLEFT", "TOPLEFT", 50, -60 }
    for _, f in ipairs(Frames()) do f.__events = {} end
    local saved = ZoomPadDB
    local ns6 = LoadAddon(ADDON_DIR, "ZoomPad")
    ZoomPadDB = saved
    Fire("ADDON_LOADED", "ZoomPad")
    ns6.ToggleOptions()
    check(ZoomPadOptions.__point[1] == "TOPLEFT" and ZoomPadOptions.__point[4] == 50, "and it opens there next time")
    Settings, SettingsPanel = nil, nil
end
