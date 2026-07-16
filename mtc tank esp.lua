utility.load_url("https://raw.githubusercontent.com/HungryKelvin123/VGui/refs/heads/main/vgui.lua")

vgui.set_theme("ocean")
vgui.bind("DroneMenu", 0x50)

utility.on_key(0x47, "hold", function(state)
    local pg = game.local_player:find_first_child("PlayerGui")
    if not pg then return end
    local t = pg:find_first_child("ControlGUI", true)
    if t then t.enabled = not state end
end)

thread.create(function()
    if not vgui.get("auto_disable") then return end
    local pg = game.local_player:find_first_child("PlayerGui")
    if not pg then return end
    local t = pg:find_first_child("ControlGUI", true)
    if t and t.enabled then t.enabled = false end
end, 200)

local function get_damage_modules()
    local ammo, eng = {}, {}
    local ok, ws = pcall(function() return game.workspace end)
    if not ok or not ws then return ammo, eng end
    local ok2, spawned = pcall(function() return ws:find_first_child("SpawnedVehicles") end)
    if not ok2 or not spawned then return ammo, eng end
    local ok3, vehicles = pcall(function() return spawned:get_children() end)
    if not ok3 or not vehicles then return ammo, eng end
    for _, v in ipairs(vehicles) do
        local ok4, dmg = pcall(function() return v:find_first_child("DamageModules") end)
        if ok4 and dmg then
            local ok5, mods = pcall(function() return dmg:get_children() end)
            if ok5 then
                for _, m in ipairs(mods) do
                    for i = 1, 4 do
                        local ok6, a = pcall(function() return m:find_first_child("AmmoModel"..i) end)
                        if ok6 and a and utility.is_valid(a) then
                            table.insert(ammo, {inst=a, position=a.position, label="AmmoModel"..i, module=m.name or "?"})
                        end
                    end
                    local ok7, e = pcall(function() return m:find_first_child("Engine") end)
                    if ok7 and e and utility.is_valid(e) then
                        table.insert(eng, {inst=e, position=e.position, label="Engine", module=m.name or "?"})
                    end
                end
            end
        end
    end
    return ammo, eng
end

local function get_fpv_drones()
    local r = {}
    local ok, ws = pcall(function() return game.workspace end)
    if not ok or not ws then return r end
    local ok2, placed = pcall(function() return ws:find_first_child("PlacedBuildings") end)
    if not ok2 or not placed then return r end
    for _, b in ipairs(placed:get_children()) do
        if b.name == "FPV Drone" then
            local d = b:find_first_child("NewDrone") and b.NewDrone:find_first_child("Drone")
            if d and utility.is_valid(d) then
                table.insert(r, {inst=d, position=d.position, label="FPV Drone", module=""})
            end
        end
    end
    return r
end

local function draw_part_chams(part, fill, outline)
    if not utility.is_valid(part) then return end
    local p, s = part.position, part.size
    local rv, uv, lv = part.right_vector, part.up_vector, part.look_vector
    local hx, hy, hz = s.x/2, s.y/2, s.z/2
    local corners = {
        {p.x+rv.x*hx+uv.x*hy+lv.x*hz, p.y+rv.y*hx+uv.y*hy+lv.y*hz, p.z+rv.z*hx+uv.z*hy+lv.z*hz},
        {p.x-rv.x*hx+uv.x*hy+lv.x*hz, p.y-rv.y*hx+uv.y*hy+lv.y*hz, p.z-rv.z*hx+uv.z*hy+lv.z*hz},
        {p.x+rv.x*hx-uv.x*hy+lv.x*hz, p.y+rv.y*hx-uv.y*hy+lv.y*hz, p.z+rv.z*hx-uv.z*hy+lv.z*hz},
        {p.x-rv.x*hx-uv.x*hy+lv.x*hz, p.y-rv.y*hx-uv.y*hy+lv.y*hz, p.z-rv.z*hx-uv.z*hy+lv.z*hz},
        {p.x+rv.x*hx+uv.x*hy-lv.x*hz, p.y+rv.y*hx+uv.y*hy-lv.y*hz, p.z+rv.z*hx+uv.z*hy-lv.z*hz},
        {p.x-rv.x*hx+uv.x*hy-lv.x*hz, p.y-rv.y*hx+uv.y*hy-lv.y*hz, p.z-rv.z*hx+uv.z*hy-lv.z*hz},
        {p.x+rv.x*hx-uv.x*hy-lv.x*hz, p.y+rv.y*hx-uv.y*hy-lv.y*hz, p.z+rv.z*hx-uv.z*hy-lv.z*hz},
        {p.x-rv.x*hx-uv.x*hy-lv.x*hz, p.y-rv.y*hx-uv.y*hy-lv.y*hz, p.z-rv.z*hx-uv.z*hy-lv.z*hz},
    }
    local pts = {}
    for _, c in ipairs(corners) do
        local sx, sy, on = utility.world_to_screen(c[1], c[2], c[3])
        if on then table.insert(pts, {sx, sy}) end
    end
    if #pts < 3 then return end
    local hull = draw.compute_hull(pts)
    draw.poly_filled(hull, fill)
    draw.poly_closed(hull, outline, 1.5)
end

local function draw_text_stack(sx, sy, dist, lbl_col, label, module, show_lbl, show_dist)
    local oy = sy - 14
    if show_lbl then
        local text = module ~= "" and label.." ["..module.."]" or label
        local tw, th = draw.get_text_size(text, 12)
        draw.text(sx - tw/2, oy - th, text, lbl_col, 12)
        oy = oy - th - 2
    end
    if show_dist then
        local dlbl = math.floor(dist).."m"
        local dw, dh = draw.get_text_size(dlbl, 11)
        draw.text(sx - dw/2, oy - dh, dlbl, {1,1,1,0.85}, 11)
    end
end

local function process_entries(entries, max_dist, dot_col, lbl_col, fill_col, do_chams, do_dot, show_lbl, show_dist)
    local me = entity.get_local_player()
    if not me then return end
    local my = me.position
    for _, entry in ipairs(entries) do
        local ep = entry.position
        local dist = math.sqrt((ep.x-my.x)^2+(ep.y-my.y)^2+(ep.z-my.z)^2)
        if dist <= max_dist then
            if do_chams then draw_part_chams(entry.inst, fill_col, dot_col) end
            if do_dot or show_lbl or show_dist then
                local sx, sy, on = utility.world_to_screen(ep.x, ep.y, ep.z)
                if on then
                    if do_dot then
                        draw.circle_filled(sx, sy, 5, dot_col)
                        draw.circle(sx, sy, 8, dot_col, 16, 1.5)
                    end
                    draw_text_stack(sx, sy, dist, lbl_col, entry.label, entry.module, show_lbl, show_dist)
                end
            end
        end
    end
end

local _prev_mk = 0x50
function on_frame()
    vgui.new_frame()

    local mk = vgui.get("menu_key") or 0x50
    if mk ~= _prev_mk then
        vgui.bind("DroneMenu", mk)
        _prev_mk = mk
    end

    if vgui.begin_window("DroneMenu", "Drone ESP", 100, 100, 250) then
        vgui.label("Control GUI")
        vgui.checkbox("auto_disable", "Auto-Disable ControlGUI", true)
        vgui.hotkey("menu_key", "Menu Key", 0x50)
        vgui.separator()

        if vgui.checkbox("ammo_enabled", "Ammo ESP", true) then
            vgui.checkbox("ammo_chams", "Chams", true)
            vgui.checkbox("ammo_dot", "Show Dot", false)
            vgui.checkbox("ammo_label", "Show Label", false)
            vgui.checkbox("ammo_distance", "Show Distance", false)
            vgui.slider_int("ammo_max_dist", "Max Distance", 100, 5000, 5000)
            vgui.color_edit("ammo_color", "Marker Color", {1, 0.15, 0.15, 1})
            vgui.color_edit("ammo_label_color", "Label Color", {1, 1, 0, 1})
        end
        vgui.separator()

        if vgui.checkbox("engine_enabled", "Engine ESP", true) then
            vgui.checkbox("engine_chams", "Chams", true)
            vgui.checkbox("engine_dot", "Show Dot", false)
            vgui.checkbox("engine_label", "Show Label", false)
            vgui.checkbox("engine_distance", "Show Distance", false)
            vgui.slider_int("engine_max_dist", "Max Distance", 100, 5000, 5000)
            vgui.color_edit("engine_color", "Marker Color", {0.2, 0.6, 1, 1})
            vgui.color_edit("engine_label_color", "Label Color", {1, 1, 0, 1})
        end
        vgui.separator()

        if vgui.checkbox("fpv_enabled", "FPV Drone ESP", true) then
            vgui.checkbox("fpv_chams", "Chams", true)
            vgui.checkbox("fpv_dot", "Show Dot", false)
            vgui.checkbox("fpv_label", "Show Label", true)
            vgui.checkbox("fpv_distance", "Show Distance", false)
            vgui.slider_int("fpv_max_dist", "Max Distance", 100, 5000, 5000)
            vgui.color_edit("fpv_color", "Marker Color", {1, 0.5, 0, 1})
            vgui.color_edit("fpv_label_color", "Label Color", {1, 1, 0, 1})
        end
    end
    vgui.end_window()
    vgui.render()

    local ammo_on   = vgui.get("ammo_enabled")
    local engine_on = vgui.get("engine_enabled")
    local fpv_on    = vgui.get("fpv_enabled")

    if ammo_on or engine_on then
        local ammo_e, eng_e = get_damage_modules()
        if ammo_on then
            local c = vgui.get("ammo_color")
            process_entries(ammo_e, vgui.get("ammo_max_dist"), c, vgui.get("ammo_label_color"), {c[1],c[2],c[3],0.35}, vgui.get("ammo_chams"), vgui.get("ammo_dot"), vgui.get("ammo_label"), vgui.get("ammo_distance"))
        end
        if engine_on then
            local c = vgui.get("engine_color")
            process_entries(eng_e, vgui.get("engine_max_dist"), c, vgui.get("engine_label_color"), {c[1],c[2],c[3],0.35}, vgui.get("engine_chams"), vgui.get("engine_dot"), vgui.get("engine_label"), vgui.get("engine_distance"))
        end
    end

    if fpv_on then
        local c = vgui.get("fpv_color")
        process_entries(get_fpv_drones(), vgui.get("fpv_max_dist"), c, vgui.get("fpv_label_color"), {c[1],c[2],c[3],0.35}, vgui.get("fpv_chams"), vgui.get("fpv_dot"), vgui.get("fpv_label"), vgui.get("fpv_distance"))
    end
end