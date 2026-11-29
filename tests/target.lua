local ns, events, queued, afterName = {}, {}
local target = { Name = { SetText = function(self, name) self.text = name end } }
FlareUI_UF_Target = target
local playerFrame = { Name = { SetText = target.Name.SetText } }
FlareUI_UF_Player = playerFrame
target.fuiUnit, playerFrame.fuiUnit = "target", "player"
local function aboveLabel()
    return { SetText = target.Name.SetText, shown = true, IsShown = function(self) return self.shown end }
end
target.NameAboveText, playerFrame.NameAboveText = aboveLabel(), aboveLabel()
local layouts = { player = { kind = "firstname" }, target = { kind = "fullname" } }
local id, full, restricted, npc = "A", false, false, false
local records = { A = { "Lady Aster", "Lady Aster Moonfall" }, Self = { "Robin", "Robin Hill" } }
local playerCharacteristics
function UnitExists(unit) return unit == "player" or id ~= nil end
function UnitIsPlayer(unit) return unit == "player" or not npc end
function UnitNameUnmodified(unit) return unit == "player" and "Self" or id end
function canaccessvalue() return true end
function canaccessallvalues() return not restricted end
TRP3_NameUtil = { GetQualifiedName = function(unit) assert(not restricted and UnitIsPlayer(unit)); return UnitNameUnmodified(unit) end }
AddOn_TotalRP3 = { Player = { CreateFromCharacterID = function(key)
    local p = records[key] or {}
    return { GetFirstName = function() return p[1] end, GetFullName = function() return p[2] end,
        GetLastName = function() return p[3] end,
        GetCharacteristics = function() if key == "Self" then return playerCharacteristics end end }
end } }
FlareUI = { db = { profile = { unitframes = { units = layouts } } },
    NameAbove = { SetName = function() end, Get = function(db) if db and db.kind then return "middle", db.kind end end },
    UnitFrames = { SetNameAbove = function() end, ShowsFullName = function(f) return f == playerFrame or full end },
    UnitDisplayName = UnitNameUnmodified, ClassColorsOn = function(db) return db.classColor ~= false end, EditPreviewing = function() return false end }
FlareUI.UnitFrames.FillSlots = function() end
FlareUI.UnitFrames.HealthColorMode = function() return "off" end
FlareUI.UnitFrames.HealthBarColor = function() return 1, 1, 1 end
local strip = { IsShown = function(self) return self.shown end,
    SetVertexColor = function(self, r) self.red = r end }
playerFrame.PlateFrame = { StripPulse = {}, Strip = strip, IsShown = function() return true end }
playerFrame.RingFrame = {}
FlareUI.UFRing = { Applies = function() return false end, FightStrip = function(f)
    local plate = f.PlateFrame
    plate.stripFight = f.RingFrame.fightStrip
    strip.shown = plate.stripFight or layouts.player.nameBoxClass
    if strip.shown then strip:SetVertexColor(plate.stripFight and 1 or 0.5) end
end }
function hooksecurefunc(t, key, fn)
    if t == FlareUI.UFRing and key == "FightStrip" then
        local host = t[key]
        t[key] = function(f) host(f); fn(f) end
        return
    end
    if t == FlareUI.UnitFrames and key == "FillSlots" then return end
    assert(t == FlareUI.UnitFrames and key == "SetNameAbove"); afterName = fn
end
TRP3_Addon = {}
TRP3_API = { GameEvents = {}, RegisterCallback = function(_, key, fn) events[key] = fn end }
local values, handlers = {}, {}
TRP3_API.configuration = {
    registerConfigKey = function(k, v) values[k] = v end,
    getValue = function(k) return values[k] end,
    registerHandler = function(k, fn) handlers[k] = fn end,
    registerConfigurationPage = function(page)
        local count = 0
        for _, element in ipairs(page.elements) do if element.configKey then count = count + 1 end end
        assert(count == 8)
    end,
}
C_Timer = { After = function(_, fn) assert(not queued); queued = fn end }
local function flush() local fn = assert(queued); queued = nil; fn() end
assert(loadfile("Profile.lua"))("FlareUI_RP", ns)
assert(loadfile("UnitHealth.lua"))("FlareUI_RP", ns)
assert(loadfile("Nameplates.lua"))("FlareUI_RP", ns)
assert(loadfile("GroupFrames.lua"))("FlareUI_RP", ns)
assert(loadfile("SetupHints.lua"))("FlareUI_RP", ns)
assert(loadfile("Toolbar.lua"))("FlareUI_RP", ns)
assert(loadfile("MainWindow.lua"))("FlareUI_RP", ns)
assert(loadfile("UnitFrames.lua"))("FlareUI_RP", ns)
events.WORKFLOW_ON_LOADED()
flush()
assert(target.Name.text == "Lady Aster")
assert(playerFrame.Name.text == "Robin Hill")
assert(playerFrame.NameAboveText.text == "Robin" and target.NameAboveText.text == "Lady Aster Moonfall")
handlers.flareui_rp_unit_names(nil, false)
assert(ns.healthEnabled.player and ns.healthEnabled.target and playerFrame.Name.text == "Self" and target.NameAboveText.text == "A")
target.Name.text = "host text"
afterName(target)
assert(target.Name.text == "host text")
handlers.flareui_rp_target_health(nil, false)
handlers.flareui_rp_unit_names(nil, true)
assert(not ns.healthEnabled.target and ns.healthEnabled.player and target.Name.text == "Lady Aster")
full = true
afterName(target)
assert(target.Name.text == "Lady Aster Moonfall")
layouts.target.kind = "firstname"
afterName(target)
assert(target.NameAboveText.text == "Lady Aster")
layouts.target.kind = "fullname"
full, records.A[3] = "lastname", "Moonfall"
afterName(target)
assert(target.Name.text == "Moonfall" and target.NameAboveText.text == "Lady Aster Moonfall")
full = true
layouts.target.kind = "lastname"
afterName(target)
assert(target.Name.text == "Lady Aster Moonfall" and target.NameAboveText.text == "Moonfall")
records.A[3] = ""
afterName(target)
assert(target.NameAboveText.text == "Lady Aster")
target.NameAboveText.shown = false
target.NameAboveText.text = "untouched"
afterName(target)
assert(target.NameAboveText.text == "untouched")
target.NameAboveText.shown = true
layouts.target.kind = nil
afterName(target)
assert(target.NameAboveText.text == "untouched")
layouts.target.kind = "fullname"
id, npc = "Forest Spider", true
afterName(target)
assert(target.Name.text == "Forest Spider")
assert(target.NameAboveText.text == "Forest Spider")
local pet = { fuiUnit = "pet", Name = { SetText = target.Name.SetText } }
FlareUI_UF_Pet = pet
function strtrim(s) return s:match("^%s*(.-)%s*$") end
function UnitOwnerGUID(unit) if unit == "pet" then return "owner-guid" end end
TRP3_API.globals = { player_id = "Self" }
TRP3_API.ui = { misc = { getTargetType = function() return "pet" end,
    isTargetTypeACompanion = function(k) return k == "pet" end,
    getCompanionFullID = function() return "Self_Spider", "Self" end } }
local petData = { NA = "  Silk  " }
TRP3_API.companions = { player = { getCompanionProfile = function(k)
    assert(k == "Spider"); return { data = petData }
end } }
afterName(pet); assert(pet.Name.text == "Silk")
pet.Health = { SetStatusBarColor = function(self, r) self.red = r end }
layouts.pet = { kind = "fullname", classColor = false }
pet.NameAboveText = aboveLabel()
function UnitIsConnected() return true end
function UnitIsTapDenied() return false end
TRP3_API.ParseColorFromHexString = function(hex)
    assert(hex == "330000")
    return { GetRGB = function() return 0.2, 0, 0 end }
end
playerCharacteristics = { CH = "330000" }
layouts.player.classColor, layouts.player.nameBoxClass = false, true
handlers.flareui_rp_player_health(nil, false)
FlareUI.UFRing.FightStrip(playerFrame)
assert(strip.red == 0.2, "player strip is independent of health bar Class Colours and RP health")
playerFrame.RingFrame.fightStrip = true
FlareUI.UFRing.FightStrip(playerFrame)
assert(strip.red == 1, "Combat Glow wins")
playerFrame.RingFrame.fightStrip = false
FlareUI.UFRing.FightStrip(playerFrame)
assert(strip.red == 0.2)
handlers.flareui_rp_player_name_box(nil, false)
assert(strip.red == 0.5, "switching off restores the native class colour immediately")
handlers.flareui_rp_player_name_box(nil, true)
assert(strip.red == 0.2)
restricted = true
FlareUI.UFRing.FightStrip(playerFrame)
assert(strip.red == 0.5)
restricted, playerCharacteristics = false, nil
events.REGISTER_DATA_UPDATED(); flush()
assert(strip.red == 0.5, "missing profile colour keeps native paint")
layouts.player.nameBoxClass = false
FlareUI.UFRing.FightStrip(playerFrame)
assert(not strip.shown)
petData.NH = "330000"
afterName(pet)
assert(pet.Name.text == "Silk" and pet.NameAboveText.text == "Silk" and pet.Health.red == 0.2)
handlers.flareui_rp_unit_names(nil, false)
assert(pet.Name.text == "Forest Spider" and pet.NameAboveText.text == "Forest Spider" and pet.Health.red == 0.2)
handlers.flareui_rp_pet_health(nil, false)
assert(pet.Name.text == "Forest Spider" and pet.Health.red == 1)
handlers.flareui_rp_unit_names(nil, true)
assert(pet.Name.text == "Silk")
restricted = true
afterName(pet); assert(pet.Name.text == "Forest Spider")
restricted = false
records.Self = { "Rowan", "Rowan Hill" }
events.REGISTER_DATA_UPDATED()
flush()
assert(playerFrame.Name.text == "Rowan Hill" and target.Name.text == "Forest Spider")
assert(playerFrame.NameAboveText.text == "Rowan")
id = nil
records.Self = nil
events.REGISTER_PROFILES_LOADED()
flush()
assert(playerFrame.Name.text == "Self", "player must refresh even when there is no target")
id, npc = "B", false
afterName(target)
assert(target.Name.text == "B")
records.B = { "Birch", "Birch Winter" }
events.REGISTER_DATA_UPDATED()
events.REGISTER_PROFILES_LOADED()
flush()
assert(target.Name.text == "Birch Winter")
assert(target.NameAboveText.text == "Birch Winter")
records.B = nil
events.REGISTER_PROFILE_DELETED()
flush()
assert(target.Name.text == "B")
id, restricted = "A", true
afterName(target)
assert(target.Name.text == "A")
local other = { Name = { SetText = function() error("not the target frame") end } }
afterName(other)
restricted, npc, full = false, false, false
for unit, key in pairs({ focus = "Focus", targettarget = "TargetOfTarget", focustarget = "TargetOfFocus" }) do
    local f = { fuiUnit = unit, Name = aboveLabel(), NameAboveText = aboveLabel() }
    _G["FlareUI_UF_" .. key] = f
    layouts[unit] = { kind = "fullname" }
    id = "A"
    afterName(f)
    assert(f.Name.text == "Lady Aster" and f.NameAboveText.text == "Lady Aster Moonfall")
    id, npc = "Spider", true
    afterName(f)
    assert(f.Name.text == "Spider" and f.NameAboveText.text == "Spider")
    id, npc = "A", false
    f.IsForbidden = function() return true end
    afterName(f)
    assert(f.Name.text == "Spider")
    f.IsForbidden = nil
    handlers.flareui_rp_unit_names(nil, false)
    assert(f.Name.text == "A")
    handlers.flareui_rp_unit_names(nil, true)
    assert(f.Name.text == "Lady Aster")
end
id, npc = "A", false
layouts.target.showLevel = true
local label = target.NameAboveText
function label:SetFormattedText(fmt, ...) self.text = fmt:format(...) end
FlareUI.UnitShownLevel = function() return 60 end
FlareUI.UnitLevelColor = function() return "difficulty" end
function UnitClassification() return "rare" end
FlareUI.NameAbove.LevelText = function(level, color, _, mark)
    assert(color == "difficulty")
    return level .. mark .. " "
end
afterName(target)
assert(label.text == "60R Lady Aster Moonfall")
handlers.flareui_rp_unit_names(nil, false)
assert(label.text == "60R A")
FlareUI.UFRing = { Applies = function(f) return f == target end }
handlers.flareui_rp_unit_names(nil, true)
assert(label.text == "Lady Aster Moonfall")
local secret = {}
FlareUI.UFRing = nil
id = "Unknown"
FlareUI.UnitDisplayName = function() return nil end
afterName(target)
assert(label.text == "60R ", "an unresolved game name leaves only the level prefix")
FlareUI.UnitDisplayName = UnitNameUnmodified
id = "A"
FlareUI.UnitShownLevel = function() return secret end
function canaccessvalue(value) return value ~= secret end
function label:SetFormattedText(fmt, level, name)
    assert(fmt == "%s %s" and level == secret and name == "Lady Aster Moonfall")
    self.text = "passed through"
end
afterName(target)
assert(label.text == "passed through")
target.NameAboveText = nil
id = "B"
records.B = { "Birch", "Birch Winter" }
target.Name:SetText(id)
afterName(target)
assert(target.Name.text == "Birch", "a target swap updates the in-frame name with Name Above Frames off")
target.Name:SetText("Sample")
afterName(target, true)
assert(target.Name.text == "Sample")
print("PASS: direct frame names, level prefixes, NPC and restricted fallback, late and deleted profiles")
