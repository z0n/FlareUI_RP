local ns, values, handlers, events, records, units = {}, {}, {}, {}, {}, {}
local editing, queued, lookups = false, nil, 0
function hooksecurefunc(owner, key, fn)
    local original = assert(owner[key])
    owner[key] = function(...) local result = original(...); fn(...); return result end
end
function securecallfunction(fn, ...) return fn(...) end
local secret = {}
function canaccessvalue(value) return value ~= secret end
function canaccessallvalues() return true end
function UnitExists(u) return units[u] == secret and secret or units[u] ~= nil end
function UnitIsPlayer() return true end
function UnitIsConnected() return true end
function UnitIsTapDenied() return false end
function UnitNameUnmodified(u) return units[u] end
TRP3_NameUtil = { GetQualifiedName = UnitNameUnmodified }
AddOn_TotalRP3 = { Player = { CreateFromCharacterID = function(id)
    lookups = lookups + 1
    local r = records[id] or {}
    return { GetCharacteristics = function() return r end }
end } }
TRP3_Addon = {}
TRP3_API = { GameEvents = {}, RegisterCallback = function(_, k, fn) events[k] = fn end }
function strtrim(s) return s:match("^%s*(.-)%s*$") end
function TRP3_API.ParseColorFromHexString(s)
    return { GetRGB = function() return tonumber(s:sub(1, 2), 16) / 255, 0, 0 end }
end
C_Timer = { After = function(_, fn) assert(not queued); queued = fn end }
local function flush() local fn = queued; queued = nil; fn() end
local function Label()
    return { IsShown = function() return true end,
        SetText = function(self, name) self.text = name end,
        SetFormattedText = function(self, fmt, ...) self.text = fmt:format(...) end }
end
local function Tile(unit)
    return { fuiUnit = unit, Name = Label(), NameAboveText = Label(), IsVisible = function() return true end,
        Health = { SetStatusBarColor = function(self, r) self.red = r end }, db = { classColor = true } }
end
local party, raid, boss = Tile("party1"), Tile("raid1"), Tile("boss1")
party.index, FlareUI_Party1 = 1, party
local raidSize = { classColor = true }
raid.flareTile, raid.ctx = true, { fontKey = "raid", Settings = function() return raidSize end }
boss.ctx = { fontKey = "boss" }
local pf = { SlotOn = function(f) return f.index ~= nil end, NameAboveDb = function(f) return f.db end }
FlareUI = { PartyFrames = pf, NameAbove = { SetName = function(f) f.NameAboveText:SetText(units[f.fuiUnit]) end,
        Get = function() return "middle", "fullname" end }, UnitDisplayName = UnitNameUnmodified,
    EditPreviewing = function() return editing end, ClassColorsOn = function(db) return db.classColor end,
    UnitFrames = { HealthColorMode = function() return "off" end, HealthBarColor = function() return 0.5, 0, 0 end },
    db = { profile = { unitframes = { fullNames = true } } } }
assert(loadfile("Profile.lua"))("FlareUI_RP", ns)
assert(loadfile("UnitHealth.lua"))("FlareUI_RP", ns)
assert(loadfile("GroupFrames.lua"))("FlareUI_RP", ns)
units.party1, units.raid1, units.boss1 = "A", "B", "A"
records.A = { CH = "cc0000" }
ns.StartGroupFrames({ registerConfigKey = function(k, v) values[k] = v end, getValue = function(k) return values[k] end,
    registerHandler = function(k, fn) handlers[k] = fn end }, {})
local function draw(f)
    pf.SlotOn(f)
    f.Name:SetText(units[f.fuiUnit])
    FlareUI.NameAbove.SetName(f)
    f.Health:SetStatusBarColor(0.5, 0, 0)
end
flush(); draw(party); draw(raid); draw(boss)
assert(party.Name.text == "A" and party.NameAboveText.text == "A" and party.Health.red == 0.8)
assert(not handlers.flareui_rp_party_names and not handlers.flareui_rp_raid_names)
assert(raid.Health.red == 0.5 and boss.Health.red == 0.5)
party.Name:SetText("native RP name")
local before = lookups
events.REGISTER_DATA_UPDATED(nil, "Stranger"); flush()
assert(lookups == before)
records.B = { CH = "330000" }
events.REGISTER_DATA_UPDATED(nil, "B"); events.GROUP_ROSTER_UPDATE(); flush()
assert(raid.Health.red == 0.2 and party.Name.text == "native RP name")
raid.fuiUnit, units.raid2 = "raid2", "Unknown"
draw(raid); assert(raid.Health.red == 0.5)
units.raid2 = "B"; raidSize.classColor = false
draw(raid); assert(raid.Health.red == 0.5)
raid.db.classColor, raidSize.classColor = false, true
events.GROUP_ROSTER_UPDATE(); flush(); assert(raid.Health.red == 0.2)
handlers.flareui_rp_party_health(nil, false)
assert(party.Health.red == 0.5 and raid.Health.red == 0.2)
editing = true
draw(raid); assert(raid.Health.red == 0.5)
print("PASS: group health settings, native names, recycled raid tiles, host colours and Edit Mode")
