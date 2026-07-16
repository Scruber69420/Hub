-- Menu Setup
menu.add_tab("Combat", "C")
menu.add_group("Combat", "FlickBot")
menu.add_checkbox("Combat", "FlickBot", "flick_enabled", "Enable FlickBot", false)
menu.add_checkbox("Combat", "FlickBot", "team_check", "Team Check", true)
menu.add_hotkey("Combat", "FlickBot", "flick_key", "Flick Key", 0x02)

-- FOV Settings
menu.add_checkbox("Combat", "FlickBot", "fov_enabled", "Enable FOV Limit", true)
menu.add_slider_int("Combat", "FlickBot", "flick_fov", "Flick FOV", 10, 2000, 300)
menu.add_checkbox("Combat", "FlickBot", "show_fov", "Show FOV Circle", true)

-- Movement Settings
menu.add_combo("Combat", "FlickBot", "move_mode", "Movement Mode", {"Mouse", "Camera"}, 0)
menu.add_slider_float("Combat", "FlickBot", "flick_speed", "Flick Speed", 0.01, 1.0, 0.15)
menu.add_slider_float("Combat", "FlickBot", "return_speed", "Return Speed", 0.01, 1.0, 0.10)

-- Configuration & State
local BASE_FOV = 1.3
local HIT_SINAL_KEY = 0x69 
local has_triggered = false 

-- State Machine
local STATE_IDLE = 0
local STATE_FLICKING = 1
local STATE_WAITING = 2
local STATE_RETURNING = 3
local current_state = STATE_IDLE

-- Tracking variables
local target_vec3 = nil
local ghost_vec3 = nil 
local original_look_vec = nil
local mouse_debt_x, mouse_debt_y = 0, 0 -- Total pixels moved during flick
local state_timer = 0

function on_frame()
    if not menu.get("flick_enabled") then return end

    local now = utility.get_time()
    local trigger_key = menu.get_key("flick_key")
    local is_key_down = input.is_key_down(trigger_key)
    
    -- ALWAYS-ON VISUALS
    local w, h = utility.get_screen_size()
    local cx, cy = w / 2, h / 2
    if menu.get("show_fov") then
        local fov_limit = menu.get("flick_fov")
        draw.circle(cx, cy, fov_limit, {1, 1, 1, 0.3}, 64, 1.0)
    end

    if not is_key_down then
        has_triggered = false
        current_state = STATE_IDLE
        return 
    end

    -- 1. STATE: IDLE
    if current_state == STATE_IDLE then
        if has_triggered then return end

        local me = entity.get_local_player()
        local team_check = menu.get("team_check")
        local fov_limit = menu.get("flick_fov")
        local fov_active = menu.get("fov_enabled")
        local fov_ratio = BASE_FOV / camera.get_fov()

        local best_target = nil
        local min_score = math.huge

        for _, p in ipairs(entity.get_players()) do
            if p.is_local or not p.is_alive then goto continue end
            if team_check and me and p.has_team and me.team == p.team then goto continue end

            local head_pos = p.head_position
            if head_pos == nil then goto continue end

            local sx, sy, hvis = utility.world_to_screen(head_pos.x, head_pos.y, head_pos.z)
            
            if hvis then
                local cam_pos = camera.get_position()
                local dist3d = (head_pos - cam_pos).magnitude
                if dist3d < 1 then dist3d = 1 end
                local base_radius = (400 / dist3d) * fov_ratio
                
                draw.circle_filled(sx, sy, 2, {1, 0, 0, 1}) 
                draw.rect(sx - base_radius, sy - base_radius, base_radius * 2, base_radius * 2, {0, 1, 0, 1})
            end

            local score = math.huge
            if hvis then
                local dist_to_crosshair = math.sqrt((cx - sx)^2 + (cy - sy)^2)
                if not fov_active or (dist_to_crosshair <= fov_limit) then
                    score = dist_to_crosshair
                end
            else
                if not fov_active then
                    local cam_pos = camera.get_position()
                    local dist3d = (head_pos - cam_pos).magnitude
                    score = 10000 + dist3d
                end
            end

            if score < min_score then
                min_score = score
                best_target = {world = head_pos}
            end
            ::continue::
        end

        if best_target then
            target_vec3 = best_target.world
            original_look_vec = camera.get_look_vector()
            mouse_debt_x, mouse_debt_y = 0, 0
            
            local mode = menu.get("move_mode")
            if mode == 1 then 
                local cam_pos = camera.get_position()
                ghost_vec3 = cam_pos + (original_look_vec * 100)
            end
            
            current_state = STATE_FLICKING
            has_triggered = true
            state_timer = now
        end
    end

    -- 2. STATE: FLICKING
    if current_state == STATE_FLICKING then
        local mode = menu.get("move_mode")
        
        if mode == 0 then -- Mouse Relative
            local speed = menu.get("flick_speed")
            local sx, sy, hvis = utility.world_to_screen(target_vec3.x, target_vec3.y, target_vec3.z)
            if not hvis then current_state = STATE_IDLE return end

            local dx = sx - cx
            local dy = sy - cy
            local move_x = dx * speed
            local move_y = dy * speed
            input.move_mouse(math.floor(move_x), math.floor(move_y))
            
            -- Add to the debt (amount we need to return)
            mouse_debt_x = mouse_debt_x + move_x
            mouse_debt_y = mouse_debt_y + move_y

            if math.abs(dx) < 2 and math.abs(dy) < 2 then
                utility.key_press(HIT_SINAL_KEY)
                state_timer = now + 0.1
                current_state = STATE_WAITING
            end
        else -- Camera Absolute
            local speed = menu.get("flick_speed")
            ghost_vec3 = ghost_vec3:lerp(target_vec3, speed)
            camera.look_at(ghost_vec3, 0)
            
            local sx, sy, hvis = utility.world_to_screen(target_vec3.x, target_vec3.y, target_vec3.z)
            if hvis and math.abs(cx - sx) < 8 and math.abs(cy - sy) < 8 then
                utility.key_press(HIT_SINAL_KEY)
                state_timer = now + 0.1
                current_state = STATE_WAITING
            end
        end
    end

    -- 3. STATE: WAITING
    if current_state == STATE_WAITING then
        if now >= state_timer then
            local mode = menu.get("move_mode")
            if mode == 1 then 
                local cam_pos = camera.get_position()
                local return_target = cam_pos + (original_look_vec * 100)
                ghost_vec3 = target_vec3:lerp(return_target, 0.1)
            end
            current_state = STATE_RETURNING
        end
    end

    -- 4. STATE: RETURNING
    if current_state == STATE_RETURNING then
        local mode = menu.get("move_mode")
        if mode == 0 then -- Mouse Relative
            local speed = menu.get("return_speed")
            
            -- Calculate how much of the debt to pay back this frame
            local move_x = mouse_debt_x * -speed
            local move_y = mouse_debt_y * -speed
            
            input.move_mouse(math.floor(move_x), math.floor(move_y))
            
            -- Reduce the debt
            mouse_debt_x = mouse_debt_x + move_x
            mouse_debt_y = mouse_debt_y + move_y

            -- If debt is practically paid, we are done
            if math.abs(mouse_debt_x) < 1 and math.abs(mouse_debt_y) < 1 then
                current_state = STATE_IDLE
            end
        else -- Camera Absolute
            local speed = menu.get("return_speed")
            local cam_pos = camera.get_position()
            local return_target = cam_pos + (original_look_vec * 100)
            
            ghost_vec3 = ghost_vec3:lerp(return_target, speed)
            camera.look_at(ghost_vec3, 0)
            
            if now >= state_timer + 0.4 then
                current_state = STATE_IDLE
            end
        end
    end
end
