-- ============================================================
-- LiveLabels - Live-Anzeige fuer FrSky Ethos
--
-- Zeigt eine "Live-Vorlage" aus dem Ethos Bitmap Editor: Grafik,
-- Schalterstellungen (Punkt = rastet, Schieber = proportional) und
-- Texte, die man pro Modell direkt an der Funke beschriftet.
--
-- Dateien auf der SD-Karte:
--   /scripts/LiveLabels/main.lua             dieses Widget
--   /scripts/LiveLabels/vorlagen/<Name>.lua  Vorlagen (Export aus dem Editor)
--   /scripts/LiveLabels/vorlagen/<Name>/     geglaettete Bilder dazu (bg.png,
--                                          Masken e*.png zum Einfaerben)
--   /scripts/LiveLabelsModelle/<Modell>_<Vorlage>.lua  Daten pro Modell und Widget (neben dem Widget-Ordner, Update-sicher)
--                                          (legt das Widget selbst an)
--
-- Warum die Modelldaten in einer Datei liegen und nicht im Widget-
-- Speicher: storage fasst pro Widget nur ca. 200 Zeichen und ist
-- eine Liste, kein Woerterbuch. Im storage stehen deshalb genau zwei
-- Werte: die Kennung der Datendatei und der Vorlagenname.
-- ============================================================

local VERSION = "0.17.0"
local BASE      = "/scripts/LiveLabels/"
local OLD_DATA  = { "/scripts/LiveStatusModelle/", "/scripts/LiveStatus/modelle/", "/scripts/LiveBild/modelle/" }
local PROP_MID  = 40   -- Toleranz um die Mitte bei proportionalen Gebern (von +/-1024)
-- Anzeigenamen der Formate und Vorlagen (Stefan 2026-12-21); unbekannte zeigen WxH bzw. Dateinamen
local FMT_NAMES = { ["100x228"] = "Xlite-Panel", ["198x100"] = "Xlite-Gimbals", ["320x240"] = "XE-Top", ["592x100"] = "XE-Gimbals" }
local TPL_LABELS = { de = { PanelLinks = "Links", PanelRechts = "Rechts", Knueppel = "Links", KnueppelSp = "Rechts" },
                     en = { PanelLinks = "Left", PanelRechts = "Right", Knueppel = "Left", KnueppelSp = "Right" } }
local TPL_DIR   = BASE .. "vorlagen/"
-- Modelldaten liegen NEBEN dem Widget-Ordner: ein Update (Ordner ersetzen) loescht sie nicht
local DATA_DIR  = "/scripts/LiveLabelsModelle/"
local STD_MARK  = "(Standard)"   -- in Varianten: Feld uebernimmt den Standardtext
local DIM       = {70, 70, 70}     -- nicht belegt / abgeschaltet
local INACTIVE  = {160, 160, 160}  -- belegt, aber gerade nicht aktiv
local DIM2      = {130, 130, 130}  -- Marker, wenn nicht belegt
local ACTIVE    = {0, 249, 0}      -- aktive Stellung (Schalter, Taster)
local BLACK     = {0, 0, 0}

-- ------------------------------------------------------------
-- Texte (DE/EN)
-- ------------------------------------------------------------
local LANG = {
    de = {
        name = "LiveLabels", template = "Vorlage", noTpl = "Vorlage wählen", format = "Format", fits = "passt",
        source = "Schalter / Geber", fromTpl = "Vorlage",
        textsFor = "Texte für", allFm = "Alle Flugphasen", otherTexts = "Weitere Texte",
        label = "Beschriftung", posUp = "oben/links", posMid = "Mitte", posDown = "unten/rechts",
        default = "Standard", info = "Info", version = "Version", dataFile = "Datendatei",
        hintCfg = "Widget lange drücken > Konfigurieren", noFiles = "keine Vorlagen in",
        fmHint = "Flugphasen erscheinen hier, sobald sie einmal aktiv waren.",
        variant = "Variante", addVar = "+ Variante", varName = "Name", allPh = "Alle Flugphasen",
        actBy = "Aktiviert durch", order = "Reihenfolge", del = "Variante löschen", delQ = "Variante wirklich löschen?",
        varHint = "Oberste aktive Variante gilt. (Standard) = Text vom Standard.",
        help = "Hilfe",
        helpText = "Standard: Texte, die gelten, wenn keine Variante greift.\n" ..
            "Varianten: mit + anlegen, mit Bearbeiten auswählen. Eine Variante gilt in den angehakten Flugphasen " ..
            "und/oder solange der Schalter bei 'Aktiviert durch' an ist. Greifen mehrere, gilt die oberste (^ v).\n" ..
            "Texte einer Variante: (Standard) = Text vom Standard übernehmen, leer = nichts anzeigen.\n" ..
            "Flugphasen erscheinen in der Liste, sobald sie einmal aktiv waren.\n" ..
            "Unterstrich _ im Text = Leerzeichen, z. B. 1__ für 1 mit zwei Leerzeichen.\n" ..
            "'Aktiviert durch' bei einem Geber: ist der Schalter aus, wird der Geber nur noch grau angezeigt.\n" ..
            "Daten: /scripts/LiveLabelsModelle/<Modell>_<Vorlage>.lua",
        variants = "Varianten", edit = "Bearbeiten", otherwise = "wenn keine Variante greift", texts = "Texte", textsOf = "Texte von", cancel = "Abbruch", newVar = "Neue Variante", whenActive = "Aktiv bei", always = "immer", noFm = "keine Flugphase",
        switch = "Schalter", manage = "Variante verschieben / löschen", textsHint = "(Standard) = Text vom Standard",
        curFm = "Aktive Flugphase", curVar = "Aktive Variante",
    },
    en = {
        name = "LiveLabels", template = "Template", noTpl = "Choose template", format = "Format", fits = "fits",
        source = "Switch / source", fromTpl = "template",
        textsFor = "Texts for", allFm = "All flight modes", otherTexts = "Other texts",
        label = "Label", posUp = "up/left", posMid = "middle", posDown = "down/right",
        default = "default", info = "Info", version = "Version", dataFile = "Data file",
        hintCfg = "Long press widget > Configure", noFiles = "no templates in",
        fmHint = "Flight modes appear here once they have been active.",
        variant = "Variant", addVar = "+ Variant", varName = "Name", allPh = "All flight modes",
        actBy = "Activated by", order = "Order", del = "Delete variant", delQ = "Really delete variant?",
        varHint = "Topmost active variant wins. (Standard) = text from default.",
        help = "Help",
        helpText = "Default: texts used when no variant applies.\n" ..
            "Variants: add with +, pick with Edit. A variant applies in the ticked flight modes " ..
            "and/or while the 'Activated by' switch is on. If several apply, the topmost wins (^ v).\n" ..
            "Variant texts: (Standard) = take the default text, empty = show nothing.\n" ..
            "Flight modes appear in the list once they have been active.\n" ..
            "Underscore _ in a text = space, e.g. 1__ for 1 followed by two spaces.\n" ..
            "'Activated by' of a control: while the switch is off, the control is shown in grey.\n" ..
            "Data: /scripts/LiveLabelsModelle/<model>_<template>.lua",
        variants = "Variants", edit = "Edit", otherwise = "when no variant applies", texts = "Texts", textsOf = "Texts of", cancel = "Cancel", newVar = "New variant", whenActive = "Active when", always = "always", noFm = "no flight mode",
        switch = "switch", manage = "Move / delete variant", textsHint = "(Standard) = text from default",
        curFm = "Active flight mode", curVar = "Active variant",
    },
}
local function tr(k)
    local ok, loc = pcall(system.getLocale)
    local t = (ok and LANG[loc]) or LANG.en
    return t[k] or LANG.en[k] or k
end

-- ------------------------------------------------------------
-- Hilfsfunktionen: Dateien
-- ------------------------------------------------------------
local function fileExists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

-- Liest eine Lua-Datendatei (return {...}) ohne Zugriff auf globale
-- Funktionen. Liefert die Tabelle oder nil.
local function loadTable(path)
    local ok, chunk = pcall(loadfile, path, "t", {})
    if not ok or type(chunk) ~= "function" then
        ok, chunk = pcall(loadfile, path)  -- falls loadfile nur einen Parameter kennt
    end
    if not ok or type(chunk) ~= "function" then return nil end
    local ok2, t = pcall(chunk)
    if ok2 and type(t) == "table" then return t end
    return nil
end

-- Schreibt Lua-Werte lesbar zurueck (nur Tabellen, Strings, Zahlen, Booleans).
local function serialize(v, indent)
    indent = indent or ""
    local tv = type(v)
    if tv == "string" then return string.format("%q", v) end
    if tv == "number" or tv == "boolean" then return tostring(v) end
    if tv ~= "table" then return "nil" end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
        if type(a) == type(b) then return a < b end
        return type(a) == "number"
    end)
    local parts = {}
    local inner = indent .. "  "
    for _, k in ipairs(keys) do
        local key
        if type(k) == "string" and k:match("^[%a_][%w_]*$") then key = k
        elseif type(k) == "number" then key = "[" .. k .. "]"
        else key = "[" .. string.format("%q", tostring(k)) .. "]" end
        parts[#parts + 1] = inner .. key .. " = " .. serialize(v[k], inner)
    end
    if #parts == 0 then return "{}" end
    return "{\n" .. table.concat(parts, ",\n") .. "\n" .. indent .. "}"
end

local function writeTable(path, t)
    local f = io.open(path, "w")
    if not f and os.mkdir then
        -- Ordner fehlt (z. B. nur main.lua kopiert): anlegen und nochmal versuchen
        pcall(os.mkdir, DATA_DIR:sub(1, -2))
        f = io.open(path, "w")
    end
    if not f then return false end
    f:write("-- LiveLabels Modelldaten (wird vom Widget geschrieben)\nreturn " .. serialize(t) .. "\n")
    f:close()
    return true
end

local function listTemplates()
    local out = {}
    local ok, files = pcall(system.listFiles, TPL_DIR)
    if ok and type(files) == "table" then
        for _, f in ipairs(files) do
            local n = f:match("^(.+)%.lua$")
            if n then out[#out + 1] = n end
        end
    end
    table.sort(out)
    return out
end

local function modelName()
    local ok, n = pcall(function() return model.name() end)
    if ok and type(n) == "string" then return n end
    return ""
end

-- Dateiname aus Modell und Vorlage, nur sichere Zeichen (Umlaute umschreiben)
local function safeName(t, max)
    t = tostring(t or "")
    for a, b in pairs({ ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["Ä"] = "Ae", ["Ö"] = "Oe", ["Ü"] = "Ue", ["ß"] = "ss" }) do
        t = t:gsub(a, b)
    end
    t = t:gsub("[^%w%-]+", "_"):gsub("^_+", ""):gsub("_+$", "")
    if #t > max then t = t:sub(1, max) end
    return t
end

local function newId(widget)
    local base = safeName(modelName(), 20)
    if base == "" then base = "Modell" end
    local tn = safeName(widget and widget.tplName, 16)
    if tn ~= "" then base = base .. "_" .. tn end
    local id = base
    for n = 2, 99 do
        if not fileExists(DATA_DIR .. id .. ".lua") then return id end
        id = base .. "_" .. n
    end
    return id
end

-- ------------------------------------------------------------
-- Modelldaten
-- ------------------------------------------------------------
-- alte Widgets (bis 0.8.1): m_<6 Hex>.lua im Widget-Ordner, neue: LiveLabelsModelle/<Modell>_<Vorlage>.lua
local function dataPath(widget)
    local id = widget.id
    if id:match("^%x%x%x%x%x%x$") and fileExists(BASE .. "m_" .. id .. ".lua") then return BASE .. "m_" .. id .. ".lua" end
    return DATA_DIR .. id .. ".lua"
end

local function sourceToTable(src)
    if src == nil then return false end
    local ok, t = pcall(function()
        return { c = src:category(), m = src:member(), o = src:options() }
    end)
    if ok then return t end
    return false
end

local function tableToSource(t)
    if type(t) ~= "table" then return nil end
    local ok, s = pcall(system.getSource, { category = t.c, member = t.m, options = t.o })
    if ok then return s end
    return nil
end

local function saveData(widget)
    if not widget.id or not widget.data then return end
    local d = widget.data
    d.v = 1
    d.model = modelName()
    d.tpl = widget.tplName
    d.src = {}
    for name, s in pairs(widget.src) do d.src[name] = sourceToTable(s) end
    writeTable(dataPath(widget), d)
end

local function loadTemplate(widget)
    widget.tpl = nil
    if widget.tplName and widget.tplName ~= "" then
        local t = loadTable(TPL_DIR .. widget.tplName .. ".lua")
        if t and type(t.el) == "table" and type(t.ctl) == "table" then widget.tpl = t end
    end
    widget.tsrc = nil
    widget.ctlTexts = {}
    if widget.tpl then
        for _, el in ipairs(widget.tpl.el) do
            if el.ctl and el.key then
                local l = widget.ctlTexts[el.ctl] or {}
                l[#l + 1] = el
                widget.ctlTexts[el.ctl] = l
            end
        end
    end
    widget.fonts = nil
    widget.fgKey = nil
    widget.bmp = nil
    widget.masks = {}
end

-- Bilder der Vorlage (geglaettet aus dem Editor). Fehlt etwas oder kann
-- Ethos es nicht laden, zeichnet das Widget die Form selbst.
local function tplFile(widget, f) return TPL_DIR .. widget.tplName .. "/" .. f end

local function bgBitmap(widget)
    if widget.bmp == nil then
        widget.bmp = false
        if widget.tpl.img and lcd.loadBitmap then
            local ok, b = pcall(lcd.loadBitmap, tplFile(widget, widget.tpl.img))
            if ok and b then widget.bmp = b end
        end
    end
    return widget.bmp
end

local function getMask(widget, f)
    local m = widget.masks[f]
    if m == nil then
        m = false
        if lcd.loadMask then
            local ok, r = pcall(lcd.loadMask, tplFile(widget, f))
            if ok and r then m = r end
        end
        widget.masks[f] = m
    end
    return m
end

local function loadData(widget)
    widget.data = { txt = {}, fm = {}, inv = {}, off = {}, src = {}, var = {} }
    widget.src = {}
    widget.swCache = setmetatable({}, { __mode = "k" })
    if not widget.id then return end
    local d = loadTable(dataPath(widget))
    -- Fruehere Namen: LiveBild (bis 0.10.1), LiveStatus (bis 0.16.3). Alte Daten werden von dort
    -- gelesen; gespeichert wird immer im neuen Ordner.
    if not d and widget.id then
        for _, dir in ipairs(OLD_DATA) do
            d = loadTable(dir .. widget.id .. ".lua")
            if d then break end
        end
        if not d and widget.id:match("^%x%x%x%x%x%x$") then
            d = loadTable("/scripts/LiveStatus/m_" .. widget.id .. ".lua") or loadTable("/scripts/LiveBild/m_" .. widget.id .. ".lua")
        end
    end
    if d then
        d.txt = d.txt or {}; d.fm = d.fm or {}; d.inv = d.inv or {}; d.off = d.off or {}
        d.var = d.var or {}
        -- alte Flugphasen-Texte (bis 0.7.1) werden zu Varianten mit Bedingung "Flugphase"
        local idxs = {}
        for idx in pairs(d.fm) do idxs[#idxs + 1] = idx end
        table.sort(idxs)
        for _, idx in ipairs(idxs) do
            if type(d.fm[idx]) == "table" and next(d.fm[idx]) then
                d.var[#d.var + 1] = { n = "FM" .. idx, all = false, ph = { [idx] = true }, t = d.fm[idx] }
            end
        end
        d.fm = {}
        -- bis 0.9.2 hiess "-" bewusst leer; jetzt ist leer einfach leer
        for _, v in ipairs(d.var) do
            for k, t in pairs(v.t or {}) do if t == "-" then v.t[k] = "" end end
        end
        widget.data = d
        widget.actCache = nil
        for name, st in pairs(d.src or {}) do widget.src[name] = tableToSource(st) end
        -- Modell kopiert? Dann eigene Datei anlegen, damit Aenderungen
        -- nicht das Original-Modell mit veraendern.
        local cur = modelName()
        -- Ebenso alte Kennungen (6 Hex-Zeichen, bis 0.8.1) auf den neuen Namen <Modell>_<Vorlage> umstellen.
        if (d.model and d.model ~= "" and cur ~= "" and d.model ~= cur) or widget.id:match("^%x%x%x%x%x%x$") then
            widget.id = newId(widget)
            saveData(widget)
            widget.needDirty = true   -- nicht aus read() heraus speichern, das erledigt wakeup()
        end
    elseif widget.id:match("^%x%x%x%x%x%x$") then
        widget.id = newId(widget)
        widget.needDirty = true   -- nicht aus read() heraus speichern, das erledigt wakeup()
    end
end

-- ------------------------------------------------------------
-- Zustand der Geber
-- ------------------------------------------------------------
-- Schalterstellung -1/0/1. Ethos liefert bei Schaltern je nach Geber -1024/0/1024 oder -100/0/100
-- (auf der Funke gesehen: Getriebe blieb in der Mitte), daher eine kleine Schwelle.
local function posOf(v)
    if v < -50 then return -1 elseif v > 50 then return 1 end
    return 0
end

local function fracOf(kind, v)
    if kind == "prop" then
        local f = (v + 1024) / 2048
        if f < 0 then f = 0 elseif f > 1 then f = 1 end
        return f
    end
    return (posOf(v) + 1) / 2
end

local function textOf(widget, el)
    if el.key then
        local v = widget.av and widget.data.var and widget.data.var[widget.av]
        local vt = v and v.t
        -- Eintrag vorhanden = gilt (auch leer); kein Eintrag = Standard
        if vt and vt[el.key] ~= nil then return vt[el.key] end
        local t = widget.data.txt[el.key]
        if t ~= nil then return t end
    end
    return el.s or ""
end

-- Geber eines Eintrags: im Modell gewaehlt, sonst der in der Vorlage eingetragene Schalter (c.src, z. B. "SA")
-- Falls system.getSource("Name") auf der Funke nicht geht: Schalter und Analoggeber
-- durchsuchen und den Namen vergleichen (Gross/Klein und Leerzeichen egal). Ergebnis wird gemerkt.
local function normName(n) return (tostring(n or ""):lower():gsub("%s+", "")) end
-- Namensverzeichnis aller Schalter/Geber: EINMAL pro Start aufgebaut und fuer alle Widgets gemerkt
-- (vorher wurde fuer jeden Geber neu gesucht -> auf der Funke mehrere Sekunden Wartezeit)
local srcIndex = nil
local function buildSrcIndex()
    srcIndex = {}
    for _, cat in ipairs({ CATEGORY_SWITCH, CATEGORY_ANALOG, CATEGORY_SWITCH_POSITION }) do
        if cat ~= nil then
            local miss = 0
            for m = 0, 127 do
                local ok, src = pcall(system.getSource, { category = cat, member = m })
                if ok and src then
                    miss = 0
                    local ok2, nm = pcall(function() return src:name() end)
                    if ok2 and nm then
                        local k = normName(nm)
                        if k ~= "" and srcIndex[k] == nil then srcIndex[k] = src end
                    end
                else
                    miss = miss + 1
                    if miss >= 12 then break end   -- Ende der Liste
                end
            end
        end
    end
end
local function findSourceByName(name)
    local want = normName(name)
    if want == "" then return nil end
    if not srcIndex then buildSrcIndex() end
    return srcIndex[want]
end

local function srcOf(widget, c)
    local s = widget.src[c.name]
    if s ~= nil then return s end
    if type(c.src) ~= "string" or c.src == "" then return nil end
    widget.tsrc = widget.tsrc or {}
    local t = widget.tsrc[c.name]
    if t == nil then
        -- mehrere Namen moeglich, z. B. "L1|DrehgebL" (interner Name | eigener Name)
        t = false
        for nm in c.src:gmatch("[^|]+") do
            local ok, r = pcall(system.getSource, nm)
            if ok and r then t = r break end
        end
        if not t then
            for nm in c.src:gmatch("[^|]+") do
                t = findSourceByName(nm) or false
                if t then break end
            end
        end
        widget.tsrc[c.name] = t
    end
    return t or nil
end

-- "Ohne Funktion" ergibt sich von selbst: kein Geber oder alle Texte des Gebers leer
local function noTexts(widget, i)
    local list = widget.ctlTexts and widget.ctlTexts[i]
    if not list or #list == 0 then return false end
    for _, el in ipairs(list) do
        if textOf(widget, el) ~= "" then return false end
    end
    return true
end

-- "Aktiviert durch" je Geber: data.act[Gebername] = Schalter. Ohne Eintrag immer an.
local alwaysOnSrc
local function alwaysOn()
    if alwaysOnSrc == nil then
        local ok, s = pcall(system.getSource, { category = CATEGORY_ALWAYS_ON })
        alwaysOnSrc = ok and s or false
    end
    return alwaysOnSrc or nil
end

local function actSwitch(widget, name)
    local t = widget.data.act and widget.data.act[name]
    if type(t) ~= "table" then return nil end
    widget.actCache = widget.actCache or {}
    local s = widget.actCache[name]
    if s == nil then
        s = tableToSource(t) or false
        widget.actCache[name] = s
    end
    return s or nil
end

local function setActSwitch(widget, name, src)
    local t = sourceToTable(src) or nil
    -- "EIN" und "---" heissen beide: immer an, dafuer wird nichts gespeichert
    if t and (t.c == CATEGORY_ALWAYS_ON or t.c == CATEGORY_NONE) then t = nil end
    widget.data.act = widget.data.act or {}
    widget.data.act[name] = t
    widget.actCache = nil
end

local function isDisabled(widget, name)
    local s = actSwitch(widget, name)
    if s == nil then return false end
    local ok, val = pcall(function() return s:value() end)
    if ok and type(val) == "number" then return val <= 0 end
    if ok and type(val) == "boolean" then return not val end
    return false
end

-- Liefert pro Geber-Index {v, off, nosrc, dis}; dis = abgeschaltet ueber "Aktiviert durch"
local function readStates(widget)
    local tpl = widget.tpl
    local st = {}
    for i, c in ipairs(tpl.ctl) do
        local src = srcOf(widget, c)
        local v, nosrc = 0, true
        if src ~= nil then
            local ok, val = pcall(function() return src:value() end)
            if ok and type(val) == "number" then v = val; nosrc = false end
        end
        if c.kind == "prop" then v = math.floor(v / 32 + 0.5) * 32 else v = posOf(v) * 1024 end
        st[i] = { v = v, off = nosrc or noTexts(widget, i), nosrc = nosrc, dis = isDisabled(widget, c.name) }
    end
    return st
end

local function currentFm(widget)
    if not widget.fmSrc then
        local ok, s = pcall(system.getSource, { category = CATEGORY_FLIGHT_VALUE, member = CURRENT_FLIGHT_MODE })
        if ok then widget.fmSrc = s end
    end
    local idx, name = 0, nil
    if widget.fmSrc then
        local ok, v = pcall(function() return widget.fmSrc:value() end)
        if ok and type(v) == "number" then idx = math.floor(v + 0.5) end
        local ok2, n = pcall(function() return widget.fmSrc:stringValue() end)
        if ok2 and type(n) == "string" and n ~= "" then name = n end
    end
    if name then widget.fmNames[idx] = name end
    return idx
end

-- Schalter einer Variante (aus der Datendatei, einmal in eine Quelle umgewandelt)
local function varSwitch(widget, v)
    if type(v.sw) ~= "table" then return nil end
    widget.swCache = widget.swCache or setmetatable({}, { __mode = "k" })
    local s = widget.swCache[v]
    if s == nil then
        s = tableToSource(v.sw) or false
        widget.swCache[v] = s
    end
    return s or nil
end

-- Aktive Variante: die oberste, deren Flugphase passt und deren Schalter an ist.
-- Varianten ohne einen einzigen Text zaehlen nicht (frisch angelegt = noch wirkungslos).
local function activeVariant(widget, fm)
    for i, v in ipairs(widget.data.var or {}) do
        local hasText = type(v.t) == "table" and next(v.t) ~= nil
        local phaseOk = v.all ~= false or (type(v.ph) == "table" and v.ph[fm] == true)
        if hasText and phaseOk then
            local swOk = true
            if type(v.sw) == "table" then
                local s = varSwitch(widget, v)
                if s == nil then swOk = false
                else
                    local ok, val = pcall(function() return s:value() end)
                    if ok and type(val) == "number" then swOk = val > 0
                    elseif ok and type(val) == "boolean" then swOk = val end
                end
            end
            if swOk then return i end
        end
    end
    return nil
end

-- Text eines Elements: aktive Variante > Modelltext > Vorlagentext

-- ------------------------------------------------------------
-- Zeichnen
-- ------------------------------------------------------------
local colorCache = {}
local function setColor(c)
    local key = c[1] * 65536 + c[2] * 256 + c[3]
    local v = colorCache[key]
    if not v then v = lcd.RGB(c[1], c[2], c[3]); colorCache[key] = v end
    lcd.color(v)
end

local S, OX, OY = 1, 0, 0  -- Skalierung und Versatz (Vorschau im Konfig-Menue ist kleiner)
local function X(x) return OX + x * S end
local function Y(y) return OY + y * S end

local useImg = false  -- true, wenn in Originalgroesse gezeichnet wird und Bilder da sind
local curWidget = nil

-- Zeichnet eine Maske m = {datei, x, y} in Farbe col. false, wenn nicht moeglich.
local function drawM(m, col, dx, dy)
    if not useImg or type(m) ~= "table" then return false end
    local mk = getMask(curWidget, m[1])
    if not mk then return false end
    setColor(col)
    local ok = pcall(lcd.drawMask, math.floor(X(m[2] + (dx or 0)) + 0.5), math.floor(Y(m[3] + (dy or 0)) + 0.5), mk)
    return ok
end

local function tri(x1, y1, x2, y2, x3, y3)
    lcd.drawFilledTriangle(math.floor(x1 + 0.5), math.floor(y1 + 0.5), math.floor(x2 + 0.5), math.floor(y2 + 0.5), math.floor(x3 + 0.5), math.floor(y3 + 0.5))
end

-- Linie mit Staerke w (in Vorlagen-Pixeln)
local function thickLine(x1, y1, x2, y2, w)
    local ww = w * S
    if ww <= 1.5 then
        lcd.drawLine(math.floor(X(x1) + 0.5), math.floor(Y(y1) + 0.5), math.floor(X(x2) + 0.5), math.floor(Y(y2) + 0.5))
        return
    end
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.01 then return end
    local nx, ny = -dy / len * w / 2, dx / len * w / 2
    local ax, ay, bx, by = X(x1 + nx), Y(y1 + ny), X(x1 - nx), Y(y1 - ny)
    local cx, cy, ex, ey = X(x2 + nx), Y(y2 + ny), X(x2 - nx), Y(y2 - ny)
    tri(ax, ay, bx, by, cx, cy)
    tri(bx, by, cx, cy, ex, ey)
end

-- Pfeilspitze wie im Editor: Laenge 6+3*w, Breite 0,55*Laenge
local function arrowHead(tipX, tipY, ang, size)
    local wing = size * 0.55
    local bx, by = tipX - size * math.cos(ang), tipY - size * math.sin(ang)
    local p = ang + math.pi / 2
    tri(X(tipX), Y(tipY), X(bx + wing * math.cos(p)), Y(by + wing * math.sin(p)), X(bx - wing * math.cos(p)), Y(by - wing * math.sin(p)))
    return bx, by
end

local function headSize(el) return el.hs or (6 + (el.w or 1) * 3) end

local function drawArrow(el, noStart, noEnd)
    local w = el.w or 1
    local size = headSize(el)
    if (el.heads or 1) == 0 then thickLine(el.x1, el.y1, el.x2, el.y2, w) return end
    local ang = math.atan(el.y2 - el.y1, el.x2 - el.x1)
    local sx, sy, ex, ey = el.x1, el.y1, el.x2, el.y2
    -- ohne Spitze endet die Linie trotzdem am Fuss der Spitze (kein Strich vor dem Schieber)
    if noEnd then ex, ey = el.x2 - size * math.cos(ang), el.y2 - size * math.sin(ang)
    else ex, ey = arrowHead(el.x2, el.y2, ang, size) end
    if (el.heads or 1) == 2 then
        if noStart then sx, sy = el.x1 + size * math.cos(ang), el.y1 + size * math.sin(ang)
        else sx, sy = arrowHead(el.x1, el.y1, ang + math.pi, size) end
    end
    thickLine(sx, sy, ex, ey, w)
end

local function drawArc(el, noStart, noEnd)
    local w = el.w or 1
    local size = headSize(el)
    local r = math.max(el.r or 1, 1)
    local a0 = math.rad(el.a0 or 0)
    local sweep = math.rad(el.sw or 90)
    local a1 = a0 + sweep
    local dir = sweep >= 0 and 1 or -1
    local headAng = math.min(math.abs(size / r), math.abs(sweep) * 0.45)
    local function pt(a) return el.cx + r * math.cos(a), el.cy + r * math.sin(a) end
    local s0, s1 = a0, a1 - dir * headAng
    local heads = el.heads or 1
    if heads == 0 then s1 = a1 end
    if heads == 2 then s0 = a0 + dir * headAng end
    if heads > 0 and not noEnd then
        local tx, ty = pt(a1)
        local fx, fy = pt(a1 - dir * 0.06)
        arrowHead(tx, ty, math.atan(ty - fy, tx - fx), size)
    end
    if (el.heads or 1) == 2 and not noStart then
        s0 = a0 + dir * headAng
        local tx, ty = pt(a0)
        local fx, fy = pt(a0 + dir * 0.06)
        arrowHead(tx, ty, math.atan(ty - fy, tx - fx), size)
    end
    local n = math.max(6, math.floor(math.abs(s1 - s0) * r / 4))
    local px, py = pt(s0)
    for i = 1, n do
        local qx, qy = pt(s0 + (s1 - s0) * i / n)
        thickLine(px, py, qx, qy, w)
        px, py = qx, qy
    end
end

local function filledCircle(cx, cy, r)
    if lcd.drawFilledCircle then
        lcd.drawFilledCircle(math.floor(X(cx) + 0.5), math.floor(Y(cy) + 0.5), math.max(1, math.floor(r * S + 0.5)))
    else
        local n = 16
        for i = 0, n - 1 do
            local a, b = i / n * 2 * math.pi, (i + 1) / n * 2 * math.pi
            tri(X(cx), Y(cy), X(cx + r * math.cos(a)), Y(cy + r * math.sin(a)), X(cx + r * math.cos(b)), Y(cy + r * math.sin(b)))
        end
    end
end

local function ringCircle(cx, cy, r, w)
    if lcd.drawCircle and w * S <= 3 then
        local x, y = math.floor(X(cx) + 0.5), math.floor(Y(cy) + 0.5)
        local rr = r * S
        local steps = math.max(1, math.floor(w * S + 0.5))
        for k = 0, steps - 1 do
            lcd.drawCircle(x, y, math.max(1, math.floor(rr + w * S / 2 - 0.5 - k + 0.5)))
        end
    else
        local n = math.max(16, math.floor(r * S))
        for i = 0, n - 1 do
            local a, b = i / n * 2 * math.pi, (i + 1) / n * 2 * math.pi
            thickLine(cx + r * math.cos(a), cy + r * math.sin(a), cx + r * math.cos(b), cy + r * math.sin(b), w)
        end
    end
end

-- Fette Varianten direkt hinter der normalen Groesse (Stefan 2026-12-21: fetter = besser lesbar).
-- fontFor nimmt die fette, wenn sie in die Breite passt; fehlt sie in der Firmware, wird sie uebersprungen.
local FONT_LIST = { "FONT_XXS", "FONT_XS", "FONT_XS_BOLD", "FONT_S", "FONT_S_BOLD", "FONT_STD", "FONT_STD_BOLD",
    "FONT_L", "FONT_L_BOLD", "FONT_XL", "FONT_XL_BOLD", "FONT_XXL" }
local function measureFonts(widget)
    widget.fonts = {}
    for _, n in ipairs(FONT_LIST) do
        local f = _G[n]
        if f ~= nil then
            lcd.font(f)
            local _, th = lcd.getTextSize("Ag")
            widget.fonts[#widget.fonts + 1] = { f = f, h = th, i = #widget.fonts + 1, bold = n:find("_BOLD") ~= nil }
        end
    end
end

-- Groesste Ethos-Schrift, die nicht hoeher als die Editor-Schrift ist und
-- in die Breite passt, die der Text im Editor hatte (oder mw).
-- Hochkant mit mh: kleinster Buchstabenabstand als Anteil der Schrifthoehe
local VERT_MIN = 0.8
local UTF8_CH = "[%z\1-\127\194-\244][\128-\191]*"
local function charCount(txt) local n = 0; for _ in txt:gmatch(UTF8_CH) do n = n + 1 end; return n end

-- "_" im Text = Leerzeichen (Ethos kann Leerzeichen am Ende der Eingabe abschneiden)
local function spaces(txt) return (txt:gsub("_", " ")) end

local function fontFor(widget, el, txt, maxH)
    local target = (el.size or 16) * S * 1.25 + 1
    if maxH then target = math.min(target, maxH) end
    local maxW = math.huge
    if el.mw then maxW = el.mw * S + 2 elseif el.tw then maxW = el.tw * 1.2 * S + 2 end  -- 20 % Luft: Ethos-Schrift ist etwas breiter
    local smallest = widget.fonts[1]
    -- Hochkant mit fester Hoehe (mh): alle Buchstaben muessen untereinander passen
    if el.vert and el.mh then target = math.min(target, el.mh * S / (VERT_MIN * math.max(1, charCount(txt)))) end
    -- Vorlage verlangt fett (Editor-Haken "fett"): erst nur fette Schriften probieren
    if el.bold then
        for i = #widget.fonts, 1, -1 do
            local e = widget.fonts[i]
            if e.bold and e.h <= target then
                lcd.font(e.f)
                local tw = lcd.getTextSize(txt)
                if el.vert or tw <= maxW then return e end
            end
        end
    end
    for i = #widget.fonts, 1, -1 do
        local e = widget.fonts[i]
        if e.h <= target then
            lcd.font(e.f)
            local tw
            if el.vert then
                tw = 0
                for ch in txt:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
                    local cw = lcd.getTextSize(ch); if cw > tw then tw = cw end
                end
            else
                tw = lcd.getTextSize(txt)
            end
            -- fett ist von Natur aus ~10 % breiter: ohne feste Breite (mw) etwas mehr Luft erlauben
            local lim = maxW
            if e.bold and not el.mw and el.tw then lim = el.tw * 1.32 * S + 2 end
            if tw <= lim then return e end
        end
    end
    return smallest
end

-- wrap: Text bei "-" in Zeilen teilen ("Licht-Hell" -> Licht / Hell); das "-" selbst faellt weg
local function wrapLines(txt)
    local out = {}
    for part in txt:gmatch("[^%-]+") do
        part = part:gsub("^%s+", ""):gsub("%s+$", "")
        if part ~= "" then out[#out + 1] = spaces(part) end
    end
    return out
end

-- Mehrere Zeilen als Block auf die Mitte my zentriert, alle in derselben Schrift
local function drawLines(widget, el, lines, flags)
    local n = #lines
    local maxH = el.mh and el.mh * S / (VERT_MIN * n) or nil
    local fe
    for _, l in ipairs(lines) do
        local f = fontFor(widget, el, l, maxH)
        if f and (not fe or f.i < fe.i) then fe = f end
    end
    if not fe then return end
    lcd.font(fe.f)
    local lh = fe.h * 0.9
    if el.mh then lh = math.min(lh, (el.mh * S - VERT_MIN * fe.h) / (n - 1)) end
    local y0 = Y(el.my) - (n - 1) * lh / 2 - fe.h / 2
    for i, l in ipairs(lines) do
        lcd.drawText(math.floor(X(el.x) + 0.5), math.floor(y0 + (i - 1) * lh + 0.5), l, flags)
    end
end

local function drawText(widget, el, txt, small)
    if txt == nil or txt == "" then return end
    if el.wrap and el.my and txt:find("-", 1, true) then
        local lines = wrapLines(txt)
        if #lines > 1 then
            drawLines(widget, el, lines, (el.al == "c" and CENTERED) or (el.al == "r" and RIGHT) or LEFT)
            return
        end
    end
    txt = spaces(txt)
    if small and el.si then
        -- inaktive Stellung kleiner, vertikal auf die Mitte der grossen Zeile gesetzt
        el = setmetatable({ size = el.si, y = el.y + ((el.size or 16) - el.si) / 2, fg = false }, { __index = el })
    end
    local fe = (el.fg and widget.fgFont and widget.fgFont[el.fg]) or fontFor(widget, el, txt)
    if fe then lcd.font(fe.f) end
    local flags = (el.al == "c" and CENTERED) or (el.al == "r" and RIGHT) or LEFT
    if el.vert and el.my and fe then
        -- Buchstabensaeule auf die Mitte my zentriert, Hoehe mh ausgenutzt
        local n = charCount(txt)
        local lh = fe.h * 0.95
        if el.mh and n > 1 then lh = math.min(lh, (el.mh * S - VERT_MIN * fe.h) / (n - 1)) end
        local y0 = Y(el.my) - (n - 1) * lh / 2 - fe.h / 2
        local i = 0
        for ch in txt:gmatch(UTF8_CH) do
            lcd.drawText(math.floor(X(el.x) + 0.5), math.floor(y0 + i * lh + 0.5), ch, CENTERED)
            i = i + 1
        end
    elseif el.my and fe then
        lcd.drawText(math.floor(X(el.x) + 0.5), math.floor(Y(el.my) - fe.h / 2 + 0.5), txt, flags)
    elseif el.vert then
        local lh = (el.size or 16) * 0.95
        local i = 0
        for ch in txt:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            lcd.drawText(math.floor(X(el.x) + 0.5), math.floor(Y(el.y + i * lh) + 0.5), ch, CENTERED)
            i = i + 1
        end
    else
        -- kleinere Schrift als vorgesehen: in der Zeile mittig (va="b": unten buendig) statt oben kleben
        local dy = 0
        if fe and widget.fonts then
            local target = (el.size or 16) * S * 1.25 + 1
            local nat
            for i = #widget.fonts, 1, -1 do
                local e = widget.fonts[i]
                if e.h <= target and (e.bold or false) == (fe.bold or false) then nat = e; break end
            end
            if nat and nat.h > fe.h then dy = (nat.h - fe.h) * ((el.va == "b") and 1 or 0.5) end
        end
        lcd.drawText(math.floor(X(el.x) + 0.5), math.floor(Y(el.y) + dy + 0.5), txt, flags)
    end
end

-- Position eines Markers auf Pfeil, Bogen oder Linie
-- mi = Marker-Weg an beiden Enden um mi px gekuerzt (wie im Editor)
local function dotR(el) return math.max(2.5, 1.5 * (el.w or 1) + 0.8) end

-- Punkt (nicht proportional): endet buendig mit der Pfeilspitze
local function trackPoint(el, f, kind)
    local mi = el.mi or 0
    if kind and kind ~= "prop" then mi = mi + dotR(el) end
    -- Schieber (proportional) laeuft nur zwischen den Pfeilspitzen; die Spitzen bleiben immer stehen
    -- Schieber (proportional): an Pfeilen faehrt er, bis seine hintere Kante am Fuss (breite Seite) der Spitze liegt;
    -- an Linien ohne Spitzen bleibt er ganz auf der Linie
    if kind == "prop" and (el.t == "arrow" or el.t == "arc") and (el.heads or 1) > 0 then mi = mi + math.max(el.w or 1, headSize(el) - (el.w or 1))
    elseif kind == "prop" then mi = mi + (el.w or 1) end
    if el.t == "arc" then
        local sw = el.sw or 90
        local d = math.min(math.abs(sw) / 2, math.deg(mi / math.max(el.r or 1, 1)))
        if sw < 0 then d = -d end
        local a = math.rad((el.a0 or 0) + d + f * (sw - 2 * d))
        return el.cx + el.r * math.cos(a), el.cy + el.r * math.sin(a), a + math.pi / 2
    end
    local len = math.sqrt((el.x2 - el.x1) ^ 2 + (el.y2 - el.y1) ^ 2)
    if len < 0.01 then len = 1 end
    local f0 = math.min(0.5, mi / len)
    local g = f0 + f * (1 - 2 * f0)
    return el.x1 + g * (el.x2 - el.x1), el.y1 + g * (el.y2 - el.y1), math.atan(el.y2 - el.y1, el.x2 - el.x1)
end

-- Geglaettete Schieber-Masken (img/sl<w>_<k>.png, k = Winkel/5 Grad, 0..35), einmal geladen
local sliderMasks = {}
local function sliderMask(w, ang)
    if not (lcd.loadMask and lcd.drawMask) then return nil end
    w = math.max(1, math.min(3, math.floor(w + 0.5)))
    local deg = math.deg(ang) % 180
    local k = math.floor(deg / 5 + 0.5) % 36
    local key = w * 100 + k
    local mk = sliderMasks[key]
    if mk == nil then
        local ok, r = pcall(lcd.loadMask, BASE .. "img/sl" .. w .. "_" .. k .. ".png")
        mk = (ok and r) or false
        sliderMasks[key] = mk
    end
    return mk or nil
end

-- Laenge des Weges (Pfeil oder Bogen) in Vorlagen-Pixeln
local function trackLen(el)
    if el.t == "arc" then return (el.r or 1) * math.abs(math.rad(el.sw or 90)) end
    return math.sqrt(((el.x2 or 0) - (el.x1 or 0)) ^ 2 + ((el.y2 or 0) - (el.y1 or 0)) ^ 2)
end

-- Welche Spitze verdeckt der Schieber (proportional)? Sobald sein Rand den Fuss der Spitze erreicht.
local function headCut(el, f)
    if el.t ~= "arrow" and el.t ~= "arc" then return false, false end
    if (el.heads or 1) == 0 then return false, false end
    local len = trackLen(el)
    if len < 1 then return false, false end
    local w = el.w or 1
    local m = math.max(w, headSize(el) - w)
    local pos = m + f * (len - 2 * m)          -- Mitte des Schiebers ab Anfang (wie trackPoint)
    local reach = headSize(el) + w - 0.5       -- vordere Kante des Schiebers erreicht den Fuss der Spitze
    local two = (el.heads or 1) == 2
    return two and pos <= reach, pos >= len - reach
end

local function drawMarker(el, kind, f, col)
    local w = el.w or 1
    local x, y, ang = trackPoint(el, f, kind)
    if kind == "prop" then
        -- Schieber: Rechteck quer zum Weg
        local L, T = w + 2, w  -- schmaler Schieber, steht nur wenig ueber den Pfeil
        local ca, sa = math.cos(ang), math.sin(ang)
        local function P(u, v) return X(x + u * ca - v * sa), Y(y + u * sa + v * ca) end
        local ax, ay = P(-T, -L); local bx, by = P(T, -L); local cx, cy = P(T, L); local dx, dy = P(-T, L)
        setColor(col)
        if (math.abs(sa) < 0.01 or math.abs(ca) < 0.01) and lcd.drawFilledRectangle then
            -- waagrecht/senkrecht: als Rechteck mit ganzen Pixeln, genau mittig zur Linie und Pfeilspitze
            local x0 = math.floor(math.min(ax, bx, cx, dx) + 0.5)
            local x1 = math.floor(math.max(ax, bx, cx, dx) + 0.5)
            local y0 = math.floor(math.min(ay, by, cy, dy) + 0.5)
            local y1 = math.floor(math.max(ay, by, cy, dy) + 0.5)
            lcd.drawFilledRectangle(x0, y0, math.max(1, x1 - x0), math.max(1, y1 - y0))
        else
            -- schraeg (z. B. Bogen): geglaettete Schieber-Maske im passenden Winkel, sonst Dreiecke
            local mk = (S == 1) and sliderMask(w, ang) or nil
            if mk then
                lcd.drawMask(math.floor(X(x) + 0.5) - 6, math.floor(Y(y) + 0.5) - 6, mk)
            else
                tri(ax, ay, bx, by, cx, cy); tri(ax, ay, cx, cy, dx, dy)
            end
        end
    else
        setColor(col)
        filledCircle(x, y, dotR(el))
    end
end

local function drawShape(el, col, fill, noStart, noEnd)
    local t = el.t
    if t == "line" then
        setColor(col); thickLine(el.x1, el.y1, el.x2, el.y2, el.w or 1)
    elseif t == "arrow" then
        setColor(col); drawArrow(el, noStart, noEnd)
    elseif t == "arc" then
        setColor(col); drawArc(el, noStart, noEnd)
    elseif t == "circle" then
        if fill then setColor(fill); filledCircle(el.cx, el.cy, el.r) end
        setColor(col); ringCircle(el.cx, el.cy, el.r, el.w or 1)
    elseif t == "rect" then
        local x, y = math.floor(X(el.x) + 0.5), math.floor(Y(el.y) + 0.5)
        local w = math.floor((el.wd or 0) * S + 0.5)
        local h = math.floor((el.hd or 0) * S + 0.5)
        if fill then setColor(fill); lcd.drawFilledRectangle(x, y, w + 1, h + 1) end
        setColor(col)
        for k = 0, math.max(0, math.floor((el.w or 1) * S + 0.5) - 1) do
            lcd.drawRectangle(x + k, y + k, w + 1 - 2 * k, h + 1 - 2 * k)
        end
    end
end

local function isVector(el)
    if el.t == "text" then return el.dyn == true end
    return el.role == "needle"
end

-- Form zeichnen: erst als Maske versuchen, sonst selbst
local function shape(el, col, fill, noStart, noEnd)
    local m = el.m
    if noStart and el.ms then m = el.ms elseif noEnd and el.me then m = el.me end
    local okF = true
    if fill and el.mf then okF = drawM(el.mf, fill) end
    if okF and drawM(m, col) then return end
    drawShape(el, col, fill, noStart, noEnd)
end

local function text(widget, el, col, small)
    if not (small and el.si) and not el.dyn and el.m and drawM(el.m, col) then return end
    setColor(col); drawText(widget, el, textOf(widget, el), small)
end

-- Schriftgruppen (fg): alle Texte einer Gruppe bekommen dieselbe Schrift,
-- und zwar die kleinste, die fuer einen von ihnen noetig ist. So bleibt
-- die Schrift gleichmaessig, auch wenn ein Wort laenger ist.
local function updateFontGroups(widget)
    local key = tostring(widget.fm) .. ":" .. tostring(widget.txtVer or 0)
    if widget.fgKey == key then return end
    widget.fgKey = key
    widget.fgFont = {}
    local best = {}
    for _, el in ipairs(widget.tpl.el) do
        if el.t == "text" and el.fg then
            local txt = spaces(textOf(widget, el))
            if txt ~= "" then
                local fe = fontFor(widget, el, txt)
                if fe and (not best[el.fg] or fe.i < best[el.fg].i) then best[el.fg] = fe end
            end
        end
    end
    widget.fgFont = best
end

local function paintTemplate(widget, ww, wh)
    local tpl = widget.tpl
    S = math.min(1, ww / tpl.w, wh / tpl.h)
    -- Flaeche groesser als die Vorlage (z. B. Vorschau in "Bildschirm konfig."): mittig setzen
    OX = math.max(0, math.floor((ww - tpl.w * S) / 2))
    OY = math.max(0, math.floor((wh - tpl.h * S) / 2))
    curWidget = widget
    if not widget.fonts then measureFonts(widget) end
    local bmp = (S >= 0.999) and bgBitmap(widget) or false
    useImg = bmp and true or false
    if bmp then
        setColor(tpl.bg or BLACK)
        lcd.drawFilledRectangle(0, 0, ww, wh)
        lcd.drawBitmap(OX, OY, bmp)
    else
        setColor(tpl.bg or BLACK)
        lcd.drawFilledRectangle(0, 0, ww, wh)
    end
    updateFontGroups(widget)
    local st = widget.states or readStates(widget)
    local markers = {}
    for _, el in ipairs(tpl.el) do
        local col, fill = el.c or { 255, 255, 255 }, el.fill
        local c = el.ctl and tpl.ctl[el.ctl]
        if not c then
            if not useImg or isVector(el) then
                if el.t == "text" then setColor(col); drawText(widget, el, textOf(widget, el))
                else drawShape(el, col, fill) end
            end
        else
            local s = st[el.ctl]
            local kind = c.kind or "sw"
            local role = el.role or (el.t == "text" and "label" or "sym")
            local v, off = s.v, s.off
            -- abgeschaltet: alles bleibt sichtbar, aber komplett in Grau (dc = eigene Farbe, z. B. auf farbigem Grund)
            local dis = s.dis and not off
            local grey = dis and el.dc or DIM
            local gone = off or dis
            if role == "label" then
                if not off then text(widget, el, dis and grey or col) end
            elseif role == "pos" then
                if dis then
                    if not el.only then text(widget, el, grey, true) end
                elseif not off then
                    local p = el.pos or 0
                    local active
                    -- Stefan 2026-12-21: in der Mitte (+/- PROP_MID) ist kein Ende aktiv
                    if kind == "prop" then active = (p == 0) or (p < 0 and v < -PROP_MID) or (p > 0 and v > PROP_MID)
                    else active = (p == posOf(v)) end
                    if active or not el.only then
                        text(widget, el, active and (kind == "prop" and col or el.ac or ACTIVE) or el.ic or INACTIVE, not active)
                    end
                end
            elseif role == "press" then
                local pressed = v > 0
                local f
                if gone then f = pressed and DIM2 or grey else f = pressed and (fill or col) or el.ic or INACTIVE end
                if not drawM(el.mf, f) then setColor(f); filledCircle(el.cx, el.cy, el.r) end
                if not gone and pressed then
                    if not drawM(el.m, col) then setColor(col); ringCircle(el.cx, el.cy, el.r, el.w or 1) end
                end
            elseif role == "track" then
                local f = fracOf(kind, v)
                local noS, noE = false, false
                if kind == "prop" then
                    -- Schieber faehrt ueber die Spitze: sobald er sie erreicht, wird sie ausgeblendet
                    noS, noE = headCut(el, f)
                elseif not el.mi then
                    noS, noE = f <= 0.001, f >= 0.999
                end
                shape(el, gone and grey or col, nil, noS, noE)
                if not s.nosrc then
                    markers[#markers + 1] = { el = el, kind = kind, f = f, col = gone and DIM2 or (el.mc or col) }
                end
            elseif role == "needle" then
                local a = math.rad(fracOf("prop", v) * 270 - 135)
                local dx, dy = el.x2 - el.x1, el.y2 - el.y1
                -- Zeiger immer 1 px: Ethos glaettet Lua-Linien nicht, breite Schraegen sehen treppig aus
                local n = { t = "line", x1 = el.x1, y1 = el.y1, w = 1,
                    x2 = el.x1 + dx * math.cos(a) - dy * math.sin(a), y2 = el.y1 + dx * math.sin(a) + dy * math.cos(a) }
                drawShape(n, gone and grey or col)
            else
                local fl = fill
                if gone and fill and (fill[1] + fill[2] + fill[3]) > 0 then fl = grey end
                shape(el, gone and grey or col, fl)
            end
        end
    end
    for _, m in ipairs(markers) do
        local done = false
        if m.kind ~= "prop" and m.el.md then
            local x, y = trackPoint(m.el, m.f, m.kind)
            done = drawM(m.el.md, m.col, x, y)
        end
        if not done then drawMarker(m.el, m.kind, m.f, m.col) end
    end
end

-- ------------------------------------------------------------
-- Widget-Callbacks
-- ------------------------------------------------------------
local function create()
    return { id = nil, tplName = nil, tpl = nil, data = { txt = {}, fm = {}, inv = {}, off = {}, src = {}, var = {} },
             src = {}, fm = 0, fmNames = {}, editVar = 0, states = nil, stateKey = "", configured = false }
end

local function paint(widget)
    local w, h = lcd.getWindowSize()
    widget.ww, widget.wh = w, h  -- fuer die Formatwahl im Konfig-Menue
    if widget.tpl then
        paintTemplate(widget, w, h)
        return
    end
    lcd.color(lcd.RGB(40, 40, 40))
    lcd.drawFilledRectangle(0, 0, w, h)
    lcd.color(lcd.RGB(200, 200, 200))
    lcd.font(FONT_S)
    local _, th = lcd.getTextSize("A")
    lcd.drawText(w / 2, h / 2 - th * 1.5, tr("name") .. ": " .. tr("noTpl"), CENTERED)
    lcd.drawText(w / 2, h / 2 - th * 0.5, string.format("%d x %d px", w, h), CENTERED)
    lcd.drawText(w / 2, h / 2 + th * 0.5, tr("hintCfg"), CENTERED)
end

-- Neues Widget ohne Vorlage: passt genau eine Vorlage zur Widget-Groesse, wird sie
-- automatisch genommen (z. B. Unten 592x100, XE-Top 320x240). Bei mehreren (Panel
-- links/rechts, Knueppel normal/gespiegelt) waehlt man einmal im Konfig-Menue.
local autoPick
local function wakeup(widget)
    if widget.needDirty then   -- neue Kennung aus read(): Modell erst jetzt zum Speichern vormerken
        widget.needDirty = nil
        pcall(function() model.dirty() end)
    end
    if not widget.tpl then
        if not widget.autoTried and widget.ww and not widget.id and (widget.tplName or "") == "" then
            widget.autoTried = true
            autoPick(widget)
        end
        return
    end
    local fm = currentFm(widget)
    local av = activeVariant(widget, fm)
    widget.av = av   -- vor readStates: "ohne Funktion" haengt von den Texten der Variante ab
    local st = readStates(widget)
    local parts = { tostring(fm), tostring(av) }
    for i, s in ipairs(st) do parts[#parts + 1] = s.v .. (s.off and "o" or "") .. (s.dis and "d" or "") end
    local key = table.concat(parts, ",")
    if key ~= widget.stateKey then
        widget.stateKey = key
        widget.states = st
        widget.fm = fm
        widget.av = av
        lcd.invalidate()
    end
end

local function changed(widget)
    widget.configured = true
    widget.txtVer = (widget.txtVer or 0) + 1
    saveData(widget)
    widget.stateKey = ""
end

-- Bezeichnung einer Textzeile im Konfig-Menue
local function rowLabel(el)
    if el.role == "pos" then
        return (el.pos or 0) < 0 and tr("posUp") or ((el.pos or 0) > 0 and tr("posDown") or tr("posMid"))
    end
    return tr("label")
end

-- Groesse jeder Vorlage (einmal gelesen, dann gemerkt)
local tplInfo = {}
local function templateSize(name)
    local i = tplInfo[name]
    if i == nil then
        -- nur den Kopf lesen (w=..., h=... steht in den ersten Zeilen), nicht die ganze Vorlage laden
        i = false
        pcall(function()
            local f = io.open(TPL_DIR .. name .. ".lua", "r")
            if f then
                local head = f:read(600) or ""
                f:close()
                local w, h = head:match("[^%w]w=(%d+),%s*h=(%d+)")
                if w then i = { w = tonumber(w), h = tonumber(h) } end
            end
        end)
        if not i then
            local t = loadTable(TPL_DIR .. name .. ".lua")
            i = t and { w = t.w or 0, h = t.h or 0 } or false
        end
        tplInfo[name] = i
    end
    return i
end

local function fitsSize(i, ww, wh)
    return i.w <= ww + 4 and i.h <= wh + 4 and i.w >= ww - 8 and i.h >= wh - 8
end

autoPick = function(widget)
    local hit
    for _, n in ipairs(listTemplates()) do
        local i = templateSize(n)
        if i and fitsSize(i, widget.ww or 0, widget.wh or 0) then
            if hit then return false end
            hit = n
        end
    end
    if not hit then return false end
    widget.tplName = hit
    widget.id = newId(widget)
    loadTemplate(widget)
    if not widget.tpl then widget.tplName = nil; widget.id = nil; return false end
    changed(widget)
    pcall(function() model.dirty() end)
    lcd.invalidate()
    return true
end

local function configure(widget)
    -- 1. Format (Groesse): alle Vorlagen einer Groesse gehoeren zusammen.
    --    Das Format, das genau auf die Widget-Flaeche passt, steht oben.
    local all = listTemplates()
    local fmts, byFmt = {}, {}
    for _, n in ipairs(all) do
        local i = templateSize(n)
        if i then
            local key = i.w .. "x" .. i.h
            if not byFmt[key] then byFmt[key] = {}; fmts[#fmts + 1] = { key = key, w = i.w, h = i.h } end
            table.insert(byFmt[key], n)
        end
    end
    local ww, wh = widget.ww or 0, widget.wh or 0
    local function fits(f) return fitsSize(f, ww, wh) end
    -- Stefan 2026-12-21: nach Namen sortiert (XE bei XE, Xlite bei Xlite); passendes ist vorausgewaehlt
    local function fname(f) return FMT_NAMES[f.key] or f.key end
    table.sort(fmts, function(a, b) return fname(a):lower() < fname(b):lower() end)
    if not widget.fmtSel then
        local cur = widget.tplName and templateSize(widget.tplName)
        local fit
        for _, f in ipairs(fmts) do if fits(f) then fit = f; break end end
        widget.fmtSel = cur and (cur.w .. "x" .. cur.h) or (fit and fit.key) or (fmts[1] and fmts[1].key)
    end
    if #fmts > 1 then
        local fc = {}
        for i, f in ipairs(fmts) do
            fc[#fc + 1] = { fname(f) .. (fits(f) and (" (" .. tr("fits") .. ")") or ""), i }
        end
        local lf = form.addLine(tr("format"))
        form.addChoiceField(lf, nil, fc, function()
            for i, f in ipairs(fmts) do if f.key == widget.fmtSel then return i end end
            return 0
        end, function(v)
            widget.fmtSel = fmts[v] and fmts[v].key
            form.clear()
            configure(widget)
        end)
    end

    -- 2. Vorlage in diesem Format (nur eine: ohne Auswahl, wird direkt genommen)
    local names = byFmt[widget.fmtSel or ""] or {}
    local function selectTpl(n)
        widget.tplName = n
        if not widget.id then widget.id = newId(widget) end
        loadTemplate(widget)
        changed(widget)
        pcall(function() model.dirty() end)
    end
    if #names == 1 and widget.tplName ~= names[1] then selectTpl(names[1]) end
    local okL, loc = pcall(system.getLocale)
    local labels = (okL and TPL_LABELS[loc]) or TPL_LABELS.en
    local choices = {}
    for i, n in ipairs(names) do choices[#choices + 1] = { labels[n] or n, i } end
    if #choices == 0 then
        form.addStaticText(form.addLine(tr("template")), nil, tr("noFiles") .. " " .. TPL_DIR)
    elseif #choices > 1 then
        local line = form.addLine(tr("template"))
        form.addChoiceField(line, nil, choices, function()
            for i, n in ipairs(names) do if n == widget.tplName then return i end end
            return 0
        end, function(v)
            widget.tplName = names[v]
            if not widget.id then widget.id = newId(widget) end
            loadTemplate(widget)
            changed(widget)
            pcall(function() model.dirty() end)
            form.clear()
            configure(widget)
        end)
    end
    local tpl = widget.tpl
    if not tpl then return end

    -- Texte fuer: Standard oder eine Variante (wie Regeln im BmpPro)
    widget.data.var = widget.data.var or {}
    local vars = widget.data.var
    if widget.editVar > #vars then widget.editVar = 0 end
    currentFm(widget)   -- aktive Flugphase gleich in die Liste aufnehmen
    local function rebuild() form.clear(); configure(widget) end
    local function saveVars() changed(widget); pcall(function() model.dirty() end) end
    local function fmName(idx) return widget.fmNames[idx] or ("FM" .. idx) end
    -- kurze Beschreibung, wann eine Variante gilt
    local function condText(v)
        local parts = {}
        if v.all == false then
            local ph = {}
            for idx, on in pairs(v.ph or {}) do if on then ph[#ph + 1] = idx end end
            table.sort(ph)
            local names = {}
            for _, idx in ipairs(ph) do names[#names + 1] = fmName(idx) end
            parts[#parts + 1] = #names > 0 and table.concat(names, "/") or tr("noFm")
        end
        if type(v.sw) == "table" then
            local s, nm = varSwitch(widget, v), nil
            if s then pcall(function() nm = s:name() end) end
            parts[#parts + 1] = (type(nm) == "string" and nm ~= "") and nm or tr("switch")
        end
        if #parts == 0 then return tr("always") end
        return table.concat(parts, " + ")
    end
    local function slotList(line, widths)
        local ok, raw = pcall(function() return form.getFieldSlots(line, widths) end)
        if not ok or type(raw) ~= "table" then return {} end
        local base = (raw[0] ~= nil) and 0 or 1
        local out = {}
        for i = 1, #widths do out[i] = raw[base + i - 1] end
        return out
    end
    local function vName(i) local v = vars[i]; return (v.n and v.n ~= "") and v.n or (tr("variant") .. " " .. i) end

    -- 1. Varianten-Liste: Standard + jede Variante als eigene Zeile
    form.addLine("== " .. tr("variants") .. " ==")
    local function editBtn(line, slot, i)
        form.addButton(line, slot, { text = tr("edit"), press = function()
            widget.editVar = i; rebuild(); return true
        end })
    end
    local l0 = form.addLine((widget.editVar == 0 and "> " or "") .. tr("default"))
    local s0 = slotList(l0, { 150 })
    editBtn(l0, s0[1], 0)
    for i, v in ipairs(vars) do
        local lbl = (widget.editVar == i and "> " or "") .. i .. ". " .. vName(i) .. " (" .. condText(v) .. ")" .. (widget.av == i and " *" or "")
        local li = form.addLine(lbl)
        local sl = slotList(li, { 150, 40, 40, 40 })
        editBtn(li, sl[1], i)
        form.addButton(li, sl[2], { text = "^", press = function()
            if i > 1 then
                vars[i], vars[i - 1] = vars[i - 1], vars[i]
                if widget.editVar == i then widget.editVar = i - 1 elseif widget.editVar == i - 1 then widget.editVar = i end
                saveVars(); rebuild()
            end
            return true
        end })
        form.addButton(li, sl[3], { text = "v", press = function()
            if i < #vars then
                vars[i], vars[i + 1] = vars[i + 1], vars[i]
                if widget.editVar == i then widget.editVar = i + 1 elseif widget.editVar == i + 1 then widget.editVar = i end
                saveVars(); rebuild()
            end
            return true
        end })
        form.addButton(li, sl[4], { text = "X", press = function()
            local function doDel()
                table.remove(vars, i)
                if widget.editVar == i then widget.editVar = 0 elseif widget.editVar > i then widget.editVar = widget.editVar - 1 end
                saveVars(); rebuild()
            end
            local ok = pcall(function()
                form.openDialog({ title = tr("del"), message = tr("delQ") .. " (" .. vName(i) .. ")", width = 400,
                    buttons = { { label = "OK", action = function() doDel(); return true end },
                                { label = tr("cancel"), action = function() return true end } } })
            end)
            if not ok then doDel() end
            return true
        end })
    end
    form.addButton(form.addLine(""), nil, { text = tr("addVar"), press = function()
        vars[#vars + 1] = { n = tr("variant") .. " " .. (#vars + 1), all = true, ph = {}, t = {} }
        widget.editVar = #vars
        saveVars()
        rebuild()
        return true
    end })

    -- 2. Bedingungen der gewaehlten Variante
    local var = widget.editVar > 0 and vars[widget.editVar] or nil
    local editName = var and vName(widget.editVar) or tr("default")
    if var then
        form.addLine("== " .. tr("variant") .. " " .. widget.editVar .. ": " .. editName .. " ==")
        form.addTextField(form.addLine(tr("varName")), nil, function() return var.n or "" end, function(v)
            var.n = v; saveVars()
        end)
        form.addBooleanField(form.addLine(tr("allPh")), nil, function() return var.all ~= false end, function(v)
            var.all = v; saveVars(); rebuild()
        end)
        if var.all == false then
            local seen = {}
            for idx, n in pairs(widget.fmNames) do seen[idx] = n end
            for idx in pairs(var.ph or {}) do if not seen[idx] then seen[idx] = "FM" .. idx end end
            local idxs = {}
            for idx in pairs(seen) do idxs[#idxs + 1] = idx end
            table.sort(idxs)
            for _, idx in ipairs(idxs) do
                form.addBooleanField(form.addLine("   " .. seen[idx]), nil, function() return (var.ph or {})[idx] == true end, function(v)
                    var.ph = var.ph or {}
                    var.ph[idx] = v or nil
                    saveVars()
                end)
            end
        end
        form.addSwitchField(form.addLine(tr("actBy")), nil, function() return varSwitch(widget, var) end, function(v)
            var.sw = sourceToTable(v) or nil
            if widget.swCache then widget.swCache[var] = v or false end
            saveVars()
        end)
    end

    -- 3. Texte der gewaehlten Variante (bzw. Standard)
    form.addLine("== " .. tr("textsOf") .. " " .. editName .. " ==")
    if var then form.addLine(tr("textsHint")) end

    local function textField(parent, el)
        local label = rowLabel(el)
        if var then
            local base = widget.data.txt[el.key]
            if base == nil then base = el.s or "" end
            label = label .. " (" .. tr("default") .. ": " .. (base ~= "" and base or "leer") .. ")"
        end
        local l = parent:addLine(label)
        form.addTextField(l, nil, function()
            if var then
                local t = (var.t or {})[el.key]
                if t == nil then return STD_MARK end
                return t
            end
            local t = widget.data.txt[el.key]
            if t == nil then t = el.s or "" end
            return t
        end, function(v)
            if var then
                var.t = var.t or {}
                local l = (v or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
                if l == STD_MARK:lower() or l == "standard" or l == "(std)" then var.t[el.key] = nil else var.t[el.key] = v end
            else
                widget.data.txt[el.key] = v
            end
            changed(widget)
        end)
    end

    -- je Geber ein aufklappbarer Bereich: erst alle Schalter, dann Taster, dann Proportionale
    local order = {}
    for i = 1, #tpl.ctl do order[i] = i end
    local rank = { sw = 1, ta = 2, prop = 3 }
    table.sort(order, function(a, b)
        local ra, rb = rank[tpl.ctl[a].kind or "sw"] or 4, rank[tpl.ctl[b].kind or "sw"] or 4
        if ra ~= rb then return ra < rb end
        return a < b
    end)
    for _, i in ipairs(order) do
        local c = tpl.ctl[i]
        local title = c.name
        if type(c.src) == "string" and c.src ~= "" then title = title .. " (" .. c.src:match("([^|]+)$") .. ")" end
        local ok, panel = pcall(form.addExpansionPanel, title)
        if ok and panel then
            pcall(function() panel:open(false) end)
            local lbl = tr("source")
            if type(c.src) == "string" and c.src ~= "" then lbl = lbl .. " (" .. tr("fromTpl") .. ": " .. c.src:match("([^|]+)$") .. ")" end
            local l1 = panel:addLine(lbl)
            form.addSourceField(l1, nil, function() return srcOf(widget, c) end, function(v)
                widget.src[c.name] = v
                changed(widget)
            end)
            form.addSwitchField(panel:addLine(tr("actBy")), nil, function()
                return actSwitch(widget, c.name) or alwaysOn()
            end, function(v)
                setActSwitch(widget, c.name, v)
                changed(widget)
            end)
            for _, el in ipairs(tpl.el) do
                if el.ctl == i and el.key then textField(panel, el) end
            end
        end
    end

    -- Texte ohne Geber (z. B. Ueberschriften pro Modell)
    local others = {}
    for _, el in ipairs(tpl.el) do if not el.ctl and el.key then others[#others + 1] = el end end
    if #others > 0 then
        local ok, panel = pcall(form.addExpansionPanel, tr("otherTexts"))
        if ok and panel then
            pcall(function() panel:open(false) end)
            for _, el in ipairs(others) do textField(panel, el) end
        end
    end

    local ok, info = pcall(form.addExpansionPanel, tr("info"))
    if ok and info then
        pcall(function() info:open(false) end)
        form.addStaticText(info:addLine(tr("version")), nil, VERSION)
        form.addStaticText(info:addLine(tr("dataFile")), nil, widget.id and dataPath(widget):gsub("^/scripts/", "") or "-")
        form.addButton(info:addLine(tr("help")), nil, { text = "?", press = function()
            local w = 400
            local okW, ww = pcall(function() return (lcd.getWindowSize()) end)
            if okW and type(ww) == "number" and ww > 0 then w = math.floor(ww * 0.9) end
            return form.openDialog({ title = tr("name") .. " - " .. tr("help"), message = tr("helpText"), width = w,
                buttons = { { label = "OK", action = function() return true end } },
                options = TEXT_LEFT, closeWhenClickOutside = true })
        end })
    end
end

-- storage: genau zwei Werte, immer in derselben Reihenfolge
local function read(widget)
    local id = storage.read("id")
    local tpl = storage.read("tpl")
    if type(id) == "string" and id ~= "" then widget.id = id end
    if type(tpl) == "string" and tpl ~= "" then widget.tplName = tpl end
    widget.configured = widget.id ~= nil
    loadTemplate(widget)
    loadData(widget)
    return true
end

local function write(widget)
    -- Immer genau zwei Werte, nie nil. write() ohne vorheriges read() kommt
    -- nur bei einem frisch eingefuegten Widget vor; dann gibt es noch nichts.
    storage.write("id", widget.id or "")
    storage.write("tpl", widget.tplName or "")
    return true
end

local function init()
    system.registerWidget({
        key = "livebld", name = tr("name"), create = create, paint = paint, wakeup = wakeup,
        configure = configure, read = read, write = write, title = false,
    })
end

return { init = init }
