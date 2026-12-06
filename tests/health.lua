local id, rgb, db, tick = "Self", { 0.2, 0.4, 0.6 }, { healthColor = "off" }
local bar = { SetStatusBarColor = function(self, ...) self.color = { ... } end }
local frame = { Health = bar, fuiUnit = "target" }
FlareUI_UF_Target = frame
local restricted, low, offline, tapped
function UnitExists() return true end
function UnitIsPlayer() return true end
function UnitIsConnected() return not offline end
function UnitIsTapDenied() return tapped end
function UnitNameUnmodified() return id end
function canaccessallvalues() return not restricted end
function canaccessvalue() return true end
TRP3_NameUtil = { GetQualifiedName = function(unit) assert(not restricted); return unit == "player" and "Me" or id end }
local ns = { Profile = function(unit) return unit, unit == "player" and "Me" or id end,
    ProfileColor = function(unit)
    if unit == "player" then return 0.75, 0, 1 end
    if rgb then return rgb[1], rgb[2], rgb[3] end
end }
function CreateColor(...) return {...} end
Enum = { LuaCurveType = { Step = 1, Linear = 2 } }
C_CurveUtil = { CreateColorCurve = function()
    return { SetType = function(self, kind) self.kind = kind end, AddPoint = function(self, at, color) self[at] = color end }
end }
function UnitHealthPercent() error("use the host evaluator") end
local gradientPoint = 1
local uf = { FillSlots = function() end, HealthColorMode = function(d) return d.healthColor end,
    HealthBarColor = function() assert(not restricted, "unsafe restore"); return 0.5, 0.5, 0.5 end,
    HealthTint = { RED = { 1, 0, 0 }, YELLOW = { 0.95, 0.8, 0.1 }, AT = 0.3, CurveRGB = function(_, curve)
        if curve.kind == Enum.LuaCurveType.Linear then return unpack(curve[gradientPoint]) end
        return unpack(curve[low and 0 or 0.3])
    end } }
FlareUI = { UnitFrames = uf, EditPreviewing = function() return false end, ClassColorsOn = function(settings) return settings.classColor ~= false end,
    db = { profile = { unitframes = { units = { target = db } } } } }
function hooksecurefunc(obj, method, fn) assert(obj == uf and method == "FillSlots"); tick = fn end
assert(loadfile("UnitHealth.lua"))("FlareUI_RP", ns)
ns.StartUnitHealth()
ns.healthEnabled.target = true
ns.ReadHealthColor("target")
local function check(expected) tick(frame, "health"); assert(bar.color[1] == expected) end
check(0.2)
db.classColor = false; check(0.5)
bar:SetStatusBarColor(0.7); check(0.7)
db.classColor = true; check(0.2)
ns.healthEnabled.target = false
check(0.5)
bar:SetStatusBarColor(0.9); check(0.9)
ns.healthEnabled.target = true
check(0.2)
db.healthColor = "low"
check(0.2)
low = true
check(1)
db.healthColor = "health"
check(0.2)
gradientPoint = 0.5; check(0.95)
gradientPoint = 0; check(1)
db.classColor = false; check(0.5)
bar:SetStatusBarColor(0.7); check(0.7)
db.classColor = true
db.healthColor = "off"
check(0.2)
id = "Other"; check(0.5) -- a health tick before the target's name update
rgb = { 0, 1, 0 }; ns.ReadHealthColor("target"); check(0)
FlareUI_UF_Player = { fuiUnit = "player", Health = { SetStatusBarColor = bar.SetStatusBarColor } }
FlareUI.db.profile.unitframes.units.player = { healthColor = "low" }
ns.healthEnabled.player = true
ns.ReadHealthColor("player")
local function playerCheck(expected)
    tick(FlareUI_UF_Player, "health")
    assert(FlareUI_UF_Player.Health.color[1] == expected)
end
playerCheck(1); check(0)
low = false; playerCheck(0.75)
ns.healthEnabled.player = false; playerCheck(0.5); check(0)
offline = true; check(0.5)
offline = false; check(0)
tapped = true; check(0.5)
tapped = false; check(0)
restricted = true; check(0)
ns.healthEnabled.target = false; check(0)
restricted = false; check(0.5)
ns.healthEnabled.target = true; check(0)
rgb = nil; ns.ReadHealthColor("target"); check(0.5)
for unit, key in pairs({ focus = "Focus", targettarget = "TargetOfTarget", focustarget = "TargetOfFocus" }) do
    local f = { fuiUnit = unit, Health = { SetStatusBarColor = bar.SetStatusBarColor } }
    _G["FlareUI_UF_" .. key] = f
    local settings = { healthColor = "off" }
    FlareUI.db.profile.unitframes.units[unit] = settings
    ns.healthEnabled[unit] = true
    id, rgb = "First", { 0.3, 0.2, 0.7 }
    ns.ReadHealthColor(unit)
    tick(f, "health"); assert(f.Health.color[1] == 0.3)
    id = "Second" -- host health poll can precede the chained unit's name update
    tick(f, "health"); assert(f.Health.color[1] == 0.5)
    ns.ReadHealthColor(unit)
    settings.classColor = false
    f.Health:SetStatusBarColor(0.8)
    tick(f, "health"); assert(f.Health.color[1] == 0.8)
end
print("PASS: target profile colour, low warning, gradient and host fallback")
