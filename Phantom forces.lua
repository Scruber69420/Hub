-- ============================================================
--  Project Phantom  -  ESP + Aimbot + Triggerbot
-- ------------------------------------------------------------

print("This script isn't final, expect to come across some bugs")

-- ============================================================

print("Thank you for choosing Project Phantom's PF script. Script initialized successfully")

-- ------------------------------------------------------------
-- MENU
-- ------------------------------------------------------------
menu.add_tab("PF_ESP", "P")

-- ESP
menu.add_group("PF_ESP", "ESP")
menu.add_checkbox   ("PF_ESP", "ESP", "enabled",         "Enable ESP", false)
menu.add_hotkey     ("PF_ESP", "ESP", "esp_toggle_key",  "ESP Toggle Key", 0x71)
menu.add_hotkey     ("PF_ESP", "ESP", "team_toggle_key", "Switch Team", 0x0D, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "show_ghosts",     "Show Ghosts", true,  {parent = "enabled"})
menu.add_colorpicker("PF_ESP", "ESP", "ghosts_color",    "Ghosts Color", {1, 0.4, 0, 1}, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "show_phantoms",   "Show Phantoms", false, {parent = "enabled"})
menu.add_colorpicker("PF_ESP", "ESP", "phantoms_color",  "Phantoms Color", {0, 0.4, 1, 1}, {parent = "enabled"})
menu.add_separator  ("PF_ESP", "ESP")
menu.add_checkbox   ("PF_ESP", "ESP", "show_box",        "Boxes", true,  {parent = "enabled"})
menu.add_combo      ("PF_ESP", "ESP", "box_style",       "Box Style", {"Normal", "Corner"}, 0, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "skeleton",        "Skeleton", false, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "show_team",       "Team Tag", true,  {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "show_names",      "Names", false, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "show_distance",   "Distance", false, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "visible_check",   "Dim Occluded", true,  {parent = "enabled"})
menu.add_slider_int ("PF_ESP", "ESP", "max_distance",    "Max Distance", 50, 2000, 500, {parent = "enabled"})
menu.add_checkbox   ("PF_ESP", "ESP", "tracers",         "Tracers", false, {parent = "enabled"})
menu.add_slider_float("PF_ESP","ESP", "tracer_thickness","Tracer Thickness", 0.5, 5.0, 1.5, "%.1f", {parent = "tracers"})
menu.add_combo      ("PF_ESP", "ESP", "tracer_origin",   "Tracer Origin", {"Bottom Center", "Bottom Left", "Bottom Right", "Center"}, 0, {parent = "tracers"})
menu.add_checkbox   ("PF_ESP", "ESP", "offscreen_arrows","Off-screen Arrows", false, {parent = "enabled"})

-- Aimbot
menu.add_group("PF_ESP", "Aimbot")
menu.add_checkbox   ("PF_ESP", "Aimbot", "aimbot_enabled",   "Enable Aimbot", false)
menu.add_hotkey     ("PF_ESP", "Aimbot", "aimbot_toggle_key","Aimbot Toggle Key", 0x70)
menu.add_hotkey     ("PF_ESP", "Aimbot", "aimbot_lock_key",  "Aimbot Lock Key", 0x02, {parent = "aimbot_enabled"})
menu.add_combo      ("PF_ESP", "Aimbot", "aimbot_mode",      "Target Mode", {"Closest to Cursor", "Closest by Distance"}, 0, {parent = "aimbot_enabled"})
menu.add_combo      ("PF_ESP", "Aimbot", "aimbot_bone",      "Target Bone", {"Head", "Torso"}, 0, {parent = "aimbot_enabled"})
menu.add_slider_int ("PF_ESP", "Aimbot", "aimbot_fov",       "FOV Size", 1, 500, 150, {parent = "aimbot_enabled"})
menu.add_slider_int ("PF_ESP", "Aimbot", "aimbot_smooth",    "Smoothness", 1, 100, 50, {parent = "aimbot_enabled"})
menu.add_separator  ("PF_ESP", "Aimbot")
menu.add_checkbox   ("PF_ESP", "Aimbot", "fov_enabled",      "Show FOV", true,  {parent = "aimbot_enabled"})
menu.add_combo      ("PF_ESP", "Aimbot", "fov_shape",        "FOV Shape", {"Circle", "Square"}, 0, {parent = "fov_enabled"})
menu.add_checkbox   ("PF_ESP", "Aimbot", "fov_filled",       "Filled", false, {parent = "fov_enabled"})
menu.add_slider_int ("PF_ESP", "Aimbot", "fov_thickness",    "Line Thickness", 1, 10, 2, {parent = "fov_enabled"})
menu.add_slider_int ("PF_ESP", "Aimbot", "fov_opacity",      "Fill Opacity", 1, 100, 30, {parent = "fov_filled"})
menu.add_colorpicker("PF_ESP", "Aimbot", "fov_color",        "FOV Color", {1, 1, 1, 1}, {parent = "fov_enabled"})

-- Triggerbot
menu.add_group("PF_ESP", "Triggerbot")
menu.add_checkbox  ("PF_ESP", "Triggerbot", "trigger_enabled",   "Enable Triggerbot", false)
menu.add_combo     ("PF_ESP", "Triggerbot", "trigger_mode",      "Activation", {"Hold Key", "Always On"}, 1, {parent = "trigger_enabled"})
menu.add_hotkey    ("PF_ESP", "Triggerbot", "trigger_key",       "Trigger Key (Hold mode)", 0x06, {parent = "trigger_enabled"})
menu.add_combo     ("PF_ESP", "Triggerbot", "trigger_bone",      "Target", {"Head", "Torso", "Any"}, 2, {parent = "trigger_enabled"})
menu.add_slider_int("PF_ESP", "Triggerbot", "trigger_hitbox",    "Hitbox (px)", 1, 40, 10, {parent = "trigger_enabled"})
menu.add_slider_int("PF_ESP", "Triggerbot", "trigger_delay_min", "Reaction Min (ms)", 0, 300, 30, {parent = "trigger_enabled"})
menu.add_slider_int("PF_ESP", "Triggerbot", "trigger_delay_max", "Reaction Max (ms)", 0, 400, 70, {parent = "trigger_enabled"})
menu.add_slider_int("PF_ESP", "Triggerbot", "trigger_cooldown",  "Refire Cooldown (ms)", 0, 1000, 110, {parent = "trigger_enabled"})
menu.add_checkbox  ("PF_ESP", "Triggerbot", "trigger_visible",   "Visible Only", false, {parent = "trigger_enabled"})

-- Crosshair
menu.add_group("PF_ESP", "Crosshair")
menu.add_checkbox    ("PF_ESP", "Crosshair", "crosshair",          "Custom Crosshair", false)
menu.add_combo       ("PF_ESP", "Crosshair", "crosshair_type",     "Type", {"Cross", "Dot", "Circle"}, 0, {parent = "crosshair"})
menu.add_slider_int  ("PF_ESP", "Crosshair", "crosshair_size",     "Size", 5, 50, 15, {parent = "crosshair"})
menu.add_slider_float("PF_ESP", "Crosshair", "crosshair_thickness","Thickness", 1.0, 5.0, 2.0, "%.1f", {parent = "crosshair"})
menu.add_colorpicker ("PF_ESP", "Crosshair", "crosshair_color",    "Color", {0, 1, 1, 1}, {parent = "crosshair"})

-- HUD
menu.add_group("PF_ESP", "HUD")
menu.add_checkbox("PF_ESP", "HUD", "hud",              "Info Panel", true)
menu.add_checkbox("PF_ESP", "HUD", "target_info",      "Target Info Panel", true)
menu.add_checkbox("PF_ESP", "HUD", "lock_marker",      "Aim Lock Marker", true)

-- Misc
menu.add_group("PF_ESP", "Misc")
menu.add_checkbox    ("PF_ESP", "Misc", "rainbow",        "Rainbow Mode", false)
menu.add_slider_float("PF_ESP", "Misc", "rainbow_speed",  "Rainbow Speed", 0.1, 5.0, 1.0, "%.1f", {parent = "rainbow"})
menu.add_checkbox    ("PF_ESP", "Misc", "rainbow_spread", "Per-Player Spread", true, {parent = "rainbow"})

math.randomseed(utility.get_tick_count())

-- ------------------------------------------------------------
-- STATE
-- ------------------------------------------------------------
local ghosts_folder   = nil
local phantoms_folder = nil
local pcache = {}
local last_detect = 0
local last_esp_tg = 0
local last_team_tg = 0
local last_aim_tg = 0
local trig_since = 0
local trig_delay = 0
local trig_last  = 0
local tracked_addr = nil
local tracked_char = nil
local tracked_name = ""
local tracked_hum  = nil
local death_until  = 0
local death_name   = ""
local tracked_seen = 0
local is_dragging = false
local click_latched = false
local drag_offset_x = 0
local drag_offset_y = 0
local hud_panel_x = 12
local hud_panel_y = 12

-- ------------------------------------------------------------
-- HELPERS
-- ------------------------------------------------------------
local function valid(inst)
    return inst ~= nil and utility.is_valid(inst)
end

local function read_text(inst)
    if not valid(inst) then return nil end
    local ok, t = pcall(function() return inst.text end)
    if ok and type(t) == "string" and t ~= "" then return t end
    return nil
end

local function find_name(char)
    if not valid(char) then return nil end
    local ok, tag = pcall(function() return char:find_first_descendant("PlayerTag") end)
    if ok then
        local t = read_text(tag)
        if t then return t end
    end
    local ok2, tl = pcall(function() return char:find_first_descendant_of_class("TextLabel") end)
    if ok2 then return read_text(tl) end
    return nil
end

local function proj(p)
    return utility.world_to_screen(p.x, p.y, p.z)
end

local function hsv(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)
    i = i % 6
    if i == 0 then return v, t, p
    elseif i == 1 then return q, v, p
    elseif i == 2 then return p, v, t
    elseif i == 3 then return p, q, v
    elseif i == 4 then return t, p, v
    else return v, p, q end
end

local function rb_color(alpha, phase)
    local sp = menu.get("rainbow_speed") or 1.0
    local h = (utility.get_time() * sp * 0.2 + (phase or 0)) % 1
    local r, g, b = hsv(h, 1, 1)
    return { r, g, b, alpha or 1 }
end

local function getGameFPS()
    local fps = utility.get_fps()
    if fps and fps > 0 then
        return math.floor(fps)
    end
    return 60
end

local function detect_folders()
    local root = game.workspace:find_first_child("Players")
    ghosts_folder, phantoms_folder = nil, nil
    pcache = {}
    if not root then return false end
    local folders = {}
    for _, f in ipairs(root:get_children()) do
        if f.class_name == "Folder" then folders[#folders + 1] = f end
    end
    for _, f in ipairs(folders) do
        local n = string.lower(f.name)
        if string.find(n, "ghost", 1, true) then ghosts_folder = f
        elseif string.find(n, "phantom", 1, true) then phantoms_folder = f end
    end
    if not ghosts_folder   then ghosts_folder   = folders[1] end
    if not phantoms_folder then phantoms_folder = folders[2] end
    return ghosts_folder ~= nil or phantoms_folder ~= nil
end

local function build_cache(char)
    local parts = {}
    for _, o in ipairs(char:get_children()) do
        if o:is_a("BasePart") then parts[#parts + 1] = o end
    end
    local n = #parts
    if n < 2 then return nil end

    local px, py, pz = {}, {}, {}
    local ax, ay, az = 0, 0, 0
    for i = 1, n do
        local p = parts[i].position
        px[i], py[i], pz[i] = p.x, p.y, p.z
        ax, ay, az = ax + p.x, ay + p.y, az + p.z
    end
    ax, ay, az = ax / n, ay / n, az / n

    local head, top_y, named_head = nil, -math.huge, nil
    for i = 1, n do
        local nm = parts[i].name
        if nm == "Head" or nm == "head" then named_head = parts[i] end
        if py[i] > top_y then top_y = py[i]; head = parts[i] end
    end
    head = named_head or head

    local hub, best_d, named_hub = nil, math.huge, nil
    for i = 1, n do
        local nm = parts[i].name
        if nm == "HumanoidRootPart" or nm == "Torso" or nm == "torso"
           or nm == "UpperTorso" or nm == "LowerTorso" then named_hub = parts[i] end
        local d = (px[i] - ax) ^ 2 + (py[i] - ay) ^ 2 + (pz[i] - az) ^ 2
        if d < best_d then best_d = d; hub = parts[i] end
    end
    hub = named_hub or hub

    local hx, hy, hz = 0, 0, 0
    for i = 1, n do if parts[i] == hub then hx, hy, hz = px[i], py[i], pz[i] end end
    local cand = {}
    for i = 1, n do
        if parts[i] ~= hub and parts[i] ~= head then
            cand[#cand + 1] = { p = parts[i], d = (px[i]-hx)^2 + (py[i]-hy)^2 + (pz[i]-hz)^2 }
        end
    end
    table.sort(cand, function(a, b) return a.d > b.d end)
    local limbs = {}
    for i = 1, math.min(4, #cand) do limbs[i] = cand[i].p end

    local need_name = menu.get("show_names") or menu.get("target_info")
    
    return { 
        hub = hub, 
        head = head, 
        limbs = limbs, 
        hum = char:find_first_child("Humanoid"),
        pname = need_name and find_name(char) or nil,
        built = 0
    }
end

local function get_cache(char, now)
    local addr = char.address
    local c = pcache[addr]
    if not c or now - c.built > 500 or not valid(c.hub) then
        c = build_cache(char)
        if c then c.built = now; pcache[addr] = c end
    end
    return c
end

local function draw_arrow(ex, ey, dx, dy, color)
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.001 then return end
    local ux, uy = dx / len, dy / len
    local nx, ny = -uy, ux
    local s = 10
    local tip = { ex + ux * s, ey + uy * s }
    local b1  = { ex - ux * s * 0.3 + nx * s * 0.7, ey - uy * s * 0.3 + ny * s * 0.7 }
    local b2  = { ex - ux * s * 0.3 - nx * s * 0.7, ey - uy * s * 0.3 - ny * s * 0.7 }
    draw.poly_filled({ tip, b1, b2 }, color)
    draw.poly_closed({ tip, b1, b2 }, { 0, 0, 0, 1 }, 1.0)
end

-- ------------------------------------------------------------
-- INFO PANEL - NOW WITH RAINBOW SUPPORT
-- ------------------------------------------------------------
local function drawInfoPanel(sw, sh, esp_on, aim_on, trig_on, enemy_count, vis_count, accent, rainbow)
    local wpad = 8
    local wpw = 220
    local header_h = 28

    local panel_x = hud_panel_x
    local panel_y = hud_panel_y

    panel_x = math.max(0, math.min(panel_x, sw - wpw))
    panel_y = math.max(0, math.min(panel_y, sh - 50))

    local fps = getGameFPS()

    local mx, my = utility.get_mouse_pos()
    local mouse_down = input.is_key_down(0x01)

    local offset_x = 0
    local offset_y = 36

    local rx = mx - offset_x
    local ry = my - offset_y

    local line_h = 16
    local lines = 4
    local content_h = lines * line_h + 8
    local panel_h = header_h + content_h + wpad * 2

    local on_panel = rx >= panel_x and rx <= (panel_x + wpw) and
                     ry >= panel_y and ry <= (panel_y + panel_h)

    if mouse_down then
        if not is_dragging and not click_latched then
            if on_panel then
                is_dragging = true
                click_latched = true
                drag_offset_x = rx - panel_x
                drag_offset_y = ry - panel_y
            else
                click_latched = true
            end
        elseif is_dragging then
            local new_x = rx - drag_offset_x
            local new_y = ry - drag_offset_y
            new_x = math.max(0, math.min(new_x, sw - wpw))
            new_y = math.max(0, math.min(new_y, sh - 50))
            hud_panel_x = new_x
            hud_panel_y = new_y
        end
    else
        is_dragging = false
        click_latched = false
    end

    -- RAINBOW HEADER: Use accent color when rainbow is on, otherwise use default blue
    local header_color
    if rainbow then
        header_color = {accent[1], accent[2], accent[3], 0.95}
    else
        header_color = {0.17, 0.34, 0.59, 0.95}
    end
    
    draw.rect_filled(panel_x, panel_y, wpw, header_h, header_color, 3)
    draw.text(panel_x + wpad, panel_y + 7, "# Project Phantom", {1, 1, 1, 1}, 12)

    do
        local total_h = panel_h
        draw.rect_filled(panel_x, panel_y + header_h, wpw, total_h - header_h, {0.08, 0.08, 0.10, 0.95}, 3)

        local yy = panel_y + header_h + wpad
        
        -- Rainbow separator line when enabled
        local sep_color = rainbow and {accent[1], accent[2], accent[3], 0.5} or {0.3, 0.3, 0.3, 0.5}
        draw.line(panel_x + wpad, yy - 2, panel_x + wpw - wpad, yy - 2, sep_color, 1)

        draw.text(panel_x + wpad, yy, "FPS: " .. fps, {1, 1, 1, 1}, 12)
        yy = yy + 16

        draw.text(panel_x + wpad, yy, "Enemies: " .. enemy_count .. " (vis " .. vis_count .. ")", {1, 1, 1, 1}, 12)
        yy = yy + 16 + 4

        local xo = panel_x + wpad
        local spacing = 8

        local esp_l = "ESP "
        local esp_lw = draw.get_text_size(esp_l, 12)
        draw.text(xo, yy, esp_l, {0.7, 0.7, 0.7, 1}, 12)
        local esp_s = esp_on and "ON" or "OFF"
        local esp_sw = draw.get_text_size(esp_s, 12)
        
        -- Rainbow status text when enabled
        local esp_on_color = rainbow and accent or {0, 1, 0, 1}
        local esp_off_color = rainbow and accent or {1, 0, 0, 1}
        draw.text(xo + esp_lw, yy, esp_s, esp_on and esp_on_color or esp_off_color, 12)
        xo = xo + esp_lw + esp_sw + spacing

        local aim_l = "AIM "
        local aim_lw = draw.get_text_size(aim_l, 12)
        draw.text(xo, yy, aim_l, {0.7, 0.7, 0.7, 1}, 12)
        local aim_s = aim_on and "ON" or "OFF"
        local aim_sw = draw.get_text_size(aim_s, 12)
        local aim_on_color = rainbow and accent or {0, 1, 0, 1}
        local aim_off_color = rainbow and accent or {1, 0, 0, 1}
        draw.text(xo + aim_lw, yy, aim_s, aim_on and aim_on_color or aim_off_color, 12)
        xo = xo + aim_lw + aim_sw + spacing

        local trg_l = "TRG "
        local trg_lw = draw.get_text_size(trg_l, 12)
        draw.text(xo, yy, trg_l, {0.7, 0.7, 0.7, 1}, 12)
        local trg_s = trig_on and "ON" or "OFF"
        local trg_on_color = rainbow and accent or {0, 1, 0, 1}
        local trg_off_color = rainbow and accent or {1, 0, 0, 1}
        draw.text(xo + trg_lw, yy, trg_s, trig_on and trg_on_color or trg_off_color, 12)
    end
end

-- ------------------------------------------------------------
-- MAIN
-- ------------------------------------------------------------
function on_frame()
    local now = utility.get_tick_count()

    -- hotkey toggles
    local esp_key = menu.get_key("esp_toggle_key")
    if esp_key ~= 0 and input.is_key_down(esp_key) and now - last_esp_tg > 300 then
        last_esp_tg = now; menu.set("enabled", not menu.get("enabled"))
    end
    local aim_key = menu.get_key("aimbot_toggle_key")
    if aim_key ~= 0 and input.is_key_down(aim_key) and now - last_aim_tg > 300 then
        last_aim_tg = now; menu.set("aimbot_enabled", not menu.get("aimbot_enabled"))
    end
    local team_key = menu.get_key("team_toggle_key")
    if team_key ~= 0 and input.is_key_down(team_key) and now - last_team_tg > 300 then
        last_team_tg = now
        local g = menu.get("show_ghosts")
        menu.set("show_ghosts", not g); menu.set("show_phantoms", g)
    end

    local esp_on   = menu.get("enabled")
    local aim_on   = menu.get("aimbot_enabled")
    local cross_on = menu.get("crosshair")
    local trig_on  = menu.get("trigger_enabled")
    local hud_on   = menu.get("hud")
    local tinfo_on = menu.get("target_info")
    local rainbow  = menu.get("rainbow")
    local spread   = menu.get("rainbow_spread")
    
    if not esp_on and not aim_on and not cross_on and not trig_on and not hud_on and not tinfo_on then return end

    local sw, sh = utility.get_screen_size()
    local cx, cy = sw / 2, sh / 2
    local accent = rainbow and rb_color(1, 0) or { 0, 0.8, 1, 1 }

    local lock_key  = menu.get_key("aimbot_lock_key")
    local lock_held = aim_on and lock_key ~= 0 and input.is_key_down(lock_key)
    local aim_scan  = aim_on

    -- crosshair
    if cross_on then
        local t  = menu.get("crosshair_type")
        local sz = menu.get("crosshair_size")
        local th = menu.get("crosshair_thickness")
        local col = rainbow and rb_color(1, 0) or menu.get_color("crosshair_color")
        if t == 0 then
            draw.line(cx - sz - 4, cy, cx - 4, cy, col, th)
            draw.line(cx + 4, cy, cx + sz + 4, cy, col, th)
            draw.line(cx, cy - sz - 4, cx, cy - 4, col, th)
            draw.line(cx, cy + 4, cx, cy + sz + 4, col, th)
        elseif t == 1 then
            draw.circle_filled(cx, cy, math.max(2, th + 1), col, 12)
        else
            draw.circle(cx, cy, sz, col, 32, th)
        end
    end

    local fov = menu.get("aimbot_fov")

    -- FOV ring
    if aim_on and menu.get("fov_enabled") then
        local shape  = menu.get("fov_shape")
        local filled = menu.get("fov_filled")
        local fth    = menu.get("fov_thickness")
        local op     = menu.get("fov_opacity") / 100
        local fc     = rainbow and rb_color(1, 0) or menu.get_color("fov_color")
        local lc  = { fc[1], fc[2], fc[3], 1 }
        local flc = { fc[1], fc[2], fc[3], op }
        if shape == 0 then
            if filled then draw.circle_filled(cx, cy, fov, flc, 64) end
            draw.circle(cx, cy, fov, lc, 64, fth)
        else
            if filled then draw.rect_filled(cx - fov, cy - fov, fov * 2, fov * 2, flc) end
            draw.rect(cx - fov, cy - fov, fov * 2, fov * 2, lc, 0, fth)
        end
    end

    local trig_mode   = trig_on and menu.get("trigger_mode") or 0
    local trig_key    = menu.get_key("trigger_key")
    local trig_active = trig_on and (trig_mode == 1 or (trig_key ~= 0 and input.is_key_down(trig_key)))

    local best_x, best_y, best_score = nil, nil, math.huge
    local best_char, best_name, best_hum = nil, nil, nil
    local best_dist, best_team, best_vis = nil, nil, nil
    local trig_found = false
    local enemy_count, vis_count = 0, 0

    if esp_on or aim_scan or trig_active then
        local folders_ok = valid(ghosts_folder) or valid(phantoms_folder)
        if not folders_ok and now - last_detect > 1000 then
            last_detect = now
            folders_ok = detect_folders()
        end

        if folders_ok then
            local cam       = camera.get_position()
            local ray_ready = raycast.is_ready()
            local max_dist  = menu.get("max_distance")

            local teams = {}
            if menu.get("show_ghosts") and valid(ghosts_folder) then
                teams[#teams + 1] = { f = ghosts_folder, c = menu.get_color("ghosts_color"), name = "Ghosts" }
            end
            if menu.get("show_phantoms") and valid(phantoms_folder) then
                teams[#teams + 1] = { f = phantoms_folder, c = menu.get_color("phantoms_color"), name = "Phantoms" }
            end

            local bone   = menu.get("aimbot_bone")
            local mode   = menu.get("aimbot_mode")
            local style  = menu.get("box_style")
            local want_box    = esp_on and menu.get("show_box")
            local want_skel   = esp_on and menu.get("skeleton")
            local want_team   = esp_on and menu.get("show_team")
            local want_names  = esp_on and menu.get("show_names")
            local want_dist   = esp_on and menu.get("show_distance")
            local want_vis    = menu.get("visible_check")
            local want_tracer = esp_on and menu.get("tracers")
            local want_arrows = esp_on and menu.get("offscreen_arrows")

            local trig_bone    = menu.get("trigger_bone")
            local trig_hitbox  = menu.get("trigger_hitbox")
            local trig_visonly = menu.get("trigger_visible")
            local need_vis = want_vis or (trig_active and trig_visonly)
            local idx = 0

            for _, team in ipairs(teams) do
                for _, char in ipairs(team.f:get_children()) do
                    if not char:is_a("Model") then goto continue end

                    local c = get_cache(char, now)
                    if not c or not valid(c.hub) then goto continue end

                    local hubpos = c.hub.position
                    local dist = math.sqrt((hubpos.x - cam.x) ^ 2 + (hubpos.y - cam.y) ^ 2 + (hubpos.z - cam.z) ^ 2)
                    if dist > max_dist then goto continue end

                    enemy_count = enemy_count + 1
                    idx = idx + 1
                    local phase = (rainbow and spread) and (idx * 0.09) or 0

                    local headpos = valid(c.head) and c.head.position or hubpos

                    local vis = true
                    if need_vis and ray_ready then
                        vis = raycast.is_visible(cam.x, cam.y, cam.z, headpos.x, headpos.y, headpos.z)
                    end
                    if vis then vis_count = vis_count + 1 end

                    local hub_s, head_s = nil, nil
                    local pts = {}
                    local hx, hy, hon = proj(hubpos)
                    if hon then hub_s = { hx, hy }; pts[#pts + 1] = hub_s end
                    local dx2, dy2, don = proj(headpos)
                    if don then head_s = { dx2, dy2 }; pts[#pts + 1] = head_s end
                    local limb_s = {}
                    for i = 1, #c.limbs do
                        if valid(c.limbs[i]) then
                            local lp = c.limbs[i].position
                            local lx, ly, lon = proj(lp)
                            if lon then limb_s[i] = { lx, ly }; pts[#pts + 1] = limb_s[i] end
                        end
                    end

                    local bx, by, bw, bh
                    if #pts >= 2 then
                        local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
                        for _, pt in ipairs(pts) do
                            if pt[1] < minx then minx = pt[1] end
                            if pt[2] < miny then miny = pt[2] end
                            if pt[1] > maxx then maxx = pt[1] end
                            if pt[2] > maxy then maxy = pt[2] end
                        end
                        bw, bh = maxx - minx, maxy - miny
                        local padx, pady = bw * 0.18 + 3, bh * 0.10 + 3
                        bx, by = minx - padx, miny - pady
                        bw, bh = bw + padx * 2, bh + pady * 2
                    end

                    local base = rainbow and rb_color(1, phase) or team.c
                    local col = base
                    if want_vis and not vis then col = { base[1], base[2], base[3], 0.35 } end

                    if esp_on then
                        if bx then
                            if want_box then draw.box(bx, by, bw, bh, col, 0, style) end
                            
                            local label_y = by - 14
                            
                            if want_team then
                                local tw = draw.get_text_size(team.name, 11)
                                draw.text(bx + bw / 2 - tw / 2, label_y, team.name, team.c, 11)
                                label_y = label_y - 13
                            end
                            
                            if want_names and c.pname and c.pname ~= "" then
                                local pn = c.pname
                                if #pn > 20 then pn = string.sub(pn, 1, 19) .. "..." end
                                local nw = draw.get_text_size(pn, 12)
                                draw.text(bx + bw / 2 - nw / 2, label_y, pn, { 1, 1, 1, 1 }, 12)
                                label_y = label_y - 13
                            end
                            
                            if want_dist then
                                local txt = math.floor(dist) .. "m"
                                local tw = draw.get_text_size(txt, 11)
                                draw.text(bx + bw / 2 - tw / 2, by + bh + 2, txt, { 1, 1, 1, 1 }, 11)
                            end
                            
                            if want_tracer then
                                local org = menu.get("tracer_origin")
                                local ox, oy
                                if org == 0 then ox, oy = cx, sh
                                elseif org == 1 then ox, oy = 0, sh
                                elseif org == 2 then ox, oy = sw, sh
                                else ox, oy = cx, cy end
                                draw.line(ox, oy, bx + bw / 2, by + bh, col, menu.get("tracer_thickness"))
                            end
                        end
                        
                        if want_skel and hub_s then
                            if head_s then draw.line(hub_s[1], hub_s[2], head_s[1], head_s[2], col, 1.5) end
                            for i = 1, #c.limbs do
                                local ls = limb_s[i]
                                if ls then draw.line(hub_s[1], hub_s[2], ls[1], ls[2], col, 1.5) end
                            end
                        end
                        
                        if want_arrows and not hon then
                            local asx, asy, afront = draw.world_to_screen(hubpos.x, hubpos.y, hubpos.z)
                            if afront and (asx < 0 or asx > sw or asy < 0 or asy > sh) then
                                local ddx, ddy = asx - cx, asy - cy
                                local rx = (cx - 40) / math.max(1, math.abs(ddx))
                                local ry = (cy - 40) / math.max(1, math.abs(ddy))
                                local sc = math.min(rx, ry)
                                draw_arrow(cx + ddx * sc, cy + ddy * sc, ddx, ddy, col)
                            end
                        end
                    end

                    if aim_scan then
                        local aw = (bone == 0) and headpos or hubpos
                        local asx, asy, aon = proj(aw)
                        if aon then
                            local ex, ey = asx - cx, asy - cy
                            local sd = math.sqrt(ex * ex + ey * ey)
                            if sd <= fov then
                                local score = (mode == 0) and sd or dist
                                if score < best_score then
                                    best_score = score
                                    best_x, best_y = asx, asy
                                    best_char, best_name, best_hum = char, c.pname, c.hum
                                    best_dist, best_team, best_vis = dist, team.name, vis
                                end
                            end
                        end
                    end

                    if trig_active and ((not trig_visonly) or vis) then
                        local hit = false
                        if trig_bone == 2 and bx then
                            if cx >= bx and cx <= bx + bw and cy >= by and cy <= by + bh then hit = true end
                        end
                        if not hit then
                            local pt = (trig_bone == 1) and hub_s or head_s
                            if not pt then pt = head_s or hub_s end
                            if pt then
                                local d = math.sqrt((pt[1] - cx) ^ 2 + (pt[2] - cy) ^ 2)
                                if d <= trig_hitbox then hit = true end
                            end
                        end
                        if hit then trig_found = true end
                    end

                    ::continue::
                end
            end
        end
    end

    -- Aimbot lock-on
    if lock_held and best_x then
        local smooth = menu.get("aimbot_smooth")
        local dt = utility.get_delta_time()
        local factor = ((101 - smooth) / 100) * math.min(1, dt * 60)
        local dx = (best_x - cx) * factor
        local dy = (best_y - cy) * factor
        if math.abs(dx) > 1.0 or math.abs(dy) > 1.0 then
            input.move_mouse(math.floor(dx + 0.5), math.floor(dy + 0.5))
        end
    end

    -- Lock marker
    if menu.get("lock_marker") and best_x and aim_on then
        local pulse = 6 + 2 * math.sin(utility.get_time() * 8)
        local mc = rainbow and rb_color(1, 0) or { 1, 1, 1, 1 }
        draw.circle(best_x, best_y, pulse, mc, 24, 1.5)
        draw.line(best_x - 11, best_y, best_x - 4, best_y, mc, 1.5)
        draw.line(best_x + 4, best_y, best_x + 11, best_y, mc, 1.5)
        draw.line(best_x, best_y - 11, best_x, best_y - 4, mc, 1.5)
        draw.line(best_x, best_y + 4, best_x, best_y + 11, mc, 1.5)
    end

    -- Target tracking
    local has_target = best_char ~= nil
    if has_target then
        tracked_char = best_char
        tracked_addr = best_char.address
        tracked_name = best_name
        tracked_hum  = best_hum
        tracked_seen = now
        death_until  = 0
    end

    if tracked_char ~= nil then
        local gone = not valid(tracked_char)
        local dead = valid(tracked_hum) and ((tracked_hum.health or 1) <= 0)
        if gone or dead then
            death_until = now + 1600
            death_name  = tracked_name
            tracked_char, tracked_addr, tracked_name, tracked_hum = nil, nil, "", nil
        elseif (not has_target) and now - tracked_seen > 2000 then
            tracked_char, tracked_addr, tracked_name, tracked_hum = nil, nil, "", nil
        end
    end

    -- Target info panel
    if tinfo_on then
        local wpad = 8
        local wpw  = 188
        local wx   = sw - wpw - 12
        local wy   = 12

        if has_target then
            local tname = best_name
            if (not tname or tname == "") and valid(best_char) then tname = find_name(best_char) end
            if tname == "" then tname = nil end
            if tname and #tname > 22 then tname = string.sub(tname, 1, 21) .. "..." end

            local tcol = accent
            if not rainbow then
                if best_team == "Ghosts" then tcol = menu.get_color("ghosts_color")
                elseif best_team == "Phantoms" then tcol = menu.get_color("phantoms_color") end
            end

            local rows_h = 18 + (tname and 18 or 0) + 16
            local wph = wpad + 2 + rows_h + wpad
            draw.rect_filled(wx, wy, wpw, wph, { 0.06, 0.06, 0.08, 0.85 }, 5)
            draw.rect(wx, wy, wpw, wph, { accent[1], accent[2], accent[3], 0.9 }, 5, 1.5)
            draw.rect_filled(wx, wy, wpw, 3, accent, 0)

            local yy = wy + wpad + 2
            draw.text(wx + wpad, yy, "TARGET", accent, 12)
            local vtxt = best_vis and "VISIBLE" or "OCCLUDED"
            local vcol = best_vis and { 0.3, 1, 0.4, 1 } or { 1, 0.55, 0.3, 1 }
            local vw   = draw.get_text_size(vtxt, 11)
            draw.text(wx + wpw - wpad - vw, yy + 1, vtxt, vcol, 11)
            yy = yy + 18

            if tname then
                draw.text(wx + wpad, yy, tname, { 1, 1, 1, 1 }, 14)
                yy = yy + 18
            end

            draw.text(wx + wpad, yy, best_team or "Enemy", tcol, 12)
            local dtxt = math.floor(best_dist or 0) .. "m"
            local dw   = draw.get_text_size(dtxt, 12)
            draw.text(wx + wpw - wpad - dw, yy, dtxt, { 1, 1, 1, 1 }, 12)

        elseif now < death_until then
            local dn = death_name
            if dn == "" then dn = nil end
            if dn and #dn > 22 then dn = string.sub(dn, 1, 21) .. "..." end
            local rc  = { 1, 0.28, 0.28, 1 }
            local wph = dn and 50 or 32
            draw.rect_filled(wx, wy, wpw, wph, { 0.10, 0.04, 0.04, 0.85 }, 5)
            draw.rect(wx, wy, wpw, wph, { rc[1], rc[2], rc[3], 0.9 }, 5, 1.5)
            draw.rect_filled(wx, wy, wpw, 3, rc, 0)
            if dn then
                draw.text(wx + wpad, wy + wpad, "TARGET DOWN", rc, 11)
                draw.text(wx + wpad, wy + wpad + 16, dn, { 1, 1, 1, 1 }, 14)
            else
                local dtw = draw.get_text_size("TARGET DOWN", 12)
                draw.text(wx + wpw / 2 - dtw / 2, wy + wpad + 1, "TARGET DOWN", rc, 12)
            end
        end
    end

    -- Triggerbot
    if trig_active and trig_found then
        if trig_since == 0 then
            trig_since = now
            local lo, hi = menu.get("trigger_delay_min"), menu.get("trigger_delay_max")
            if hi < lo then hi = lo end
            trig_delay = math.random(lo, hi)
        elseif now - trig_since >= trig_delay and now - trig_last >= menu.get("trigger_cooldown") then
            utility.mouse_click("left")
            trig_last = now
        end
    else
        trig_since = 0
    end

    -- Triggerbot status
    if trig_on then
        local st, sc
        if not trig_active then st, sc = "TRG hold", { 0.6, 0.6, 0.6, 1 }
        elseif trig_found and now - trig_last < 70 then st, sc = "TRG fire", { 1, 0.2, 0.2, 1 }
        elseif trig_found then st, sc = "TRG lock", { 0, 1, 0.3, 1 }
        else st, sc = "TRG armed", { 1, 0.8, 0.2, 1 } end
        local tw = draw.get_text_size(st, 11)
        draw.text(cx - tw / 2, cy + 16, st, sc, 11)
    end

    -- HUD Panel - NOW WITH RAINBOW SUPPORT
    if hud_on then
        drawInfoPanel(sw, sh, esp_on, aim_on, trig_on, enemy_count, vis_count, accent, rainbow)
    end
end