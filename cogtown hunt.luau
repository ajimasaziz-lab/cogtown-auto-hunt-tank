--// Monster Hunt Auto Farm v54 (dari v53)
--// Perubahan v54: klik "Q" (pakai senjata) setelah respawn sekarang 5 detik setelah respawn (sebelumnya langsung). Saat menekan START tetap langsung klik Q.
--// v53 (dari v52)
--// Perubahan v53: perjalanan dari tempat respawn ke rute patroli tidak lagi lompat terus (spam lompat dihapus; lompat hanya saat ada gundukan).
--// v52 (dari v51)
--// Perubahan v52:
--//  * Deteksi rintangan di depan bot (gundukan / tembok), diukur tingginya dengan sinar bertingkat + sinar dari atas:
--//      - lereng landai                              -> bisa dilewati, jalan biasa
--//      - gundukan / tembok yang tidak bisa dilewati
--//        jalan biasa tapi masih rendah              -> DILOMPATI (mulai lompat saat sudah dekat)
--//      - tembok lebih tinggi dari "Tinggi lompat maks" -> tidak bisa, bot memutar / cari jalur lain
--//  * Status rintangan tampil di menu ("Rintangan: ..."). Ada toggle "Deteksi gundukan & lompati"
--//    serta kolom "Tinggi lompat maks" dan "Jarak mulai lompat". Toggle OFF = logika lama v51.
--// v51 (dari v50):
--// Perubahan v51:
--//  * Target bawaan baru: Barrel Champion.
--//  * Kembali ke titik patroli setelah respawn: 2 dtk setelah respawn, bot jalan lewat
--//    "rute kembali" 7 titik sampai ke rute patroli. Selama perjalanan TIDAK menyerang / menargetkan monster.
--// v50 (dari v49):
--// Perubahan v50:
--//  * Rute patroli baru 13 titik (bolak-balik 1 -> 13 -> 1).
--//  * Tombol "Titik" di judul menu untuk memunculkan / menyembunyikan titik patroli.
--//  * Target bawaan: Scarecrow Goblin, Critter Goblin & Buckethead Goblin.
--// v49 (dari v48):
--// Update: rute patroli baru 10 titik (bolak-balik 1 -> 10 -> 1).
--//  Status bawaan: TARGET = Scarecrow Goblin & Critter Goblin,
--//  ABAIKAN = Patch Hound, Kettle Beetle, Buckethead Goblin.
--// Perubahan v49: bot tidak lagi terseret jauh dari rute saat menghindar.
--//  * Pencegahan: saat menghindar / menjauh, arah gerak ditarik kembali ke garis rute bila mulai jauh,
--//    dan sisi memutari monster HINDARI dipilih yang mengarah ke rute.
--//  * Pengaman: mode KEMBALI KE RUTE (lepas target, jalan ke titik rute terdekat + spam lompat) bila
--//    - jarak dari rute > "Maks jauh dari rute", atau
--//    - lama tidak membunuh monster ("Batas tanpa kill") padahal posisi di luar rute.
--//    Selama kembali, radius hindar dikecilkan setengah agar tidak terdorong menjauh lagi.
--// v48 (dari v47):
--// Perubahan v48: pilihan monster (TARGET / HINDARI / ABAIKAN) dipindah ke pop up menu.
--//  Klik tombol "Pilih monster" di menu utama -> pop up muncul di samping (bisa digeser, tutup dengan X).
--// v47 (dari v46):
--// Perubahan v47: jeda "target hilang, menunggu sebentar" (tunggu drop 1.5 dtk) dihapus.
--//  Setelah target mati, bot langsung pilih target berikutnya / lanjut patroli.
--// v46 (dari v45):
--// Perubahan v46:
--//  * Skill dipakai dengan benar: tombol 1 / 3 hanya MEMILIH skill, lalu skill dilepas dengan E.
--//      Skill 1: pilih (1) -> klik E sekali.   Skill 3: pilih (3) -> tahan E 2 dtk -> lepas.
--//    Selama menahan E, kamera tetap mengunci target & bot tetap mengikuti target.
--//  * Perbaikan "linglung" saat mengejar / menghindar:
--//      - mengejar monster yang bergerak tidak lagi dianggap tersangkut (tidak belok/lompat/pathfinding acak);
--//      - penghitung tersangkut direset setelah bot berhenti (tidak salah deteksi saat mulai jalan lagi);
--//      - menghindar memakai histeresis (+6 studs) agar tidak bolak-balik maju-mundur di tepi radius;
--//      - target yang berada dekat monster HINDARI dilepas (tidak kejar -> kabur -> kejar terus);
--//      - saat mendekat, kamera mengikuti arah jalan (tombol W stabil), baru mengunci target saat dekat.
--// v45 (REMAKE dari v44):
--//  * Rute patroli baru 12 titik (bolak-balik 1 -> 12 -> 1, bisa diubah jadi putar 12 -> 1).
--//  * Daftar monster baru, tiap monster bisa diatur TARGET / HINDARI / ABAIKAN dari menu:
--//      Patch Hound, Kettle Beetle, Scarecrow Goblin, Critter Goblin, Buckethead Goblin
--//    Bawaan: TARGET = Patch Hound & Scarecrow Goblin, sisanya HINDARI.
--//  * Urutan skill direset: klik Q (pakai senjata) saat mulai & setiap respawn.
--//    Serangan jarak dekat: skill 3 (CD 25 dtk) -> skill 1 (CD 5 dtk) -> klik kiri tengah layar
--//    (basic attack) di sela cooldown. Skill selalu diutamakan bila sudah siap.
--//  * Fitur map lama dihapus (titik pusat, area larangan, rute respawn, titik aman, MP).
--//    Diganti: target hanya monster yang dekat rute patroli ("Jarak maks dari rute").
--//  * Tetap jalan setelah rejoin / pindah server / pindah map (queue_on_teleport + penanda getgenv),
--//    menunggu game & karakter selesai loading, dan menangani respawn (CharacterAdded).
--//    Pengaturan & status START ikut terbawa ke server baru.

local SRC = [==[
local env = (getgenv and getgenv()) or _G
local ID = (env.MH45_ID or 0) + 1
env.MH45_ID = ID
local function alive() return env.MH45_ID == ID end

-- hentikan instance lama di server yang sama (cegah jalan dobel)
if env.MH45_CLEANUP then pcall(env.MH45_CLEANUP) end

----------------------------------------------------------------
-- TUNGGU GAME & KARAKTER SELESAI LOADING
----------------------------------------------------------------
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
while not lp do task.wait(0.1) lp = Players.LocalPlayer end
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local GuiService = game:GetService("GuiService")
local Http = game:GetService("HttpService")

do
    local c0 = lp.Character or lp.CharacterAdded:Wait()
    c0:WaitForChild("Humanoid", 20)
    c0:WaitForChild("HumanoidRootPart", 20)
    task.wait(1)
end
if not alive() then return end

pcall(function()
    for _, p in ipairs({ (gethui and gethui()) or game:GetService("CoreGui"), lp:WaitForChild("PlayerGui") }) do
        for _, n in ipairs({ "PatchHoundBot", "MonsterHuntV45" }) do
            local old = p:FindFirstChild(n)
            if old then old:Destroy() end
        end
    end
end)
pcall(function() RunService:UnbindFromRenderStep("PHCamLock") end)
pcall(function() RunService:UnbindFromRenderStep("MHCamLock") end)
pcall(function()
    for _, n in ipairs({ "PHZoneWall", "MHRoute" }) do
        local o = workspace:FindFirstChild(n)
        if o then o:Destroy() end
    end
end)

----------------------------------------------------------------
-- KONFIGURASI
----------------------------------------------------------------
local ROUTE = {
    Vector3.new(832.96, 109.73, 41.32),
    Vector3.new(893.48, 116.04, 51.00),
    Vector3.new(936.44, 118.84, 46.37),
    Vector3.new(975.69, 117.64, 32.14),
    Vector3.new(901.91, 115.91, 52.86),
    Vector3.new(809.70, 109.24, 42.17),
    Vector3.new(750.90, 109.08, 57.50),
    Vector3.new(697.16, 93.44, 19.94),
    Vector3.new(648.20, 100.84, -24.11),
    Vector3.new(571.67, 107.71, -70.12),
    Vector3.new(540.04, 111.96, -116.49),
    Vector3.new(502.93, 125.94, -151.13),
    Vector3.new(495.73, 131.29, -183.02),
}

-- v51: rute kembali dari tempat respawn ke rute patroli (dijalani 2 dtk setelah respawn)
local RESP_ROUTE = {
    Vector3.new(894.08, 40.95, -113.78),
    Vector3.new(952.66, 44.84, -154.30),
    Vector3.new(961.40, 86.86, -233.76),
    Vector3.new(1041.31, 95.72, -215.93),
    Vector3.new(1038.66, 83.53, -51.39),
    Vector3.new(838.86, 93.62, -38.35),
    Vector3.new(835.09, 110.11, 42.30),
}
local RESP_DELAY = 2
local Q_DELAY = 5 -- v54: klik Q baru dilakukan sekian detik setelah respawn

-- st: 1 = TARGET, 2 = HINDARI, 0 = ABAIKAN
local MOBS = {
    { name = "Patch Hound",       key = "patch hound",      st = 0 },
    { name = "Kettle Beetle",     key = "kettle beetle",    st = 0 },
    { name = "Scarecrow Goblin",  key = "scarecrow goblin", st = 1 },
    { name = "Critter Goblin",    key = "critter goblin",   st = 1 },
    { name = "Buckethead Goblin", key = "buckethead",       st = 1 }, -- cocok "Buckethead Goblin"/"Hoblin"
    { name = "Barrel Champion",   key = "barrel champion",  st = 1 },
}
local ST_NAMES = { [0] = "ABAIKAN", [1] = "TARGET", [2] = "HINDARI" }
local EXCLUDE = { "biker cow" } -- dianggap tidak ada (pet dll)

local DEFAULTS = {
    cd1 = 5,       -- cooldown skill 1 (detik)
    cd3 = 25,      -- cooldown skill 3 (detik)
    click = 0.3,   -- jeda antar klik kiri / basic attack (detik)
    gap = 0.4,     -- jeda setelah memakai skill sebelum aksi berikutnya (detik)
    atk = 7,       -- jarak serang jarak dekat (studs)
    range = 150,   -- jarak maks pencarian monster
    leash = 60,    -- monster harus berada dalam jarak ini dari garis rute patroli (0 = bebas)
    avoid = 25,    -- jarak aman dari monster HINDARI
    hplow = 35,    -- HP rendah (% dari HP maks) -> mundur
    hpok = 85,     -- HP pulih (%) -> lanjut berburu
    tall = 10,     -- monster lebih tinggi dari player sebanyak ini = tak terjangkau
    wall = 5,      -- jarak deteksi tembok
    stepup = 2.5,  -- rintangan lebih rendah dari ini dilompati
    esc = 3,       -- diam padahal ingin bergerak selama ini -> lepas tersangkut (detik)
    reach = 8,     -- jarak dianggap sampai di titik rute
    wptime = 30,   -- lewati titik rute bila tak tercapai selama ini (detik)
    giveup = 25,   -- batas waktu mengejar 1 target sebelum diabaikan (detik)
    hold3 = 2,     -- lama tahan E untuk melepas skill 3 (detik)
    sel = 1,       -- jeda setelah memilih skill (1/3) sebelum menekan E (detik) (v54: 1 dtk)
    drift = 80,    -- v49: bot sendiri lebih jauh dari ini dari garis rute -> kembali ke rute (0 = nonaktif)
    jumpmax = 6,   -- v52: tinggi maks gundukan / tembok yang masih bisa dilompati (studs)
    hop = 4.5,     -- v52: mulai lompat bila jarak ke gundukan / tembok <= ini (studs)
    nokill = 60,   -- v49: tidak membunuh monster selama ini (dtk) & di luar rute -> kembali ke rute (0 = nonaktif)
}

local T = { -- toggle
    avoid = true, esc = true, resp = true, q = true,
    s1 = true, s3 = true, basic = true, retreat = true,
    leash = true, pingpong = true, marks = true, route = true,
    ret = true, retjump = true, -- v49: kembali ke rute + spam lompat
    hop = true, -- v52: deteksi gundukan / tembok -> lompati
    rroute = true, -- v51: lewat rute kembali setelah respawn
}

----------------------------------------------------------------
-- STATE
----------------------------------------------------------------
local running = false
local held, boxes, conns = {}, {}, {}
local gui, statusLabel, hpLabel, posLabel, obsLabel, startBtn
local camFocus, aimPart, faceDir, faceT, camLook = nil, nil, nil, 0, nil
local mode = 1 -- 1 VIM, 2 KEYPRESS, 3 MOVETO
local MODE_NAMES = { "VIM", "KEYPRESS", "MOVETO" }
local hpSrc = 1 -- 1 AUTO, 2 HUMANOID, 3 GUI, 4 ATTR
local SRC_NAMES = { "AUTO", "HUMANOID", "GUI", "ATTR" }
local curHp, curMax = nil, nil
local curTarget, hl = nil, nil
local ignored = {}

local S = {
    charAddedT = os.clock() - 10, qAt = 0,
    qChar = nil, needNearest = true,
    deadFlag = false, lastRespClick = -1e9, respClicks = 0,
    recovering = false,
    pIdx = 1, pDir = 1, pT = os.clock(),
    lastS1 = -1e9, lastS3 = -1e9, lastClick = -1e9, busyUntil = 0,
    inRange = false, approachT = nil, dmgHp = nil, dmgT = 0,
    badT = nil,
    goal = nil, fleeing = false,
    respRoute = false, rrIdx = 1, respAt = 0, rrT = 0,
    returning = false, retIdx = 1, retT = 0, retWhy = "", lastKillT = os.clock(),
}
local nav = {
    detourAng = 0, detourUntil = 0, sideBias = 1,
    lastPos = nil, lastPosT = 0, stuckCount = 0, jumpUntil = 0,
    wps = nil, wpIdx = 1, wpUntil = 0, lastPathT = 0,
    progT = 0, progD = nil, stepT = -1e9,
    lastGoal = nil, moveIntentT = 0, lastDriveDir = nil,
    obsText = "-", obsT = -1e9,
}
local esc = { level = 0, untilT = 0, lastT = -1e9, act = nil, dir = nil, jump = false, target = nil, wdPos = nil, wdT = 0 }

local VK = {
    [Enum.KeyCode.W] = 0x57, [Enum.KeyCode.A] = 0x41,
    [Enum.KeyCode.S] = 0x53, [Enum.KeyCode.D] = 0x44,
    [Enum.KeyCode.One] = 0x31, [Enum.KeyCode.Three] = 0x33,
    [Enum.KeyCode.Q] = 0x51, [Enum.KeyCode.E] = 0x45, [Enum.KeyCode.Space] = 0x20,
}

local function num(k)
    local b = boxes[k]
    local v = b and tonumber(b.Text)
    return (v and v >= 0) and v or DEFAULTS[k]
end

local function setStatus(t)
    if statusLabel then statusLabel.Text = "Status: " .. t end
end

local function flatDist(a, b)
    return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function flatUnit(v)
    local f = Vector3.new(v.X, 0, v.Z)
    return f.Magnitude > 0.01 and f.Unit or nil
end

----------------------------------------------------------------
-- SIMPAN / MUAT PENGATURAN (ikut terbawa saat teleport)
----------------------------------------------------------------
local function exportCfg()
    local cfg = { running = running, mobs = {}, t = {}, f = {}, mode = mode, hpSrc = hpSrc, pDir = S.pDir }
    for _, m in ipairs(MOBS) do cfg.mobs[m.name] = m.st end
    for k, v in pairs(T) do cfg.t[k] = v end
    for k, b in pairs(boxes) do cfg.f[k] = b.Text end
    return cfg
end

local savedCfg = nil
pcall(function()
    local raw = env.MH45_CFG
    env.MH45_CFG = nil
    if type(raw) == "string" and raw ~= "" then savedCfg = Http:JSONDecode(raw) end
end)
if savedCfg then
    pcall(function()
        for _, m in ipairs(MOBS) do
            local v = savedCfg.mobs and savedCfg.mobs[m.name]
            if v == 0 or v == 1 or v == 2 then m.st = v end
        end
        for k, v in pairs(savedCfg.t or {}) do
            if T[k] ~= nil and type(v) == "boolean" then T[k] = v end
        end
        if MODE_NAMES[savedCfg.mode] then mode = savedCfg.mode end
        if SRC_NAMES[savedCfg.hpSrc] then hpSrc = savedCfg.hpSrc end
        if savedCfg.pDir == -1 then S.pDir = -1 end
    end)
end

----------------------------------------------------------------
-- BACA HP
----------------------------------------------------------------
local HPR = { guiLabel = nil, lastScan = 0 }
local HP_NAMES = { "Health", "HP", "CurrentHealth", "hp", "health", "Hp" }
local MAX_NAMES = { "MaxHealth", "MaxHP", "maxHealth", "MaxHp", "maxHp", "maxhp" }

function HPR.parse(text)
    text = text:gsub("<[^>]+>", ""):gsub(",", "")
    local a, b = text:match("(%d+%.?%d*)%s*/%s*(%d+%.?%d*)")
    if a then return tonumber(a), tonumber(b) end
end

function HPR.gui()
    if HPR.guiLabel and HPR.guiLabel.Parent then
        local a, b = HPR.parse(HPR.guiLabel.Text)
        if a then return a, b end
    end
    HPR.guiLabel = nil
    if os.clock() - HPR.lastScan < 2 then return end
    HPR.lastScan = os.clock()
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    local best, bestScore
    for _, o in ipairs(pg:GetDescendants()) do
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Visible and o.Text ~= ""
            and not (gui and o:IsDescendantOf(gui)) then
            local pos = o.AbsolutePosition
            if pos.X < 500 and pos.Y < 300 then
                local a, b = HPR.parse(o.Text)
                if a and b and b > 0 and a <= b then
                    local score = pos.X + pos.Y
                    local n = (o.Name .. (o.Parent and o.Parent.Name or "")):lower()
                    if n:find("health") or n:find("hp") then score = score - 1000 end
                    if not bestScore or score < bestScore then best, bestScore = o, score end
                end
            end
        end
    end
    if best then
        HPR.guiLabel = best
        return HPR.parse(best.Text)
    end
end

function HPR.getNum(h, n)
    local v = h:GetAttribute(n)
    if type(v) ~= "number" then
        local ch = h:FindFirstChild(n)
        if ch and (ch:IsA("NumberValue") or ch:IsA("IntValue")) then v = ch.Value end
    end
    return type(v) == "number" and v or nil
end

function HPR.attr()
    local c = lp.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    for _, h in ipairs({ c, hum, lp, lp:FindFirstChild("leaderstats"), lp:FindFirstChild("Data") }) do
        if h then
            for _, n in ipairs(HP_NAMES) do
                local v = HPR.getNum(h, n)
                if v then
                    local mx
                    for _, mn in ipairs(MAX_NAMES) do
                        mx = HPR.getNum(h, mn)
                        if mx then break end
                    end
                    return v, mx
                end
            end
        end
    end
end

function HPR.hum()
    local c = lp.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h then return h.Health, h.MaxHealth end
end

function HPR.read()
    if hpSrc == 2 then return HPR.hum() end
    if hpSrc == 3 then return HPR.gui() end
    if hpSrc == 4 then return HPR.attr() end
    local a, b = HPR.gui()
    if a then return a, b end
    a, b = HPR.attr()
    if a then return a, b end
    return HPR.hum()
end

local function hpPct()
    if curHp and curMax and curMax > 0 then return curHp / curMax * 100 end
end
local function lowHp()
    local p = hpPct()
    return p ~= nil and p < num("hplow")
end
local function hpOk()
    local p = hpPct()
    return p == nil or p >= math.max(num("hpok"), num("hplow") + 1)
end

task.spawn(function()
    while alive() do
        if gui and not gui.Parent then break end
        pcall(function()
            local hp, mx = HPR.read()
            if hp then
                curHp, curMax = hp, mx
                if hpLabel then
                    local p = hpPct()
                    hpLabel.Text = string.format("HP %d%s%s [%s]", hp, mx and ("/" .. math.floor(mx)) or "",
                        p and string.format(" (%d%%)", p) or "", SRC_NAMES[hpSrc])
                end
            else
                curHp, curMax = nil, nil
                if hpLabel then hpLabel.Text = "HP tidak terbaca [" .. SRC_NAMES[hpSrc] .. "]" end
            end
            if obsLabel then
                obsLabel.Text = "Rintangan: " .. ((os.clock() - nav.obsT < 0.6) and nav.obsText or "-")
            end
            if posLabel then
                local c = lp.Character
                local r = c and c:FindFirstChild("HumanoidRootPart")
                if r then
                    posLabel.Text = string.format("Pos %d, %d, %d | titik %d/%d", math.floor(r.Position.X + 0.5),
                        math.floor(r.Position.Y + 0.5), math.floor(r.Position.Z + 0.5), S.pIdx, #ROUTE)
                else
                    posLabel.Text = "Pos -"
                end
            end
        end)
        task.wait(0.1)
    end
end)

----------------------------------------------------------------
-- INPUT
----------------------------------------------------------------
local function press(key, state)
    if mode == 2 and keypress and keyrelease and VK[key] then
        if state then keypress(VK[key]) else keyrelease(VK[key]) end
    else
        VIM:SendKeyEvent(state, key, false, game)
    end
end

local function tapKey(key)
    press(key, true)
    task.wait(0.06)
    press(key, false)
end

local function screenCenter()
    local cam = workspace.CurrentCamera
    local v = cam and cam.ViewportSize or Vector2.new(960, 540)
    return v.X / 2, v.Y / 2
end

local function moveMouseCenter()
    local x, y = screenCenter()
    if mode == 2 and mousemoveabs then
        pcall(mousemoveabs, x, y)
    else
        pcall(function() VIM:SendMouseMoveEvent(x, y, game) end)
    end
end

-- klik kiri di tengah layar (basic attack)
local function clickCenter()
    local x, y = screenCenter()
    if mode == 2 and mouse1click then
        pcall(mousemoveabs, x, y)
        pcall(mouse1click)
        return
    end
    pcall(function()
        VIM:SendMouseMoveEvent(x, y, game)
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.04)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
end

local function setKey(key, state)
    if held[key] == state then return end
    held[key] = state
    press(key, state)
end

local function releaseMove()
    for _, k in ipairs({ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Space }) do
        if held[k] then setKey(k, false) end
    end
    local c = lp.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum and mode == 3 then hum:Move(Vector3.zero) end
end

local function releaseKeys()
    for _, k in ipairs({ Enum.KeyCode.One, Enum.KeyCode.Three, Enum.KeyCode.Q, Enum.KeyCode.E }) do
        pcall(press, k, false)
    end
end

local function resetEsc()
    esc.act, esc.untilT, esc.level, esc.wdPos = nil, 0, 0, nil
end

-- v52: lompat = tekan tombol SPASI (hum.Jump saja tidak bekerja di banyak game)
local spaceUntil = 0
local function jumpNow(hum)
    if hum then hum.Jump = true end
    spaceUntil = os.clock() + 0.2
    setKey(Enum.KeyCode.Space, true)
end

local function releaseAll()
    camFocus, aimPart, faceDir = nil, nil, nil
    releaseMove()
    nav.lastPos = nil
    nav.detourUntil = 0
    esc.act, esc.untilT, esc.wdPos = nil, 0, nil
end

----------------------------------------------------------------
-- KARAKTER & RESPAWN
----------------------------------------------------------------
local function getChar()
    local c = lp.Character
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return c, h, r end
end

local function guiShown(o)
    local cur = o
    while cur and cur ~= game do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("ScreenGui") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return true
end

local respCache = { t = 0, btn = nil, ready = false }
local function findRespawn()
    local now = os.clock()
    if now - respCache.t < 0.3 then
        if not respCache.btn then return nil, false end
        if respCache.btn.Parent then return respCache.btn, respCache.ready end
    end
    respCache.t, respCache.btn, respCache.ready = now, nil, false
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return nil, false end
    for _, o in ipairs(pg:GetDescendants()) do
        if (o:IsA("TextButton") or o:IsA("TextLabel")) and o.Text ~= ""
            and not (gui and o:IsDescendantOf(gui)) then
            local txt = o.Text:gsub("<[^>]+>", ""):lower()
            if #txt <= 40 and txt:find("respawn", 1, true) and guiShown(o) then
                local btn = o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton") or o
                local ready = not txt:find("%d")
                if ready and btn:IsA("GuiButton") then
                    if btn.Active == false then ready = false end
                    local ok, inter = pcall(function() return btn.Interactable end)
                    if ok and inter == false then ready = false end
                end
                if not respCache.btn or (ready and not respCache.ready) then
                    respCache.btn, respCache.ready = btn, ready
                end
                if ready then break end
            end
        end
    end
    return respCache.btn, respCache.ready
end

local function clickGui(btn, alt)
    if alt then
        pcall(function() if firesignal then firesignal(btn.MouseButton1Click) end end)
        pcall(function() if firesignal then firesignal(btn.Activated) end end)
        return
    end
    pcall(function()
        local inset = GuiService:GetGuiInset()
        local sg = btn:FindFirstAncestorOfClass("ScreenGui")
        if sg and sg.IgnoreGuiInset then inset = Vector2.zero end
        local c = btn.AbsolutePosition + btn.AbsoluteSize / 2 + inset
        VIM:SendMouseMoveEvent(c.X, c.Y, game)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 0)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 0)
    end)
end

local function hookChar(c)
    task.spawn(function()
        local h = c:WaitForChild("Humanoid", 10)
        if h then
            table.insert(conns, h.Died:Connect(function()
                if alive() and running then S.deadFlag = true end
            end))
        end
    end)
end
if lp.Character then hookChar(lp.Character) end

----------------------------------------------------------------
-- DETEKSI MONSTER
----------------------------------------------------------------
local function mobPart(m)
    return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
end

local function textState(t)
    for _, key in ipairs(EXCLUDE) do
        if t:find(key, 1, true) then return -1 end
    end
    for _, m in ipairs(MOBS) do
        if m.st ~= 0 and t:find(m.key, 1, true) then return m.st end
    end
    return 0
end

-- -1 = dikecualikan, 0 = abaikan / bukan monster daftar, 1 = target, 2 = hindari
local function modelState(m)
    local s = textState(m.Name:lower())
    if s ~= 0 then return s end
    local h = m:FindFirstChildOfClass("Humanoid")
    if h then return textState(h.DisplayName:lower()) end
    return 0
end

local cache = { t = 0, targets = {}, avoids = {}, excluded = {} }

local function scan(age)
    age = age or 0.5
    if os.clock() - cache.t < age then return cache end
    cache.t = os.clock()
    local targets, avoids, excluded, seen = {}, {}, {}, {}

    local function add(st, m)
        if not m or seen[m] then return end
        seen[m] = true
        if st == -1 then table.insert(excluded, m) return end
        local h = m:FindFirstChildOfClass("Humanoid")
        local p = mobPart(m)
        if p and (not h or h.Health > 0) then
            if st == 1 then
                table.insert(targets, { m = m, p = p })
            elseif st == 2 and T.avoid then
                table.insert(avoids, { m = m, p = p })
            end
        end
    end

    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("Model") then
            if not seen[o] and not Players:GetPlayerFromCharacter(o) then
                local st = modelState(o)
                if st ~= 0 then add(st, o) end
            end
        elseif o:IsA("TextLabel") and o.Text ~= "" then
            local st = textState(o.Text:lower())
            if st ~= 0 then
                local m = o:FindFirstAncestorOfClass("Model")
                if m and m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) then
                    add(st, m)
                end
            end
        end
    end
    cache.targets, cache.avoids, cache.excluded = targets, avoids, excluded
    return cache
end

local function nearest(list, pos)
    local best, bestD
    for _, e in ipairs(list) do
        if e.p and e.p.Parent then
            local d = flatDist(e.p.Position, pos)
            if not bestD or d < bestD then best, bestD = e, d end
        end
    end
    return best, bestD
end

local function mobAlive(m)
    if not (m and m.Parent) then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    return not h or h.Health > 0
end

----------------------------------------------------------------
-- RUTE PATROLI
----------------------------------------------------------------
-- jarak datar dari pos ke garis rute (gabungan semua segmen)
-- titik terdekat pada garis rute (gabungan semua segmen) + jarak datarnya
local function routeNearest(pos)
    if #ROUTE == 1 then return flatDist(pos, ROUTE[1]), ROUTE[1] end
    local best, bestPt = math.huge, ROUTE[1]
    for i = 1, #ROUTE - 1 do
        local a, b = ROUTE[i], ROUTE[i + 1]
        local dx, dz = b.X - a.X, b.Z - a.Z
        local len2 = dx * dx + dz * dz
        local t = 0
        if len2 > 1e-6 then
            t = math.clamp(((pos.X - a.X) * dx + (pos.Z - a.Z) * dz) / len2, 0, 1)
        end
        local px, pz = a.X + dx * t, a.Z + dz * t
        local ex, ez = pos.X - px, pos.Z - pz
        local d = math.sqrt(ex * ex + ez * ez)
        if d < best then best, bestPt = d, Vector3.new(px, a.Y + (b.Y - a.Y) * t, pz) end
    end
    return best, bestPt
end

local function routeDist(pos)
    return (routeNearest(pos))
end

-- v49: tarik arah gerak kembali ke rute bila bot mulai jauh (dipakai saat menghindar / menjauh)
local function routePull(pos, dir)
    local lim = num("drift")
    if lim <= 0 or S.respRoute then return dir end
    local d, pt = routeNearest(pos)
    local start = lim * 0.4
    if d < start then return dir end
    local to = flatUnit(pt - pos)
    if not to then return dir end
    local k = math.clamp((d - start) / (lim - start), 0, 1) * 1.5
    local nd = dir + to * k
    return nd.Magnitude > 0.01 and nd.Unit or dir
end

local function nearestRouteIdx(pos)
    local bestI, bestD = 1, nil
    for i, p in ipairs(ROUTE) do
        local d = flatDist(p, pos)
        if not bestD or d < bestD then bestI, bestD = i, d end
    end
    return bestI
end

local routeFolder = nil
local function drawRoute()
    if routeFolder then pcall(function() routeFolder:Destroy() end) routeFolder = nil end
    if not T.route then return end
    local f = Instance.new("Folder")
    f.Name = "MHRoute"
    for i, p in ipairs(ROUTE) do
        local part = Instance.new("Part")
        part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
        part.Shape = Enum.PartType.Ball
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(60, 170, 255)
        part.Transparency = 0.35
        part.Size = Vector3.new(2, 2, 2)
        part.Position = p
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 30, 0, 18)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 250
        local tl = Instance.new("TextLabel")
        tl.Size = UDim2.new(1, 0, 1, 0)
        tl.BackgroundTransparency = 1
        tl.Text = tostring(i)
        tl.TextColor3 = Color3.new(1, 1, 1)
        tl.TextStrokeTransparency = 0
        tl.Font = Enum.Font.GothamBold
        tl.TextSize = 14
        tl.Parent = bb
        bb.Parent = part
        part.Parent = f
    end
    f.Parent = workspace
    routeFolder = f
end

----------------------------------------------------------------
-- PENANDA MONSTER (HIJAU = target, KUNING = hindari)
----------------------------------------------------------------
local MARK = { list = {} }
function MARK.clear()
    for _, h in ipairs(MARK.list) do pcall(function() h:Destroy() end) end
    MARK.list = {}
end
function MARK.add(m, color)
    if not gui or #MARK.list >= 26 then return end -- batas Highlight Roblox (31)
    pcall(function()
        local x = Instance.new("Highlight")
        x.Adornee = m
        x.FillColor, x.OutlineColor = color, color
        x.FillTransparency, x.OutlineTransparency = 0.55, 0
        x.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        x.Parent = gui
        table.insert(MARK.list, x)
    end)
end

local function setHighlight(m)
    if hl and hl.Adornee == m then return end
    if hl then pcall(function() hl:Destroy() end) hl = nil end
    if m and gui then
        pcall(function()
            hl = Instance.new("Highlight")
            hl.Adornee = m
            hl.FillColor = Color3.fromRGB(255, 0, 0)
            hl.OutlineColor = Color3.fromRGB(255, 70, 70)
            hl.FillTransparency = 0.45
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = gui
        end)
    end
end

task.spawn(function()
    while alive() do
        task.wait(2)
        if gui and not gui.Parent then break end
        MARK.clear()
        if T.marks and gui then
            pcall(function()
                local c = scan(1)
                local c0 = lp.Character
                local r = c0 and c0:FindFirstChild("HumanoidRootPart")
                local origin = r and r.Position
                for _, e in ipairs(c.avoids) do
                    if e.p.Parent and (not origin or flatDist(e.p.Position, origin) < 200) then
                        MARK.add(e.m, Color3.fromRGB(255, 225, 30))
                    end
                end
                for _, e in ipairs(c.targets) do
                    if e.p.Parent and e.m ~= curTarget and (not origin or flatDist(e.p.Position, origin) < 200) then
                        MARK.add(e.m, Color3.fromRGB(40, 255, 70))
                    end
                end
            end)
        end
    end
    MARK.clear()
end)

----------------------------------------------------------------
-- KAMERA
----------------------------------------------------------------
RunService:BindToRenderStep("MHCamLock", Enum.RenderPriority.Camera.Value + 1, function()
    if not alive() then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    if running and not S.recovering then
        if aimPart and aimPart.Parent then
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aimPart.Position)
            camLook = flatUnit(cam.CFrame.LookVector)
            return
        end
        if camFocus and camFocus.Parent then
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, camFocus.Position), 0.3)
            camLook = flatUnit(cam.CFrame.LookVector)
            return
        end
    end
    if running and faceDir and os.clock() - faceT < 0.3 then
        local tgt = flatUnit(faceDir)
        if tgt then
            local lv = cam.CFrame.LookVector
            camLook = camLook or flatUnit(lv) or tgt
            local nl = camLook:Lerp(tgt, 0.2)
            camLook = nl.Magnitude > 0.05 and nl.Unit or tgt
            local y = lv.Y
            local hor = math.sqrt(math.max(0, 1 - y * y))
            local pos = cam.CFrame.Position
            cam.CFrame = CFrame.lookAt(pos, pos + camLook * hor + Vector3.new(0, y, 0))
            return
        end
    end
    camLook = nil
end)

----------------------------------------------------------------
-- NAVIGASI
----------------------------------------------------------------
local function rayParams()
    local ignore = {}
    if lp.Character then table.insert(ignore, lp.Character) end
    if routeFolder then table.insert(ignore, routeFolder) end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl.Character then table.insert(ignore, pl.Character) end
    end
    local c = scan()
    for _, e in ipairs(c.targets) do table.insert(ignore, e.m) end
    for _, e in ipairs(c.avoids) do table.insert(ignore, e.m) end
    for _, m in ipairs(c.excluded) do table.insert(ignore, m) end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = ignore
    rp.IgnoreWater = true
    return rp
end

local function rotY(v, deg)
    local r = math.rad(deg)
    local c, s = math.cos(r), math.sin(r)
    return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
end

local function solid(inst)
    return inst:IsA("Terrain") or inst.CanCollide
end

local function solidHit(origin, dir, dist, rp)
    local res = workspace:Raycast(origin, dir * dist, rp)
    local n = 0
    while res and not solid(res.Instance) and n < 4 do
        local f = rp.FilterDescendantsInstances
        table.insert(f, res.Instance)
        rp.FilterDescendantsInstances = f
        res = workspace:Raycast(origin, dir * dist, rp)
        n = n + 1
    end
    if res and solid(res.Instance) then return res end
    return nil
end

-- lereng landai bukan dinding; rintangan rendah -> dilompati
local function blockedOld(root, dir, rp)
    local dist = num("wall")
    local hit
    for _, h in ipairs({ 0, -1.5 }) do
        local r = solidHit(root.Position + Vector3.new(0, h, 0), dir, dist, rp)
        if r and r.Normal.Y < 0.65 then hit = r break end
    end
    if not hit then return false end
    local up = solidHit(root.Position + Vector3.new(0, num("stepup"), 0), dir, dist, rp)
    if not up then
        nav.stepT = os.clock()
        return false
    end
    return true
end

----------------------------------------------------------------
-- v52: DETEKSI GUNDUKAN / TEMBOK DI DEPAN BOT
--   clear = bebas
--   slope = lereng landai -> cukup jalan biasa
--   jump  = gundukan / tembok yang tidak bisa dilewati jalan biasa tapi cukup rendah -> DILOMPATI
--   wall  = terlalu tinggi (> "Tinggi lompat maks") -> tidak bisa, cari jalan lain
----------------------------------------------------------------
local CLEAR = { kind = "clear", rise = 0, dist = 99 }
local DOWN = Vector3.new(0, -1, 0)

local function probe(root, dir, rp, quiet)
    local now = os.clock()
    local function out(kind, rise, d, txt)
        if not quiet then nav.obsText, nav.obsT = txt, now end
        return { kind = kind, rise = rise, dist = d }
    end

    -- sedang di udara (lompat): jangan dihitung ulang dari ketinggian udara
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if hum and hum.FloorMaterial == Enum.Material.Air then return CLEAR end

    local ground = solidHit(root.Position, DOWN, 10, rp)
    if not ground then return CLEAR end
    local feet = ground.Position.Y
    local px, pz = root.Position.X, root.Position.Z
    local dist = num("wall")
    local jmax = math.max(num("jumpmax"), 1)
    local B = 1.2 -- sinar terendah (tonjolan di bawah ini dilewati otomatis oleh Humanoid)

    local function ray(h)
        return solidHit(Vector3.new(px, feet + h, pz), dir, dist, rp)
    end

    local h1, h2 = ray(B), ray(B + 1)
    local low = h1 or h2
    if not low then
        -- kaki bebas; cek benda setinggi badan yang melayang (tidak bisa dilompati)
        if ray(B + 2.2) then return out("wall", B + 2.2, dist, "penghalang setinggi badan (tak bisa)") end
        return CLEAR
    end
    local hd = flatDist(low.Position, root.Position)

    -- lereng landai: tidak perlu lompat
    if low.Normal.Y >= 0.65 then
        return out("slope", 0, hd, "lereng landai (jalan)")
    end

    -- ukur tinggi: sapu sinar ke atas selama masih mengenai benda
    local lastHit = h2 and (B + 1) or B
    local topFree = nil
    if not h2 then
        topFree = B + 1
    else
        local h = B + 2
        while h <= jmax + B + 0.01 do
            if ray(h) then lastHit = h else topFree = h break end
            h = h + 1
        end
    end
    if not topFree then
        return out("wall", jmax + B, hd, string.format("tembok > %.0f studs (tak bisa)", jmax))
    end

    -- perhalus: sinar dari atas ke bawah untuk mencari permukaan atas gundukan
    local rise = lastHit + 0.5
    local topY
    for _, off in ipairs({ 0.3, 1.0 }) do
        local o = Vector3.new(low.Position.X + dir.X * off, feet + jmax + B + 1.5, low.Position.Z + dir.Z * off)
        local d = solidHit(o, DOWN, jmax + B + 4, rp)
        if d and (not topY or d.Position.Y > topY) then topY = d.Position.Y end
    end
    if topY then rise = math.clamp(topY - feet, lastHit, lastHit + 1) end

    if rise > jmax then
        return out("wall", rise, hd, string.format("tembok %.1f > %.0f (tak bisa)", rise, jmax))
    end
    return out("jump", rise, hd, string.format("gundukan %.1f -> lompat", rise))
end

local function blocked(root, dir, rp, quiet)
    if not T.hop then return blockedOld(root, dir, rp) end
    local r = probe(root, dir, rp, quiet)
    if r.kind == "jump" then
        -- tidak bisa dilewati dengan jalan biasa tapi rendah -> lompat saat sudah dekat
        if r.dist <= num("hop") then nav.stepT = os.clock() end
        return false
    end
    return r.kind == "wall"
end

local function navDir(root, desired)
    local now = os.clock()
    local rp = rayParams()
    local commit = 1.2
    if now < nav.detourUntil then
        local d = rotY(desired, nav.detourAng)
        if not blocked(root, d, rp, true) then return d end
        nav.detourUntil = 0
    end
    if not blocked(root, desired, rp) then return desired end
    local sb = nav.sideBias
    for _, a in ipairs({ 45 * sb, -45 * sb, 90 * sb, -90 * sb, 135 * sb, -135 * sb, 180 }) do
        local d = rotY(desired, a)
        if not blocked(root, d, rp, true) then
            nav.detourAng, nav.detourUntil = a, now + commit
            return d
        end
    end
    nav.detourAng, nav.detourUntil = 180, now + commit
    return rotY(desired, 180)
end

local function checkStuck(root, hum)
    local now = os.clock()
    local fp = Vector3.new(root.Position.X, 0, root.Position.Z)
    -- v46: baru mulai bergerak lagi setelah berhenti -> jangan dibandingkan dengan posisi lama
    if now - nav.moveIntentT > 0.3 then nav.lastPos = nil end
    if not nav.lastPos then
        nav.lastPos, nav.lastPosT = fp, now
    elseif now - nav.lastPosT >= 0.5 then
        if (fp - nav.lastPos).Magnitude < 0.7 then
            nav.stuckCount = nav.stuckCount + 1
            if nav.stuckCount % 2 == 0 then nav.sideBias = -nav.sideBias end
            nav.detourAng = 90 * nav.sideBias
            nav.detourUntil = now + 1.2
            nav.jumpUntil = now + 1.0
        end
        nav.lastPos, nav.lastPosT = fp, now
    end
    if hum and now < nav.jumpUntil then jumpNow(hum) end
end

local function resetNav()
    nav.stuckCount, nav.jumpUntil = 0, 0
    nav.progD = nil
    nav.wps = nil
    nav.lastPos = nil
    nav.detourUntil = 0
    nav.lastGoal = nil
end

local function computePath(root, target)
    nav.lastPathT = os.clock()
    local ok, path = pcall(function()
        local p = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
        p:ComputeAsync(root.Position, target)
        return p
    end)
    if ok and path and path.Status == Enum.PathStatus.Success then
        nav.wps = path:GetWaypoints()
        nav.wpIdx = 2
        nav.wpUntil = os.clock() + 8
        return true
    end
    return false
end

-- memutari monster HINDARI sambil tetap menuju tujuan
local orbit = { side = 1, untilT = 0 }
local function applyAvoid(root, dir)
    if not T.avoid then return dir end
    local R = num("avoid") * (S.returning and 0.5 or 1)
    if R <= 0 then return dir end
    local pos, now = root.Position, os.clock()
    local changed = false
    local rd, rpt = routeNearest(pos)
    local toRoute = (not S.respRoute and rd > num("drift") * 0.25) and flatUnit(rpt - pos) or nil
    for _, a in ipairs(scan().avoids) do
        if a.p and a.p.Parent then
            local off = Vector3.new(pos.X - a.p.Position.X, 0, pos.Z - a.p.Position.Z)
            local d = off.Magnitude
            local buf = R + 8
            if d < buf then
                local out = d > 0.1 and off / d or Vector3.new(1, 0, 0)
                if dir:Dot(out) < 0.3 then
                    local tan = Vector3.new(-out.Z, 0, out.X)
                    if now > orbit.untilT then
                        -- v49: putari dari sisi yang mengarah ke rute (bila sudah agak jauh dari rute)
                        local ref = toRoute or dir
                        orbit.side = (tan:Dot(ref) < 0) and -1 or 1
                        orbit.untilT = now + 3
                    end
                    tan = tan * orbit.side
                    local k = math.clamp((buf - d) / 8, 0, 1)
                    if d < R * 0.8 then k = 2 end
                    local nd = tan + out * k
                    if nd.Magnitude > 0.01 then dir, changed = nd.Unit, true end
                end
            end
        end
    end
    if changed then dir = routePull(pos, dir) end
    return dir
end

local function threatened(root)
    if not T.avoid then S.fleeing = false return nil end
    local a, d = nearest(scan().avoids, root.Position)
    if not a then S.fleeing = false return nil end
    -- v46: histeresis: mulai menjauh di < avoid, baru berhenti setelah > avoid + 6
    S.fleeing = d < num("avoid") + (S.fleeing and 6 or 0)
    if S.fleeing then return a end
end

----------------------------------------------------------------
-- GERAK
----------------------------------------------------------------
local function steer(dir, noFace)
    if not noFace then faceDir, faceT = dir, os.clock() end
    local cf = workspace.CurrentCamera.CFrame
    local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
    look = look.Magnitude > 0 and look.Unit or Vector3.new(0, 0, -1)
    right = right.Magnitude > 0 and right.Unit or Vector3.new(1, 0, 0)
    local f, r = dir:Dot(look), dir:Dot(right)
    local function axis(key, v)
        local on = held[key]
        setKey(key, (on and v > 0.18) or (not on and v > 0.4))
    end
    axis(Enum.KeyCode.W, f)
    axis(Enum.KeyCode.S, -f)
    axis(Enum.KeyCode.D, r)
    axis(Enum.KeyCode.A, -r)
end

local function drive(hum, root, d, noFace)
    nav.lastDriveDir = d
    nav.moveIntentT = os.clock()
    if nav.moveIntentT - nav.stepT < 0.35 then jumpNow(hum) end
    if mode == 3 then
        if not noFace then faceDir, faceT = d, os.clock() end
        hum:MoveTo(root.Position + d * 12)
    else
        steer(d, noFace)
    end
end

local function moveDir(hum, root, dir, noFace)
    checkStuck(root, hum)
    drive(hum, root, applyAvoid(root, navDir(root, dir)), noFace)
end

local function moveAway(hum, root, fromPos, noFace)
    local away = Vector3.new(root.Position.X - fromPos.X, 0, root.Position.Z - fromPos.Z)
    away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
    away = routePull(root.Position, away) -- v49: menjauh tapi tetap dekat rute
    moveDir(hum, root, away, noFace)
end

-- chase = true: tujuan bergerak (monster). Jarak yang tidak berkurang BUKAN tanda tersangkut.
local function stepToward(hum, root, target, noFace, chase)
    S.goal = target
    if not nav.lastGoal or (nav.lastGoal - target).Magnitude > 15 then
        nav.progD = nil
        nav.wps = nil
        nav.lastGoal = target
    end
    local diff = target - root.Position
    local flat = Vector3.new(diff.X, 0, diff.Z)
    if flat.Magnitude < 0.01 then return end
    local now = os.clock()
    checkStuck(root, hum)

    -- tidak ada kemajuan -> lompat + cari jalur (pathfinding)
    local dNow = flat.Magnitude
    if not nav.progD or now - nav.progT >= 1.5 then
        if not chase and nav.progD and nav.progD - dNow < 3 and not threatened(root) then
            nav.stuckCount = nav.stuckCount + 1
            nav.jumpUntil = now + 1.0
            nav.detourUntil = 0
            if nav.stuckCount % 2 == 0 then nav.sideBias = -nav.sideBias end
            if now - nav.lastPathT > 2 then computePath(root, target) end
        end
        nav.progD, nav.progT = dNow, now
    end

    local dir
    if chase then nav.wps = nil end
    if nav.wps and now < nav.wpUntil then
        local wp = nav.wps[nav.wpIdx]
        while wp and flatDist(wp.Position, root.Position) < 4 do
            nav.wpIdx = nav.wpIdx + 1
            wp = nav.wps[nav.wpIdx]
        end
        if wp then
            if wp.Action == Enum.PathWaypointAction.Jump then jumpNow(hum) end
            dir = flatUnit(wp.Position - root.Position)
        else
            nav.wps = nil
        end
    else
        nav.wps = nil
    end

    if dir then
        drive(hum, root, applyAvoid(root, dir), noFace)
    else
        drive(hum, root, applyAvoid(root, navDir(root, flat.Unit)), noFace)
    end
end

----------------------------------------------------------------
-- LEPAS TERSANGKUT (bertingkat)
----------------------------------------------------------------
local function ignoreMob(m, secs)
    if not m then return end
    ignored[m] = os.clock() + (secs or 20)
    if curTarget == m then curTarget = nil end
    setHighlight(nil)
end

local function startEscape(hum, root, now)
    if esc.level == 0 then
        print(string.format("[MonsterHunt] tersangkut di %d, %d, %d | %s",
            math.floor(root.Position.X + 0.5), math.floor(root.Position.Y + 0.5),
            math.floor(root.Position.Z + 0.5), statusLabel and statusLabel.Text or "-"))
    end
    esc.level = esc.level + 1
    esc.lastT = now
    esc.wdPos = nil
    releaseMove()
    resetNav()
    aimPart = nil

    local base = flatUnit(nav.lastDriveDir or root.CFrame.LookVector) or Vector3.new(0, 0, -1)
    local side = (esc.level % 2 == 0) and -1 or 1
    local lvl = esc.level
    if lvl == 1 then
        esc.act, esc.dir, esc.jump, esc.untilT = "dir", rotY(base, 90 * side), true, now + 1.2
        setStatus("tersangkut: geser + lompat")
    elseif lvl == 2 then
        esc.act, esc.dir, esc.jump, esc.untilT = "dir", rotY(base, 180), true, now + 1.5
        setStatus("tersangkut: mundur + lompat")
    elseif lvl == 3 then
        esc.act, esc.dir, esc.jump, esc.untilT = "dir", rotY(base, math.random(120, 240)), true, now + 2
        setStatus("tersangkut: arah acak")
    elseif lvl == 4 then
        esc.act = "path"
        esc.target = S.goal or ROUTE[S.pIdx]
        computePath(root, esc.target)
        esc.untilT = now + 4
        setStatus("tersangkut: cari jalur lain")
    else
        if curTarget then ignoreMob(curTarget, 30) end
        esc.act, esc.dir, esc.jump, esc.untilT = "dir", rotY(base, math.random(90, 270)), true, now + 3
        esc.level = 2
        setStatus("tersangkut: arah acak (lama)")
    end
end

local function escapeStep(hum, root)
    local now = os.clock()
    if now < esc.untilT then
        aimPart = nil
        if esc.act == "path" and esc.target then
            stepToward(hum, root, esc.target, true)
        elseif esc.act == "dir" and esc.dir then
            if esc.jump then jumpNow(hum) end
            drive(hum, root, applyAvoid(root, esc.dir), true)
        else
            releaseMove()
        end
        return true
    end
    if esc.act then
        esc.act, esc.wdPos = nil, nil
        releaseMove()
        resetNav()
    end
    if not T.esc or now - nav.moveIntentT > 0.4 then
        esc.wdPos = nil
        if now - esc.lastT > 10 then esc.level = 0 end
        return false
    end
    local fp = Vector3.new(root.Position.X, 0, root.Position.Z)
    if not esc.wdPos or (fp - esc.wdPos).Magnitude > 2.5 then
        esc.wdPos, esc.wdT = fp, now
        return false
    end
    if now - esc.wdT < math.max(num("esc"), 1) then return false end
    startEscape(hum, root, now)
    return true
end

----------------------------------------------------------------
-- PEMILIHAN TARGET (HANYA 1)
----------------------------------------------------------------
local function nearAvoid(pos)
    if not T.avoid then return false end
    for _, a in ipairs(scan().avoids) do
        if a.p.Parent and flatDist(a.p.Position, pos) < num("avoid") then return true end
    end
    return false
end

-- soft = true untuk target yang sedang dikejar (batas dilonggarkan agar tidak bolak-balik)
local function mobBlocked(m, p, root, soft)
    local t = ignored[m]
    if t and t > os.clock() then return true end
    if nearAvoid(p.Position) then return true end -- v46: target dijaga monster HINDARI
    if T.leash and num("leash") > 0 and routeDist(p.Position) > num("leash") + (soft and 15 or 0) then
        return true
    end
    return p.Position.Y - root.Position.Y > num("tall") + (soft and 5 or 0)
end


local function pickTarget(root)
    local now = os.clock()
    for m, t in pairs(ignored) do
        if t <= now or not m.Parent then ignored[m] = nil end
    end
    if curTarget and not mobAlive(curTarget) then S.lastKillT = now end -- v49: target mati = kill
    if curTarget then
        local p = mobAlive(curTarget) and mobPart(curTarget)
        local keep = false
        if p then
            local ig = ignored[curTarget]
            if not (ig and ig > now) then
                if not mobBlocked(curTarget, p, root, true) then
                    S.badT, keep = nil, true
                else
                    S.badT = S.badT or now
                    keep = now - S.badT < 1.5
                end
            end
        end
        if keep then return curTarget end
        curTarget, S.badT = nil, nil
        setHighlight(nil)
    end
    local best, bestD
    for _, e in ipairs(scan().targets) do
        if e.p.Parent and mobAlive(e.m) and not mobBlocked(e.m, e.p, root) and not nearAvoid(e.p.Position) then
            local d = (e.p.Position - root.Position).Magnitude
            if d < num("range") and (not bestD or d < bestD) then best, bestD = e, d end
        end
    end
    if best then
        curTarget = best.m
        S.badT, S.inRange, S.approachT = nil, false, nil
        S.dmgHp, S.dmgT = nil, now
        setHighlight(curTarget)
    end
    return curTarget
end

----------------------------------------------------------------
-- SERANGAN JARAK DEKAT
-- urutan prioritas: skill 3 (bila siap) -> skill 1 (bila siap) -> klik kiri (basic attack)
----------------------------------------------------------------
-- ikuti target selama "secs" detik (dipakai saat jeda pilih skill & saat menahan E)
local function holdFollow(mob, p, secs)
    local t0 = os.clock()
    while running and alive() and mobAlive(mob) and os.clock() - t0 < secs do
        local _, hum, root = getChar()
        if not root then break end
        aimPart = p
        if flatDist(p.Position, root.Position) > num("atk") + 2 then
            stepToward(hum, root, p.Position, true, true)
        else
            releaseMove()
        end
        task.wait(0.05)
    end
end

-- pilih skill (1/3) lalu lepas dengan E: hold = 0 -> klik E sekali, hold > 0 -> tahan E selama hold dtk
local function useSkill(mob, p, key, hold)
    aimPart = p
    moveMouseCenter()
    tapKey(key)                         -- pilih skill
    holdFollow(mob, p, num("sel"))
    if not (running and alive()) then return end
    moveMouseCenter()
    press(Enum.KeyCode.E, true)         -- lepas skill
    if hold > 0 then
        holdFollow(mob, p, hold)
    else
        task.wait(0.06)
    end
    press(Enum.KeyCode.E, false)
end

local function attack(mob, p)
    local now = os.clock()
    if now < S.busyUntil then return end

    -- target tidak berkurang HP terlalu lama -> ganti target
    local h = mob:FindFirstChildOfClass("Humanoid")
    if h then
        if S.dmgHp == nil or h.Health < S.dmgHp - 0.5 then S.dmgHp, S.dmgT = h.Health, now end
        if now - S.dmgT > 15 then
            ignoreMob(mob, 20)
            setStatus("HP target tidak berkurang, ganti target")
            return
        end
    end

    moveMouseCenter()
    if T.s3 and now - S.lastS3 >= num("cd3") then
        setStatus(string.format("skill 3: pilih 3 + tahan E %.1f dtk", num("hold3")))
        useSkill(mob, p, Enum.KeyCode.Three, math.clamp(num("hold3"), 0.1, 10))
        S.lastS3 = os.clock()
        S.busyUntil = S.lastS3 + num("gap")
        return
    end
    if T.s1 and now - S.lastS1 >= num("cd1") then
        setStatus("skill 1: pilih 1 + klik E")
        useSkill(mob, p, Enum.KeyCode.One, 0)
        S.lastS1 = os.clock()
        S.busyUntil = S.lastS1 + num("gap")
        return
    end
    local cd1 = T.s1 and math.max(0, num("cd1") - (now - S.lastS1)) or 0
    local cd3 = T.s3 and math.max(0, num("cd3") - (now - S.lastS3)) or 0
    if T.basic then
        if now - S.lastClick >= num("click") then
            clickCenter()
            S.lastClick = os.clock()
        end
        setStatus(string.format("basic attack | S1 %.1f  S3 %.0f", cd1, cd3))
    else
        setStatus(string.format("tunggu cooldown | S1 %.1f  S3 %.0f", cd1, cd3))
    end
end

local function fight(hum, root, mob, p)
    local now = os.clock()
    local d = flatDist(p.Position, root.Position)

    -- monster HINDARI terlalu dekat -> menjauh dulu (dengan histeresis)
    local th = threatened(root)
    if th and th.p.Parent then
        camFocus, aimPart = nil, nil
        -- target ada di dekat monster HINDARI -> lepas, supaya tidak kejar-kabur-kejar terus
        if flatDist(p.Position, th.p.Position) < num("avoid") + 6 then ignoreMob(mob, 10) end
        moveAway(hum, root, th.p.Position)
        setStatus("menjauhi monster HINDARI")
        return
    end

    -- histeresis jarak: dekati sampai (atk - 2), lepas bila > (atk + 1.5)
    local atk = num("atk")
    if S.inRange then
        if d > atk + 1.5 then S.inRange = false end
    elseif d <= math.max(atk - 2, 2.5) then
        S.inRange = true
    end

    if not S.inRange then
        -- kamera mengikuti arah jalan (W stabil), tidak dipaksa menatap target
        camFocus, aimPart = nil, nil
        S.approachT = S.approachT or now
        if now - S.approachT > num("giveup") then
            ignoreMob(mob, 20)
            S.approachT = nil
            resetNav()
            return
        end
        stepToward(hum, root, p.Position, false, true)
        setStatus(string.format("mendekat ke %s (%.0f)", mob.Name, d))
        return
    end

    S.approachT = nil
    releaseMove()
    camFocus, aimPart = p, p
    attack(mob, p)
end

----------------------------------------------------------------
-- PATROLI
----------------------------------------------------------------
local function patrolStep(hum, root)
    local now = os.clock()
    local wp = ROUTE[S.pIdx]
    if flatDist(wp, root.Position) < num("reach") or now - S.pT > num("wptime") then
        if T.pingpong then
            local nx = S.pIdx + S.pDir
            if nx < 1 or nx > #ROUTE then
                S.pDir = -S.pDir
                nx = S.pIdx + S.pDir
            end
            S.pIdx = math.clamp(nx, 1, #ROUTE)
        else
            S.pDir = 1
            S.pIdx = S.pIdx % #ROUTE + 1
        end
        S.pT = now
        resetNav()
        wp = ROUTE[S.pIdx]
    end
    stepToward(hum, root, wp)
    local note = threatened(root) and " (memutari monster HINDARI)" or ""
    setStatus(string.format("patroli titik %d/%d %s%s", S.pIdx, #ROUTE, S.pDir > 0 and ">" or "<", note))
end

----------------------------------------------------------------
-- LOOP UTAMA
----------------------------------------------------------------
local function mainStep()
    local char, hum, root = getChar()
    if not root then
        releaseAll()
        resetNav()
        curTarget = nil
        setHighlight(nil)
        local c0 = lp.Character
        local h0 = c0 and c0:FindFirstChildOfClass("Humanoid")
        if h0 and h0.Health <= 0 then S.deadFlag = true end
        if S.deadFlag and T.resp then
            local btn, ready = findRespawn()
            if btn and ready then
                if os.clock() - S.lastRespClick > 2 then
                    S.respClicks = S.respClicks + 1
                    setStatus("klik tombol Respawn")
                    clickGui(btn, S.respClicks % 2 == 0)
                    S.lastRespClick = os.clock()
                else
                    setStatus("menunggu respawn...")
                end
            elseif btn then
                setStatus("mati: menunggu tombol Respawn aktif")
            else
                setStatus("mati: menunggu respawn...")
            end
        else
            setStatus("menunggu karakter...")
        end
        return
    end

    if os.clock() - S.charAddedT < 1.5 then return end

    -- klik Q (pakai senjata): sekali saat mulai & sekali setiap respawn
    if S.qChar ~= char and os.clock() >= S.qAt then
        releaseMove()
        S.qChar = char
        if T.q then
            task.wait(0.3)
            setStatus("klik Q (pakai senjata)")
            tapKey(Enum.KeyCode.Q)
            task.wait(0.6)
        end
        return
    end

    if S.needNearest then
        S.needNearest = false
        S.pIdx = nearestRouteIdx(root.Position)
        S.pT = os.clock()
        resetNav()
    end

    -- v51: setelah respawn -> tunggu 2 dtk, lalu jalan lewat rute kembali (tanpa menyerang)
    if S.respRoute and not T.rroute then S.respRoute = false end
    if S.respRoute then
        local now = os.clock()
        camFocus, aimPart = nil, nil
        if curTarget then curTarget = nil setHighlight(nil) end
        S.inRange, S.approachT = false, nil
        if now < S.respAt then
            releaseMove()
            setStatus(string.format("respawn: kembali ke rute dalam %.1f dtk", S.respAt - now))
            return
        end
        if escapeStep(hum, root) then return end
        local wp = RESP_ROUTE[S.rrIdx]
        if flatDist(wp, root.Position) < num("reach") or now - S.rrT > num("wptime") then
            S.rrIdx = S.rrIdx + 1
            S.rrT = now
            resetNav()
            if S.rrIdx > #RESP_ROUTE then
                S.respRoute = false
                S.needNearest = true
                S.returning = false
                S.lastKillT = now
                releaseMove()
                setStatus("sampai di rute patroli")
                return
            end
            wp = RESP_ROUTE[S.rrIdx]
        end
        -- v53: tidak lagi spam lompat; lompat hanya bila ada gundukan (deteksi rintangan) / tersangkut
        stepToward(hum, root, wp)
        setStatus(string.format("respawn: rute kembali titik %d/%d", S.rrIdx, #RESP_ROUTE))
        return
    end

    if escapeStep(hum, root) then return end

    -- HP rendah: lepas target, menjauh dari monster, tunggu pulih
    if T.retreat and lowHp() then S.recovering = true end
    if S.recovering then
        if not T.retreat or hpOk() then
            S.recovering = false
            S.needNearest = true
            resetNav()
        else
            camFocus, aimPart = nil, nil
            if curTarget then curTarget = nil setHighlight(nil) end
            local c = scan()
            local danger, dd = nearest(c.targets, root.Position)
            local a2, d2 = nearest(c.avoids, root.Position)
            if a2 and (not dd or d2 < dd) then danger, dd = a2, d2 end
            if routeDist(root.Position) > num("leash") + 30 then
                stepToward(hum, root, ROUTE[nearestRouteIdx(root.Position)])
                setStatus("HP rendah: kembali ke rute")
            elseif danger and dd < 40 then
                moveAway(hum, root, danger.p.Position)
                setStatus("HP rendah: menjauh dari monster")
            else
                releaseMove()
                setStatus(string.format("HP rendah: tunggu pulih (%d%%)", math.floor(hpPct() or 0)))
            end
            return
        end
    end

    -- v49: KEMBALI KE RUTE (terlalu jauh dari rute / lama tidak kill)
    if T.ret then
        local now = os.clock()
        local rd = routeDist(root.Position)
        if not S.returning then
            if num("drift") > 0 and rd > num("drift") then
                S.returning, S.retWhy = true, "terlalu jauh dari rute"
            elseif num("nokill") > 0 and now - S.lastKillT > num("nokill") and rd > num("reach") * 2 then
                S.returning, S.retWhy = true, "lama tidak kill"
            end
            if S.returning then
                S.retIdx, S.retT = nearestRouteIdx(root.Position), now
                if curTarget then ignoreMob(curTarget, 10) end
                curTarget = nil
                setHighlight(nil)
                camFocus, aimPart = nil, nil
                S.inRange, S.approachT = false, nil
                resetNav()
            end
        end
        if S.returning then
            local wp = ROUTE[S.retIdx]
            if flatDist(wp, root.Position) < num("reach") or rd < num("reach") then
                -- sudah kembali di rute: lanjut patroli dari titik ini
                S.returning = false
                S.pIdx, S.pT = nearestRouteIdx(root.Position), now
                S.lastKillT = now
                resetNav()
            else
                if now - S.retT > num("wptime") then
                    -- titik ini sulit dicapai: coba titik rute di sebelahnya
                    local nx = S.retIdx + S.pDir
                    if nx < 1 or nx > #ROUTE then nx = S.retIdx - S.pDir end
                    S.retIdx = math.clamp(nx, 1, #ROUTE)
                    S.retT = now
                    resetNav()
                    wp = ROUTE[S.retIdx]
                end
                camFocus, aimPart = nil, nil
                if T.retjump then jumpNow(hum) end
                stepToward(hum, root, wp)
                setStatus(string.format("kembali ke rute titik %d (%s, %.0f studs)", S.retIdx, S.retWhy, rd))
                return
            end
        end
    else
        S.returning = false
    end

    local mob = pickTarget(root)
    if mob then
        local p = mobPart(mob)
        if not p then ignoreMob(mob, 20) return end
        fight(hum, root, mob, p)
        return
    end

    camFocus, aimPart = nil, nil
    patrolStep(hum, root)
end

task.spawn(function()
    while alive() do
        if gui and not gui.Parent then break end
        task.wait(0.05)
        if held[Enum.KeyCode.Space] and os.clock() > spaceUntil then setKey(Enum.KeyCode.Space, false) end
        if running then
            local ok, err = pcall(mainStep)
            if not ok then
                warn("[MonsterHunt] " .. tostring(err))
                releaseAll()
                releaseKeys()
                task.wait(0.5)
            end
        end
    end
    releaseAll()
    releaseKeys()
end)

----------------------------------------------------------------
-- RESPAWN KARAKTER
----------------------------------------------------------------
table.insert(conns, lp.CharacterAdded:Connect(function(newChar)
    if not alive() then return end
    S.charAddedT = os.clock()
    S.qAt = os.clock() + Q_DELAY -- v54: klik Q 5 dtk setelah respawn
    hookChar(newChar)
    S.deadFlag = false
    S.needNearest = true
    S.recovering = false
    S.returning, S.lastKillT = false, os.clock()
    S.inRange, S.approachT = false, nil
    -- v51: jalani rute kembali 2 dtk setelah respawn
    S.respRoute = T.rroute and running
    S.rrIdx, S.respAt, S.rrT = 1, os.clock() + RESP_DELAY, os.clock() + RESP_DELAY
    releaseAll()
    releaseKeys()
    resetNav()
    resetEsc()
    curTarget = nil
    setHighlight(nil)
    table.clear(held)
end))

----------------------------------------------------------------
-- TETAP JALAN SETELAH REJOIN / PINDAH SERVER / PINDAH MAP
----------------------------------------------------------------
do
    local qot = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
    local queued = false
    local LB, RB = "[" .. "==[", "]" .. "==]"
    table.insert(conns, lp.OnTeleport:Connect(function(state)
        if not alive() or not qot then return end
        if state == Enum.TeleportState.Failed then queued = false return end
        if queued or not env.MH45_SRC then return end
        if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
            queued = true
            local ok, js = pcall(function() return Http:JSONEncode(exportCfg()) end)
            local code = "local e=(getgenv and getgenv()) or _G e.MH45_CFG=" .. string.format("%q", ok and js or "")
                .. " local SRC=" .. LB .. env.MH45_SRC .. RB
                .. " e.MH45_SRC=SRC local f,er=loadstring(SRC) if f then f() else warn(er) end"
            pcall(qot, code)
        end
    end))
end

----------------------------------------------------------------
-- GUI
----------------------------------------------------------------
local function setRunning(v)
    running = v
    if not startBtn then return end
    if running then
        startBtn.Text = "STOP"
        startBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        S.recovering = false
        S.qChar = nil          -- klik Q lagi saat mulai
        S.qAt = 0              -- v54: saat START langsung klik Q
        S.needNearest = true
        S.deadFlag = false
        S.lastS1, S.lastS3, S.lastClick, S.busyUntil = -1e9, -1e9, -1e9, 0
        S.returning, S.lastKillT = false, os.clock()
        S.inRange, S.approachT = false, nil
        S.respRoute = false
        resetNav()
        resetEsc()
        setStatus("berjalan")
    else
        startBtn.Text = "START"
        startBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 70)
        releaseAll()
        releaseKeys()
        setHighlight(nil)
        curTarget = nil
        setStatus("berhenti")
    end
end

local routeBtnRefresh, routeToggleRefresh
local function buildGui()
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end

    gui = Instance.new("ScreenGui")
    gui.Name = "MonsterHuntV45"
    gui.ResetOnSpawn = false
    pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = lp:WaitForChild("PlayerGui") end

    local HEADER_H, BODY_H = 80, 330
    local frame = mk("Frame", {
        Size = UDim2.new(0, 250, 0, HEADER_H + BODY_H + 6), Position = UDim2.new(0, 20, 0, 80),
        BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0, Active = true,
        ClipsDescendants = true,
    }, gui)
    mk("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)

    local title = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Color3.fromRGB(45, 45, 55), BorderSizePixel = 0,
        Text = "  Monster Hunt v54", TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    }, frame)
    mk("UICorner", { CornerRadius = UDim.new(0, 8) }, title)

    do
        local dragging, dragStart, startPos
        table.insert(conns, title.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, i.Position, frame.Position
            end
        end))
        table.insert(conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    local body = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, BODY_H), Position = UDim2.new(0, 0, 0, HEADER_H),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 5, ScrollBarImageColor3 = Color3.fromRGB(120, 120, 140),
        ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(0, 0, 0, 600),
    }, frame)

    local function label(y, txt, parent)
        return mk("TextLabel", {
            Size = UDim2.new(1, -18, 0, 16), Position = UDim2.new(0, 6, 0, y), BackgroundTransparency = 1,
            Text = txt, TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.Gotham, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, parent or body)
    end

    local function button(y, txt, x, w, color, parent)
        return mk("TextButton", {
            Size = UDim2.new(0, w, 0, 24), Position = UDim2.new(0, x, 0, y),
            BackgroundColor3 = color or Color3.fromRGB(60, 60, 75), BorderSizePixel = 0,
            Text = txt, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12,
        }, parent or body)
    end

    startBtn = button(30, "START", 6, 238, Color3.fromRGB(40, 150, 70), frame)
    statusLabel = label(58, "Status: berhenti", frame)
    statusLabel.Size = UDim2.new(1, -12, 0, 16)
    hpLabel = label(2, "HP -")
    posLabel = label(18, "Pos -")
    obsLabel = label(34, "Rintangan: -")

    startBtn.MouseButton1Click:Connect(function()
        for _, b in pairs(boxes) do pcall(function() b:ReleaseFocus() end) end
        setRunning(not running)
    end)

    local ty = 54
    -- v48: pilihan TARGET / HINDARI / ABAIKAN dipindah ke pop up menu
    local ST_COLORS = {
        [0] = Color3.fromRGB(70, 70, 80),
        [1] = Color3.fromRGB(50, 90, 140),
        [2] = Color3.fromRGB(160, 110, 30),
    }
    local openBtn = button(ty, "", 6, 232, Color3.fromRGB(90, 60, 130))
    local function summary()
        local nt, na = 0, 0
        for _, m in ipairs(MOBS) do
            if m.st == 1 then nt = nt + 1 elseif m.st == 2 then na = na + 1 end
        end
        openBtn.Text = string.format("Pilih monster  (Target %d | Hindari %d)  >", nt, na)
    end
    summary()
    ty = ty + 31

    local POP_W = 300
    local popup = mk("Frame", {
        Size = UDim2.new(0, POP_W, 0, 34 + #MOBS * 30 + 8), Position = UDim2.new(0, 280, 0, 80),
        BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0, Active = true,
        Visible = false, ZIndex = 20,
    }, gui)
    mk("UICorner", { CornerRadius = UDim.new(0, 8) }, popup)
    mk("UIStroke", { Color = Color3.fromRGB(110, 80, 160), Thickness = 1.5 }, popup)
    local popTitle = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Color3.fromRGB(60, 45, 85), BorderSizePixel = 0,
        Text = "  Pilih Monster", TextColor3 = Color3.new(1, 1, 1), ZIndex = 21,
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    }, popup)
    mk("UICorner", { CornerRadius = UDim.new(0, 8) }, popTitle)
    local popClose = mk("TextButton", {
        Size = UDim2.new(0, 22, 0, 20), Position = UDim2.new(1, -26, 0, 3),
        BackgroundColor3 = Color3.fromRGB(190, 50, 50), BorderSizePixel = 0, ZIndex = 22,
        Text = "X", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12,
    }, popup)
    mk("UICorner", { CornerRadius = UDim.new(0, 5) }, popClose)

    -- pop up bisa digeser lewat judulnya
    do
        local dragging, dragStart, startPos
        table.insert(conns, popTitle.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, i.Position, popup.Position
            end
        end))
        table.insert(conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                popup.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    local OPTS = { { 1, "TARGET" }, { 2, "HINDARI" }, { 0, "ABAIKAN" } }
    for i, m in ipairs(MOBS) do
        local y = 34 + (i - 1) * 30
        mk("TextLabel", {
            Size = UDim2.new(0, 118, 0, 24), Position = UDim2.new(0, 8, 0, y), BackgroundTransparency = 1,
            Text = m.name, TextColor3 = Color3.fromRGB(230, 230, 230), ZIndex = 21,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, popup)
        local opts = {}
        local function refresh()
            for _, o in ipairs(opts) do
                local on = (m.st == o.v)
                o.b.BackgroundColor3 = on and ST_COLORS[o.v] or Color3.fromRGB(45, 45, 52)
                o.b.TextColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(140, 140, 150)
            end
        end
        for k, o in ipairs(OPTS) do
            local b = mk("TextButton", {
                Size = UDim2.new(0, 54, 0, 24), Position = UDim2.new(0, 128 + (k - 1) * 56, 0, y),
                BorderSizePixel = 0, Text = o[2], ZIndex = 22,
                Font = Enum.Font.GothamBold, TextSize = 10,
            }, popup)
            mk("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
            table.insert(opts, { v = o[1], b = b })
            b.MouseButton1Click:Connect(function()
                m.st = o[1]
                cache.t = 0
                curTarget = nil
                setHighlight(nil)
                refresh()
                summary()
            end)
        end
        refresh()
    end

    openBtn.MouseButton1Click:Connect(function()
        if not popup.Visible then
            -- muncul di samping kanan menu utama
            popup.Position = UDim2.new(frame.Position.X.Scale, frame.Position.X.Offset + 258,
                frame.Position.Y.Scale, frame.Position.Y.Offset)
        end
        popup.Visible = not popup.Visible
    end)
    popClose.MouseButton1Click:Connect(function() popup.Visible = false end)

    local function toggleBtn(text, key, onChange)
        local b = button(ty, "", 6, 232)
        local function refresh()
            b.Text = (T[key] and "[ON]  " or "[OFF] ") .. text
            b.BackgroundColor3 = T[key] and Color3.fromRGB(50, 90, 140) or Color3.fromRGB(70, 70, 80)
        end
        refresh()
        b.MouseButton1Click:Connect(function()
            T[key] = not T[key]
            cache.t = 0
            if onChange then onChange(T[key]) end
            refresh()
        end)
        ty = ty + 27
        return refresh
    end

    toggleBtn("Klik Q (senjata) saat mulai/respawn", "q")
    toggleBtn("Skill 1 (tombol 1)", "s1")
    toggleBtn("Skill 3 (tombol 3)", "s3")
    toggleBtn("Basic attack (klik kiri)", "basic")
    toggleBtn("Hindari monster HINDARI", "avoid")
    toggleBtn("Batasi target dekat rute", "leash", function() curTarget = nil setHighlight(nil) end)
    toggleBtn("Patroli bolak-balik", "pingpong")
    toggleBtn("Deteksi gundukan & lompati", "hop")
    toggleBtn("Kembali ke rute bila terlalu jauh", "ret", function(v) if not v then S.returning = false end end)
    toggleBtn("Spam lompat saat kembali ke rute", "retjump")
    toggleBtn("Rute kembali setelah respawn", "rroute", function(v) if not v then S.respRoute = false end end)
    toggleBtn("Mundur saat HP rendah", "retreat")
    toggleBtn("Lepas tersangkut", "esc", function() resetEsc() end)
    toggleBtn("Auto Respawn", "resp")
    toggleBtn("Tandai monster hijau/kuning", "marks", function(v) if not v then MARK.clear() end end)
    routeToggleRefresh = toggleBtn("Tampilkan titik rute", "route", function() drawRoute() if routeBtnRefresh then routeBtnRefresh() end end)

    local nearBtn = button(ty, "Patroli dari titik terdekat", 6, 232, Color3.fromRGB(70, 100, 70))
    nearBtn.MouseButton1Click:Connect(function()
        S.needNearest = true
    end)
    ty = ty + 30

    local modeBtn = button(ty, "Input: " .. MODE_NAMES[mode], 6, 112)
    modeBtn.MouseButton1Click:Connect(function()
        releaseAll()
        mode = mode % 3 + 1
        modeBtn.Text = "Input: " .. MODE_NAMES[mode]
    end)
    local srcBtn = button(ty, "HP: " .. SRC_NAMES[hpSrc], 126, 112)
    srcBtn.MouseButton1Click:Connect(function()
        hpSrc = hpSrc % 4 + 1
        HPR.guiLabel, HPR.lastScan = nil, 0
        srcBtn.Text = "HP: " .. SRC_NAMES[hpSrc]
    end)
    ty = ty + 30

    local FIELDS = {
        { "cd1", "Cooldown skill 1 (dtk)" }, { "cd3", "Cooldown skill 3 (dtk)" },
        { "click", "Jeda klik kiri (dtk)" }, { "gap", "Jeda setelah skill" },
        { "atk", "Jarak serang" }, { "range", "Jarak cari" },
        { "leash", "Jarak maks dari rute" }, { "avoid", "Jarak hindari" },
        { "hplow", "HP rendah (%)" }, { "hpok", "HP pulih (%)" },
        { "tall", "Beda tinggi maks" }, { "wall", "Jarak tembok" },
        { "stepup", "Batu (mode lama)" }, { "esc", "Lepas tersangkut (dtk)" },
        { "reach", "Jarak sampai titik" }, { "wptime", "Batas per titik (dtk)" },
        { "giveup", "Batas kejar (dtk)" }, { "hold3", "Tahan E skill 3 (dtk)" },
        { "sel", "Jeda pilih skill (dtk)" }, { "drift", "Maks jauh dari rute" },
        { "nokill", "Batas tanpa kill (dtk)" },
        { "jumpmax", "Tinggi lompat maks" }, { "hop", "Jarak mulai lompat" },
    }
    for i, f in ipairs(FIELDS) do
        local col = (i - 1) % 2
        local x = 6 + col * 118
        mk("TextLabel", {
            Size = UDim2.new(0, 116, 0, 13), Position = UDim2.new(0, x, 0, ty), BackgroundTransparency = 1,
            Text = f[2], TextColor3 = Color3.fromRGB(180, 180, 190), Font = Enum.Font.Gotham, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, body)
        local txt = tostring(DEFAULTS[f[1]])
        if savedCfg and savedCfg.f and tonumber(savedCfg.f[f[1]]) then txt = tostring(savedCfg.f[f[1]]) end
        boxes[f[1]] = mk("TextBox", {
            Size = UDim2.new(0, 110, 0, 20), Position = UDim2.new(0, x, 0, ty + 13),
            BackgroundColor3 = Color3.fromRGB(40, 40, 50), BorderSizePixel = 0,
            Text = txt, TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false,
        }, body)
        if col == 1 then ty = ty + 36 end
    end
    if #FIELDS % 2 == 1 then ty = ty + 36 end
    body.CanvasSize = UDim2.new(0, 0, 0, ty + 8)

    local closeBtn = mk("TextButton", {
        Size = UDim2.new(0, 22, 0, 20), Position = UDim2.new(1, -26, 0, 3),
        BackgroundColor3 = Color3.fromRGB(190, 50, 50), BorderSizePixel = 0,
        Text = "X", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12,
    }, frame)
    mk("UICorner", { CornerRadius = UDim.new(0, 5) }, closeBtn)
    local minBtn = mk("TextButton", {
        Size = UDim2.new(0, 22, 0, 20), Position = UDim2.new(1, -52, 0, 3),
        BackgroundColor3 = Color3.fromRGB(90, 90, 110), BorderSizePixel = 0,
        Text = "-", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14,
    }, frame)
    mk("UICorner", { CornerRadius = UDim.new(0, 5) }, minBtn)

    -- v50: tombol munculkan / sembunyikan titik patroli
    local routeBtn = mk("TextButton", {
        Size = UDim2.new(0, 52, 0, 20), Position = UDim2.new(1, -108, 0, 3),
        BorderSizePixel = 0, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 11,
    }, frame)
    mk("UICorner", { CornerRadius = UDim.new(0, 5) }, routeBtn)
    routeBtnRefresh = function()
        routeBtn.Text = T.route and "Titik ON" or "Titik OFF"
        routeBtn.BackgroundColor3 = T.route and Color3.fromRGB(40, 120, 200) or Color3.fromRGB(90, 90, 110)
    end
    routeBtnRefresh()
    routeBtn.MouseButton1Click:Connect(function()
        T.route = not T.route
        drawRoute()
        routeBtnRefresh()
        if routeToggleRefresh then routeToggleRefresh() end
    end)

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        frame.Size = minimized and UDim2.new(0, 250, 0, HEADER_H) or UDim2.new(0, 250, 0, HEADER_H + BODY_H + 6)
        minBtn.Text = minimized and "+" or "-"
    end)

    -- tombol X = berhenti total (tidak ikut dijalankan ulang saat teleport)
    closeBtn.MouseButton1Click:Connect(function()
        if env.MH45_CLEANUP then env.MH45_CLEANUP() end
        env.MH45_SRC = nil
    end)
end

env.MH45_CLEANUP = function()
    running = false
    if env.MH45_ID == ID then env.MH45_ID = ID + 1 end -- hentikan semua loop instance ini
    pcall(releaseAll)
    pcall(releaseKeys)
    pcall(setHighlight, nil)
    pcall(MARK.clear)
    if routeFolder then pcall(function() routeFolder:Destroy() end) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() RunService:UnbindFromRenderStep("MHCamLock") end)
    if gui then pcall(function() gui:Destroy() end) end
    env.MH45_CLEANUP = nil
end

buildGui()
drawRoute()
setStatus("berhenti")

-- lanjut otomatis bila sebelum teleport/rejoin bot sedang berjalan
if savedCfg and savedCfg.running then
    task.delay(1, function()
        if alive() and not running then setRunning(true) end
    end)
end
]==]

local env = (getgenv and getgenv()) or _G
env.MH45_SRC = SRC
local fn, err = loadstring(SRC)
if not fn then
    warn("[MonsterHunt] gagal memuat script: " .. tostring(err))
    return
end
fn()
