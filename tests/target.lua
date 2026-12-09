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
local playerCharacteristics, targetCharacteristics
function UnitExists(unit) return unit == "player" or id ~= nil end
function UnitIsPlayer(unit) return unit == "player" or not npc end
function UnitNameUnmodified(unit) return unit == "player" and "Self" or id end
function canaccessvalue() return true end
function canaccessallvalues() return not restricted end
TRP3_NameUtil = { GetQualifiedName = function(unit) assert(not restricted and UnitIsPlayer(unit)); return UnitNameUnmodified(unit) end }
AddOn_TotalRP3 = { Player = { CreateFromCharacterID = function(key)
    return { GetCharacteristics = function()
        if key == "Self" then return playerCharacteristics end
        return targetCharacteristics
    end }
end } }
FlareUI = { db = { profile = { unitframes = { units = layouts } } },
    NameAbove = { SetName = function(f, db, unit) if f.NameAboveText then f.NameAboveText:SetText(UnitNameUnmodified(unit)) end end, Get = function(db) if db and db.kind then return "middle", db.kind end end },
    UnitFrames = { SetNameAbove = function() end, ShowsFullName = function(f) return f == playerFrame or full end },
    UnitDisplayName = UnitNameUnmodified, ClassColorsOn = function(db) return db.classColor ~= false end, EditPreviewing = function() return false end }
FlareUI.UnitFrames.FillSlots = function() end
FlareUI.PartyFrames = { Init = function() end }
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
function FlareUI.UFRing.UpdatePlate(f)
    local db = f.ringDb and f.ringDb() or layouts[f.fuiUnit]
    local classBox = UnitIsPlayer(f.fuiUnit) and (db.nameBoxClass or FlareUI.ClassColorsOn(db))
    f.PlateFrame.Strip:SetVertexColor(classBox and 0.5 or 0.8)
end
function hooksecurefunc(t, key, fn)
    if t == FlareUI.PartyFrames or key == "SetText" then
        local host = assert(t[key])
        t[key] = function(...) host(...); fn(...) end
        return
    end
    if t == FlareUI.UFRing and (key == "FightStrip" or key == "UpdatePlate") then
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
        assert(count == 9)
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
assert(values.flareui_rp_companion_names == true)
flush()
target.Name:SetText("native decorated player name")
playerFrame.Name:SetText("native player name")
afterName(target); events.REGISTER_DATA_UPDATED(); flush()
assert(target.Name.text == "native decorated player name" and playerFrame.Name.text == "native player name")
id, npc = "Forest Spider", true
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
function UnitClass() return "Mage", "MAGE" end
local function plate()
    return { IsShown = function() return true end, Strip = { shown = true, IsShown = strip.IsShown, SetVertexColor = strip.SetVertexColor } }
end
target.PlateFrame = plate()
target.Health = { red = 0, SetStatusBarColor = function(self, r) self.red = r end }
local partyDb = { classColor = false, nameBoxClass = true }
FlareUI_Party1 = { fuiUnit = "party1", ringKind = "party", ringDb = function() return partyDb end, PlateFrame = plate() }
layouts.target.classColor, layouts.target.nameBoxClass = false, true
npc, targetCharacteristics = false, { CH = "330000" }
afterName(target)
events.REGISTER_DATA_UPDATED(); flush()
assert(target.PlateFrame.Strip.red == 0.2 and target.Health.red == 0, "colour the box independently of health")
assert(FlareUI_Party1.PlateFrame.Strip.red == 0.2)
handlers.flareui_rp_other_name_boxes(nil, false)
assert(target.PlateFrame.Strip.red == 0.5 and FlareUI_Party1.PlateFrame.Strip.red == 0.5)
handlers.flareui_rp_other_name_boxes(nil, true)
layouts.target.nameBoxClass = false
FlareUI.UFRing.UpdatePlate(target); assert(target.PlateFrame.Strip.red == 0.8)
layouts.target.classColor = true
FlareUI.UFRing.UpdatePlate(target); assert(target.PlateFrame.Strip.red == 0.2)
npc, targetCharacteristics = true, nil
FlareUI.UFRing.UpdatePlate(target); assert(target.PlateFrame.Strip.red == 0.8, "NPC keeps reaction colour")
petData.NH = "330000"
afterName(pet)
assert(pet.Name.text == "Silk" and pet.NameAboveText.text == "Silk" and pet.Health.red == 0.2)
handlers.flareui_rp_companion_names(nil, false)
assert(pet.Name.text == "Forest Spider" and pet.NameAboveText.text == "Forest Spider" and pet.Health.red == 0.2)
handlers.flareui_rp_pet_health(nil, false)
assert(pet.Name.text == "Forest Spider" and pet.Health.red == 1)
handlers.flareui_rp_companion_names(nil, true)
assert(pet.Name.text == "Silk")
restricted = true
FlareUI.UnitDisplayName = function() return "restricted host name" end
afterName(pet); assert(pet.Name.text == "restricted host name")
FlareUI.UnitDisplayName = UnitNameUnmodified
restricted = false
petData.NA = "Silk"
events.REGISTER_DATA_UPDATED(); flush(); assert(pet.Name.text == "Silk")
petData.NA = nil
events.REGISTER_PROFILE_DELETED(); flush()
assert(pet.Name.text == "Forest Spider" and pet.NameAboveText.text == "Forest Spider")
petData.NA = "Silk"
layouts.pet.showLevel = true
FlareUI.UnitShownLevel = function() return 60 end
FlareUI.UnitLevelColor = function() return {} end
function UnitClassification() return "rare" end
FlareUI.NameAbove.LevelText = function(level, _, _, mark) return level .. mark .. " " end
function pet.NameAboveText:SetFormattedText(fmt, ...) self.text = fmt:format(...) end
afterName(pet); assert(pet.NameAboveText.text == "60R Silk")
pet.Name:SetText("Sample"); afterName(pet, true); assert(pet.Name.text == "Sample")
-- Party frames can be created after startup. Each owner's pet has the same game name.
local function partyPet(unit)
    local name = aboveLabel()
    name.SetFormattedText = pet.NameAboveText.SetFormattedText
    return { fuiUnit = unit, Name = name, IsForbidden = function() return false end,
        IsVisible = function() return true end }
end
FlareUI_PartyPet1, FlareUI_PartyPet2 = partyPet("partypet1"), partyPet("partypet2")
local owners = { partypet1 = "Alice", partypet2 = "Bob" }
local links = { Alice_Spider = { data = { NA = "Lace" } }, Bob_Spider = { data = { NA = "Web" } } }
function UnitOwnerGUID(unit) return owners[unit] end
TRP3_API.ui.misc.getCompanionFullID = function(unit) return owners[unit] .. "_Spider", owners[unit] end
TRP3_API.companions.register = { getCompanionProfile = function(key) return links[key] end }
FlareUI.PartyFrames:Init()
local first, second = FlareUI_PartyPet1.Name, FlareUI_PartyPet2.Name
assert(first.text == "Lace" and second.text == "Web")
first:SetText("Forest Spider"); assert(first.text == "Lace", "host health paint must preserve the linked name")
links.Alice_Spider = nil
events.REGISTER_DATA_UPDATED(); flush()
assert(first.text == "Forest Spider" and second.text == "Web")
restricted = true
second:SetText("native restricted name"); assert(second.text == "native restricted name")
restricted = false
second:SetText("Forest Spider"); assert(second.text == "Web")
handlers.flareui_rp_companion_names(nil, false)
assert(second.text == "Forest Spider")
FlareUI.EditPreviewing = function() return true end
second:SetText("Sample")
handlers.flareui_rp_companion_names(nil, true)
assert(second.text == "Sample")
print("PASS: native player labels, linked companions, level prefix, profile refresh and independent player, target and party name boxes")
