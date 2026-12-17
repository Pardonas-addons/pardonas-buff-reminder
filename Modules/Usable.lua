-- Pardona's Buff Reminder – Zeilen, deren Zauber gerade nicht wirkbar ist (Schalter expUsable, beta):
-- fehlendes Reagenz, zu wenig Mana/Wut/Energie, Abklingzeit oder sonst nicht wirkbar. Nur Optik
-- (Icon-Färbung/-Entsättigung, Hinweiszeile bzw. Tooltip-Zeile) – auch im Kampf; nie Attribute.
-- Abhängigkeiten (beim Laden): Core.lua, Data.lua, Items.lua, Supply.lua (Supply.ReagentFree); zur Laufzeit:
-- ns.rows (Display.lua), Keybind.Update (Keybind.lua), Style.CurrentStyle (Style.lua), Custom.ApplyLook (Custom.lua)

local ADDON_NAME, ns = ...

local L = ns.L
-- aus Core.lua
local Usable = ns.Usable
local Style = ns.Style
local Keybind = ns.Keybind
local Supply = ns.Supply
local IsSecret = ns.IsSecret
local ExpOn = ns.ExpOn
-- aus Data.lua
local RANK_INFO = ns.RANK_INFO
-- aus Items.lua
local ItemName = ns.ItemName

---------------------------------------------------------------------------
-- Zustand je Zeile (für den Zauber, den der Linksklick wirken würde); Reihenfolge, erster Treffer:
--   "reagent"  : Reagenz laut RANK_INFO, Anzahl in den Taschen 0 → Icon grau, "Kein <Item>"
--   "power"    : C_Spell.IsSpellUsable → insufficientPower → Icon in der Farbe der Ressource
--   "cooldown" : echte Abklingzeit (nicht die globale) → Icon normal, "Bereit in m:ss"
--   "blocked"  : sonst nicht wirkbar → Icon grau, "Gerade nicht wirkbar"
-- Secret-Werte und fehlgeschlagene pcalls zählen als "wirkbar" (keine Anzeige).
-- Betroffen sind nur Zeilen mit Zauber-Aktion: keine Item-/Makro-/Verfolgungs-Zeilen, keine
-- Vorräte, Rang- und Ablauf-Zeilen, kein Tier füttern (Zauber auf ein Taschen-Item).
-- Aktualisiert per Usable.Refresh: aus ShowRows, über den 1-s-Ticker (Abklingzeit zählt weiter)
-- und gedrosselt nach SPELL_UPDATE_USABLE/SPELL_UPDATE_COOLDOWN/UNIT_POWER_UPDATE/BAG_UPDATE_DELAYED.
---------------------------------------------------------------------------
Usable.GCD_SPELL = 61304          -- Spell der globalen Abklingzeit
Usable.THROTTLE = 0.2             -- Sek. Drosselung der Event-Aktualisierung
Usable.GREY = { 0.5, 0.5, 0.5 }   -- Hinweistext (wie GameFontDisableSmall), grauer Icon-Rückfall
Usable.testUntil = 0              -- /br test: bis GetTime() Beispiel-Zustände zeigen (Evaluate.lua)
Usable.pending = false
Usable.lastRefresh = 0

-- Ressourcen: Token, Text, Rückfall-Farbe (Mana heller als PowerBarColor: 0,0,1 ist auf dem Icon zu dunkel)
Usable.POWER = {
    { token = "MANA",   enum = "Mana",   fallback = 0, text = "USABLE_NO_MANA",   color = { 0.25, 0.5, 1 } },
    { token = "RAGE",   enum = "Rage",   fallback = 1, text = "USABLE_NO_RAGE",   color = { 1, 0.2, 0.2 } },
    { token = "ENERGY", enum = "Energy", fallback = 3, text = "USABLE_NO_ENERGY", color = { 1, 0.9, 0.2 } },
}

-- Eintrag aus Usable.POWER zu einem Enum.PowerType-Wert; nil = andere Ressource
function Usable.PowerDef(ptype)
    for _, def in ipairs(Usable.POWER) do
        local v = type(Enum) == "table" and type(Enum.PowerType) == "table" and Enum.PowerType[def.enum] or nil
        if type(v) ~= "number" then v = def.fallback end
        if ptype == v then return def end
    end
    return nil
end

-- Icon-Farbe einer Ressource: PowerBarColor, Mana aufgehellt; sonst Rückfall-Konstante
function Usable.PowerColor(def)
    local c = def and type(PowerBarColor) == "table" and PowerBarColor[def.token] or nil
    if type(c) == "table" and type(c.r) == "number" and type(c.g) == "number" and type(c.b) == "number"
        and not IsSecret(c.r) and not IsSecret(c.g) and not IsSecret(c.b) then
        local r, g, b = c.r, c.g, c.b
        if def.token == "MANA" then r, g, b = math.max(r, 0.25), math.max(g, 0.5), math.max(b, 1) end
        return { r, g, b }
    end
    return def and def.color or { 1, 1, 1 }
end

-- Spell-ID (Zahl) zum Zauber der Aktion; Namen über C_Spell.GetSpellInfo; nil = unbekannt
function Usable.SpellId(spell)
    if type(spell) == "number" then return spell end
    if type(spell) ~= "string" or not (C_Spell and C_Spell.GetSpellInfo) then return nil end
    local ok, info = pcall(C_Spell.GetSpellInfo, spell)
    if not ok or type(info) ~= "table" or IsSecret(info) then return nil end
    local id = info.spellID
    if type(id) == "number" and not IsSecret(id) then return id end
    return nil
end

-- Anzahl eines Items in den Taschen; nil = nicht lesbar
function Usable.ItemCount(item)
    local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
    if type(fn) ~= "function" then return nil end
    local ok, n = pcall(fn, item)
    if not ok or type(n) ~= "number" or IsSecret(n) then return nil end
    return n
end

-- Dauer der globalen Abklingzeit (0 = keine/nicht lesbar)
function Usable.GcdDuration()
    local ok, cd = pcall(C_Spell.GetSpellCooldown, Usable.GCD_SPELL)
    if not ok or type(cd) ~= "table" or IsSecret(cd) then return 0 end
    local d = cd.duration
    if type(d) ~= "number" or IsSecret(d) then return 0 end
    return d
end

-- Restzeit einer echten Abklingzeit in Sek.; nil = keine (oder nur GCD / nicht lesbar)
function Usable.CooldownLeft(id, now)
    if not (C_Spell and C_Spell.GetSpellCooldown) then return nil end
    local ok, cd = pcall(C_Spell.GetSpellCooldown, id)
    if not ok or type(cd) ~= "table" or IsSecret(cd) then return nil end
    local start, dur, enabled, rate = cd.startTime, cd.duration, cd.isEnabled, cd.modRate
    if IsSecret(start) or IsSecret(dur) or IsSecret(enabled) or IsSecret(rate) then return nil end
    if type(start) ~= "number" or type(dur) ~= "number" or start <= 0 or dur <= 1.5 then return nil end
    if enabled == false then return nil end   -- läuft noch nicht (z. B. Effekt aktiv)
    if dur == Usable.GcdDuration() then return nil end
    if type(rate) ~= "number" or rate <= 0 then rate = 1 end
    local left = (dur - (now - start) * rate) / rate
    if left <= 0 then return nil end
    return left
end

-- Restzeit als m:ss (aufgerundet)
function Usable.FormatTime(sec)
    local s = math.ceil(sec)
    return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end

-- Zauber der Zeile, falls sie betroffen ist; nil = keine Zauber-Zeile im Sinne dieses Schalters
function Usable.RowSpell(r)
    local e, a = r.entry, r.action
    if not e or not a or not a.spell or a.item or a.macro or a.trackIndex then return nil end
    if a.targetBag ~= nil or a.feedItem then return nil end   -- Tier füttern (Item als Ziel)
    if r.expiryRow or e.demo or e.eatStart then return nil end
    if e.kind == "rank" or e.kind == "supply" or e.kind == "reagent" or e.supplyType then return nil end
    if e.kind == "custom" then return nil end   -- eigene Buffs: eigene Anzeige (Custom.ApplyLook)
    return a.spell
end

-- Zustand eines Zaubers: state, info (Reagenz-Item / Ressourcen-Eintrag+Typ / Restzeit), Spell-ID
function Usable.StateOf(spell, now)
    local id = Usable.SpellId(spell)
    if not id then return nil end
    -- 1. fehlendes Reagenz
    local rank = RANK_INFO[id]
    -- Talent Reagenzwirtschaft: ein fehlendes Händler-Reagenz zählt nicht (Supply.ReagentFree)
    if rank and rank.item and not Supply.ReagentFree(rank.item) and Usable.ItemCount(rank.item) == 0 then
        return "reagent", rank.item, id
    end
    -- 2. zu wenig Ressource / später 4. sonst nicht wirkbar
    local usable, noPower
    if C_Spell and C_Spell.IsSpellUsable then
        local ok, u, p = pcall(C_Spell.IsSpellUsable, id)
        if ok and not IsSecret(u) and not IsSecret(p) then usable, noPower = u, p end
    end
    if usable == false and noPower == true then
        local ptype, pname
        if C_Spell and C_Spell.GetSpellPowerCost then
            local ok, costs = pcall(C_Spell.GetSpellPowerCost, id)
            local c = ok and type(costs) == "table" and not IsSecret(costs) and costs[1] or nil
            if type(c) == "table" then
                if type(c.type) == "number" and not IsSecret(c.type) then ptype = c.type end
                if type(c.name) == "string" and not IsSecret(c.name) then pname = c.name end
            end
        end
        return "power", { def = Usable.PowerDef(ptype), type = ptype, name = pname }, id
    end
    -- 3. Abklingzeit
    local left = Usable.CooldownLeft(id, now)
    if left then return "cooldown", left, id end
    if usable == false then return "blocked", nil, id end
    return nil, nil, id
end

-- Grund als Text zum Zustand
function Usable.Text(state, info)
    if state == "reagent" then
        return L.USABLE_NO_REAGENT:format(ItemName(info))
    elseif state == "power" then
        if info.def then return L[info.def.text] end
        local label = info.name and _G[info.name]
        if type(label) == "string" and not IsSecret(label) and label ~= "" then
            return L.USABLE_NO_POWER:format(label)
        end
        return L.USABLE_NO_POWER_GENERIC
    elseif state == "cooldown" then
        return L.USABLE_COOLDOWN:format(Usable.FormatTime(info))
    elseif state == "blocked" then
        return L.USABLE_BLOCKED
    end
    return nil
end

-- Icon grau (Entsättigung, sonst grauer Farbton) bzw. Farbton setzen; nil = normal
function Usable.SetIconLook(icon, grey, color)
    if icon.SetDesaturated then icon:SetDesaturated(grey and true or false) end
    if grey and not icon.SetDesaturated then
        icon:SetVertexColor(Usable.GREY[1], Usable.GREY[2], Usable.GREY[3], 1)
    elseif color then
        icon:SetVertexColor(color[1], color[2], color[3], 1)
    else
        icon:SetVertexColor(1, 1, 1, 1)
    end
end

-- Optik einer Zeile setzen bzw. zurücksetzen (state nil). Den normalen Hinweis hält
-- Display.SetRowHint in r.hintText; er kommt zurück, sobald der Zustand endet.
function Usable.ApplyLook(r, state, info)
    local grey = state == "reagent" or state == "blocked"
    Usable.SetIconLook(r.icon, grey, state == "power" and Usable.PowerColor(info.def) or nil)
    local text = Usable.Text(state, info)
    r.usableText = text
    if text then
        r.hint:SetText(text)
        r.hint:SetTextColor(Usable.GREY[1], Usable.GREY[2], Usable.GREY[3], 1)
        r.usableHint = true
    elseif r.usableHint then
        r.usableHint = false
        r.hint:SetText(r.hintText or "")
        Style.SetColor(r.hint, "SetTextColor", Style.CurrentStyle().hintColor)
    end
end

-- /br test: erste Zauber-Zeile "zu wenig Mana", zweite Abklingzeit (zählt herunter)
function Usable.TestState(n, now)
    if n == 1 then
        return "power", { def = Usable.POWER[1], type = 0, name = "MANA" }
    elseif n == 2 then
        return "cooldown", Usable.testUntil - now + 60
    end
    return nil
end

-- Sichtbare Zeilen neu bewerten (auch im Kampf: nur Optik). Eigene Buffs (Custom.lua) setzen danach
-- ihre eigene Optik (nicht in den Taschen), auch wenn der Schalter expUsable aus ist.
-- Hat sich "nicht wirkbar" einer Zeile geändert, außerhalb des Kampfes die Taste neu belegen (außer
-- noKeybind: ShowRows belegt selbst).
function Usable.Refresh(noKeybind)
    local rows = ns.rows
    if not rows then return end
    local on = ExpOn("expUsable")
    local now = GetTime()
    local test = on and now < Usable.testUntil
    local changed, n = false, 0
    Usable.lastRefresh = now
    for _, r in ipairs(rows) do
        local state, info, id
        local spell = on and r:IsShown() and Usable.RowSpell(r)
        if spell then
            n = n + 1
            if test then
                state, info = Usable.TestState(n, now)
                id = Usable.SpellId(spell)
            else
                state, info, id = Usable.StateOf(spell, now)
            end
        end
        r.usableState, r.usableInfo, r.usableId = state, info, spell and (id or spell) or nil
        Usable.ApplyLook(r, state, info)
        local blocked = state ~= nil
        if r:IsShown() and r.entry and r.entry.kind == "custom" then blocked = ns.Custom.ApplyLook(r) end
        if (r.usableBlocked or false) ~= blocked then changed = true end
        r.usableBlocked = blocked
    end
    if changed and not noKeybind and not InCombatLockdown() then Keybind.Update() end
end

-- 1-s-Ticker: Abklingzeit zählt weiter (überspringt, wenn ShowRows eben aktualisiert hat)
function Usable.Tick()
    if GetTime() - Usable.lastRefresh < 0.5 then return end
    Usable.Refresh()
end

-- Gedrosselt aktualisieren (Events)
function Usable.Schedule()
    if Usable.pending or not ExpOn("expUsable") then return end
    Usable.pending = true
    C_Timer.After(Usable.THROTTLE, function()
        Usable.pending = false
        Usable.Refresh()
    end)
end

-- Events auf eigenem Frame (UNIT_POWER_UPDATE ist dort nur für "player"; der Haupt-Frame nutzt
-- es für das Tier). reg = SafeRegisterEvent (IsEventValid + pcall)
function Usable.RegisterEvents(reg)
    local f = CreateFrame("Frame")
    reg(f, "SPELL_UPDATE_USABLE")
    reg(f, "SPELL_UPDATE_COOLDOWN")
    reg(f, "UNIT_POWER_UPDATE", "player")
    reg(f, "BAG_UPDATE_DELAYED")
    f:SetScript("OnEvent", Usable.Schedule)
    Usable.frame = f
end

-- Zeile für /br debug
function Usable.DebugLine()
    local parts = { ("usable: expUsable=%s"):format(tostring(ExpOn("expUsable"))) }
    local n = 0
    for _, r in ipairs(ns.rows or {}) do
        if n >= 3 then break end
        if r:IsShown() and r.usableId then
            n = n + 1
            local st, info, s = r.usableState, r.usableInfo, "ok"
            if st == "power" then
                s = "power:" .. ((info.def and info.def.token:lower()) or tostring(info.name or info.type))
            elseif st == "cooldown" then
                s = ("cooldown:%d"):format(math.ceil(info))
            elseif st then
                s = st
            end
            parts[#parts + 1] = ("%s=%s"):format(tostring(r.usableId), s)
        end
    end
    return table.concat(parts, " ")
end
