-- Pardona's Buff Reminder – Alles stummschalten (Schalter expMuteAll, beta) und Ruhe in Rastgebieten
-- (Schalter expQuietRested, beta): Zustand, Ablauf, Chatzeilen und die Prüfung, ob eine Zeile gerade
-- unterdrückt wird (aus Evaluate); Schlachtfelder & Arenen (Verfolgung und Verbrauchsgüter ausblenden).
-- Abhängigkeiten (beim Laden): Core.lua, Supply.lua; zur Laufzeit: ns.Evaluate (Evaluate.lua), ns.RefreshConfig (Config.lua)

local ADDON_NAME, ns = ...

local L = ns.L
-- aus Core.lua
local Mute = ns.Mute
local Supply = ns.Supply
local muted = ns.muted
local Print = ns.Print
local NoteDeferred = ns.NoteDeferred
local IsSecret = ns.IsSecret
local ExpOn = ns.ExpOn
local RefreshPardonaStatus = ns.RefreshPardonaStatus
-- SavedVariables, aktuell gehalten über ns.OnDB (Core.lua)
local db, cdb
ns.OnDB(function(newDb, newCdb) db, cdb = newDb, newCdb end)

---------------------------------------------------------------------------
-- Alles stummschalten
--   cdb.muteAllUntil : Zeitstempel (time()) bis zu dem alles stumm ist (pro Charakter, übersteht
--                      Reload/Logout; abgelaufene Werte verwirft Mute.OnLoad bzw. Mute.Update)
--   Mute.session     : stumm für diese Sitzung (nur Laufzeit, endet mit Logout/Reload)
-- Solange aktiv: keine Zeilen, keine Chatwarnungen, kein Ton, keine Kampfwarnung für Munition
-- (Evaluate fragt Mute.Hides). Zustände (fehlende Buffs, gesammelte Ränge) laufen weiter und
-- erscheinen nach dem Ende normal. Das Fenster "Auffüllen" beim Händler bleibt unberührt.
-- Ablauf: ein C_Timer zum Endzeitpunkt (Generationszähler: nur der zuletzt gestellte zählt);
-- zusätzlich prüft Mute.Update bei jedem Evaluate (1-s-Ticker), falls ein Timer verloren geht.
---------------------------------------------------------------------------
Mute.session = false
Mute.MAX_MINUTES = 1440
Mute.timerGen = 0

-- aktuelle Zeit in Sekunden (time()); nil = nicht lesbar
function Mute.Now()
    if type(time) ~= "function" then return nil end
    local ok, t = pcall(time)
    if not ok or type(t) ~= "number" or IsSecret(t) then return nil end
    return t
end

-- Restzeit in Sekunden; math.huge = Sitzung; nil = nicht stumm
function Mute.Left()
    if Mute.session then return math.huge end
    local untilT = cdb and cdb.muteAllUntil
    if type(untilT) ~= "number" then return nil end
    local now = Mute.Now()
    if not now or now >= untilT then return nil end
    return untilT - now
end

-- Ist "Alles stummschalten" gerade aktiv?
function Mute.Active()
    return Mute.Left() ~= nil
end

-- Restzeit in ganzen Minuten (aufgerundet, mindestens 1)
function Mute.MinutesLeft()
    local left = Mute.Left()
    if not left or left == math.huge then return nil end
    return math.max(1, math.ceil(left / 60))
end

-- Timer auf das Ende stellen (Sitzung: keiner)
function Mute.ScheduleEnd()
    Mute.timerGen = Mute.timerGen + 1
    local gen, left = Mute.timerGen, Mute.Left()
    if not left or left == math.huge or not (C_Timer and C_Timer.After) then return end
    C_Timer.After(left + 0.2, function()
        if gen ~= Mute.timerGen then return end
        Mute.Update()
        ns.Evaluate()
    end)
end

-- Abgelaufen? Dann Wert entfernen und "Erinnerungen wieder aktiv" melden (einmal)
function Mute.Update()
    if Mute.session or not cdb or cdb.muteAllUntil == nil then return end
    if Mute.Left() then return end
    cdb.muteAllUntil = nil
    Mute.timerGen = Mute.timerGen + 1
    Print(L.MUTE_ALL_ENDED)
    RefreshPardonaStatus()
    if ns.RefreshConfig then ns.RefreshConfig() end
end

-- ADDON_LOADED: abgelaufene Werte stillschweigend verwerfen, sonst Ende-Timer stellen
function Mute.OnLoad()
    if not cdb then return end
    if cdb.muteAllUntil ~= nil and (type(cdb.muteAllUntil) ~= "number" or not Mute.Left()) then
        cdb.muteAllUntil = nil
    end
    Mute.ScheduleEnd()
end

-- Starten: minutes = 1-1440 oder "session"
function Mute.Start(minutes)
    if not cdb then return end
    if minutes == "session" then
        Mute.session = true
        cdb.muteAllUntil = nil
        Print(L.MUTE_ALL_SESSION)
    else
        local now = Mute.Now()
        if not now then return end
        Mute.session = false
        cdb.muteAllUntil = now + minutes * 60
        Print(L.MUTE_ALL_MINUTES:format(minutes))
    end
    Mute.ScheduleEnd()
    NoteDeferred()
    RefreshPardonaStatus()
    ns.Evaluate()
end

-- Alle Stummschaltungen aufheben (/br unmute, "Unmute all" im Pardona-Menü und in den Einstellungen):
-- einzelne Zeilen und "Alles stummschalten"
function Mute.UnmuteAll()
    wipe(muted)
    Print(L.UNMUTED)
    Mute.Stop()
    NoteDeferred()
    ns.Evaluate()
end

-- "Alles stummschalten" aufheben; silent: ohne Chatzeile. Rückgabe: true = war aktiv
function Mute.Stop(silent)
    local was = Mute.Active()
    Mute.session = false
    if cdb then cdb.muteAllUntil = nil end
    Mute.timerGen = Mute.timerGen + 1
    if was then
        if not silent then Print(L.MUTE_ALL_ENDED) end
        RefreshPardonaStatus()
    end
    return was
end

---------------------------------------------------------------------------
-- Ruhe in Rastgebieten: bei IsResting() keine Zeilen, keine Chatwarnungen, kein Ton; Vorrats-
-- Zeilen bleiben, wenn db.quietRestedSupplies an ist (Standard an). Ausgenommen sind Zauberrang-
-- Zeilen (kind "rank"): sie erscheinen auch im Rastgebiet wie gewohnt (außerhalb des Kampfes sofort,
-- neue Zeile mit Chatzeile und Ton, "(2x)" ohne Ton); nur "Alles stummschalten" blendet sie aus.
-- Der Schalter ist in jedem Build ohne Nutzerwert aus (Cfg.OFF_EXP in Core.lua). Ausgelöst über
-- PLAYER_UPDATE_RESTING (Supply.EVENTS, abgesichert registriert) sowie ZONE_CHANGED_NEW_AREA und
-- PLAYER_ENTERING_WORLD (werten ohnehin neu aus).
---------------------------------------------------------------------------
function Mute.QuietRested()
    return ExpOn("expQuietRested") and Supply.Resting()
end

function Mute.QuietSupplies()
    return not db or db.quietRestedSupplies ~= false
end

-- Zeile e unterdrücken? Rückgabe: nil = zeigen, "all" = Alles stummschalten, "rested" = Rastgebiet
-- (nie für Zauberrang-Zeilen). state = Mute.EvalState() (einmal je Evaluate)
function Mute.Hides(e, state)
    if state.all then return "all" end
    if state.rested and e.kind ~= "rank" and not (state.supplies and Supply.IsSupply(e)) then return "rested" end
    return nil
end

-- Zustand für einen Evaluate-Durchlauf (abgelaufene Stummschaltung vorher beenden)
function Mute.EvalState()
    Mute.Update()
    local rested = Mute.QuietRested()
    return { all = Mute.Active(), rested = rested, supplies = rested and Mute.QuietSupplies() }
end

-- Kampfwarnung für Munition erlaubt? (nicht bei "Alles stumm", im Rastgebiet nur mit Vorräten)
function Mute.AllowAmmoAlert(state)
    if state.all then return false end
    return not state.rested or state.supplies
end

-- Text für Menüs: "(<n> min left)" bzw. "(session)"
function Mute.LeftText()
    local m = Mute.MinutesLeft()
    if m then return L.MUTE_ALL_LEFT:format(m) end
    if Mute.session then return L.MUTE_ALL_LEFT_SESSION end
    return nil
end

-- /br mute <Minuten> | session
function Mute.Command(arg)
    arg = (arg or ""):lower()
    if arg == "session" then Mute.Start("session"); return end
    local n = tonumber(arg)
    if n and n == math.floor(n) and n >= 1 and n <= Mute.MAX_MINUTES then
        Mute.Start(n)
    else
        Print(L.HELP_MUTE)
    end
end

---------------------------------------------------------------------------
-- Schlachtfelder & Arenen (Tab "Anzeige", normale Optionen, Standard aus = ausblenden):
--   db.bgTracking    : Verfolgungs-Zeilen (Kräuter, Erze, Fische, Schätze – dort gibt es nichts zu sammeln)
--   db.bgConsumables : Essen (Well Fed), Kampf-/Wächterelixiere und Rollen – gehen bei jedem Tod verloren.
--                      Fläschchen und Waffen-Buffs (überstehen den Tod) bleiben; ebenso Klassen-,
--                      Gruppen-, eigene Buffs, Tier, Vorräte und Ränge.
-- Ausgeblendete Einträge gelten in Evaluate als "nicht relevant" (keine Fehlt-/Ablauf-Zeile, keine
-- Chatzeile, kein Ton, die Taste übergeht sie). Nach dem Verlassen erscheinen noch fehlende Buffs als
-- neue Erinnerungen (Chatzeile, Ton). Der Ess-Countdown bleibt: isst der Spieler doch, zeigt er sich.
-- Ausgelöst über ZONE_CHANGED_NEW_AREA und PLAYER_ENTERING_WORLD (werten ohnehin neu aus).
---------------------------------------------------------------------------
Mute.BG_ITEM_KINDS = { food = true, elixir = true, scroll = true }   -- itemKind der Verbrauchsgüter

-- Im Schlachtfeld oder in der Arena? (IsInInstance "pvp"/"arena"; Secret-Werte = nein)
function Mute.InBattleground()
    if type(IsInInstance) ~= "function" then return false end
    local ok, inInst, t = pcall(IsInInstance)
    if not ok or IsSecret(inInst) or IsSecret(t) then return false end
    return inInst == true and (t == "pvp" or t == "arena")
end

-- Eintrag e im Schlachtfeld/in der Arena ausblenden? inBG = Mute.InBattleground() (einmal je Evaluate)
function Mute.BgHides(e, inBG)
    if not inBG or not db then return false end
    if e.kind == "tracking" then return db.bgTracking ~= true end
    if Mute.BG_ITEM_KINDS[e.itemKind or ""] then
        if e.eatStart ~= nil then return false end   -- Ess-Countdown bleibt sichtbar
        return db.bgConsumables ~= true
    end
    return false
end

-- Debug-Zeile für /br debug (Schlachtfelder & Arenen)
function Mute.BgDebugLine()
    return ("bg: inBG=%s tracking=%s consumables=%s"):format(tostring(Mute.InBattleground()),
        db and db.bgTracking == true and "on" or "off", db and db.bgConsumables == true and "on" or "off")
end

-- Debug-Zeile für /br debug
function Mute.DebugLine()
    local state = Mute.session and "session" or (Mute.MinutesLeft() and (Mute.MinutesLeft() .. "min")) or "off"
    local resting = Supply.Resting()
    return ("mute: muteAll=%s expMuteAll=%s expQuietRested=%s IsResting=%s quietRestedSupplies=%s"):format(
        state, tostring(ExpOn("expMuteAll")), tostring(ExpOn("expQuietRested")), tostring(resting),
        tostring(Mute.QuietSupplies()))
end
