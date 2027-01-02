-- Pardona's Buff Reminder – Profile (LibPardona >= 1.3.0, LP.PROFILES_VERSION): Anmeldung, einmalige
-- Übernahme der bisherigen Einstellungen, Umschalten, /br profile. Reiter "Profile": Config.lua.
-- Abhängigkeiten (beim Laden): Core.lua, Data.lua, Detect.lua, Display.lua, Menu.lua, Evaluate.lua, Config.lua

local ADDON_NAME, ns = ...

local L = ns.L
-- aus Core.lua
local State = ns.State
local Style = ns.Style
local Display = ns.Display
local Group = ns.Group
local Keybind = ns.Keybind
local Demo = ns.Demo
local Restock = ns.Restock
local Usable = ns.Usable
local Profiles = ns.Profiles
local shownKeys = ns.shownKeys
local LP = ns.LP
local PARDONA_ID = ns.PARDONA_ID
local Print = ns.Print
local RefreshPardonaStatus = ns.RefreshPardonaStatus
-- aus Data.lua
local PROFILE_DEFAULTS = ns.PROFILE_DEFAULTS
local IsProfileKey = ns.IsProfileKey
-- aus Detect.lua
local RefreshKnown = ns.RefreshKnown
-- aus Display.lua
local anchor = ns.anchor
local ApplyLayout = ns.ApplyLayout
-- aus Menu.lua
local menu = ns.menu
-- aus Evaluate.lua
local Evaluate = ns.Evaluate
-- aus Config.lua
local RefreshConfig = ns.RefreshConfig
-- SavedVariables, aktuell gehalten über ns.OnDB (Core.lua)
local cdb, adb
ns.OnDB(function(_, newCdb, newAdb) cdb, adb = newCdb, newAdb end)

---------------------------------------------------------------------------
-- Aufteilung: Im Profil (db) liegen alle Schlüssel aus PROFILE_DEFAULTS und die Schalter "exp…"
-- (ns.IsProfileKey, Data.lua). In BuffReminderDB (adb) bleiben pardona, minimap*, locale, demo,
-- demoShots, lastDebug, cfgTab, iconCache, flaskSpells, elixirSpells und profileData (Lib).
-- Charakterdaten stehen weiter in BuffReminderCharDB (cdb).
-- Ohne LP.PROFILES_VERSION gibt es keine Profile: db = adb = BuffReminderDB.
--   Profiles.active       : Profile angemeldet
--   Profiles.loggedIn     : PLAYER_LOGIN abgeschlossen (vorher nur die Tabelle wechseln)
--   Profiles.applyPending : Anwenden im Kampf aufgeschoben (Profiles.OnCombatEnd)
--   Profiles.queuedFromCombat : Änderung im Kampf angefragt und von der Lib vorgemerkt; die Lib meldet
--                           Vormerken und Ausführen selbst, OnChange gibt dann nichts aus
---------------------------------------------------------------------------
function Profiles.On() return Profiles.active == true end

function Profiles.DeepCopy(v)
    if type(v) ~= "table" then return v end
    local c = {}
    for k, x in pairs(v) do c[k] = Profiles.DeepCopy(x) end
    return c
end

-- Einmalig (die Lib merkt es sich): bisherige accountweite Einstellungen ins Profil "Default".
-- Erst alles kopieren, dann aus store entfernen.
function Profiles.Migrate(store, profile)
    local keys = {}
    for k in pairs(store) do
        if IsProfileKey(k) then keys[#keys + 1] = k end
    end
    for _, k in ipairs(keys) do profile[k] = Profiles.DeepCopy(store[k]) end
    for _, k in ipairs(keys) do store[k] = nil end
end

-- ADDON_LOADED, nach LP:RegisterAddon. Rückgabe: Tabelle des aktiven Profils, nil = keine Profile
function Profiles.Register(store)
    if not (LP and LP.PROFILES_VERSION) then return nil end
    local profile = LP:RegisterProfiles(PARDONA_ID, {
        store     = store,
        defaults  = PROFILE_DEFAULTS,
        migrate   = function(p) Profiles.Migrate(store, p) end,
        onChange  = Profiles.OnChange,
        canChange = Profiles.CanChange,
    })
    Profiles.active = true
    return profile
end

-- Unbekannter Stil: Standard
function Profiles.CheckStyle(profile)
    if not Style.STYLES[profile.style] then profile.style = PROFILE_DEFAULTS.style end
end

-- Nicht im Demo-Modus (Szene, Lauf, Video; auch solange Demo.Restore noch aussteht): die Demo ändert
-- Stil und "Nur Icons" vorübergehend und stellt sie danach im selben Profil wieder her.
-- Löschen läuft auch im Kampf sofort und ohne onChange, zählt also nicht als Vormerkung.
function Profiles.CanChange(reason)
    if Demo.active or Demo.run or Demo.saved then return false, L.PROFILE_DEMO end
    if reason ~= "delete" and InCombatLockdown() then Profiles.queuedFromCombat = true end
    return true
end

-- Nach Wechsel, Kopieren und Zurücksetzen (Lib: nie im Kampf). Kann vor unserem PLAYER_LOGIN kommen,
-- wenn der Charaktername erst dann feststeht: dann nur die Tabelle setzen, der Login wendet sie an.
function Profiles.OnChange(profile, name)
    ns.SetDB(profile, cdb, adb)
    Profiles.CheckStyle(profile)
    local queued = Profiles.queuedFromCombat
    Profiles.queuedFromCombat = nil
    if not Profiles.loggedIn then return end
    if not queued then Print(L.PROFILE_CHANGED:format(name)) end   -- sonst meldet die Lib
    Profiles.Apply()
end

-- Aktives Profil überall anwenden; im Kampf erst danach (geschützte Zeilen)
function Profiles.Apply()
    if InCombatLockdown() then Profiles.applyPending = true; return end
    Profiles.applyPending = nil
    if State.unlocked then   -- Verschiebe-Modus beenden (ggf. mitten im Ziehen, ohne zu speichern)
        State.unlocked = false
        anchor:StopMovingOrSizing()
        wipe(shownKeys)
        Display.ShowRows({})
    end
    if menu:IsShown() then menu:Hide() end
    if Restock.frame and Restock.frame:IsShown() then Restock.frame:Hide() end
    wipe(Group.groupState)   -- Gruppen-Schalter und -Modus können anders sein
    Group.groupDirty = true
    ApplyLayout()
    Display.ApplyStyle()
    RefreshKnown()
    Evaluate()
    Usable.Refresh()
    Keybind.Update()
    RefreshConfig()
    RefreshPardonaStatus()
end

-- PLAYER_REGEN_ENABLED
function Profiles.OnCombatEnd()
    if Profiles.applyPending then Profiles.Apply() end
    -- Die Lib führt Vorgemerktes einen Frame später aus. Kam danach kein OnChange (abgelehnt oder
    -- fehlgeschlagen), das Merkzeichen löschen, damit der nächste Wechsel wieder gemeldet wird.
    if Profiles.queuedFromCombat then
        C_Timer.After(1, function()
            if not InCombatLockdown() then Profiles.queuedFromCombat = nil end
        end)
    end
end

---------------------------------------------------------------------------
-- /br profile, /br debug
---------------------------------------------------------------------------
function Profiles.PrintList()
    local _, current = LP:GetProfile(PARDONA_ID)
    local names = {}
    for i, name in ipairs(LP:GetProfiles(PARDONA_ID)) do
        names[i] = name == current and L.PROFILE_ACTIVE:format(name) or name
    end
    Print(L.PROFILE_LIST:format(table.concat(names, ", ")))
end

-- Vorhandenes Profil: exakter Name, sonst der einzige Treffer ohne Groß-/Kleinschreibung; nil = keins
function Profiles.Find(name)
    local hit, hits = nil, 0
    for _, n in ipairs(LP:GetProfiles(PARDONA_ID)) do
        if n == name then return n end
        if n:lower() == name:lower() then hit, hits = n, hits + 1 end
    end
    return hits == 1 and hit or nil
end

-- /br profile [list | <Name>]
function Profiles.Command(msg)
    if not Profiles.On() then Print(L.PROFILE_NEEDS_LIB); return end
    local arg = (msg or ""):match("^%s*%S+%s+(.-)%s*$") or ""
    local _, current = LP:GetProfile(PARDONA_ID)
    if arg == "" then
        Print(L.PROFILE_CHANGED:format(current))
        Profiles.PrintList()
        return
    end
    if arg:lower() == "list" then Profiles.PrintList(); return end
    local name = Profiles.Find(arg)
    if not name then
        Print(L.PROFILE_UNKNOWN:format(arg))
        Profiles.PrintList()
        Print(L.PROFILE_CREATE_HINT)
        return
    end
    local result, err = LP:SetProfile(PARDONA_ID, name)
    if not result then
        Print(err)
    elseif result ~= "queued" and name == current then   -- "queued": die Lib meldet selbst
        Print(L.PROFILE_CHANGED:format(name))   -- schon aktiv: kein onChange, also hier melden
    end
end

function Profiles.DebugLine()
    if not Profiles.On() then return "profile: off (LibPardona < 1.3.0)" end
    local _, name = LP:GetProfile(PARDONA_ID)
    return ("profile: %s (%d profiles)"):format(tostring(name), #LP:GetProfiles(PARDONA_ID))
end
