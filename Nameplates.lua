local _, ns = ...
local np, guilds, guildColours, companionTitles
local splitFullTitles

-- Only extend a plate for which TRP3 currently supplies visible RP data.
local function Eligible(p)
    if not (p.nameOnly and not p.hiddenPlate and not p.unitHidden and p.gamePlate and not p.gamePlate:IsForbidden() and canaccessvalue(p.unit) and p.unit
        and np.byUnit[p.unit] == p and np.RP.active) then return false end
    local info = np.RP.info[p.unit]
    return info and info.isRoleplayUnit and not info.shouldHide
end

-- Use the reason for FlareUI's colour, not its RGB: class and group palettes
-- can have identical values. An unset raid option inherits the party option.
local function PaintGuildColour(p)
    local db = p.tdb
    if not (guildColours and db and db.guildColor and p.kind == "friendlyPlayer" and Eligible(p)) or np.RPColor(p) then return end
    local member
    if IsInRaid() then
        local raid = db.raidColor
        if raid == nil then raid = db.groupColor end
        if raid then member = UnitInRaid(p.unit) end
    elseif db.groupColor then
        member = UnitInParty(p.unit)
    end
    if not canaccessvalue(member) or member then return end
    if UnitIsInMyGuild then
        local guild = UnitIsInMyGuild(p.unit)
        if not canaccessvalue(guild) or guild then return end
    end
    if not ns.SharesProfileGuild(ns.Profile(p.unit)) then return end
    -- Same as Bar must not replace this guild colour on the next bar update.
    p.nameFollowsBar = nil
    local color = ChatTypeInfo.GUILD
    p.name:SetTextColor(color.r, color.g, color.b)
    if p.aboveKind and p.aboveName and p.aboveName:IsShown() then
        p.aboveName:SetTextColor(color.r, color.g, color.b)
    end
end

-- strtrim handles ordinary spaces. Check a copy for common invisible UTF-8
-- characters and WoW colour escapes; keep visible titles exactly as supplied.
local function HasTitleText(text)
    if not text or text == "" then return false end
    if not text:find("[|\128-\255]") then return true end -- already trimmed
    local visible = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    visible = visible:gsub("\194\160", "")                 -- non-breaking space
        :gsub("\226\128[\128-\143]", "")                  -- U+2000..200F spaces and zero-width marks
        :gsub("\226\128\175", ""):gsub("\226\129\160", "") -- narrow NBSP and word joiner
        :gsub("\239\187\191", "")                          -- zero-width no-break space
    return visible:find("%S") ~= nil
end

local closingMark = { ["<"] = ">", ["["] = "]", ["("] = ")", ["{"] = "}",
    ["«"] = "»", ["‹"] = "›", ["【"] = "】", ["《"] = "》" }

local function UnframeRows(rows)
    local n = #rows
    while true do
        local first, last = rows[1], rows[n]
        local left = first:match("^([^\128-\191][\128-\191]*)")
        if not left then return end
        local right = closingMark[left]
        if not right then
            -- Symmetric ornaments: common ASCII flourishes, dots, and Unicode
            -- shapes/symbols/dingbats (U+2500..27BF). Never guess at letters.
            if not (left == "*" or left == "~" or left == "=" or left == "·" or left == "•"
                or left:match("^\226[\148-\158][\128-\191]$")) then return end
            right = left
        end
        local edge = #left
        while first:sub(edge + 1, edge + #left) == left do edge = edge + #left end
        local tail = right:rep(edge / #left)
        if last:sub(-#tail) ~= tail then return end
        if edge == #first and last == tail then
            -- Separators can put the frame on rows of its own. Keep a
            -- single enclosed role framed, and leave interior rows verbatim.
            if n >= 4 then
                rows[n] = nil
                table.remove(rows, 1)
            end
            return
        end
        local a, b = strtrim(first:sub(edge + 1)), strtrim(last:sub(1, -#tail - 1))
        if not HasTitleText(a) or not HasTitleText(b) then return end
        -- If a mark also occurs inside, it may belong to an individual role.
        for i = 1, n do
            local text = i == 1 and a or i == n and b or rows[i]
            if text:find(left, 1, true) or text:find(right, 1, true) then return end
        end
        rows[1], rows[n] = a, b
    end
end

local bars = { ["|"] = true, ["||"] = true, ["│"] = true, ["｜"] = true }
local spaced = { ["-"] = true, ["/"] = true, l = true, ["•"] = true }
local closing = {}
for _, close in pairs(closingMark) do closing[close] = true end

local function IsSeparator(title, start, mark, glyph)
    if bars[glyph] then return true end
    if not spaced[glyph] then return false end
    local after = mark + #glyph
    if title:sub(mark - 1, mark - 1) ~= " " or title:sub(after, after) ~= " " then return false end
    if glyph ~= "•" then return true end

    -- Bullets can also frame a role, as in "• [Tanner] • - • [Scout] •".
    local left = title:sub(start, mark - 1):match("(%S+)%s+$")
    local right = title:match("^%s+(%S+)", after)
    return left and right and not closingMark[left] and not closing[right]
        and not bars[right] and not spaced[right]
end

-- Candidate bytes include the UTF-8 lead bytes of •, │ and ｜. Match the
-- complete character before splitting; skip separators inside inline markup.
local titleMarks = "[|l/%->\226\239]"
local function FullTitleRows(title)
    local mark = title and title:find(titleMarks)
    if not mark then return end
    local rows, start, coloured = {}, 1, false
    while mark do
        local _, last, rowEnd, nextStart
        local glyph = title:sub(mark, mark)
        if glyph == "\226" or glyph == "\239" then glyph = title:sub(mark, mark + 2) end
        if glyph == "|" then
            local code = title:sub(mark + 1, mark + 1)
            if code == "c" then
                _, last = title:find("^|c%x%x%x%x%x%x%x%x", mark)
                if last then coloured = true end
            elseif code == "r" and coloured then
                last, coloured = mark + 1, false
            elseif code == "T" or code == "A" or code == "H" then
                local close = "|" .. code:lower()
                _, last = title:find(close, mark + 2, true)
                if last and code == "H" then _, last = title:find(close, last + 1, true) end
            elseif code == "|" then
                glyph = "||"
            end
        end
        if glyph == ">" then
            -- Keep both brackets on their respective rows, even with no gap.
            _, nextStart = title:find("^>%s*<", mark)
            rowEnd = mark
        elseif not last and IsSeparator(title, start, mark, glyph) then
            nextStart = mark + #glyph
        end
        if nextStart then
            local row = strtrim(title:sub(start, rowEnd or mark - 1))
            if HasTitleText(row) then rows[#rows + 1] = row end
            start = nextStart
            last = start - 1
        end
        mark = title:find(titleMarks, (last or mark) + 1)
    end
    if start == 1 then return end
    local row = strtrim(title:sub(start))
    if HasTitleText(row) then rows[#rows + 1] = row end
    if #rows < 2 then return end
    UnframeRows(rows)
    return table.concat(rows, "\n")
end

local wrappedTitles = setmetatable({}, { __mode = "k" })

-- When stock has no text, it hides the line before applying its parchment.
-- Match the host on lines that only become visible because of an RP profile.
local function ShowRPLine(label)
    local c = FlareUI.PALETTE.parchment
    label:SetTextColor(c[1], c[2], c[3], 1)
    label:Show()
end

local function ResetSplitTitle(p)
    local label = p.npcTitle
    if label and wrappedTitles[label] then
        label:SetWordWrap(false)
        if p.nameOnly then p.name:SetPoint("CENTER", p.box, "CENTER", 0, 0) end
        wrappedTitles[label] = nil
    end
end

local function PaintTitle(p)
    if not p.gamePlate or p.gamePlate:IsForbidden() then return end
    ResetSplitTitle(p)
    local label = p.npcTitle
    if not (label and Eligible(p) and p.tdb and np.TitlesOn(p.tdb, p.kind)) then return end
    local title
    if p.kind == "friendlyPlayer" or p.kind == "enemyPlayer" then
        if not splitFullTitles or not label:IsShown() or not np.RPTitle(p) then return end
        title = FullTitleRows(np.RP.info[p.unit].fullTitleUncropped)
        -- No separate roles: preserve TRP3's normal cropping and text.
        if not title then return end
        label:SetWordWrap(true)
        wrappedTitles[label] = true
    else
        if not companionTitles then return end
        title = ns.CompanionTitle(ns.CompanionData(p.unit))
        if not HasTitleText(title) then return end
    end
    label:SetText(title)
    if not label:IsShown() then ShowRPLine(label) end
    if wrappedTitles[label] then
        -- Move the existing centre anchor, not the plate or its hit area.
        -- The title and guild follow the name through FlareUI's own anchors.
        p.name:SetPoint("CENTER", p.box, "CENTER", 0, label:GetStringHeight() + 1)
    end
end

local function PaintGuild(p)
    local label = p.guildName
    if not (guilds and label and Eligible(p) and p.tdb and p.tdb.showGuild) then return end
    if p.kind ~= "friendlyPlayer" and p.kind ~= "enemyPlayer" then return end
    -- Stock hides both absent and restricted guilds. Only fill the former.
    if not label:IsShown() and not canaccessvalue((GetGuildInfo(p.unit))) then return end
    local guild = ns.ProfileGuild(ns.Profile(p.unit))
    if not guild then return end
    label:SetText("<" .. guild .. ">")
    if not label:IsShown() then
        label:ClearAllPoints()
        label:SetPoint("TOP", (p.npcTitle and p.npcTitle:IsShown()) and p.npcTitle or p.name, "BOTTOM", 0, -1)
        ShowRPLine(label)
    end
end

-- The host repaints names and both lines on TRP3 plate callbacks. Repaint
-- existing plates ourselves when one of our settings changes.
local function Refresh(update)
    for _, p in pairs(np.byUnit) do
        if p.gamePlate and not p.gamePlate:IsForbidden() then
            update(p)
        end
    end
end

function ns.StartNameplates(config, elements)
    np = FlareUI.Nameplates
    if not (np and np.UpdateName and np.RP and np.RPColor and np.byUnit) then return end
    hooksecurefunc(np, "UpdateName", PaintGuildColour)
    if np.UpdateTitleLine and np.UpdateTitle then
        local key = "flareui_rp_companion_titles"
        local saved = TRP3_Configuration
        if saved and saved[key] == nil then
            local mode = saved.flareui_rp_plate_titles
            if mode == "short" or mode == "full" then saved[key] = true end
        end
        config.registerConfigKey(key, false)
        companionTitles = config.getValue(key)
        config.registerHandler(key, function(_, on) companionTitles = on; Refresh(np.UpdateTitle) end)
        elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = key, title = "Show companion titles",
            help = "Show a linked companion's profile title on its Name Only plate. In FlareUI's Plate Types, select Friendly Minion or Enemy Minion. Enable Under the Name > Title for each type you want to show titles on." }
        local splitKey = "flareui_rp_split_full_titles"
        config.registerConfigKey(splitKey, true)
        splitFullTitles = config.getValue(splitKey)
        config.registerHandler(splitKey, function(_, on)
            splitFullTitles = on
            Refresh(np.UpdateTitle)
        end)
        elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = splitKey, title = "Split full titles into lines",
            help = "Split a player's full title at role separators such as a spaced slash. In TRP3 > Settings > Nameplates, set Customize nameplate subtext to Full Titles or Full Title + Guild Name. In FlareUI, enable Under the Name > Title on the player's Name Only plate." }
        -- The host anchors the guild immediately after painting this title line.
        hooksecurefunc(np, "UpdateTitleLine", PaintTitle)
        -- A claim hides the previous title and queues its repaint. Restore the
        -- name anchor now: a reused plate can skip the host's layout pass.
        hooksecurefunc(np, "UpdateAll", function(p, claim)
            if claim and p.gamePlate and not p.gamePlate:IsForbidden() then ResetSplitTitle(p) end
        end)
    end
    if np.UpdateGuild then
        local guildKey = "flareui_rp_plate_guilds"
        config.registerConfigKey(guildKey, false)
        guilds = config.getValue(guildKey)
        config.registerHandler(guildKey, function(_, on) guilds = on; Refresh(np.UpdateGuild) end)
        elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = guildKey, title = "Use RP Guild Names",
            help = "Show the profile's guild on Name Only player plates. In FlareUI, select Under the Name > Guild for the plate type. Without an RP guild, keep the normal guild line." }
        hooksecurefunc(np, "UpdateGuild", PaintGuild)
    end
    local memberKey = "flareui_rp_plate_guild_colours"
    config.registerConfigKey(memberKey, false)
    guildColours = config.getValue(memberKey)
    config.registerHandler(memberKey, function(_, on) guildColours = on; Refresh(np.UpdateName) end)
    elements[#elements + 1] = { inherit = "TRP3_ConfigCheck", configKey = memberKey, title = "Colour RP Guild Members",
        help = "Extend FlareUI's Colour Guild Members to friendly players whose RP guild matches yours. Native TRP3 name colours and party and raid colours keep priority." }
    -- TRP3 updates mapped character IDs itself, but a deletion or late
    -- companion profile can arrive without a character ID. Request fresh
    -- display info through its normal callback so FlareUI repaints as usual.
    local queued
    TRP3_API.RegisterCallback(TRP3_Addon, "REGISTER_DATA_UPDATED", function(_, id)
        if queued or not canaccessvalue(id) or id ~= nil or not np.RP.active then return end
        queued = true
        C_Timer.After(0, function()
            queued = nil
            if not (np.RP.active and (guildColours or guilds or companionTitles or splitFullTitles)) then return end
            local module = np.RP.Module()
            if module then
                Refresh(function(p)
                    if p.nameOnly and canaccessvalue(p.unit) and p.unit and np.byUnit[p.unit] == p then
                        module:UpdateNamePlateForUnit(p.unit)
                    end
                end)
            end
        end)
    end)
    if guildColours then Refresh(np.UpdateName) end
    if splitFullTitles or companionTitles then Refresh(np.UpdateTitle)
    elseif guilds then Refresh(np.UpdateGuild) end
end
