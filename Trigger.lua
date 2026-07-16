menu.add_tab("Triggerbot", "T")
menu.add_group("Triggerbot", "Settings")
menu.add_checkbox("Triggerbot", "Settings", "team_check", "Team Check", false)

local COOLDOWN = 0.05
local last_shot = 0
local HIT_HOLD_MS = 50
local last_hit_time = 0
local BASE_FOV = 1.3
local last_fov = 0
local zoomed = false

function on_frame()
    local w, h = utility.get_screen_size()
    local cx, cy = w / 2, h / 2
    local now = utility.get_tick_count()
    local current_fov = camera.get_fov()
    local hit = false
    local team_check = menu.get("team_check")

    if current_fov ~= last_fov then
        zoomed = current_fov < last_fov
        last_fov = current_fov
    end

    if input.is_key_down(0x05) then
        local fov_ratio = BASE_FOV / current_fov
        local me = entity.get_local_player()

        for _, p in ipairs(entity.get_players()) do
            if p.is_local or not p.is_alive then goto continue end
            if team_check and me and p.has_team and me.team == p.team then goto continue end

            local char = p.character
            local targets = {}

            local head = p.head_position
            local hx, hy, hvis = utility.world_to_screen(head.x, head.y, head.z)
            if hvis then
                table.insert(targets, {sx = hx, sy = hy, pos = head, rw = 1.0, rh = 1.0})
            end

            if zoomed and utility.is_valid(char) then
                local torso = char:find_first_child("UpperTorso") or char:find_first_child("Torso")
                if torso then
                    local tp = torso.Position
                    local tx, ty, tvis = utility.world_to_screen(tp.x, tp.y, tp.z)
                    if tvis then
                        table.insert(targets, {sx = tx, sy = ty, pos = tp, rw = 1.2, rh = 1.8})
                    end
                end
            end

            for _, target in ipairs(targets) do
                local sx, sy = target.sx, target.sy
                local pos = target.pos
                local cam = camera.get_position()
                local dx = pos.x - cam.x
                local dy = pos.y - cam.y
                local dz = pos.z - cam.z
                local dist3d = math.sqrt(dx*dx + dy*dy + dz*dz)
                local base_radius = (400 / dist3d) * fov_ratio
                local rw = base_radius * target.rw
                local rh = base_radius * target.rh

                draw.circle_filled(sx, sy, 2, {1, 0, 0, 1})
                draw.rect(sx - rw, sy - rh, rw * 2, rh * 2, {0, 1, 0, 1})

                if math.abs(cx - sx) <= rw and math.abs(cy - sy) <= rh then
                    if os.clock() - last_shot >= COOLDOWN then
                        hit = true
                        last_shot = os.clock()
                        last_hit_time = now
                    end
                end
            end

            ::continue::
        end
    end

    if now - last_hit_time <= HIT_HOLD_MS then
        hit = true
    end

    if hit then
        utility.key_press(0x69)  -- signal AHK via Numpad9
    end
end