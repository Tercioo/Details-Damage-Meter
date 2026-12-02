-- Run from the repository root with lua5.1 .github/tests/testbars.lua.
-- Use the real session builder, attribute map, preview controller and renderer with fake WoW frames.
local function noop() end
local function falseValue() return false end

local events = {}
local windows = {}
local timer
local inCombat = false
local Details222 = {BParser = {}, Apocalypse = {}}
local locale = setmetatable({}, {__index = function(_, key) return key end})
function LibStub() return {GetLocale = function() return locale end} end

local function fontString()
    return {
        SetText = function(self, text) self.text = text end,
        GetStringWidth = function() return 1 end,
    }
end

function CreateFrame()
    return {SetPoint = noop, SetSize = noop, EnableMouse = noop}
end

UIParent = {CreateFontString = fontString}
C_Spell = {}
bit = {}
WOW_PROJECT_MAINLINE = 1
WOW_PROJECT_CAMELOT = 20
WOW_PROJECT_ID = WOW_PROJECT_CAMELOT
Enum = {
    DamageMeterType = {
        DamageDone = 0, Dps = 1, HealingDone = 2, Hps = 3, Absorbs = 4,
        Interrupts = 5, Dispels = 6, DamageTaken = 7, AvoidableDamageTaken = 8,
        Deaths = 9, EnemyDamageTaken = 10,
    },
    StatusBarInterpolation = {ExponentialEaseOut = 1},
}
DETAILS_MODE_GROUP = 2
DETAILS_MODE_ALL = 3
DETAILS_MODE_RAID = 4
function InCombatLockdown() return inCombat end
function GetInstanceInfo() return "Test", "none" end
IsInRaid = falseValue
IsInGroup = falseValue
AbbreviateNumbers = tostring

local combat = {total = 12345, actors = {TestPlayer = 12345}}
Details = {
    string = {},
    atributo_damage = {},
    atributo_misc = {},
    container_type = {},
    modos = {},
    ToKFunctions = {},
    refresh = {},
    clear = {},
    class_colors = {},
    damage_meter_type = 0,
    GetCombat = function() error("Test bars must not access the current combat") end,
}
_detalhes = Details

DetailsFramework = {
    IsAddonApocalypseWow = function() return true end,
    CatchString = tostring,
    GetSpecInfoFromSpecIcon = noop,
    ParseColors = function() return 1, 1, 1 end,
    IntegerToTimer = function(_, seconds) return string.format("0:%02d", seconds) end,
    table = {
        copy = function(target, source)
            for key, value in pairs(source) do target[key] = value end
            return target
        end,
        reverse = function(source)
            local reversed = {}
            for i = #source, 1, -1 do reversed[#reversed + 1] = source[i] end
            return reversed
        end,
    },
}

function Details:ListInstances() return ipairs(windows) end
function Details:CreateEventListener()
    return {RegisterEvent = function(_, event, handler)
        events[event] = events[event] or {}
        table.insert(events[event], handler)
    end}
end
function Details:ScheduleRepeatingTimer(method, interval)
    assert(not timer and interval > 0)
    timer = function() self[method](self) end
    return timer
end
function Details:CancelTimer(handle)
    assert(handle == timer)
    timer = nil
end
function Details:SimpleFormat(_, _, valueText, value)
    valueText:SetText(value)
end
function Details:HideBarsNotInUse(instance)
    for _, row in ipairs(instance.barras) do row:Hide() end
end

local function loadAddonFile(path)
    assert(loadfile(path))("Details", Details222)
end

loadAddonFile("functions/attributes.lua")
loadAddonFile("functions/testbars.lua")
loadAddonFile("core/parser_nocleu.lua")
loadAddonFile("classes/class_damage.lua")
loadAddonFile("classes/class_instance_detached.lua")

Details.SetClassIcon = noop -- textures depend on the client's class icon atlas

local function makeRow()
    return {
        lineText1 = fontString(), lineText2 = fontString(),
        lineText3 = fontString(), lineText4 = fontString(),
        statusbar = {SetMinMaxValues = noop, SetValue = noop},
        textura = {SetVertexColor = noop},
        icone_classe = {SetTexture = noop, SetTexCoord = noop, SetVertexColor = noop},
        SetAlpha = noop, SetValue = noop,
        Hide = function(self) self.visible = false end,
        Show = function(self) self.visible = true end,
    }
end

local function makeWindow(main, sub, mode, enabled, segmentType)
    local sources = {
        combatSources = {{name = "TestPlayer", classFilename = "MAGE", totalAmount = 12345, amountPerSecond = 1234.5}},
        totalAmount = 12345, maxAmount = 12345, durationSeconds = 10,
    }
    local instance = {
        main = main, sub = sub, modo = mode, enabled = enabled, segmentType = segmentType, segmentId = 42,
        sourceType = 0, savedSegmentCombat = combat, showing = combat, player_top_dps = 99,
        liveSession = sources, baseframe = {reportData = sources}, liveReads = 0,
        barras = {makeRow(), makeRow(), makeRow(), makeRow()}, barraS = {1, 1}, rows_fit_in_window = 4,
        row_info = {show_percent = true, percent_type = 1}, following = {}, total_bar = {},
        bars_sort_direction = 1,
        GetMode = function(self) return self.modo end,
        IsEnabled = function(self) return self.enabled end,
        GetDisplay = function(self) return self.main, self.sub end,
        GetSegmentType = function(self) return self.segmentType end,
        GetNewSegmentId = function(self) return self.segmentId end,
        GetAttributeType = function(self)
            return Details222.BParser.GetAttributeTypeFromDisplay(self:GetDisplay())
        end,
        GetCombat = function(self) return self.showing end,
        GetPinnedSession = function(self) return self.pinnedSession end,
        SetPinnedSession = function(self, session) self.pinnedSession = session end,
        GetSegmentObject = function(self)
            self.liveReads = self.liveReads + 1
            return self.liveSession
        end,
        RefreshData = function(self, force)
            if self.pinnedSession then
                Details:RefreshWindowAddOnApocalypse(self, self.pinnedSession, self.pinnedSession.durationSeconds)
            else
                Details222.BParser.UpdateAppocalypse(self, force)
            end
        end,
        ResetaGump = function(self)
            self.barraS = {}
            for _, row in ipairs(self.barras) do row.minha_tabela = nil end
        end,
        ReajustaGump = noop,
        GetBarBracket = noop,
        GetBarSeparator = noop,
        IsTotalBarForced = falseValue,
        RefreshScrollBar = function(self, count)
            self.barraS = {1, math.min(count, self.rows_fit_in_window)}
        end,
    }
    table.insert(windows, instance)
    return instance
end

local dps = makeWindow(1, 2, DETAILS_MODE_GROUP, true, 1)
local damage = makeWindow(1, 1, DETAILS_MODE_ALL, true, 0)
local healing = makeWindow(2, 1, DETAILS_MODE_GROUP, true, 2)
local hps = makeWindow(2, 2, DETAILS_MODE_ALL, true, 1)
local absorbs = makeWindow(2, 3, DETAILS_MODE_GROUP, true, 1)
local interrupts = makeWindow(4, 3, DETAILS_MODE_GROUP, true, 1)
local deaths = makeWindow(4, 5, DETAILS_MODE_GROUP, true, 1)
local potions = makeWindow(2, 8, DETAILS_MODE_GROUP, true, 1)
local spells = makeWindow(1, 10, DETAILS_MODE_GROUP, true, 1)
local enemyDamage = makeWindow(1, 6, DETAILS_MODE_GROUP, true, 1)
local damageTaken = makeWindow(1, 3, DETAILS_MODE_GROUP, true, 1)
local avoidable = makeWindow(1, 9, DETAILS_MODE_GROUP, true, 1)
local dispels = makeWindow(4, 4, DETAILS_MODE_GROUP, true, 1)
local healSpells = makeWindow(2, 9, DETAILS_MODE_GROUP, true, 1)
local dpsWithTotal = makeWindow(1, 2, DETAILS_MODE_GROUP, true, 1)
dpsWithTotal.total_bar = {enabled = true, color = {1, 1, 1}}
local hpsWithTotal = makeWindow(2, 2, DETAILS_MODE_ALL, true, 1)
hpsWithTotal.total_bar = {enabled = true, color = {1, 1, 1}}
hpsWithTotal.bars_sort_direction = 2
local plugin = makeWindow(1, 1, DETAILS_MODE_RAID, true, 1)
local unsupported = makeWindow(1, 4, DETAILS_MODE_GROUP, true, 1)
local custom = makeWindow(5, 1, DETAILS_MODE_GROUP, true, 1)
local closed = makeWindow(1, 1, DETAILS_MODE_GROUP, false, 1)
local alreadyPinned = makeWindow(1, 1, DETAILS_MODE_GROUP, true, 1)
local existingPin = Details:CreateTestSession()
alreadyPinned:SetPinnedSession(existingPin)

local function shown(window, name, value)
    assert(window.barras[1].visible and window.barras[1].lineText1.text == name, name)
    assert(window.barras[1].lineText4.text == value, tostring(value))
end

Details:CreateTestBars()
local originalTimer = assert(timer)
Details:StartTestBarUpdate()
assert(timer == originalTimer and Details:IsTestBarOngoing())

shown(dps, "Spiro", "10000")
shown(damage, "Spiro", "100000")
shown(healing, "Velen", "52000")
shown(hps, "Velen", "5200")
shown(absorbs, "Velen", "22000")
shown(interrupts, "Huffer", "7")
shown(deaths, "Ragnaros", "0:09")
shown(potions, "Huffer", "14000")
shown(spells, "Fireball", "64000")
shown(enemyDamage, "Illidan Stormrage", "176000")
shown(damageTaken, "Stormwind Guard", "81000")
shown(avoidable, "Ragnaros", "12000")
shown(dispels, "Velen", "6")
shown(healSpells, "Flash Heal", "32000")
shown(dpsWithTotal, "STRING_TOTAL", "47500")
shown(hpsWithTotal, "STRING_TOTAL", "13800")

assert(dps:GetPinnedSession() ~= damage:GetPinnedSession())
assert(healing:GetPinnedSession().combatSources[1] ~= hps:GetPinnedSession().combatSources[1])
assert(dps.baseframe.reportData == nil and damage.baseframe.reportData == nil)
assert(dps.liveReads == 0 and healing.liveReads == 0)
assert(not plugin:GetPinnedSession() and not closed:GetPinnedSession())
assert(not custom:GetPinnedSession() and not unsupported:GetPinnedSession())
assert(alreadyPinned:GetPinnedSession() == existingPin)
Details222.BParser.UpdateAppocalypse(dps, true)
Details222.BParser.UpdateAppocalypse(unsupported, true)
assert(dps.liveReads == 0 and unsupported.liveReads == 1)
damage:RefreshData(true)
shown(damage, "Spiro", "100000")

closed.enabled = true
timer()
assert(Details:IsShowingTestBars(closed))
closed.enabled = false
for _, handler in ipairs(events.DETAILS_INSTANCE_CLOSE) do handler("DETAILS_INSTANCE_CLOSE", closed) end
assert(not closed:GetPinnedSession() and not closed.barras[1].visible and closed.liveReads == 0)
assert(Details:IsShowingTestBars(dps) and timer == originalTimer)
closed.enabled = true
timer()
assert(Details:IsShowingTestBars(closed))

damage.main, damage.sub = 1, 4
timer()
assert(not damage:GetPinnedSession() and Details:IsShowingTestBars(healing))
damage.main, damage.sub = 2, 1
timer()
shown(damage, "Velen", "52000")

interrupts.liveSession = nil -- an unavailable live segment still releases its preview
Details:StopTestBarUpdate()
assert(not timer and not Details:IsTestBarOngoing())
assert(not interrupts:GetPinnedSession() and not interrupts.barras[1].visible)
assert(interrupts.barras[1].sourceData == nil and interrupts.baseframe.reportData == nil)
assert(alreadyPinned:GetPinnedSession() == existingPin)
shown(dps, "TestPlayer", "1234.5")
shown(damage, "TestPlayer", "12345")
assert(dps.baseframe.reportData == dps.liveSession)
assert(damage.segmentType == 0 and healing.segmentType == 2 and healing.segmentId == 42)
assert(healing.sourceType == 0 and healing.savedSegmentCombat == combat and healing.showing == combat)
assert(damage.main == 2 and damage.sub == 1 and damage.modo == DETAILS_MODE_ALL)
assert(healing.player_top_dps == 99 and combat.total == 12345 and combat.actors.TestPlayer == 12345)

Details:StartTestBarUpdate()
inCombat = true
timer()
assert(not Details:IsTestBarOngoing() and not dps:GetPinnedSession() and not closed:GetPinnedSession())
Details:CreateTestBars()
assert(not timer)
Details:StopTestBarUpdate() -- redundant calls are safe
print("PASS: Forever test bars, rendering, window lifecycle, and combat cleanup")
