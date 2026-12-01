-- Pardona's Buff Reminder – Eigene Buffs (Schalter expCustomBuffs, beta): Buffs, die der Spieler selbst
-- hinzufügt – per Item (Benutzen-Effekt) oder per Zauber-ID bzw. Buff-Name. Daten pro Charakter,
-- Erkennung über den gemeinsamen Aura-Scan, Warnzeile (Item benutzen / Zauber wirken, nicht in den
-- Taschen, Abklingzeit), Abschnitt "Eigene Buffs" im Tab "Weitere Buffs", /br test und /br debug.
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
local entries = ns.entries
local knownCache = ns.knownCache
local missing = ns.missing
local missingSince = ns.missingSince
local shownKeys = ns.shownKeys
local muted = ns.muted
local NoteDeferred = ns.NoteDeferred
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
--   rec = { item = Item-ID | nil, spell = Spell-ID | nil, name = Buff-Name, off = true | nil }
--   Item       : item + spell/name des Benutzen-Effekts (C_Item.GetItemSpell); Linksklick benutzt
--                das Item (type=item wie Essen/Fläschchen)
--   Zauber-ID  : spell + name (C_Spell.GetSpellInfo); kennt der Spieler den Zauber, wirkt der
--                Linksklick den höchsten Rang (per Name, wie die Klassenbuffs)
--   Name       : nur name (Client-Sprache); bekannter Zauber gleichen Namens -> wie Zauber-ID
-- Ohne Item/bekannten Zauber erinnert die Zeile nur ("Kein Item oder Zauber zum Benutzen").
-- Erkennung: Aura mit der Spell-ID oder – weil Item-Zauber und Aura-ID abweichen können – mit
-- gleichem Namen (exakt oder normalisiert); läuft über CheckMissing/Expiry.Left (idSet, names,
-- normNames). Secret-Werte im Kampf: Zustand bleibt (CheckMissing liefert nil).
-- Einträge: kind = "custom", key "custom_item_<ID>" | "custom_spell_<ID>" | "custom_name_<Name>".
---------------------------------------------------------------------------
Custom.MAX = 20
Custom.list = {}          -- Einträge in Reihenfolge von cdb.customBuffs
Custom.pending = {}       -- Item-ID -> true: wartet auf Item-Daten (GET_ITEM_INFO_RECEIVED)
Custom.DEMO_ITEM = 12451  -- Juju-Macht: Beispiel für /br test und das Demo-Bild (Benutzen-Buff, Abklingzeit)
Custom.TEST_COOLDOWN = 25 -- /br test: Beispiel-Abklingzeit (Sek. nach Ende der Testanzeige)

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

-- Zustand der Zeile: "nobag" (Item nicht da), "cooldown" + Restzeit, sonst nil
function Custom.State(e, now)
    if e.test then
        return "cooldown", math.max(1, Usable.testUntil + Custom.TEST_COOLDOWN - now)
    end
    local rec = e.custom
    if rec.item then
        if Custom.HasItem(rec.item) == false then return "nobag" end
        local left = Custom.ItemCooldown(rec.item, now)
        if left then return "cooldown", left end
        return nil
    end
    local spell = Custom.KnownSpell(e)
    local id = spell and Usable.SpellId(spell)
    local left = id and Usable.CooldownLeft(id, now)
    if left then return "cooldown", left end
    return nil
end

---------------------------------------------------------------------------
-- Warnzeile
---------------------------------------------------------------------------
-- Zeile füllen (aus Display.ShowRows; nur außerhalb des Kampfes). Item: secure type=item wie
-- Essen/Fläschchen, nur wenn es in den Taschen liegt; Zauber: type=spell. Mit "Linksklick zaubert
-- Buff" aus keine Aktion. Optik für "nicht in den Taschen"/Abklingzeit: Custom.ApplyLook.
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

-- Optik "nicht in den Taschen" (Icon grau) bzw. "Bereit in m:ss" (aus Usable.Refresh nach dessen
-- Zurücksetzen; auch im Kampf: nur Icon und FontStrings). Rückgabe: true = Taste überspringt die Zeile
function Custom.ApplyLook(r, now)
    local state, left = Custom.State(r.entry, now)
    local text
    if state == "nobag" then
        Usable.SetIconLook(r.icon, true)
        text = L.CUSTOM_NOT_IN_BAGS
    elseif state == "cooldown" then
        text = L.USABLE_COOLDOWN:format(Usable.FormatTime(left))
    end
    r.customState, r.customLeft = state, left
    if text then
        r.hint:SetText(text)
        r.hint:SetTextColor(Usable.GREY[1], Usable.GREY[2], Usable.GREY[3], 1)
        r.usableHint, r.usableText = true, text
    end
    return state ~= nil
end

-- /br test: Beispielzeile mit Abklingzeit (erster eigener Buff, sonst Custom.DEMO_ITEM)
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
-- Fehlerzeile unter den Eingabefeldern (nil = leeren)
function Custom.SetError(text)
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
    Custom.Rebuild()
    NoteDeferred()
    ns.Evaluate()
    ns.RefreshConfig()
    return true
end

-- Item hinzufügen (Feld "Item hinzufügen": Shift-Klick, Ziehen, Item-ID/-Link + Enter)
function Custom.AddItem(id)
    if type(id) ~= "number" or IsSecret(id) or id <= 0 or not cdb then return end
    id = math.floor(id)
    -- Shift-Klick kann mehrere Hooks auslösen: dasselbe Item kurz hintereinander nur einmal
    local now = GetTime()
    if Custom.lastAdd and Custom.lastAdd.id == id and now - Custom.lastAdd.t < 0.5 then return end
    Custom.lastAdd = { id = id, t = now }
    if not Supply.ValidItem(id) then Custom.SetError(L.SUPPLY_INVALID:format(tostring(id))); return end
    local name, sid = Custom.ItemSpell(id)
    if not name then
        if not Custom.ItemLoaded(id) then
            -- Item-Daten fehlen noch: nach GET_ITEM_INFO_RECEIVED erneut (Custom.OnItemInfo)
            Custom.pending[id] = true
            ItemName(id)
            Custom.SetError(L.CUSTOM_LOADING)
            return
        end
        Custom.SetError(L.CUSTOM_NO_USE:format(ItemName(id)))
        return
    end
    Custom.AddRecord({ item = id, spell = sid, name = name })
end

-- Feld "Buff (Zauber-ID oder Name)": Zahl = Spell-ID (muss der Client kennen), sonst Buff-Name in
-- der Sprache des Clients. Rückgabe: true = hinzugefügt (Feld leeren)
function Custom.AddSpell(text)
    text = type(text) == "string" and text:match("^%s*(.-)%s*$") or ""
    if text == "" then return false end
    local n = text:match("^%d+$") and tonumber(text)
    if n then
        local name = Custom.SpellInfo(n)
        if not name then Custom.SetError(L.CUSTOM_UNKNOWN_ID:format(text)); return false end
        return Custom.AddRecord({ spell = n, name = name })
    end
    return Custom.AddRecord({ name = text })
end

-- Eintrag entfernen (Knopf in der Liste)
function Custom.Remove(e)
    for i = #cdb.customBuffs, 1, -1 do
        if cdb.customBuffs[i] == e.custom then table.remove(cdb.customBuffs, i) end
    end
    Custom.Rebuild()
    NoteDeferred()
    ns.Evaluate()
    ns.RefreshConfig()
end

-- Häkchen in der Liste
function Custom.SetEnabled(e, on)
    e.custom.off = (not on) or nil
    NoteDeferred()
    ns.Evaluate()
end

-- GET_ITEM_INFO_RECEIVED: wartendes Item erneut hinzufügen; Name/Icon eigener Items nachgeladen.
-- Rückgabe: true = Item gehört zu den eigenen Buffs
function Custom.OnItemInfo(id)
    if Custom.pending[id] then
        Custom.pending[id] = nil
        Custom.lastAdd = nil
        Custom.AddItem(id)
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
-- Feld "Item hinzufügen", Feld "Buff (Zauber-ID oder Name)" mit Knopf, Hinweis, Fehlerzeile.
-- Die Liste ist eingeklappt, solange der Schalter aus ist (Demo-Modus: immer sichtbar).
---------------------------------------------------------------------------
Custom.ROW_H = 26
Custom.BOX_X = 180   -- Eingabefelder (Beschriftung links davon, lang auf Deutsch)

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
        if Custom.AddSpell(ui.spellBox:GetText()) then ui.spellBox:SetText("") end
        ui.spellBox:ClearFocus()
    end
    ui.spellBox = Custom.MakeBox(f, addSpell)
    ui.addBtn = Cfg.MakeButton(f, L.CUSTOM_ADD, 90)
    ui.addBtn:SetScript("OnClick", addSpell)
    ui.hint = Custom.MakeLabel(f, L.CUSTOM_ADD_HINT:format(Custom.MAX), "GameFontDisableSmall")
    ui.hint:SetWidth(Cfg.WIDTH - 60)
    ui.error = Custom.MakeLabel(f, Custom.errorText)
    ui.error:SetWidth(Cfg.WIDTH - 60)
    ui.error:SetTextColor(1, 0.4, 0.3)
    Custom.HookLinks()   -- Shift-Klick auf Items (nur wirksam, solange das Item-Feld den Fokus hat)
    Custom.Layout()
end

-- Listenzeile: Häkchen, Icon, Name, Herkunft, Entfernen (x)
function Custom.MakeRow(parent)
    local w = {}
    w.cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    w.cb:SetSize(24, 24)
    w.cb:SetScript("OnClick", function(self) Custom.SetEnabled(w.entry, self:GetChecked() and true or false) end)
    w.icon = parent:CreateTexture(nil, "ARTWORK")
    w.icon:SetSize(20, 20)
    w.icon:SetPoint("LEFT", w.cb, "RIGHT", 4, 0)
    w.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    w.status = Custom.MakeLabel(parent)
    w.status:SetJustifyH("RIGHT")
    w.name = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    w.name:SetPoint("LEFT", w.icon, "RIGHT", 8, 0)
    w.name:SetPoint("RIGHT", w.status, "LEFT", -8, 0)
    w.name:SetJustifyH("LEFT")
    w.name:SetWordWrap(false)
    w.remove = Cfg.MakeButton(parent, "x", 22)
    w.remove:SetScript("OnClick", function() Custom.Remove(w.entry) end)
    w.remove:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L.SUPPLY_REMOVE, 1, 1, 1)
        GameTooltip:Show()
    end)
    w.remove:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    return w
end

function Custom.ShowRow(w, show)
    for _, obj in ipairs({ w.cb, w.icon, w.name, w.status, w.remove }) do
        if show then obj:Show() else obj:Hide() end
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
        w.cb:SetPoint("TOPLEFT", 16, y)
        w.status:ClearAllPoints()
        w.status:SetPoint("RIGHT", f, "TOPLEFT", 396, y - 12)
        w.remove:ClearAllPoints()
        w.remove:SetPoint("TOPLEFT", 402, y - 1)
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
-- /br debug: Kopfzeile und je Eintrag ID/Name, Herkunft, vorhanden/fehlt, Abklingzeit
---------------------------------------------------------------------------
function Custom.DebugLines()
    local lines = { ("custom: expCustomBuffs=%s n=%d"):format(tostring(ExpOn("expCustomBuffs")), #Custom.list) }
    local now = GetTime()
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
        local st, left = Custom.State(e, now)
        local src = rec.item and "item" or (Custom.KnownSpell(e) and "spell" or "buff")
        lines[#lines + 1] = ("  %s %s source=%s %s cooldown=%d%s%s"):format(id, Custom.Label(e), src, state,
            left and math.ceil(left) or 0, st == "nobag" and " notInBags" or "", rec.off and " off" or "")
    end
    return lines
end

-- Für andere Dateien (ns): alles steht in der Tabelle ns.Custom (angelegt in Core.lua)
