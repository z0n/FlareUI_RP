local _, ns = ...

local rankMarks = { rare = "R", rareelite = "R+", elite = "+" }

local function SetAboveName(label, name, unit, levels)
    local na = FlareUI.NameAbove
    if levels and levels.showLevel and na.LevelText then
        local level = FlareUI.UnitShownLevel(unit)
        if not canaccessvalue(level) then label:SetFormattedText("%s %s", level, name); return end
        if type(level) == "number" then
            local rank = UnitClassification(unit)
            local mark = canaccessvalue(rank) and rankMarks[rank]
            local color = level > 0 and FlareUI.UnitLevelColor(unit, level)
            label:SetFormattedText("%s%s", na.LevelText(level, color, levels.icons, mark), name)
            return
        end
    end
    label:SetText(name)
end

local companionNames
local namedFrames = {}
local function Paint(frame)
    local unit = ns.DirectUnit(frame)
    if not unit or not frame.Name or not ns.DirectExists(unit) or (FlareUI.EditPreviewing and FlareUI.EditPreviewing()) then return end
    local data
    if ns.unitHealthActive and ns.healthEnabled[unit] then
        data = ns.ReadHealthColor(unit)
        ns.PaintHealth(frame, unit)
    elseif companionNames then
        data = ns.CompanionData(unit)
    end
    local name = companionNames and ns.CompanionName(data)
    if not name and not namedFrames[frame] then return end
    namedFrames[frame] = name and true or nil
    local units = FlareUI.db.profile.unitframes.units
    local settings = units[unit]
    local levels = settings and settings.showLevel and not (FlareUI.UFRing and FlareUI.UFRing.Applies(frame)) and settings
    if not name then
        -- A setting/profile change withdrew our name between host paints.
        local native = FlareUI.UnitDisplayName(unit, nil, FlareUI.UnitFrames.ShowsFullName(frame))
        if canaccessvalue(native) and not native then native = "" end
        frame.Name:SetText(native)
        FlareUI.NameAbove.SetName(frame, settings, unit, levels, true)
        return
    end
    frame.Name:SetText(name)
    local above = frame.NameAboveText
    if above and above:IsShown() and FlareUI.NameAbove.Get(settings) then SetAboveName(above, name, unit, levels) end
end

local nameBoxEnabled, nameBoxApplied
local function PaintNameBox(frame)
    if ns.DirectUnit(frame) ~= "player" then return end
    nameBoxApplied = nil -- FightStrip has just restored FlareUI's own paint.
    local plate = frame.PlateFrame
    -- FightStrip shows only two paints: the combat pulse, or Class Colour Name Box.
    if not nameBoxEnabled or frame.fuiSample or FlareUI.EditPreviewing() or not plate or not plate.StripPulse
        or not plate:IsShown() or plate.stripFight or not plate.Strip:IsShown() then return end
    local profile = ns.Profile("player")
    local r, g, b = ns.ProfileColor(profile)
    if r then
        plate.Strip:SetVertexColor(r, g, b, 1)
        nameBoxApplied = true
    end
end

local function RefreshNameBox()
    if not nameBoxEnabled and not nameBoxApplied then return end
    local frame = _G[ns.directFrames.player]
    if ns.DirectUnit(frame) == "player" and frame.PlateFrame then FlareUI.UFRing.FightStrip(frame) end
end

local queued
local function PaintAll()
    for _, frameName in pairs(ns.directFrames) do Paint(_G[frameName]) end
end
local function Refresh()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = nil
        PaintAll()
        RefreshNameBox()
    end)
end

local function StartUnitFrames(config, elements)
    if not (FlareUI.NameAbove and FlareUI.NameAbove.SetName and FlareUI.NameAbove.Get
        and FlareUI.UnitFrames and FlareUI.UnitFrames.SetNameAbove
        and FlareUI.UnitFrames.ShowsFullName and FlareUI.UnitDisplayName) then return end
    -- UpdateName calls this even when the optional above-frame label doesn't exist.
    hooksecurefunc(FlareUI.UnitFrames, "SetNameAbove", function(frame, sample)
        if not sample then Paint(frame) end
    end)
    ns.StartUnitHealth()
    local namesKey = "flareui_rp_companion_names"
    local saved = TRP3_Configuration
    if saved and saved[namesKey] == nil and saved.flareui_rp_unit_names == false then
        saved[namesKey] = false
    end
    config.registerConfigKey(namesKey, true)
    companionNames = config.getValue(namesKey)
    config.registerHandler(namesKey, function(_, on)
        companionNames = on
        PaintAll()
    end)
    local function HealthSetting(key, unit)
        config.registerConfigKey(key, true)
        ns.healthEnabled[unit] = config.getValue(key)
        config.registerHandler(key, function(_, on)
            ns.healthEnabled[unit] = on
            if not ns.unitHealthActive then return end
            local frame = _G[ns.directFrames[unit]]
            if ns.DirectUnit(frame) ~= unit or not ns.DirectExists(unit) then return end
            if on then ns.ReadHealthColor(unit) end
            ns.PaintHealth(frame, unit)
        end)
    end
    elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = namesKey, title = "Use linked companion names",
        help = "Use linked companion names on the pet, target and focus frames and their targets. FlareUI handles player names." }
    local hasNameBox = FlareUI.UFRing and FlareUI.UFRing.FightStrip and FlareUI.EditPreviewing
    if hasNameBox or ns.unitHealthActive then
        elements[#elements + 1] = { inherit = "TRP3_ConfigH1", title = "RP Colours" }
    end
    if hasNameBox then
        local key = "flareui_rp_player_name_box"
        config.registerConfigKey(key, true)
        nameBoxEnabled = config.getValue(key)
        hooksecurefunc(FlareUI.UFRing, "FightStrip", PaintNameBox)
        config.registerHandler(key, function(_, on)
            nameBoxEnabled = on
            RefreshNameBox()
        end)
        elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = key, title = "Player name box",
            help = "In Forever Style, enable Look > Class Colour Name Box on the Player frame. Combat Glow keeps priority." }
    end
    if ns.unitHealthActive then
        local labels = { player = "Player", pet = "Pet", target = "Target", focus = "Focus", targettarget = "Target of Target", focustarget = "Target of Focus" }
        for _, unit in ipairs({ "player", "pet", "target", "focus", "targettarget", "focustarget" }) do
            local key = "flareui_rp_" .. unit .. "_health"
            HealthSetting(key, unit)
            elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = key, title = labels[unit] .. " health bar",
                help = unit == "pet" and "Use your linked pet's profile colour for its health bar. Health warnings and gradients keep priority."
                    or "With Class Colours enabled, use the player or linked companion's profile colour for the health bar. Health warnings and gradients keep priority." }
        end
    end
    for _, event in ipairs({ "REGISTER_DATA_UPDATED", "REGISTER_PROFILES_LOADED", "REGISTER_PROFILE_DELETED" }) do
        TRP3_API.RegisterCallback(TRP3_Addon, event, Refresh)
    end
    TRP3_API.RegisterCallback(TRP3_API.GameEvents, "PLAYER_REGEN_ENABLED", function()
        -- A switch turned off in combat can still have a pending restore.
        if ns.unitHealthActive then
            for unit, frameName in pairs(ns.directFrames) do
                if not ns.healthEnabled[unit] then ns.PaintHealth(_G[frameName], unit) end
            end
        end
        Refresh()
    end)
    Refresh()
end

-- TRP3 builds the controls once. Only the section headings need a new top
-- anchor when a section closes; controls retain their native row spacing.
local function SettingsSections(config, elements)
    local sections = {}
    local function Layout()
        local previous, section
        for _, row in ipairs(elements) do
            local widget = row.widget
            if sections[row] then
                section = sections[row]
                widget:SetPoint("TOP", previous, "BOTTOM")
                section.chevron:SetRotation(section.open and 0 or math.pi / 2)
                previous = widget
            elseif section then
                widget:SetShown(section.open)
                if section.open then previous = widget end
            else
                previous = widget
            end
        end
    end
    local function Add(title, start)
        local rows = {}
        start(config, rows)
        if #rows == 0 then return end
        local section = { open = false }
        local header = { inherit = "TRP3_ConfigH1", frameType = "Button", title = title }
        header.elementData = true
        header.elementInitializer = function(button)
            if not section.chevron then
                local arrow = button:CreateTexture(nil, "OVERLAY")
                arrow:SetTexture("Interface\\AddOns\\FlareUI\\Media\\Panel\\Chevron.tga")
                arrow:SetSize(14, 14)
                arrow:SetPoint("LEFT", button, "LEFT")
                arrow:SetVertexColor(1, 0.82, 0)
                button.Title:SetPoint("LEFT", arrow, "RIGHT", 5, 0)
                section.chevron = arrow
            end
            -- ConfigH1's title handles mouse events for its truncation tooltip.
            -- Let the full-width button receive clicks and hover over the text too.
            button.Title:EnableMouse(false)
            button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
            button:SetScript("OnClick", function()
                section.open = not section.open
                Layout()
            end)
        end
        sections[header] = section
        elements[#elements + 1] = header
        for _, row in ipairs(rows) do
            -- Start the content beneath the title, past the 14-unit chevron and its gap.
            row.marginLeft = 5 + 14 + 5
            elements[#elements + 1] = row
        end
    end
    Add("Player, Pet, Target & Focus", StartUnitFrames)
    Add("Party & Raid", ns.StartGroupFrames)
    Add("Nameplates", ns.StartNameplates)
    Add("TRP3 Bar Appearance", ns.StartToolbar)
    Add("TRP3 Main Window", ns.StartMainWindow)
    local watchHints = ns.AddSetupHints(elements)
    return function(frame)
        Layout()
        watchHints(frame)
    end
end

TRP3_API.RegisterCallback(TRP3_Addon, "WORKFLOW_ON_LOADED", function()
    local config = TRP3_API.configuration
    local elements = {}
    local attach = SettingsSections(config, elements)
    -- TRP3 orders settings by menu ID, not by the displayed (localized) label.
    local page = { id = "main_config_flareui_rp", menuText = "FlareUI RP", pageText = "FlareUI RP", elements = elements }
    config.registerConfigurationPage(page)
    if page.frame then attach(page.frame) end
end)
