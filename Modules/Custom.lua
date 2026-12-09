-- Pardona's Buff Reminder – Eigene Buffs (Schalter expCustomBuffs, beta): Buffs, die der Spieler selbst
-- hinzufügt – per Item (Benutzen-Effekt) oder per Zauber-ID bzw. Buff-Name. Daten pro Charakter,
-- Erkennung über den gemeinsamen Aura-Scan, Warnzeile (Item benutzen / Zauber wirken, nicht in den
-- Taschen; keine Zeile während der Abklingzeit), Optionen je Eintrag (Fehlt-/Ablauf-Warnung),
-- Abschnitt "Eigene Buffs" im Tab "Weitere Buffs", /br buff (add/list/remove), /br test und /br debug.
-- Abhängigkeiten (beim Laden): Core.lua, Data.lua, Items.lua, Detect.lua, Supply.lua; zur Laufzeit:
-- ns.Evaluate (Evaluate.lua), ns.RefreshConfig und Cfg.* (Config.lua), Display.* (Display.lua),
-- Usable.* (Usable.lua)

local ADDON_NAME, ns = ...

local L = ns.L
-- aus Core.lua
local Display = ns.Display
local Expiry = ns.Expiry
local Cfg = ns.Cfg
local Demo = ns.Demo
local Supply = ns.Supply
local Usable = ns.Usable
local Custom = ns.Custom
local Items = ns.Items
local entries = ns.entries
local knownCache = ns.knownCache
local missing = ns.missing
local missingSince = ns.missingSince
local shownKeys = ns.shownKeys
local muted = ns.muted
local NoteDeferred = ns.NoteDeferred
local Print = ns.Print
local NormName = ns.NormName
local IsSecret = ns.IsSecret
local ExpOn = ns.ExpOn
local SpellName = ns.SpellName
local SpellIcon = ns.SpellIcon
-- aus Data.lua
local FALLBACK_ICON = ns.FALLBACK_ICON
-- aus Items.lua
local ItemName = ns.ItemName
local ItemIcon = ns.ItemIcon
local ItemCount = ns.ItemCount
-- aus Detect.lua
local EntryLabel = ns.EntryLabel
local SpellKnown = ns.SpellKnown
local KnownByName = ns.KnownByName
local MuteRemaining = ns.MuteRemaining
-- SavedVariables, aktuell gehalten über ns.OnDB (Core.lua)
local db, cdb
ns.OnDB(function(newDb, newCdb) db, cdb = newDb, newCdb end)

---------------------------------------------------------------------------
-- Daten: cdb.customBuffs = { rec, ... } in Reihenfolge des Hinzufügens, höchstens Custom.MAX.
--   rec = { item = Item-ID | nil, spell = Spell-ID | nil, name = Buff-Name, off = true | nil,
--           noMissing = true | nil (keine Fehlt-Zeile), noExpiry = true | nil (keine Ablauf-Zeile) }
--   Item       : item + spell/name des Benutzen-Effekts (C_Item.GetItemSpell); Linksklick benutzt
--                das Item (type=item wie Essen/Fläschchen)
--   Zauber-ID  : spell + name (C_Spell.GetSpellInfo); kennt der Spieler den Zauber, wirkt der
--                Linksklick den höchsten Rang (per Name, wie die Klassenbuffs)
--   Name       : nur name (Client-Sprache); bekannter Zauber gleichen Namens -> wie Zauber-ID
-- Ohne Item/bekannten Zauber erinnert die Zeile nur ("Kein Item oder Zauber zum Benutzen").
-- Erkennung: Aura mit der Spell-ID oder – weil Item-Zauber und Aura-ID abweichen können – mit
-- gleichem Namen (exakt oder normalisiert); läuft über CheckMissing/Expiry.Left (idSet, names,
-- normNames). Secret-Werte im Kampf: Zustand bleibt (CheckMissing liefert nil).
-- Abklingzeit: fehlt der Buff und klingt sein Item/Zauber ab (echte Abklingzeit, nicht die GCD),
-- gibt es keine Zeile (keine Chatzeile, kein Ton, die Taste übergeht ihn; Custom.HidesMissing aus
-- Evaluate). Danach erscheint die Fehlt-Zeile als neue Erinnerung – pünktlich per Timer auf das
-- Ende (Custom.EndEval/ScheduleCheck) und gedrosselt nach BAG_UPDATE_COOLDOWN/SPELL_UPDATE_COOLDOWN.
-- Einträge: kind = "custom", key "custom_item_<ID>" | "custom_spell_<ID>" | "custom_name_<Name>".
---------------------------------------------------------------------------
Custom.MAX = 20
Custom.list = {}          -- Einträge in Reihenfolge von cdb.customBuffs
Custom.pending = {}       -- Item-ID -> true: wartet auf Item-Daten (GET_ITEM_INFO_RECEIVED)
Custom.DEMO_ITEM = 12451  -- Juju-Macht: Beispiel für /br test und das Demo-Bild (Benutzen-Buff)
Custom.THROTTLE = 0.2     -- Sek. Drosselung der Abklingzeit-Events
Custom.timerGen = 0       -- Generationszähler des Timers auf das Abklingzeit-Ende (nur der letzte zählt)

-- Schlüssel eines Datensatzes
function Custom.Key(rec)
    if rec.item then return "custom_item_" .. rec.item end
    if rec.spell then return "custom_spell_" .. rec.spell end
    return "custom_name_" .. NormName(rec.name or "?")
end

-- Gültiger Datensatz? (gespeicherte Daten vor der Nutzung prüfen)
function Custom.ValidRec(rec)
    if type(rec) ~= "table" then return false end
    if rec.item ~= nil and type(rec.item) ~= "number" then return false end
    if rec.spell ~= nil and type(rec.spell) ~= "number" then return false end
    if rec.name ~= nil and type(rec.name) ~= "string" then return false end
    return rec.item ~= nil or rec.spell ~= nil or (rec.name ~= nil and rec.name ~= "")
end

-- ADDON_LOADED: Liste anlegen, ungültige Datensätze und Überzählige verwerfen
function Custom.OnLoad()
    if type(cdb.customBuffs) ~= "table" then cdb.customBuffs = {} end
    local t = cdb.customBuffs
    for i = #t, 1, -1 do
        if not Custom.ValidRec(t[i]) or i > Custom.MAX then table.remove(t, i) end
    end
end

-- Spell-Info eines Namens bzw. einer ID (C_Spell.GetSpellInfo; bei Namen nur bekannte Zauber):
-- name, spellID, icon; nil = unbekannt
function Custom.SpellInfo(v)
    if not (C_Spell and C_Spell.GetSpellInfo) then return nil end
    local ok, info = pcall(C_Spell.GetSpellInfo, v)
    if not ok or type(info) ~= "table" or IsSecret(info) then return nil end
    local name, id, icon = info.name, info.spellID, info.iconID
    if IsSecret(name) or type(name) ~= "string" then return nil end
    if IsSecret(id) or type(id) ~= "number" then id = nil end
    if IsSecret(icon) then icon = nil end
    return name, id, icon
end

-- Benutzen-Effekt eines Items: Name, Spell-ID; nil = keiner bzw. Item-Daten noch nicht geladen
function Custom.ItemSpell(id)
    if not (C_Item and type(C_Item.GetItemSpell) == "function") then return nil end
    local ok, name, sid = pcall(C_Item.GetItemSpell, id)
    if not ok or IsSecret(name) or IsSecret(sid) or type(name) ~= "string" or name == "" then return nil end
    if type(sid) ~= "number" then sid = nil end
    return name, sid
end

-- Item-Daten im Cache? (Name lesbar)
function Custom.ItemLoaded(id)
    if not (C_Item and C_Item.GetItemNameByID) then return true end
    local ok, n = pcall(C_Item.GetItemNameByID, id)
    return ok and type(n) == "string" and not IsSecret(n)
end

-- Lookup-Tabellen eines Eintrags (wie PrepareEntry): Spell-ID(s) und Namen für die Aura-Erkennung
function Custom.Prepare(e)
    local rec = e.custom
    e.idSet, e.names, e.normNames = {}, {}, {}
    local function addName(n)
        if type(n) ~= "string" or n == "" then return end
        for _, have in ipairs(e.names) do
            if have == n then return end
        end
        e.names[#e.names + 1] = n
        e.normNames[NormName(n)] = true
    end
    if rec.spell then
        e.idSet[rec.spell] = true
        addName(SpellName(rec.spell))
    end
    addName(rec.name)
    -- Name eines bekannten Zaubers: dessen ID zusätzlich (z. B. höchster Rang)
    if not rec.item and rec.name then
        local _, sid = Custom.SpellInfo(rec.name)
        if sid then e.idSet[sid] = true end
    end
    if rec.item then ItemName(rec.item) end   -- Item-Daten vorladen
end

-- Einträge aus cdb.customBuffs neu aufbauen (Login, Hinzufügen, Entfernen, Demo). Zustände
-- (fehlt seit, stumm) bleiben für Schlüssel erhalten, die es weiter gibt.
function Custom.Rebuild()
    if not Custom.ready then return end
    local keep = {}
    for _, rec in ipairs(cdb.customBuffs) do keep[Custom.Key(rec)] = true end
    for i = #entries, 1, -1 do
        local e = entries[i]
        if e.kind == "custom" then
            table.remove(entries, i)
            if not keep[e.key] then
                missing[e.key], missingSince[e.key], muted[e.key], knownCache[e.key] = nil, nil, nil, nil
                shownKeys[e.key], Expiry.shownEnd[e.key] = nil, nil
            end
        end
    end
    wipe(Custom.list)
    for _, rec in ipairs(cdb.customBuffs) do
        local e = { key = Custom.Key(rec), kind = "custom", custom = rec }
        Custom.Prepare(e)
        Custom.list[#Custom.list + 1] = e
        entries[#entries + 1] = e
        knownCache[e.key] = true
    end
    Custom.dirty = true   -- Einstellungen: Liste neu aufbauen
end

-- PLAYER_LOGIN: Einträge anlegen
function Custom.Setup()
    Custom.ready = true
    Custom.Rebuild()
end

-- Aktiv? (Schalter und Häkchen in der Liste)
function Custom.Enabled(e)
    if e.test then return true end
    return ExpOn("expCustomBuffs") and e.custom.off ~= true
end

-- Anzeigename: Buff-Name (Client-Sprache), sonst gespeicherter Name, sonst Item-Name
function Custom.Label(e)
    local rec = e.custom
    return (rec.spell and SpellName(rec.spell)) or rec.name or (rec.item and ItemName(rec.item)) or "?"
end

-- Icon: Item, sonst Zauber, sonst Icon des bekannten Zaubers gleichen Namens
function Custom.Icon(e)
    local rec = e.custom
    if rec.item then return ItemIcon(rec.item) or FALLBACK_ICON end
    if rec.spell then return SpellIcon(rec.spell) or FALLBACK_ICON end
    local _, _, icon = Custom.SpellInfo(rec.name)
    return icon or FALLBACK_ICON
end

-- Zauber, den der Spieler kennt (höchster Rang per Name, sonst genau die ID); nil = keiner
function Custom.KnownSpell(e)
    local rec = e.custom
    if rec.item then return nil end
    local name = Custom.Label(e)
    if KnownByName(name) then return name end
    if rec.spell and SpellKnown(rec.spell) then return rec.spell end
    return nil
end

-- Herkunft für die Liste: "Item: <Name>" / "Zauber" / "Nur Buff"
function Custom.SourceText(e)
    local rec = e.custom
    if rec.item then return L.CUSTOM_SRC_ITEM:format(ItemName(rec.item)) end
    if Custom.KnownSpell(e) then return L.CUSTOM_SRC_SPELL end
    return L.CUSTOM_SRC_BUFF
end

-- Item in den Taschen oder angelegt? true/false; nil = nicht lesbar
function Custom.HasItem(id)
    if C_Item and type(C_Item.IsEquippedItem) == "function" then
        local ok, eq = pcall(C_Item.IsEquippedItem, id)
        if ok and eq == true and not IsSecret(eq) then return true end
    end
    local n = ItemCount(id)
    if n == nil then return nil end
    return n > 0
end

-- Restzeit der Item-Abklingzeit in Sek.; nil = keine bzw. nicht lesbar (C_Item, sonst C_Container)
function Custom.ItemCooldown(id, now)
    for _, fn in ipairs({ C_Item and C_Item.GetItemCooldown or false, C_Container and C_Container.GetItemCooldown or false }) do
        if type(fn) == "function" then
            local ok, start, dur, enable = pcall(fn, id)
            if ok and type(start) == "table" and not IsSecret(start) then
                start, dur, enable = start.startTime, start.duration, start.isEnabled
            end
            if ok and not IsSecret(start) and not IsSecret(dur) and not IsSecret(enable)
                and type(start) == "number" and type(dur) == "number" then
                -- enable 0/false: Abklingzeit beginnt erst später (Effekt aktiv); <= 1,5 Sek. = GCD
                if start <= 0 or dur <= 1.5 or enable == false or enable == 0 then return nil end
                local left = start + dur - now
                if left <= 0 then return nil end
                return left
            end
        end
    end
    return nil
end

-- Zustand der Zeile: "nobag" (Item nicht da), sonst nil
function Custom.State(e)
    if e.test then return nil end
    local rec = e.custom
    if rec.item and Custom.HasItem(rec.item) == false then return "nobag" end
    return nil
end

-- Restzeit der Abklingzeit des Items bzw. bekannten Zaubers in Sek.; nil = keine / nicht lesbar
-- (Item nicht in den Taschen: keine – dann zeigt die Zeile "Nicht in den Taschen")
function Custom.CooldownLeft(e, now)
    if e.test then return nil end
    local rec = e.custom
    if rec.item then
        if Custom.HasItem(rec.item) == false then return nil end
        return Custom.ItemCooldown(rec.item, now)
    end
    local spell = Custom.KnownSpell(e)
    local id = spell and Usable.SpellId(spell)
    if not id then return nil end
    return Usable.CooldownLeft(id, now)
end

-- Evaluate: Beginn eines Durchlaufs (frühestes Abklingzeit-Ende sammeln)
function Custom.BeginEval()
    Custom.nextLeft = nil
end

-- Evaluate: Fehlt-Zeile dieses Eintrags unterdrücken? (Option "Erinnern, wenn er fehlt" aus oder
-- Item/Zauber klingt ab). isMissing = Buff fehlt. Setzt e.cdHidden (Restzeit, für /br debug).
function Custom.HidesMissing(e, now, isMissing)
    e.cdHidden = nil
    if e.kind ~= "custom" or e.test or not isMissing then return false end
    if e.custom.noMissing then return true end
    local left = Custom.CooldownLeft(e, now)
    if not left then return false end
    e.cdHidden = left
    if not Custom.nextLeft or left < Custom.nextLeft then Custom.nextLeft = left end
    return true
end

-- Evaluate: Ende eines Durchlaufs – Timer auf das früheste Abklingzeit-Ende stellen (neu nur, wenn
-- sich das Ende verschoben hat: der 1-s-Ticker ruft Evaluate ständig)
function Custom.EndEval(now)
    local left = Custom.nextLeft
    if not left then
        if Custom.timerAt then
            Custom.timerAt = nil
            Custom.timerGen = Custom.timerGen + 1
        end
        return
    end
    local at = now + left
    if Custom.timerAt and math.abs(Custom.timerAt - at) < 0.25 then return end
    Custom.ScheduleCheck(left, at)
end

-- Timer auf das Abklingzeit-Ende (Generationszähler: nur der zuletzt gestellte zählt)
function Custom.ScheduleCheck(left, at)
    Custom.timerGen = Custom.timerGen + 1
    Custom.timerAt = at
    if not (C_Timer and C_Timer.After) then return end
    local gen = Custom.timerGen
    C_Timer.After(left + 0.1, function()
        if gen ~= Custom.timerGen then return end
        Custom.timerAt = nil
        ns.Evaluate()
    end)
end

-- BAG_UPDATE_COOLDOWN / SPELL_UPDATE_COOLDOWN: gedrosselt neu auswerten (nur mit eigenen Buffs)
function Custom.OnCooldownEvent()
    if Custom.evPending or #Custom.list == 0 or not ExpOn("expCustomBuffs") then return end
    Custom.evPending = true
    C_Timer.After(Custom.THROTTLE, function()
        Custom.evPending = false
        ns.Evaluate()
    end)
end

-- Events auf eigenem Frame; reg = SafeRegisterEvent (IsEventValid + pcall)
function Custom.RegisterEvents(reg)
    local f = CreateFrame("Frame")
    reg(f, "BAG_UPDATE_COOLDOWN")
    reg(f, "SPELL_UPDATE_COOLDOWN")
    f:SetScript("OnEvent", Custom.OnCooldownEvent)
    Custom.frame = f
end

---------------------------------------------------------------------------
-- Warnzeile
---------------------------------------------------------------------------
-- Zeile füllen (aus Display.ShowRows; nur außerhalb des Kampfes). Item: secure type=item wie
-- Essen/Fläschchen, nur wenn es in den Taschen liegt; Zauber: type=spell. Mit "Linksklick zaubert
-- Buff" aus keine Aktion. Optik für "nicht in den Taschen": Custom.ApplyLook.
function Custom.FillRow(r, e, st, isExp)
    Display.SetRowLines(r, false)
    local rec, action, hint = e.custom, nil, L.HINT_MUTE
    if e.test then
        hint = L.HINT_USE   -- Beispielzeile: keine Aktion
    elseif rec.item then
        local has = Custom.HasItem(rec.item)
        if has == false then
            hint = L.CUSTOM_NOT_IN_BAGS
        elseif db.clickCast then
            action, hint = { item = rec.item }, L.HINT_USE
        end
    else
        local spell = Custom.KnownSpell(e)
        if spell and db.clickCast then
            action, hint = { spell = spell }, L.HINT_CAST
        elseif not spell then
            hint = L.CUSTOM_NO_ACTION
        end
    end
    Display.SetRowAction(r, action)
    if isExp then
        Display.SetRowStatus(r, "expiring")
        r.text:SetText(Expiry.Text(e))
    else
        Display.SetRowStatus(r, "missing")
        if st.rightText then
            r.text:SetText(EntryLabel(e))
            r.right:SetText(L.SHORT_MISSING)
        else
            r.text:SetText(L.MISSING:format(EntryLabel(e)))
        end
    end
    Display.SetRowHint(r, hint)
end

-- Optik "nicht in den Taschen" (Icon grau; aus Usable.Refresh nach dessen Zurücksetzen; auch im
-- Kampf: nur Icon und FontStrings). Rückgabe: true = Taste überspringt die Zeile
function Custom.ApplyLook(r)
    local state = Custom.State(r.entry)
    local text
    if state == "nobag" then
        Usable.SetIconLook(r.icon, true)
        text = L.CUSTOM_NOT_IN_BAGS
    end
    r.customState = state
    if text then
        r.hint:SetText(text)
        r.hint:SetTextColor(Usable.GREY[1], Usable.GREY[2], Usable.GREY[3], 1)
        r.usableHint, r.usableText = true, text
    end
    return state ~= nil
end

-- /br test: normale Fehlt-Zeile eines eigenen Buffs (erster eigener Buff, sonst Custom.DEMO_ITEM)
function Custom.TestEntry()
    local rec = (cdb and cdb.customBuffs[1]) or { item = Custom.DEMO_ITEM }
    local e = Custom.testEntry
    if not e then
        e = { key = "custom_test", kind = "custom", test = true }
        Custom.testEntry = e
    end
    e.custom = rec
    return e
end

---------------------------------------------------------------------------
-- Hinzufügen und Entfernen
---------------------------------------------------------------------------
-- Ausgabe: Custom.out = "chat" während /br buff (Meldungen in den Chat, immer – auch mit "Warnungen im
-- Chat" aus), sonst nil (Fehlerzeile in den Einstellungen). Custom.WithOut setzt sie für einen Aufruf.
function Custom.WithOut(mode, fn, ...)
    local old = Custom.out
    Custom.out = mode == "chat" and "chat" or nil
    local ok, r = pcall(fn, ...)
    Custom.out = old
    if not ok then error(r, 0) end
    return r
end

-- Fehlerzeile unter den Eingabefeldern (nil = leeren); bei /br buff stattdessen Chatzeile
function Custom.SetError(text)
    if Custom.out == "chat" then
        if text then Print(text) end
        return
    end
    Custom.errorText = text
    local ui = Custom.ui
    if ui then ui.error:SetText(text or "") end
end

-- Doppelt? (gleiches Item, gleiche Spell-ID oder gleicher normalisierter Name)
function Custom.Exists(rec)
    local norm = rec.name and NormName(rec.name)
    for _, have in ipairs(cdb.customBuffs) do
        if rec.item and have.item == rec.item then return true end
        if not rec.item and rec.spell and have.spell == rec.spell then return true end
        if norm and have.name and NormName(have.name) == norm then return true end
    end
    return false
end

-- Datensatz übernehmen; Rückgabe: true = hinzugefügt
function Custom.AddRecord(rec)
    if not cdb then return false end
    if #cdb.customBuffs >= Custom.MAX then Custom.SetError(L.CUSTOM_MAX:format(Custom.MAX)); return false end
    if Custom.Exists(rec) then Custom.SetError(L.CUSTOM_EXISTS); return false end
    cdb.customBuffs[#cdb.customBuffs + 1] = rec
    Custom.SetError(nil)
    Custom.AfterChange()
    if Custom.out == "chat" then Print(L.CMD_ADDED:format(Custom.RecName(rec), Custom.RecKind(rec))) end
    return true
end

-- Nach Hinzufügen/Entfernen: Einträge, Prüfung und Einstellungen neu
function Custom.AfterChange()
    Custom.Rebuild()
    NoteDeferred()
    ns.Evaluate()
    ns.RefreshConfig()
end

-- Name eines Datensatzes für Chatzeilen (Item: Item-Name, sonst Buff-Name)
function Custom.RecName(rec)
    return (rec.item and ItemName(rec.item)) or (rec.spell and SpellName(rec.spell)) or rec.name or "?"
end

-- Art eines Datensatzes für Chatzeilen: Item / Zauber (ID oder bekannter Name) / nur Buff
function Custom.RecKind(rec)
    if rec.item then return L.CMD_KIND_ITEM end
    if rec.spell or Custom.SpellInfo(rec.name) then return L.CMD_KIND_SPELL end
    return L.CMD_KIND_BUFF
end

-- Item mit Benutzen-Effekt? (Präfix-Suche nach Namen)
function Custom.HasUse(id)
    return Custom.ItemSpell(id) ~= nil
end

-- Item hinzufügen (Feld "Item hinzufügen": Shift-Klick, Ziehen, Item-ID/-Link + Enter; Name, /br buff
-- add). Rückgabe: true = hinzugefügt
function Custom.AddItem(id)
    if type(id) ~= "number" or IsSecret(id) or id <= 0 or not cdb then return false end
    id = math.floor(id)
    -- Shift-Klick kann mehrere Hooks auslösen: dasselbe Item kurz hintereinander nur einmal
    local now = GetTime()
    if Custom.lastAdd and Custom.lastAdd.id == id and now - Custom.lastAdd.t < 0.5 then return false end
    Custom.lastAdd = { id = id, t = now }
    if not Supply.ValidItem(id) then Custom.SetError(L.SUPPLY_INVALID:format(tostring(id))); return false end
    local name, sid = Custom.ItemSpell(id)
    if not name then
        if not Custom.ItemLoaded(id) then
            -- Item-Daten fehlen noch: nach GET_ITEM_INFO_RECEIVED erneut (Custom.OnItemInfo; mit
            -- derselben Ausgabe: Einstellungen oder Chat)
            Custom.pending[id] = Custom.out or "ui"
            ItemName(id)
            Custom.SetError(L.CUSTOM_LOADING)
            return false
        end
        Custom.SetError(L.CUSTOM_NO_USE:format(ItemName(id)))
        return false
    end
    return Custom.AddRecord({ item = id, spell = sid, name = name })
end

-- Feld "Item, Zauber-ID oder Name" und /br buff add:
--   Item-Link          -> Item (wie Ziehen)
--   Zahl               -> Spell-ID (muss der Client kennen)
--   Text               -> erst Item mit Benutzen-Effekt in Taschen/Ausrüstung gleichen Namens
--                         (exakt, sonst eindeutiger Präfix; Items.FindByName), sonst Buff-Name in
--                         der Sprache des Clients (Items ohne Benutzen-Effekt zählen nicht als Treffer)
-- force = noch nicht geladene Item-Namen übergehen (nach Items.WaitNames). Rückgabe: true = hinzugefügt
function Custom.AddText(text, force)
    text = type(text) == "string" and not IsSecret(text) and text:match("^%s*(.-)%s*$") or ""
    if text == "" then return false end
    local link = Items.LinkID(text)
    if link then
        Custom.lastAdd = nil
        return Custom.AddItem(link)
    end
    local n = text:match("^%d+$") and tonumber(text)
    if n then
        local name = Custom.SpellInfo(n)
        if not name then Custom.SetError(L.CUSTOM_UNKNOWN_ID:format(text)); return false end
        return Custom.AddRecord({ spell = n, name = name })
    end
    local res, v = Items.FindByName(text, Custom.HasUse, force)
    if res == "found" then
        Custom.lastAdd = nil
        return Custom.AddItem(v)
    elseif res == "ambiguous" then
        Custom.SetError(L.NAME_AMBIGUOUS:format(table.concat(v, ", ")))
        return false
    elseif res == "loading" then
        -- Namen einiger Items noch nicht geladen: danach erneut (gleiche Ausgabe)
        local mode = Custom.out
        Custom.SetError(L.CUSTOM_LOADING)
        Items.WaitNames(v, function(f)
            local added = Custom.WithOut(mode, Custom.AddText, text, f)
            if added and mode ~= "chat" and Custom.ui then Custom.ui.spellBox:SetText("") end
        end)
        return false
    end
    return Custom.AddRecord({ name = text })
end

-- Eintrag entfernen (Knopf in der Liste)
function Custom.Remove(e)
    for i = #cdb.customBuffs, 1, -1 do
        if cdb.customBuffs[i] == e.custom then table.remove(cdb.customBuffs, i) end
    end
    Custom.AfterChange()
end

-- /br buff add <Item-Link | Spell-ID | Name> | list | remove <Nummer>: bearbeitet nur die Liste
-- (geht auch bei ausgeschaltetem Schalter, dann mit Hinweis). Meldungen immer im Chat (Print).
function Custom.Command(msg)
    local sub, rest = (msg or ""):match("^%s*%S+%s*(%S*)%s*(.-)%s*$")
    sub = (sub or ""):lower()
    if not (Custom.ready and cdb) then return end
    if sub == "add" and rest ~= "" then
        Custom.WithOut("chat", Custom.AddText, rest)
    elseif sub == "list" then
        Print(L.EXP_CUSTOM .. ":")
        if #cdb.customBuffs == 0 then Print("  " .. L.CUSTOM_EMPTY) end
        for i, rec in ipairs(cdb.customBuffs) do
            Print(("  %d. %s (%s)%s"):format(i, Custom.RecName(rec), Custom.RecKind(rec),
                rec.off and (" – " .. L.CMD_OFF) or ""))
        end
    elseif sub == "remove" then
        local i = tonumber(rest)
        local rec = i and cdb.customBuffs[i]
        if not rec then
            Print(L.CMD_BAD_NUMBER:format(rest, "/br buff list"))
        else
            local name = Custom.RecName(rec)
            table.remove(cdb.customBuffs, i)
            Custom.AfterChange()
            Print(L.CMD_REMOVED:format(name))
        end
    else
        Print(L.HELP_BUFF)
    end
    if not ExpOn("expCustomBuffs") then Print(L.CMD_CUSTOM_OFF) end
end

-- Häkchen in der Liste
function Custom.SetEnabled(e, on)
    e.custom.off = (not on) or nil
    NoteDeferred()
    ns.Evaluate()
    ns.RefreshConfig()   -- Optionen der Zeile grau bzw. aktiv
end

-- Optionen je Eintrag: field = "noMissing" | "noExpiry"; on = Warnung an (gespeichert wird nur "aus")
function Custom.SetOption(e, field, on)
    e.custom[field] = (not on) or nil
    NoteDeferred()
    ns.Evaluate()
end

-- GET_ITEM_INFO_RECEIVED: wartendes Item erneut hinzufügen; Name/Icon eigener Items nachgeladen.
-- Rückgabe: true = Item gehört zu den eigenen Buffs
function Custom.OnItemInfo(id)
    local mode = Custom.pending[id]
    if mode then
        Custom.pending[id] = nil
        Custom.lastAdd = nil
        Custom.WithOut(mode, Custom.AddItem, id)
        return true
    end
    for _, e in ipairs(Custom.list) do
        if e.custom.item == id then
            Custom.Prepare(e)
            ns.Evaluate()
            ns.RefreshConfig()
            return true
        end
    end
    return false
end

-- Item-Link aus Shift-Klick (Taschen, Bank, Chat): nur wenn das Item-Feld den Fokus hat
function Custom.OnLink(link)
    local box = Custom.ui and Custom.ui.itemBox
    if not (box and box:IsVisible() and box:HasFocus()) then return end
    if type(link) ~= "string" or IsSecret(link) then return end
    local id = tonumber(link:match("item:(%d+)"))
    if id then
        Custom.AddItem(id)
        box:SetText("")
    end
end

-- Shift-Klick auf Items abfangen (einmal, beim Aufbau der Einstellungen); nur vorhandene Funktionen
function Custom.HookLinks()
    if Custom.hooked or type(hooksecurefunc) ~= "function" then return end
    Custom.hooked = true
    if type(ChatEdit_InsertLink) == "function" then pcall(hooksecurefunc, "ChatEdit_InsertLink", Custom.OnLink) end
    if type(HandleModifiedItemClick) == "function" then
        pcall(hooksecurefunc, "HandleModifiedItemClick", Custom.OnLink)
    end
end

-- Item auf das Feld gezogen: Item vom Mauszeiger übernehmen
function Custom.OnDrop()
    if type(GetCursorInfo) ~= "function" then return end
    local ok, kind, id = pcall(GetCursorInfo)
    if not ok or IsSecret(kind) or kind ~= "item" or IsSecret(id) or type(id) ~= "number" then return end
    Custom.AddItem(id)
    if type(ClearCursor) == "function" then pcall(ClearCursor) end
end

---------------------------------------------------------------------------
-- Einstellungen: Abschnitt "Eigene Buffs (beta)" im Tab "Weitere Buffs" (aufgebaut wie "Eigene
-- Items" im Tab "Vorräte"): Schalter mit Hinweis, Liste (Häkchen, Icon, Name, Herkunft, Entfernen),
-- Feld "Item hinzufügen", Feld "Item, Zauber-ID oder Name" mit Knopf, Hinweis, Tipp, Fehlerzeile.
-- Die Liste ist eingeklappt, solange der Schalter aus ist (Demo-Modus: immer sichtbar).
---------------------------------------------------------------------------
Custom.ROW_H = 32
Custom.BOX_X = 180   -- Eingabefelder (Beschriftung links davon, lang auf Deutsch)
Custom.NAME_W = 200  -- Breite von Name und Herkunft (x 72-272)
Custom.OPT_X = { 278, 340 }   -- Optionen "Fehlt" und "Ablauf" (Häkchen; Kurzbeschriftung rechts davon)

function Custom.SectionShown()
    return ExpOn("expCustomBuffs") or Demo.active == true
end

-- Einzeiliges Eingabefeld (Enter/Esc wie das Feld "Item hinzufügen")
function Custom.MakeBox(parent, onEnter)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(140, 20)
    box:SetAutoFocus(false)
    box:SetMaxLetters(60)
    box:SetScript("OnEnterPressed", onEnter)
    box:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
    return box
end

function Custom.MakeLabel(parent, text, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    fs:SetJustifyH("LEFT")
    if text then fs:SetText(text) end
    return fs
end

-- Aufbau (aus Cfg.BuildOtherTab)
function Custom.BuildSettings()
    local ui = { rows = {} }
    Custom.ui = ui
    local f = Cfg.NewSection("other", 52)
    ui.check = Cfg.MakeBetaCheck(f, L.EXP_CUSTOM, 16, 0, function(self)
        db.expCustomBuffs = self:GetChecked() and true or false
        NoteDeferred()
        ns.Evaluate()
        ns.RefreshConfig()
    end)
    local note = Custom.MakeLabel(f, L.CUSTOM_NOTE, "GameFontDisableSmall")
    note:SetPoint("TOPLEFT", 44, -24)
    note:SetWidth(Cfg.WIDTH - 60)

    f = Cfg.NewSection("other", 80, Custom.SectionShown)
    ui.section = f
    ui.empty = Custom.MakeLabel(f, L.CUSTOM_EMPTY, "GameFontDisableSmall")
    ui.itemLabel = Custom.MakeLabel(f, L.SUPPLY_ADD)
    -- Enter: Item-ID oder Item-Link aus dem Feld übernehmen
    ui.itemBox = Custom.MakeBox(f, function(self)
        local text = self:GetText() or ""
        local id = tonumber(text:match("item:(%d+)") or text:match("^%s*(%d+)%s*$"))
        if id then Custom.AddItem(id) end
        self:SetText("")
        self:ClearFocus()
    end)
    ui.itemBox:SetScript("OnReceiveDrag", Custom.OnDrop)
    ui.itemBox:SetScript("OnMouseUp", Custom.OnDrop)
    ui.spellLabel = Custom.MakeLabel(f, L.CUSTOM_ADD_SPELL)
    local function addSpell()
        if Custom.AddText(ui.spellBox:GetText()) then ui.spellBox:SetText("") end
        ui.spellBox:ClearFocus()
    end
    ui.spellBox = Custom.MakeBox(f, addSpell)
    ui.addBtn = Cfg.MakeButton(f, L.CUSTOM_ADD, 90)
    ui.addBtn:SetScript("OnClick", addSpell)
    ui.hint = Custom.MakeLabel(f, L.CUSTOM_ADD_HINT:format(Custom.MAX), "GameFontDisableSmall")
    ui.hint:SetWidth(Cfg.WIDTH - 60)
    -- Tipp: Optionsfenster schließt die Taschen -> Item-Namen eintippen oder /br buff add
    ui.tip = Custom.MakeLabel(f, L.CUSTOM_TIP, "GameFontDisableSmall")
    ui.tip:SetWidth(Cfg.WIDTH - 60)
    ui.error =Custom.MakeLabel(f, Custom.errorText)
    ui.error:SetWidth(Cfg.WIDTH - 60)
    ui.error:SetTextColor(1, 0.4, 0.3)
    Custom.HookLinks()   -- Shift-Klick auf Items (nur wirksam, solange das Item-Feld den Fokus hat)
    Custom.Layout()
end

-- Tooltip: Titel und optional ein Erklärungstext darunter
function Custom.SetTooltip(frame, title, text)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 1, 1)
        if text then GameTooltip:AddLine(text, nil, nil, nil, true) end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
end

-- Kleines Häkchen mit Kurzbeschriftung für eine Option je Eintrag (field = "noMissing" | "noExpiry")
function Custom.MakeOption(parent, w, field, short, title, tip)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(20, 20)
    cb:SetScript("OnClick", function(self) Custom.SetOption(w.entry, field, self:GetChecked() and true or false) end)
    Custom.SetTooltip(cb, title, tip)
    cb.label = Custom.MakeLabel(parent, short)
    cb.label:SetPoint("LEFT", cb, "RIGHT", 0, 0)
    return cb
end

-- Listenzeile (zweizeilig): Häkchen, Icon, Name mit Herkunft darunter, Optionen "Fehlt"/"Ablauf"
-- (kleine Häkchen mit Kurzbeschriftung, voller Text im Tooltip), Entfernen (x)
function Custom.MakeRow(parent)
    local w = {}
    w.cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    w.cb:SetSize(24, 24)
    w.cb:SetScript("OnClick", function(self) Custom.SetEnabled(w.entry, self:GetChecked() and true or false) end)
    w.icon = parent:CreateTexture(nil, "ARTWORK")
    w.icon:SetSize(20, 20)
    w.icon:SetPoint("LEFT", w.cb, "RIGHT", 4, 0)
    w.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    w.name = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    w.name:SetPoint("BOTTOMLEFT", w.icon, "RIGHT", 8, 1)
    w.name:SetWidth(Custom.NAME_W)
    w.name:SetJustifyH("LEFT")
    w.name:SetWordWrap(false)
    w.status = Custom.MakeLabel(parent)
    w.status:SetPoint("TOPLEFT", w.icon, "RIGHT", 8, -1)
    w.status:SetWidth(Custom.NAME_W)
    w.status:SetWordWrap(false)
    w.optMissing = Custom.MakeOption(parent, w, "noMissing", L.CUSTOM_OPT_MISSING_SHORT, L.CUSTOM_OPT_MISSING,
        L.CUSTOM_OPT_MISSING_TIP)
    w.optExpiry = Custom.MakeOption(parent, w, "noExpiry", L.CUSTOM_OPT_EXPIRY_SHORT, L.CUSTOM_OPT_EXPIRY,
        L.CUSTOM_OPT_EXPIRY_TIP)
    w.remove = Cfg.MakeButton(parent, "x", 22)
    w.remove:SetScript("OnClick", function() Custom.Remove(w.entry) end)
    Custom.SetTooltip(w.remove, L.SUPPLY_REMOVE)
    return w
end

function Custom.ShowRow(w, show)
    for _, obj in ipairs({ w.cb, w.icon, w.name, w.status, w.optMissing, w.optMissing.label, w.optExpiry,
        w.optExpiry.label, w.remove }) do
        if show then obj:Show() else obj:Hide() end
    end
end

-- Option einer Zeile setzen (aktiv nur, wenn der Eintrag an ist)
function Custom.RefreshOption(cb, checked, active)
    cb:SetChecked(checked)
    if active then
        cb:Enable()
        cb.label:SetTextColor(1, 1, 1)
    else
        cb:Disable()
        cb.label:SetTextColor(0.5, 0.5, 0.5)
    end
end

-- Liste und Eingabefelder anordnen; Abschnittshöhe und Tab folgen
function Custom.Layout()
    local ui = Custom.ui
    if not ui then return end
    local f, y = ui.section, 0
    for i, e in ipairs(Custom.list) do
        local w = ui.rows[i]
        if not w then
            w = Custom.MakeRow(f)
            ui.rows[i] = w
        end
        w.entry = e
        w.cb:ClearAllPoints()
        w.cb:SetPoint("TOPLEFT", 16, y - 4)
        w.optMissing:ClearAllPoints()
        w.optMissing:SetPoint("TOPLEFT", Custom.OPT_X[1], y - 6)
        w.optExpiry:ClearAllPoints()
        w.optExpiry:SetPoint("TOPLEFT", Custom.OPT_X[2], y - 6)
        w.remove:ClearAllPoints()
        w.remove:SetPoint("TOPLEFT", 402, y - 5)
        Custom.ShowRow(w, true)
        y = y - Custom.ROW_H
    end
    for i = #Custom.list + 1, #ui.rows do Custom.ShowRow(ui.rows[i], false) end
    if #Custom.list == 0 then
        ui.empty:ClearAllPoints()
        ui.empty:SetPoint("TOPLEFT", 44, y - 2)
        ui.empty:Show()
        y = y - 18
    else
        ui.empty:Hide()
    end
    y = y - 4
    ui.itemLabel:ClearAllPoints()
    ui.itemLabel:SetPoint("TOPLEFT", 22, y - 5)
    ui.itemBox:ClearAllPoints()
    ui.itemBox:SetPoint("TOPLEFT", Custom.BOX_X, y)
    y = y - 24
    ui.spellLabel:ClearAllPoints()
    ui.spellLabel:SetPoint("TOPLEFT", 22, y - 5)
    ui.spellBox:ClearAllPoints()
    ui.spellBox:SetPoint("TOPLEFT", Custom.BOX_X, y)
    ui.addBtn:ClearAllPoints()
    ui.addBtn:SetPoint("LEFT", ui.spellBox, "RIGHT", 6, 0)
    y = y - 26
    ui.hint:ClearAllPoints()
    ui.hint:SetPoint("TOPLEFT", 22, y)
    y = y - 42   -- Hinweis bis zu drei Zeilen
    ui.tip:ClearAllPoints()
    ui.tip:SetPoint("TOPLEFT", 22, y)
    y = y - 28   -- Tipp bis zu zwei Zeilen
    ui.error:ClearAllPoints()
    ui.error:SetPoint("TOPLEFT", 22, y)
    y = y - 16
    f:SetHeight(-y)
    Custom.dirty = false
    Cfg.LayoutTab("other")
end

-- Aktualisieren (aus RefreshConfig): Schalter, Zeilen (Icon, Name, Herkunft bzw. Stummschaltung)
function Custom.RefreshSettings()
    local ui = Custom.ui
    if not ui then return end
    ui.check:SetChecked(ExpOn("expCustomBuffs"))
    if Custom.dirty then Custom.Layout() end
    for _, w in ipairs(ui.rows) do
        local e = w.cb:IsShown() and w.entry
        if e then
            local on = e.custom.off ~= true
            w.cb:SetChecked(on)
            w.icon:SetTexture(Custom.Icon(e))
            w.icon:SetDesaturated(not on)
            w.name:SetText(Custom.Label(e))
            if on then w.name:SetTextColor(1, 1, 1) else w.name:SetTextColor(0.5, 0.5, 0.5) end
            Custom.RefreshOption(w.optMissing, e.custom.noMissing ~= true, on)
            Custom.RefreshOption(w.optExpiry, e.custom.noExpiry ~= true, on)
            local left = MuteRemaining(e.key)
            if left then
                w.status:SetText(L.MUTED:format(Cfg.FormatMute(left)))
                w.status:SetTextColor(1, 0.4, 0.3)
            else
                w.status:SetText(Custom.SourceText(e))
                w.status:SetTextColor(0.6, 0.6, 0.6)
            end
        end
    end
    local full = cdb and #cdb.customBuffs >= Custom.MAX
    if full and not Custom.errorText then ui.error:SetText(L.CUSTOM_MAX:format(Custom.MAX)) end
    if not full and not Custom.errorText then ui.error:SetText("") end
end

-- Demo-Bild "Weitere Buffs": Beispiel-Eintrag anhängen (Demo.lua sichert und stellt die Liste wieder her)
function Custom.InjectDemo()
    if not (Custom.ready and cdb) then return end
    local name, sid = Custom.ItemSpell(Custom.DEMO_ITEM)
    local rec = { item = Custom.DEMO_ITEM, spell = sid, name = name or ItemName(Custom.DEMO_ITEM) }
    if Custom.Exists(rec) then return end
    cdb.customBuffs[#cdb.customBuffs + 1] = rec
    Custom.Rebuild()
end

---------------------------------------------------------------------------
-- /br debug: Kopfzeile und je Eintrag ID/Name, Herkunft, vorhanden/fehlt, Abklingzeit, Optionen
-- (missing/expiry on/off) und "cooldown <Sek.> (hidden)", wenn die Fehlt-Zeile deshalb fehlt
---------------------------------------------------------------------------
function Custom.DebugLines()
    local lines = { ("custom: expCustomBuffs=%s n=%d"):format(tostring(ExpOn("expCustomBuffs")), #Custom.list) }
    local now = GetTime()
    local function onOff(v) return v and "off" or "on" end
    for _, e in ipairs(Custom.list) do
        local rec = e.custom
        local id
        if rec.item then
            id = ("item:%d spell:%s"):format(rec.item, tostring(rec.spell))
        elseif rec.spell then
            id = ("spell:%d"):format(rec.spell)
        else
            id = "name"
        end
        local m = missing[e.key]
        local state = (m == true and "missing") or (m == false and "present") or "unknown"
        local st, left = Custom.State(e), Custom.CooldownLeft(e, now)
        local src = rec.item and "item" or (Custom.KnownSpell(e) and "spell" or "buff")
        local cd = ("cooldown=%d"):format(left and math.ceil(left) or 0)
        if e.cdHidden and left then cd = ("cooldown %d (hidden)"):format(math.ceil(left)) end
        lines[#lines + 1] = ("  %s %s source=%s %s %s missing=%s expiry=%s%s%s"):format(id, Custom.Label(e), src,
            state, cd, onOff(rec.noMissing), onOff(rec.noExpiry), st == "nobag" and " notInBags" or "",
            rec.off and " off" or "")
    end
    return lines
end

-- Für andere Dateien (ns): alles steht in der Tabelle ns.Custom (angelegt in Core.lua)
