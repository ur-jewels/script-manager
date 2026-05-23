--[[
╔══════════════════════════════════════════════════════════════╗
║           WSM - Wels Script Manager                          ║
║           Credit   : @Wels                                   ║
║           CMD      : /wsm                                    ║
╚══════════════════════════════════════════════════════════════╝
]]

-- ============================================================
--  [ KONFIGURASI ]
-- ============================================================

local CONFIG = {
    cmd         = "wsm",         -- command untuk buka menu
    title       = "WSM - Wels Script Manager",
    version     = "v1.0",
    credit      = "@Wels",

    -- Warna UI (ARGB)
    col_bg      = 0xE0111111,    -- background utama
    col_header  = 0xFF1A1A2E,    -- header bar
    col_accent  = 0xFF00CCFF,    -- aksen biru
    col_btn     = 0xFF16213E,    -- tombol normal
    col_btn_hov = 0xFF0F3460,    -- tombol hover
    col_btn_act = 0xFF00CCFF,    -- tombol active/klik
    col_white   = 0xFFFFFFFF,
    col_gray    = 0xFF888888,
    col_green   = 0xFF00FF88,
    col_red     = 0xFFFF4444,
    col_yellow  = 0xFFFFCC00,

    -- Ukuran window
    win_x   = 200,
    win_y   = 150,
    win_w   = 360,
    win_h   = 400,
}

-- ============================================================
--  [ STATE ]
-- ============================================================

local UI = {
    visible     = false,
    dragging    = false,
    drag_ox     = 0,
    drag_oy     = 0,
    x           = CONFIG.win_x,
    y           = CONFIG.win_y,
    w           = CONFIG.win_w,
    h           = CONFIG.win_h,
    hover_btn   = nil,
    status_msg  = "",
    status_col  = 0xFFFFFFFF,
    status_timer = 0,
    scripts     = {},   -- list script yang terdeteksi
    scroll      = 0,
    anim        = 0.0,  -- animasi fade-in (0.0 - 1.0)
}

-- ============================================================
--  [ UTILITY ]
-- ============================================================

local function chatPrint(color, msg)
    if sampAddChatMessage then
        sampAddChatMessage(msg, color)
    end
end

local function setStatus(msg, col)
    UI.status_msg   = msg
    UI.status_col   = col or CONFIG.col_white
    UI.status_timer = os.clock() + 3.0
end

local function isHovered(x, y, w, h)
    if not UI.visible then return false end
    local ok, cx, cy = pcall(getCursorPos)
    if not ok or not cx then return false end
    return cx >= x and cx <= x + w and cy >= y and cy <= y + h
end

local function drawRoundRect(x, y, w, h, color, r)
    r = r or 6
    -- Simulasi rounded rect dengan beberapa rect + circle
    pcall(dxDrawRectangle, x + r, y,     w - r*2, h,     color)
    pcall(dxDrawRectangle, x,     y + r, w,       h-r*2, color)
    pcall(dxDrawCircle,    x + r,     y + r,     r, 0, 360, 16, color)
    pcall(dxDrawCircle,    x + w - r, y + r,     r, 0, 360, 16, color)
    pcall(dxDrawCircle,    x + r,     y + h - r, r, 0, 360, 16, color)
    pcall(dxDrawCircle,    x + w - r, y + h - r, r, 0, 360, 16, color)
end

-- Blend alpha untuk animasi
local function blendAlpha(color, alpha_mul)
    local a = math.floor(bit.rshift(bit.band(color, 0xFF000000), 24) * alpha_mul)
    return bit.bor(bit.band(color, 0x00FFFFFF), bit.lshift(a, 24))
end

-- ============================================================
--  [ SCRIPT MANAGER - Core Functions ]
-- ============================================================

-- Ambil list semua script yang loaded di MonetLoader
local function getScriptList()
    local list = {}
    -- Iterasi semua script yang sedang berjalan
    for _, scr in ipairs(getAllScripts()) do
        local name = scr:getName()
        local path = scr:getFilename()
        -- Skip script ini sendiri
        if scr ~= thisScript() then
            table.insert(list, {
                name   = name,
                path   = path,
                script = scr,
                status = "running",
            })
        end
    end
    return list
end

-- Reload satu script
local function reloadScript(scr)
    if not scr then return false end
    local ok = pcall(function()
        scr:reload()
    end)
    return ok
end

-- Reload semua script
local function reloadAllScripts()
    local count  = 0
    local failed = 0
    UI.scripts = getScriptList()
    for _, s in ipairs(UI.scripts) do
        local ok = reloadScript(s.script)
        if ok then
            count = count + 1
        else
            failed = failed + 1
        end
    end
    return count, failed
end

-- Stop satu script
local function stopScript(scr)
    if not scr then return false end
    local ok = pcall(function() scr:unload() end)
    return ok
end

-- ============================================================
--  [ DRAW FUNCTIONS ]
-- ============================================================

local function drawButton(label, x, y, w, h, hov_id)
    local hovered = isHovered(x, y, w, h)
    if hovered then UI.hover_btn = hov_id end

    local bg = hovered and CONFIG.col_btn_hov or CONFIG.col_btn
    pcall(dxDrawRectangle, x, y, w, h, bg)

    -- Border tipis
    pcall(dxDrawRectangle, x,     y,     w, 1, CONFIG.col_accent)
    pcall(dxDrawRectangle, x,     y+h-1, w, 1, CONFIG.col_accent)
    pcall(dxDrawRectangle, x,     y,     1, h, CONFIG.col_accent)
    pcall(dxDrawRectangle, x+w-1, y,     1, h, CONFIG.col_accent)

    pcall(dxDrawText,
        label,
        x, y, x + w, y + h,
        CONFIG.col_white, 1.0,
        "default-bold", "center", "center"
    )

    return hovered
end

local function drawScriptRow(s, x, y, w, idx)
    local row_h = 32
    local hovered = isHovered(x, y, w, row_h)
    local bg = hovered and CONFIG.col_btn_hov or
               (idx % 2 == 0 and 0xFF0D0D1A or 0xFF111122)
    pcall(dxDrawRectangle, x, y, w, row_h, bg)

    -- Dot status hijau
    pcall(dxDrawRectangle, x + 8, y + 13, 6, 6, CONFIG.col_green)

    -- Nama script
    local name = s.name
    if #name > 28 then name = name:sub(1, 25) .. "..." end
    pcall(dxDrawText,
        name,
        x + 22, y, x + w - 70, y + row_h,
        CONFIG.col_white, 0.85,
        "default", "left", "center"
    )

    -- Tombol Reload kecil
    local btn_x = x + w - 65
    local btn_hov = isHovered(btn_x, y + 5, 28, 22)
    pcall(dxDrawRectangle, btn_x, y+5, 28, 22,
        btn_hov and CONFIG.col_accent or CONFIG.col_btn_hov)
    pcall(dxDrawText, "↺", btn_x, y+5, btn_x+28, y+27,
        CONFIG.col_white, 0.9, "default-bold", "center", "center")

    -- Tombol Stop kecil
    local stop_x = x + w - 33
    local stop_hov = isHovered(stop_x, y + 5, 28, 22)
    pcall(dxDrawRectangle, stop_x, y+5, 28, 22,
        stop_hov and CONFIG.col_red or CONFIG.col_btn_hov)
    pcall(dxDrawText, "✕", stop_x, y+5, stop_x+28, y+27,
        CONFIG.col_white, 0.9, "default-bold", "center", "center")

    return {
        reload_hov = btn_hov,
        stop_hov   = stop_hov,
        reload_x   = btn_x,  reload_y = y+5,
        stop_x     = stop_x, stop_y   = y+5,
        row_y      = y, row_h = row_h,
    }
end

-- ============================================================
--  [ RENDER MAIN UI ]
-- ============================================================

local rowMeta = {}   -- simpan posisi tombol per baris

local function renderUI()
    if not UI.visible then
        if UI.anim > 0 then
            UI.anim = math.max(0, UI.anim - 0.08)
        else
            return
        end
    else
        UI.anim = math.min(1.0, UI.anim + 0.1)
    end

    local alpha = UI.anim
    if alpha <= 0 then return end

    local x, y, w, h = UI.x, UI.y, UI.w, UI.h
    UI.hover_btn = nil
    rowMeta = {}

    -- ── Background ──
    local bg = blendAlpha(CONFIG.col_bg, alpha)
    pcall(dxDrawRectangle, x, y, w, h, bg)

    -- ── Header bar ──
    local hdr_h = 36
    pcall(dxDrawRectangle, x, y, w, hdr_h, blendAlpha(CONFIG.col_header, alpha))
    pcall(dxDrawRectangle, x, y + hdr_h, w, 2, blendAlpha(CONFIG.col_accent, alpha))

    -- Judul
    pcall(dxDrawText,
        "⚙  " .. CONFIG.title .. "  " .. CONFIG.version,
        x + 10, y, x + w - 40, y + hdr_h,
        blendAlpha(CONFIG.col_accent, alpha), 1.0,
        "default-bold", "left", "center"
    )

    -- Tombol X tutup
    local close_hov = isHovered(x + w - 30, y + 5, 24, 24)
    pcall(dxDrawRectangle, x+w-30, y+5, 24, 24,
        close_hov and blendAlpha(CONFIG.col_red, alpha)
                   or blendAlpha(CONFIG.col_btn, alpha))
    pcall(dxDrawText, "✕", x+w-30, y+5, x+w-6, y+29,
        blendAlpha(CONFIG.col_white, alpha), 1.0,
        "default-bold", "center", "center")

    -- ── Tombol aksi utama ──
    local btn_y   = y + hdr_h + 10
    local btn_h   = 34
    local btn_pad = 8

    -- [RELOAD ALL]
    drawButton(
        "↺  RELOAD ALL SCRIPTS",
        x + btn_pad, btn_y,
        w - btn_pad*2, btn_h, "reload_all"
    )

    -- [REFRESH LIST]
    drawButton(
        "⟳  REFRESH LIST",
        x + btn_pad, btn_y + btn_h + 6,
        (w - btn_pad*2) / 2 - 3, btn_h, "refresh"
    )

    -- [STOP ALL]
    local stop_col = CONFIG.col_btn
    local stop_hov = isHovered(
        x + btn_pad + (w - btn_pad*2)/2 + 3,
        btn_y + btn_h + 6,
        (w - btn_pad*2)/2 - 3, btn_h
    )
    pcall(dxDrawRectangle,
        x + btn_pad + (w-btn_pad*2)/2 + 3,
        btn_y + btn_h + 6,
        (w-btn_pad*2)/2 - 3, btn_h,
        stop_hov and CONFIG.col_red or CONFIG.col_btn
    )
    pcall(dxDrawText, "✕  STOP ALL",
        x + btn_pad + (w-btn_pad*2)/2 + 3,
        btn_y + btn_h + 6,
        x + w - btn_pad,
        btn_y + btn_h + 6 + btn_h,
        CONFIG.col_white, 1.0,
        "default-bold", "center", "center"
    )

    -- ── Divider + label list ──
    local list_top = btn_y + btn_h*2 + 22
    pcall(dxDrawRectangle, x, list_top, w, 1, blendAlpha(0xFF222233, alpha))
    pcall(dxDrawText,
        "  LOADED SCRIPTS (" .. #UI.scripts .. ")",
        x, list_top + 2, x + w, list_top + 18,
        blendAlpha(CONFIG.col_gray, alpha), 0.8,
        "default", "left", "center"
    )

    -- ── List script ──
    local list_y   = list_top + 20
    local list_h   = h - (list_y - y) - 40
    local row_h    = 32
    local max_rows = math.floor(list_h / row_h)

    -- Clipping area hint (dxDrawRectangle transparan sebagai boundary visual)
    pcall(dxDrawRectangle, x, list_y, w, list_h, 0x22000000)

    for i, s in ipairs(UI.scripts) do
        local row_idx = i - 1 - UI.scroll
        if row_idx >= 0 and row_idx < max_rows then
            local ry = list_y + row_idx * row_h
            rowMeta[i] = drawScriptRow(s, x, ry, w, i)
        end
    end

    -- ── Status bar ──
    local sb_y = y + h - 28
    pcall(dxDrawRectangle, x, sb_y, w, 28, blendAlpha(CONFIG.col_header, alpha))
    pcall(dxDrawRectangle, x, sb_y, w, 1, blendAlpha(CONFIG.col_accent, alpha))

    local status = UI.status_msg ~= "" and UI.status_msg
                   or ("Credit: " .. CONFIG.credit .. "  |  /wsm untuk toggle")
    local scol = UI.status_msg ~= "" and UI.status_col or CONFIG.col_gray
    if UI.status_timer > 0 and os.clock() > UI.status_timer then
        UI.status_msg = ""
    end
    pcall(dxDrawText,
        status,
        x + 8, sb_y, x + w, sb_y + 28,
        blendAlpha(scol, alpha), 0.85,
        "default", "left", "center"
    )
end

-- ============================================================
--  [ INPUT HANDLER ]
-- ============================================================

local lastClick = 0

local function handleClick(button, state, cx, cy)
    if not UI.visible then return end
    if button ~= 0 or state ~= 1 then  -- klik kiri, press
        -- Release drag
        if button == 0 and state == 0 then
            UI.dragging = false
        end
        return
    end

    local now = os.clock()
    if now - lastClick < 0.15 then return end
    lastClick = now

    local x, y, w, h = UI.x, UI.y, UI.w, UI.h
    local hdr_h = 36

    -- Tombol close
    if isHovered(x+w-30, y+5, 24, 24) then
        UI.visible = false
        return
    end

    -- Drag header
    if isHovered(x, y, w-30, hdr_h) then
        UI.dragging = true
        UI.drag_ox  = cx - x
        UI.drag_oy  = cy - y
        return
    end

    local btn_y  = y + hdr_h + 10
    local btn_h  = 34

    -- RELOAD ALL
    if isHovered(x+8, btn_y, w-16, btn_h) then
        setStatus("⟳ Reloading semua script...", CONFIG.col_yellow)
        local ok, fail = reloadAllScripts()
        setStatus(
            string.format("✔ Reload selesai: %d ok, %d gagal", ok, fail),
            ok > 0 and CONFIG.col_green or CONFIG.col_red
        )
        UI.scripts = getScriptList()
        return
    end

    -- REFRESH LIST
    if isHovered(x+8, btn_y+btn_h+6, (w-16)/2-3, btn_h) then
        UI.scripts = getScriptList()
        setStatus("✔ List diperbarui: " .. #UI.scripts .. " script", CONFIG.col_green)
        return
    end

    -- STOP ALL
    if isHovered(x+8+(w-16)/2+3, btn_y+btn_h+6, (w-16)/2-3, btn_h) then
        local count = 0
        for _, s in ipairs(UI.scripts) do
            if stopScript(s.script) then count = count + 1 end
        end
        UI.scripts = {}
        setStatus("✕ Dihentikan: " .. count .. " script", CONFIG.col_red)
        return
    end

    -- Tombol per baris
    for i, meta in pairs(rowMeta) do
        local s = UI.scripts[i]
        if s then
            -- Reload baris
            if isHovered(meta.reload_x, meta.reload_y, 28, 22) then
                local ok = reloadScript(s.script)
                setStatus(
                    ok and ("↺ Reload: " .. s.name)
                       or ("✕ Gagal reload: " .. s.name),
                    ok and CONFIG.col_green or CONFIG.col_red
                )
                UI.scripts = getScriptList()
                return
            end
            -- Stop baris
            if isHovered(meta.stop_x, meta.stop_y, 28, 22) then
                local ok = stopScript(s.script)
                setStatus(
                    ok and ("✕ Dihentikan: " .. s.name)
                       or ("✕ Gagal stop: " .. s.name),
                    ok and CONFIG.col_red or CONFIG.col_yellow
                )
                UI.scripts = getScriptList()
                return
            end
        end
    end
end

local function handleMouseMove(cx, cy)
    if UI.dragging then
        UI.x = cx - UI.drag_ox
        UI.y = cy - UI.drag_oy
        -- Batas layar
        UI.x = math.max(0, math.min(UI.x, 1920 - UI.w))
        UI.y = math.max(0, math.min(UI.y, 1080 - UI.h))
    end
end

-- ============================================================
--  [ THREADS ]
-- ============================================================

local function renderLoop()
    while true do
        wait(0)
        pcall(renderUI)
    end
end

local function inputLoop()
    while true do
        wait(0)
        if UI.visible then
            -- Update posisi mouse untuk drag
            local ok, cx, cy = pcall(getCursorPos)
            if ok and cx then
                handleMouseMove(cx, cy)
            end
        end
    end
end

-- ============================================================
--  [ COMMAND & EVENTS ]
-- ============================================================

function onPlayerCommand(cmd)
    if cmd == "/" .. CONFIG.cmd then
        UI.visible = not UI.visible
        if UI.visible then
            UI.scripts = getScriptList()
            setStatus("✔ " .. #UI.scripts .. " script terdeteksi", CONFIG.col_green)
            showCursor(true)
        else
            showCursor(false)
        end
        return false  -- jangan kirim ke server
    end
end

function onWindowMessage(msg, wparam, lparam)
    -- WM_LBUTTONDOWN = 0x0201, WM_LBUTTONUP = 0x0202
    if msg == 0x0201 or msg == 0x0202 then
        local state = msg == 0x0201 and 1 or 0
        local ok, cx, cy = pcall(getCursorPos)
        if ok and cx then
            pcall(handleClick, 0, state, cx, cy)
        end
    end
end

-- ============================================================
--  [ MAIN ]
-- ============================================================

function main()
    repeat wait(300) until isSampAvailable()
    wait(2000)

    -- Daftar command handler
    sampRegisterChatCommand(CONFIG.cmd, function()
        UI.visible = not UI.visible
        if UI.visible then
            UI.scripts = getScriptList()
            setStatus("✔ " .. #UI.scripts .. " script terdeteksi", CONFIG.col_green)
            pcall(showCursor, true)
        else
            pcall(showCursor, false)
        end
    end)

    chatPrint(CONFIG.col_accent,
        "  [WSM] Wels Script Manager loaded | /" .. CONFIG.cmd .. " untuk buka menu | @Wels")

    -- Jalankan threads
    lua_thread.create(renderLoop)
    lua_thread.create(inputLoop)

    while true do wait(0) end
end

-- ============================================================
--  [ CLEANUP ]
-- ============================================================

function onScriptTerminate(script, quitGame)
    if script == thisScript() then
        pcall(showCursor, false)
    end
end
