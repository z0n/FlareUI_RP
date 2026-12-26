local ns, handlers, values, elements = {}, {}, {}, {}
local person, restricted = "A", false
local plate = { unit = "nameplate1", kind = "friendlyPlayer", gamePlate = { IsForbidden = function() return false end },
    nameOnly = true, tdb = {}, name = {
        SetShown = function(self, shown) self.shown = shown end,
        SetText = function(self, text) self.text = text end,
        SetTextColor = function(self, r, g, b) self.red, self.green, self.blue = r, g, b end,
    } }
local info = { isRoleplayUnit = true }
local nativeName = "|Ticon:16|t (OOC) B"
local paints = {}
FlareUI = { Nameplates = { RP = { active = true, info = { nameplate1 = info } }, byUnit = { nameplate1 = plate },
    RPColor = function() return info.shouldColorName and info.color end,
    UpdateName = function(p)
        paints[#paints + 1] = "name"
        p.name:SetText(info.shouldHide and "" or nativeName)
        p.name:SetTextColor(info.shouldColorName and 0.75 or 0.5)
    end } }
local raid, guild
function UnitIsInMyGuild() return guild end
function IsInRaid() return raid end
function UnitInRaid() return 1 end
function UnitInParty() return true end
function hooksecurefunc(t, key, fn)
    local original = t[key]
    t[key] = function(...) original(...); fn(...) end
end
local records = { Me = { guild = " NIGHT WATCH " } }
local secret = {}
local gameGuild
local gameTitle
local parchment = { 0.93, 0.85, 0.68 }
FlareUI.PALETTE = { parchment = parchment }
local function isParchment(label)
    return label.red == parchment[1] and label.green == parchment[2] and label.blue == parchment[3]
end
function UnitPVPName() return gameTitle end
function FlareUI.Nameplates.TitlesOn(db, kind)
    if db.showTitles == nil then return kind == "friendlyNpc" or kind == "enemyNpc" end
    return db.showTitles
end
local fullTitleEnabled = true
function FlareUI.Nameplates.RPTitle(p)
    local current = FlareUI.Nameplates.RP.info[p.unit]
    if current and current.isRoleplayUnit and not current.shouldHide and fullTitleEnabled then
        return current.fullTitle or current.fullTitleUncropped
    end
end
function FlareUI.Nameplates.UpdateTitleLine(p)
    paints[#paints + 1] = "title"
    if not p.npcTitle then return end
    local player = p.kind == "friendlyPlayer" or p.kind == "enemyPlayer"
    local title = player and FlareUI.Nameplates.RPTitle(p) or gameTitle
    p.npcTitle.shown = p.nameOnly and FlareUI.Nameplates.TitlesOn(p.tdb, p.kind) and title and canaccessvalue(title)
    if p.npcTitle.shown then p.npcTitle:SetText(title); p.npcTitle:SetTextColor(unpack(parchment)) end
end
function FlareUI.Nameplates.UpdateTitle(p)
    FlareUI.Nameplates.UpdateTitleLine(p)
    FlareUI.Nameplates.UpdateGuild(p)
end
-- Only the name visibility portion of FlareUI's UpdateTarget.
function FlareUI.Nameplates.UpdateTarget(p, targetPlate)
    if not p.nameOnly then
        local text = p.gamePlate == targetPlate or not p.tdb.textOnTarget
        p.name:SetShown(p.nameSlot ~= nil and text)
    end
end
function FlareUI.Nameplates.UpdateAll(p, claim)
    FlareUI.Nameplates.UpdateName(p)
    if claim then
        p.npcTitle.shown, p.guildName.shown = false, false
    else
        FlareUI.Nameplates.UpdateTitle(p)
    end
    FlareUI.Nameplates.UpdateTarget(p, nil)
end
function GetGuildInfo() return gameGuild end
FlareUI.Nameplates.UpdateGuild = function(p)
    paints[#paints + 1] = "guild"
    if not p.guildName then return end
    p.guildName.shown = p.nameOnly and p.tdb.showGuild and
        (p.kind == "friendlyPlayer" or p.kind == "enemyPlayer") and gameGuild and canaccessvalue(gameGuild)
    if p.guildName.shown then p.guildName:SetText("<" .. gameGuild .. ">"); p.guildName:SetTextColor(unpack(parchment)) end
end
function canaccessvalue(value) return value ~= secret end
function canaccessallvalues(...)
    for i = 1, select("#", ...) do if select(i, ...) == secret then return false end end
    return true
end
function UnitIsPlayer() return person ~= "Spider" end
function UnitNameUnmodified() return restricted and secret or person end
TRP3_NameUtil = { GetQualifiedName = function() assert(not restricted and person ~= "Spider"); return person end }
AddOn_TotalRP3 = { Player = { CreateFromCharacterID = function(id)
    local data = records[id] or {}
    return { GetCustomGuildMembership = function() return { name = data.guild } end }
end } }
AddOn_TotalRP3.Player.GetCurrentUser = function() return AddOn_TotalRP3.Player.CreateFromCharacterID("Me") end
function strcmputf8i(a, b) return a:lower() == b:lower() and 0 or 1 end
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
local onProfileUpdate, pending, latestInfo
TRP3_API = { globals = { player_id = "Me" }, RegisterCallback = function(_, event, fn)
    assert(event == "REGISTER_DATA_UPDATED")
    onProfileUpdate = fn
end }
C_Timer = { After = function(_, fn) assert(not pending); pending = fn end }
local function flush()
    local fn = assert(pending)
    pending = nil
    fn()
end
local module = { UpdateNamePlateForUnit = function(_, unit)
    assert(unit == plate.unit)
    -- FlareUI receives TRP3's fresh display info and repaints its plate.
    FlareUI.Nameplates.RP.info[unit] = latestInfo
    FlareUI.Nameplates.UpdateName(plate)
    FlareUI.Nameplates.UpdateTitle(plate)
end }
FlareUI.Nameplates.RP.Module = function() return module end
assert(loadfile("Profile.lua"))("FlareUI_RP", ns)
assert(loadfile("Nameplates.lua"))("FlareUI_RP", ns)
ns.StartNameplates({ registerConfigKey = function(k, v) if values[k] == nil then values[k] = v end end,
    getValue = function(k) return values[k] end, registerHandler = function(k, f) handlers[k] = f end }, elements)
local paint = FlareUI.Nameplates.UpdateName
assert(table.concat(paints, ",") == "title,guild", "startup uses the saved title setting")
for key, expected in pairs({
    flareui_rp_split_full_titles = "title,guild",
    flareui_rp_companion_titles = "title,guild",
    flareui_rp_plate_guilds = "guild",
    flareui_rp_plate_guild_colours = "name",
}) do
    paints = {}
    handlers[key](nil, not values[key])
    handlers[key](nil, values[key])
    assert(table.concat(paints, ",") == expected .. "," .. expected, key)
end
person = "B"
local label = { SetText = plate.name.SetText, SetTextColor = plate.name.SetTextColor,
    IsShown = function(self) return self.shown end, Show = function(self) self.shown = true end,
    ClearAllPoints = function(self) self.anchor = nil end, SetPoint = function(self, _, anchor) self.anchor = anchor end }
plate.guildName, plate.tdb.showGuild = label, true
local paintGuild = FlareUI.Nameplates.UpdateGuild
records.B = { guild = "  Night Watch  " }
paintGuild(plate); assert(not label.shown, "RP guild names are opt-in")
handlers.flareui_rp_plate_guilds(nil, true)
assert(isParchment(label), "newly revealed RP guild uses parchment with RP titles off")
FlareUI.Nameplates.UpdateTitle(plate)
assert(label.shown and label.text == "<Night Watch>" and label.anchor == plate.name)
plate.npcTitle = { IsShown = function() return true end, SetTextColor = label.SetTextColor }
plate.kind = "friendlyPlayer"; paintGuild(plate)
assert(label.anchor == plate.npcTitle)
gameGuild = "Stock"; paintGuild(plate); assert(label.text == "<Night Watch>")
handlers.flareui_rp_plate_guilds(nil, false); assert(label.text == "<Stock>")
handlers.flareui_rp_plate_guilds(nil, true)
records.B.guild = string.rep(" ", 8000); paintGuild(plate); assert(label.text == "<Stock>")
records.B.guild = "Night Watch"
restricted = true; paintGuild(plate); assert(label.text == "<Stock>")
restricted = false
person = "A"; paintGuild(plate); assert(label.text == "<Stock>")
person = "B"; gameGuild = secret; paintGuild(plate); assert(not label.shown)
gameGuild = nil; plate.tdb.showGuild = false; paintGuild(plate); assert(not label.shown)
plate.tdb.showGuild = true; plate.nameOnly = false; paintGuild(plate); assert(not label.shown)
plate.nameOnly = true; plate.kind = "friendlyNpc"; paintGuild(plate); assert(not label.shown)
handlers.flareui_rp_plate_guilds(nil, false)
plate.kind, plate.tdb.guildColor, plate.tdb.groupColor, plate.tdb.showGuild = "friendlyPlayer", true, false, false
ChatTypeInfo = { GUILD = { r = 0.1, g = 0.9, b = 0.2 } }
paint(plate); assert(plate.name.red == 0.5, "RP guildmate colour is opt-in")
handlers.flareui_rp_plate_guild_colours(nil, true)
paint(plate); assert(plate.name.red == 0.1 and plate.name.green == 0.9 and not label.shown)
records.Me.guild = "Other"; paint(plate)
assert(plate.name.red == 0.5, "changing own guild restores other plates")
records.Me.guild = "Night Watch"; paint(plate)
assert(plate.name.red == 0.1)
guild = secret; paint(plate); assert(plate.name.red == 0.5)
guild = false; plate.tdb.groupColor = true; paint(plate); assert(plate.name.red == 0.5)
plate.tdb.groupColor = false; plate.kind = "enemyPlayer"; paint(plate); assert(plate.name.red == 0.5)
plate.kind = "friendlyPlayer"; plate.nameOnly = false; paint(plate); assert(plate.name.red == 0.5)
plate.nameOnly = true; plate.tdb.guildColor = false; paint(plate); assert(plate.name.red == 0.5)
plate.tdb.guildColor = true
handlers.flareui_rp_plate_guild_colours(nil, false); assert(plate.name.red == 0.5)
handlers.flareui_rp_plate_guild_colours(nil, true)
plate.npcTitle = { SetText = label.SetText, IsShown = label.IsShown, Show = label.Show, SetTextColor = label.SetTextColor }
function plate.npcTitle:SetWordWrap(on) self.wrap = on end
function plate.npcTitle:GetStringHeight() return 32 end
plate.box = {}
function plate.name:SetPoint(point, box, relative, x, y)
    assert(point == "CENTER" and box == plate.box and relative == "CENTER" and x == 0)
    self.lift = y
end
plate.tdb.showTitles, plate.tdb.showGuild = true, true
info.title = "Captain"
handlers.flareui_rp_plate_guilds(nil, true)
local updateTitle = FlareUI.Nameplates.UpdateTitle
updateTitle(plate); assert(not plate.npcTitle.shown and label.anchor == plate.name)
info.fullTitle = "Keeper of the Watch"; updateTitle(plate)
assert(plate.npcTitle.text == "Keeper of the Watch" and label.anchor == plate.npcTitle)
info.shouldColorName, info.color = true, {}
paint(plate)
assert(plate.name.text == nativeName and plate.name.red == 0.75, "native RP name and colour beat guild highlighting")
info.shouldColorName = false
info.shouldHide = true
paint(plate); updateTitle(plate)
assert(plate.name.text == "" and not plate.npcTitle.shown and not label.shown)
info.shouldHide = false
paint(plate); updateTitle(plate)
assert(label.shown and plate.npcTitle.shown)
onProfileUpdate(nil, person); assert(not pending, "TRP3 already updates mapped character IDs")
-- TRP3 repaints the name and title without rerunning target visibility.
plate.nameOnly, plate.nameSlot, plate.tdb.textOnTarget = false, "left", true
latestInfo = info
FlareUI.Nameplates.UpdateAll(plate)
module:UpdateNamePlateForUnit(plate.unit)
assert(plate.name.text == nativeName and not plate.name.shown, "profile refresh revealed an untargeted bar name")
FlareUI.Nameplates.UpdateTarget(plate, plate.gamePlate)
module:UpdateNamePlateForUnit(plate.unit)
assert(plate.name.shown and plate.name.red == 0.5, "target keeps its visible bar name and native colour")
FlareUI.Nameplates.UpdateTarget(plate, nil)
handlers.flareui_rp_plate_guild_colours(nil, true)
assert(not plate.name.shown, "guild colour refresh revealed a former target")
plate.nameOnly, plate.nameSlot = true, nil
plate.name:SetShown(true)
FlareUI.Nameplates.UpdateAll(plate)
assert(plate.name.shown and plate.name.red == 0.1, "Name Only keeps its visible RP guild highlight")
plate.tdb.textOnTarget, latestInfo = nil, nil
onProfileUpdate(nil, nil, "deleted-profile")
onProfileUpdate(nil, nil, "another-profile")
flush()
assert(plate.name.red == 0.5 and not plate.npcTitle.shown and not label.shown, "withdrawn data must stay withdrawn")
FlareUI.Nameplates.RP.info.nameplate1 = info
info.fullTitleUncropped = "Knight of the Silver Hand || Veteran of the Third War"
updateTitle(plate)
assert(plate.npcTitle.wrap and plate.npcTitle.text == "Knight of the Silver Hand\nVeteran of the Third War")
assert(plate.name.lift == 33 and label.anchor == plate.npcTitle)
FlareUI.Nameplates.UpdateAll(plate)
assert(plate.name.lift == 33 and plate.npcTitle.wrap, "an ordinary full repaint keeps the split title")
person = "A"
FlareUI.Nameplates.RP.info.nameplate1 = nil
FlareUI.Nameplates.UpdateAll(plate, true)
assert(not plate.npcTitle.shown and not label.shown and plate.name.lift == 0 and not plate.npcTitle.wrap,
    "a reused Name Only plate must be centred before the queued title paint")
paint(plate); updateTitle(plate)
assert(plate.name.lift == 0 and not plate.npcTitle.shown and not label.shown)
person = "B"
FlareUI.Nameplates.RP.info.nameplate1 = info
updateTitle(plate)
handlers.flareui_rp_split_full_titles(nil, false)
assert(plate.npcTitle.text == info.fullTitle and not plate.npcTitle.wrap and plate.name.lift == 0)
handlers.flareui_rp_split_full_titles(nil, true)
assert(plate.npcTitle.text == "Knight of the Silver Hand\nVeteran of the Third War" and plate.name.lift == 33)
fullTitleEnabled = false; updateTitle(plate)
assert(plate.npcTitle.wrap == false and not plate.npcTitle.shown and label.anchor == plate.name)
assert(plate.name.lift == 0)
fullTitleEnabled = true; updateTitle(plate)
info.fullTitleUncropped = " | Keeper || |   |cffff0000Warden|r|Herald | "
updateTitle(plate)
assert(plate.npcTitle.text == "Keeper\n|cffff0000Warden|r\nHerald" and label.anchor == plate.npcTitle)
info.fullTitleUncropped = " || | "
updateTitle(plate); assert(plate.npcTitle.text == info.fullTitle and not plate.npcTitle.wrap)
info.fullTitleUncropped = "Knight of the Silver Hand\n"
updateTitle(plate); assert(plate.npcTitle.text == info.fullTitle and not plate.npcTitle.wrap and plate.name.lift == 0)
local invisible = "|cffff0000 \194\160\226\128\139|r"
info.fullTitleUncropped = "Étoile\194\160du Nord | " .. invisible .. " | Warden"
updateTitle(plate); assert(plate.npcTitle.text == "Étoile\194\160du Nord\nWarden")
info.fullTitleUncropped = "Wanderer - Alchemist | Half-Elf - Explorer- Keeper -Warden"
updateTitle(plate)
assert(plate.npcTitle.text == "Wanderer\nAlchemist\nHalf-Elf\nExplorer- Keeper -Warden")
info.fullTitleUncropped = "< Explorer >   < Paladin >< Blacksmith >"
updateTitle(plate); assert(plate.npcTitle.text == "< Explorer >\n< Paladin >\n< Blacksmith >")
for _, framed in ipairs({ "< • [ Tanner - Tea Lover - Scavenger ] • >", "• [Tanner - Tea Lover - Scavenger] •" }) do
    info.fullTitleUncropped = framed
    updateTitle(plate); assert(plate.npcTitle.text == "Tanner\nTea Lover\nScavenger")
end
info.fullTitleUncropped = "< • [ Tea Lover ] • >"
updateTitle(plate); assert(plate.npcTitle.text == info.fullTitle)
info.fullTitleUncropped = "• [Tanner] • - • [Scavenger] •"
updateTitle(plate); assert(plate.npcTitle.text == "• [Tanner] •\n• [Scavenger] •")
info.fullTitleUncropped = "« ✦✦ {Éclaireur │ 茶師} ✦✦ »"
updateTitle(plate); assert(plate.npcTitle.text == "Éclaireur\n茶師")
info.fullTitleUncropped = "★ Keeper - Seeker ☆"
updateTitle(plate); assert(plate.npcTitle.text == "★ Keeper\nSeeker ☆")
info.fullTitleUncropped = "Érudite - Été"
updateTitle(plate); assert(plate.npcTitle.text == "Érudite\nÉté")
for _, case in ipairs({
    { "◆ | Tanner | Scavenger | ◆", "Tanner\nScavenger" },
    { "« | Tanner | ★ | Scavenger | »", "Tanner\n★\nScavenger" },
    { "~~ | Tanner | Scavenger | ~~", "Tanner\nScavenger" },
    { "• | Tanner | •", "•\nTanner\n•" },
    { 'War Veteran • Tracker • "Exiled"', 'War Veteran\nTracker\n"Exiled"' },
    { "Scout•Ranger • |Hitem:1|hSilver • Gold|h", "Scout•Ranger\n|Hitem:1|hSilver • Gold|h" },
    { "• Tanner • / • Scout • │ Guard • Tracker", "• Tanner •\n• Scout •\nGuard\nTracker" },
    { "◆ | Tanner | Scavenger", "◆\nTanner\nScavenger" },
    { "~~ | Tanner | Scavenger | ~", "~~\nTanner\nScavenger\n~" },
    { "Guard | Tanner | Scavenger | Guard", "Guard\nTanner\nScavenger\nGuard" },
    { "Deathstalker l Travelling Sword-For-Hire", "Deathstalker\nTravelling Sword-For-Hire" },
    { "Evocator Tenebrosus / Afflicted Afflictor / Shadow of the Gallows", "Evocator Tenebrosus\nAfflicted Afflictor\nShadow of the Gallows" },
    { "Scout/Ranger / |Hitem:1|hSilver / Gold|h", "Scout/Ranger\n|Hitem:1|hSilver / Gold|h" },
    { "|Hitem:1|hSilver l Gold|h l Locksmith", "|Hitem:1|hSilver l Gold|h\nLocksmith" },
}) do
    info.fullTitleUncropped = case[1]
    updateTitle(plate); assert(plate.npcTitle.text == case[2], case[1])
end
info.fullTitleUncropped = "Knight of the Silver Hand │ Veteran of the Third War｜Explorer"
updateTitle(plate); assert(plate.npcTitle.text == "Knight of the Silver Hand\nVeteran of the Third War\nExplorer")
info.fullTitleUncropped = "|Hitem:1|h<First><Second>|h │ Keeper’s Oath > All"
updateTitle(plate); assert(plate.npcTitle.text == "|Hitem:1|h<First><Second>|h\nKeeper’s Oath > All")
info.fullTitle = nil
fullTitleEnabled = false
gameTitle = secret; updateTitle(plate); assert(not plate.npcTitle.shown and label.anchor == plate.name)
gameTitle = "Corporal"; updateTitle(plate); assert(plate.npcTitle.text == gameTitle)
fullTitleEnabled, info.fullTitleUncropped = true, nil
updateTitle(plate); assert(plate.npcTitle.text == gameTitle, "never repeat the short prefix as subtext")
info.fullTitle = "Native cropped RP title"
plate.tdb.showTitles = false; updateTitle(plate); assert(not plate.npcTitle.shown)
plate.tdb.showTitles = true; updateTitle(plate); assert(plate.npcTitle.text == info.fullTitle)
info.fullTitle = nil
local owner, linked = "Other-Realm", nil
function UnitOwnerGUID() return owner end
TRP3_API.ui = { misc = { getTargetType = function() return "pet" end,
    isTargetTypeACompanion = function(k) return k == "pet" end,
    getCompanionFullID = function()
        return owner .. "_Spider", owner
    end } }
TRP3_API.companions = { register = { getCompanionProfile = function(id)
    assert(id == "Other-Realm_Spider"); return linked
end } }
person, plate.kind, gameTitle = "Spider", "minion", "Other's Pet"
linked = { data = { NA = "Silk", TI = "Scout / Tracker" } }
assert(values.flareui_rp_companion_titles == false)
updateTitle(plate); assert(plate.npcTitle.text == gameTitle)
handlers.flareui_rp_companion_titles(nil, true)
assert(plate.npcTitle.text == "Scout / Tracker" and not plate.npcTitle.wrap and not label.shown)
handlers.flareui_rp_companion_titles(nil, false); assert(plate.npcTitle.text == gameTitle)
handlers.flareui_rp_companion_titles(nil, true); assert(plate.npcTitle.text == "Scout / Tracker")
FlareUI.Nameplates.RP.info.nameplate1 = nil
updateTitle(plate)
assert(plate.npcTitle.text == gameTitle and not plate.npcTitle.wrap and plate.name.lift == 0)
latestInfo = { isRoleplayUnit = true }
onProfileUpdate(nil, nil, "late-companion")
flush()
assert(plate.npcTitle.text == "Scout / Tracker" and plate.npcTitle.shown)
plate.kind, plate.tdb = "friendlyMinion", { plate = "name", showTitles = false }
updateTitle(plate); assert(not plate.npcTitle.shown, "reused plate must respect the friendly minion's title setting")
plate.tdb.showTitles = true
updateTitle(plate); assert(plate.npcTitle.shown and plate.npcTitle.text == "Scout / Tracker")
plate.kind, plate.tdb.showTitles, owner = "minor", false, nil
updateTitle(plate)
assert(not plate.npcTitle.shown, "recycled minor mob must not retain the companion title")
print("PASS: native decorated plate names and colours, title modes, RP guilds, withdrawn and recycled plate data")
