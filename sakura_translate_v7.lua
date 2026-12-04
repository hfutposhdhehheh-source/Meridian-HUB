--[[
    SAKURA TRANSLATE v7.0  |  ฮับแปลภาษาในเกม Roblox สไตล์ซากุระ (ธีมเปลี่ยนได้)
    ----------------------------------------------------------------------
    สแกนลึก : TextLabel/TextButton/TextBox/ProximityPrompt/Dialog/Tool/Message, nil, gethui, CoreGui
    แปลโหด  : batch + worker หลายตัว, Google/Lingva/MyMemory สำรองกัน, RichText + ตัวเลข + SAFE MODE
    ฟีเจอร์  : ตอบแชทเป็นภาษาอื่น, แปลแชท, Inspector, แตะดูคำแปล, ไฮไลต์, ประวัติค้นหา, พจนานุกรม +
              แพ็กเกม + คำศัพท์สำเร็จรูป, นำเข้า/ส่งออก/โค้ดสำรอง, 6 ธีม, LITE/OFFLINE, อัปเดตตัวเอง
    ใช้งาน   : กด START ปุ่มเดียว หรือเปิด AUTO MODE  (RightShift = ซ่อน/แสดงหน้าต่าง)
]]

local env = (getgenv and getgenv()) or _G
if env.__TRANSLATE_HUB_CLEANUP then
    pcall(env.__TRANSLATE_HUB_CLEANUP)
end

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local VERSION = "7.0"
local GUI_NAME = "SakuraTranslate"
-- ตั้งค่าฮับ (แก้ตรงนี้ที่เดียวก่อนปล่อยแจก)
local HUB = {
    name = "Sakura Translate",
    updateUrl = "", -- ลิงก์ raw (https) ของไฟล์สคริปต์หลักบน GitHub ของคุณ
    discord = "",   -- ลิงก์เชิญดิสคอส
    signature = "SAKURA TRANSLATE", -- ไฟล์อัปเดตต้องมีข้อความนี้ ไม่งั้นไม่ติดตั้ง
}
local SAVE_FILE = "TranslateHub.json" -- ไฟล์เก่า (อ่านอย่างเดียว)
local SETTINGS_FILE = "TranslateHub_settings.json"
local GAME_FILE = "TranslateHub_" .. tostring(game.PlaceId) .. ".json"
local MAX_LEN = 450

local alive = true
local conns = {}
local function track(c)
    conns[#conns + 1] = c
    return c
end

-- ============================================================
--  ตัวเลือก
-- ============================================================
local LANGS = {
    { "th", "ไทย" }, { "en", "English" }, { "ja", "ญี่ปุ่น" }, { "ko", "เกาหลี" }, { "zh-CN", "จีน (ตัวย่อ)" },
    { "zh-TW", "จีน (ตัวเต็ม)" }, { "vi", "เวียดนาม" }, { "id", "อินโดนีเซีย" }, { "ms", "มาเลย์" },
    { "tl", "ฟิลิปปินส์" }, { "es", "สเปน" }, { "pt", "โปรตุเกส" }, { "fr", "ฝรั่งเศส" }, { "de", "เยอรมัน" },
    { "ru", "รัสเซีย" }, { "ar", "อาหรับ" }, { "hi", "ฮินดี" }, { "tr", "ตุรกี" },
}
local ENGINES = { { "auto", "อัตโนมัติ" }, { "google", "Google" }, { "lingva", "Lingva" }, { "mymemory", "MyMemory" } }
local SPEEDS = { { 4, "ปกติ" }, { 8, "เร็ว" }, { 14, "โหด" } }
local DISPLAYS = { "แทนที่", "แปล (ต้นฉบับ)" }
local SCALES = { 0.85, 1, 1.15 }

local State = {
    langIdx = 1, engineIdx = 1, speedIdx = 2, scaleIdx = 2, display = 1,
    world = true, external = true, deep = true, fontFix = false, chat = true, autoFit = true, builtin = true,
    autoUpdate = false, inspect = false, updateUrl = "",
    theme = 1, replyIdx = 2, lite = false, safe = true, offline = false, highlight = false, tapTr = false,
    seenVersion = "", mmChars = 0, mmDay = "",
    mmEmail = "", prot = {}, autoLite = true, autoPref = false, bootAuto = false,
    auto = false, applied = false,
    running = false, scanning = false, applying = false, cancel = false,
    progDone = 0, progTotal = 0,
    dirtyApply = false, dirtySave = false, sawBad = false, downMsg = false,
}

-- ระบบเสริมของฮับ (รวมไว้ในตารางเดียว เพื่อไม่ให้ตัวแปร local ของไฟล์ล้นขีดจำกัด)
local PRO = {
    prot = {},
    eng = { google = { ok = 0, fail = 0, ms = 0 }, lingva = { ok = 0, fail = 0, ms = 0 }, mymemory = { ok = 0, fail = 0, ms = 0 } },
    stat = {},
    replyCache = {},
    stop = {},
}
function PRO.record(name, ok, dt)
    local st = PRO.eng[name]
    if not st then return end
    if ok then
        st.ok = st.ok + 1
        st.ms = st.ms + dt
    else
        st.fail = st.fail + 1
    end
end

local function langCode() return LANGS[State.langIdx][1] end

-- ============================================================
--  บันทึก / โหลด
-- ============================================================
local cache = {}     -- lang -> { key -> translation }
local glossary = {}  -- lang -> { lowerkey -> translation }
local canFS = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

local function indexOfCode(list, code, default)
    for i, v in ipairs(list) do
        if v[1] == code then return i end
    end
    return default
end

local BOOLS = { "world", "external", "deep", "fontFix", "chat", "autoFit", "builtin", "autoUpdate", "lite", "safe", "autoLite" }

local function readJson(path)
    if not canFS then return nil end
    local ok, data = pcall(function()
        if isfile(path) then return HttpService:JSONDecode(readfile(path)) end
    end)
    if ok and type(data) == "table" then return data end
    return nil
end

local function deepMerge(src, dst)
    if type(src) ~= "table" then return end
    for l, t in pairs(src) do
        if type(t) == "table" then
            if type(dst[l]) ~= "table" then dst[l] = {} end
            for k, v in pairs(t) do dst[l][k] = v end
        end
    end
end

local function loadSave()
    if not canFS then return end
    local legacy = readJson(SAVE_FILE)
    local base = readJson(SETTINGS_FILE) or legacy
    if base then
        State.langIdx = indexOfCode(LANGS, base.lang, 1)
        State.replyIdx = indexOfCode(LANGS, base.replyLang, 2)
        State.engineIdx = indexOfCode(ENGINES, base.engine, 1)
        if type(base.speed) == "number" and SPEEDS[base.speed] then State.speedIdx = base.speed end
        if type(base.scale) == "number" and SCALES[base.scale] then State.scaleIdx = base.scale end
        if type(base.display) == "number" and DISPLAYS[base.display] then State.display = base.display end
        if type(base.theme) == "number" and base.theme >= 1 and base.theme <= 6 then State.theme = math.floor(base.theme) end
        for _, k in ipairs(BOOLS) do
            if type(base[k]) == "boolean" then State[k] = base[k] end
        end
        if type(base.updateUrl) == "string" then State.updateUrl = base.updateUrl end
        if type(base.seenVersion) == "string" then State.seenVersion = base.seenVersion end
        if type(base.mmChars) == "number" and type(base.mmDay) == "string" then
            State.mmChars, State.mmDay = base.mmChars, base.mmDay
        end
        if type(base.mmEmail) == "string" then State.mmEmail = base.mmEmail end
        if type(base.prot) == "table" then
            local list = {}
            for _, v in ipairs(base.prot) do
                if type(v) == "string" and #v >= 2 and #v <= 40 then list[#list + 1] = v:lower() end
            end
            State.prot = list
        end
    end
    local gd = readJson(GAME_FILE) or legacy
    if gd then
        deepMerge(gd.cache, cache)
        deepMerge(gd.glossary, glossary)
        if type(gd.opts) == "table" then
            for _, k in ipairs({ "world", "external", "deep" }) do
                if type(gd.opts[k]) == "boolean" then State[k] = gd.opts[k] end
            end
            if gd.opts.auto == true then State.bootAuto, State.autoPref = true, true end
        end
    end
end

local function save()
    if not canFS then return end
    pcall(function()
        writefile(SETTINGS_FILE, HttpService:JSONEncode({
            lang = langCode(), replyLang = LANGS[State.replyIdx][1], engine = ENGINES[State.engineIdx][1],
            speed = State.speedIdx, scale = State.scaleIdx, display = State.display, theme = State.theme,
            world = State.world, external = State.external, deep = State.deep, fontFix = State.fontFix,
            chat = State.chat, autoFit = State.autoFit, builtin = State.builtin, autoUpdate = State.autoUpdate,
            lite = State.lite and not State.liteAuto, safe = State.safe, updateUrl = State.updateUrl, seenVersion = State.seenVersion,
            mmChars = State.mmChars, mmDay = State.mmDay, mmEmail = State.mmEmail, prot = State.prot,
            autoLite = State.autoLite,
        }))
        writefile(GAME_FILE, HttpService:JSONEncode({ cache = cache, glossary = glossary, opts = {
            world = State.world, external = State.external, deep = State.deep, auto = State.autoPref } }))
    end)
    State.dirtySave = false
end

local function cacheFor()
    local l = langCode()
    if not cache[l] then cache[l] = {} end
    return cache[l]
end

local function glossFor()
    local l = langCode()
    if not glossary[l] then glossary[l] = {} end
    return glossary[l]
end

loadSave()

-- ============================================================
--  ข้อความ / key / template (ตัวเลขและแท็ก RichText เป็น {n})
-- ============================================================
local PROPS = {
    TextLabel = { "Text" }, TextButton = { "Text" },
    TextBox = { "PlaceholderText" }, ProximityPrompt = { "ActionText", "ObjectText" },
    Dialog = { "InitialPrompt" }, DialogChoice = { "UserDialog", "ResponseDialog" },
    Tool = { "ToolTip" }, Message = { "Text" }, Hint = { "Text" },
}

local entries, order = {}, {}
local seen = setmetatable({}, { __mode = "k" }) -- obj -> { slots = { prop -> slot }, keepNil, origFace }
local uiGui
local setStatus, refreshUi, externalRoots
local hook, replaceSlot, touchSlot, touch
local fitQueue = {}

local function trim(s)
    return (tostring(s):match("^%s*(.-)%s*$"))
end

do
    local function words(str)
        local set = {}
        for w in str:gmatch("%a+") do set[w] = true end
        return set
    end
    PRO.stop = {
        es = words("el los las una para con por del pero como muy tu su"),
        fr = words("le les des une pour avec dans est pas vous nous sur que mon ton"),
        pt = words("os as uma para com dos das que mais muito seu sua"),
        de = words("der die das und ist nicht ein eine mit zu auf den"),
        id = words("yang dan di ke dari untuk dengan ini itu tidak saya kamu anda"),
        ms = words("yang dan di ke dari untuk dengan ini itu tidak saya awak anda"),
        tl = words("ang ng sa mga at ay ko mo na hindi ito po"),
        tr = words("ve bir bu ile daha ben sen var yok"),
    }
end
local function alreadyTarget(t)
    local l = langCode()
    if l == "th" then return t:find("\224[\184\185][\128-\191]") ~= nil end
    if l == "ja" then return t:find("[\227-\233]") ~= nil end
    if l == "zh-CN" or l == "zh-TW" then return t:find("[\228-\233]") ~= nil end
    if l == "ko" then return t:find("[\234-\237]") ~= nil end
    if l == "ru" then return t:find("[\208\209]") ~= nil end
    if l == "ar" then return t:find("[\216-\219]") ~= nil end
    if l == "hi" then return t:find("\224[\164\165]") ~= nil end
    if l == "en" then return not t:find("[\128-\255]") end
    local set = PRO.stop[l]
    if set then
        local words, hits = 0, 0
        for w in t:lower():gmatch("%a+") do
            words = words + 1
            if set[w] then hits = hits + 1 end
        end
        return hits >= 2 and hits * 3 >= words
    end
    return false
end

local function hasLetters(s)
    return s:find("[%a\195-\211\216-\219\224\227-\237]") ~= nil
end

local function eligible(t)
    if t == "" or #t < 2 or #t > MAX_LEN then return false end
    if t:find("_") or t:find("@") or t:find("^https?://") then return false end
    if alreadyTarget(t) then return false end
    if t == LocalPlayer.Name or t == LocalPlayer.DisplayName then return false end
    if Players:FindFirstChild(t) then return false end
    return true
end

function PRO.rebuild()
    local list = {}
    for _, v in ipairs(State.prot) do list[#list + 1] = v end
    table.sort(list, function(a, b) return #a > #b end)
    PRO.prot = list
end
PRO.rebuild()
function PRO.hasProt(t)
    if #PRO.prot == 0 then return false end
    local lt = t:lower()
    for _, term in ipairs(PRO.prot) do
        if lt:find(term, 1, true) then return true end
    end
    return false
end

local function tokenize(t)
    local out, vals, n, i, len = {}, {}, 0, 1, #t
    local lt = t:lower()
    while i <= len do
        local c = t:sub(i, i)
        local handled = false
        if c == "<" then
            local j = t:find(">", i, true)
            if j and j - i <= 160 and t:sub(i, j):find("^<%/?%a") then
                n = n + 1
                vals[n] = t:sub(i, j)
                out[#out + 1] = "{" .. n .. "}"
                i = j + 1
                handled = true
            end
        elseif c:find("%d") then
            local num = t:match("^%d[%d,%.]*", i)
            local trail = num:match("[,%.]+$") or ""
            n = n + 1
            vals[n] = num:sub(1, #num - #trail)
            out[#out + 1] = "{" .. n .. "}" .. trail
            i = i + #num
            handled = true
        elseif #PRO.prot > 0 and c:find("%a") and not (i > 1 and t:sub(i - 1, i - 1):find("%w")) then
            for _, term in ipairs(PRO.prot) do
                local l = #term
                if lt:sub(i, i + l - 1) == term and not t:sub(i + l, i + l):find("%w") then
                    n = n + 1
                    vals[n] = t:sub(i, i + l - 1)
                    out[#out + 1] = "{" .. n .. "}"
                    i = i + l
                    handled = true
                    break
                end
            end
        end
        if not handled then
            out[#out + 1] = c
            i = i + 1
        end
    end
    return table.concat(out), vals, n
end

-- คืน key (template), vals (ค่าที่ถูกแทนที่), จำนวน marker, ข้อความ trim
local function makeKey(text)
    local t = trim(text)
    if not eligible(t) then return nil end
    local tpl, vals, n = t, {}, 0
    if t:find("[<%d]") or PRO.hasProt(t) then tpl, vals, n = tokenize(t) end
    local stripped = tpl
    if n > 0 then stripped = tpl:gsub("{%d+}", "") end
    if not hasLetters(stripped) then return nil end
    if State.safe and n > 0 then
        local rest = stripped:gsub("[%s%p%d]", "")
        if #rest <= 2 then return nil end -- เช่น 1.2M, x2, 5K, 30s
    end
    return tpl, vals, n, t
end

local function entryFor(text, create)
    local key, vals, n, t = makeKey(text)
    if not key then return nil end
    local isTpl = n > 0
    local e = entries[key]
    if e and e.bad then
        key = "=" .. t
        isTpl, n = false, 0
        e = entries[key]
    end
    if not e and create then
        e = {
            key = key, src = isTpl and key or t, isTpl = isTpl, nmark = n,
            tries = 0, nextTry = 0, bad = false, dead = false,
        }
        entries[key] = e
        order[#order + 1] = key
    end
    return e, vals
end

local BUILTIN_TH = {
    ["shop"] = "ร้านค้า", ["shops"] = "ร้านค้า", ["store"] = "ร้านค้า", ["quest"] = "ภารกิจ", ["quests"] = "ภารกิจ",
    ["mission"] = "ภารกิจ", ["missions"] = "ภารกิจ", ["inventory"] = "กระเป๋า", ["backpack"] = "กระเป๋า",
    ["trade"] = "แลกเปลี่ยน", ["trading"] = "แลกเปลี่ยน", ["settings"] = "ตั้งค่า", ["setting"] = "ตั้งค่า",
    ["options"] = "ตัวเลือก", ["play"] = "เล่น", ["start"] = "เริ่ม", ["buy"] = "ซื้อ", ["buy now"] = "ซื้อเลย",
    ["sell"] = "ขาย", ["sell all"] = "ขายทั้งหมด", ["equip"] = "สวมใส่", ["equipped"] = "สวมใส่อยู่",
    ["unequip"] = "ถอด", ["upgrade"] = "อัปเกรด", ["upgrades"] = "อัปเกรด", ["rebirth"] = "เกิดใหม่",
    ["rebirths"] = "เกิดใหม่", ["pet"] = "สัตว์เลี้ยง", ["pets"] = "สัตว์เลี้ยง", ["egg"] = "ไข่", ["eggs"] = "ไข่",
    ["hatch"] = "ฟักไข่", ["coin"] = "เหรียญ", ["coins"] = "เหรียญ", ["gem"] = "เพชร", ["gems"] = "เพชร",
    ["cash"] = "เงิน", ["money"] = "เงิน", ["level"] = "เลเวล", ["levels"] = "เลเวล", ["reward"] = "รางวัล",
    ["rewards"] = "รางวัล", ["daily reward"] = "รางวัลรายวัน", ["daily rewards"] = "รางวัลรายวัน",
    ["claim"] = "รับ", ["claim all"] = "รับทั้งหมด", ["close"] = "ปิด", ["back"] = "กลับ", ["next"] = "ถัดไป",
    ["yes"] = "ใช่", ["no"] = "ไม่", ["confirm"] = "ยืนยัน", ["cancel"] = "ยกเลิก", ["ok"] = "ตกลง",
    ["teleport"] = "วาร์ป", ["teleports"] = "วาร์ป", ["spawn"] = "จุดเกิด", ["code"] = "โค้ด", ["codes"] = "โค้ด",
    ["redeem"] = "แลกโค้ด", ["friends"] = "เพื่อน", ["join"] = "เข้าร่วม", ["leave"] = "ออก", ["music"] = "เพลง",
    ["sound"] = "เสียง", ["sounds"] = "เสียง", ["graphics"] = "กราฟิก", ["boost"] = "บูสต์", ["boosts"] = "บูสต์",
    ["gamepass"] = "เกมพาส", ["gamepasses"] = "เกมพาส", ["vip"] = "วีไอพี", ["free"] = "ฟรี", ["locked"] = "ล็อก",
    ["unlock"] = "ปลดล็อก", ["unlocked"] = "ปลดล็อกแล้ว", ["stats"] = "สถิติ", ["leaderboard"] = "อันดับ",
    ["weapon"] = "อาวุธ", ["weapons"] = "อาวุธ", ["skill"] = "สกิล", ["skills"] = "สกิล", ["map"] = "แผนที่",
    ["home"] = "บ้าน", ["car"] = "รถ", ["cars"] = "รถ", ["garage"] = "โรงรถ", ["speed"] = "ความเร็ว",
    ["power"] = "พลัง", ["damage"] = "ดาเมจ", ["health"] = "เลือด", ["wins"] = "ชัยชนะ", ["kills"] = "สังหาร",
    ["deaths"] = "ตาย", ["rank"] = "แรงค์", ["auto"] = "อัตโนมัติ", ["on"] = "เปิด", ["off"] = "ปิด",
    ["max"] = "สูงสุด", ["select"] = "เลือก", ["collect"] = "เก็บ", ["open"] = "เปิด", ["craft"] = "คราฟต์",
    ["crafting"] = "คราฟต์", ["mine"] = "ขุด", ["fishing"] = "ตกปลา", ["farm"] = "ฟาร์ม", ["server"] = "เซิร์ฟเวอร์",
    ["server hop"] = "ย้ายเซิร์ฟเวอร์", ["loading"] = "กำลังโหลด", ["loading..."] = "กำลังโหลด...",
    ["welcome"] = "ยินดีต้อนรับ", ["achievements"] = "ความสำเร็จ", ["event"] = "อีเวนต์", ["events"] = "อีเวนต์",
    ["limited time"] = "จำกัดเวลา", ["sale"] = "ลดราคา", ["new"] = "ใหม่", ["hot"] = "ฮิต", ["best"] = "ดีที่สุด",
    ["reset"] = "รีเซ็ต", ["save"] = "บันทึก", ["load"] = "โหลด", ["delete"] = "ลบ", ["auto farm"] = "ฟาร์มอัตโนมัติ",
    ["auto collect"] = "เก็บอัตโนมัติ", ["auto buy"] = "ซื้ออัตโนมัติ", ["auto sell"] = "ขายอัตโนมัติ",
}

-- คำแปลของรายการ (พจนานุกรมส่วนตัว > คำศัพท์เกม > แคช)
local function getTr(e)
    local k = e.key
    if k:sub(1, 1) == "=" then k = k:sub(2) end
    local g = glossFor()[k:lower()]
    if type(g) == "string" then return g end
    if State.builtin and langCode() == "th" then
        local b = BUILTIN_TH[k:lower()]
        if b then return b end
    end
    local tr = cacheFor()[e.key]
    if type(tr) == "string" then return tr end
    return nil
end

local function render(e, vals)
    local tr = getTr(e)
    if not tr then return nil end
    if tr:find("{", 1, true) then
        tr = tr:gsub("{%s*(%d+)%s*}", function(i) return vals[tonumber(i)] or "" end)
    end
    return tr
end

local function markersOk(tr, count)
    for i = 1, count do
        if not tr:find("{%s*" .. i .. "%s*}") then return false end
    end
    return true
end

-- ============================================================
--  เครือข่าย (timeout กันค้าง) : Google / Google สำรอง / MyMemory / batch
-- ============================================================
local httpGet, decode, googleBatch, fetchTranslation, enginesUp, engineLabel, resetEngines, googleReady
local batchFails, batchOffUntil = 0, 0
local reqCount = { google = 0, lingva = 0, mymemory = 0 }
local MM_LIMIT = (State.mmEmail ~= "" and 50000) or 5000
do
local function withTimeout(fn, sec)
    local finished, ok, res = false, false, nil
    task.spawn(function()
        ok, res = pcall(fn)
        finished = true
    end)
    local t0 = os.clock()
    while not finished and os.clock() - t0 < sec do task.wait(0.05) end
    if not finished then return false, "timeout" end
    return ok, res
end

httpGet = function(url)
    local ok, res = withTimeout(function()
        local okg, body = pcall(function() return game:HttpGet(url) end)
        if okg and type(body) == "string" and body ~= "" then return body end
        local req = env.request or env.http_request or (env.syn and env.syn.request)
            or (env.http and env.http.request) or (env.fluxus and env.fluxus.request)
        if type(req) == "function" then
            local okr, r = pcall(req, { Url = url, Method = "GET" })
            if okr and type(r) == "table" and type(r.Body) == "string" and r.Body ~= ""
                and (r.Success == true or r.StatusCode == 200) then
                return r.Body
            end
        end
        return nil
    end, 12)
    if ok and type(res) == "string" and res ~= "" then return res end
    return nil
end

decode = function(body)
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if ok then return data end
    return nil
end

local function unescape(s)
    return (s:gsub("&#39;", "'"):gsub("&quot;", '"'):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&"))
end

local function googleTranslate(text, lang)
    local body = httpGet("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl="
        .. lang .. "&dt=t&q=" .. HttpService:UrlEncode(text))
    local data = body and decode(body)
    if type(data) == "table" and type(data[1]) == "table" then
        local parts = {}
        for _, seg in ipairs(data[1]) do
            if type(seg) == "table" and type(seg[1]) == "string" then parts[#parts + 1] = seg[1] end
        end
        local out = table.concat(parts)
        if out ~= "" then return out end
    end
    return nil
end

-- ช่องทาง Google สำรอง (บัคเก็ตโควตาคนละตัว)
local function googleAlt(text, lang)
    local body = httpGet("https://clients5.google.com/translate_a/t?client=dict-chrome-ex&sl=auto&tl="
        .. lang .. "&q=" .. HttpService:UrlEncode(text))
    local data = body and decode(body)
    if type(data) ~= "table" then return nil end
    if type(data.sentences) == "table" then
        local parts = {}
        for _, s in ipairs(data.sentences) do
            if type(s) == "table" and type(s.trans) == "string" then parts[#parts + 1] = s.trans end
        end
        local out = table.concat(parts)
        if out ~= "" then return out end
    end
    if type(data[1]) == "string" and data[1] ~= "" then return data[1] end
    if type(data[1]) == "table" and type(data[1][1]) == "string" and data[1][1] ~= "" then return data[1][1] end
    return nil
end

local function myMemoryTranslate(text, lang)
    local day = os.date and os.date("%Y%m%d") or ""
    if State.mmDay ~= day then State.mmDay, State.mmChars = day, 0 end
    State.mmChars = State.mmChars + #text
    State.dirtySave = true
    if State.mmChars > MM_LIMIT then return nil, "quota" end
    local body = httpGet("https://api.mymemory.translated.net/get?q=" .. HttpService:UrlEncode(text)
        .. "&langpair=" .. HttpService:UrlEncode("autodetect|" .. lang)
        .. (State.mmEmail ~= "" and ("&de=" .. HttpService:UrlEncode(State.mmEmail)) or ""))
    if not body then return nil, "net" end
    local data = decode(body)
    if type(data) ~= "table" then return nil, "parse" end
    local status = tonumber(data.responseStatus)
    local tr = type(data.responseData) == "table" and data.responseData.translatedText
    if type(tr) ~= "string" then return nil, "parse" end
    if tr:find("MYMEMORY WARNING") or status == 429 then return nil, "quota" end
    if status and status ~= 200 then return nil, "err" end
    return unescape(tr)
end

-- แปลหลายบรรทัดใน request เดียว (จับคู่ด้วยความยาวต้นฉบับของแต่ละ segment)
googleBatch = function(lines, lang)
    local n = #lines
    local body = httpGet("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl="
        .. lang .. "&dt=t&q=" .. HttpService:UrlEncode(table.concat(lines, "\n")))
    local data = body and decode(body)
    if type(data) ~= "table" or type(data[1]) ~= "table" then return nil end
    local out, k, accO, accT, full, okMatch = {}, 1, 0, "", {}, true
    for _, seg in ipairs(data[1]) do
        if type(seg) == "table" and type(seg[1]) == "string" then
            full[#full + 1] = seg[1]
            if okMatch and type(seg[2]) == "string" and k <= n then
                accO = accO + #seg[2]
                accT = accT .. seg[1]
                local need = #lines[k] + (k < n and 1 or 0)
                if accO >= need then
                    if accO ~= need then
                        okMatch = false
                    else
                        out[k] = trim(accT)
                        k = k + 1
                        accO, accT = 0, ""
                    end
                end
            end
        end
    end
    if okMatch and k == n + 1 then return out end
    -- สำรอง: แยกด้วยบรรทัดใหม่ ถ้าจำนวนบรรทัดตรงกัน
    local parts = {}
    for line in (table.concat(full) .. "\n"):gmatch("(.-)\n") do parts[#parts + 1] = trim(line) end
    while #parts > n and parts[#parts] == "" do parts[#parts] = nil end
    if #parts == n then
        for i = 1, n do
            if parts[i] == "" then return nil end
        end
        return parts
    end
    return nil
end

local googleDown, lingvaDown, memoryDown, googleFails, lingvaFails = 0, 0, 0, 0, 0

local function pathEncode(str)
    return (str:gsub("[^%w%-_%.~]", function(c) return ("%%%02X"):format(c:byte()) end))
end

local function lingvaTranslate(text, lang)
    local code = lang
    if lang == "zh-CN" then code = "zh" elseif lang == "zh-TW" then code = "zh_HANT" end
    for _, host in ipairs({ "https://lingva.ml", "https://lingva.garudalinux.org" }) do
        local body = httpGet(host .. "/api/v1/auto/" .. code .. "/" .. pathEncode(text))
        local data = body and decode(body)
        if type(data) == "table" and type(data.translation) == "string" and data.translation ~= "" then
            return data.translation
        end
    end
    return nil
end

local function engineList()
    local mode = ENGINES[State.engineIdx][1]
    if mode == "auto" then return { "google", "lingva", "mymemory" } end
    return { mode }
end

local function engineDown(name)
    if name == "google" then return googleDown elseif name == "lingva" then return lingvaDown end
    return memoryDown
end

enginesUp = function()
    if State.offline then return false end
    local now = os.clock()
    for _, n in ipairs(engineList()) do
        if now >= engineDown(n) then return true end
    end
    return false
end

engineLabel = function()
    if State.offline then return "OFFLINE" end
    local now = os.clock()
    for _, n in ipairs(engineList()) do
        if now >= engineDown(n) then return n:upper() end
    end
    return "DOWN"
end

-- คืน translation หรือ nil, เหตุผล ("down" = ทุกบริการพัก/ออฟไลน์)
fetchTranslation = function(src, lang)
    if State.offline then return nil, "down" end
    local tr, why
    local tried = false
    for _, n in ipairs(engineList()) do
        if tr then break end
        local now = os.clock()
        if n == "google" and now >= googleDown then
            tried = true
            reqCount.google = reqCount.google + 1
            local t0 = os.clock()
            tr = googleTranslate(src, lang) or googleAlt(src, lang)
            PRO.record("google", tr ~= nil, os.clock() - t0)
            if tr then
                googleFails = 0
            else
                googleFails = googleFails + 1
                if googleFails >= 4 then
                    googleDown = os.clock() + 40
                    googleFails = 0
                end
            end
        elseif n == "lingva" and now >= lingvaDown then
            tried = true
            reqCount.lingva = reqCount.lingva + 1
            local t0 = os.clock()
            tr = lingvaTranslate(src, lang)
            PRO.record("lingva", tr ~= nil, os.clock() - t0)
            if tr then
                lingvaFails = 0
            else
                lingvaFails = lingvaFails + 1
                if lingvaFails >= 3 then
                    lingvaDown = os.clock() + 60
                    lingvaFails = 0
                end
            end
        elseif n == "mymemory" and now >= memoryDown then
            tried = true
            reqCount.mymemory = reqCount.mymemory + 1
            local w
            local t0 = os.clock()
            tr, w = myMemoryTranslate(src, lang)
            PRO.record("mymemory", tr ~= nil, os.clock() - t0)
            why = w or why
            if w == "quota" then memoryDown = os.clock() + 900 end
        end
    end
    if tr then return tr end
    if not tried then return nil, "down" end
    return nil, why or "err"
end

resetEngines = function()
    googleDown, lingvaDown, memoryDown, googleFails, lingvaFails = 0, 0, 0, 0, 0
end
googleReady = function() return os.clock() >= googleDown end
PRO.health = function()
    local now = os.clock()
    return {
        google = math.max(0, googleDown - now),
        lingva = math.max(0, lingvaDown - now),
        mymemory = math.max(0, memoryDown - now),
    }
end
end

-- ============================================================
--  ฟีด / TPS
-- ============================================================
local feedQueue, tpsBuf = {}, {}
local function pushFeed(src, tr)
    feedQueue[#feedQueue + 1] = { src, tr }
    if #feedQueue > 80 then table.remove(feedQueue, 1) end
end

-- ============================================================
--  แปล: commit / job / worker pool
-- ============================================================
local function commitEntry(e, tr, lang, c)
    if lang ~= langCode() then return false, "lang" end
    if type(tr) ~= "string" or tr == "" then return false, "empty" end
    if e.nmark > 0 and not markersOk(tr, e.nmark) then
        e.bad = true
        State.sawBad = true
        return false, "marker"
    end
    c[e.key] = tr
    State.dirtyApply, State.dirtySave = true, true
    tpsBuf[#tpsBuf + 1] = os.clock()
    pushFeed(e.src, tr)
    return true
end

local function translateEntry(e)
    local lang = langCode()
    local c = cacheFor()
    local tr, why = fetchTranslation(e.src, lang)
    if lang ~= langCode() then return nil, "lang" end
    if not tr then
        if why ~= "down" then
            e.tries = e.tries + 1
            e.nextTry = os.clock() + math.min(15 * e.tries, 90)
            if e.tries >= 4 then e.dead = true end
        end
        return nil, why
    end
    local ok, why2 = commitEntry(e, tr, lang, c)
    if ok then return tr end
    return nil, why2
end

local function pendingList(manual)
    local now, out = os.clock(), {}
    for i = 1, #order do
        local e = entries[order[i]]
        if e and not e.bad and not getTr(e) then
            if manual then e.dead, e.tries, e.nextTry = false, 0, 0 end
            if not e.dead and e.nextTry <= now then
                e._i = i
                out[#out + 1] = e
            end
        end
    end
    -- แปลข้อความที่มองเห็นอยู่บนจอก่อน
    if #out > 12 and PRO.visible then
        local okV, vis = pcall(PRO.visible)
        if okV and type(vis) == "table" then
            table.sort(out, function(a, b)
                local va, vb = vis[a.key] and 0 or 1, vis[b.key] and 0 or 1
                if va ~= vb then return va < vb end
                return a._i < b._i
            end)
        end
    end
    return out
end

local function countReady()
    local now, n = os.clock(), 0
    for i = 1, #order do
        local e = entries[order[i]]
        if e and not e.bad and not e.dead and e.nextTry <= now and not getTr(e) then n = n + 1 end
    end
    return n
end

local function buildJobs(list)
    local jobs, cur, curBytes = {}, {}, 0
    local mode = ENGINES[State.engineIdx][1]
    local batchOk = (mode == "auto" or mode == "google") and os.clock() >= batchOffUntil and not State.offline
    for _, e in ipairs(list) do
        if batchOk and #e.src <= 220 and not e.src:find("\n", 1, true) then
            if #cur >= 20 or curBytes + #e.src > 1100 then
                jobs[#jobs + 1] = cur
                cur, curBytes = {}, 0
            end
            cur[#cur + 1] = e
            curBytes = curBytes + #e.src + 1
        else
            jobs[#jobs + 1] = { e }
        end
    end
    if #cur > 0 then jobs[#jobs + 1] = cur end
    return jobs
end

local function runJob(job)
    local lang, c = langCode(), cacheFor()
    local okc, failc = 0, 0
    if #job > 1 and googleReady() and not State.offline then
        local lines = {}
        for i, e in ipairs(job) do lines[i] = e.src end
        local tb = os.clock()
        local res = googleBatch(lines, lang)
        PRO.record("google", res ~= nil, os.clock() - tb)
        if res then
            batchFails = 0
            for i, e in ipairs(job) do
                local ok, why = commitEntry(e, res[i], lang, c)
                if ok then
                    okc = okc + 1
                elseif why == "marker" or why == "lang" then
                    failc = failc + 1
                else
                    local tr = translateEntry(e)
                    if tr then okc = okc + 1 else failc = failc + 1 end
                end
            end
            return okc, failc
        end
        batchFails = batchFails + 1
        if batchFails >= 3 then
            batchOffUntil = os.clock() + 300 -- batch ใช้ไม่ได้ ปิดชั่วคราว
            batchFails = 0
        end
    end
    for _, e in ipairs(job) do
        if State.cancel or not alive then break end
        local tr, why = translateEntry(e)
        if tr then
            okc = okc + 1
        else
            failc = failc + 1
            if why == "down" then
                State.downMsg = true
                State.cancel = true
            end
        end
    end
    return okc, failc
end

local function snapshot()
    local list, n = {}, 0
    for obj in pairs(seen) do
        n = n + 1
        list[n] = obj
    end
    return list
end

-- ชุดข้อความที่กำลังแสดงอยู่บนจอ (ใช้จัดลำดับการแปล)
PRO.visible = function()
    local set = {}
    local list = snapshot()
    for i = 1, #list do
        local obj = list[i]
        local info = seen[obj]
        if info and obj.Parent and obj:IsA("GuiObject") then
            local shown, p, depth = obj.Visible, obj.Parent, 0
            while shown and p and depth < 30 do
                if p:IsA("GuiObject") and not p.Visible then
                    shown = false
                elseif p:IsA("LayerCollector") and not p.Enabled then
                    shown = false
                end
                p, depth = p.Parent, depth + 1
            end
            if shown then
                for prop in pairs(info.slots) do
                    local cur = obj[prop]
                    if type(cur) == "string" then
                        local key = makeKey(cur)
                        if key then
                            set[key] = true
                            set["=" .. trim(cur)] = true
                        end
                    end
                end
            end
        end
        if i % 800 == 0 then task.wait() end
    end
    return set
end

-- ถ้า template ไหนแปลแล้วตัวแปรหาย ให้สร้างรายการแบบข้อความเต็ม
local function reconcile()
    local list = snapshot()
    for i = 1, #list do
        local obj = list[i]
        local info = seen[obj]
        if info then
            for prop, s in pairs(info.slots) do
                local cur = obj[prop]
                if type(cur) == "string" and cur ~= s.out then
                    local key = makeKey(cur)
                    if key and entries[key] and entries[key].bad then entryFor(cur, true) end
                end
            end
        end
        if i % 600 == 0 then task.wait() end
    end
end

local function runPool(jobs)
    local idx, finished, okc, failc = 0, 0, 0, 0
    local n = math.min(SPEEDS[State.speedIdx][1], #jobs)
    if PRO.health and PRO.health().google > 0 then n = math.min(n, 3) end
    for _ = 1, n do
        task.spawn(function()
            pcall(function()
                while alive and not State.cancel do
                    idx = idx + 1
                    local job = jobs[idx]
                    if not job then break end
                    local o, f = runJob(job)
                    okc, failc = okc + o, failc + f
                    State.progDone = State.progDone + #job
                    task.wait(0.02)
                end
            end)
            finished = finished + 1
        end)
    end
    while finished < n do task.wait(0.1) end
    return okc, failc
end

local function translateRun(manual)
    if State.running then return 0, 0 end
    State.running, State.cancel, State.downMsg = true, false, false
    if manual then
        resetEngines()
        batchOffUntil = 0
    end
    local okTotal, failTotal, rounds = 0, 0, 0
    local ok, err = pcall(function()
        repeat
            rounds = rounds + 1
            local list = pendingList(manual and rounds == 1)
            if #list == 0 then break end
            State.progDone, State.progTotal = 0, #list
            local o, f = runPool(buildJobs(list))
            okTotal, failTotal = okTotal + o, failTotal + f
            if State.sawBad then
                State.sawBad = false
                reconcile()
            end
        until rounds >= 4 or State.cancel or not alive
    end)
    State.running = false
    State.progDone, State.progTotal = 0, 0
    if State.applied then State.dirtyApply = true end
    return okTotal, failTotal, (not ok) and err or nil
end

-- ============================================================
--  ผูกกับออบเจ็กต์ข้อความ (slot = ออบเจ็กต์ + ชื่อพร็อพเพอร์ตี้)
-- ============================================================
local function slotOf(obj, prop, create)
    local info = seen[obj]
    if not info then
        if not create then return nil end
        info = { slots = {} }
        seen[obj] = info
    end
    local s = info.slots[prop]
    if not s and create then
        s = {}
        info.slots[prop] = s
        hook(obj, prop, s)
    end
    return s
end

hook = function(obj, prop, s)
    local ok, conn = pcall(function()
        return obj:GetPropertyChangedSignal(prop):Connect(function()
            local cur = obj[prop]
            if cur == s.out then return end
            s.nokey = nil
            if State.applied then replaceSlot(obj, prop, s) end
            if State.auto then
                s.stamp = (s.stamp or 0) + 1
                local stamp = s.stamp
                task.delay(0.35, function()
                    if alive and State.auto and s.stamp == stamp and obj[prop] == cur then
                        touchSlot(obj, prop, true)
                    end
                end)
            end
        end)
    end)
    if ok then s.conn = conn end
end

touchSlot = function(obj, prop, create)
    local s = slotOf(obj, prop, true)
    if not create then return end
    local cur = obj[prop]
    if type(cur) ~= "string" or cur == s.out or cur == s.nokey then return end
    if not entryFor(cur, true) then s.nokey = cur end
end

touch = function(obj, create)
    local props = PROPS[obj.ClassName]
    if not props then return end
    if uiGui and obj:IsDescendantOf(uiGui) then return end
    for i = 1, #props do touchSlot(obj, props[i], create) end
end

replaceSlot = function(obj, prop, s)
    local info = seen[obj]
    if not info or (not obj.Parent and not info.keepNil) then return false end
    local cur = obj[prop]
    if type(cur) ~= "string" or cur == s.out or cur == s.nokey then return false end
    local e, vals = entryFor(cur, false)
    if not e then
        s.nokey = cur
        return false
    end
    local tr = render(e, vals)
    if not tr then return false end
    local lead = cur:match("^%s*") or ""
    local trail = cur:match("%s*$") or ""
    local shown = tr
    if State.display == 2 then
        shown = tr .. " (" .. trim((cur:gsub("<[^>]+>", ""))) .. ")"
    end
    local newText = lead .. shown .. trail
    if State.fontFix and prop == "Text" and not info.origFace then
        pcall(function()
            info.origFace = obj.FontFace
            obj.Font = Enum.Font.SourceSans
        end)
    end
    s.orig = cur
    s.out = newText
    if info.origSize then pcall(function() obj.TextSize = info.origSize end) end
    obj[prop] = newText
    if State.autoFit and prop == "Text" then fitQueue[obj] = true end
    return true
end

local function replaceObject(obj)
    local info = seen[obj]
    if not info then return 0 end
    local n = 0
    for prop, s in pairs(info.slots) do
        if replaceSlot(obj, prop, s) then n = n + 1 end
    end
    return n
end

local function nilInstances()
    local ok, list = pcall(function()
        if type(getnilinstances) == "function" then return getnilinstances() end
    end)
    if ok and type(list) == "table" then return list end
    return {}
end

-- UI ของสคริปต์อื่น (Rayfield, Orion, Fluent ฯลฯ) มักอยู่ใน gethui() / CoreGui
function externalRoots()
    local roots = {}
    local okH, h = pcall(function() return gethui and gethui() end)
    if okH and typeof(h) == "Instance" then roots[#roots + 1] = h end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and typeof(cg) == "Instance" and cg ~= h then roots[#roots + 1] = cg end
    return roots
end

local function collect()
    local roots = { PlayerGui }
    if State.world then roots[#roots + 1] = workspace end
    if State.external then
        for _, r in ipairs(externalRoots()) do roots[#roots + 1] = r end
    end
    if State.deep then
        for _, name in ipairs({ "ReplicatedStorage", "ReplicatedFirst" }) do
            local ok, svc = pcall(function() return game:GetService(name) end)
            if ok and svc then roots[#roots + 1] = svc end
        end
    end
    local scanned, before = 0, #order
    local function scanList(list)
        for i = 1, #list do
            if not alive then return end
            local obj = list[i]
            if PROPS[obj.ClassName] then touch(obj, true) end
            scanned = scanned + 1
            if scanned % 1200 == 0 then task.wait() end
        end
    end
    for _, root in ipairs(roots) do
        local okList, list = pcall(function() return root:GetDescendants() end)
        scanList(okList and list or {})
    end
    if State.deep then
        for _, inst in ipairs(nilInstances()) do
            if not alive then break end
            local okI, cn = pcall(function() return inst.ClassName end)
            if okI then
                if PROPS[cn] then
                    touch(inst, true)
                    if seen[inst] then seen[inst].keepNil = true end
                end
                local okD, desc = pcall(function() return inst:GetDescendants() end)
                if okD then scanList(desc) end
            end
            scanned = scanned + 1
            if scanned % 1200 == 0 then task.wait() end
        end
    end
    return #order - before, scanned
end

local function applyPass()
    local list = snapshot()
    local n = 0
    for i = 1, #list do
        n = n + replaceObject(list[i])
        if i % 600 == 0 then task.wait() end
    end
    return n
end

local function restoreAll()
    State.applied = false
    local list = snapshot()
    local n = 0
    for i = 1, #list do
        local obj = list[i]
        local info = seen[obj]
        if info then
            for prop, s in pairs(info.slots) do
                local out = s.out
                s.out, s.nokey = nil, nil
                if out and (obj.Parent or info.keepNil) and obj[prop] == out and s.orig then
                    obj[prop] = s.orig
                    n = n + 1
                end
            end
            if info.origFace then
                pcall(function() obj.FontFace = info.origFace end)
                info.origFace = nil
            end
            if info.origSize then
                pcall(function() obj.TextSize = info.origSize end)
                info.origSize = nil
            end
        end
        if i % 800 == 0 then task.wait() end
    end
    return n
end

local function prune()
    local list = snapshot()
    for i = 1, #list do
        local obj = list[i]
        local info = seen[obj]
        if info and not obj.Parent and not info.keepNil then
            for _, s in pairs(info.slots) do
                if s.conn then pcall(function() s.conn:Disconnect() end) end
            end
            seen[obj] = nil
        end
    end
end

local function onAdded(obj)
    if not PROPS[obj.ClassName] then return end
    if not (State.auto or State.applied) then return end
    task.defer(function()
        if not alive then return end
        touch(obj, State.auto)
        if State.applied then replaceObject(obj) end
    end)
end

local worldConn
local function setWorldListener()
    if worldConn then
        worldConn:Disconnect()
        worldConn = nil
    end
    if State.world then worldConn = workspace.DescendantAdded:Connect(onAdded) end
end
track(PlayerGui.DescendantAdded:Connect(onAdded))
setWorldListener()

local extConns = {}
local function setExternalListener()
    for _, c in ipairs(extConns) do pcall(function() c:Disconnect() end) end
    extConns = {}
    if State.external then
        for _, r in ipairs(externalRoots()) do
            local ok, c = pcall(function() return r.DescendantAdded:Connect(onAdded) end)
            if ok and c then extConns[#extConns + 1] = c end
        end
    end
end
setExternalListener()

-- ============================================================
--  พจนานุกรมส่วนตัว
-- ============================================================
local function addGlossary(en, th)
    en, th = trim(en), trim(th)
    if en == "" or th == "" then return false, "กรอกให้ครบทั้งสองช่อง" end
    local key, vals, n = makeKey(en)
    if not key then return false, "ข้อความนี้ถูกข้าม (สั้นไป/ไม่มีตัวอักษร/มี _ หรือ @)" end
    for i = n, 1, -1 do
        local a, b = th:find(vals[i], 1, true)
        if a then th = th:sub(1, a - 1) .. "{" .. i .. "}" .. th:sub(b + 1) end
    end
    glossFor()[key:lower()] = th
    State.dirtySave = true
    return true
end

-- ============================================================
--  UI v7 : SAKURA HANAMI  (ซากุระ กลีบปลิว ดอกไม้หมุน เรืองแสงนุ่ม)
-- ============================================================
local GuiService = game:GetService("GuiService")

local C = {
    bg = Color3.fromRGB(6, 6, 9), panel = Color3.fromRGB(12, 12, 17), card = Color3.fromRGB(19, 19, 26),
    card2 = Color3.fromRGB(28, 28, 38), line = Color3.fromRGB(72, 22, 34), text = Color3.fromRGB(244, 244, 250),
    sub = Color3.fromRGB(150, 152, 172), red = Color3.fromRGB(255, 30, 62), red2 = Color3.fromRGB(255, 98, 40),
    dred = Color3.fromRGB(124, 8, 24), dim = Color3.fromRGB(42, 18, 24), green = Color3.fromRGB(0, 230, 150),
    amber = Color3.fromRGB(255, 184, 40), cyan = Color3.fromRGB(70, 200, 255), white = Color3.new(1, 1, 1),
}
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local THEMES, THEME_KEYS
do
    local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    -- a = สีหลัก, b = สีรอง, base = โทนพื้นหลังเข้ม
    local function mk(name, a, b, base)
        return {
            name = name, red = a, red2 = b,
            dred = a:Lerp(base, 0.62), alt = a:Lerp(base, 0.25), tip = a:Lerp(WHITE, 0.7),
            hdr = base:Lerp(a, 0.22), dim = base:Lerp(a, 0.18), line = base:Lerp(a, 0.32),
            bg = base:Lerp(BLACK, 0.5), panel = base:Lerp(BLACK, 0.3), card = base,
            card2 = base:Lerp(a, 0.08):Lerp(WHITE, 0.025),
            text = WHITE:Lerp(a, 0.06), sub = base:Lerp(WHITE, 0.6):Lerp(a, 0.2),
        }
    end
    THEMES = {
        mk("SAKURA", rgb(255, 143, 184), rgb(255, 196, 140), rgb(44, 26, 38)),
        mk("YOZAKURA", rgb(255, 128, 170), rgb(178, 140, 255), rgb(30, 24, 52)),
        mk("HANAMI", rgb(255, 170, 200), rgb(150, 225, 170), rgb(28, 36, 34)),
        mk("MATCHA", rgb(150, 222, 140), rgb(255, 196, 214), rgb(24, 36, 28)),
        mk("FUJI", rgb(130, 196, 255), rgb(255, 176, 204), rgb(24, 32, 50)),
        mk("KOHAKU", rgb(255, 198, 120), rgb(255, 150, 172), rgb(46, 34, 24)),
    }
end
THEME_KEYS = { "red", "red2", "dred", "dim", "line", "alt", "hdr", "tip", "bg", "panel", "card", "card2", "text", "sub" }
do
    local th = THEMES[State.theme] or THEMES[1]
    for _, k in ipairs(THEME_KEYS) do C[k] = th[k] end
end
C.err = rgb(255, 96, 110)
local FH, FB, FN = Enum.Font.GothamBold, Enum.Font.SourceSansBold, Enum.Font.SourceSans

local camera0 = workspace.CurrentCamera
local VP = camera0 and camera0.ViewportSize or Vector2.new(900, 500)
local WIN_W = math.clamp(math.floor(VP.X) - 24, 300, 360)
local WIN_H = math.clamp(math.floor(VP.Y) - 50, 340, 560)
local HEAD_H, STAT_H, DOCK_H = 58, 26, 54
local GAUGE_SEGS = 26
local ui = {}
local btnRegistry = {}
local diagLog = {}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, col, th, tr)
    return new("UIStroke", { Color = col, Thickness = th or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function gradient(o, c1, c2, rot)
    return new("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 0 }, o)
end
local function stripeSeq(c1, c2, n)
    local pts = {}
    for i = 0, n - 1 do
        local col = (i % 2 == 0) and c1 or c2
        pts[#pts + 1] = ColorSequenceKeypoint.new(i == 0 and 0 or (i / n + 0.002), col)
        pts[#pts + 1] = ColorSequenceKeypoint.new(i == n - 1 and 1 or ((i + 1) / n), col)
    end
    return ColorSequence.new(pts)
end
local function tween(inst, t, props, style)
    pcall(function()
        TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad), props):Play()
    end)
end
local function text(parent, props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or FN
    props.TextColor3 = props.TextColor3 or C.text
    props.TextSize = props.TextSize or 16
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return new("TextLabel", props, parent)
end
local function trunc(s, n)
    s = tostring(s)
    local ok, len = pcall(utf8.len, s)
    if ok and len and len > n then
        return s:sub(1, (utf8.offset(s, n + 1) or (n + 1)) - 1) .. "..."
    end
    return s
end

local statusColors = { info = C.sub, ok = C.green, warn = C.amber, err = C.err }

-- ป๊อปอัปแจ้งเตือนด้านบนจอ
local toastSeq = 0
local function toast(msg, kind)
    if not ui.toast then return end
    toastSeq = toastSeq + 1
    local my = toastSeq
    ui.toastText.Text = trunc(msg, 60)
    ui.toastBar.BackgroundColor3 = statusColors[kind or "info"]
    ui.toast.Visible = true
    ui.toast.Position = UDim2.new(0.5, 0, 0, -60)
    if ui.toastLife then
        ui.toastLife.BackgroundColor3 = statusColors[kind or "info"]
        ui.toastLife.Size = UDim2.new(1, -16, 0, 2)
        tween(ui.toastLife, 2.5, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
    end
    tween(ui.toast, 0.28, { Position = UDim2.new(0.5, 0, 0, 14) }, Enum.EasingStyle.Back)
    task.delay(2.6, function()
        if my == toastSeq and ui.toast then
            tween(ui.toast, 0.2, { Position = UDim2.new(0.5, 0, 0, -60) })
        end
    end)
end

function setStatus(msg, kind)
    if ui.status then
        ui.status.Text = msg
        ui.dot.BackgroundColor3 = statusColors[kind or "info"]
    end
    if kind and kind ~= "info" and ui.root and not ui.root.Visible then toast(msg, kind) end
end

local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        diagLog[#diagLog + 1] = tostring(err)
        if #diagLog > 30 then table.remove(diagLog, 1) end
        setStatus("ผิดพลาด: " .. tostring(err), "err")
    end
end

local function makeButton(parent, o)
    local b = new("TextButton", {
        Text = o.text, AutoButtonColor = false, BackgroundColor3 = o.color, TextColor3 = o.textColor or C.text,
        Font = o.font or FB, TextSize = o.textSize or 16, Size = o.size,
        Position = o.pos or UDim2.new(), LayoutOrder = o.order or 0, BorderSizePixel = 0,
    }, parent)
    corner(b, o.radius or 8)
    if not o.noRipple then
        b.ClipsDescendants = true
        track(b.MouseButton1Down:Connect(function()
            local w = b.AbsoluteSize.X
            local r = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 0), BackgroundColor3 = C.white, BackgroundTransparency = 0.75,
                BorderSizePixel = 0, ZIndex = 5 }, b)
            corner(r, 300)
            tween(r, 0.45, { Size = UDim2.fromOffset(w * 1.4, w * 1.4), BackgroundTransparency = 1 })
            task.delay(0.5, function() pcall(function() r:Destroy() end) end)
        end))
    end
    if o.stripes then
        new("UIGradient", { Color = stripeSeq(C.red, C.alt, 10), Rotation = 25 }, b)
    elseif o.gradient then
        gradient(b, o.gradient[1], o.gradient[2], o.gradRot or 0)
    end
    local obj = { inst = b, base = o.color }
    btnRegistry[#btnRegistry + 1] = obj
    local function tint(a) tween(b, 0.1, { BackgroundColor3 = obj.base:Lerp(Color3.new(0, 0, 0), a) }) end
    track(b.MouseButton1Down:Connect(function() tint(0.3) end))
    track(b.MouseButton1Up:Connect(function() tint(0) end))
    track(b.MouseLeave:Connect(function() tint(0) end))
    if o.onClick then track(b.Activated:Connect(function() safe(o.onClick) end)) end
    function obj.setText(t) b.Text = t end
    function obj.setColor(c)
        obj.base = c
        b.BackgroundColor3 = c
    end
    return obj
end

-- หน้าต่างเลือกจากรายการ (เช่น เลือกภาษา)
local function openPicker(title, items, current, onPick)
    if ui.picker then pcall(function() ui.picker:Destroy() end) end
    local overlay = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, ZIndex = 30 }, ui.root)
    ui.picker = overlay
    local h = math.min(#items * 36 + 58, WIN_H - 70)
    local box = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -44, 0, h), BackgroundColor3 = C.panel, Active = true }, overlay)
    corner(box, 12)
    stroke(box, C.red, 1.5, 0.1)
    text(box, { Text = title, Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 14, 0, 8), Font = FH, TextSize = 11,
        TextColor3 = C.red })
    local list = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -40), Position = UDim2.new(0, 8, 0, 34),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.red,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, box)
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
    for i, it in ipairs(items) do
        local on = (it[1] == current)
        local b = makeButton(list, { text = it[2], color = on and C.red or C.card2, size = UDim2.new(1, -6, 0, 32),
            order = i, textSize = 16, radius = 8, onClick = function()
                overlay:Destroy()
                ui.picker = nil
                onPick(it[1])
            end })
        if not on then stroke(b.inst, C.line, 1, 0.3) end
    end
    track(overlay.Activated:Connect(function()
        overlay:Destroy()
        ui.picker = nil
    end))
end

local function openInfo(title, body, onClose)
    if ui.picker then pcall(function() ui.picker:Destroy() end) end
    local overlay = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.25, ZIndex = 30 }, ui.root)
    ui.picker = overlay
    local box = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -36, 0, math.min(WIN_H - 60, 400)), BackgroundColor3 = C.panel, Active = true }, overlay)
    corner(box, 14)
    stroke(box, C.red, 1.5, 0.1)
    text(box, { Text = title, Size = UDim2.new(1, -24, 0, 24), Position = UDim2.new(0, 14, 0, 10), Font = FH,
        TextSize = 12, TextColor3 = C.red })
    local sc = new("ScrollingFrame", { Size = UDim2.new(1, -24, 1, -100), Position = UDim2.new(0, 12, 0, 40),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.red,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, box)
    text(sc, { Text = body, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
        TextSize = 15, TextYAlignment = Enum.TextYAlignment.Top })
    makeButton(box, { text = "OK", color = C.white, gradient = { C.red, C.red2 }, font = FH, textSize = 13,
        size = UDim2.new(1, -24, 0, 38), pos = UDim2.new(0, 12, 1, -48), radius = 10, onClick = function()
            overlay:Destroy()
            ui.picker = nil
            if onClose then onClose() end
        end })
end

local function buildUi()
    local function scramble(label, final, dur)
        task.spawn(function()
            local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789#@%&"
            local steps = math.max(1, math.floor(dur / 0.04))
            for st = 1, steps do
                if not alive then return end
                local reveal = math.floor(#final * st / steps)
                local out = final:sub(1, reveal)
                for i = reveal + 1, #final do
                    if final:sub(i, i) == " " then
                        out = out .. " "
                    else
                        local r = math.random(#chars)
                        out = out .. chars:sub(r, r)
                    end
                end
                label.Text = out
                task.wait(0.04)
            end
            label.Text = final
        end)
    end
    local function card(parent, h, order, noAccent)
        local f = new("Frame", { BackgroundColor3 = C.white, Size = UDim2.new(1, 0, 0, h), LayoutOrder = order }, parent)
        gradient(f, C.card2, C.card, 90)
        corner(f, 10)
        stroke(f, C.line, 1, 0.3)
        if not noAccent then
            new("Frame", { Size = UDim2.new(0, 3, 1, -18), Position = UDim2.new(0, 0, 0, 9),
                BackgroundColor3 = C.red, BorderSizePixel = 0 }, f)
        end
        return f
    end

    local function rowTexts(f, title, desc, rightW)
        text(f, { Text = title, Size = UDim2.new(1, -rightW, 0, 20), Position = UDim2.new(0, 14, 0, 6),
            Font = FB, TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd })
        text(f, { Text = desc, Size = UDim2.new(1, -rightW, 0, 16), Position = UDim2.new(0, 14, 0, 27),
            TextColor3 = C.sub, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd })
    end

    local function makeToggle(parent, order, title, desc, init, onChange)
        local f = card(parent, 50, order)
        rowTexts(f, title, desc, 76)
        local pill = new("TextButton", { Text = "", AutoButtonColor = false,
            BackgroundColor3 = init and C.red or C.dim, Size = UDim2.new(0, 44, 0, 24),
            Position = UDim2.new(1, -56, 0.5, -12) }, f)
        corner(pill, 12)
        local knob = new("Frame", { BackgroundColor3 = C.white, Size = UDim2.new(0, 18, 0, 18),
            Position = init and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9) }, pill)
        corner(knob, 9)
        local state = init
        local function set(v)
            state = v
            tween(pill, 0.15, { BackgroundColor3 = v and C.red or C.dim })
            tween(knob, 0.18, { Position = v and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9) }, Enum.EasingStyle.Back)
        end
        track(pill.Activated:Connect(function()
            set(not state)
            safe(onChange, state)
        end))
        return { set = set, get = function() return state end }
    end

    local function makeActionRow(parent, order, title, desc, btnText, btnColor, onClick)
        local f = card(parent, 50, order)
        rowTexts(f, title, desc, 112)
        return makeButton(f, { text = btnText, color = btnColor, size = UDim2.new(0, 86, 0, 28),
            pos = UDim2.new(1, -98, 0.5, -14), textSize = 15, onClick = onClick })
    end

    local function makeCycle(parent, order, title, desc, getText, onClick)
        local f = card(parent, 50, order)
        rowTexts(f, title, desc, 140)
        local b
        b = makeButton(f, { text = getText(), color = C.card2, size = UDim2.new(0, 114, 0, 28),
            pos = UDim2.new(1, -126, 0.5, -14), textSize = 14, textColor = C.red,
            onClick = function()
                onClick()
                b.setText(getText())
            end })
        stroke(b.inst, C.red, 1, 0.55)
        return b
    end

    -- ดอกซากุระ (5 กลีบ หมุนได้)
    local function makeFan(parent, size, pos)
        local fan = new("Frame", { Size = UDim2.fromOffset(size, size), Position = pos, BackgroundTransparency = 1 }, parent)
        local ring = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, fan)
        corner(ring, size / 2)
        stroke(ring, C.red, math.max(1, size / 28), 0.6)
        for i = 0, 4 do
            local holder = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = i * 72 }, fan)
            local bw, bh = size * 0.30, size * 0.40
            local petal = new("Frame", { Size = UDim2.fromOffset(bw, bh), Position = UDim2.new(0.5, -bw / 2, 0, size * 0.07),
                BackgroundColor3 = C.white, BorderSizePixel = 0 }, holder)
            corner(petal, bw / 2)
            gradient(petal, C.tip, C.red, 90)
            if size >= 60 then
                local nd = math.max(2, bw * 0.16)
                local notch = new("Frame", { Size = UDim2.fromOffset(nd, nd), AnchorPoint = Vector2.new(0.5, 0),
                    Position = UDim2.new(0.5, 0, 0, -nd * 0.45), Rotation = 45, BackgroundColor3 = C.bg,
                    BorderSizePixel = 0 }, petal)
            end
        end
        local hub = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(size * 0.2, size * 0.2), BackgroundColor3 = C.red2, BorderSizePixel = 0 }, fan)
        corner(hub, size)
        stroke(hub, C.white, 1.5, 0.3)
        for i = 0, 4 do
            local ang, rr, ds = math.rad(i * 72 - 90), size * 0.15, math.max(2, size * 0.05)
            local dot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.cos(ang) * rr, 0.5, math.sin(ang) * rr),
                Size = UDim2.fromOffset(ds, ds), BackgroundColor3 = C.dred, BorderSizePixel = 0 }, fan)
            corner(dot, ds)
        end
        return fan
    end

    local function sectionTitle(parent, label, order)
        local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = order }, parent)
        text(f, { Text = label, Size = UDim2.new(0, 110, 1, 0), Font = FH, TextSize = 9, TextColor3 = C.red })
        local line = new("Frame", { Size = UDim2.new(1, -120, 0, 1), Position = UDim2.new(0, 116, 0.5, 0),
            BackgroundColor3 = C.white, BorderSizePixel = 0 }, f)
        gradient(line, C.red, C.bg, 0)
        return f
    end


    pcall(function()
        local old = (gethui and gethui() or game:GetService("CoreGui")):FindFirstChild(GUI_NAME)
        if old then old:Destroy() end
    end)
    local oldPg = PlayerGui:FindFirstChild(GUI_NAME)
    if oldPg then oldPg:Destroy() end

    local gui = new("ScreenGui", { Name = GUI_NAME, ResetOnSpawn = false, DisplayOrder = 999,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not okParent or not gui.Parent then gui.Parent = PlayerGui end
    ui.gui = gui
    uiGui = gui

    local root = new("Frame", { Size = UDim2.new(0, WIN_W, 0, WIN_H), Position = UDim2.fromOffset(10, 24),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true }, gui)
    corner(root, 16)
    ui.root = root
    ui.scale = new("UIScale", { Scale = SCALES[State.scaleIdx] * 0.8 }, root)
    tween(ui.scale, 0.45, { Scale = SCALES[State.scaleIdx] }, Enum.EasingStyle.Back)

    -- ขอบไฟ RGB หมุนวน
    local rgbStroke = stroke(root, C.red, 2.5, 0)
    ui.rgb = new("UIGradient", { Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.red), ColorSequenceKeypoint.new(0.25, C.dred),
        ColorSequenceKeypoint.new(0.5, C.tip), ColorSequenceKeypoint.new(0.75, C.dred),
        ColorSequenceKeypoint.new(1, C.red) }) }, rgbStroke)

    -- พื้นหลัง: กริด + ฝุ่นไฟลอยขึ้น
    local grid = new("Frame", { Size = UDim2.new(1, 0, 1, 60), Position = UDim2.new(0, 0, 0, -60),
        BackgroundTransparency = 1, ZIndex = 0 }, root)
    ui.grid, ui.gridSp = grid, (WIN_H + 60) / 17
    for i = 1, 8 do
        new("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(i / 9, 0, 0, 0),
            BackgroundColor3 = C.red, BackgroundTransparency = 0.965, BorderSizePixel = 0 }, grid)
    end
    for i = 1, 16 do
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, i / 17, 0),
            BackgroundColor3 = C.red, BackgroundTransparency = 0.965, BorderSizePixel = 0 }, grid)
    end
    local emberLayer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 }, root)
    ui.emberLayer = emberLayer
    ui.embers = {}
    for i = 1, 22 do
        local w = math.random(5, 8)
        local f = new("Frame", { Size = UDim2.fromOffset(w, w * 1.5), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = (i % 3 == 0) and C.tip or ((i % 3 == 1) and C.red or C.alt), BorderSizePixel = 0 }, emberLayer)
        corner(f, w)
        ui.embers[i] = { f = f, x = math.random(), y = math.random(), sp = 0.025 + math.random() * 0.04,
            ph = math.random() * 6, sw = 0.4 + math.random() * 0.8, rs = 40 + math.random() * 90 }
    end

    local aurora = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0 }, root)
    ui.orbs = {}
    for k = 1, 2 do
        local orb = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(260, 260),
            Position = UDim2.fromScale(k == 1 and 0.2 or 0.85, k == 1 and 0.3 or 0.8), BackgroundTransparency = 1 }, aurora)
        for r = 1, 6 do
            local sz = 260 - (r - 1) * 40
            local c = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = (k == 1) and C.red or C.red2,
                BackgroundTransparency = 0.975 - r * 0.004, BorderSizePixel = 0 }, orb)
            corner(c, sz)
        end
        ui.orbs[k] = orb
    end

    -- ===== ส่วนหัว =====
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundColor3 = C.white, BorderSizePixel = 0,
        ZIndex = 6, ClipsDescendants = true }, root)
    new("UIGradient", { Color = ColorSequence.new(C.hdr, C.bg), Rotation = 0 }, head)
    local headLine = new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = C.white, BorderSizePixel = 0 }, head)
    gradient(headLine, C.red, C.red2, 0)
    ui.sweep = new("Frame", { Size = UDim2.new(0, 70, 1, 0), BackgroundColor3 = C.white, BorderSizePixel = 0 }, head)
    new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.86), NumberSequenceKeypoint.new(1, 1) }) }, ui.sweep)
    ui.fan = makeFan(head, 40, UDim2.fromOffset(12, 9))
    ui.title = text(head, { Text = HUB.name, Size = UDim2.new(0, 190, 0, 24), Position = UDim2.new(0, 62, 0, 8),
        Font = Enum.Font.Fondamento, TextSize = 21, TextStrokeColor3 = C.red, TextStrokeTransparency = 0.82 })
    ui.sub = text(head, { Text = "", Size = UDim2.new(0, 190, 0, 14), Position = UDim2.new(0, 62, 0, 34),
        Font = FH, TextSize = 9, TextColor3 = C.red })
    ui.hud = text(head, { Text = "", Size = UDim2.new(0, 54, 0, 30), Position = UDim2.new(1, -128, 0, 14),
        Font = FH, TextSize = 8, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right })
    ui.hud.Visible = false

    local function headBtn(txt, x)
        local b = new("TextButton", { Text = txt, Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, x, 0, 15),
            BackgroundColor3 = C.card2, TextColor3 = C.text, Font = FH, TextSize = 11, AutoButtonColor = false }, head)
        corner(b, 8)
        stroke(b, C.red, 1, 0.45)
        return b
    end
    local miniBtn, closeBtn = headBtn("-", -70), headBtn("X", -38)
    ui.eq = {}
    if WIN_W >= 340 then
        local eqBox = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(66, 20),
            Position = UDim2.fromOffset(184, 28) }, head)
        for i = 1, 10 do
            local bar = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset((i - 1) * 6, 20),
                Size = UDim2.fromOffset(3, 4), BackgroundColor3 = (i % 3 == 0) and C.red2 or C.red, BorderSizePixel = 0 }, eqBox)
            ui.eq[i] = { f = bar, ph = math.random() * 6, sp = 2 + math.random() * 4 }
        end
    end
    ui.swapBtn = headBtn("A/B", -104)
    ui.swapBtn.TextSize = 8
    track(ui.swapBtn.Activated:Connect(function() ui.cbSwap() end))

    -- ===== หน้าต่างๆ =====
    local pagesHolder = new("Frame", { Size = UDim2.new(1, 0, 1, -(HEAD_H + STAT_H + DOCK_H)),
        Position = UDim2.new(0, 0, 0, HEAD_H), BackgroundTransparency = 1, ZIndex = 2, ClipsDescendants = true }, root)
    local pages = {}
    for i = 1, 6 do
        local p = new("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
            Visible = false }, pagesHolder)
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, p)
        new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, p)
        pages[i] = p
    end

    -- ===== แถบสถานะ =====
    local stat = new("Frame", { Size = UDim2.new(1, 0, 0, STAT_H), Position = UDim2.new(0, 0, 1, -(DOCK_H + STAT_H)),
        BackgroundColor3 = C.panel, BorderSizePixel = 0, ZIndex = 5 }, root)
    local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = C.dim, BorderSizePixel = 0 }, stat)
    ui.fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.white, BorderSizePixel = 0 }, bar)
    gradient(ui.fill, C.red, C.red2, 0)
    ui.dot = new("Frame", { Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 12, 0, 12),
        BackgroundColor3 = C.sub, BorderSizePixel = 0 }, stat)
    corner(ui.dot, 4)
    ui.t0 = os.time()
    ui.uptime = text(stat, { Text = "00:00:00", Size = UDim2.new(0, 76, 0, 14), Position = UDim2.new(1, -86, 0, 7),
        Font = FH, TextSize = 8, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right })
    ui.status = text(stat, { Text = "พร้อมใช้งาน", Size = UDim2.new(1, -118, 1, -6), Position = UDim2.new(0, 28, 0, 4),
        TextSize = 14, TextColor3 = C.sub, TextTruncate = Enum.TextTruncate.AtEnd })

    -- ===== ด็อกนำทางด้านล่าง =====
    local dock = new("Frame", { Size = UDim2.new(1, 0, 0, DOCK_H), Position = UDim2.new(0, 0, 1, -DOCK_H),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 5 }, root)
    local pill = new("Frame", { Size = UDim2.new(1, -20, 0, 42), Position = UDim2.new(0, 10, 0, 6),
        BackgroundColor3 = C.panel }, dock)
    corner(pill, 21)
    stroke(pill, C.red, 1, 0.5)
    local indicator = new("Frame", { Size = UDim2.new(1 / 6, -6, 1, -8), Position = UDim2.new(0, 3, 0, 4),
        BackgroundColor3 = C.white, BorderSizePixel = 0 }, pill)
    corner(indicator, 17)
    gradient(indicator, C.red, C.red2, 0)
    ui.indGlow = stroke(indicator, C.red, 3, 0.55)
    local tabNames = { "CORE", "CHAT", "LAB", "DICT", "LOG", "TUNE" }
    local tabBtns = {}
    local current = 1
    local function showTab(i)
        for j = 1, 6 do
            pages[j].Visible = (j == i)
            tabBtns[j].TextColor3 = (j == i) and C.white or C.sub
        end
        if i ~= current then
            pages[i].Position = UDim2.new(0, 18, 0, 0)
            tween(pages[i], 0.2, { Position = UDim2.new(0, 0, 0, 0) })
        end
        current = i
        ui.curTab = i
        if i == 2 and ui.badge then
            ui.chatUnread = 0
            ui.badge.Visible = false
        end
        if i == 5 and ui.refreshLog then ui.refreshLog() end
        tween(indicator, 0.22, { Position = UDim2.new((i - 1) / 6, 3, 0, 4) }, Enum.EasingStyle.Back)
    end
    ui.showTab = showTab
    for i = 1, 6 do
        local tb = new("TextButton", { Text = tabNames[i], Size = UDim2.new(1 / 6, 0, 1, 0),
            Position = UDim2.new((i - 1) / 6, 0, 0, 0), BackgroundTransparency = 1, TextColor3 = C.sub,
            Font = FH, TextSize = 8, AutoButtonColor = false, ZIndex = 2 }, pill)
        tabBtns[i] = tb
        track(tb.Activated:Connect(function() showTab(i) end))
    end
    ui.badge = new("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -4, 0, 1), BackgroundColor3 = C.red, Visible = false, ZIndex = 4 }, tabBtns[2])
    corner(ui.badge, 8)
    ui.badgeText = text(ui.badge, { Text = "0", Size = UDim2.fromScale(1, 1), Font = FH, TextSize = 7,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5 })

    -- ========= หน้า CORE =========
    local main = pages[1]
    local hero = card(main, 158, 1, true)
    ui.pulse = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(53, 53),
        Size = UDim2.fromOffset(78, 78), BackgroundTransparency = 1 }, hero)
    corner(ui.pulse, 60)
    ui.pulseStroke = stroke(ui.pulse, C.red, 2, 0.5)
    ui.heroFan = makeFan(hero, 78, UDim2.fromOffset(14, 14))
    ui.orbit = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(53, 53),
        Size = UDim2.fromOffset(84, 84), BackgroundTransparency = 1 }, hero)
    ui.ticks = {}
    local tickRing = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(53, 53),
        Size = UDim2.fromOffset(106, 106), BackgroundTransparency = 1 }, hero)
    for i = 0, 39 do
        local holder = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = i * 9 }, tickRing)
        ui.ticks[i + 1] = new("Frame", { Size = UDim2.fromOffset(2, (i % 5 == 0) and 9 or 5),
            Position = UDim2.new(0.5, -1, 0, 0), BackgroundColor3 = C.dim, BorderSizePixel = 0 }, holder)
    end
    ui.tickLit = -1
    for i = 0, 2 do
        local holder = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = i * 120 }, ui.orbit)
        local dot = new("Frame", { Size = UDim2.fromOffset(5, 5), Position = UDim2.new(0.5, -2, 0, -2),
            BackgroundColor3 = (i == 0) and C.white or C.red, BorderSizePixel = 0 }, holder)
        corner(dot, 3)
    end
    local heroEdge = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, hero)
    corner(heroEdge, 10)
    ui.heroGrad = new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.red),
        ColorSequenceKeypoint.new(0.5, C.dred), ColorSequenceKeypoint.new(1, C.red) }) }, stroke(heroEdge, C.white, 2, 0.1))
    for _, c in ipairs({ { 0, 0, 1, 1 }, { 1, 0, -1, 1 }, { 0, 1, 1, -1 }, { 1, 1, -1, -1 } }) do
        local x, y = 7 + c[1] * 0, 7
        new("Frame", { Size = UDim2.fromOffset(14, 2), AnchorPoint = Vector2.new(c[1], c[2]),
            Position = UDim2.new(c[1], c[3] * 7, c[2], c[4] * 7), BackgroundColor3 = C.red, BorderSizePixel = 0 }, hero)
        new("Frame", { Size = UDim2.fromOffset(2, 14), AnchorPoint = Vector2.new(c[1], c[2]),
            Position = UDim2.new(c[1], c[3] * 7, c[2], c[4] * 7), BackgroundColor3 = C.red, BorderSizePixel = 0 }, hero)
    end
    ui.pct = text(hero, { Text = "0%", Size = UDim2.new(1, -130, 0, 38), Position = UDim2.new(0, 116, 0, 8),
        Font = FH, TextSize = 28, TextColor3 = C.red, TextStrokeColor3 = C.red, TextStrokeTransparency = 0.82 })
    text(hero, { Text = "COVERAGE", Size = UDim2.new(1, -130, 0, 14), Position = UDim2.new(0, 116, 0, 48),
        Font = FH, TextSize = 9, TextColor3 = C.sub })
    local chips = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -130, 0, 42),
        Position = UDim2.new(0, 116, 0, 66) }, hero)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder }, chips)
    local function chip(caption, ord)
        local f = new("Frame", { BackgroundColor3 = C.card2, Size = UDim2.new(1 / 3, -4, 1, 0), LayoutOrder = ord }, chips)
        corner(f, 7)
        local v = text(f, { Text = "-", Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0, 4), Font = FH,
            TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center })
        text(f, { Text = caption, Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 0, 26), Font = FH,
            TextSize = 7, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Center })
        return v
    end
    ui.tps = chip("SPEED", 1)
    ui.engine = chip("ENGINE", 2)
    ui.ping = chip("PING", 3)
    local segs = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -28, 0, 24),
        Position = UDim2.new(0, 14, 0, 120) }, hero)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder }, segs)
    ui.segs = {}
    for i = 1, GAUGE_SEGS do
        local sgm = new("Frame", { Size = UDim2.new(1 / GAUGE_SEGS, -3, 1, 0), BackgroundColor3 = C.dim,
            BorderSizePixel = 0, LayoutOrder = i }, segs)
        corner(sgm, 2)
        ui.segs[i] = sgm
    end
    ui.segLit = 0

    local statsRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 60), LayoutOrder = 2 }, main)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, statsRow)
    local function statTile(caption, color, ord)
        local f = new("Frame", { BackgroundColor3 = C.card, Size = UDim2.new(0.25, -5, 1, 0), LayoutOrder = ord }, statsRow)
        corner(f, 10)
        stroke(f, C.line, 1, 0.3)
        new("Frame", { Size = UDim2.new(1, -18, 0, 2), Position = UDim2.new(0, 9, 0, 0),
            BackgroundColor3 = color, BorderSizePixel = 0 }, f)
        local v = text(f, { Text = "0", Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0, 9),
            Font = FH, TextSize = 14, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Center })
        text(f, { Text = caption, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 38),
            Font = FH, TextSize = 8, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Center })
        return v
    end
    ui.sFound = statTile("FOUND", C.white, 1)
    ui.sDone = statTile("DONE", C.green, 2)
    ui.sApplied = statTile("APPLIED", C.red, 3)
    ui.sFail = statTile("FAIL", C.amber, 4)
    ui.cntLabels = { ui.sFound, ui.sDone, ui.sApplied, ui.sFail, ui.pct }
    ui.shown = { 0, 0, 0, 0, 0 }
    local spark = card(main, 92, 3)
    text(spark, { Text = "ACTIVITY  TPS HISTORY", Size = UDim2.new(1, -28, 0, 14), Position = UDim2.new(0, 14, 0, 8),
        Font = FH, TextSize = 8, TextColor3 = C.sub })
    ui.sparkMax = text(spark, { Text = "PEAK 0.0/s", Size = UDim2.new(1, -28, 0, 14), Position = UDim2.new(0, 14, 0, 8),
        Font = FH, TextSize = 8, TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Right })
    local sbox = new("Frame", { Size = UDim2.new(1, -28, 0, 52), Position = UDim2.new(0, 14, 0, 30), BackgroundTransparency = 1 }, spark)
    ui.spark, ui.sparkVals = {}, {}
    for i = 1, 30 do
        local bar = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 30, 0, 1, 0),
            Size = UDim2.new(1 / 30, -2, 0.04, 0), BackgroundColor3 = C.white, BorderSizePixel = 0 }, sbox)
        corner(bar, 2)
        gradient(bar, C.red, C.dred, 90)
        ui.spark[i], ui.sparkVals[i] = bar, 0
    end

    ui.bAll = makeButton(main, { text = "START  |  เริ่มเลย", color = C.white, font = FH, textSize = 15, stripes = true,
        size = UDim2.new(1, 0, 0, 54), order = 4, radius = 12, noRipple = true, onClick = function() ui.cbStartAll() end })
    ui.bAll.inst.TextStrokeColor3 = Color3.new(0, 0, 0)
    ui.bAll.inst.TextStrokeTransparency = 0.55
    local glowFrame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 10, 1, 10),
        Position = UDim2.new(0, -5, 0, -5) }, ui.bAll.inst)
    corner(glowFrame, 16)
    ui.startGlow = stroke(glowFrame, C.red, 4, 0.7)

    local stepRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), LayoutOrder = 5 }, main)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, stepRow)
    local function stepBtn(label, ord, cb)
        local b = makeButton(stepRow, { text = label, color = C.card2, size = UDim2.new(1 / 3, -4, 1, 0),
            order = ord, textSize = 13, radius = 10, onClick = cb })
        stroke(b.inst, C.red, 1, 0.5)
        return b
    end
    ui.b1 = stepBtn("1 SCAN\nดึงข้อความ", 1, function() ui.cbScan() end)
    ui.b2 = stepBtn("2 TRANSLATE\nแปล", 2, function() ui.cbTranslate() end)
    ui.b3 = stepBtn("3 APPLY\nแทนที่", 3, function() ui.cbApply() end)

    local rb = makeButton(main, { text = "RESTORE  |  คืนค่าเป็นต้นฉบับ", color = C.card, size = UDim2.new(1, 0, 0, 34),
        order = 6, textSize = 14, textColor = C.sub, radius = 10, onClick = function() ui.cbRestore() end })
    stroke(rb.inst, C.line, 1, 0.2)
    ui.autoToggle = makeToggle(main, 7, "AUTO MODE  โหมดอัตโนมัติ", "แปลเมนูและข้อความใหม่ให้เองทันที", false,
        function(v) ui.cbAuto(v) end)

    -- ========= หน้า CHAT =========
    local chat = pages[2]
    ui.tChat = makeToggle(chat, 1, "CHAT TRANSLATE", "แปลแชทของผู้เล่นคนอื่นแบบเรียลไทม์", State.chat, function(v)
        State.chat = v
        State.dirtySave = true
    end)
    local rcard = card(chat, 192, 2)
    text(rcard, { Text = "REPLY  ตอบเป็นภาษา", Size = UDim2.new(1, -160, 0, 28), Position = UDim2.new(0, 14, 0, 8),
        Font = FH, TextSize = 9, TextColor3 = C.sub, TextYAlignment = Enum.TextYAlignment.Center })
    ui.replyBtn = makeButton(rcard, { text = LANGS[State.replyIdx][2], color = C.card2, size = UDim2.new(0, 126, 0, 28),
        pos = UDim2.new(1, -138, 0, 8), textSize = 14, textColor = C.red, onClick = function() ui.cbPickReply() end })
    stroke(ui.replyBtn.inst, C.red, 1, 0.5)
    ui.replyBox = new("TextBox", { Size = UDim2.new(1, -26, 0, 52), Position = UDim2.new(0, 14, 0, 42),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "พิมพ์ข้อความที่อยากตอบ แล้วกด SEND",
        PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, MultiLine = true, TextWrapped = true,
        Font = FN, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        BorderSizePixel = 0 }, rcard)
    corner(ui.replyBox, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6) }, ui.replyBox)
    ui.replyOut = text(rcard, { Text = "คำแปลจะแสดงที่นี่", Size = UDim2.new(1, -26, 0, 40),
        Position = UDim2.new(0, 14, 0, 100), TextSize = 16, TextColor3 = C.green, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top })
    local rrow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 0, 34), Position = UDim2.new(0, 14, 0, 148) }, rcard)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, rrow)
    makeButton(rrow, { text = "TRANSLATE", color = C.card2, textColor = C.cyan, font = FH, textSize = 9,
        size = UDim2.new(1 / 3, -4, 1, 0), order = 1, radius = 8, onClick = function() ui.cbReply(false) end })
    makeButton(rrow, { text = "SEND", color = C.white, gradient = { C.red, C.red2 }, font = FH, textSize = 10,
        size = UDim2.new(1 / 3, -4, 1, 0), order = 2, radius = 8, onClick = function() ui.cbReply(true) end })
    makeButton(rrow, { text = "COPY", color = C.card2, font = FH, textSize = 9,
        size = UDim2.new(1 / 3, -4, 1, 0), order = 3, radius = 8, onClick = function() ui.cbReplyCopy() end })
    local qp = card(chat, 100, 3)
    text(qp, { Text = "QUICK  ประโยคสำเร็จรูป (กดแล้วแปลและส่งทันที)", Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.new(0, 14, 0, 8), Font = FH, TextSize = 8, TextColor3 = C.sub })
    local qgrid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 0, 62),
        Position = UDim2.new(0, 14, 0, 30) }, qp)
    new("UIGridLayout", { CellSize = UDim2.new(1 / 3, -5, 0, 28), CellPadding = UDim2.new(0, 6, 0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, qgrid)
    for i, ph in ipairs({ { "สวัสดี", "สวัสดี" }, { "ขอบคุณ", "ขอบคุณนะ" }, { "ขอโทษ", "ขอโทษนะ" },
        { "เทรดไหม?", "เทรดกันไหม" }, { "ช่วยหน่อย", "ช่วยหน่อยได้ไหม" }, { "ไปด้วยกัน", "ไปด้วยกันไหม" } }) do
        local qb = makeButton(qgrid, { text = ph[1], color = C.card2, textColor = C.red, size = UDim2.new(),
            order = i, textSize = 14, radius = 8, onClick = function()
                ui.replyBox.Text = ph[2]
                ui.cbReply(true)
            end })
        stroke(qb.inst, C.red, 1, 0.6)
    end
    ui.chatCount = text(chat, { Text = "LIVE CHAT", Size = UDim2.new(1, 0, 0, 16), Font = FH, TextSize = 9,
        TextColor3 = C.sub, LayoutOrder = 5 })
    ui.chatList = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 6 }, chat)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, ui.chatList)
    ui.chatEmpty = text(ui.chatList, { Text = "ยังไม่มีแชท (รอผู้เล่นคนอื่นพิมพ์)", Size = UDim2.new(1, 0, 0, 24),
        TextSize = 14, TextColor3 = C.sub, LayoutOrder = 1000000 })

    -- ========= หน้า LAB =========
    local lab = pages[3]
    local tcard = card(lab, 176, 1)
    ui.input = new("TextBox", { Size = UDim2.new(1, -26, 0, 32), Position = UDim2.new(0, 14, 0, 8),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "พิมพ์ข้อความเพื่อลองแปล...",
        PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, Font = FN, TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }, tcard)
    corner(ui.input, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ui.input)
    local chipRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 0, 26),
        Position = UDim2.new(0, 14, 0, 48) }, tcard)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
    for i, s in ipairs({ "Shop", "Buy now", "Collect 50 coins" }) do
        local cb = makeButton(chipRow, { text = s, color = C.card2, textColor = C.red, size = UDim2.new(1 / 3, -4, 1, 0),
            order = i, textSize = 14, radius = 7, onClick = function()
                ui.input.Text = s
                ui.cbQuick()
            end })
        stroke(cb.inst, C.red, 1, 0.6)
    end
    makeButton(tcard, { text = "TRANSLATE  |  แปลข้อความนี้", color = C.white, gradient = { C.red, C.red2 },
        size = UDim2.new(1, -26, 0, 32), pos = UDim2.new(0, 14, 0, 82), textSize = 15, radius = 8,
        onClick = function() ui.cbQuick() end })
    ui.result = text(tcard, { Text = "ผลลัพธ์จะแสดงที่นี่", Size = UDim2.new(1, -26, 0, 48),
        Position = UDim2.new(0, 14, 0, 124), TextSize = 17, TextColor3 = C.green, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top })

    local icard = card(lab, 238, 2)
    ui.inspBtn = makeButton(icard, { text = "INSPECT  |  แตะตรวจข้อความ", color = C.card2, textColor = C.cyan,
        size = UDim2.new(1, -26, 0, 34), pos = UDim2.new(0, 14, 0, 10), textSize = 15, radius = 8,
        onClick = function() ui.cbInspectToggle() end })
    stroke(ui.inspBtn.inst, C.cyan, 1, 0.5)
    ui.inspInfo = text(icard, { Text = "กดปุ่มด้านบน แล้วแตะข้อความในเกมที่อยากตรวจ (ควรกด SCAN ก่อน)",
        Size = UDim2.new(1, -26, 0, 96), Position = UDim2.new(0, 14, 0, 52), TextSize = 14, TextColor3 = C.sub,
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
    ui.inspEdit = new("TextBox", { Size = UDim2.new(1, -26, 0, 32), Position = UDim2.new(0, 14, 0, 154),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "พิมพ์คำแปลที่ต้องการ แล้วกด SAVE",
        PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, Font = FN, TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, BorderSizePixel = 0 }, icard)
    corner(ui.inspEdit, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ui.inspEdit)
    local inspRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 0, 34),
        Position = UDim2.new(0, 14, 0, 198) }, icard)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, inspRow)
    local function inspAct(label, color, ord, cb)
        local b = makeButton(inspRow, { text = label, color = color, size = UDim2.new(1 / 3, -4, 1, 0), order = ord,
            textSize = 13, radius = 8, font = FH, onClick = cb })
        return b
    end
    inspAct("TRANS", C.red, 1, function() ui.cbInspTranslate() end)
    inspAct("SAVE", C.card2, 2, function() ui.cbInspDict() end)
    inspAct("IGNORE", C.card2, 3, function() ui.cbInspIgnore() end)

    text(lab, { Text = "LIVE FEED", Size = UDim2.new(1, 0, 0, 16), Font = FH, TextSize = 9,
        TextColor3 = C.sub, LayoutOrder = 3 })
    ui.feedList = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 4 }, lab)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, ui.feedList)
    ui.feedEmpty = text(ui.feedList, { Text = "ยังไม่มีรายการ กด START ที่หน้า CORE", Size = UDim2.new(1, 0, 0, 24),
        TextSize = 14, TextColor3 = C.sub, LayoutOrder = 1000000 })

    -- ========= หน้า DICT =========
    local dict = pages[4]
    local dcard = card(dict, 152, 1)
    local function inputBox(ph, y)
        local tb = new("TextBox", { Size = UDim2.new(1, -26, 0, 30), Position = UDim2.new(0, 14, 0, y),
            BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = ph, PlaceholderColor3 = C.sub,
            Text = "", ClearTextOnFocus = false, Font = FN, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0 }, dcard)
        corner(tb, 8)
        new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, tb)
        return tb
    end
    ui.gEn = inputBox("ข้อความต้นฉบับ (เช่น Gems)", 8)
    ui.gTh = inputBox("คำแปลที่ต้องการ (เช่น เพชร)", 44)
    makeButton(dcard, { text = "ADD  |  เพิ่มคำ", color = C.white, gradient = { C.red, C.red2 },
        size = UDim2.new(1, -26, 0, 30), pos = UDim2.new(0, 14, 0, 80), textSize = 15, radius = 8,
        onClick = function() ui.cbGlossAdd() end })
    ui.gMsg = text(dcard, { Text = "คำในพจนานุกรมจะถูกใช้แทนคำแปลอัตโนมัติเสมอ", Size = UDim2.new(1, -26, 0, 32),
        Position = UDim2.new(0, 14, 0, 116), TextSize = 13, TextColor3 = C.sub, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top })
    ui.tBuiltin = makeToggle(dict, 2, "คำศัพท์เกมสำเร็จรูป", "Shop, Quest, Inventory ฯลฯ (เฉพาะแปลเป็นไทย)", State.builtin,
        function(v)
            State.builtin = v
            State.dirtySave = true
            ui.cbReapply()
        end)
    local xcard = card(dict, 222, 3)
    ui.xferBox = new("TextBox", { Size = UDim2.new(1, -26, 0, 84), Position = UDim2.new(0, 14, 0, 8),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "วางรายการคำ (EN แล้ว TAB แล้ว คำแปล) หรือโค้ดสำรอง RT5:... ที่นี่",
        PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, MultiLine = true, TextWrapped = true,
        Font = FN, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        ClipsDescendants = true, BorderSizePixel = 0 }, xcard)
    corner(ui.xferBox, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6) }, ui.xferBox)
    local function xbtn(label, x, y, cb, accent)
        return makeButton(xcard, { text = label, color = accent and C.white or C.card2, gradient = accent and { C.red, C.red2 } or nil,
            font = FH, textSize = 9, size = UDim2.new(0.5, -20, 0, 32), pos = UDim2.new(x, x == 0 and 14 or 6, 0, y),
            radius = 8, onClick = cb })
    end
    xbtn("EXPORT LIST", 0, 100, function() ui.cbXferExport() end)
    xbtn("IMPORT LIST", 0.5, 100, function() ui.cbXferImport() end, true)
    xbtn("BACKUP CODE", 0, 138, function() ui.cbBackup() end)
    xbtn("RESTORE CODE", 0.5, 138, function() ui.cbRestoreCode() end)
    ui.xferMsg = text(xcard, { Text = "นำเข้า/ส่งออกพจนานุกรม หรือสร้างโค้ดสำรองทั้งหมดเป็นข้อความชุดเดียว",
        Size = UDim2.new(1, -26, 0, 36), Position = UDim2.new(0, 14, 0, 178), TextSize = 13, TextColor3 = C.sub,
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })

    local pcard = card(dict, 118, 4)
    text(pcard, { Text = "GAME PACKS  แพ็กคำศัพท์ประจำเกม (ไทย)", Size = UDim2.new(1, -26, 0, 16),
        Position = UDim2.new(0, 14, 0, 8), Font = FH, TextSize = 8, TextColor3 = C.sub })
    local prow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 0, 30), Position = UDim2.new(0, 14, 0, 28) }, pcard)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder }, prow)
    for i, label in ipairs({ "PET SIM", "BLOX FRUITS", "TOWER DEF" }) do
        makeButton(prow, { text = label, color = C.card2, textColor = C.red, font = FH, textSize = 8,
            size = UDim2.new(1 / 3, -4, 1, 0), order = i, radius = 8, onClick = function() ui.cbPack(i) end })
    end
    ui.packUrl = new("TextBox", { Size = UDim2.new(1, -112, 0, 30), Position = UDim2.new(0, 14, 0, 70),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "ลิงก์แพ็กคำศัพท์ (JSON หรือข้อความ)",
        PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, Font = FN, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, BorderSizePixel = 0 }, pcard)
    corner(ui.packUrl, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ui.packUrl)
    makeButton(pcard, { text = "LOAD", color = C.white, gradient = { C.red, C.red2 }, font = FH, textSize = 9,
        size = UDim2.new(0, 84, 0, 30), pos = UDim2.new(1, -98, 0, 70), radius = 8, onClick = function() ui.cbPackUrl() end })

    ui.gCount = text(dict, { Text = "DICTIONARY 0", Size = UDim2.new(1, 0, 0, 16), Font = FH, TextSize = 9,
        TextColor3 = C.sub, LayoutOrder = 5 })
    ui.glossList = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 6 }, dict)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, ui.glossList)
    ui.glossEmpty = text(ui.glossList, { Text = "ยังไม่มีคำในพจนานุกรม", Size = UDim2.new(1, 0, 0, 24),
        TextSize = 14, TextColor3 = C.sub, LayoutOrder = 1000000 })

    -- ========= หน้า LOG =========
    local logp = pages[5]
    local lscard = card(logp, 50, 1)
    ui.logSearch = new("TextBox", { Size = UDim2.new(1, -26, 0, 32), Position = UDim2.new(0, 14, 0, 9),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "ค้นหาในประวัติการแปล...",
        PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, Font = FN, TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }, lscard)
    corner(ui.logSearch, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ui.logSearch)
    local logStamp = 0
    track(ui.logSearch:GetPropertyChangedSignal("Text"):Connect(function()
        logStamp = logStamp + 1
        local my = logStamp
        task.delay(0.3, function()
            if my == logStamp and ui.refreshLog then ui.refreshLog() end
        end)
    end))
    ui.logCount = text(logp, { Text = "HISTORY", Size = UDim2.new(1, 0, 0, 16), Font = FH, TextSize = 9,
        TextColor3 = C.sub, LayoutOrder = 2 })
    ui.logList = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3 }, logp)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, ui.logList)
    ui.logEmpty = text(ui.logList, { Text = "ยังไม่มีประวัติการแปล", Size = UDim2.new(1, 0, 0, 24),
        TextSize = 14, TextColor3 = C.sub, LayoutOrder = 1000000 })

    -- ========= หน้า TUNE =========
    local tune = pages[6]
    local lf = card(tune, 50, 1)
    rowTexts(lf, "ภาษาปลายทาง", "ตรวจภาษาต้นฉบับให้อัตโนมัติ (" .. #LANGS .. " ภาษา)", 150)
    ui.langBtn = makeButton(lf, { text = LANGS[State.langIdx][2], color = C.card2, size = UDim2.new(0, 126, 0, 28),
        pos = UDim2.new(1, -138, 0.5, -14), textSize = 14, textColor = C.red, onClick = function() ui.cbPickLang() end })
    stroke(ui.langBtn.inst, C.red, 1, 0.5)
    local tf = card(tune, 50, 2)
    rowTexts(tf, "THEME  ธีมสี", "เปลี่ยนสีทั้ง UI ได้ทันที 6 แบบ", 150)
    ui.themeBtn = makeButton(tf, { text = THEMES[State.theme].name, color = C.card2, size = UDim2.new(0, 126, 0, 28),
        pos = UDim2.new(1, -138, 0.5, -14), textSize = 12, textColor = C.red, onClick = function() ui.cbPickTheme() end })
    stroke(ui.themeBtn.inst, C.red, 1, 0.5)
    sectionTitle(tune, "MODES", 7)
    ui.tSafe = makeToggle(tune, 8, "SAFE MODE  โหมดป้องกัน", "ไม่แตะข้อความตัวเลข/ตัวย่อ เช่น 1.2M, x2, 5K", State.safe,
        function(v)
            State.safe = v
            State.dirtySave = true
            ui.cbSafeChanged()
        end)
    ui.tLite = makeToggle(tune, 9, "LITE MODE  ประหยัดเครื่อง", "ปิดฝุ่นไฟ/สแกนไลน์ ลดแอนิเมชัน", State.lite,
        function(v) ui.cbLite(v) end)
    ui.tOffline = makeToggle(tune, 10, "OFFLINE  ออฟไลน์", "ใช้เฉพาะแคช/พจนานุกรม ไม่ยิงเน็ต", State.offline,
        function(v) ui.cbOffline(v) end)
    ui.tHL = makeToggle(tune, 11, "HIGHLIGHT  ไฮไลต์", "ขอบสี เขียว=แปลแล้ว เหลือง=รอแปล แดง=พลาด", State.highlight,
        function(v) ui.cbHighlight(v) end)
    ui.tTap = makeToggle(tune, 12, "TAP TRANSLATE  แตะดูคำแปล", "แตะข้อความในเกมเพื่อดูคำแปลแบบป๊อปอัป", State.tapTr,
        function(v) ui.cbTap(v) end)
    sectionTitle(tune, "SCAN", 13)
    sectionTitle(tune, "TOOLS", 19)
    local qcard = card(tune, 66, 20)
    text(qcard, { Text = "MYMEMORY QUOTA", Size = UDim2.new(0.5, 0, 0, 16), Position = UDim2.new(0, 14, 0, 8),
        Font = FH, TextSize = 8, TextColor3 = C.sub })
    ui.quotaText = text(qcard, { Text = "0 / 5000", Size = UDim2.new(1, -28, 0, 16), Position = UDim2.new(0, 14, 0, 8),
        Font = FH, TextSize = 8, TextXAlignment = Enum.TextXAlignment.Right })
    local qbar = new("Frame", { Size = UDim2.new(1, -28, 0, 8), Position = UDim2.new(0, 14, 0, 30),
        BackgroundColor3 = C.dim, BorderSizePixel = 0 }, qcard)
    corner(qbar, 4)
    ui.quotaFill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.white, BorderSizePixel = 0 }, qbar)
    corner(ui.quotaFill, 4)
    gradient(ui.quotaFill, C.red, C.red2, 0)
    ui.reqText = text(qcard, { Text = "REQ  G:0  L:0  M:0", Size = UDim2.new(1, -28, 0, 14),
        Position = UDim2.new(0, 14, 0, 44), Font = FH, TextSize = 8, TextColor3 = C.sub })
    makeActionRow(tune, 25, "ข้อมูลวินิจฉัย", "คัดลอกรายงานสถานะ/ข้อผิดพลาด (ไว้ส่งให้ผู้ช่วย)", "DIAG", C.card2, function() ui.cbDiag() end)
    makeActionRow(tune, 26, "มีอะไรใหม่", "ดูรายการฟีเจอร์ของเวอร์ชันนี้", "NEW", C.card2, function() ui.cbChangelog() end)
    ui.cEngine = makeCycle(tune, 3, "ตัวแปล", "อัตโนมัติ = Google แล้วสำรอง MyMemory",
        function() return ENGINES[State.engineIdx][2] end, function()
            State.engineIdx = State.engineIdx % #ENGINES + 1
            State.dirtySave = true
        end)
    ui.cSpeed = makeCycle(tune, 4, "ความเร็วแปล", "ปกติ 4 / เร็ว 8 / โหด 14 ตัวพร้อมกัน",
        function() return SPEEDS[State.speedIdx][2] .. " (" .. SPEEDS[State.speedIdx][1] .. ")" end, function()
            State.speedIdx = State.speedIdx % #SPEEDS + 1
            State.dirtySave = true
        end)
    ui.cDisplay = makeCycle(tune, 5, "รูปแบบการแสดง", "แทนที่ หรือ แปล (ต้นฉบับ)",
        function() return DISPLAYS[State.display] end, function() ui.cbDisplay() end)
    ui.cScale = makeCycle(tune, 6, "ขนาดหน้าต่าง", "ย่อ/ขยาย UI ให้พอดีหน้าจอ",
        function() return math.floor(SCALES[State.scaleIdx] * 100) .. "%" end, function()
            State.scaleIdx = State.scaleIdx % #SCALES + 1
            tween(ui.scale, 0.2, { Scale = SCALES[State.scaleIdx] })
            State.dirtySave = true
        end)
    ui.tWorld = makeToggle(tune, 14, "สแกนข้อความในโลกเกม", "SurfaceGui / BillboardGui ใน Workspace", State.world,
        function(v)
            State.world = v
            State.dirtySave = true
            setWorldListener()
        end)
    ui.tExternal = makeToggle(tune, 15, "แปล UI ของสคริปต์อื่น", "สแกน gethui / CoreGui (สคริปต์ฮับต่างๆ)", State.external,
        function(v)
            State.external = v
            State.dirtySave = true
            setExternalListener()
        end)
    ui.tDeep = makeToggle(tune, 16, "สแกนลึก", "ReplicatedStorage + UI ที่ซ่อนใน nil", State.deep, function(v)
        State.deep = v
        State.dirtySave = true
    end)
    ui.tFont = makeToggle(tune, 17, "ฟอนต์รองรับภาษาไทย", "เปลี่ยนฟอนต์ข้อความที่แปลเป็น SourceSans", State.fontFix,
        function(v)
            State.fontFix = v
            State.dirtySave = true
            ui.cbReapply()
        end)
    ui.tFit = makeToggle(tune, 18, "ปรับขนาดตัวอักษรให้พอดี", "ย่อฟอนต์อัตโนมัติถ้าคำแปลยาวจนล้นกล่อง", State.autoFit,
        function(v)
            State.autoFit = v
            State.dirtySave = true
            ui.cbReapply()
        end)

    makeActionRow(tune, 21, "เช็กอัปเดต", HUB.updateUrl ~= "" and ("เวอร์ชันปัจจุบัน v" .. VERSION) or "ฮับนี้ยังไม่ได้ตั้งลิงก์อัปเดต",
        "CHECK", C.card2, function() ui.cbCheckUpdate() end)
    ui.tAutoUpd = makeToggle(tune, 22, "อัปเดตอัตโนมัติ", "เช็กเวอร์ชันจากลิงก์ของฮับทุกครั้งที่เปิด", State.autoUpdate,
        function(v)
            State.autoUpdate = v
            State.dirtySave = true
        end)

    -- ===== PRO SYSTEM =====
    sectionTitle(tune, "PRO", 30)
    ui.tAutoLite = makeToggle(tune, 31, "AUTO LITE  ลดภาระอัตโนมัติ", "FPS ต่ำต่อเนื่องแล้วเปิด LITE MODE ให้เอง",
        State.autoLite, function(v)
            State.autoLite = v
            State.dirtySave = true
        end)
    local mcard = card(tune, 106, 32)
    text(mcard, { Text = "MYMEMORY EMAIL  เพิ่มโควตาต่อวัน", Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.new(0, 14, 0, 8), Font = FH, TextSize = 8, TextColor3 = C.sub })
    ui.mmEmailBox = new("TextBox", { Size = UDim2.new(1, -112, 0, 30), Position = UDim2.new(0, 14, 0, 30),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "your@email.com", PlaceholderColor3 = C.sub,
        Text = State.mmEmail, ClearTextOnFocus = false, Font = FN, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        ClipsDescendants = true, BorderSizePixel = 0 }, mcard)
    corner(ui.mmEmailBox, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ui.mmEmailBox)
    makeButton(mcard, { text = "SAVE", color = C.white, gradient = { C.red, C.red2 }, font = FH, textSize = 9,
        size = UDim2.new(0, 84, 0, 30), pos = UDim2.new(1, -98, 0, 30), radius = 8,
        onClick = function() ui.cbMmEmail() end })
    ui.mmEmailMsg = text(mcard, { Text = "ใส่อีเมลจริงเพื่อขยายโควตาเป็น 50,000 ตัวอักษร/วัน", Size = UDim2.new(1, -28, 0, 30),
        Position = UDim2.new(0, 14, 0, 66), TextSize = 12, TextColor3 = C.sub, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top })
    local pcard2 = card(tune, 124, 33)
    text(pcard2, { Text = "PROTECTED  คำที่ไม่ต้องแปล (คั่นด้วย , )", Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.new(0, 14, 0, 8), Font = FH, TextSize = 8, TextColor3 = C.sub })
    ui.protBox = new("TextBox", { Size = UDim2.new(1, -26, 0, 52), Position = UDim2.new(0, 14, 0, 28),
        BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = "เช่น Dragon, Beli, Blox Fruit",
        PlaceholderColor3 = C.sub, Text = table.concat(State.prot, ", "), ClearTextOnFocus = false, Font = FN,
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        MultiLine = true, TextWrapped = true, ClipsDescendants = true, BorderSizePixel = 0 }, pcard2)
    corner(ui.protBox, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6) }, ui.protBox)
    makeButton(pcard2, { text = "SAVE  |  บันทึกคำที่ไม่ต้องแปล", color = C.white, gradient = { C.red, C.red2 },
        font = FH, textSize = 9, size = UDim2.new(1, -26, 0, 30), pos = UDim2.new(0, 14, 0, 86), radius = 8,
        onClick = function() ui.cbProt() end })
    local hcard = card(tune, 86, 34)
    text(hcard, { Text = "ENGINE HEALTH", Size = UDim2.new(1, -28, 0, 16), Position = UDim2.new(0, 14, 0, 8),
        Font = FH, TextSize = 8, TextColor3 = C.sub })
    ui.healthText = text(hcard, { Text = "-", Size = UDim2.new(1, -28, 0, 54), Position = UDim2.new(0, 14, 0, 26),
        TextSize = 12, TextColor3 = C.text, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
    makeActionRow(tune, 35, "ดิสคอส", "คัดลอกลิงก์เชิญเข้ากลุ่ม", "COPY", C.card2, function() ui.cbDiscord() end)
    makeActionRow(tune, 36, "ความเป็นส่วนตัว", "ดูว่าสคริปต์ส่งข้อมูลอะไรออกไปบ้าง", "INFO", C.card2, function() ui.cbPrivacy() end)
    makeActionRow(tune, 23, "ส่งออกคำแปล", "คัดลอกรายการ ต้นฉบับ => คำแปล", "COPY", C.card2, function() ui.cbExport() end)
    makeActionRow(tune, 24, "ล้างแคชคำแปล", "ลบคำแปลของภาษานี้ (เฉพาะเกมนี้)", "CLEAR", C.amber, function() ui.cbClear() end)
    makeActionRow(tune, 98, "ปิดสคริปต์", "คืนค่าต้นฉบับและปิดหน้าต่าง", "EXIT", C.red, function() ui.cbShutdown() end)
    text(tune, { Text = HUB.name:upper() .. " v" .. VERSION .. (canFS and "  |  SAVE ON" or "  |  SAVE OFF"),
        Size = UDim2.new(1, 0, 0, 16), Font = FH, TextSize = 9, TextColor3 = C.sub, LayoutOrder = 99,
        TextXAlignment = Enum.TextXAlignment.Center })

    showTab(1)

    -- ===== ป๊อปอัปแจ้งเตือน =====
    ui.toast = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, math.min(WIN_W, 320), 0, 40),
        Position = UDim2.new(0.5, 0, 0, -60), BackgroundColor3 = C.panel, Visible = false, ZIndex = 50 }, gui)
    corner(ui.toast, 12)
    stroke(ui.toast, C.red, 1.5, 0.15)
    ui.toastBar = new("Frame", { Size = UDim2.new(0, 4, 1, -14), Position = UDim2.new(0, 8, 0, 7),
        BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 51 }, ui.toast)
    corner(ui.toastBar, 2)
    ui.toastLife = new("Frame", { Size = UDim2.new(1, -16, 0, 2), Position = UDim2.new(0, 8, 1, -4),
        BackgroundColor3 = C.red, BorderSizePixel = 0, ZIndex = 51 }, ui.toast)
    ui.toastText = text(ui.toast, { Text = "", Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 22, 0, 0),
        TextSize = 15, Font = FB, ZIndex = 51, TextTruncate = Enum.TextTruncate.AtEnd })

    ui.tip = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.new(0, 0, 0, 0), BackgroundColor3 = C.panel, Visible = false, ZIndex = 60 }, gui)
    corner(ui.tip, 10)
    stroke(ui.tip, C.red, 1.5, 0.1)
    new("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 11) }, ui.tip)
    ui.tipText = text(ui.tip, { Text = "", Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY,
        TextWrapped = true, TextSize = 17, Font = FB, ZIndex = 61 })
    new("UISizeConstraint", { MaxSize = Vector2.new(240, 400) }, ui.tipText)

    -- ===== ปุ่มลอยตอนปิดหน้าต่าง =====
    ui.chip = new("TextButton", { Text = "SK", Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 10, 0.5, -25),
        BackgroundColor3 = C.bg, TextColor3 = C.red, Font = FH, TextSize = 12, AutoButtonColor = false,
        Visible = false }, gui)
    corner(ui.chip, 25)
    ui.chipStroke = stroke(ui.chip, C.red, 2.5, 0)
    ui.chipGrad = new("UIGradient", { Color = ui.rgb.Color }, ui.chipStroke)
    ui.chipSwap = makeButton(ui.chip, { text = "A/B", color = C.card2, font = FH, textSize = 9,
        size = UDim2.new(1, 0, 0, 24), pos = UDim2.new(0, 0, 1, 8), radius = 12, onClick = function() ui.cbSwap() end })
    stroke(ui.chipSwap.inst, C.red, 1.5, 0.2)
    local cdrag, cstart, cabs, chipMoved = false, nil, nil, false
    track(ui.chip.InputBegan:Connect(function(input)
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            cdrag, cstart, cabs, chipMoved = true, input.Position, ui.chip.AbsolutePosition, false
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        local ut = input.UserInputType
        if cdrag and (ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch) then
            local d = input.Position - cstart
            if d.Magnitude > 8 then chipMoved = true end
            if chipMoved then
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(900, 500)
                ui.chip.Position = UDim2.fromOffset(math.clamp(cabs.X + d.X, 0, vp.X - 50),
                    math.clamp(cabs.Y + d.Y, 0, vp.Y - 90))
            end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then cdrag = false end
    end))
    track(ui.chip.Activated:Connect(function()
        if chipMoved then
            chipMoved = false
            return
        end
        ui.chip.Visible = false
        root.Visible = true
    end))
    track(closeBtn.Activated:Connect(function()
        root.Visible = false
        ui.chip.Visible = true
    end))
    local minimized = false
    track(miniBtn.Activated:Connect(function()
        minimized = not minimized
        pagesHolder.Visible, stat.Visible, dock.Visible = not minimized, not minimized, not minimized
        tween(root, 0.2, { Size = UDim2.new(0, WIN_W, 0, minimized and HEAD_H or WIN_H) })
    end))
    ui.toggleWindow = function()
        if root.Visible then
            root.Visible = false
            ui.chip.Visible = true
        else
            root.Visible = true
            ui.chip.Visible = false
        end
    end

    -- ===== ลากหน้าต่าง =====
    local dragging, dragInput, dragStart, startX, startY = false, nil, nil, 0, 0
    track(head.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragInput, dragStart = true, input, input.Position
            startX, startY = root.Position.X.Offset, root.Position.Y.Offset
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(900, 500)
            root.Position = UDim2.fromOffset(
                math.clamp(startX + d.X, -WIN_W + 90, vp.X - 90), math.clamp(startY + d.Y, 0, vp.Y - 50))
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))

    -- ===== หน้าจอเปิดเครื่อง (boot splash) =====
    local splash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, ZIndex = 45, Active = true }, root)
    ui.splash = splash
    ui.splashFan = makeFan(splash, 84, UDim2.new(0.5, -42, 0.5, -96))
    text(splash, { Text = "桜", Size = UDim2.new(1, 0, 0, 170), Position = UDim2.new(0, 0, 0.5, -160), Font = FB,
        TextSize = 150, TextColor3 = C.red, TextTransparency = 0.88, TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 0 })
    ui.splashTitle = text(splash, { Text = HUB.name, Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0.5, 6),
        Font = Enum.Font.Fondamento, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 46 })
    scramble(ui.splashTitle, HUB.name, 0.9)
    text(splash, { Text = "BLOOMING  v" .. VERSION, Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0.5, 38), Font = FH, TextSize = 8, TextColor3 = C.red,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 46 })
    local sbar = new("Frame", { Size = UDim2.new(0.5, 0, 0, 4), Position = UDim2.new(0.25, 0, 0.5, 64),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 46 }, splash)
    corner(sbar, 2)
    local sfill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 47 }, sbar)
    corner(sfill, 2)
    gradient(sfill, C.red, C.red2, 0)
    tween(sfill, 1.1, { Size = UDim2.new(1, 0, 1, 0) })
    task.delay(1.25, function()
        local sp = ui.splash
        if not sp then return end
        for _, d in ipairs(sp:GetDescendants()) do
            if d:IsA("GuiObject") then tween(d, 0.35, { BackgroundTransparency = 1 }) end
            if d:IsA("TextLabel") then tween(d, 0.35, { TextTransparency = 1 }) end
            if d:IsA("UIStroke") then tween(d, 0.35, { Transparency = 1 }) end
        end
        tween(sp, 0.35, { BackgroundTransparency = 1 })
        task.delay(0.3, function() scramble(ui.title, HUB.name, 0.6) end)
        task.delay(0.45, function()
            ui.splash = nil
            pcall(function() sp:Destroy() end)
        end)
    end)

    -- ===== แอนิเมชันรวม (ขอบ RGB, พัดลม, ฝุ่นไฟ, สแกนไลน์, เรืองแสง, FPS) =====
    local scan = new("Frame", { Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = C.red, BorderSizePixel = 0,
        ZIndex = 20, Position = UDim2.new(0, 0, 0, -90) }, root)
    new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.85, 0.93), NumberSequenceKeypoint.new(1, 1) }) }, scan)
    ui.scan = scan
    local rgbRot, fanRot, clock, emberAcc, fpsAcc, fpsFrames, liteAcc, eqAcc = 0, 0, 0, 0, 0, 0, 0, 0
    ui.fps = 60
    track(RunService.RenderStepped:Connect(function(dt)
        fpsAcc, fpsFrames = fpsAcc + dt, fpsFrames + 1
        if fpsAcc >= 0.5 then
            ui.fps = math.floor(fpsFrames / fpsAcc + 0.5)
            fpsAcc, fpsFrames = 0, 0
        end
        if not root.Visible then
            ui.chipGrad.Rotation = (ui.chipGrad.Rotation + dt * 120) % 360
            return
        end
        if State.lite then
            liteAcc = liteAcc + dt
            if liteAcc < 0.12 then return end
            dt, liteAcc = liteAcc, 0
        end
        clock = clock + dt
        local busy = State.running or State.scanning
        rgbRot = (rgbRot + dt * (busy and 260 or 50)) % 360
        fanRot = (fanRot + dt * (busy and 1100 or 160)) % 360
        ui.rgb.Rotation = rgbRot
        ui.fan.Rotation = fanRot
        ui.heroFan.Rotation = -fanRot
        ui.startGlow.Transparency = 0.55 + 0.35 * math.sin(clock * 3.4)
        ui.indGlow.Transparency = 0.45 + 0.3 * math.sin(clock * 3)
        ui.heroGrad.Rotation = rgbRot
        local tg, sh = ui.tgt, ui.shown
        if tg then
            for i = 1, 5 do
                local d = tg[i] - sh[i]
                if d ~= 0 then
                    sh[i] = (math.abs(d) < 0.5) and tg[i] or (sh[i] + d * math.min(1, dt * 9))
                    local v = math.floor(sh[i] + 0.5)
                    local txt = (i == 5) and (v .. "%") or tostring(v)
                    local lab = ui.cntLabels[i]
                    if lab.Text ~= txt then lab.Text = txt end
                end
            end
        end
        eqAcc = eqAcc + dt
        if eqAcc >= 0.066 and #ui.eq > 0 then
            eqAcc = 0
            local amp = busy and 1 or 0.28
            for _, e in ipairs(ui.eq) do
                e.f.Size = UDim2.fromOffset(3, 3 + math.floor(16 * amp * math.abs(math.sin(clock * e.sp + e.ph))))
            end
        end
        if State.lite then return end
        ui.orbit.Rotation = (clock * (busy and 240 or 70)) % 360
        ui.orbs[1].Position = UDim2.fromScale(0.2 + 0.12 * math.sin(clock * 0.21), 0.3 + 0.08 * math.cos(clock * 0.17))
        ui.orbs[2].Position = UDim2.fromScale(0.85 + 0.1 * math.cos(clock * 0.19), 0.8 + 0.07 * math.sin(clock * 0.23))
        ui.grid.Position = UDim2.new(0, 0, 0, -60 + (clock * 12) % ui.gridSp)
        if ui.splash then ui.splashFan.Rotation = (clock * 600) % 360 end
        local k = (clock * 0.7) % 1
        ui.pulse.Size = UDim2.fromOffset(78 + 36 * k, 78 + 36 * k)
        ui.pulseStroke.Transparency = 0.3 + 0.7 * k
        ui.sweep.Position = UDim2.new(0, ((clock * 160) % (WIN_W + 160)) - 80, 0, 0)
        scan.Position = UDim2.new(0, 0, 0, ((clock * 55) % (WIN_H + 180)) - 90)
        emberAcc = emberAcc + dt
        if emberAcc >= 0.05 then
            for _, e in ipairs(ui.embers) do
                e.y = e.y + e.sp * emberAcc
                if e.y > 1.05 then
                    e.y, e.x = -0.05, math.random()
                end
                e.f.Position = UDim2.new(e.x + 0.03 * math.sin(clock * e.sw + e.ph), 0, e.y, 0)
                e.f.Rotation = (clock * e.rs + e.ph * 57) % 360
                e.f.BackgroundTransparency = 0.5 + 0.3 * math.sin(clock * 1.5 + e.ph)
            end
            emberAcc = 0
        end
    end))
end

buildUi()

local function updateSubtitle()
    ui.sub.Text = "AUTO > " .. LANGS[State.langIdx][1]:upper() .. "  |  V" .. VERSION
    ui.chip.Text = "SK"
end
updateSubtitle()

-- ============================================================
--  ฟีด / แชท / พจนานุกรม (รายการใน UI)
-- ============================================================
local feedSeq, feedRows = 0, {}
local function addFeedRow(src, tr)
    feedSeq = feedSeq + 1
    ui.feedEmpty.Visible = false
    local f = new("Frame", { BackgroundColor3 = C.card, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = -feedSeq }, ui.feedList)
    corner(f, 10)
    stroke(f, C.line, 1, 0.35)
    new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10) }, f)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, f)
    text(f, { Text = src, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
        TextSize = 14, TextColor3 = C.sub, LayoutOrder = 1 })
    text(f, { Text = tr, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
        TextSize = 17, Font = FB, LayoutOrder = 2 })
    feedRows[#feedRows + 1] = f
    if #feedRows > 50 then table.remove(feedRows, 1):Destroy() end
end

local chatSeq, chatRows, chatQueue = 0, {}, {}
local function addChatRow(name, src, tr)
    chatSeq = chatSeq + 1
    ui.chatEmpty.Visible = false
    local f = new("Frame", { BackgroundColor3 = C.card, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = -chatSeq }, ui.chatList)
    corner(f, 10)
    stroke(f, C.cyan, 1, 0.7)
    new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10) }, f)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, f)
    text(f, { Text = trunc(name, 20):upper(), Size = UDim2.new(1, 0, 0, 14), Font = FH, TextSize = 8,
        TextColor3 = C.cyan, LayoutOrder = 1 })
    text(f, { Text = src, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
        TextSize = 14, TextColor3 = C.sub, LayoutOrder = 2 })
    text(f, { Text = tr, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
        TextSize = 17, Font = FB, LayoutOrder = 3 })
    chatRows[#chatRows + 1] = f
    if #chatRows > 40 then table.remove(chatRows, 1):Destroy() end
    ui.chatCount.Text = "LIVE CHAT  " .. chatSeq
    if ui.curTab ~= 2 and ui.badge then
        ui.chatUnread = (ui.chatUnread or 0) + 1
        ui.badge.Visible = true
        ui.badgeText.Text = tostring(math.min(ui.chatUnread, 99))
    end
end

local function refreshGlossary()
    for _, ch in ipairs(ui.glossList:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    local g = glossFor()
    local keys = {}
    for k in pairs(g) do keys[#keys + 1] = k end
    table.sort(keys)
    ui.glossEmpty.Visible = (#keys == 0)
    ui.gCount.Text = ("DICTIONARY  %d"):format(#keys)
    for i = 1, math.min(#keys, 60) do
        local k = keys[i]
        local f = new("Frame", { BackgroundColor3 = C.card, Size = UDim2.new(1, 0, 0, 48), LayoutOrder = i }, ui.glossList)
        corner(f, 10)
        stroke(f, C.line, 1, 0.35)
        text(f, { Text = k, Size = UDim2.new(1, -54, 0, 18), Position = UDim2.new(0, 12, 0, 5), TextSize = 14,
            TextColor3 = C.sub, TextTruncate = Enum.TextTruncate.AtEnd })
        text(f, { Text = tostring(g[k]), Size = UDim2.new(1, -54, 0, 20), Position = UDim2.new(0, 12, 0, 23),
            TextSize = 17, Font = FB, TextTruncate = Enum.TextTruncate.AtEnd })
        makeButton(f, { text = "X", color = C.dred, size = UDim2.new(0, 30, 0, 30), pos = UDim2.new(1, -40, 0.5, -15),
            font = FH, textSize = 11, radius = 8, onClick = function()
                g[k] = nil
                State.dirtySave = true
                refreshGlossary()
                ui.cbReapply()
            end })
    end
end

-- ============================================================
--  แชท: ฟังข้อความจาก TextChatService และแชทแบบเก่า
-- ============================================================
local chatCache = {}
local function chatMessage(name, msg)
    if not alive or not State.chat then return end
    msg = trim((tostring(msg):gsub("<[^>]+>", "")))
    if #msg < 2 or #msg > 300 or msg:find("^[#%s]+$") then return end
    if alreadyTarget(msg) then return end
    task.spawn(function()
        local lang = langCode()
        local ck = lang .. "|" .. msg
        local tr = chatCache[ck]
        if not tr then tr = fetchTranslation(msg, lang) end
        if tr and alive then
            chatCache[ck] = tr
            chatQueue[#chatQueue + 1] = { name, msg, tr }
            if #chatQueue > 40 then table.remove(chatQueue, 1) end
        end
    end)
end

local function setupChat()
    pcall(function()
        local tcs = game:GetService("TextChatService")
        track(tcs.MessageReceived:Connect(function(m)
            local src = m.TextSource
            if src and src.UserId == LocalPlayer.UserId then return end
            chatMessage(src and src.Name or "SYSTEM", m.Text or "")
        end))
    end)
    pcall(function()
        local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
        local done = ev and ev:FindFirstChild("OnMessageDoneFiltering")
        if done then
            track(done.OnClientEvent:Connect(function(data)
                if type(data) == "table" and data.FromSpeaker ~= LocalPlayer.Name then
                    chatMessage(tostring(data.FromSpeaker), tostring(data.Message or ""))
                end
            end))
        end
    end)
end

-- ============================================================
--  Inspector: แตะข้อความในเกมเพื่อตรวจว่าสคริปต์เห็น/แปลอย่างไร
-- ============================================================
local function isShown(obj)
    local p = obj.Parent
    local n = 0
    while p and n < 40 do
        if p:IsA("GuiObject") and not p.Visible then return false end
        if p:IsA("LayerCollector") and not p.Enabled then return false end
        p = p.Parent
        n = n + 1
    end
    return true
end

local function inspectedText(obj, prop)
    local info = seen[obj]
    local s = info and info.slots[prop]
    local cur = obj[prop]
    if s and s.out == cur and s.orig then return s.orig, true end
    return cur, false
end

local function explain(cur)
    local t = trim(cur)
    if t == "" then return "ว่างเปล่า" end
    if #t < 2 then return "สั้นเกินไป (ข้าม)" end
    if #t > MAX_LEN then return "ยาวเกินไป (ข้าม)" end
    if t:find("_") or t:find("@") or t:find("^https?://") then return "มี _ @ หรือลิงก์ (ข้าม: อาจเป็นชื่อ/โค้ด)" end
    if alreadyTarget(t) then return "เป็นภาษาปลายทางอยู่แล้ว" end
    if t == LocalPlayer.Name or t == LocalPlayer.DisplayName or Players:FindFirstChild(t) then return "ชื่อผู้เล่น (ข้าม)" end
    local key = makeKey(cur)
    if not key then return "ไม่มีตัวอักษรให้แปล (ตัวเลข/สัญลักษณ์ล้วน)" end
    local e = entries[key]
    if not e then return "ยังไม่ได้สแกนเก็บ (กด SCAN)" end
    if getTr(e) then return "แปลแล้ว" end
    if e.dead then return "แปลพลาดหลายครั้ง (กด TRANS ลองใหม่)" end
    return "รอแปล"
end

local function showInspect()
    local t = ui.inspTarget
    if not t or not t.obj then
        ui.inspInfo.Text = "กดปุ่มด้านบน แล้วแตะข้อความในเกมที่อยากตรวจ (ควรกด SCAN ก่อน)"
        return
    end
    local obj, prop = t.obj, t.prop
    local t0, was = inspectedText(obj, prop)
    ui.inspInfo.Text = ("%s . %s\nTEXT: %s\nSTATUS: %s\nPATH: %s"):format(obj.ClassName, prop, trunc(t0, 70),
        was and "แปลและแทนที่แล้ว" or explain(t0), trunc(obj:GetFullName(), 90))
    ui.inspInfo.TextColor3 = C.text
end

local function inspectAt(p)
    local inset = GuiService:GetGuiInset()
    local list = snapshot()
    local best, bestProp, bestArea
    for i = 1, #list do
        local obj = list[i]
        local props = PROPS[obj.ClassName]
        if props and obj:IsA("GuiObject") and obj.Visible and obj.Parent and isShown(obj) then
            local ap, sz = obj.AbsolutePosition, obj.AbsoluteSize
            local function inside(q)
                return q.X >= ap.X and q.X <= ap.X + sz.X and q.Y >= ap.Y and q.Y <= ap.Y + sz.Y
            end
            if sz.X > 0 and sz.Y > 0 and (inside(p) or inside(p - inset)) then
                local prop = props[1]
                local v = obj[prop]
                if type(v) == "string" and v ~= "" then
                    local area = sz.X * sz.Y
                    if not bestArea or area < bestArea then
                        best, bestProp, bestArea = obj, prop, area
                    end
                end
            end
        end
    end
    if best then
        ui.inspTarget = { obj = best, prop = bestProp }
        showInspect()
        setStatus("ตรวจข้อความแล้ว (ดูที่แท็บ LAB)", "ok")
        ui.showTab(3)
    else
        ui.inspInfo.Text = "ไม่พบข้อความตรงจุดที่แตะ ลองกด SCAN ก่อน แล้วลองใหม่"
        ui.inspInfo.TextColor3 = C.amber
        ui.showTab(3)
    end
end

track(UserInputService.InputBegan:Connect(function(input)
    if not State.inspect then return end
    local t = input.UserInputType
    if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
    local p = Vector2.new(input.Position.X, input.Position.Y)
    if ui.root.Visible then
        local ap, sz = ui.root.AbsolutePosition, ui.root.AbsoluteSize
        if p.X >= ap.X and p.X <= ap.X + sz.X and p.Y >= ap.Y and p.Y <= ap.Y + sz.Y then return end
    end
    State.inspect = false
    ui.inspBtn.setText("INSPECT  |  แตะตรวจข้อความ")
    ui.inspBtn.setColor(C.card2)
    if not ui.root.Visible then ui.toggleWindow() end
    safe(inspectAt, p)
end))

track(UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then ui.toggleWindow() end
end))

-- ============================================================
--  การทำงานของปุ่ม
-- ============================================================
local function doScan()
    if State.scanning then return false end
    State.scanning = true
    setStatus("กำลังสแกนข้อความ...", "info")
    local ok, added, scanned = pcall(collect)
    State.scanning = false
    if ok then
        setStatus(("สแกน %d ออบเจ็กต์ | ใหม่ %d | รวม %d ข้อความ"):format(scanned or 0, added or 0, #order), "ok")
    else
        setStatus("สแกนผิดพลาด: " .. tostring(added), "err")
    end
    return ok
end

local function doTranslate(manual)
    if State.running then
        State.cancel = true
        setStatus("กำลังหยุด...", "warn")
        return
    end
    if #order == 0 then
        setStatus("ยังไม่มีข้อความ กด 1 SCAN ก่อน", "warn")
        return
    end
    if State.offline then
        State.dirtyApply = true
        setStatus("โหมดออฟไลน์: ใช้เฉพาะคำแปลที่มีในแคช/พจนานุกรม", "warn")
        return
    end
    setStatus("กำลังแปล...", "info")
    local okc, failc, err = translateRun(manual)
    if err then
        setStatus("แปลผิดพลาด: " .. tostring(err), "err")
    elseif State.downMsg then
        setStatus("บริการแปลไม่พร้อมชั่วคราว (พักสักครู่แล้วลองใหม่)", "warn")
    elseif State.cancel then
        setStatus(("หยุดแล้ว แปลได้ %d รายการ"):format(okc), "warn")
    elseif okc == 0 and failc == 0 then
        setStatus("แปลครบแล้ว ไม่มีข้อความรอแปล", "ok")
    else
        setStatus(("แปลสำเร็จ %d | พลาด %d"):format(okc, failc), failc > 0 and "warn" or "ok")
    end
end

local function doApply()
    State.applied = true
    if State.applying then return end
    State.applying = true
    local ok, n = pcall(applyPass)
    State.applying = false
    State.dirtyApply = false
    if ok then
        setStatus(("แทนที่แล้ว %d ข้อความ (คำที่แปลทีหลังจะแทนที่ให้เอง)"):format(n), "ok")
    else
        setStatus("แทนที่ผิดพลาด: " .. tostring(n), "err")
    end
end

local function setAuto(v)
    State.auto = v
    State.autoPref = v
    State.dirtySave = true
    ui.autoToggle.set(v)
    if v then
        task.spawn(function()
            State.applied = true
            if #order == 0 then doScan() end
            setStatus("AUTO MODE เปิดอยู่", "ok")
        end)
    else
        setStatus("ปิด AUTO MODE แล้ว", "info")
    end
end

ui.cbScan = function() doScan() end
ui.cbTranslate = function() doTranslate(true) end
ui.cbApply = function() doApply() end
ui.cbAuto = function(v) setAuto(v) end

ui.cbStartAll = function()
    if State.running or State.scanning then
        State.cancel = true
        return
    end
    doScan()
    State.applied = true
    doTranslate(true)
    if not State.running then doApply() end
end

ui.cbRestore = function()
    State.auto = false
    State.autoPref = false
    ui.autoToggle.set(false)
    local n = restoreAll()
    setStatus(("คืนค่าเดิมแล้ว %d ข้อความ"):format(n), "ok")
end

-- ใช้ใหม่ทั้งหมด (เปลี่ยนพจนานุกรม/รูปแบบ/ฟอนต์/ขนาด)
ui.cbReapply = function()
    if not State.applied then return end
    task.spawn(function()
        if State.applying then return end
        State.applying = true
        pcall(restoreAll)
        State.applied = true
        pcall(applyPass)
        State.applying = false
    end)
end

ui.cbDisplay = function()
    State.display = State.display % #DISPLAYS + 1
    State.dirtySave = true
    ui.cbReapply()
end

ui.cbPickLang = function()
    local items = {}
    for _, l in ipairs(LANGS) do items[#items + 1] = { l[1], l[2] .. "   (" .. l[1] .. ")" } end
    openPicker("TARGET LANGUAGE", items, langCode(), function(code)
        State.auto = false
        ui.autoToggle.set(false)
        restoreAll()
        State.langIdx = indexOfCode(LANGS, code, 1)
        for _, e in pairs(entries) do
            e.bad, e.dead, e.tries, e.nextTry = false, false, 0, 0
        end
        ui.langBtn.setText(LANGS[State.langIdx][2])
        updateSubtitle()
        refreshGlossary()
        State.dirtySave = true
        setStatus("เปลี่ยนภาษาเป็น " .. LANGS[State.langIdx][2] .. " แล้ว กด START เพื่อแปลใหม่", "ok")
    end)
end

ui.cbClear = function()
    cache[langCode()] = {}
    restoreAll()
    State.auto = false
    ui.autoToggle.set(false)
    State.dirtySave = true
    setStatus("ล้างแคชของภาษานี้แล้ว", "ok")
end

ui.cbGlossAdd = function()
    local ok, msg = addGlossary(ui.gEn.Text, ui.gTh.Text)
    if ok then
        ui.gEn.Text, ui.gTh.Text = "", ""
        ui.gMsg.Text = "เพิ่มแล้ว"
        ui.gMsg.TextColor3 = C.green
        refreshGlossary()
        ui.cbReapply()
    else
        ui.gMsg.Text = msg
        ui.gMsg.TextColor3 = C.red
    end
end

ui.cbExport = function()
    local lines = {}
    for i = 1, #order do
        local e = entries[order[i]]
        local tr = e and getTr(e)
        if tr then lines[#lines + 1] = e.src .. "\t=>\t" .. tr end
    end
    local out = table.concat(lines, "\n")
    if #lines == 0 then
        setStatus("ยังไม่มีคำแปลให้ส่งออก", "warn")
    elseif type(setclipboard) == "function" then
        setclipboard(out)
        setStatus(("คัดลอก %d รายการแล้ว"):format(#lines), "ok")
    elseif canFS then
        writefile("TranslateHub_export.txt", out)
        setStatus(("บันทึก %d รายการลง TranslateHub_export.txt"):format(#lines), "ok")
    else
        setStatus("executor นี้คัดลอก/บันทึกไฟล์ไม่ได้", "err")
    end
end

local quickBusy = false
ui.cbQuick = function()
    if quickBusy then return end
    local src = trim(ui.input.Text)
    if src == "" then
        ui.result.Text = "พิมพ์ข้อความก่อน"
        ui.result.TextColor3 = C.amber
        return
    end
    if #src > MAX_LEN then src = src:sub(1, MAX_LEN) end
    quickBusy = true
    ui.result.TextColor3 = C.sub
    ui.result.Text = "กำลังแปล..."
    task.spawn(function()
        local tr, why = fetchTranslation(src, langCode())
        quickBusy = false
        if tr then
            ui.result.Text = tr
            ui.result.TextColor3 = C.green
        else
            ui.result.Text = why == "down" and "บริการแปลพักชั่วคราว ลองใหม่อีกครั้ง" or "แปลไม่สำเร็จ ลองใหม่อีกครั้ง"
            ui.result.TextColor3 = C.red
        end
    end)
end

ui.cbInspectToggle = function()
    State.inspect = not State.inspect
    if State.inspect then
        ui.inspBtn.setText("แตะที่ข้อความในเกมได้เลย... (กดอีกครั้งเพื่อยกเลิก)")
        ui.inspBtn.setColor(C.dred)
        setStatus("โหมด INSPECT: แตะข้อความในเกมที่ต้องการตรวจ", "info")
    else
        ui.inspBtn.setText("INSPECT  |  แตะตรวจข้อความ")
        ui.inspBtn.setColor(C.card2)
    end
end

ui.cbInspTranslate = function()
    local t = ui.inspTarget
    if not t or not t.obj then
        setStatus("ยังไม่ได้เลือกข้อความ ใช้ INSPECT ก่อน", "warn")
        return
    end
    local t0 = inspectedText(t.obj, t.prop)
    local e = entryFor(t0, true)
    if not e then
        setStatus("ข้อความนี้ถูกข้าม: " .. explain(t0), "warn")
        return
    end
    e.dead, e.tries, e.nextTry = false, 0, 0
    setStatus("กำลังแปลข้อความที่เลือก...", "info")
    task.spawn(function()
        local tr = getTr(e) or translateEntry(e)
        if tr then
            touch(t.obj, true)
            replaceObject(t.obj)
            showInspect()
            setStatus("แปลแล้ว: " .. trunc(tr, 40), "ok")
        else
            setStatus("แปลไม่สำเร็จ ลองใหม่อีกครั้ง", "err")
        end
    end)
end

ui.cbInspDict = function()
    local t = ui.inspTarget
    if not t or not t.obj then
        setStatus("ยังไม่ได้เลือกข้อความ ใช้ INSPECT ก่อน", "warn")
        return
    end
    local src = trim((inspectedText(t.obj, t.prop)))
    local edit = trim(ui.inspEdit.Text)
    if edit ~= "" then
        local okG, msg = addGlossary(src, edit)
        if okG then
            ui.inspEdit.Text = ""
            refreshGlossary()
            ui.cbReapply()
            setStatus("บันทึกคำแปลลงพจนานุกรมแล้ว", "ok")
        else
            setStatus(tostring(msg), "warn")
        end
        return
    end
    ui.gEn.Text = src
    ui.gTh.Text = ""
    ui.showTab(4)
    setStatus("ใส่คำแปลที่ต้องการ แล้วกด ADD", "info")
end

ui.cbInspIgnore = function()
    local t = ui.inspTarget
    if not t or not t.obj then
        setStatus("ยังไม่ได้เลือกข้อความ ใช้ INSPECT ก่อน", "warn")
        return
    end
    local t0 = trim((inspectedText(t.obj, t.prop)))
    local ok, msg = addGlossary(t0, t0)
    if ok then
        refreshGlossary()
        setStatus("เพิ่มเป็นคำที่ไม่ต้องแปลแล้ว", "ok")
        ui.cbReapply()
    else
        setStatus(msg, "warn")
    end
end

-- ============================================================
--  ปิดสคริปต์ / อัปเดตตัวเอง
-- ============================================================
do
-- ============================================================
--  v5 : ธีม / ตอบแชท / นำเข้า-ส่งออก / แพ็ก / ประวัติ / ไฮไลต์ / แตะดูคำแปล / สลับด่วน / โหมดต่างๆ
-- ============================================================
local curTheme = State.theme
local function ckey(c) return ("%.3f,%.3f,%.3f"):format(c.R, c.G, c.B) end

-- เปลี่ยนธีมสด: แมปสีเดิม -> สีใหม่ ทั่วทั้ง UI (รวม gradient และปุ่ม)
local function applyTheme(idx)
    local old, new_ = THEMES[curTheme], THEMES[idx]
    if not new_ or idx == curTheme then return end
    local map = {}
    for _, k in ipairs(THEME_KEYS) do map[ckey(old[k])] = new_[k] end
    local function m(c)
        if typeof(c) ~= "Color3" then return c end
        return map[ckey(c)] or c
    end
    for _, k in ipairs(THEME_KEYS) do C[k] = new_[k] end
    for _, d in ipairs(ui.gui:GetDescendants()) do
        pcall(function()
            if d:IsA("GuiObject") then d.BackgroundColor3 = m(d.BackgroundColor3) end
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                d.TextColor3 = m(d.TextColor3)
                d.TextStrokeColor3 = m(d.TextStrokeColor3)
            end
            if d:IsA("UIStroke") then d.Color = m(d.Color) end
            if d:IsA("UIGradient") then
                local pts, changed = {}, false
                for _, kp in ipairs(d.Color.Keypoints) do
                    local nc = m(kp.Value)
                    if nc ~= kp.Value then changed = true end
                    pts[#pts + 1] = ColorSequenceKeypoint.new(kp.Time, nc)
                end
                if changed and #pts >= 2 then d.Color = ColorSequence.new(pts) end
            end
        end)
    end
    for _, b in ipairs(btnRegistry) do b.base = m(b.base) end
    curTheme, State.theme, State.dirtySave, ui.segLit = idx, idx, true, -1
    ui.tickLit = -1
    if ui.themeBtn then ui.themeBtn.setText(THEMES[idx].name) end
end

ui.cbPickTheme = function()
    local items = {}
    for i, t in ipairs(THEMES) do items[#items + 1] = { i, t.name } end
    openPicker("THEME", items, State.theme, function(i)
        applyTheme(i)
        setStatus("เปลี่ยนธีมเป็น " .. THEMES[i].name, "ok")
    end)
end

-- base64 (ไว้ทำโค้ดสำรอง)
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64enc(data)
    return ((data:gsub(".", function(x)
        local r, b = "", x:byte()
        for i = 8, 1, -1 do r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and "1" or "0") end
        return r
    end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
        if #x < 6 then return "" end
        local c = 0
        for i = 1, 6 do c = c + (x:sub(i, i) == "1" and 2 ^ (6 - i) or 0) end
        return B64:sub(c + 1, c + 1)
    end) .. ({ "", "==", "=" })[#data % 3 + 1])
end
local function b64dec(data)
    data = data:gsub("[^" .. B64 .. "=]", "")
    return (data:gsub(".", function(x)
        if x == "=" then return "" end
        local r, f = "", (B64:find(x, 1, true) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0") end
        return r
    end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then return "" end
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0) end
        return string.char(c)
    end))
end

-- ===== ตอบแชทเป็นภาษาอื่น =====
local function sendChat(msg)
    local sent = false
    pcall(function()
        local tcs = game:GetService("TextChatService")
        local chans = tcs:FindFirstChild("TextChannels")
        local ch = chans and chans:FindFirstChild("RBXGeneral")
        if ch then
            ch:SendAsync(msg)
            sent = true
        end
    end)
    if sent then return true end
    pcall(function()
        local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
        local say = ev and ev:FindFirstChild("SayMessageRequest")
        if say then
            say:FireServer(msg, "All")
            sent = true
        end
    end)
    return sent
end

ui.cbPickReply = function()
    local items = {}
    for _, l in ipairs(LANGS) do items[#items + 1] = { l[1], l[2] .. "   (" .. l[1] .. ")" } end
    openPicker("REPLY LANGUAGE", items, LANGS[State.replyIdx][1], function(code)
        State.replyIdx = indexOfCode(LANGS, code, 2)
        ui.replyBtn.setText(LANGS[State.replyIdx][2])
        State.dirtySave = true
    end)
end

ui.cbReply = function(send)
    local src = trim(ui.replyBox.Text)
    if src == "" then
        setStatus("พิมพ์ข้อความที่อยากตอบก่อน", "warn")
        return
    end
    if #src > 200 then src = src:sub(1, 200) end
    setStatus("กำลังแปลข้อความตอบกลับ...", "info")
    task.spawn(function()
        local rl = LANGS[State.replyIdx][1]
        local rk = rl .. "|" .. src
        local tr = PRO.replyCache[rk] or fetchTranslation(src, rl)
        if tr then PRO.replyCache[rk] = tr end
        if not tr then
            ui.replyOut.Text = "แปลไม่สำเร็จ ลองใหม่อีกครั้ง"
            ui.replyOut.TextColor3 = C.red
            setStatus("แปลไม่สำเร็จ", "err")
            return
        end
        ui.replyOut.Text = tr
        ui.replyOut.TextColor3 = C.green
        if not send then
            setStatus("แปลแล้ว (ยังไม่ได้ส่ง)", "ok")
        elseif sendChat(tr) then
            ui.replyBox.Text = ""
            setStatus("ส่งเข้าแชทแล้ว: " .. trunc(tr, 40), "ok")
        elseif type(setclipboard) == "function" then
            setclipboard(tr)
            setStatus("ส่งเข้าแชทไม่ได้ คัดลอกคำแปลไว้ให้แล้ว", "warn")
        else
            setStatus("ส่งเข้าแชทไม่ได้", "err")
        end
    end)
end

ui.cbReplyCopy = function()
    local t = ui.replyOut.Text
    if t == "" or t == "คำแปลจะแสดงที่นี่" then
        setStatus("ยังไม่มีคำแปลให้คัดลอก", "warn")
    elseif type(setclipboard) == "function" then
        setclipboard(t)
        setStatus("คัดลอกคำแปลแล้ว", "ok")
    else
        setStatus("executor นี้คัดลอกไม่ได้", "err")
    end
end

-- ===== นำเข้า / ส่งออก / โค้ดสำรอง =====
local function importLine(en, th)
    en, th = trim(en), trim(th)
    if en == "" or th == "" then return false end
    if en:find("{%d+}") then
        glossFor()[en:lower()] = th
        State.dirtySave = true
        return true
    end
    return (addGlossary(en, th))
end

local function parseList(blob)
    local n = 0
    for line in (blob .. "\n"):gmatch("(.-)\r?\n") do
        line = trim(line)
        if line ~= "" and line:sub(1, 1) ~= "#" then
            local en, th = line:match("^(.-)%s*\t%s*(.+)$")
            if not en then en, th = line:match("^(.-)%s*=>%s*(.+)$") end
            if not en then en, th = line:match("^(.-)%s*|%s*(.+)$") end
            if not en then en, th = line:match("^(.-)%s*=%s*(.+)$") end
            if en and importLine(en, th) then n = n + 1 end
        end
    end
    return n
end

local function exportGlossaryText()
    local g, keys = glossFor(), {}
    for k in pairs(g) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do out[#out + 1] = k .. "\t" .. tostring(g[k]) end
    return table.concat(out, "\n"), #keys
end

local function xferMsg(msg, kind)
    ui.xferMsg.Text = msg
    ui.xferMsg.TextColor3 = statusColors[kind or "info"]
end

ui.cbXferExport = function()
    local out, n = exportGlossaryText()
    if n == 0 then
        xferMsg("พจนานุกรมยังว่างอยู่", "warn")
        return
    end
    ui.xferBox.Text = out
    if type(setclipboard) == "function" then
        setclipboard(out)
        xferMsg(("ส่งออก %d รายการ (คัดลอกแล้ว)"):format(n), "ok")
    else
        xferMsg(("ส่งออก %d รายการ (คัดลอกจากช่องด้านบน)"):format(n), "ok")
    end
end

ui.cbXferImport = function()
    local n = parseList(ui.xferBox.Text)
    if n > 0 then
        refreshGlossary()
        ui.cbReapply()
        xferMsg(("นำเข้า %d รายการแล้ว"):format(n), "ok")
    else
        xferMsg("ไม่พบรายการที่นำเข้าได้ (รูปแบบ: คำอังกฤษ TAB คำแปล หรือ EN=TH)", "warn")
    end
end

local function makeBackup()
    return "RT5:" .. b64enc(HttpService:JSONEncode({
        v = VERSION, lang = langCode(), engine = ENGINES[State.engineIdx][1], speed = State.speedIdx,
        theme = State.theme, display = State.display, glossary = glossary,
    }))
end

local function refreshSettingsUi()
    ui.langBtn.setText(LANGS[State.langIdx][2])
    ui.cEngine.setText(ENGINES[State.engineIdx][2])
    ui.cSpeed.setText(SPEEDS[State.speedIdx][2] .. " (" .. SPEEDS[State.speedIdx][1] .. ")")
    ui.cDisplay.setText(DISPLAYS[State.display])
    ui.sub.Text = "AUTO > " .. langCode():upper() .. "  |  V" .. VERSION
    refreshGlossary()
end

local function restoreBackup(code)
    code = trim(code)
    if code:sub(1, 4) ~= "RT5:" then return false, "รหัสไม่ถูกต้อง (ต้องขึ้นต้นด้วย RT5:)" end
    local ok, data = pcall(function() return HttpService:JSONDecode(b64dec(code:sub(5))) end)
    if not ok or type(data) ~= "table" then return false, "อ่านรหัสไม่ได้" end
    deepMerge(data.glossary, glossary)
    if type(data.lang) == "string" then State.langIdx = indexOfCode(LANGS, data.lang, State.langIdx) end
    if type(data.engine) == "string" then State.engineIdx = indexOfCode(ENGINES, data.engine, State.engineIdx) end
    if type(data.speed) == "number" and SPEEDS[data.speed] then State.speedIdx = data.speed end
    if type(data.display) == "number" and DISPLAYS[data.display] then State.display = data.display end
    if type(data.theme) == "number" and THEMES[data.theme] then applyTheme(data.theme) end
    State.dirtySave = true
    return true
end

ui.cbBackup = function()
    local code = makeBackup()
    ui.xferBox.Text = code
    if type(setclipboard) == "function" then
        setclipboard(code)
        xferMsg("สร้างโค้ดสำรองแล้ว (คัดลอกให้แล้ว)", "ok")
    else
        xferMsg("สร้างโค้ดสำรองแล้ว คัดลอกจากช่องด้านบน", "ok")
    end
end

ui.cbRestoreCode = function()
    local ok, msg = restoreBackup(ui.xferBox.Text)
    if ok then
        refreshSettingsUi()
        ui.cbReapply()
        xferMsg("กู้คืนจากโค้ดสำรองแล้ว", "ok")
    else
        xferMsg(msg, "err")
    end
end

-- ===== แพ็กคำศัพท์ประจำเกม =====
local PACKS = {
    { "PET SIM", { ["huge"] = "ยักษ์", ["titanic"] = "ไททานิค", ["rainbow"] = "สายรุ้ง", ["golden"] = "ทอง",
        ["chest"] = "หีบ", ["breakables"] = "ของที่ทุบได้", ["area"] = "พื้นที่", ["enchant"] = "เอนแชนต์",
        ["mailbox"] = "ตู้จดหมาย", ["mastery"] = "ความเชี่ยวชาญ", ["best friends"] = "เพื่อนซี้",
        ["inventory full"] = "กระเป๋าเต็ม", ["open egg"] = "เปิดไข่", ["triple hatch"] = "ฟักสามฟอง" } },
    { "BLOX FRUITS", { ["devil fruit"] = "ผลปีศาจ", ["fruit"] = "ผล", ["fruits"] = "ผล", ["sword"] = "ดาบ",
        ["gun"] = "ปืน", ["race"] = "เผ่า", ["bounty"] = "ค่าหัว", ["raid"] = "เรด", ["awakening"] = "ปลุกพลัง",
        ["first sea"] = "ทะเลแรก", ["second sea"] = "ทะเลที่สอง", ["third sea"] = "ทะเลที่สาม", ["haki"] = "ฮาคิ",
        ["boss"] = "บอส", ["beli"] = "เบลี", ["fragments"] = "เศษชิ้นส่วน", ["quest giver"] = "ผู้ให้ภารกิจ" } },
    { "TOWER DEF", { ["tower"] = "ป้อม", ["towers"] = "ป้อม", ["wave"] = "เวฟ", ["enemy"] = "ศัตรู",
        ["enemies"] = "ศัตรู", ["boss"] = "บอส", ["place"] = "วาง", ["lives"] = "ชีวิต", ["start wave"] = "เริ่มเวฟ",
        ["skip wave"] = "ข้ามเวฟ", ["ready"] = "พร้อม", ["vote"] = "โหวต", ["difficulty"] = "ความยาก",
        ["easy"] = "ง่าย", ["hard"] = "ยาก", ["victory"] = "ชนะ", ["defeat"] = "แพ้" } },
}

local function applyPackTable(map)
    local n = 0
    for en, th in pairs(map) do
        if type(en) == "string" and type(th) == "string" and importLine(en, th) then n = n + 1 end
    end
    return n
end

ui.cbPack = function(i)
    local pack = PACKS[i]
    if not pack then return end
    if langCode() ~= "th" then
        setStatus("แพ็กในตัวเป็นภาษาไทย (เปลี่ยนภาษาปลายทางเป็นไทยก่อน)", "warn")
        return
    end
    local n = applyPackTable(pack[2])
    refreshGlossary()
    ui.cbReapply()
    setStatus(("โหลดแพ็ก %s แล้ว %d คำ"):format(pack[1], n), "ok")
end

ui.cbPackUrl = function()
    local url = trim(ui.packUrl.Text)
    if not url:find("^https?://") then
        setStatus("ใส่ลิงก์แพ็กก่อน (ขึ้นต้นด้วย http)", "warn")
        return
    end
    setStatus("กำลังโหลดแพ็ก...", "info")
    task.spawn(function()
        local body = httpGet(url)
        if not body then
            setStatus("โหลดลิงก์ไม่สำเร็จ", "err")
            return
        end
        local data = decode(body)
        local n = 0
        if type(data) == "table" then
            n = applyPackTable(type(data[langCode()]) == "table" and data[langCode()] or data)
        else
            n = parseList(body)
        end
        refreshGlossary()
        ui.cbReapply()
        setStatus(n > 0 and ("โหลดแพ็กแล้ว %d คำ"):format(n) or "ไม่พบคำในแพ็กนี้", n > 0 and "ok" or "warn")
    end)
end

-- ===== ประวัติการแปล (ค้นหาได้) =====
function ui.refreshLog()
    if not ui.logList then return end
    for _, ch in ipairs(ui.logList:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    local q = trim(ui.logSearch.Text):lower()
    local shown, total = 0, 0
    for i = #order, 1, -1 do
        local e = entries[order[i]]
        local tr = e and getTr(e)
        if tr then
            total = total + 1
            if shown < 60 and (q == "" or e.src:lower():find(q, 1, true) or tr:lower():find(q, 1, true)) then
                shown = shown + 1
                local f = new("Frame", { BackgroundColor3 = C.card, Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = shown }, ui.logList)
                corner(f, 10)
                stroke(f, C.line, 1, 0.35)
                new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10) }, f)
                new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, f)
                text(f, { Text = e.src, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    TextWrapped = true, TextSize = 14, TextColor3 = C.sub, LayoutOrder = 1 })
                text(f, { Text = tr, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    TextWrapped = true, TextSize = 17, Font = FB, LayoutOrder = 2 })
            end
        end
    end
    ui.logCount.Text = ("HISTORY  %d / %d"):format(shown, total)
    ui.logEmpty.Visible = (shown == 0)
end

-- ===== ไฮไลต์ข้อความในเกม =====
local HL_NAME = "RT_HL"
local function setHighlight(obj, color)
    local hl = obj:FindFirstChild(HL_NAME)
    if not color then
        if hl then hl:Destroy() end
        return
    end
    if not hl then
        hl = Instance.new("UIStroke")
        hl.Name = HL_NAME
        hl.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        hl.Thickness = 1.5
        hl.Parent = obj
    end
    hl.Color = color
end

local function clearHighlights()
    for obj in pairs(seen) do
        pcall(function() setHighlight(obj, nil) end)
    end
end

local function updateHighlights()
    local list = snapshot()
    local n = 0
    for i = 1, #list do
        local obj = list[i]
        local info = seen[obj]
        if info and PROPS[obj.ClassName] and obj:IsA("GuiObject") and obj.Parent and isShown(obj) then
            local color
            for prop, s in pairs(info.slots) do
                local cur = obj[prop]
                if type(cur) == "string" then
                    if s.out and cur == s.out then
                        color = C.green
                    else
                        local e = entryFor(cur, false)
                        if e then color = getTr(e) and C.green or (e.dead and C.red or C.amber) end
                    end
                end
            end
            pcall(setHighlight, obj, color)
            n = n + 1
            if n % 200 == 0 then task.wait() end
        end
    end
end

-- ===== แตะข้อความในเกมเพื่อดูคำแปลแบบป๊อปอัป =====
local function insideWindow(p)
    if not ui.root.Visible then return false end
    local ap, sz = ui.root.AbsolutePosition, ui.root.AbsoluteSize
    return p.X >= ap.X and p.X <= ap.X + sz.X and p.Y >= ap.Y and p.Y <= ap.Y + sz.Y
end

local function findTextAt(p)
    local inset = GuiService:GetGuiInset()
    local list = snapshot()
    local best, bestProp, bestArea
    for i = 1, #list do
        local obj = list[i]
        local props = PROPS[obj.ClassName]
        if props and obj:IsA("GuiObject") and obj.Visible and obj.Parent and isShown(obj) then
            local ap, sz = obj.AbsolutePosition, obj.AbsoluteSize
            local function inside(q)
                return q.X >= ap.X and q.X <= ap.X + sz.X and q.Y >= ap.Y and q.Y <= ap.Y + sz.Y
            end
            if sz.X > 0 and sz.Y > 0 and (inside(p) or inside(p - inset)) then
                local v = obj[props[1]]
                if type(v) == "string" and v ~= "" then
                    local area = sz.X * sz.Y
                    if not bestArea or area < bestArea then best, bestProp, bestArea = obj, props[1], area end
                end
            end
        end
    end
    return best, bestProp
end

local tipSeq = 0
local function showTip(p, msg)
    tipSeq = tipSeq + 1
    local my = tipSeq
    ui.tipText.Text = msg
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(900, 500)
    ui.tip.Position = UDim2.fromOffset(math.clamp(p.X, 130, vp.X - 130), math.clamp(p.Y - 18, 90, vp.Y - 20))
    ui.tip.Visible = true
    task.delay(3.4, function()
        if my == tipSeq and ui.tip then ui.tip.Visible = false end
    end)
end

track(UserInputService.InputBegan:Connect(function(input)
    if not State.tapTr or State.inspect then return end
    local t = input.UserInputType
    if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
    local p = Vector2.new(input.Position.X, input.Position.Y)
    if insideWindow(p) then return end
    task.spawn(function()
        local obj, prop = findTextAt(p)
        if not obj then return end
        local t0, was = inspectedText(obj, prop)
        if was then
            showTip(p, "ต้นฉบับ: " .. t0)
            return
        end
        local e, vals = entryFor(t0, true)
        local tr = e and render(e, vals)
        if not tr then
            showTip(p, "กำลังแปล...")
            tr = fetchTranslation(trim(t0), langCode())
        end
        showTip(p, tr or "แปลไม่สำเร็จ")
    end)
end))

-- ===== สลับด่วน / โหมดต่างๆ =====
ui.cbSwap = function()
    if State.applied then
        local n = restoreAll()
        setStatus(("แสดงต้นฉบับ (%d ข้อความ)"):format(n), "info")
    else
        State.applied = true
        task.spawn(function()
            local n = applyPass()
            setStatus(("แสดงคำแปล (%d ข้อความ)"):format(n), "ok")
        end)
    end
end

ui.cbOffline = function(v)
    State.offline = v
    State.dirtySave = true
    setStatus(v and "โหมดออฟไลน์: ใช้เฉพาะแคช/พจนานุกรม" or "กลับมาออนไลน์แล้ว", v and "warn" or "ok")
end

ui.setLite = function(v)
    ui.emberLayer.Visible = not v
    ui.scan.Visible = not v
    ui.sweep.Visible = not v
    ui.pulse.Visible = not v
end
ui.cbLite = function(v)
    State.lite = v
    State.liteAuto = false
    State.dirtySave = true
    ui.setLite(v)
    setStatus(v and "LITE MODE เปิดแล้ว (ลดแอนิเมชัน)" or "LITE MODE ปิดแล้ว", "ok")
end

ui.cbHighlight = function(v)
    State.highlight = v
    if not v then
        task.spawn(clearHighlights)
    elseif #order == 0 then
        task.spawn(doScan)
    end
    setStatus(v and "เปิดไฮไลต์: เขียว=แปลแล้ว เหลือง=รอแปล แดง=พลาด" or "ปิดไฮไลต์แล้ว", "ok")
end

ui.cbTap = function(v)
    State.tapTr = v
    if v and #order == 0 then task.spawn(doScan) end
    setStatus(v and "แตะข้อความในเกมเพื่อดูคำแปล" or "ปิดแตะดูคำแปลแล้ว", "ok")
end

ui.cbSafeChanged = function()
    for _, info in pairs(seen) do
        for _, s in pairs(info.slots) do s.nokey = nil end
    end
    setStatus(State.safe and "SAFE MODE เปิด (กด SCAN ใหม่เพื่อใช้กับข้อความทั้งหมด)" or "SAFE MODE ปิด (กด SCAN ใหม่)", "ok")
end

if State.lite then ui.setLite(true) end

-- ===== วินิจฉัย / มีอะไรใหม่ =====
local CHANGELOG = [[SAKURA v7.0  HANAMI EDITION
• ธีมซากุระใหม่ 6 แบบ (SAKURA, YOZAKURA, HANAMI, MATCHA, FUJI, KOHAKU) เปลี่ยนสีพื้นหลังและการ์ดด้วย
• ดอกซากุระหมุนแทนพัดลม และกลีบซากุระปลิวลงมาทั่วหน้าต่าง
• แปลข้อความที่เห็นอยู่บนจอก่อน เมนูที่เปิดอยู่เสร็จเร็วขึ้น
• PROTECTED: ตั้งคำที่ไม่ต้องแปล (ชื่อไอเทม/บอส) ป้องกันประโยคเพี้ยน
• QUICK: ประโยคสำเร็จรูปในแท็บ CHAT กดแล้วแปลและส่งทันที
• INSPECT: พิมพ์คำแปลเองแล้วกด SAVE ลงพจนานุกรมได้เลย
• ENGINE HEALTH: ดูสถานะ ความเร็ว และจำนวนครั้งที่ล้มเหลวของแต่ละเอนจิน
• ส่งคำขอได้ทุก executor (fallback request/http_request) และมีทางสำรองเมื่อ Google แบ่งประโยคไม่ตรง
• MYMEMORY EMAIL: ใส่อีเมลเพื่อเพิ่มโควตาเป็น 50,000 ตัวอักษร/วัน
• AUTO LITE: FPS ต่ำต่อเนื่องจะเปิด LITE MODE ให้เอง
• จำค่าตั้งต่อเกม (สแกนโลก/สแกนลึก/AUTO) และปุ่มลอยลากย้ายได้
• ตรวจภาษาละติน (es/fr/pt/de/id/ms/tl/tr) ไม่ส่งข้อความที่เป็นภาษาปลายทางไปแปลซ้ำ
• ระบบอัปเดตล็อกลิงก์ไว้ในสคริปต์ มีตรวจลายเซ็นไฟล์ และหน้า PRIVACY]]

local function showChangelog()
    openInfo("WHAT'S NEW  v" .. VERSION, CHANGELOG, function()
        State.seenVersion = VERSION
        State.dirtySave = true
    end)
end
ui.cbChangelog = function() showChangelog() end

ui.cbDiag = function()
    local translated = 0
    for i = 1, #order do
        local e = entries[order[i]]
        if e and getTr(e) then translated = translated + 1 end
    end
    local exe = "?"
    pcall(function() if identifyexecutor then exe = tostring((identifyexecutor())) end end)
    local seenCount = 0
    for _ in pairs(seen) do seenCount = seenCount + 1 end
    local lines = {
        ("SakuraTranslate v%s | executor: %s | place: %s | lang: %s"):format(VERSION, exe, tostring(game.PlaceId), langCode()),
        ("entries: %d | translated: %d | objects: %d | applied: %s | auto: %s"):format(#order, translated, seenCount,
            tostring(State.applied), tostring(State.auto)),
        ("engine: %s | req G:%d L:%d M:%d | mm chars: %d | offline: %s | safe: %s"):format(
            ENGINES[State.engineIdx][1], reqCount.google, reqCount.lingva, reqCount.mymemory, State.mmChars,
            tostring(State.offline), tostring(State.safe)),
        ("caps: fs=%s clip=%s gethui=%s nil=%s loadstring=%s req=%s | theme=%d lite=%s fps=%d"):format(
            tostring(canFS), tostring(type(setclipboard) == "function"), tostring(type(gethui) == "function"),
            tostring(type(getnilinstances) == "function"), tostring(type(loadstring) == "function"),
            tostring(type(env.request) == "function" or type(env.http_request) == "function"),
            State.theme, tostring(State.lite), ui.fps or 0),
        "errors: " .. (#diagLog == 0 and "none" or ""),
    }
    for i = math.max(1, #diagLog - 7), #diagLog do lines[#lines + 1] = "  - " .. trunc(diagLog[i], 160) end
    local out = table.concat(lines, "\n")
    if type(setclipboard) == "function" then
        setclipboard(out)
        setStatus("คัดลอกรายงานวินิจฉัยแล้ว", "ok")
    elseif canFS then
        writefile("TranslateHub_diag.txt", out)
        setStatus("บันทึกรายงานลง TranslateHub_diag.txt", "ok")
    else
        setStatus("executor นี้คัดลอก/บันทึกไฟล์ไม่ได้", "err")
    end
end

ui.cbMmEmail = function()
    local em = trim(ui.mmEmailBox.Text)
    if em ~= "" and not em:find("^[%w%._%+%-]+@[%w%-]+%.[%w%.%-]+$") then
        ui.mmEmailMsg.Text = "รูปแบบอีเมลไม่ถูกต้อง"
        ui.mmEmailMsg.TextColor3 = C.err
        return
    end
    State.mmEmail = em
    MM_LIMIT = (em ~= "") and 50000 or 5000
    resetEngines()
    State.dirtySave = true
    ui.mmEmailMsg.Text = em ~= "" and "บันทึกแล้ว โควตา MyMemory 50,000 ตัวอักษร/วัน" or "ล้างอีเมลแล้ว โควตากลับเป็น 5,000/วัน"
    ui.mmEmailMsg.TextColor3 = C.green
end
ui.cbProt = function()
    local list, dup = {}, {}
    for term in (ui.protBox.Text:gsub("\n", ",") .. ","):gmatch("([^,]*),") do
        term = trim(term):lower()
        if #term >= 2 and #term <= 40 and not dup[term] then
            dup[term] = true
            list[#list + 1] = term
        end
    end
    State.prot = list
    PRO.rebuild()
    for _, info in pairs(seen) do
        for _, sl in pairs(info.slots) do sl.nokey = nil end
    end
    State.dirtySave = true
    ui.cbReapply()
    setStatus(("บันทึกคำที่ไม่ต้องแปล %d คำ กด START เพื่อสแกนใหม่"):format(#list), "ok")
end
ui.cbDiscord = function()
    if HUB.discord == "" then
        setStatus("ฮับนี้ยังไม่ได้ตั้งลิงก์ดิสคอส", "warn")
    elseif type(setclipboard) == "function" then
        setclipboard(HUB.discord)
        setStatus("คัดลอกลิงก์ดิสคอสแล้ว", "ok")
    else
        setStatus(HUB.discord, "info")
    end
end
ui.cbPrivacy = function()
    openInfo("PRIVACY  ความเป็นส่วนตัว", [[• สคริปต์ส่งเฉพาะข้อความที่ต้องแปลไปยัง Google Translate, Lingva และ MyMemory (ตามเอนจินที่ใช้งาน)
• ไม่ส่งชื่อผู้ใช้หรือ UserId ไปที่ใด ไม่มี webhook และไม่มี telemetry ของฮับ
• ข้อความในเกมอาจมีชื่อที่ปรากฏบนจอติดไปด้วย และเว็บแปลภาษาจะเห็น IP ของคุณเหมือนการเปิดเว็บทั่วไป
• ข้อความแชทของผู้เล่นอื่นจะถูกส่งไปแปลเมื่อเปิด CHAT TRANSLATE (ปิดได้ในแท็บ CHAT)
• โหมด OFFLINE ไม่ส่งข้อมูลออกเลย ใช้เฉพาะแคชและพจนานุกรม
• ถ้าใส่อีเมลใน MYMEMORY EMAIL อีเมลนั้นจะถูกส่งไปที่ MyMemory เพื่อขยายโควตา
• การใช้ executor ขัดกับ ToS ของ Roblox อาจถูกแบน ใช้ด้วยความเสี่ยงของตัวเอง]])
end
ui.clearHighlights, ui.updateHighlights, ui.showChangelog = clearHighlights, updateHighlights, showChangelog
ui.applyTheme = applyTheme
end

local function cleanup()
    alive = false
    State.auto = false
    pcall(ui.clearHighlights)
    pcall(restoreAll)
    pcall(save)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if worldConn then pcall(function() worldConn:Disconnect() end) end
    for _, c in ipairs(extConns) do pcall(function() c:Disconnect() end) end
    for _, info in pairs(seen) do
        for _, s in pairs(info.slots) do
            if s.conn then pcall(function() s.conn:Disconnect() end) end
        end
    end
    if ui.gui then pcall(function() ui.gui:Destroy() end) end
    if env.__TRANSLATE_HUB_CLEANUP == cleanup then env.__TRANSLATE_HUB_CLEANUP = nil end
end
env.__TRANSLATE_HUB_CLEANUP = cleanup
ui.cbShutdown = cleanup

local function parseVer(v)
    local a, b = tostring(v):match("(%d+)%.?(%d*)")
    return (tonumber(a) or 0) * 1000 + (tonumber(b) or 0)
end

local function checkUpdate(manual)
    local url = HUB.updateUrl
    if not url:find("^https://") then
        if manual then setStatus("ฮับนี้ยังไม่ได้ตั้งลิงก์อัปเดต (HUB.updateUrl ในสคริปต์)", "warn") end
        return
    end
    if manual then setStatus("กำลังเช็กอัปเดต...", "info") end
    local body = httpGet(url)
    if not body then
        if manual then setStatus("โหลดลิงก์ไม่สำเร็จ", "err") end
        return
    end
    local ver = body:match('local VERSION = "([%d%.]+)"')
    if not ver or not body:find(HUB.signature, 1, true) then
        if manual then setStatus("ไฟล์ที่ได้ไม่ใช่สคริปต์ของฮับนี้ จึงไม่ติดตั้ง", "err") end
        return
    end
    if parseVer(ver) > parseVer(VERSION) then
        local fn = loadstring and loadstring(body)
        if not fn then
            setStatus("executor นี้ไม่รองรับ loadstring", "err")
            return
        end
        setStatus("พบเวอร์ชันใหม่ " .. ver .. " กำลังอัปเดต...", "ok")
        env.__TRANSLATE_HUB_SKIPUPDATE = true
        task.wait(0.4)
        cleanup()
        task.spawn(fn)
    elseif manual then
        setStatus("เป็นเวอร์ชันล่าสุดแล้ว (v" .. VERSION .. ")", "ok")
    end
end
ui.cbCheckUpdate = function() task.spawn(function() safe(checkUpdate, true) end) end

-- ============================================================
--  รีเฟรช UI + ลูปเบื้องหลัง
-- ============================================================
local function setTicks(frac)
    local lit = math.floor(frac * 40 + 0.5)
    if lit == ui.tickLit then return end
    ui.tickLit = lit
    for i = 1, 40 do
        ui.ticks[i].BackgroundColor3 = (i <= lit) and ((i % 5 == 0) and C.tip or C.red) or C.dim
    end
end

local function setGauge(frac)
    local lit = math.floor(frac * GAUGE_SEGS + 0.5)
    if lit == ui.segLit then return end
    ui.segLit = lit
    for i = 1, GAUGE_SEGS do
        local s = ui.segs[i]
        if i < lit then
            s.BackgroundColor3 = C.red
        elseif i == lit then
            s.BackgroundColor3 = C.tip
        else
            s.BackgroundColor3 = C.dim
        end
    end
end

local lastPingAt, pingMs = 0, 0
function refreshUi()
    if not ui.root or not ui.root.Visible then
        feedQueue = {}
        if ui.chip then
            ui.chip.Text = State.running and (math.floor(State.progTotal > 0 and State.progDone / State.progTotal * 100 or 0) .. "%") or "SK"
        end
        if #chatQueue > 0 then
            local q = chatQueue
            chatQueue = {}
            for i = math.max(1, #q - 9), #q do addChatRow(q[i][1], q[i][2], q[i][3]) end
            toast(q[#q][1] .. ": " .. q[#q][3], "info")
        end
        return
    end
    local sc, nowS = PRO.stat, os.clock()
    if not sc.at or nowS - sc.at > 1.5 then
        local tc, dc, ac = 0, 0, 0
        for i = 1, #order do
            local e = entries[order[i]]
            if e then
                if getTr(e) then
                    tc = tc + 1
                elseif e.dead then
                    dc = dc + 1
                end
            end
        end
        for obj, info in pairs(seen) do
            for prop, s in pairs(info.slots) do
                if s.out and obj[prop] == s.out then ac = ac + 1 end
            end
        end
        sc.at, sc.t, sc.d, sc.a = nowS, tc, dc, ac
    end
    local translated, dead, applied = sc.t, sc.d, sc.a
    local frac = #order > 0 and translated / #order or 0
    ui.tgt = { #order, translated, applied, dead, frac * 100 }
    setGauge(frac)
    setTicks(frac)

    local now = os.clock()
    while #tpsBuf > 0 and now - tpsBuf[1] > 5 do table.remove(tpsBuf, 1) end
    ui.tps.Text = ("%.1f/s"):format(#tpsBuf / 5)
    table.remove(ui.sparkVals, 1)
    ui.sparkVals[30] = #tpsBuf / 5
    local peak = 0
    for i = 1, 30 do
        if ui.sparkVals[i] > peak then peak = ui.sparkVals[i] end
    end
    local scale = math.max(1, peak)
    for i = 1, 30 do
        ui.spark[i].Size = UDim2.new(1 / 30, -2, math.max(0.04, ui.sparkVals[i] / scale), 0)
    end
    ui.sparkMax.Text = ("PEAK %.1f/s"):format(peak)
    local up = os.time() - ui.t0
    ui.uptime.Text = ("%02d:%02d:%02d"):format(math.floor(up / 3600) % 100, math.floor(up / 60) % 60, up % 60)
    ui.engine.Text = engineLabel()
    if now - lastPingAt > 3 then
        lastPingAt = now
        pcall(function() pingMs = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5) end)
    end
    ui.ping.Text = pingMs .. "ms"
    ui.hud.Text = ("%d FPS\n%d ms"):format(ui.fps or 0, pingMs)

    ui.quotaText.Text = ("%d / %d"):format(State.mmChars, MM_LIMIT)
    ui.quotaFill.Size = UDim2.new(math.clamp(State.mmChars / MM_LIMIT, 0, 1), 0, 1, 0)
    ui.reqText.Text = ("REQ  G:%d  L:%d  M:%d"):format(reqCount.google, reqCount.lingva, reqCount.mymemory)
    if ui.healthText and PRO.health then
        local h = PRO.health()
        local function line(tag, nm)
            local st = PRO.eng[nm]
            local avg = st.ok > 0 and math.floor(st.ms / st.ok * 1000 + 0.5) or 0
            local state = h[nm] > 0 and ("พัก " .. math.ceil(h[nm]) .. "s") or "พร้อม"
            return ("%s  %s  ok %d  fail %d  avg %dms"):format(tag, state, st.ok, st.fail, avg)
        end
        ui.healthText.Text = line("GOOGLE", "google") .. "\n" .. line("LINGVA", "lingva") .. "\n" .. line("MYMEMORY", "mymemory")
    end
    ui.b2.setText(State.running and "STOP\nหยุดแปล" or "2 TRANSLATE\nแปล")
    ui.b2.setColor(State.running and C.dred or C.card2)
    ui.bAll.setText((State.running or State.scanning) and "STOP  |  หยุด" or "START  |  เริ่มเลย")

    local prog = 0
    if State.running and State.progTotal > 0 then
        prog = math.clamp(State.progDone / State.progTotal, 0, 1)
        setStatus(("กำลังแปล %d/%d ..."):format(State.progDone, State.progTotal), "info")
    end
    tween(ui.fill, 0.2, { Size = UDim2.new(prog, 0, 1, 0) })

    if #feedQueue > 0 then
        local q = feedQueue
        feedQueue = {}
        for i = math.max(1, #q - 29), #q do addFeedRow(q[i][1], q[i][2]) end
    end
    if #chatQueue > 0 then
        local q = chatQueue
        chatQueue = {}
        for i = math.max(1, #q - 9), #q do addChatRow(q[i][1], q[i][2], q[i][3]) end
    end
end

-- ปรับขนาดตัวอักษรให้พอดีกล่อง (หลังแทนที่ข้อความ)
local function fitObject(obj)
    local info = seen[obj]
    if not info or not obj.Parent or not State.autoFit then return end
    pcall(function()
        if obj.TextScaled then return end
        if not info.origSize then info.origSize = obj.TextSize end
        obj.TextSize = info.origSize
        local sz, tb = obj.AbsoluteSize, obj.TextBounds
        local ratio = 1
        if not obj.TextWrapped and tb.X > sz.X + 2 and tb.X > 0 then
            ratio = sz.X / tb.X
        elseif obj.TextWrapped and tb.Y > sz.Y + 2 and tb.Y > 0 then
            ratio = sz.Y / tb.Y
        end
        if ratio < 1 then
            obj.TextSize = math.max(8, math.floor(info.origSize * ratio))
        end
    end)
end

refreshGlossary()
setupChat()

task.spawn(function()
    local lastPrune, lastSave, lastHL, lowFps = os.clock(), os.clock(), 0, 0
    while alive do
        task.wait(0.5)
        pcall(refreshUi)
        if State.autoLite and not State.lite and ui.root and ui.root.Visible and (ui.fps or 60) < 20 then
            lowFps = lowFps + 1
            if lowFps >= 8 then
                lowFps = 0
                State.lite, State.liteAuto = true, true
                pcall(function() ui.tLite.set(true) end)
                pcall(ui.setLite, true)
                setStatus("FPS ต่ำต่อเนื่อง เปิด LITE MODE ให้อัตโนมัติ", "warn")
            end
        else
            lowFps = 0
        end

        local n = 0
        for obj in pairs(fitQueue) do
            fitQueue[obj] = nil
            fitObject(obj)
            n = n + 1
            if n >= 40 then break end
        end

        if State.highlight and os.clock() - lastHL > 1.5 then
            lastHL = os.clock()
            pcall(ui.updateHighlights)
        end

        if State.applied and State.dirtyApply and not State.applying then
            State.dirtyApply = false
            State.applying = true
            pcall(applyPass)
            State.applying = false
        end

        if State.auto and not State.running and not State.scanning and enginesUp() and countReady() > 0 then
            task.spawn(function() doTranslate(false) end)
        end

        local now = os.clock()
        if now - lastPrune > 25 then
            lastPrune = now
            pcall(prune)
        end
        if State.dirtySave and now - lastSave > 15 then
            lastSave = now
            save()
        end
    end
end)

setStatus("พร้อมใช้งาน กด START เพื่อแปลทั้งหมด", "info")
print("[Sakura Translate] v" .. VERSION .. " พร้อมใช้งาน")
if State.bootAuto then
    task.delay(2.5, function()
        if alive then safe(setAuto, true) end
    end)
end

if State.seenVersion ~= VERSION then task.delay(1.2, function() safe(ui.showChangelog) end) end
if State.autoUpdate and HUB.updateUrl ~= "" and not env.__TRANSLATE_HUB_SKIPUPDATE then
    task.spawn(function() safe(checkUpdate, false) end)
end
env.__TRANSLATE_HUB_SKIPUPDATE = nil
