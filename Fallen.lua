menu.add_tab("Fallen", "F", "full")

local clamp = function(val, min, max) return math.max(min, math.min(max, val)) end

    local function get_env()
        local success, genv = pcall(function() return getgenv() end)
        if success and type(genv) == "table" then return genv end
        return _G or {}
    end

    local function get_rbx_global(name)

        local val = _G[name] or (getgenv and getgenv()[name]) or getfenv(0)[name]

        if not val then
            if name == "Instance" then val = Instance end
            if name == "UDim2" then val = UDim2 end
            if name == "Color3" then val = Color3 end
            if name == "Enum" then val = Enum end
            if name == "game" then val = game end
            if name == "workspace" then val = workspace end
        end

        if not val then
            local env = get_env()
            val = env[name]

            if not val then
                local success_shared, shared_env = pcall(function() return shared end)
                if success_shared and type(shared_env) == "table" then
                    val = shared_env[name]
                end
            end
        end

        if name == "game" and not val then
            pcall(function() val = game end)
        end

        local cloneref = (getgenv and getgenv().cloneref) or _G.cloneref
        if cloneref and type(val) == "userdata" then
            local success, cloned = pcall(function() return cloneref(val) end)
            if success then return cloned end
        end

        return val
    end

    local sqrt = math.sqrt
    local sin = math.sin
    local cos = math.cos
    local abs = math.abs
    local atan2 = math.atan2
    local rad = math.rad
    local deg = math.deg
    local floor = math.floor
    local ceil = math.ceil
    local format = string.format
    local find = string.find
    local lp = game.LocalPlayer
    local DEBUG_MODE = false
    local debug_prefix = "[VECTOR - FALLEN] "
    local debug_last_flush = 0
    local debug_flush_interval = 500
    local debug_window_open = false
    local last_staff_debug = 0
    local last_debug_draw = 0
    local debug_draw_interval = 100
    local script_initialized = false
    local debug_hotkey_active = false
    local last_hotkey_press = 0
    local debug_folders_analyzed = false

    notifications = notifications or {}
    local settings = {}
    local debug_stats = {}
    local debug_stats = {}
    local debug_window_data = {}
    local debug_command_history = {}
    local last_key_states = {}
    local spider_toggle_state = false
    local slowfall_toggle_state = false
    local offscreen_slots = {}
    local last_frame_time = 0
    local processed_explosions = {}
    local last_hit_notification_time = {}
    local locked_target = nil
    local last_flick_mb1 = false
    local flick_start_time = 0
    local lp_char, lp_root, lp_hum

    local user_ids = {
        584370127, 165053216, 1528346843, 2364950171, 3544497889,
        3739152618, 4252853044, 1500535353, 1116486172, 1304140224,
        542183759, 2620215562, 1622256215, 3034930770, 2792072212,
        3994092139, 914847610, 1004214871, 122915793, 81993536,
        114812725, 3968854760, 991290934, 1072151937, 3122439095,
        113179883, 1771300283, 7178750309, 1249478607, 51281722,
        174212818,
    }

    local TIERED_MAP = {
        {"Unit Settings", {
            {id="player", name="Players", col={0.2, 0.8, 1.0, 1}},
            {id="npc", name="NPCs / Hostiles", col={1.0, 0.3, 0.3, 1}},
        }},
        {"Resource Channels", {
            {id="stone_node", name="Stone Node", col={0.7, 0.7, 0.7, 1}},
            {id="metal_node", name="Metal Node", col={0.8, 0.6, 0.2, 1}},
            {id="phosphate_node", name="Phosphate Node", col={0.8, 0.8, 0.2, 1}},
        }},
        {"Wild Flora", {
            {id="corn_plant", name="Corn", col={0.3, 0.8, 0.3, 1}},
            {id="tomato_plant", name="Tomato", col={0.8, 0.3, 0.3, 1}},
            {id="lemon_plant", name="Lemon", col={0.8, 0.8, 0.2, 1}},
            {id="raspberry_plant", name="Raspberry", col={0.8, 0.2, 0.5, 1}},
            {id="blueberry_plant", name="Blueberry", col={0.2, 0.2, 0.8, 1}},
            {id="wool_plant", name="Wool", col={0.9, 0.9, 0.9, 1}},
            {id="pumpkin_plant", name="Pumpkin", col={0.9, 0.5, 0.1, 1}},
        }},
        {"Wildlife Tracker", {
            {id="deer", name="Deer", col={0.6, 0.4, 0.2, 1}},
            {id="boar", name="Boar", col={0.6, 0.3, 0.1, 1}},
            {id="wolf", name="Wolf", col={0.4, 0.4, 0.4, 1}},
        }},
        {"Loot & Cargo", {
            {id="wooden_crate", name="Wooden Crate", col={0.6, 0.4, 0.2, 1}},
            {id="metal_crate", name="Metal Crate", col={0.7, 0.7, 0.7, 1}},
            {id="steel_crate", name="Steel Crate", col={0.4, 0.5, 0.6, 1}},
            {id="food_crate", name="Food Crate", col={0.8, 0.8, 0.2, 1}},
            {id="timed_crate", name="Timed Crate", col={0.8, 0.2, 0.2, 1}},
            {id="care_package", name="Care Package", col={0.9, 0.9, 0.1, 1}},
            {id="trash_can", name="Trash Can", col={0.4, 0.4, 0.4, 1}},
            {id="oil_barrel", name="Oil Barrel", col={0.2, 0.2, 0.2, 1}},
            {id="body_bag", name="Body Bag", col={0.7, 0.2, 0.2, 1}},
            {id="sleeper", name="Sleeper", col={0.8, 0.5, 0.2, 1}},
            {id="small_egg", name="Small Egg", col={0.4, 0.9, 0.4, 1}},
            {id="medium_egg", name="Medium Egg", col={0.6, 0.4, 0.9, 1}},
            {id="large_egg", name="Large Egg", col={1.0, 0.8, 0.2, 1}},
            {id="dropped_item", name="Dropped Item", col={1, 1, 1, 1}},
        }},
        {"Vehicles", {
            {id="wooden_boat", name="Wooden Boat", col={0.6, 0.4, 0.2, 1}},
            {id="military_boat", name="Military Boat", col={0.3, 0.4, 0.3, 1}},
            {id="flycopter", name="Heli/Copter", col={0.8, 0.8, 0.2, 1}},
        }},
        {"Base Elements", {
            {id="shotgun_turret", name="Shotgun Turret", col={1, 0.2, 0.2, 1}},
            {id="auto_turret", name="Auto Turret", col={1, 0, 0, 1}},
            {id="sleeping_bag", name="Sleeping Bag", col={0, 1, 0, 1}},
            {id="base_cabinet", name="Tool Cabinet", col={0.1, 0.8, 0.1, 1}},
            {id="small_box", name="Small Box", col={0.6, 0.4, 0.2, 1}},
            {id="large_box", name="Large Box", col={0.6, 0.4, 0.2, 1}},
            {id="wooden_door", name="Wooden Door", col={0.6, 0.4, 0.2, 1}},
            {id="metal_door", name="Metal Door", col={0.7, 0.7, 0.7, 1}},
            {id="steel_door", name="Steel Door", col={0.4, 0.5, 0.6, 1}},
            {id="garage_door", name="Garage Door", col={0.5, 0.5, 0.5, 1}},
            {id="salvaged_door", name="Salvaged Door", col={0.5, 0.4, 0.3, 1}},
        }}
    }

    local SAVE_ITEMS = {
        { id = "world_enabled", type = "bool", key = true },
        { id = "stone_node", type = "bool", color = true },
        { id = "metal_node", type = "bool", color = true },
        { id = "phosphate_node", type = "bool", color = true },
        { id = "corn_plant", type = "bool", color = true },
        { id = "tomato_plant", type = "bool", color = true },
        { id = "lemon_plant", type = "bool", color = true },
        { id = "raspberry_plant", type = "bool", color = true },
        { id = "blueberry_plant", type = "bool", color = true },
        { id = "wool_plant", type = "bool", color = true },
        { id = "pumpkin_plant", type = "bool", color = true },
        { id = "deer", type = "bool", color = true },
        { id = "boar", type = "bool", color = true },
        { id = "wolf", type = "bool", color = true },
        { id = "world_soldier", type = "bool", color = true },
        { id = "dropped_item", type = "bool", color = true },
        { id = "world_range", type = "int" },
        { id = "turret_range_esp", type = "bool", color = true },
        { id = "waypoints_enabled", type = "bool", key = true },
        { id = "waypoints_dist", type = "bool" },
        { id = "waypoints_line", type = "bool" },
        { id = "wp_base", type = "bool", color = true },
        { id = "wp_1", type = "bool", color = true },
        { id = "wp_2", type = "bool", color = true },
        { id = "wp_3", type = "bool", color = true },
        { id = "wp_4", type = "bool", color = true },
        { id = "wp_5", type = "bool", color = true },
        { id = "loot_enabled", type = "bool", key = true },
        { id = "wooden_crate", type = "bool", color = true },
        { id = "metal_crate", type = "bool", color = true },
        { id = "steel_crate", type = "bool", color = true },
        { id = "food_crate", type = "bool", color = true },
        { id = "timed_crate", type = "bool", color = true },
        { id = "care_package", type = "bool", color = true },
        { id = "trash_can", type = "bool", color = true },
        { id = "oil_barrel", type = "bool", color = true },
        { id = "body_bag", type = "bool", color = true },
        { id = "sleeper", type = "bool", color = true },
        { id = "small_egg", type = "bool", color = true },
        { id = "medium_egg", type = "bool", color = true },
        { id = "large_egg", type = "bool", color = true },
        { id = "wooden_boat", type = "bool", color = true },
        { id = "military_boat", type = "bool", color = true },
        { id = "flycopter", type = "bool", color = true },
        { id = "loot_range", type = "int" },
        { id = "raid_esp_enabled", type = "bool", color = true, key = true },
        { id = "raid_notifications", type = "bool" },
        { id = "raid_range", type = "int" },
        { id = "npc_enabled", type = "bool", color = true, key = true },
        { id = "npc_box_mode", type = "int" },
        { id = "npc_box_color", type = "bool", color = true },
        { id = "npc_box_fill", type = "bool", color = true },
        { id = "npc_box_fill_opacity", type = "int" },
        { id = "npc_box_fill_gradient", type = "bool" },
        { id = "npc_box_fill_manual", type = "bool" },
        { id = "npc_box_fill_color2", type = "bool", color = true },
        { id = "npc_box_fill_rotation", type = "int" },
        { id = "npc_health", type = "bool" },
        { id = "npc_name", type = "bool", color = true },
        { id = "npc_distance", type = "bool", color = true },
        { id = "npc_eyeray", type = "bool", color = true },
        { id = "npc_skeleton", type = "bool", color = true },
        { id = "btr", type = "bool", color = true },
        { id = "npc_range", type = "int" },
        { id = "npc_offscreen_arrows", type = "bool", color = true },
        { id = "npc_offscreen_radius", type = "int" },
        { id = "npc_offscreen_size", type = "int" },
        { id = "npc_offscreen_pulse", type = "bool" },
        { id = "npc_offscreen_speed", type = "int" },
        { id = "npc_offscreen_rainbow", type = "bool" },
        { id = "npc_offscreen_stacking", type = "bool" },
        { id = "npc_offscreen_distance", type = "bool" },
        { id = "base_enabled", type = "bool", key = true },
        { id = "base_cabinet", type = "bool", color = true },
        { id = "storage_cabinet", type = "bool", color = true },
        { id = "small_box", type = "bool", color = true },
        { id = "large_box", type = "bool", color = true },
        { id = "wooden_door", type = "bool", color = true },
        { id = "wooden_double_door", type = "bool", color = true },
        { id = "salvaged_door", type = "bool", color = true },
        { id = "metal_door", type = "bool", color = true },
        { id = "metal_double_door", type = "bool", color = true },
        { id = "steel_door", type = "bool", color = true },
        { id = "steel_double_door", type = "bool", color = true },
        { id = "trap_door", type = "bool", color = true },
        { id = "triangle_trap_door", type = "bool", color = true },
        { id = "garage_door", type = "bool", color = true },
        { id = "sleeping_bag", type = "bool", color = true },
        { id = "filter_own_bags", type = "bool" },
        { id = "shotgun_turret", type = "bool", color = true },
        { id = "auto_turret", type = "bool", color = true },
        { id = "small_battery", type = "bool", color = true },
        { id = "medium_battery", type = "bool", color = true },
        { id = "large_battery", type = "bool", color = true },
        { id = "solar_panel", type = "bool", color = true },
        { id = "windmill", type = "bool", color = true },
        { id = "base_chams", type = "bool", color = true },
        { id = "base_text", type = "bool", color = true },
        { id = "base_distance", type = "bool", color = true },
        { id = "map_enabled", type = "bool", key = true },
        { id = "map_zoom", type = "float" },
        { id = "map_bg_color", type = "color" },
        { id = "map_grid_color", type = "color" },
        { id = "map_local_color", type = "color" },
        { id = "map_labels_enabled", type = "bool" },
        { id = "map_show_tooltips", type = "bool" },
        { id = "map_show_coords", type = "bool" },
        { id = "map_ping_enabled", type = "bool", color = true },
        { id = "map_rings_enabled", type = "bool", color = true },
        { id = "map_danger_enabled", type = "bool", color = true },
        { id = "map_trails_enabled", type = "bool", color = true },
        { id = "map_trail_length", type = "int" },
        { id = "map_compass", type = "bool", color = true },
        { id = "map_show_search", type = "bool" },
        { id = "map_show_zoom_slider", type = "bool" },
        { id = "base_range", type = "int" },
        { id = "aimbot_enabled", type = "bool", key = true },
        { id = "aimbot_players", type = "bool", key = true },
        { id = "aimbot_player_mode", type = "int" },
        { id = "aimbot_npcs", type = "bool", key = true },
        { id = "aimbot_npc_mode", type = "int" },
        { id = "aimbot_fov", type = "int" },
        { id = "aimbot_smooth", type = "int" },
        { id = "aimbot_flick", type = "bool" },
        { id = "aimbot_target_line", type = "bool", color = true },
        { id = "target_line_gradient_enabled", type = "bool", color = true },
        { id = "target_line_gradient_anim", type = "int" },
        { id = "target_line_gradient_speed", type = "float" },
        { id = "aimbot_visible_check", type = "bool" },
        { id = "aimbot_priority", type = "int" },
        { id = "aimbot_bone", type = "int" },
        { id = "aimbot_prediction", type = "bool" },
        { id = "aimbot_prediction_indicator", type = "bool" },
        { id = "aimbot_sticky", type = "bool" },
        { id = "aimbot_drop_prediction", type = "bool" },
        { id = "aimbot_drop_prediction_indicator", type = "bool" },
        { id = "aimbot_auto_weapon", type = "bool" },
        { id = "aimbot_auto_weapon_indicator", type = "bool" },
        { id = "aimbot_bullet_speed", type = "int" },
        { id = "aimbot_gravity", type = "int" },
        { id = "aimbot_draw_fov", type = "bool", color = true },
        { id = "fov_gradient_enabled", type = "bool", color = true },
        { id = "fov_gradient_anim", type = "int" },
        { id = "fov_gradient_speed", type = "float" },
        { id = "aimbot_fov_fill", type = "bool", color = true },
        { id = "xhair_enabled", type = "bool", key = true },
        { id = "xhair_type", type = "int" },
        { id = "xhair_size", type = "int" },
        { id = "xhair_rotate_speed", type = "int" },
        { id = "xhair_pulse_speed", type = "int" },
        { id = "xhair_pulse_size", type = "int" },
        { id = "xhair_gap", type = "int" },
        { id = "xhair_thickness", type = "int" },
        { id = "xhair_color", type = "bool", color = true },
        { id = "xhair_gradient_enabled", type = "bool", color = true },
        { id = "xhair_gradient_anim", type = "int" },
        { id = "xhair_gradient_speed", type = "float" },
        { id = "xhair_dot", type = "bool", color = true },
        { id = "xhair_outline", type = "bool", color = true },
        { id = "mod_detector_enabled", type = "bool", key = true },
        { id = "moddet_max_list", type = "int" },
        { id = "mod_detector_interval", type = "int" },
        { id = "player_esp_enabled", type = "bool", key = true },
        { id = "player_held_item", type = "bool", color = true },
        { id = "player_held_item_y", type = "int" },
        { id = "player_flags", type = "bool", color = true },
        { id = "player_flags_y", type = "int" },
        { id = "player_range", type = "int" },
        { id = "local_tracer", type = "bool", color = true },
        { id = "local_tracer_gradient_enabled", type = "bool", color = true },
        { id = "local_tracer_gradient_anim", type = "int" },
        { id = "local_tracer_gradient_speed", type = "float" },
        { id = "local_tracer_length", type = "int" },
        { id = "local_tracer_thickness", type = "int" },
        { id = "local_tracer_fade", type = "int" },
        { id = "bullet_tracer_enabled", type = "bool", color = true },
        { id = "bullet_tracer_gradient_enabled", type = "bool", color = true },
        { id = "bullet_tracer_gradient_anim", type = "int" },
        { id = "bullet_tracer_gradient_speed", type = "float" },
        { id = "bullet_tracer_lifetime", type = "float" },
        { id = "bullet_tracer_thickness", type = "int" },
        { id = "bullet_tracer_segments", type = "int" },
        { id = "inventory_enabled", type = "bool", key = true, color = true },
        { id = "inventory_held_color", type = "bool", color = true },
        { id = "inventory_name_color", type = "bool", color = true },
        { id = "inventory_text_size", type = "int" },
        { id = "inventory_y_offset", type = "int" },
        { id = "hit_notifier", type = "bool" },
        { id = "hitmarker_enabled", type = "bool", color = true },
        { id = "hitmarker_glow", type = "bool" },
        { id = "hitmarker_size", type = "int" },
        { id = "hitmarker_duration", type = "int" },
        { id = "fullbright_enabled", type = "bool", key = true, color = true },
        { id = "spider_enabled", type = "bool", key = true },
        { id = "spider_mode", type = "int" },
        { id = "spider_speed", type = "int" },
        { id = "debug_enable", type = "bool" },
        { id = "esp_text_size", type = "int" },
        { id = "keybind_window_enabled", type = "bool" },
        { id = "keybind_window_x", type = "int" },
        { id = "keybind_window_y", type = "int" },
        { id = "gui_style_enabled", type = "bool" },
        { id = "arraylist_style_enabled", type = "bool" },
        { id = "keybind_list_x", type = "int" },
        { id = "keybind_list_y", type = "int" },
        { id = "keybind_list_bg_color", type = "color" },
        { id = "keybind_list_text_color", type = "color" },
        { id = "keybind_list_accent_color", type = "color" },
        { id = "keybind_list_text_size", type = "int" },
        { id = "keybind_list_padding", type = "int" },
        { id = "arraylist_x", type = "int" },
        { id = "arraylist_y", type = "int" },
        { id = "arraylist_bg_color", type = "color" },
        { id = "arraylist_text_color", type = "color" },
        { id = "arraylist_active_color", type = "color" },
        { id = "arraylist_inactive_color", type = "color" },
        { id = "arraylist_show_inactive", type = "bool" },
        { id = "arraylist_text_size", type = "int" },
        { id = "arraylist_item_spacing", type = "int" },
        { id = "gui_active_color", type = "color" },
        { id = "gui_inactive_color", type = "color" },
        { id = "gui_show_inactive", type = "bool" },
        { id = "events_window_enabled", type = "bool" },
        { id = "events_window_x", type = "int" },
        { id = "events_window_y", type = "int" },
        { id = "slowfall_enabled", type = "bool", key = true },
        { id = "slowfall_mode", type = "int" },
        { id = "slowfall_speed", type = "float" },
        { id = "test_speed_enabled", type = "bool" },
        { id = "omnisprint_enabled", type = "bool", key = true },
        { id = "omnisprint_mode", type = "int" },
        { id = "omnisprint_speed", type = "int" },
        { id = "noclip_enabled", type = "bool", key = true },
        { id = "noclip_mode", type = "int" },
        { id = "noclip_speed", type = "int" },
        { id = "noclip_state", type = "int" },
        { id = "aimbot_lead_scale", type = "float" },
        { id = "aimbot_flick_duration", type = "float" },
        { id = "recoil_enabled", type = "bool", key = true },
        { id = "rc_auto_horizontal", type = "bool" },
        { id = "rc_salvaged_pump_action", type = "float" },
        { id = "rc_salvaged_skorpion", type = "float" },
        { id = "rc_salvaged_smg", type = "float" },
        { id = "rc_salvaged_ak74u", type = "float" },
        { id = "rc_salvaged_ak47", type = "float" },
        { id = "rc_salvaged_ak4", type = "float" },
        { id = "rc_military_m4a1", type = "float" },
        { id = "rc_military_mp7", type = "float" },
        { id = "rc_military_pkm", type = "float" },
        { id = "rc_brunos_m4a1", type = "float" },
        { id = "rc_salvaged_pump_action_x", type = "float" },
        { id = "rc_salvaged_skorpion_x", type = "float" },
        { id = "rc_salvaged_smg_x", type = "float" },
        { id = "rc_salvaged_ak74u_x", type = "float" },
        { id = "rc_salvaged_ak47_x", type = "float" },
        { id = "rc_salvaged_ak4_x", type = "float" },
        { id = "rc_military_m4a1_x", type = "float" },
        { id = "rc_military_mp7_x", type = "float" },
        { id = "rc_military_pkm_x", type = "float" },
        { id = "rc_brunos_m4a1_x", type = "float" },
        { id = "desync_enabled", type = "bool", key = true },
        { id = "desync_mode", type = "int" },
        { id = "desync_type", type = "int" },
        { id = "desync_loop_delay", type = "float" },
        { id = "desync_autosend", type = "bool" },
        { id = "desync_autosend_length", type = "float" },
        { id = "desync_smoothing", type = "bool" },
        { id = "desync_smoothing_amount", type = "int" },
        { id = "snowfall_enabled", type = "bool", color = true },
        { id = "snowfall_count", type = "int" },
        { id = "snowfall_speed_min", type = "int" },
        { id = "snowfall_speed_max", type = "int" },
        { id = "snowfall_size_min", type = "int" },
        { id = "snowfall_size_max", type = "int" },
        { id = "snowfall_wind", type = "int" },
        { id = "snowfall_opacity", type = "float" },
        { id = "snowfall_style", type = "int" }
    }

    local cached_data = {
        world = {},
        loot = {},
        npcs = {},
        btr = {},
        base = {},
        turrets = {},
        raids = {},
        projectiles = {},
        inventory = {},
        players = {},
        mods = {},
        events = {},
        notified_events = {},
        notified_mods = {},
        player_health_history = {},
        hitmarkers = {},
        local_path = {},
        last_move_time = 0,
        last_fade_time = 0,
        camera_x = 0,
        camera_y = 0,
        camera_z = 0,
        camera_yaw = 0,
        camera_pitch = 0,
        last_is_shooting = false,
        waypoints = {}
    }

    local map_state = { is_dragging = false, drag_mx = 0, drag_my = 0, off_x = 0, off_y = 0, old_off_x = 0, old_off_y = 0, is_searching = false, search_query = "" }
    local keybind_drag_state = { is_dragging = false, drag_offset_x = 0, drag_offset_y = 0 }
    local arraylist_drag_state = { is_dragging = false, drag_offset_x = 0, drag_offset_y = 0 }
    local player_traces = {}
    local key_db = {}
    local last_right_click, last_left_click = false, false
    local function is_key_pressed(vk)
        local down = input.is_key_down(vk)
        if down and not key_db[vk] then key_db[vk] = true; return true
        elseif not down then key_db[vk] = false end
        return false
    end

    local snow = { flakes = {}, ready = false, menu_open = true, last_rshift = false }

    snow.init = function(count, sw, sh)
        snow.flakes = {}
        for i = 1, count do
            snow.flakes[i] = {
                x = math.random() * sw,
                y = math.random() * sh,
                speed = 0,
                size = 0,
                drift = (math.random() - 0.5) * 2,
                wobble_offset = math.random() * 6.28,
                opacity = 0.3 + math.random() * 0.7
            }
        end
        snow.ready = true
    end

    snow.draw = function()
        local rshift_down = input.is_key_down(0xA1)
        if rshift_down and not snow.last_rshift then
            snow.menu_open = not snow.menu_open
        end
        snow.last_rshift = rshift_down

        if not snow.menu_open then return end
        if not settings.snowfall_enabled then return end

        local sw, sh = utility.get_screen_size()
        if sw == 0 or sh == 0 then return end

        local count = settings.snowfall_count or 100
        local speed_min = settings.snowfall_speed_min or 30
        local speed_max = settings.snowfall_speed_max or 120
        local size_min = settings.snowfall_size_min or 1
        local size_max = settings.snowfall_size_max or 4
        local wind = settings.snowfall_wind or 0
        local base_opacity = settings.snowfall_opacity or 0.8
        local color = settings.snowfall_color or {1, 1, 1, 1}
        local style = settings.snowfall_style or 0

        if not snow.ready or #snow.flakes ~= count then
            snow.init(count, sw, sh)
            for i = 1, count do
                snow.flakes[i].speed = speed_min + math.random() * (speed_max - speed_min)
                snow.flakes[i].size = size_min + math.random() * (size_max - size_min)
            end
        end

        local dt = utility.get_delta_time()
        local time_now = os.clock()

        for i = 1, #snow.flakes do
            local s = snow.flakes[i]
            local wobble = math.sin(time_now * 1.5 + s.wobble_offset) * 15
            s.y = s.y + s.speed * dt
            s.x = s.x + (wind + wobble + s.drift * 10) * dt

            if s.y > sh + 10 then
                s.y = -math.random(5, 30)
                s.x = math.random() * sw
                s.speed = speed_min + math.random() * (speed_max - speed_min)
                s.size = size_min + math.random() * (size_max - size_min)
                s.drift = (math.random() - 0.5) * 2
                s.opacity = 0.3 + math.random() * 0.7
            end
            if s.x < -20 then s.x = sw + 10
            elseif s.x > sw + 20 then s.x = -10 end

            local alpha = color[4] * base_opacity * s.opacity
            local c = {color[1], color[2], color[3], alpha}

            if style == 0 then
                draw.circle_filled(s.x, s.y, s.size, c, 8)
            elseif style == 1 then
                local hs = s.size * 0.7
                draw.rect_filled(s.x - hs, s.y - hs, hs * 2, hs * 2, c, 0)
            elseif style == 2 then
                draw.circle_filled(s.x, s.y, s.size, c, 8)
                local ls = s.size * 1.5
                local ca = {color[1], color[2], color[3], alpha * 0.3}
                draw.line(s.x - ls, s.y, s.x + ls, s.y, ca, 1)
                draw.line(s.x, s.y - ls, s.x, s.y + ls, ca, 1)
                draw.line(s.x - ls * 0.7, s.y - ls * 0.7, s.x + ls * 0.7, s.y + ls * 0.7, ca, 1)
                draw.line(s.x + ls * 0.7, s.y - ls * 0.7, s.x - ls * 0.7, s.y + ls * 0.7, ca, 1)
            end
        end
    end

    _G.fallen_cache = cached_data

    local KEY_NAMES = {
        [1] = "M1", [2] = "M2", [4] = "M3", [5] = "M4", [6] = "M5",
        [8] = "Back", [9] = "Tab", [13] = "Enter", [16] = "Shift", [17] = "Ctrl", [18] = "Alt",
        [20] = "Caps", [27] = "Esc", [32] = "Space", [33] = "PgUp", [34] = "PgDn", [35] = "End", [36] = "Home",
        [37] = "Left", [38] = "Up", [39] = "Right", [40] = "Down", [45] = "Ins", [46] = "Del",
        [48] = "0", [49] = "1", [50] = "2", [51] = "3", [52] = "4", [53] = "5", [54] = "6", [55] = "7", [56] = "8", [57] = "9",
        [65] = "A", [66] = "B", [67] = "C", [68] = "D", [69] = "E", [70] = "F", [71] = "G", [72] = "H", [73] = "I", [74] = "J",
        [75] = "K", [76] = "L", [77] = "M", [78] = "N", [79] = "O", [80] = "P", [81] = "Q", [82] = "R", [83] = "S", [84] = "T",
        [85] = "U", [86] = "V", [87] = "W", [88] = "X", [89] = "Y", [90] = "Z",
        [96] = "N0", [97] = "N1", [98] = "N2", [99] = "N3", [100] = "N4", [101] = "N5", [102] = "N6", [103] = "N7", [104] = "N8", [105] = "N9",
        [106] = "N*", [107] = "N+", [108] = "N-", [109] = "N.", [110] = "N/",
        [112] = "F1", [113] = "F2", [114] = "F3", [115] = "F4", [116] = "F5", [117] = "F6", [118] = "F7", [119] = "F8", [120] = "F9", [121] = "F10", [122] = "F11", [123] = "F12",
        [124] = "F13", [125] = "F14", [126] = "F15", [127] = "F16", [128] = "F17", [129] = "F18", [130] = "F19", [131] = "F20", [132] = "F21", [133] = "F22", [134] = "F23", [135] = "F24",
        [160] = "LShift", [161] = "RShift", [162] = "LCtrl", [163] = "RCtrl", [164] = "LAlt", [165] = "RAlt",
        [186] = ";", [187] = "=", [188] = ",", [189] = "-", [190] = ".", [191] = "/", [192] = "`", [219] = "[", [220] = "\\", [221] = "]", [222] = "'",
        [226] = "\\"
    }

    local NODE_MAP = {
        ["Stone_Node"] = { key = "stone_node", display = "Stone" },
        ["Metal_Node"] = { key = "metal_node", display = "Metal" },
        ["Phosphate_Node"] = { key = "phosphate_node", display = "Phosphate" }
    }

    local PLANT_MAP = {
        ["Corn Plant"] = { key = "corn_plant", display = "Corn" },
        ["Tomato Plant"] = { key = "tomato_plant", display = "Tomato" },
        ["Lemon Plant"] = { key = "lemon_plant", display = "Lemon" },
        ["Raspberry Plant"] = { key = "raspberry_plant", display = "Raspberry" },
        ["Blueberry Plant"] = { key = "blueberry_plant", display = "Blueberry" },
        ["Wool Plant"] = { key = "wool_plant", display = "Wool" },
        ["Pumpkin Plant"] = { key = "pumpkin_plant", display = "Pumpkin" }
    }

    local ANIMAL_MAP = {
        ["PREFAB_ANIMAL_DEER"] = { key = "deer", display = "Deer" },
        ["PREFAB_ANIMAL_WILDBOAR"] = { key = "boar", display = "Boar" },
        ["PREFAB_ANIMAL_WOLF"] = { key = "wolf", display = "Wolf" },
        ["Deer"] = { key = "deer", display = "Deer" },
        ["Wild Boar"] = { key = "boar", display = "Boar" },
        ["WildBoar"] = { key = "boar", display = "Boar" },
        ["Boar"] = { key = "boar", display = "Boar" },
        ["Wolf"] = { key = "wolf", display = "Wolf" }
    }

    local LOOT_MAP = {
        ["Wooden Crate"] = "wooden_crate",
        ["Locked Wooden Crate"] = "wooden_crate",
        ["Locked Metal Crate"] = "metal_crate",
        ["Locked Steel Crate"] = "steel_crate",
        ["Food Crate"] = "food_crate",
        ["Timed Crate"] = "timed_crate",
        ["Care Package"] = "care_package",
        ["Trash Can"] = "trash_can",
        ["Oil Barrel"] = "oil_barrel",
        ["Body Bag"] = "body_bag",
        ["Sleeper"] = "sleeper",
        ["Small Egg"] = "small_egg",
        ["Medium Egg"] = "medium_egg",
        ["Large Egg"] = "large_egg",
        ["Small Gift"] = "small_egg",
        ["Medium Gift"] = "medium_egg",
        ["Large Gift"] = "large_egg",
        ["Wooden Boat"] = "wooden_boat",
        ["Military Boat"] = "military_boat",
        ["Salvaged Flycopter"] = "flycopter"
    }

    local BASE_MAP = {
        ["Base Cabinet"] = "base_cabinet",
        ["Storage Cabinet"] = "storage_cabinet",
        ["Cabinet"] = "base_cabinet",
        ["Large Cabinet"] = "storage_cabinet",
        ["Small Storage Box"] = "small_box",
        ["Large Storage Box"] = "large_box",
        ["Small Box"] = "small_box",
        ["Large Box"] = "large_box",
        ["Wooden Door"] = "wooden_door",
        ["Wooden Double Door"] = "wooden_double_door",
        ["Salvaged Metal Door"] = "salvaged_door",
        ["Metal Door"] = "metal_door",
        ["Metal Double Door"] = "metal_double_door",
        ["Steel Door"] = "steel_door",
        ["Steel Double Door"] = "steel_double_door",
        ["Trap Door"] = "trap_door",
        ["Triangle Trap Door"] = "triangle_trap_door",
        ["Garage Door"] = "garage_door",
        ["Sleeping Bag"] = "sleeping_bag",
        ["Shotgun Turret"] = "shotgun_turret",
        ["Auto Turret"] = "auto_turret",
        ["Small Battery"] = "small_battery",
        ["Medium Battery"] = "medium_battery",
        ["Large Battery"] = "large_battery",
        ["Solar Panel"] = "solar_panel",
        ["Windmill"] = "windmill"
    }

    local NPC_NAMES = {
        ["Soldier"] = true,
        ["Bruno"] = true,
        ["Boris"] = true,
        ["Brutus"] = true
    }

    local STAFF_NAMES = {
        ["Kaytee"] = true,
        ["Surge"] = true
    }

    local STAFF_GROUP_ID = 1154360
    local STAFF_ROLES = {
        ["Game Moderator"] = true,
        ["Contribution"] = true,
        ["Developers"] = true,
        ["Lead Developer"] = true,
        ["Co-Founder"] = true,
        ["Founder"] = true,
        ["Game Tester"] = true,
        ["OG"] = true
    }
    local STAFF_MIN_RANK = 6

    local RAID_BOOM = {
        ["C4"] = { name = "Timed Explosive Charge" },
        ["DynamiteBundle"] = { name = "Dynamite Bundle" },
        ["DynamiteStick"] = { name = "Dynamite Stick" },
        ["Rocket"] = { name = "Rocket" },
        ["Explosion"] = { name = "Explosion" },
        ["Boom"] = { name = "Explosion" },
        ["Grenade"] = { name = "Grenade" },
        ["Shell"] = { name = "Tank Shell" }
    }

    local SKELETON_BONES = {
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" },
        { "UpperTorso", "RightUpperArm" },
        { "LeftUpperArm", "LeftLowerArm" },
        { "RightUpperArm", "RightLowerArm" },
        { "LeftLowerArm", "LeftHand" },
        { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" },
        { "LowerTorso", "RightUpperLeg" },
        { "LeftUpperLeg", "LeftLowerLeg" },
        { "RightUpperLeg", "RightLowerLeg" },
        { "LeftLowerLeg", "LeftFoot" },
        { "RightLowerLeg", "RightFoot" }
    }

    local BODY_PARTS = {
        ["Head"] = true, ["UpperTorso"] = true, ["LowerTorso"] = true,
        ["LeftUpperArm"] = true, ["RightUpperArm"] = true,
        ["LeftLowerArm"] = true, ["RightLowerArm"] = true,
        ["LeftHand"] = true, ["RightHand"] = true,
        ["LeftUpperLeg"] = true, ["RightUpperLeg"] = true,
        ["LeftLowerLeg"] = true, ["RightLowerLeg"] = true,
        ["LeftFoot"] = true, ["RightFoot"] = true
    }
    local AIM_BONES = { [0] = "Head", [1] = "UpperTorso", [2] = "LowerTorso" }

    local WEAPON_ITEMS = {
        ["Bandage"] = true, ["Small Medkit"] = true, ["Large Medkit"] = true,
        ["Stone Hatchet"] = true, ["Stone Pickaxe"] = true, ["Machete"] = true,
        ["Blueprint"] = true, ["Hammer"] = true, ["Boulder"] = true, ["Lighter"] = true,
        ["Iron Shard Hatchet"] = true, ["Bone Tool"] = true, ["Iron Shard Pickaxe"] = true,
        ["Salvaged Shovel"] = true, ["Steel Axe"] = true, ["Steel Pickaxe"] = true,
        ["Steel Shovel"] = true, ["Dynamite Stick"] = true, ["Dynamite Bundle"] = true,
        ["Timed Charge"] = true, ["Mining Drill"] = true, ["Chainsaw"] = true,
        ["Saw Bat"] = true, ["Halloween Scythe"] = true, ["Pumpkin Launcher"] = true,
        ["Wooden Spear"] = true, ["Stone Spear"] = true, ["Wooden Bow"] = true,
        ["Nail Gun"] = true, ["Crossbow"] = true, ["Salvaged Break Action"] = true,
        ["Salvaged P250"] = true, ["Salvaged Pump Action"] = true, ["Salvaged Pipe Rifle"] = true,
        ["Salvaged Shotgun"] = true, ["Salvaged Skorpion"] = true, ["Salvaged Python"] = true,
        ["Salvaged SMG"] = true, ["Salvaged M14"] = true, ["Salvaged RPG"] = true,
        ["Salvaged Sniper"] = true, ["Salvaged AK74u"] = true, ["Salvaged AK47"] = true,
        ["Salvaged AK4"] = true, ["Salvaged Double Barrel"] = true, ["Military M4A1"] = true,
        ["Military Barret"] = true, ["Military M39"] = true, ["Military AA12"] = true,
        ["Military MP7"] = true, ["Military PKM"] = true, ["Military Barrett"] = true,
        ["Military USP"] = true, ["Bruno's M4A1"] = true, ["Military Grenade Launcher"] = true,
        ["Salvaged Grenade Launcher"] = true, ["Wire Cutters"] = true
    }

    local WEAPON_STATS = {

        ["Military Barret"] = { speed = 1500, gravity = 25 },
        ["Military Barrett"] = { speed = 1500, gravity = 25 },
        ["Military M4A1"] = { speed = 950, gravity = 18 },
        ["Military M39"] = { speed = 900, gravity = 18 },
        ["Military MP7"] = { speed = 750, gravity = 15 },
        ["Military PKM"] = { speed = 850, gravity = 18 },
        ["Military USP"] = { speed = 650, gravity = 12 },
        ["Bruno's M4A1"] = { speed = 1000, gravity = 18 },

        ["Salvaged AK47"] = { speed = 800, gravity = 15 },
        ["Salvaged AK74u"] = { speed = 750, gravity = 15 },
        ["Salvaged AK4"] = { speed = 800, gravity = 15 },
        ["Salvaged Sniper"] = { speed = 1100, gravity = 20 },
        ["Salvaged M14"] = { speed = 850, gravity = 18 },
        ["Salvaged SMG"] = { speed = 700, gravity = 12 },
        ["Salvaged Skorpion"] = { speed = 650, gravity = 12 },
        ["Salvaged Python"] = { speed = 750, gravity = 15 },
        ["Salvaged P250"] = { speed = 650, gravity = 12 },
        ["Salvaged Pipe Rifle"] = { speed = 800, gravity = 20 },
        ["Salvaged Pump Action"] = { speed = 550, gravity = 15 },
        ["Salvaged Shotgun"] = { speed = 550, gravity = 15 },
        ["Salvaged Double Barrel"] = { speed = 550, gravity = 15 },

        ["Crossbow"] = { speed = 400, gravity = 35 },
        ["Wooden Bow"] = { speed = 300, gravity = 30 },
        ["Nail Gun"] = { speed = 350, gravity = 20 },
        ["Wooden Spear"] = { speed = 200, gravity = 45 },
        ["Stone Spear"] = { speed = 200, gravity = 45 },
        ["Pumpkin Launcher"] = { speed = 300, gravity = 50 },
        ["Salvaged RPG"] = { speed = 400, gravity = 60 },
        ["Military Grenade Launcher"] = { speed = 350, gravity = 55 },
        ["Salvaged Grenade Launcher"] = { speed = 350, gravity = 55 },
        ["Military AA12"] = { speed = 550, gravity = 15 },
        ["Salvaged Break Action"] = { speed = 550, gravity = 15 },
    }

    local NON_PROJECTILE_ITEMS = {
        ["Hatchet"] = true, ["Stone Hatchet"] = true, ["Pickaxe"] = true, ["Stone Pickaxe"] = true,
        ["Torch"] = true, ["Hammer"] = true, ["Wire Cutters"] = true,
        ["Mining Drill"] = true, ["Chainsaw"] = true, ["Saw Bat"] = true,
        ["Halloween Scythe"] = true, ["Timed Charge"] = true,
    }

    local bullet_tracers = {}

    local RECOIL_GUNS = {
        { name = "Salvaged Pump Action", id = "rc_salvaged_pump_action", id_x = "rc_salvaged_pump_action_x" },
        { name = "Salvaged Skorpion", id = "rc_salvaged_skorpion", id_x = "rc_salvaged_skorpion_x" },
        { name = "Salvaged SMG", id = "rc_salvaged_smg", id_x = "rc_salvaged_smg_x" },
        { name = "Salvaged AK74u", id = "rc_salvaged_ak74u", id_x = "rc_salvaged_ak74u_x" },
        { name = "Salvaged AK47", id = "rc_salvaged_ak47", id_x = "rc_salvaged_ak47_x" },
        { name = "Salvaged AK4", id = "rc_salvaged_ak4", id_x = "rc_salvaged_ak4_x" },
        { name = "Military M4A1", id = "rc_military_m4a1", id_x = "rc_military_m4a1_x" },
        { name = "Military MP7", id = "rc_military_mp7", id_x = "rc_military_mp7_x" },
        { name = "Military PKM", id = "rc_military_pkm", id_x = "rc_military_pkm_x" },
        { name = "Bruno's M4A1", id = "rc_brunos_m4a1", id_x = "rc_brunos_m4a1_x" },
    }

    local RECOIL_GUN_LOOKUP = {}
    for _, gun in ipairs(RECOIL_GUNS) do
        RECOIL_GUN_LOOKUP[gun.name] = { y = gun.id, x = gun.id_x }
    end

    local ARMOR_MAP = {
        ["Armor_153"] = "Cloth Head Wrap",
        ["Armor_115"] = "Cloth Shirt",
        ["Armor_116"] = "Cloth Pants",
        ["Armor_156"] = "Cloth Handwraps",
        ["Armor_117"] = "Cloth Footwraps",
        ["Armor_124"] = "Wooden Chestplate",
        ["Armor_125"] = "Wooden Leggings",
        ["Armor_123"] = "Wooden Helmet",
        ["Armor_145"] = "Salvaged Helmet",
        ["Armor_146"] = "Salvaged Chestplate",
        ["Armor_147"] = "Salvaged Leggings",
        ["Armor_155"] = "Salvaged Gloves",
        ["Armor_148"] = "Military Helmet",
        ["Armor_149"] = "Military Chestplate",
        ["Armor_150"] = "Military Leggings",
        ["Armor_157"] = "Military Gloves",
        ["Armor_271"] = "Altyn Helmet",
        ["Armor_272"] = "Boris Chestplate",
        ["Armor_141"] = "Steel Helmet",
        ["Armor_142"] = "Steel Chestplate",
        ["Armor_143"] = "Steel Leggings",
        ["Armor_158"] = "Leather Gloves",
        ["Armor_113"] = "Shorts",
        ["Armor_59"] = "Hoodie",
        ["Armor_63"] = "Pants",
        ["Armor_60"] = "Hazmat Suit",
        ["Armor_111"] = "Boots",
        ["Armor_121"] = "Boots",
        ["Armor_112"] = "Collared Shirt",
        ["Armor_122"] = "Flannel Jacket",
        ["Armor_114"] = "Tank Top",
        ["Armor_159"] = "Wetsuit",
        ["Armor_154"] = "Baseball Cap",
        ["Armor_152"] = "Balaclava",
        ["Armor_223"] = "Bruno's Helmet",
        ["Armor_222"] = "Bruno's Chestplate",
        ["Armor_298"] = "Bone Armor",
        ["Armor_308"] = "Military Backpack",
        ["Armor_309"] = "Salvaged Backpack"
    }

    local TOGGLE_SETTINGS = {
        "world_enabled", "loot_enabled", "npc_enabled", "base_enabled", "map_enabled",
        "xhair_enabled", "player_esp_enabled", "raid_esp_enabled",
        "mod_detector_enabled", "inventory_enabled",
        "aimbot_players", "aimbot_npcs",
        "fullbright_enabled", "spider_enabled", "slowfall_enabled", "omnisprint_enabled", "noclip_enabled",
        "recoil_enabled", "desync_enabled"
    }

    local game_folders = {
        workspace = nil,
        nodes = nil,
        plants = nil,
        animals = nil,
        drops = nil,
        bases = nil,
        military = nil,
        events = nil,
        last_update = 0
    }

    local MOD_LIST = {
        ["7XVNGFX"] = true, ["acid1234qwem"] = true, ["3ternal_death"] = true,
        ["fordjdj12"] = true, ["Littlemanxovertake"] = true, ["1Newy1"] = true,
        ["imghostoma"] = true, ["Fan_hellrider"] = true, ["No_name83338"] = true,
        ["Mrbaconkol"] = true, ["Chinyro"] = true, ["owner12310"] = true,
        ["LionTooth99999"] = true, ["aidenas2011"] = true, ["gamerofdestroyers"] = true,
        ["YoOHuUuUu"] = true, ["vrandyk1"] = true, ["puferyba"] = true,
        ["gobliniukss"] = true, ["masterdamian"] = true, ["Aqurillxx"] = true,
        ["Lexi34567812"] = true, ["robus02112"] = true, ["Alticity"] = true,
        ["chancerocke"] = true, ["Adamdodo9508"] = true, ["DopeIlI"] = true,
        ["severalracks"] = true, ["B_BEAMO"] = true, ["joax009617"] = true,
        ["gofinek"] = true, ["Rikumah"] = true, ["Lost_Test"] = true,
        ["KittenBagelz"] = true, ["YTGonzo"] = true, ["Warm_Vibes"] = true,
        ["AsianAbrex"] = true, ["ChickenBagelz"] = true, ["neddleduck"] = true,
        ["vc7cX"] = true
    }

    local last_scan_times = {
        world = 0,
        npcs = 0,
        players = 0,
        mods = 0,
        base = 0,
        raids = 0,
        events = 0
    }

local target_set = {}
for _, id in ipairs(user_ids) do
    local s_id = tostring(id)
    target_set[s_id] = true
    target_set[id] = true
end

    local mod_panel_x, mod_panel_y = 16, 400
    local mod_dragging = false
    local mod_drag_off_x, mod_drag_off_y = 0, 0
    local last_lbutton_down = false
    local VK_LBUTTON = 0x01
    local last_aimbot_target = nil

    local noclip_was_active = false

    local function find_first_part(model)
        if not model then return nil end
        local class = model.ClassName
        if class == "Part" or class == "MeshPart" then
            return model
        end
        local children = model:GetChildren()
        for i = 1, #children do
            local found = find_first_part(children[i])
            if found then return found end
        end
        return nil
    end

    local tick = (utility and utility.get_tick_count) or (function() return os.clock() * 1000 end)

    local function get_distance(x1, y1, z1, x2, y2, z2)
        local dx = x1 - (x2 or 0)
        local dy = y1 - (y2 or 0)
        local dz = z1 - (z2 or 0)
        return sqrt(dx * dx + dy * dy + dz * dz)
    end

    local function get_nearest_location(x, y, z)
        local nodes = game.Workspace:FindFirstChild("Nodes")
        if not nodes then return "Unknown" end

        local nearest_name = "Unknown"
        local min_dist = 999999

        local children = nodes:GetChildren()
        for i = 1, #children do
            local node = children[i]
            if node and node:IsA("BasePart") then
                local pos = node.Position
                local d = get_distance(x, y, z, pos.X, pos.Y, pos.Z)
                if d < min_dist then
                    min_dist = d
                    nearest_name = node.Name
                end
            end
        end

        return nearest_name
    end

    local function lerp(a, b, t)
        return a + (b - a) * t
    end

    local function get_config_path(name)
        local filename = name or "Fallen_Config.txt"
        local appdata = os.getenv and os.getenv("LOCALAPPDATA")
        if appdata then
            return appdata .. "\\Project Vector\\Scripts\\" .. filename
        end
        return filename
    end

    local function _isfile(path)
        if isfile then
            local ok, res = pcall(function() return isfile(path) end)
            if ok then return res end
        end
        local f = io.open(path, "r")
        if f then f:close() return true end
        return false
    end

    local function _readfile(path)
        if readfile then
            local ok, res = pcall(function() return readfile(path) end)
            if ok then return res end
        end
        local f = io.open(path, "r")
        if f then
            local content = f:read("*all")
            f:close()
            return content
        end
        return ""
    end

    local function _writefile(path, content)
        if writefile then
            local ok, err = pcall(function() writefile(path, content) end)
            if ok then return true end
        end
        local f = io.open(path, "w")
        if f then
            f:write(content)
            f:close()
            return true
        end
        return false
    end

    local function _delfile(path)
        if delfile then
            pcall(function() delfile(path) end)
            return
        end
        if os.remove then
            pcall(function() os.remove(path) end)
        end
    end

    local function save_config(name)
        local path = get_config_path(name)
        local content = ""

        if _isfile(path) then
            local old_content = _readfile(path)
            local custom_name = old_content:match("config_custom_name=([^\n\r]+)")
            if custom_name then
                content = content .. "config_custom_name=" .. custom_name .. "\n"
            end
        end

        for _, item in ipairs(SAVE_ITEMS) do
            local id = item.id
            local val = menu.get(id)

            if id == "keybind_list_x" or id == "keybind_list_y" or id == "arraylist_x" or id == "arraylist_y" then
                val = settings[id]
            end
            if item.type == "bool" then
                content = content .. string.format("%s=%s\n", id, val and "1" or "0")
            elseif item.type == "int" then
                content = content .. string.format("%s=%d\n", id, val or 0)
            elseif item.type == "float" then
                content = content .. string.format("%s=%.4f\n", id, val or 0)
            elseif item.type == "color" then
                local c = menu.get_color(id)
                if c then
                    content = content .. string.format("%s=%.4f,%.4f,%.4f,%.4f\n", id, c[1], c[2], c[3], c[4])
                end
            elseif item.type == "string" then
                content = content .. string.format("%s=%s\n", id, tostring(val or ""))
            end
            if item.color then
                local c = menu.get_color(id)
                if c then
                    content = content .. string.format("%s_color=%.4f,%.4f,%.4f,%.4f\n", id, c[1], c[2], c[3], c[4])
                end
            end
            if item.key then
                local k = menu.get_key(id)
                content = content .. string.format("%s_key=%d\n", id, k or 0)
            end
        end

        if cached_data.waypoints then
            if cached_data.waypoints["base"] then
                local wp = cached_data.waypoints["base"]
                content = content .. string.format("waypoint_base=%.2f,%.2f,%.2f\n", wp.x, wp.y, wp.z)
            end
            for i = 1, 5 do
                local wp = cached_data.waypoints[i]
                if wp then
                    content = content .. string.format("waypoint%d=%.2f,%.2f,%.2f\n", i, wp.x, wp.y, wp.z)
                end
            end
        end

        local success = _writefile(path, content)

        if success then
            safe_notify("Config saved successfully!")
            print("[Fallen] Config saved to " .. path)
        else
            safe_notify("Failed to save config!", "danger")
            print("[Fallen] Failed to save config: " .. tostring(path))
        end
        return success
    end

    local function load_config(name)
        local path = get_config_path(name)

        local exists = _isfile(path)

        if not exists then
            safe_notify("No saved config found!", "warning")
            return false
        end

        local content = _readfile(path)

        if content == "" then
            safe_notify("Failed to read config!", "danger")
            return false
        end

        cached_data.waypoints = {}

        local data = {}
        for line in content:gmatch("[^\r\n]+") do
            local key, value = line:match("^([^=]+)=(.+)$")
            if key and value then
                if key:match("^waypoint%d+$") then
                    local idx = tonumber(key:match("%d+"))
                    local x, y, z = value:match("([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)")
                    if idx and x and y and z then
                        cached_data.waypoints[idx] = {
                            x = tonumber(x),
                            y = tonumber(y),
                            z = tonumber(z)
                        }
                    end
                elseif key == "waypoint_base" then
                    local x, y, z = value:match("([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)")
                    if x and y and z then
                        cached_data.waypoints["base"] = {
                            x = tonumber(x),
                            y = tonumber(y),
                            z = tonumber(z)
                        }
                    end
                else
                    data[key] = value
                end
            end
        end

        for _, item in ipairs(SAVE_ITEMS) do
            local id = item.id
            if data[id] then
                if item.type == "bool" then
                    menu.set(id, data[id] == "1")
                elseif item.type == "int" then
                    menu.set(id, tonumber(data[id]) or 0)
                elseif item.type == "float" then
                    menu.set(id, tonumber(data[id]) or 0)
                elseif item.type == "color" then
                    local r, g, b, a = data[id]:match("([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)")
                    if r then
                        menu.set_color(id, { tonumber(r), tonumber(g), tonumber(b), tonumber(a) })
                    end
                elseif item.type == "string" then
                    menu.set(id, data[id])
                end
            end
            if item.color and data[id .. "_color"] then
                local r, g, b, a = data[id .. "_color"]:match("([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)")
                if r then
                    menu.set_color(id, { tonumber(r), tonumber(g), tonumber(b), tonumber(a) })
                end
            end
            if item.key and data[id .. "_key"] then
                menu.set_key(id, tonumber(data[id .. "_key"]) or 0)
            end
        end

        if type(cache_settings) == "function" then
            cache_settings()
        end

        safe_notify("Config loaded successfully!")
        print("[Fallen] Config loaded from " .. path)
        return true
    end

    function safe_notify(msg, n_type, bypass_dup)
        if not msg then return end
        local m = tostring(msg)
        local nt = n_type or "info"

        local global_notify = _G.safe_notify
        if global_notify and global_notify ~= safe_notify then
            local ok, err = pcall(function() global_notify(m, nt) end)
            if ok then return end
        end

        if not notifications then notifications = {} end

        if not bypass_dup then
            for _, n in ipairs(notifications) do
                if n.msg == m and (tick() - n.time) < 5000 then
                    return
                end
            end
        end

        local duration = (settings and settings.notify_duration) or 5000

        table.insert(notifications, {
            msg = m,
            time = tick(),
            duration = duration,
            alpha = 0,
            x_offset = 100,
            current_y = 0,
            type = nt
        })

        if #notifications > 8 then
            table.remove(notifications, 1)
        end

        if menu and menu.notify then
            menu.notify(m)
        end

        print(string.format("[FALLEN-NOTIFY - %s] %s", nt:upper(), m))
    end

    local function rgba(r, g, b, a) return { r, g, b, a } end
    local function with_alpha(c, a) return { c[1], c[2], c[3], a } end
    local function point_in_rect(px, py, rx, ry, rw, rh)
        return px >= rx and px <= (rx + rw) and py >= ry and py <= (ry + rh)
    end

    if draw and not draw.window then
        function draw.window(x, y, id, title, items)
            local font_size = settings and settings.esp_text_size or 14
            local title_size = font_size + 2
            local padding = 10
            local line_height = font_size + 4
            local title_height = title_size + 8

            local max_w = 0
            local tw, th = draw.get_text_size(title, title_size)
            max_w = tw

            for i = 1, #items do
                local iw, ih = draw.get_text_size(items[i], font_size)
                if iw > max_w then max_w = iw end
            end

            local w = max_w + (padding * 2)
            local h = title_height + (#items * line_height) + padding

            draw.rect(x, y, w, h, {0.1, 0.1, 0.1, 0.8}, 5)
            draw.rect(x, y, w, title_height, {0.15, 0.15, 0.15, 1}, 5)
            draw.text(x + padding, y + (title_height - th) / 2, title, {1, 1, 1, 1}, title_size)

            for i = 1, #items do
                draw.text(x + padding, y + title_height + ((i - 1) * line_height) + (padding / 2), items[i], {0.9, 0.9, 0.9, 1}, font_size)
            end
        end
    end

    local function get_screen_size()
        local w, h = 0, 0
        if utility and type(utility.get_screen_size) == "function" then
            w, h = utility.get_screen_size()
        elseif input and type(input.get_screen_size) == "function" then
            w, h = input.get_screen_size()
        elseif input and type(input.get_screen_center) == "function" then
            local cx, cy = input.get_screen_center()
            w, h = cx * 2, cy * 2
        elseif draw and type(draw.get_screen_size) == "function" then
            w, h = draw.get_screen_size()
        end
        return w, h
    end

    local function get_screen_center()
        local w, h = get_screen_size()
        return w/2, h/2
    end

    local function get_key_name(id)
        return KEY_NAMES[id] or tostring(id)
    end

    local function handle_keybind_toggles()
        if not input or not input.is_key_down then return end

        for i = 1, #TOGGLE_SETTINGS do
            local id = TOGGLE_SETTINGS[i]
            local key = menu.get_key(id)

            if key and key > 0 then
                local can_toggle = true
                if id == "aimbot_players" then
                    can_toggle = (menu.get("aimbot_player_mode") == 0)
                elseif id == "aimbot_npcs" then
                    can_toggle = (menu.get("aimbot_npc_mode") == 0)
                elseif id == "spider_enabled" then
                    can_toggle = (menu.get("spider_mode") == 0)
                elseif id == "slowfall_enabled" then
                    can_toggle = (menu.get("slowfall_mode") == 0)
                elseif id == "omnisprint_enabled" then
                    can_toggle = (menu.get("omnisprint_mode") == 0)
                end

                local is_down = input.is_key_down(key)
                if can_toggle then
                    if is_down and not last_key_states[id] then
                        local current = menu.get(id)
                        menu.set(id, not current)
                        safe_notify(id:gsub("_", " "):upper() .. ": " .. (not current and "ON" or "OFF"))
                        if id == "spider_enabled" then
                            spider_toggle_state = not current
                        elseif id == "slowfall_enabled" then
                            slowfall_toggle_state = not current
                        end
                    end
                end
                last_key_states[id] = is_down
            end
        end
    end

    local function refresh_game_folders()
        local now = tick()
        if game_folders.workspace and (now - game_folders.last_update) < 250 then
            return true
        end
        game_folders.last_update = now
        local ws = game:GetService("Workspace") or game.Workspace or workspace
        if not ws then return false end
        game_folders.workspace = ws
        local children = ws:GetChildren()
        for i = 1, #children do
            local child = children[i]
            local name = child.Name
            if name == "Nodes" then game_folders.nodes = child
            elseif name == "Plants" then game_folders.plants = child
            elseif name == "Animals" then game_folders.animals = child
            elseif name == "Drops" then game_folders.drops = child
            elseif name == "Bases" then game_folders.bases = child
            elseif name == "Military" then game_folders.military = child
            elseif name == "Events" then game_folders.events = child
            elseif name == "Vegetation" then game_folders.vegetation = child
            end
        end
        return true
    end

    local function update_camera()
        local pos = camera.get_position()
        if pos then
            cached_data.camera_x = pos.X
            cached_data.camera_y = pos.Y
            cached_data.camera_z = pos.Z
        end

        if camera.get_angles then
            local a = camera.get_angles()
            if a then
                cached_data.camera_yaw = a.Y or a.y or 0
                cached_data.camera_pitch = a.X or a.x or 0
            end
        elseif utility and utility.get_camera_angles then
            local p, y, r = utility.get_camera_angles()
            cached_data.camera_yaw = y or p or 0
            cached_data.camera_pitch = p or 0
        end
    end

    local function hsv_to_rgb(h, s, v)
        local r, g, b
        local i = math.floor(h * 6)
        local f = h * 6 - i
        local p = v * (1 - s)
        local q = v * (1 - f * s)
        local t = v * (1 - (1 - f) * s)
        i = i % 6
        if i == 0 then r, g, b = v, t, p
        elseif i == 1 then r, g, b = q, v, p
        elseif i == 2 then r, g, b = p, v, t
        elseif i == 3 then r, g, b = p, q, v
        elseif i == 4 then r, g, b = t, p, v
        elseif i == 5 then r, g, b = v, p, q
        end
        return r, g, b
    end

    local function lerp_color(c1, c2, t)
        return {
            c1[1] + (c2[1] - c1[1]) * t,
            c1[2] + (c2[2] - c1[2]) * t,
            c1[3] + (c2[3] - c1[3]) * t,
            (c1[4] or 1) + ((c2[4] or 1) - (c1[4] or 1)) * t
        }
    end

    local function get_gradient_t(anim_mode, speed, base_t)
        local time = (draw and draw.get_time and draw.get_time()) or os.clock()
        if anim_mode == 0 then
            return base_t
        elseif anim_mode == 1 then
            local wave = math.sin(time * speed * math.pi) * 0.5 + 0.5
            return wave
        elseif anim_mode == 2 then
            return (time * speed * 0.5) % 1.0
        elseif anim_mode == 3 then
            local saw = (time * speed * 0.5) % 2.0
            return saw <= 1.0 and saw or (2.0 - saw)
        end
        return base_t
    end

    local function draw_gradient_circle(cx, cy, radius, c1, c2, anim_mode, anim_speed, segments, thickness)
        segments = segments or 64
        thickness = thickness or 1
        local pi2 = math.pi * 2
        for i = 0, segments - 1 do
            local t1 = i / segments
            local t2 = (i + 1) / segments
            local a1 = t1 * pi2
            local a2 = t2 * pi2
            local x1 = cx + math.cos(a1) * radius
            local y1 = cy + math.sin(a1) * radius
            local x2 = cx + math.cos(a2) * radius
            local y2 = cy + math.sin(a2) * radius
            local gt = get_gradient_t(anim_mode, anim_speed, t1)
            local color = lerp_color(c1, c2, gt)
            draw.line(x1, y1, x2, y2, color, thickness)
        end
    end

    local function get_gradient_line_color(c1, c2, anim_mode, anim_speed, t)
        local gt = get_gradient_t(anim_mode, anim_speed, t)
        return lerp_color(c1, c2, gt)
    end

    local function draw_offscreen_arrow(target_pos, color, radius, size, pulse, show_distance, distance, speed, rainbow, stacking)
        local scx, scy = get_screen_center()
        if scx == 0 or scy == 0 then return end
        local sw, sh = scx * 2, scy * 2

        local tx, ty, vis = utility.WorldToScreen(target_pos.X, target_pos.Y, target_pos.Z)

        local margin = 30
        local is_on_screen = vis and tx > -margin and tx < sw + margin and ty > -margin and ty < sh + margin

        if is_on_screen then return end

        local dx, dy, angle
        if not vis then
            local cam_x, cam_y, cam_z = cached_data.camera_x, cached_data.camera_y, cached_data.camera_z
            local wdx = target_pos.X - cam_x
            local wdz = target_pos.Z - cam_z

            local yaw_deg = cached_data.camera_yaw or 0
            local yaw = math.rad(yaw_deg)

            local cos_y = math.cos(-yaw - math.pi/2)
            local sin_y = math.sin(-yaw - math.pi/2)

            local rot_x = wdx * cos_y - wdz * sin_y
            local rot_y = wdx * sin_y + wdz * cos_y

            angle = math.atan2(rot_y, rot_x)
        else
            dx, dy = tx - scx, ty - scy
            angle = math.atan2(dy, dx)
        end

        local final_radius = radius
        if stacking then
            local now_ms = tick()
            if math.abs(now_ms - last_frame_time) > 1 then
                offscreen_slots = {}
                last_frame_time = now_ms
            end

            local sector = math.floor(math.deg(angle) / 20)
            local slot = offscreen_slots[sector] or 0
            final_radius = radius + (slot * (size * 1.2))
            offscreen_slots[sector] = slot + 1
        end

        local fade = 1.0
        if vis then
            local dist_from_center = math.sqrt((tx-scx)^2 + (ty-scy)^2)
            local screen_radius = math.sqrt(scx*scx + scy*scy)
            fade = math.min(1.0, (dist_from_center - screen_radius * 0.7) / (screen_radius * 0.3))
        end
        fade = math.max(0.2, fade)

        local now = tick() / 1000
        local final_speed = (speed or 8) * 0.5

        local r, g, b, a = color[1], color[2], color[3], color[4] * fade
        if rainbow then
            local hue = (now * 0.3) % 1.0
            local rr, gg, bb = hsv_to_rgb(hue, 0.7, 1.0)
            r, g, b = rr, gg, bb
        end

        local pulse_val = 1.0
        local pulse_radius = 0
        if pulse and final_speed > 0 then
            local wave = math.sin(now * final_speed)
            pulse_val = 1.0 + wave * 0.1
            pulse_radius = wave * 5
            a = a * (0.8 + wave * 0.2)
        end

        if a <= 0 then return end

        final_radius = final_radius + pulse_radius
        local final_size = size * pulse_val

        local cos_a = math.cos(angle)
        local sin_a = math.sin(angle)

        local cx = scx + cos_a * final_radius
        local cy = scy + sin_a * final_radius

        local p1x = cx + cos_a * (final_size * 1.2)
        local p1y = cy + sin_a * (final_size * 1.2)
        local side_angle = math.rad(140)
        local p2x = cx + math.cos(angle + side_angle) * (final_size * 0.8)
        local p2y = cy + math.sin(angle + side_angle) * (final_size * 0.8)
        local p3x = cx + math.cos(angle - side_angle) * (final_size * 0.8)
        local p3y = cy + math.sin(angle - side_angle) * (final_size * 0.8)
        local p4x = cx + cos_a * (final_size * 0.2)
        local p4y = cy + sin_a * (final_size * 0.2)

        for i = 1, 8 do
            local step = i / 8
            local layer_a = a * (0.15 * step)
            local lx2 = p2x + (p1x - p2x) * (1 - step)
            local ly2 = p2y + (p1y - p2y) * (1 - step)
            local lx3 = p3x + (p1x - p3x) * (1 - step)
            local ly3 = p3y + (p1y - p3y) * (1 - step)
            draw.line(p4x, p4y, lx2, ly2, {r, g, b, layer_a}, 1)
            draw.line(p4x, p4y, lx3, ly3, {r, g, b, layer_a}, 1)
            draw.line(lx2, ly2, lx3, ly3, {r, g, b, layer_a}, 1)
        end

        draw.line(p1x, p1y, p2x, p2y, {r, g, b, a}, 3)
        draw.line(p1x, p1y, p3x, p3y, {r, g, b, a}, 3)

        draw.line(p2x, p2y, p4x, p4y, {r, g, b, a * 0.6}, 2)
        draw.line(p3x, p3y, p4x, p4y, {r, g, b, a * 0.6}, 2)

        if draw.circle_filled then
            draw.circle_filled(p1x, p1y, 3, {1, 1, 1, a * 0.5})
        end

        if show_distance and distance then
            local dist_text = math.floor(distance) .. "m"
            local font_size = settings.esp_text_size or 11
            local tw = draw.get_text_size(dist_text, font_size)
            local tx_pos = scx + cos_a * (final_radius + final_size + 20)
            local ty_pos = scy + sin_a * (final_radius + final_size + 20)

            if draw.rect_filled then
                draw.rect_filled(tx_pos - tw/2 - 3, ty_pos - font_size/2 - 2, tw + 6, font_size + 4, {0, 0, 0, a * 0.6})
            end
            draw.text(tx_pos - tw/2, ty_pos - font_size/2, dist_text, {1, 1, 1, a}, font_size)
        end
    end

    local function safe_rect_filled(x, y, w, h, color)
        if draw.rect_filled then
            draw.rect_filled(x, y, w, h, color)
        elseif draw.filled_rect then
            draw.filled_rect(x, y, w, h, color)
        elseif draw.box_filled then
            draw.box_filled(x, y, w, h, color)
        elseif draw.box then
            draw.box(x, y, w, h, color, 0)
        end
    end

    local function draw_gradient_rect(x, y, w, h, color1, color2, enabled2, rotation, force_manual, opacity)
        opacity = opacity or 1

        local c1 = {color1[1], color1[2], color1[3], color1[4] * opacity}
        local c2 = {color2[1], color2[2], color2[3], color2[4] * opacity}

        if not enabled2 then
            safe_rect_filled(x, y, w, h, c1)
            return
        end

        rotation = (rotation or 0) % 360

        if not force_manual then
            local is_horizontal = (rotation > 45 and rotation <= 135) or (rotation > 225 and rotation <= 315)
            if draw.gradient then
                draw.gradient(x, y, w, h, c1, c2, is_horizontal and 1 or 0)
                return
            elseif draw.gradient_rect then
                draw.gradient_rect(x, y, w, h, c1, c2, not is_horizontal)
                return
            elseif draw.rect_filled_gradient then
                draw.rect_filled_gradient(x, y, w, h, c1, c2, is_horizontal)
                return
            end
        end

        local rad = math.rad(rotation)
        local cos_a = math.cos(rad)
        local sin_a = math.sin(rad)

        local is_mostly_horizontal = math.abs(cos_a) > math.abs(sin_a)

        local x1, y1 = math.floor(x), math.floor(y)
        local x2, y2 = math.ceil(x + w), math.ceil(y + h)
        local iw, ih = x2 - x1, y2 - y1

        if iw <= 0 or ih <= 0 then return end

        local half_opacity = opacity * 0.55
        local c1_h = {color1[1], color1[2], color1[3], color1[4] * half_opacity}
        local c2_h = {color2[1], color2[2], color2[3], color2[4] * half_opacity}

        if is_mostly_horizontal then
            for i = 0, iw do
                local curr_x = x1 + i
                local t_raw = ((curr_x + 0.5) - (x1 + iw/2)) * cos_a / (iw/2)
                local t = math.max(0, math.min(1, (t_raw + 1) / 2))

                local r = c1_h[1] + (c2_h[1] - c1_h[1]) * t
                local g = c1_h[2] + (c2_h[2] - c1_h[2]) * t
                local b = c1_h[3] + (c2_h[3] - c1_h[3]) * t
                local a = c1_h[4] + (c2_h[4] - c1_h[4]) * t

                safe_rect_filled(curr_x, y1, 2, ih, {r, g, b, a})
            end
        else
            for i = 0, ih do
                local curr_y = y1 + i
                local t_raw = ((curr_y + 0.5) - (y1 + ih/2)) * sin_a / (ih/2)
                local t = math.max(0, math.min(1, (t_raw + 1) / 2))

                local r = c1_h[1] + (c2_h[1] - c1_h[1]) * t
                local g = c1_h[2] + (c2_h[2] - c1_h[2]) * t
                local b = c1_h[3] + (c2_h[3] - c1_h[3]) * t
                local a = c1_h[4] + (c2_h[4] - c1_h[4]) * t

                safe_rect_filled(x1, curr_y, iw, 2, {r, g, b, a})
            end
        end
    end

    function draw_notifications()
        if not draw or not input then return end
        local now = tick()
        local screen_w, screen_h = get_screen_size()

        local font_size = settings and settings.esp_text_size or 14
        local width_scale = 1.0
        local x_pos_val = 20
        local y_pos_val = 20

        local padding = 15 * (font_size / 14)
        local spacing = 10 * (font_size / 14)
        local target_y_start = y_pos_val
        local current_target_y = target_y_start

        for i = #notifications, 1, -1 do
            local n = notifications[i]
            local elapsed = now - n.time

            if elapsed > n.duration then
                table.remove(notifications, i)
            else
                local fade_time = 400
                local slide_speed = 0.15

                local target_alpha = 1
                if elapsed < fade_time then
                    target_alpha = elapsed / fade_time
                elseif elapsed > n.duration - fade_time then
                    target_alpha = (n.duration - elapsed) / fade_time
                end
                n.alpha = lerp(n.alpha or 0, target_alpha, 0.2)

                local target_x_off = 0
                if elapsed > n.duration - fade_time then
                    target_x_off = 100
                end
                n.x_offset = lerp(n.x_offset or 100, target_x_off, slide_speed)

                if n.current_y == 0 then n.current_y = current_target_y end
                n.current_y = lerp(n.current_y, current_target_y, 0.2)

                local icon = "[!]"
                local accent_color = {0.1, 0.6, 1, 1}

                if n.type == "success" then
                    icon = "[+]"
                    accent_color = {0.2, 0.8, 0.2, 1}
                elseif n.type == "warning" then
                    icon = "[!]"
                    accent_color = {1, 0.8, 0.2, 1}
                elseif n.type == "danger" then
                    icon = "[X]"
                    accent_color = {1, 0.2, 0.2, 1}
                end

                local display_text = string.format("%s %s", icon, n.msg)
                local text_w, text_h = draw.get_text_size(display_text, font_size)
                local rect_w = (text_w + (padding * 2)) * width_scale
                local rect_h = text_h + (padding * 1.2)

                local x = screen_w - rect_w - x_pos_val + n.x_offset
                local y = n.current_y

                local a = n.alpha

                safe_rect_filled(x + 2, y + 2, rect_w, rect_h, {0, 0, 0, 0.4 * a})

                safe_rect_filled(x, y, rect_w, rect_h, {0.05, 0.05, 0.05, 0.85 * a})

                safe_rect_filled(x, y, 3, rect_h, {accent_color[1], accent_color[2], accent_color[3], 1 * a})

                if draw.rect then
                    draw.rect(x, y, rect_w, rect_h, {accent_color[1], accent_color[2], accent_color[3], 0.3 * a})
                end

                local icon_w, _ = draw.get_text_size(icon .. " ", font_size)
                draw.text(x + padding, y + (padding * 0.6), icon, {accent_color[1], accent_color[2], accent_color[3], 1 * a}, font_size)
                draw.text(x + padding + icon_w, y + (padding * 0.6), n.msg, {1, 1, 1, 1 * a}, font_size)

                current_target_y = current_target_y + rect_h + spacing
            end
        end
    end

    local function scan_world()
        if not settings.world_enabled and not settings.map_enabled then
            cached_data.world = {}
            return
        end
        local result = {}
        if game_folders.nodes then
            local children = nil
            pcall(function() children = game_folders.nodes:GetChildren() end)
            if children then
                for i = 1, #children do
                    local model = children[i]
                    if not model then goto continue_node end

                    local name = nil
                    pcall(function() name = model.Name end)
                    if not name then goto continue_node end

                    local info = NODE_MAP[name]
                    if info and (settings[info.key] or settings.map_enabled) then
                        local main = nil
                        pcall(function() main = model.Main end)
                        if main then
                            local pos = nil
                            pcall(function() pos = main.Position end)
                            if pos then
                                local px, py, pz = 0, 0, 0
                                local ok = pcall(function() px, py, pz = pos.X, pos.Y, pos.Z end)
                                if ok then
                                    result[#result + 1] = {
                                        name = info.display,
                                        x = px, y = py, z = pz,
                                        color_key = info.key
                                    }
                                end
                            end
                        end
                    end
                    ::continue_node::
                end
            end
        end
        if game_folders.plants then
            local children = nil
            pcall(function() children = game_folders.plants:GetChildren() end)
            if children then
                for i = 1, #children do
                    local model = children[i]
                    if not model then goto continue_plant end

                    local name = nil
                    pcall(function() name = model.Name end)
                    if not name then goto continue_plant end

                    local info = PLANT_MAP[name]
                    if info and (settings[info.key] or settings.map_enabled) then
                        local main = nil
                        pcall(function() main = model.Main end)
                        if main then
                            local pos = nil
                            pcall(function() pos = main.Position end)
                            if pos then
                                local px, py, pz = 0, 0, 0
                                local ok = pcall(function() px, py, pz = pos.X, pos.Y, pos.Z end)
                                if ok then
                                    result[#result + 1] = {
                                        name = info.display,
                                        x = px, y = py, z = pz,
                                        color_key = info.key
                                    }
                                end
                            end
                        end
                    end
                    ::continue_plant::
                end
            end
        end
        if game_folders.animals then
            local children = nil
            pcall(function() children = game_folders.animals:GetChildren() end)
            if children then
                for i = 1, #children do
                    local model = children[i]
                    if not model then goto continue_animal end

                    local name = nil
                    pcall(function() name = model.Name end)
                    if not name then goto continue_animal end

                    local info = ANIMAL_MAP[name]
                    if info and (settings[info.key] or settings.map_enabled) then
                        local pos = nil
                        local root = nil
                        pcall(function() root = model:FindFirstChild("HumanoidRootPart") end)
                        if root then
                            pcall(function() pos = root.Position end)
                        end
                        if not pos then
                            local part = find_first_part(model)
                            if part then pcall(function() pos = part.Position end) end
                        end
                        if pos then
                            local px, py, pz = 0, 0, 0
                            local ok = pcall(function() px, py, pz = pos.X, pos.Y, pos.Z end)
                            if ok then
                                result[#result + 1] = {
                                    name = info.display,
                                    x = px, y = py, z = pz,
                                    color_key = info.key
                                }
                            end
                        end
                    end
                    ::continue_animal::
                end
            end
        end
        if game_folders.drops and (settings.loot_enabled or settings.map_enabled) then
            local children = nil
            pcall(function() children = game_folders.drops:GetChildren() end)
            if children then
                for i = 1, #children do
                    local item = children[i]
                    if not item then goto continue_drop end

                    local name = nil
                    pcall(function() name = item.Name end)
                    if name and name ~= "" then
                        local loot_key = LOOT_MAP[name]
                        if not loot_key and (not settings.dropped_item and not settings.map_enabled) then goto continue_drop end

                        local pos = nil
                        pcall(function() pos = item.Position end)
                        if not pos then
                            local main = item:FindFirstChild("Main")
                            if main then
                                pos = main.Position
                            else
                                local part = find_first_part(item)
                                if part then pos = part.Position end
                            end
                        end
                        if pos then
                            result[#result + 1] = {
                                name = name,
                                x = pos.X, y = pos.Y, z = pos.Z,
                                color_key = loot_key or "dropped_item"
                            }
                        end
                    end
                    ::continue_drop::
                end
            end
        end
        if game_folders.vegetation and (settings.loot_enabled or settings.map_enabled) then
            local children = nil
            pcall(function() children = game_folders.vegetation:GetChildren() end)
            if children then
                for i = 1, #children do
                    local model = children[i]
                    if not model then goto continue_veg end

                    local name = model.Name
                    local loot_key = LOOT_MAP[name]
                    if loot_key and (settings[loot_key] or settings.map_enabled) then
                        local main = model:FindFirstChild("Main") or find_first_part(model)
                        local pos = main and main.Position or model:GetPivot().Position

                        if pos then
                            result[#result + 1] = {
                                name = name,
                                x = pos.X, y = pos.Y, z = pos.Z,
                                color_key = loot_key
                            }
                        end
                    end
                    ::continue_veg::
                end
            end
        end
        if game_folders.military and (settings.loot_enabled or settings.map_enabled) then
            local children = nil
            pcall(function() children = game_folders.military:GetChildren() end)
            if children then
                for i = 1, #children do
                    local model = children[i]
                    if not model then goto continue_mil end

                    local name = model.Name
                    local loot_key = LOOT_MAP[name]
                    if loot_key and (settings[loot_key] or settings.map_enabled) then
                        local main = model:FindFirstChild("Main") or find_first_part(model)
                        local pos = main and main.Position or model:GetPivot().Position

                        if pos then
                            result[#result + 1] = {
                                name = name,
                                x = pos.X, y = pos.Y, z = pos.Z,
                                color_key = loot_key
                            }
                        end
                    end
                    ::continue_mil::
                end
            end
        end
        if game_folders.events and (settings.loot_enabled or settings.map_enabled) then
            local children = nil
            pcall(function() children = game_folders.events:GetChildren() end)
            if children then
                for v = 1, #children do
                    local model = children[v]
                    if not model then goto continue_evt end

                    local name = model.Name
                    local loot_key = LOOT_MAP[name]
                    if loot_key and (settings[loot_key] or settings.map_enabled) then
                        local main = model:FindFirstChild("Main") or find_first_part(model)
                        local pos = main and main.Position or model:GetPivot().Position

                        if pos then
                            result[#result + 1] = {
                                name = name,
                                x = pos.X, y = pos.Y, z = pos.Z,
                                color_key = loot_key
                            }
                        end
                    end
                    ::continue_evt::
                end
            end
        end
        cached_data.world = result
    end

    local function scan_loot()
        if not settings.loot_enabled and not settings.map_enabled then
            cached_data.loot = {}
            return
        end
        if not game_folders.bases then
            cached_data.loot = {}
            return
        end
        local loners = game_folders.bases.Loners
        if not loners then
            cached_data.loot = {}
            return
        end
        local result = {}
        local loners_children = loners:GetChildren()

        local function process_model(model, base_name, loot_key)
            if not model:IsA("Model") then return end

            local main = model:FindFirstChild("Main")
            if not main then
                local inner = model:FindFirstChild(base_name)
                if inner then
                    main = inner:FindFirstChild("Main") or find_first_part(inner)
                end
            end
            if not main then
                main = find_first_part(model)
            end

            local pos = nil
            if main and main:IsA("BasePart") then
                pos = main.Position
            else
                pcall(function() pos = model:GetPivot().Position end)
            end

            if not pos then return end

            local display_name = base_name
            if base_name == "Sleeper" then
                local label = model:FindFirstDescendant("Label")
                if label and label:IsA("TextLabel") then
                    local text = label.Text
                    if text and text ~= "" then
                        display_name = text .. " (Sleeper)"
                    end
                end
            elseif base_name == "Timed Crate" then
                local text_label = model:FindFirstDescendant("TextLabel")
                if text_label and text_label:IsA("TextLabel") then
                    local text = text_label.Text
                    if text and text ~= "" then
                        display_name = base_name .. " (" .. text .. ")"
                    end
                end
            end

            result[#result + 1] = {
                name = display_name,
                x = pos.X, y = pos.Y, z = pos.Z,
                color_key = loot_key
            }
        end

        for i = 1, #loners_children do
            local child = loners_children[i]
            local name = child.Name
            if not name or name == "" then goto continue_child end

            local loot_key = LOOT_MAP[name]
            if loot_key and (settings[loot_key] or settings.map_enabled) then
                if child:IsA("Model") then
                    process_model(child, name, loot_key)
                else
                    local sub_children = child:GetChildren()
                    for j = 1, #sub_children do
                        process_model(sub_children[j], name, loot_key)
                    end
                end
            end
            ::continue_child::
        end
        cached_data.loot = result
    end

    local function scan_npcs()
        if not settings.npc_enabled and not settings.hit_notifier and not settings.map_enabled then
            cached_data.npcs = {}
            return
        end
        if not game_folders.military then
            cached_data.npcs = {}
            return
        end
        local result = {}
        local military_children = nil
        pcall(function() military_children = game_folders.military:GetChildren() end)
        if not military_children then
            cached_data.npcs = {}
            return
        end

        for i = 1, #military_children do
            local monument = military_children[i]
            if not monument then goto continue_monument end

            local monument_children = nil
            pcall(function() monument_children = monument:GetChildren() end)
            if not monument_children then goto continue_monument end

            for j = 1, #monument_children do
                local npc = monument_children[j]
                if not npc then goto continue_npc end

                local npc_name = nil
                pcall(function() npc_name = npc.Name end)
                if not npc_name or not NPC_NAMES[npc_name] then goto continue_npc end

                local humanoid = npc:FindFirstChildOfClass("Humanoid")
                if not humanoid then goto continue_npc end

                local health = nil
                pcall(function() health = humanoid.Health end)
                if not health or health <= 0 then goto continue_npc end

                local head = npc:FindFirstChild("Head")
                if not head then goto continue_npc end

                local parts = {}
                local npc_children = nil
                pcall(function() npc_children = npc:GetChildren() end)
                if npc_children then
                    for k = 1, #npc_children do
                        local part = npc_children[k]
                        if part and part.ClassName == "MeshPart" and BODY_PARTS[part.Name] then
                            local size = nil
                            pcall(function() size = part.Size end)
                            if size then
                                local sx, sy, sz = 0, 0, 0
                                local ok = pcall(function() sx, sy, sz = size.X, size.Y, size.Z end)
                                if ok then
                                    parts[part.Name] = {
                                        part = part,
                                        hx = sx * 0.5,
                                        hy = sy * 0.5,
                                        hz = sz * 0.5
                                    }
                                end
                            end
                        end
                    end
                end
                local cam_x = cached_data.camera_x
                local cam_y = cached_data.camera_y
                local cam_z = cached_data.camera_z
                local dist = get_distance(head.Position.X, head.Position.Y, head.Position.Z, cam_x, cam_y, cam_z)

                result[#result + 1] = {
                    name = npc_name,
                    humanoid = humanoid,
                    head = head,
                    parts = parts,
                    dist = dist,
                    obj = npc,
                    is_npc = true,
                    is_soldier = (npc_name == "Soldier")
                }
                ::continue_npc::
            end
            ::continue_monument::
        end
        cached_data.npcs = result
    end

    local function scan_btr()
        if not settings.btr then
            if not settings.hit_notifier and not settings.map_enabled then
                cached_data.btr = {}
                return
            end
        end
        if not game_folders.events then
            cached_data.btr = {}
            return
        end
        local btr = game_folders.events.BTR
        if not btr then
            cached_data.btr = {}
            return
        end
        local result = {}
        local humanoid = nil
        pcall(function() humanoid = btr:FindFirstChildOfClass("Humanoid") end)
        local root = nil
        pcall(function() root = btr:FindFirstChild("HumanoidRootPart") end)
        if humanoid and root then
            local health = nil
            local max_health = nil
            pcall(function() health = btr:GetAttribute("Health") end)
            pcall(function() max_health = btr:GetAttribute("MaxHealth") end)
            if not health then
                pcall(function() health = humanoid.Health end)
            end
            if not max_health then
                pcall(function() max_health = humanoid.MaxHealth end)
            end
            local destroyed = false
            pcall(function() destroyed = btr:GetAttribute("Destroyed") end)
            if health and health > 0 and not destroyed then
                local cam_x = cached_data.camera_x
                local cam_y = cached_data.camera_y
                local cam_z = cached_data.camera_z
                local dist = get_distance(root.Position.X, root.Position.Y, root.Position.Z, cam_x, cam_y, cam_z)

                local parts = {}
                parts["HumanoidRootPart"] = {
                    part = root,
                    hx = root.Size.X * 0.5,
                    hy = root.Size.Y * 0.5,
                    hz = root.Size.Z * 0.5
                }
                result[#result + 1] = {
                    name = "BTR",
                    humanoid = humanoid,
                    root = root,
                    parts = parts,
                    dist = dist,
                    obj = btr,
                    health = health,
                    max_health = max_health or 100
                }
            end
        end
        cached_data.btr = result
    end

    local function process_base_children(container, parts, type_name)
        if not container then return end
        local function add_part(p)
            if not p then return end
            local size, pos, rv, uv, lv = nil, nil, nil, nil, nil
            local ok_data = pcall(function()
                size = p.Size
                pos = p.Position
                rv = p.RightVector
                uv = p.UpVector
                lv = p.LookVector
            end)

            if ok_data and size and pos and rv and uv and lv then
                parts[#parts + 1] = {
                    x = pos.X, y = pos.Y, z = pos.Z,
                    hx = size.X * 0.5,
                    hy = size.Y * 0.5,
                    hz = size.Z * 0.5,
                    rx = rv.X, ry = rv.Y, rz = rv.Z,
                    ux = uv.X, uy = uv.Y, uz = uv.Z,
                    lx = lv.X, ly = lv.Y, lz = lv.Z
                }
            end
        end

        local container_class = ""
        pcall(function() container_class = container.ClassName end)

        if container:IsA("Model") then

            local c_name = ""
            pcall(function() c_name = container.Name end)

            if BASE_MAP[c_name] then
                local main = container:FindFirstChild("Main") or container:FindFirstChild("PrimaryPart") or find_first_part(container)
                if main then
                    add_part(main)
                    return
                end
            end
        elseif container:IsA("BasePart") then
            local c_name = ""
            pcall(function() c_name = container.Name end)
            if BASE_MAP[c_name] then
                add_part(container)
                return
            end
        end

        local ok, children = pcall(function() return container:GetChildren() end)
        if not ok or not children then return end

        for i = 1, #children do
            local child = children[i]
            if not child then goto next_child end

            local child_name = ""
            pcall(function() child_name = child.Name end)

            if child:IsA("Model") then
                local main = child:FindFirstChild("Main") or child:FindFirstChild("PrimaryPart") or find_first_part(child)
                if main then add_part(main) end
            elseif child:IsA("BasePart") then
                add_part(child)
            end
            ::next_child::
        end
    end

    local function scan_base()
        if not settings.base_enabled and not settings.map_enabled then
            cached_data.base = {}
            return
        end

        if not refresh_game_folders() or not game_folders.bases then
            cached_data.base = {}
            return
        end

        local result = {}
        local bases_children = nil
        pcall(function() bases_children = game_folders.bases:GetChildren() end)

        if not bases_children then
            cached_data.base = {}
            return
        end

        for j = 1, #bases_children do
            local bases_child = bases_children[j]
            if not bases_child or bases_child.Name == "Loners" then goto continue_bases end

            local ok3, base_children = pcall(function() return bases_child:GetChildren() end)
            if not ok3 or not base_children then goto continue_bases end

            local items_to_process = {}
            local bases_child_name = nil
            pcall(function() bases_child_name = bases_child.Name end)

            if bases_child_name and BASE_MAP[bases_child_name] then

                table.insert(items_to_process, bases_child)
            else

                for k = 1, #base_children do
                    table.insert(items_to_process, base_children[k])
                end
            end

            for k = 1, #items_to_process do
                local type_folder = items_to_process[k]
                if not type_folder then goto continue_type end

                local type_name = nil
                pcall(function() type_name = type_folder.Name end)
                if not type_name or type_name == "" then goto continue_type end

                local base_key = BASE_MAP[type_name]
                if not base_key or (not settings[base_key] and not settings.map_enabled) then goto continue_type end

                local parts = {}

                if type_name == "Sleeping Bag" then
                    local sleeping_bag_model = type_folder:FindFirstChild("SleepingBag") or type_folder:FindFirstChild("Sleeping_Bag")
                    if not sleeping_bag_model then
                        local children = nil
                        pcall(function() children = type_folder:GetChildren() end)
                        if children then
                            for _, child in ipairs(children) do
                                if child.ClassName == "Model" then
                                    sleeping_bag_model = child
                                    break
                                end
                            end
                        end
                    end

                    if sleeping_bag_model then
                        if settings.filter_own_bags then
                            local lp = game.LocalPlayer
                            if lp then
                                local is_own = false
                                pcall(function()
                                    if sleeping_bag_model.OwnerAddress == lp.Address then is_own = true end
                                    if not is_own and sleeping_bag_model:FindFirstChild("OwnerID") then
                                        local oid = sleeping_bag_model.OwnerID
                                        if oid == lp.UserId or oid == lp.Address then is_own = true end
                                    end
                                end)
                                if is_own then goto continue_type end
                            end
                        end

                        local main_part = sleeping_bag_model:FindFirstChild("Main")
                        if not main_part then
                            local children = nil
                            pcall(function() children = sleeping_bag_model:GetChildren() end)
                            if children then
                                for _, child in ipairs(children) do
                                    if child.ClassName == "MeshPart" or child.ClassName == "Part" then
                                        main_part = child
                                        break
                                    end
                                end
                            end
                        end

                        if main_part then
                            local size, pos, rv, uv, lv = nil, nil, nil, nil, nil
                            pcall(function()
                                size = main_part.Size
                                pos = main_part.Position
                                rv = main_part.RightVector
                                uv = main_part.UpVector
                                lv = main_part.LookVector
                            end)

                            if size and pos and rv and uv and lv then
                                parts[#parts + 1] = {
                                    x = pos.X, y = pos.Y, z = pos.Z,
                                    hx = size.X * 0.5,
                                    hy = size.Y * 0.5,
                                    hz = size.Z * 0.5,
                                    rx = rv.X, ry = rv.Y, rz = rv.Z,
                                    ux = uv.X, uy = uv.Y, uz = uv.Z,
                                    lx = lv.X, ly = lv.Y, lz = lv.Z
                                }
                            end
                        end
                    end
                else
                    pcall(function() process_base_children(type_folder, parts, type_name) end)
                end

                if #parts > 0 then
                    result[#result + 1] = {
                        name = type_name,
                        parts = parts,
                        color_key = base_key
                    }
                end

                ::continue_type::
            end
            ::continue_bases::
        end

        cached_data.base = result

        local turrets = {}
        for i = 1, #result do
            local base = result[i]

            if base.color_key == "auto_turret" and #base.parts > 0 then
                local p = base.parts[1]
                turrets[#turrets + 1] = {
                    x = p.x, y = p.y, z = p.z,
                    name = base.name,
                    color_key = base.color_key,
                    range = 100
                }
            end
        end
        cached_data.turrets = turrets
    end

    local function scan_players()
        if not settings.inventory_enabled and not settings.player_esp_enabled and not settings.aimbot_enabled and not settings.hit_notifier and not settings.map_enabled then
            cached_data.players = {}
            cached_data.inventory = {}
            return
        end
        local players_service = game.Players
        if not players_service then
            cached_data.players = {}
            cached_data.inventory = {}
            return
        end
        local local_player = game.LocalPlayer
        if not local_player then
            cached_data.players = {}
            cached_data.inventory = {}
            return
        end
        local result = {}
        local ok, players = pcall(function() return players_service:GetPlayers() end)
        if not ok or not players then
            ok, players = pcall(function() return players_service:GetChildren() end)
        end
        if not ok or not players then
            cached_data.players = {}
            cached_data.inventory = {}
            return
        end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        for i = 1, #players do
            local player = players[i]
            if not player or player.ClassName ~= "Player" then goto continue_player end

            if player == local_player then goto continue_player end

            local character = nil
            pcall(function() character = player.Character end)
            if not character then goto continue_player end

            local head = character:FindFirstChild("Head")
            local humanoid = character:FindFirstChild("Humanoid")
            local root_part = character:FindFirstChild("HumanoidRootPart")
            if not head then goto continue_player end

            local head_pos = nil
            pcall(function() head_pos = head.Position end)
            if not head_pos then goto continue_player end

            local px, py, pz = 0, 0, 0
            local ok_pos = pcall(function() px, py, pz = head_pos.X, head_pos.Y, head_pos.Z end)
            if not ok_pos then goto continue_player end

            local display_name = "Unknown"
            pcall(function()
                local d_name = player.DisplayName
                local s_name = player.Name
                if d_name and d_name ~= "" and d_name:find("%w") then
                    display_name = d_name
                elseif s_name and s_name ~= "" and s_name:find("%w") then
                    display_name = s_name
                end
            end)

            if display_name == "Unknown" or display_name == "" or not display_name:find("%w") then
                pcall(function()
                    local s_name = player.Name
                    if s_name and s_name ~= "" then
                        display_name = s_name
                    else
                        display_name = "Player_" .. tostring(player.UserId):sub(-4)
                    end
                end)
            end

            local player_id = player.UserId or player.Name or display_name
            if player_id and cached_data.player_health_history[player_id] == nil then
                if humanoid then
                    pcall(function() cached_data.player_health_history[player_id] = humanoid.Health end)
                end
            end

            local dist = get_distance(px, py, pz, cam_x, cam_y, cam_z)
            local held_item = nil
            local is_vip = false

            pcall(function()
                if player.MembershipType == Enum.MembershipType.Premium then
                    is_vip = true
                elseif player:GetAttribute("VIP") or player:GetAttribute("IsVIP") or character:GetAttribute("VIP") or character:GetAttribute("IsVIP") then
                    is_vip = true
                elseif player:FindFirstChild("VIP") or character:FindFirstChild("VIP") or player:FindFirstChild("IsVIP") then
                    is_vip = true
                elseif player:FindFirstChild("leaderstats") and (player.leaderstats:FindFirstChild("VIP") or player.leaderstats:FindFirstChild("IsVIP")) then
                    local ls_vip = player.leaderstats:FindFirstChild("VIP") or player.leaderstats:FindFirstChild("IsVIP")
                    if ls_vip and (ls_vip:IsA("BoolValue") or ls_vip:IsA("StringValue")) and (ls_vip.Value == true or ls_vip.Value == "Yes" or ls_vip.Value == "VIP") then
                        is_vip = true
                    end
                end
            end)

            local clothing = {}
            local seen_clothing = {}
            local parts = {}

            local ok2, char_children = pcall(function() return character:GetChildren() end)
            if ok2 and char_children then
                for j = 1, #char_children do
                    local child = char_children[j]
                    if not child then goto continue_child end

                    local child_name = nil
                    pcall(function() child_name = child.Name end)
                    if not child_name then goto continue_child end

                    if not held_item and WEAPON_ITEMS[child_name] then
                        held_item = child_name
                    end
                    if find(child_name, "Armor") then
                        local armor_id = child_name:match("^(.-)/") or child_name
                        armor_id = armor_id:gsub(" ", "_")
                        local armor_name = ARMOR_MAP[armor_id]
                        if armor_name and not seen_clothing[armor_name] then
                            seen_clothing[armor_name] = true
                            clothing[#clothing + 1] = armor_name
                        end
                    end
                    if BODY_PARTS[child_name] then
                        local p_size, rv, uv, lv = nil, nil, nil, nil
                        pcall(function()
                            p_size = child.Size
                            rv = child.RightVector
                            uv = child.UpVector
                            lv = child.LookVector
                        end)
                        if p_size and rv and uv and lv then
                            local sx, sy, sz = 0, 0, 0
                            local rvx, rvy, rvz = 0, 0, 0
                            local uvx, uvy, uvz = 0, 0, 0
                            local lvx, lvy, lvz = 0, 0, 0

                            local ok_parts = pcall(function()
                                sx, sy, sz = p_size.X, p_size.Y, p_size.Z
                                rvx, rvy, rvz = rv.X, rv.Y, rv.Z
                                uvx, uvy, uvz = uv.X, uv.Y, uv.Z
                                lvx, lvy, lvz = lv.X, lv.Y, lv.Z
                            end)

                            if ok_parts then
                                parts[child_name] = {
                                    part = child,
                                    hx = sx * 0.5,
                                    hy = sy * 0.5,
                                    hz = sz * 0.5,
                                    rx = rvx, ry = rvy, rz = rvz,
                                    ux = uvx, uy = uvy, uz = uvz,
                                    lx = lvx, ly = lvy, lz = lvz
                                }
                            end
                        end
                    end
                    ::continue_child::
                end
            end
            result[#result + 1] = {
                name = display_name,
                username = player.Name,
                UserId = player.UserId,
                head = head,
                head_x = px,
                head_y = py,
                head_z = pz,
                dist = dist,
                held_item = held_item,
                is_vip = is_vip,
                clothing = clothing,
                humanoid = humanoid,
                root_part = root_part,
                parts = parts,
                obj = character
            }
            ::continue_player::
        end
        cached_data.players = result
        cached_data.inventory = result
    end

    local function process_raid_explosion(explosion_type, explosion_pos)
        if not explosion_pos then return end

        local type_str = tostring(explosion_type):lower()
        local is_raid = false
        local display_name = "Explosion"

        for k, v in pairs(RAID_BOOM) do
            if type_str:find(k:lower()) then
                is_raid = true
                display_name = v.name
                break
            end
        end

        if not is_raid and (type_str:find("explosion") or type_str:find("boom") or type_str:find("rocket") or type_str:find("c4") or type_str:find("charge")) then
            is_raid = true
        end

        if not is_raid then
            return
        end

        local pos = explosion_pos
        local now = tick()

        if DEBUG_MODE then
            print(string.format("[FALLEN] RAID DETECTED: %s at %s", type_str, tostring(pos)))
        end

        if settings.raid_esp_enabled or settings.map_enabled then
            local best, best_dist = nil, 50
            for _, cl in ipairs(cached_data.raids) do
                local dist = (pos - cl.center).Magnitude
                if dist < best_dist then
                    best, best_dist = cl, dist
                end
            end

            if best then
                table.insert(best.items, { pos = pos, type = explosion_type })
                best.sum = best.sum + pos
                best.count = best.count + 1
                best.center = best.sum / best.count
                best.last_update = now
            else
                table.insert(cached_data.raids, {
                    items = { { pos = pos, type = explosion_type } },
                    sum = pos,
                    count = 1,
                    center = pos,
                    last_update = now
                })
            end
        end

        if settings.raid_notifications then
            safe_notify(string.format("raid start at position %.0f, %.0f, %.0f", pos.X, pos.Y, pos.Z), "warning")
        end
    end

    local function scan_raids()
        if not settings.raid_esp_enabled and not settings.map_enabled then
            cached_data.projectiles = {}
            return
        end

        local ws = game:GetService("Workspace") or game.Workspace or workspace
        if not ws then return end

        local search_targets = {}
        local vfx = ws:FindFirstChild("VFX")
        if vfx then table.insert(search_targets, vfx) end
        table.insert(search_targets, ws)

        local now = tick()
        local new_projectiles = {}

        if now % 10 < 0.1 then
            for obj, time in pairs(processed_explosions) do
                if now - time > 30 then processed_explosions[obj] = nil end
            end
        end

        local keywords = {"explosion", "boom", "rocket", "charge", "c4", "projectile", "grenade", "bomb", "shell"}

        for _, container in ipairs(search_targets) do
            local children = nil
            pcall(function() children = container:GetChildren() end)

            if children then
                for i = 1, #children do
                    local child = children[i]
                    if child then
                        local name = tostring(child.Name):lower()
                        local is_match = false

                        if child:IsA("Explosion") then
                            is_match = true
                        else
                            for _, kw in ipairs(keywords) do
                                if name:find(kw) then
                                    is_match = true
                                    break
                                end
                            end
                        end

                        if is_match then
                            local pos = nil
                            pcall(function()
                                if child:IsA("BasePart") or child:IsA("Explosion") then
                                    pos = child.Position
                                elseif child:IsA("Model") then
                                    pos = child.PrimaryPart and child.PrimaryPart.Position or child:GetModelCFrame().Position
                                end
                            end)

                            if pos then

                                if not processed_explosions[child] then
                                    processed_explosions[child] = now
                                    process_raid_explosion(child.Name, pos)
                                end

                                table.insert(new_projectiles, {
                                    name = child.Name,
                                    pos = pos,
                                    obj = child
                                })
                            end
                        end
                    end
                end
            end
        end
        cached_data.projectiles = new_projectiles
    end

    local function initialize_raid_detection()
        if DEBUG_MODE then print("[FALLEN] Initializing Raid Detection...") end
        local ws = game:GetService("Workspace") or game.Workspace or workspace
        local rs = game:GetService("ReplicatedStorage") or game.ReplicatedStorage

        if not ws then
            if DEBUG_MODE then print("[FALLEN] Could not access Workspace") end
            return
        end

        local Modules = rs and rs:FindFirstChild("Modules")
        if Modules then
            local VFXModule = Modules:FindFirstChild("VFXModule")
            if VFXModule then
                local VFX = nil
                local success, err = pcall(function()
                    VFX = require(VFXModule)
                end)

                if success and VFX and VFX.CreateExplosion then
                    local old_create_explosion = VFX.CreateExplosion
                    VFX.CreateExplosion = function(...)
                        local args = {...}
                        local explosion_type = tostring(args[5] or "Explosion")
                        local explosion_cf = args[2]

                        local pos = nil
                        if typeof(explosion_cf) == "CFrame" then
                            pos = explosion_cf.Position
                        elseif typeof(explosion_cf) == "Vector3" then
                            pos = explosion_cf
                        elseif typeof(args[1]) == "Vector3" then
                            pos = args[1]
                        elseif typeof(args[1]) == "CFrame" then
                            pos = args[1].Position
                        end

                        if pos then
                            process_raid_explosion(explosion_type, pos)
                        end

                        return old_create_explosion(...)
                    end
                    if DEBUG_MODE then print("[FALLEN] Successfully hooked VFXModule") end
                end
            end
        end

        local vfx_folder = ws:FindFirstChild("VFX") or (rs and rs:FindFirstChild("VFX"))
        if not vfx_folder then
            local children = ws:GetChildren()
            for i = 1, #children do
                local child = children[i]
                if child.Name == "VFX" and (child:IsA("Folder") or child:IsA("Model")) then
                    vfx_folder = child
                    break
                end
            end
        end

        if vfx_folder then
            pcall(function()
                if vfx_folder.ChildAdded then
                    vfx_folder.ChildAdded:Connect(function(child)
                        local name = tostring(child.Name):lower()

                        if name:find("explosion") or name:find("boom") or name:find("rocket") or name:find("charge") or name:find("projectile") or name:find("grenade") or name:find("shell") then

                            local pos = nil
                            if child:IsA("BasePart") or child:IsA("Explosion") then
                                pos = child.Position
                            elseif child:IsA("Model") then
                                pos = child.PrimaryPart and child.PrimaryPart.Position or child:GetModelCFrame().Position
                            end

                            if pos then
                                process_raid_explosion(child.Name, pos)
                            end
                        end
                    end)
                end
            end)
        end

        pcall(function()
            ws.DescendantAdded:Connect(function(desc)
                local name = ""
                local ok = pcall(function() name = tostring(desc.Name):lower() end)
                if ok and (name:find("explosion") or name:find("boom") or name:find("rocket") or name:find("charge") or name:find("projectile") or name:find("grenade") or name:find("shell")) then

                    local pos = nil
                    pcall(function()
                        if desc:IsA("BasePart") or desc:IsA("Explosion") then
                            pos = desc.Position
                        elseif desc:IsA("Model") then
                            pos = desc.PrimaryPart and desc.PrimaryPart.Position or desc:GetModelCFrame().Position
                        end
                    end)

                    if pos then
                        process_raid_explosion(desc.Name, pos)
                    end
                end
            end)
        end)
    end

    local function scan_mods()
        if not settings or not settings.mod_detector_enabled then
            cached_data.mods = {}
            cached_data.notified_mods = {}
            return
        end

        local players = {}
        local players_service = game:GetService("Players")

        local success, err = pcall(function() players = players_service:GetPlayers() end)
        if not success or #players == 0 then
            pcall(function() players = players_service:GetChildren() end)
        end

        local result = {}
        local current_mod_ids = {}

        if DEBUG_MODE then
            print(string.format("[MOD DETECTOR] Scanning %d potential players...", #players))
        end

        for i = 1, #players do
            local p = players[i]
            if p and (p:IsA("Player") or p.ClassName == "Player") then
                local pid = tonumber(p.UserId)

                if not pid and p.UserId then
                    pid = tonumber(tostring(p.UserId):match("%d+"))
                end

                if pid then
                    local sid = tostring(pid)
                    local is_mod = false
                    local role = "Possible Staff"

                    if target_set[pid] or target_set[sid] then
                        is_mod = true
                        role = "Known Staff ID"
                    end

                    if not is_mod and (STAFF_NAMES[p.Name] or (p.DisplayName and STAFF_NAMES[p.DisplayName])) then
                        is_mod = true
                        role = "Known Staff Name"
                    end

                    if not is_mod then
                        local success_rank, rank = pcall(function() return p:GetRankInGroup(STAFF_GROUP_ID) end)
                        if success_rank and rank and rank >= STAFF_MIN_RANK then
                            is_mod = true

                            local success_role, role_name = pcall(function() return p:GetRoleInGroup(STAFF_GROUP_ID) end)
                            if success_role and role_name then
                                role = role_name
                            else
                                role = "Rank: " .. rank
                            end
                        end
                    end

                    if is_mod then
                        current_mod_ids[pid] = true

                        local name = "Unknown"

                        pcall(function()
                            if p.DisplayName and p.DisplayName ~= "" then
                                name = p.DisplayName
                            elseif p.Name and p.Name ~= "" then
                                name = p.Name
                            end
                        end)

                        if name == "Unknown" or name == "" then
                            pcall(function()
                                name = p.Name or tostring(p) or "Unknown"
                            end)
                        end
                        if not name or name == "" then name = "Unknown" end

                        if not cached_data.notified_mods[pid] then
                            local msg = string.format("MOD: %s [%s]", name, role)

                            print(string.format("[MOD DETECTOR] MOD: %s (ID: %s, Role: %s)", name, tostring(pid), role))

                            safe_notify(msg, "warning")
                            cached_data.notified_mods[pid] = true
                        end

                        table.insert(result, {
                            name = name,
                            id = pid,
                            role = role
                        })
                    end
                end
            end
        end

        for pid, _ in pairs(cached_data.notified_mods) do
            if not current_mod_ids[pid] then
                cached_data.notified_mods[pid] = nil
            end
        end

        cached_data.mods = result
    end

    local function safe_get_fps()
        if utility.get_frame_time then
            local ft = utility.get_frame_time()
            if ft > 0 then
                return math.floor(1 / ft)
            end
        end
        return "N/A"
    end

    local function cache_settings()
        settings.base_chams = menu.get("base_chams")
        settings.base_text = menu.get("base_text")
        settings.base_text_color = menu.get_color("base_text")
        settings.base_distance = menu.get("base_distance")
        settings.world_enabled = menu.get("world_enabled")
        settings.stone_node = menu.get("stone_node")
        settings.metal_node = menu.get("metal_node")
        settings.phosphate_node = menu.get("phosphate_node")
        settings.corn_plant = menu.get("corn_plant")
        settings.tomato_plant = menu.get("tomato_plant")
        settings.lemon_plant = menu.get("lemon_plant")
        settings.raspberry_plant = menu.get("raspberry_plant")
        settings.blueberry_plant = menu.get("blueberry_plant")
        settings.wool_plant = menu.get("wool_plant")
        settings.pumpkin_plant = menu.get("pumpkin_plant")
        settings.deer = menu.get("deer")
        settings.boar = menu.get("boar")
        settings.wolf = menu.get("wolf")
        settings.world_soldier = menu.get("world_soldier")
        settings.dropped_item = menu.get("dropped_item")
        settings.world_range = menu.get("world_range")
        settings.waypoints_enabled = menu.get("waypoints_enabled")
        settings.waypoints_dist = menu.get("waypoints_dist")
        settings.waypoints_line = menu.get("waypoints_line")
        settings.loot_enabled = menu.get("loot_enabled")
        settings.wooden_crate = menu.get("wooden_crate")
        settings.metal_crate = menu.get("metal_crate")
        settings.steel_crate = menu.get("steel_crate")
        settings.food_crate = menu.get("food_crate")
        settings.timed_crate = menu.get("timed_crate")
        settings.care_package = menu.get("care_package")
        settings.trash_can = menu.get("trash_can")
        settings.oil_barrel = menu.get("oil_barrel")
        settings.body_bag = menu.get("body_bag")
        settings.sleeper = menu.get("sleeper")
        settings.small_egg = menu.get("small_egg")
        settings.medium_egg = menu.get("medium_egg")
        settings.large_egg = menu.get("large_egg")
        settings.wooden_boat = menu.get("wooden_boat")
        settings.military_boat = menu.get("military_boat")
        settings.flycopter = menu.get("flycopter")
        settings.loot_range = menu.get("loot_range")
        settings.npc_enabled = menu.get("npc_enabled")
        settings.npc_box_mode = menu.get("npc_box_mode")
        settings.npc_box_color = menu.get_color("npc_box_color")
        settings.npc_box_fill = menu.get("npc_box_fill")
        settings.npc_box_fill_opacity = menu.get("npc_box_fill_opacity") / 100
        settings.npc_box_fill_gradient = menu.get("npc_box_fill_gradient")
        settings.npc_box_fill_manual = menu.get("npc_box_fill_manual")
        settings.npc_box_fill_color1 = menu.get_color("npc_box_fill")
        settings.npc_box_fill_color2 = menu.get_color("npc_box_fill_color2")
        settings.npc_box_fill_rotation = menu.get("npc_box_fill_rotation")
        settings.npc_health = menu.get("npc_health")
        settings.npc_name = menu.get("npc_name")
        settings.npc_name_color = menu.get_color("npc_name")
        settings.npc_distance = menu.get("npc_distance")
        settings.npc_distance_color = menu.get_color("npc_distance")
        settings.npc_eyeray = menu.get("npc_eyeray")
        settings.npc_eyeray_color = menu.get_color("npc_eyeray")
        settings.npc_skeleton = menu.get("npc_skeleton")
        settings.npc_skeleton_color = menu.get_color("npc_skeleton")
        settings.btr = menu.get("btr")
        settings.btr_color = menu.get_color("btr")
        settings.npc_range = menu.get("npc_range")
        settings.npc_offscreen_arrows = menu.get("npc_offscreen_arrows")
        settings.npc_offscreen_arrows_color = menu.get_color("npc_offscreen_arrows")
        settings.npc_offscreen_radius = menu.get("npc_offscreen_radius")
        settings.npc_offscreen_size = menu.get("npc_offscreen_size")
        settings.npc_offscreen_pulse = menu.get("npc_offscreen_pulse")
        settings.npc_offscreen_speed = menu.get("npc_offscreen_speed")
        settings.npc_offscreen_rainbow = menu.get("npc_offscreen_rainbow")
        settings.npc_offscreen_stacking = menu.get("npc_offscreen_stacking")
        settings.npc_offscreen_distance = menu.get("npc_offscreen_distance")
        settings.base_enabled = menu.get("base_enabled")
        settings.base_chams_color = menu.get_color("base_chams")
        settings.base_cabinet = menu.get("base_cabinet")
        settings.storage_cabinet = menu.get("storage_cabinet")
        settings.small_box = menu.get("small_box")
        settings.large_box = menu.get("large_box")
        settings.wooden_door = menu.get("wooden_door")
        settings.wooden_double_door = menu.get("wooden_double_door")
        settings.salvaged_door = menu.get("salvaged_door")
        settings.metal_door = menu.get("metal_door")
        settings.metal_double_door = menu.get("metal_double_door")
        settings.steel_door = menu.get("steel_door")
        settings.steel_double_door = menu.get("steel_double_door")
        settings.trap_door = menu.get("trap_door")
        settings.triangle_trap_door = menu.get("triangle_trap_door")
        settings.garage_door = menu.get("garage_door")
        settings.sleeping_bag = menu.get("sleeping_bag")
        settings.filter_own_bags = menu.get("filter_own_bags")
        settings.shotgun_turret = menu.get("shotgun_turret")
        settings.auto_turret = menu.get("auto_turret")
        settings.turret_range_esp = menu.get("turret_range_esp")
        settings.turret_range_color = menu.get_color("turret_range_esp") or {1, 0.2, 0.2, 0.3}
        settings.small_battery = menu.get("small_battery")
        settings.medium_battery = menu.get("medium_battery")
        settings.large_battery = menu.get("large_battery")
        settings.solar_panel = menu.get("solar_panel")
        settings.windmill = menu.get("windmill")
        settings.base_range = menu.get("base_range")
        settings.aimbot_enabled = menu.get("aimbot_enabled")
        settings.aimbot_players = menu.get("aimbot_players")
        settings.aimbot_player_mode = menu.get("aimbot_player_mode")
        settings.aimbot_npcs = menu.get("aimbot_npcs")
        settings.aimbot_npc_mode = menu.get("aimbot_npc_mode")
        settings.aimbot_fov = menu.get("aimbot_fov")
        settings.aimbot_smooth = menu.get("aimbot_smooth")
        settings.aimbot_flick = menu.get("aimbot_flick")
        settings.aimbot_lead_scale = menu.get("aimbot_lead_scale") or 1.0
        settings.aimbot_flick_duration = menu.get("aimbot_flick_duration") or 0.50
        settings.aimbot_target_line = menu.get("aimbot_target_line")
        settings.aimbot_visible_check = menu.get("aimbot_visible_check")
        settings.aimbot_priority = menu.get("aimbot_priority")
        settings.aimbot_target_line_color = menu.get_color("aimbot_target_line")
        settings.raid_esp_enabled = menu.get("raid_esp_enabled")
        settings.raid_esp_enabled_color = menu.get_color("raid_esp_enabled")
        settings.raid_notifications = menu.get("raid_notifications")
        settings.raid_range = menu.get("raid_range")
        settings.aimbot_bone = menu.get("aimbot_bone")
        settings.aimbot_prediction = menu.get("aimbot_prediction")
        settings.aimbot_prediction_indicator = menu.get("aimbot_prediction_indicator")
        settings.aimbot_prediction_indicator_color = menu.get_color("aimbot_prediction_indicator")
        settings.aimbot_sticky = menu.get("aimbot_sticky")
        settings.aimbot_drop_prediction = menu.get("aimbot_drop_prediction")
        settings.aimbot_drop_prediction_indicator = menu.get("aimbot_drop_prediction_indicator")
        settings.aimbot_drop_prediction_indicator_color = menu.get_color("aimbot_drop_prediction_indicator")
        settings.aimbot_auto_weapon = menu.get("aimbot_auto_weapon")
        settings.aimbot_auto_weapon_indicator = menu.get("aimbot_auto_weapon_indicator")
        settings.aimbot_auto_weapon_indicator_color = menu.get_color("aimbot_auto_weapon_indicator")
        settings.aimbot_bullet_speed = menu.get("aimbot_bullet_speed")
        settings.aimbot_gravity = menu.get("aimbot_gravity")
        settings.aimbot_draw_fov = menu.get("aimbot_draw_fov")
        settings.aimbot_fov_color = menu.get_color("aimbot_draw_fov")
        settings.aimbot_fov_fill = menu.get("aimbot_fov_fill")
        settings.aimbot_fov_fill_color = menu.get_color("aimbot_fov_fill")
        settings.fov_gradient_enabled = menu.get("fov_gradient_enabled")
        settings.fov_gradient_color2 = menu.get_color("fov_gradient_enabled")
        settings.fov_gradient_anim = menu.get("fov_gradient_anim") or 0
        settings.fov_gradient_speed = menu.get("fov_gradient_speed") or 1.0
        settings.fullbright_enabled_bind = menu.get("fullbright_enabled_bind")
        settings.spider_enabled = menu.get("spider_enabled")
        settings.spider_mode = menu.get("spider_mode")
        settings.spider_speed = menu.get("spider_speed")

        settings.slowfall_enabled = menu.get("slowfall_enabled")
        settings.slowfall_mode = menu.get("slowfall_mode")
        settings.slowfall_speed = menu.get("slowfall_speed")
        settings.test_speed_enabled = menu.get("test_speed_enabled")

        settings.xhair_enabled = menu.get("xhair_enabled")
        settings.xhair_type = menu.get("xhair_type")
        settings.xhair_size = menu.get("xhair_size")
        settings.xhair_rotate_speed = menu.get("xhair_rotate_speed") or 2
        settings.xhair_pulse_speed = menu.get("xhair_pulse_speed") or 0
        settings.xhair_pulse_size = menu.get("xhair_pulse_size") or 10
        settings.xhair_gap = menu.get("xhair_gap")
        settings.xhair_thickness = menu.get("xhair_thickness")
        settings.xhair_color = menu.get_color("xhair_color")
        settings.xhair_dot = menu.get("xhair_dot")
        settings.xhair_dot_color = menu.get_color("xhair_dot")
        settings.xhair_outline = menu.get("xhair_outline")
        settings.xhair_outline_color = menu.get_color("xhair_outline")
        settings.xhair_rainbow = menu.get("xhair_rainbow")
        settings.xhair_rainbow_speed = menu.get("xhair_rainbow_speed") or 10
        settings.xhair_gradient_enabled = menu.get("xhair_gradient_enabled")
        settings.xhair_gradient_color2 = menu.get_color("xhair_gradient_enabled")
        settings.xhair_gradient_anim = menu.get("xhair_gradient_anim") or 0
        settings.xhair_gradient_speed = menu.get("xhair_gradient_speed") or 1.0
        settings.target_line_gradient_enabled = menu.get("target_line_gradient_enabled")
        settings.target_line_gradient_color2 = menu.get_color("target_line_gradient_enabled")
        settings.target_line_gradient_anim = menu.get("target_line_gradient_anim") or 0
        settings.target_line_gradient_speed = menu.get("target_line_gradient_speed") or 1.0

        settings.mod_detector_enabled = menu.get("mod_detector_enabled")
        settings.mod_detector_interval = menu.get("mod_detector_interval") or 1000
        settings.moddet_max_list = menu.get("moddet_max_list") or 6
        settings.player_esp_enabled = menu.get("player_esp_enabled")
        settings.player_held_item = menu.get("player_held_item")
        settings.player_held_item_y = menu.get("player_held_item_y")
        settings.player_flags = menu.get("player_flags")
        settings.player_flags_y = menu.get("player_flags_y")
        settings.player_flags_color = menu.get_color("player_flags")
        settings.player_held_item_color = menu.get_color("player_held_item")
        settings.player_range = menu.get("player_range")

        settings.local_tracer = menu.get("local_tracer")
        settings.local_tracer_color = menu.get_color("local_tracer")
        settings.local_tracer_length = menu.get("local_tracer_length")
        settings.local_tracer_thickness = menu.get("local_tracer_thickness")
        settings.local_tracer_fade = menu.get("local_tracer_fade")
        settings.local_tracer_gradient_enabled = menu.get("local_tracer_gradient_enabled")
        settings.local_tracer_gradient_color2 = menu.get_color("local_tracer_gradient_enabled")
        settings.local_tracer_gradient_anim = menu.get("local_tracer_gradient_anim") or 0
        settings.local_tracer_gradient_speed = menu.get("local_tracer_gradient_speed") or 1.0
        settings.bullet_tracer_enabled = menu.get("bullet_tracer_enabled")
        settings.bullet_tracer_color = menu.get_color("bullet_tracer_enabled")
        settings.bullet_tracer_lifetime = menu.get("bullet_tracer_lifetime")
        settings.bullet_tracer_thickness = menu.get("bullet_tracer_thickness")
        settings.bullet_tracer_segments = menu.get("bullet_tracer_segments")
        settings.bullet_tracer_gradient_enabled = menu.get("bullet_tracer_gradient_enabled")
        settings.bullet_tracer_gradient_color2 = menu.get_color("bullet_tracer_gradient_enabled")
        settings.bullet_tracer_gradient_anim = menu.get("bullet_tracer_gradient_anim") or 0
        settings.bullet_tracer_gradient_speed = menu.get("bullet_tracer_gradient_speed") or 1.0
        settings.inventory_enabled = menu.get("inventory_enabled")
        settings.inventory_color = menu.get_color("inventory_enabled")
        settings.inventory_held_color = menu.get_color("inventory_held_color")
        settings.inventory_name_color = menu.get_color("inventory_name_color")
        settings.inventory_text_size = menu.get("inventory_text_size")
        settings.inventory_y_offset = menu.get("inventory_y_offset")
        settings.hit_notifier = menu.get("hit_notifier")
        settings.hitmarker_enabled = menu.get("hitmarker_enabled")
        settings.hitmarker_glow = menu.get("hitmarker_glow")
        settings.hitmarker_size = menu.get("hitmarker_size")
        settings.hitmarker_duration = menu.get("hitmarker_duration")
        settings.fullbright_enabled = menu.get("fullbright_enabled")
        settings.fullbright_color = menu.get_color("fullbright_enabled")
        settings.esp_text_size = menu.get("esp_text_size") or 14

        settings.keybind_window_enabled = menu.get("keybind_window_enabled")
        settings.gui_style_enabled = menu.get("gui_style_enabled") or false
        settings.arraylist_style_enabled = menu.get("arraylist_style_enabled") or false
        settings.keybind_list_x = menu.get("keybind_list_x") or settings.keybind_list_x or 1500
        settings.keybind_list_y = menu.get("keybind_list_y") or settings.keybind_list_y or 200
        settings.keybind_list_bg_color = menu.get_color("keybind_list_bg_color") or {0.1, 0.1, 0.1, 0.9}
        settings.keybind_list_text_color = menu.get_color("keybind_list_text_color") or {1, 1, 1, 1}
        settings.keybind_list_accent_color = menu.get_color("keybind_list_accent_color") or {0.3, 0.6, 1, 1}
        settings.keybind_list_text_size = menu.get("keybind_list_text_size") or 14
        settings.keybind_list_padding = menu.get("keybind_list_padding") or 10
        settings.arraylist_x = menu.get("arraylist_x") or settings.arraylist_x or 1500
        settings.arraylist_y = menu.get("arraylist_y") or settings.arraylist_y or 200
        settings.arraylist_bg_color = menu.get_color("arraylist_bg_color") or {0.05, 0.05, 0.05, 0.95}
        settings.arraylist_text_color = menu.get_color("arraylist_text_color") or {1, 1, 1, 1}
        settings.arraylist_active_color = menu.get_color("arraylist_active_color") or {0.2, 0.8, 0.4, 1}
        settings.arraylist_inactive_color = menu.get_color("arraylist_inactive_color") or {0.5, 0.5, 0.5, 0.7}
        settings.arraylist_show_inactive = menu.get("arraylist_show_inactive") or false
        settings.arraylist_text_size = menu.get("arraylist_text_size") or 13
        settings.arraylist_item_spacing = menu.get("arraylist_item_spacing") or 2
        settings.gui_active_color = menu.get_color("gui_active_color") or {0.3, 0.9, 0.3, 1}
        settings.gui_inactive_color = menu.get_color("gui_inactive_color") or {0.8, 0.2, 0.2, 0.8}
        settings.gui_show_inactive = menu.get("gui_show_inactive") or false
        settings.events_window_enabled = menu.get("events_window_enabled")
        settings.events_window_x = menu.get("events_window_x")
        settings.events_window_y = menu.get("events_window_y")

        settings.snowfall_enabled = menu.get("snowfall_enabled")
        settings.snowfall_count = menu.get("snowfall_count") or 100
        settings.snowfall_speed_min = menu.get("snowfall_speed_min") or 30
        settings.snowfall_speed_max = menu.get("snowfall_speed_max") or 120
        settings.snowfall_size_min = menu.get("snowfall_size_min") or 1
        settings.snowfall_size_max = menu.get("snowfall_size_max") or 4
        settings.snowfall_wind = menu.get("snowfall_wind") or 0
        settings.snowfall_opacity = menu.get("snowfall_opacity") or 0.8
        settings.snowfall_color = menu.get_color("snowfall_enabled") or {1, 1, 1, 1}
        settings.snowfall_style = menu.get("snowfall_style") or 0

        settings.map_labels_enabled = menu.get("map_labels_enabled")

        local debug_enabled = menu.get("debug_enable")
        if debug_enabled ~= DEBUG_MODE then
            DEBUG_MODE = debug_enabled
            if DEBUG_MODE then
                print(debug_prefix .. "Debug mode ENABLED")
            end
        end

        settings.map_enabled = menu.get("map_enabled")
        settings.map_zoom = menu.get("map_zoom") or 1.0
        settings.map_bg_color = menu.get_color("map_bg_color") or {0.05, 0.05, 0.08, 0.95}
        settings.map_grid_color = menu.get_color("map_grid_color") or {1, 1, 1, 0.04}
        settings.map_local_color = menu.get_color("map_local_color") or {0.2, 0.8, 1.0, 1.0}
        settings.map_show_tooltips = menu.get("map_show_tooltips")
        settings.map_show_coords = menu.get("map_show_coords")
        settings.map_show_search = menu.get("map_show_search")
        settings.map_show_zoom_slider = menu.get("map_show_zoom_slider")
        settings.map_ping_enabled = menu.get("map_ping_enabled")
        settings.map_clr_ping_enabled = menu.get_color("map_ping_enabled")
        settings.map_rings_enabled = menu.get("map_rings_enabled")
        settings.map_clr_rings_enabled = menu.get_color("map_rings_enabled")
        settings.map_danger_enabled = menu.get("map_danger_enabled")
        settings.map_clr_danger_enabled = menu.get_color("map_danger_enabled")
        settings.map_trails_enabled = menu.get("map_trails_enabled")
        settings.map_clr_trails_enabled = menu.get_color("map_trails_enabled")
        settings.omnisprint_enabled = menu.get("omnisprint_enabled")
        settings.omnisprint_modeValue = menu.get("omnisprint_mode")
        settings.omnisprint_speedValue = menu.get("omnisprint_speed") or 18
        settings.noclip_enabled = menu.get("noclip_enabled")
        settings.noclip_mode = menu.get("noclip_mode")
        settings.noclip_speed = menu.get("noclip_speed") or 16
        settings.noclip_state = menu.get("noclip_state") or 13

        settings.desync_enabled = menu.get("desync_enabled")
        settings.desync_mode = menu.get("desync_mode")
        settings.desync_type = menu.get("desync_type") or 0
        settings.desync_autosend = menu.get("desync_autosend") or true
        settings.desync_autosend_length = menu.get("desync_autosend_length") or 0.5
        settings.desync_loop_delay = menu.get("desync_loop_delay") or 0.03
        settings.desync_smoothing = menu.get("desync_smoothing") or false
        settings.desync_smoothing_amount = menu.get("desync_smoothing_amount") or 15

        settings.test_speed_enabled = menu.get("test_speed_enabled") or false
        settings.map_compass = menu.get("map_compass")
        settings.map_clr_compass = menu.get_color("map_compass")
        settings.map_labels_enabled = menu.get("map_labels_enabled")

        settings.recoil_enabled = menu.get("recoil_enabled")
        settings.rc_auto_horizontal = menu.get("rc_auto_horizontal") or false
        for _, gun in ipairs(RECOIL_GUNS) do
            settings[gun.id] = menu.get(gun.id) or 0
            settings[gun.id_x] = menu.get(gun.id_x) or 0
        end

        local debug_enabled = menu.get("debug_enable")
        if debug_enabled ~= DEBUG_MODE then
            DEBUG_MODE = debug_enabled
            if DEBUG_MODE then print(debug_prefix .. "Debug mode ENABLED") end
        end
    end

    local function update_local_tracer()
        if not settings.local_tracer then
            if #cached_data.local_path > 0 then
                cached_data.local_path = {}
            end
            return
        end

        local pos

        if entity and entity.get_local_player then
            local me = nil
            pcall(function() me = entity.get_local_player() end)
            if me and me.IsAlive then
                pcall(function() pos = me.Position end)
            end
        end

        if not pos then
            local lp = game.LocalPlayer
            if lp and lp.Character then
                local root = nil
                pcall(function()
                    root = lp.Character:FindFirstChild("HumanoidRootPart") or lp.Character:FindFirstChild("Head")
                end)
                if root then
                    pcall(function() pos = root.Position end)
                end
            end
        end

        if not pos then return end

        local now = tick()
        local last_p = cached_data.local_path[#cached_data.local_path]
        local moved = true

        if last_p then
            local px, py, pz = 0, 0, 0
            pcall(function()
                px, py, pz = pos.X, pos.Y, pos.Z
            end)
            local d = get_distance(px, py, pz, last_p.x, last_p.y, last_p.z)
            if d < 0.1 then
                moved = false
            end
        end

        if moved then
            cached_data.last_move_time = now
            local px, py, pz = 0, 0, 0
            pcall(function() px, py, pz = pos.X, pos.Y, pos.Z end)
            table.insert(cached_data.local_path, {x = px, y = py, z = pz})
        else
            local fade_delay = (settings.local_tracer_fade or 3) * 1000
            if now - cached_data.last_move_time > fade_delay then
                if #cached_data.local_path > 0 then
                    if now - cached_data.last_fade_time > 50 then
                        table.remove(cached_data.local_path, 1)
                        cached_data.last_fade_time = now
                    end
                end
            end
        end

        local max_len = settings.local_tracer_length or 50
        while #cached_data.local_path > max_len do
            table.remove(cached_data.local_path, 1)
        end
    end

    local function draw_local_tracer()
        if not settings.local_tracer or #cached_data.local_path < 2 then return end

        local color = settings.local_tracer_color or {1, 1, 1, 1}
        local thickness = settings.local_tracer_thickness or 2

        local lt_use_gradient = settings.local_tracer_gradient_enabled and settings.local_tracer_gradient_color2
        local lt_color2 = settings.local_tracer_gradient_color2
        local lt_grad_anim = settings.local_tracer_gradient_anim or 0
        local lt_grad_speed = settings.local_tracer_gradient_speed or 1.0
        local path_count = #cached_data.local_path

        for i = 1, path_count - 1 do
            local p1 = cached_data.local_path[i]
            local p2 = cached_data.local_path[i+1]

            local s1x, s1y, v1 = utility.WorldToScreen(p1.x, p1.y, p1.z)
            local s2x, s2y, v2 = utility.WorldToScreen(p2.x, p2.y, p2.z)

            if v1 and v2 then
                if lt_use_gradient then
                    local seg_t = i / path_count
                    local seg_color = get_gradient_line_color(color, lt_color2, lt_grad_anim, lt_grad_speed, seg_t)
                    draw.line(s1x, s1y, s2x, s2y, seg_color, thickness)
                else
                    draw.line(s1x, s1y, s2x, s2y, color, thickness)
                end
            end
        end
    end

    local function is_own_bullet(bullet_obj)

        if not bullet_obj then return false end
        local lp = game.LocalPlayer
        if not lp then return false end

        local is_own = false
        pcall(function()
            local parent = bullet_obj.Parent
            if parent == lp.Character then
                is_own = true
            elseif bullet_obj:GetAttribute("Owner") == lp.UserId then
                is_own = true
            elseif bullet_obj:GetAttribute("Shooter") == lp.Name then
                is_own = true
            end
        end)
        return is_own
    end

    local function get_model_position(model)
        if not model then return nil end
        local pos = nil
        pcall(function()
            if model:IsA("BasePart") then
                pos = model.Position
            elseif model:IsA("Model") then
                local primary = model.PrimaryPart
                if primary then
                    pos = primary.Position
                else

                    for _, child in pairs(model:GetChildren()) do
                        if child:IsA("BasePart") then
                            pos = child.Position
                            break
                        end
                    end
                end
            end
        end)
        return pos
    end

    local function get_time_seconds()
        if draw and draw.get_time then return draw.get_time() end
        if draw and draw.get_time_seconds then return draw.get_time_seconds() end
        return os.clock()
    end

    local function draw_hitmarkers()
        if not settings.hitmarker_enabled then
            cached_data.hitmarkers = {}
            return
        end

        local now = tick()
        local duration = settings.hitmarker_duration or 500
        local size = settings.hitmarker_size or 5
        local color = menu.get_color("hitmarker_enabled") or {1, 1, 1, 1}

        for i = #cached_data.hitmarkers, 1, -1 do
            local hm = cached_data.hitmarkers[i]
            local elapsed = now - hm.time

            if elapsed > duration then
                table.remove(cached_data.hitmarkers, i)
            else
                local alpha = 1 - (elapsed / duration)
                local sx, sy, vis = utility.WorldToScreen(hm.pos.X, hm.pos.Y, hm.pos.Z)

                if vis then
                    sx, sy = math.floor(sx), math.floor(sy)
                    local draw_color = {color[1], color[2], color[3], color[4] * alpha}

                    if settings.hitmarker_glow then

                        for g = 1, 5 do
                            local glow_alpha = (alpha * 0.12)
                            local glow_color = {color[1], color[2], color[3], glow_alpha}
                            local glow_thickness = 1 + (g * 1.2)

                            draw.line(sx - size, sy - size, sx + size, sy + size, glow_color, math.floor(glow_thickness))
                            draw.line(sx + size, sy - size, sx - size, sy + size, glow_color, math.floor(glow_thickness))
                        end
                    end

                    draw.line(sx - size, sy - size, sx + size, sy + size, draw_color, 2)
                    draw.line(sx + size, sy - size, sx - size, sy + size, draw_color, 2)

                    if settings.hitmarker_glow then
                        local highlight_alpha = alpha * 0.5
                        local highlight_color = {color[1], color[2], color[3], highlight_alpha}
                        draw.line(sx - size, sy - size, sx + size, sy + size, highlight_color, 1)
                        draw.line(sx + size, sy - size, sx - size, sy + size, highlight_color, 1)
                    end
                end
            end
        end
    end

    local function draw_crosshair()
        if not settings.xhair_enabled then return end

        local scx, scy = get_screen_center()
        if scx == 0 or scy == 0 then return end

        local t = get_time_seconds()
        local size = settings.xhair_size

        if settings.xhair_pulse_speed > 0 then
            local pulse = math.sin(t * settings.xhair_pulse_speed) * settings.xhair_pulse_size
            size = size + pulse
        end

        local gap = settings.xhair_gap
        local thickness = settings.xhair_thickness
        local color = settings.xhair_color or {0, 1, 0, 1}
        if settings.xhair_rainbow then
            local speed = settings.xhair_rainbow_speed or 10
            local hue = (t * (speed / 100)) % 1.0
            local r, g, b = hsv_to_rgb(hue, 0.7, 1.0)
            color = {r, g, b, color[4] or 1}
        end
        local xhair_use_gradient = settings.xhair_gradient_enabled and settings.xhair_gradient_color2 and not settings.xhair_rainbow
        local xhair_color2 = settings.xhair_gradient_color2
        local xhair_grad_anim = settings.xhair_gradient_anim or 0
        local xhair_grad_speed = settings.xhair_gradient_speed or 1.0
        if xhair_use_gradient then
            local gt = get_gradient_t(xhair_grad_anim, xhair_grad_speed, 0.5)
            color = lerp_color(color, xhair_color2, gt)
        end
        local outline = settings.xhair_outline
        local outline_color = settings.xhair_outline_color or {0, 0, 0, 1}
        local type = settings.xhair_type

        local rot_speed = settings.xhair_rotate_speed or 0
        local rot = t * rot_speed

        if settings.xhair_dot then
            local dot_color = settings.xhair_dot_color or {1, 1, 1, 1}
            if outline then
                safe_rect_filled(scx - 1, scy - 1, 3, 3, outline_color)
            end
            safe_rect_filled(scx, scy, 1, 1, dot_color)
        end

        if type == 1 or type == 4 then
            local start_y = (type == 4) and 1 or -1

            if rot_speed > 0 then

                local function draw_rotated_rect(offset_x, offset_y, w, h, col, thick)
                    local ca, sa = math.cos(rot), math.sin(rot)
                    local function rp(lx, ly)
                        return scx + lx*ca - ly*sa, scy + lx*sa + ly*ca
                    end

                    local p1x, p1y = rp(offset_x, offset_y)
                    local p2x, p2y = rp(offset_x + w, offset_y)
                    local p3x, p3y = rp(offset_x + w, offset_y + h)
                    local p4x, p4y = rp(offset_x, offset_y + h)

                    draw.line(p1x, p1y, p2x, p2y, col, thick)
                    draw.line(p2x, p2y, p3x, p3y, col, thick)
                    draw.line(p3x, p3y, p4x, p4y, col, thick)
                    draw.line(p4x, p4y, p1x, p1y, col, thick)
                end

                if outline then
                    local ot = thickness + 2
                    draw_rotated_rect(-gap - size - 1, -(thickness/2) - 1, size + 2, ot, outline_color, 1)
                    draw_rotated_rect(gap - 1, -(thickness/2) - 1, size + 2, ot, outline_color, 1)
                    if type == 1 then
                        draw_rotated_rect(-(thickness/2) - 1, -gap - size - 1, ot, size + 2, outline_color, 1)
                    end
                    draw_rotated_rect(-(thickness/2) - 1, gap - 1, ot, size + 2, outline_color, 1)
                end

                draw_rotated_rect(-gap - size, -(thickness/2), size, thickness, color, thickness)
                draw_rotated_rect(gap, -(thickness/2), size, thickness, color, thickness)
                if type == 1 then
                    draw_rotated_rect(-(thickness/2), -gap - size, thickness, size, color, thickness)
                end
                draw_rotated_rect(-(thickness/2), gap, thickness, size, color, thickness)
            else

                if outline then
                    local o_thick = thickness + 2
                    safe_rect_filled(scx - gap - size - 1, scy - (thickness/2) - 1, size + 2, o_thick, outline_color)
                    safe_rect_filled(scx + gap - 1, scy - (thickness/2) - 1, size + 2, o_thick, outline_color)
                    if type == 1 then
                        safe_rect_filled(scx - (thickness/2) - 1, scy - gap - size - 1, o_thick, size + 2, outline_color)
                    end
                    safe_rect_filled(scx - (thickness/2) - 1, scy + gap - 1, o_thick, size + 2, outline_color)
                end

                safe_rect_filled(scx - gap - size, scy - (thickness/2), size, thickness, color)
                safe_rect_filled(scx + gap, scy - (thickness/2), size, thickness, color)
                if type == 1 then
                    safe_rect_filled(scx - (thickness/2), scy - gap - size, thickness, size, color)
                end
                safe_rect_filled(scx - (thickness/2), scy + gap, thickness, size, color)
            end

        elseif type == 2 then
            if outline then
                for i = 0, thickness + 1 do
                    draw.circle(scx, scy, size + 1 + (i * 0.5), outline_color, 64)
                    draw.circle(scx, scy, size + 1 - (i * 0.5), outline_color, 64)
                end
            end
            if xhair_use_gradient then
                for i = 0, thickness - 1 do
                    draw_gradient_circle(scx, scy, size + (i * 0.5), settings.xhair_color or {0, 1, 0, 1}, xhair_color2, xhair_grad_anim, xhair_grad_speed, 64)
                    draw_gradient_circle(scx, scy, size - (i * 0.5), settings.xhair_color or {0, 1, 0, 1}, xhair_color2, xhair_grad_anim, xhair_grad_speed, 64)
                end
            else
                for i = 0, thickness - 1 do
                    draw.circle(scx, scy, size + (i * 0.5), color, 64)
                    draw.circle(scx, scy, size - (i * 0.5), color, 64)
                end
            end

        elseif type == 3 then
            if outline then
                draw.circle_filled(scx, scy, size + 1, outline_color, 64)
            end
            if xhair_use_gradient then
                draw_gradient_circle_filled(scx, scy, size, settings.xhair_color or {0, 1, 0, 1}, xhair_color2, xhair_grad_anim, xhair_grad_speed, 64)
            else
                draw.circle_filled(scx, scy, size, color, 64)
            end
        elseif type == 5 then
            local r = size
            local rot_speed_jew = settings.xhair_rotate_speed or 2.0
            local rot_jew = t * rot_speed_jew

            local function pt(angle)
                local a = angle + rot_jew
                return scx + math.cos(a) * r, scy + math.sin(a) * r
            end

            local ax, ay = pt(-math.pi / 2)
            local bx, by = pt(math.pi / 6)
            local cx2, cy2 = pt(5 * math.pi / 6)

            local dx, dy = pt(math.pi / 2)
            local ex, ey = pt(-math.pi / 6)
            local fx, fy = pt(-5 * math.pi / 6)

            if outline then
                local o_thick = thickness + 2
                draw.line(ax, ay, bx, by, outline_color, o_thick)
                draw.line(bx, by, cx2, cy2, outline_color, o_thick)
                draw.line(cx2, cy2, ax, ay, outline_color, o_thick)
                draw.line(dx, dy, ex, ey, outline_color, o_thick)
                draw.line(ex, ey, fx, fy, outline_color, o_thick)
                draw.line(fx, fy, dx, dy, outline_color, o_thick)
            end

            draw.line(ax, ay, bx, by, color, thickness)
            draw.line(bx, by, cx2, cy2, color, thickness)
            draw.line(cx2, cy2, ax, ay, color, thickness)
            draw.line(dx, dy, ex, ey, color, thickness)
            draw.line(ex, ey, fx, fy, color, thickness)
            draw.line(fx, fy, dx, dy, color, thickness)
        elseif type == 6 then
            local half = size
            local rot_speed_hit = settings.xhair_rotate_speed or 2.0
            local ca, sa = math.cos(t * rot_speed_hit), math.sin(t * rot_speed_hit)

            local function rp(lx, ly)
                return scx + lx*ca - ly*sa, scy + lx*sa + ly*ca
            end

            local ccx, ccy = rp(0, 0)

            local tmx, tmy = rp(0, -half)
            local rmx, rmy = rp(half, 0)
            local bmx, bmy = rp(0, half)
            local lmx, lmy = rp(-half, 0)

            local trx, try = rp(half, -half)
            local brx, bry = rp(half, half)
            local blx, bly = rp(-half, half)
            local tlx, tly = rp(-half, -half)
            if outline then
                local ot = thickness + 2

                draw.line(ccx, ccy, tmx, tmy, outline_color, ot)
                draw.line(ccx, ccy, rmx, rmy, outline_color, ot)
                draw.line(ccx, ccy, bmx, bmy, outline_color, ot)
                draw.line(ccx, ccy, lmx, lmy, outline_color, ot)

                draw.line(tmx, tmy, trx, try, outline_color, ot)
                draw.line(rmx, rmy, brx, bry, outline_color, ot)
                draw.line(bmx, bmy, blx, bly, outline_color, ot)
                draw.line(lmx, lmy, tlx, tly, outline_color, ot)
            end

            draw.line(ccx, ccy, tmx, tmy, color, thickness)
            draw.line(ccx, ccy, rmx, rmy, color, thickness)
            draw.line(ccx, ccy, bmx, bmy, color, thickness)
            draw.line(ccx, ccy, lmx, lmy, color, thickness)

            draw.line(tmx, tmy, trx, try, color, thickness)
            draw.line(rmx, rmy, brx, bry, color, thickness)
            draw.line(bmx, bmy, blx, bly, color, thickness)
            draw.line(lmx, lmy, tlx, tly, color, thickness)
        end
    end

    function draw_world()
        if not settings.world_enabled or #cached_data.world == 0 then return end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local max_dist = settings.world_range
        for i = 1, #cached_data.world do
            local entity = cached_data.world[i]
            local dist = get_distance(entity.x, entity.y, entity.z, cam_x, cam_y, cam_z)
            if dist <= max_dist then
                local sx, sy, vis = utility.WorldToScreen(entity.x, entity.y, entity.z)
                if vis then
                    local color = menu.get_color(entity.color_key)
                    if color then
                        local text = format("%s [%dm]", entity.name, dist)
                        local tw = draw.get_text_size(text, settings.esp_text_size)
                        draw.text(sx - tw * 0.5, sy, text, color, settings.esp_text_size)
                    end
                end
            end
        end
    end

    local function draw_loot()
        if not settings.loot_enabled or #cached_data.loot == 0 then return end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local max_dist = settings.loot_range
        for i = 1, #cached_data.loot do
            local entity = cached_data.loot[i]
            local dist = get_distance(entity.x, entity.y, entity.z, cam_x, cam_y, cam_z)
            local unlimited = entity.color_key == "timed_crate" or entity.color_key == "care_package" or entity.color_key == "flycopter"
            if unlimited or dist <= max_dist then
                local sx, sy, vis = utility.WorldToScreen(entity.x, entity.y, entity.z)
                if vis then
                    local color = menu.get_color(entity.color_key)
                    if color then
                        local text = format("%s [%dm]", entity.name, dist)
                        local tw = draw.get_text_size(text, settings.esp_text_size)
                        draw.text(sx - tw * 0.5, sy, text, color, settings.esp_text_size)
                    end
                end
            end
        end
    end

    local function get_bounds(parts)
        local min_x, min_y, max_x, max_y = 10000, 10000, -10000, -10000
        local valid = false
        for k = 1, #parts do
            local data = parts[k]
            if data.part then
                local pos = data.part.Position
                if pos then
                    local px, py, pz = pos.X, pos.Y, pos.Z
                    local hx, hy, hz = data.hx, data.hy, data.hz
                    local corners = {
                        {px - hx, py - hy, pz - hz}, {px + hx, py - hy, pz - hz},
                        {px - hx, py + hy, pz - hz}, {px + hx, py + hy, pz - hz},
                        {px - hx, py - hy, pz + hz}, {px + hx, py - hy, pz + hz},
                        {px - hx, py + hy, pz + hz}, {px + hx, py + hy, pz + hz}
                    }
                    for c = 1, 8 do
                        local corner = corners[c]
                        local sx, sy, vis = utility.WorldToScreen(corner[1], corner[2], corner[3])
                        if vis then
                            valid = true
                            if sx < min_x then min_x = sx end
                            if sx > max_x then max_x = sx end
                            if sy < min_y then min_y = sy end
                            if sy > max_y then max_y = sy end
                        end
                    end
                end
            end
        end
        return valid and { x = min_x, y = min_y, w = max_x - min_x, h = max_y - min_y } or nil
    end

    local function draw_npcs()
        if not settings.npc_enabled then return end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local max_dist = settings.npc_range
        for i = 1, #cached_data.npcs do
            local npc = cached_data.npcs[i]
            if npc.is_soldier and not settings.world_soldier then goto continue_npc end
            if npc.head and npc.humanoid then
                local head_pos = npc.head.Position
                if head_pos then
                    local health = npc.humanoid.Health or 0
                    local max_health = npc.humanoid.MaxHealth or 100
                    if health > 0 then
                        local px, py, pz = 0, 0, 0
                        local ok = pcall(function() px, py, pz = head_pos.X, head_pos.Y, head_pos.Z end)
                        if not ok then goto continue_npc end
                        local dist = get_distance(px, py, pz, cam_x, cam_y, cam_z)
                        if dist <= max_dist then
                            if settings.npc_offscreen_arrows then
                                draw_offscreen_arrow(head_pos, settings.npc_offscreen_arrows_color, settings.npc_offscreen_radius, settings.npc_offscreen_size, settings.npc_offscreen_pulse, settings.npc_offscreen_distance, dist, settings.npc_offscreen_speed, settings.npc_offscreen_rainbow, settings.npc_offscreen_stacking)
                            end
                            local parts_array = {}
                            for _, part_data in pairs(npc.parts) do
                                parts_array[#parts_array + 1] = part_data
                            end
                            local bounds = get_bounds(parts_array)
                            if bounds then
                                if settings.npc_box_fill then
                                    draw_gradient_rect(bounds.x, bounds.y, bounds.w, bounds.h, settings.npc_box_fill_color1, settings.npc_box_fill_color2, settings.npc_box_fill_gradient, settings.npc_box_fill_rotation, settings.npc_box_fill_manual, settings.npc_box_fill_opacity)
                                end
                                if settings.npc_box_mode and settings.npc_box_mode > 0 then
                                    local color = settings.npc_box_color or {1, 1, 1, 1}
                                    if settings.npc_box_mode == 1 then
                                        draw.box(bounds.x, bounds.y, bounds.w, bounds.h, color, 0)
                                    elseif settings.npc_box_mode == 2 then
                                        local min_x, min_y, min_z = 1e9, 1e9, 1e9
                                        local max_x, max_y, max_z = -1e9, -1e9, -1e9
                                        local valid_parts = false
                                        for j = 1, #parts_array do
                                            local p = parts_array[j]
                                            if p and p.part and p.part.Position then
                                                local px, py, pz = p.part.Position.X, p.part.Position.Y, p.part.Position.Z
                                                local hx, hy, hz = p.hx, p.hy, p.hz
                                                min_x = math.min(min_x, px - hx)
                                                max_x = math.max(max_x, px + hx)
                                                min_y = math.min(min_y, py - hy)
                                                max_y = math.max(max_y, py + hy)
                                                min_z = math.min(min_z, pz - hz)
                                                max_z = math.max(max_z, pz + hz)
                                                valid_parts = true
                                            end
                                        end
                                        if valid_parts then
                                            local corners = {
                                                {min_x, min_y, min_z}, {max_x, min_y, min_z}, {min_x, max_y, min_z}, {max_x, max_y, min_z},
                                                {min_x, min_y, max_z}, {max_x, min_y, max_z}, {min_x, max_y, max_z}, {max_x, max_y, max_z}
                                            }
                                            local screen = {}
                                            for c = 1, 8 do
                                                local sx, sy, vis = utility.WorldToScreen(corners[c][1], corners[c][2], corners[c][3])
                                                if vis then screen[c] = {x = sx, y = sy} end
                                            end
                                            local edges = {{1,2},{1,3},{2,4},{3,4},{5,6},{5,7},{6,8},{7,8},{1,5},{2,6},{3,7},{4,8}}
                                            for e = 1, #edges do
                                                local e1, e2 = edges[e][1], edges[e][2]
                                                if screen[e1] and screen[e2] then
                                                    draw.line(screen[e1].x, screen[e1].y, screen[e2].x, screen[e2].y, color, 1)
                                                end
                                            end
                                        end
                                    elseif settings.npc_box_mode == 3 then
                                        local x, y, w, h = bounds.x, bounds.y, bounds.w, bounds.h
                                        local line_w = w * 0.25
                                        local line_h = h * 0.25
                                        draw.line(x, y, x + line_w, y, color, 1)
                                        draw.line(x, y, x, y + line_h, color, 1)
                                        draw.line(x + w, y, x + w - line_w, y, color, 1)
                                        draw.line(x + w, y, x + w, y + line_h, color, 1)
                                        draw.line(x, y + h, x + line_w, y + h, color, 1)
                                        draw.line(x, y + h, x, y + h - line_h, color, 1)
                                        draw.line(x + w, y + h, x + w - line_w, y + h, color, 1)
                                        draw.line(x + w, y + h, x + w, y + h - line_h, color, 1)
                                    end
                                end
                                if settings.npc_health then
                                    draw.health_bar(bounds.x, bounds.y, bounds.h, health, max_health)
                                end
                                local mid = bounds.x + bounds.w * 0.5
                                if settings.npc_name then
                                    local tw = draw.get_text_size(npc.name, settings.esp_text_size)
                                    draw.text(mid - tw * 0.5, bounds.y - (settings.esp_text_size + 2), npc.name, settings.npc_name_color, settings.esp_text_size)
                                end
                                if settings.npc_distance then
                                    local text = format("%dm", dist)
                                    local tw = draw.get_text_size(text, settings.esp_text_size - 2)
                                    draw.text(mid - tw * 0.5, bounds.y + bounds.h + 2, text, settings.npc_distance_color, settings.esp_text_size - 2)
                                end
                                if settings.npc_eyeray and npc.head then
                                    local head_pos = npc.head.Position
                                    local look_dir = npc.head.LookVector
                                    if head_pos and look_dir then
                                        local end_pos = head_pos + (look_dir * 1.5)
                                        local sx1, sy1, v1 = utility.WorldToScreen(head_pos.X, head_pos.Y, head_pos.Z)
                                        local sx2, sy2, v2 = utility.WorldToScreen(end_pos.X, end_pos.Y, end_pos.Z)
                                        if v1 and v2 then
                                            draw.line(sx1, sy1, sx2, sy2, settings.npc_eyeray_color, 1)
                                            draw.circle_filled(sx2, sy2, 1, settings.npc_eyeray_color)
                                        end
                                    end
                                end
                                if settings.npc_skeleton then
                                    local screen = {}
                                    for name, part_data in pairs(npc.parts) do
                                        if part_data.part then
                                            local pos = part_data.part.Position
                                            if pos then
                                                local bx, by, bv = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                                                if bv then screen[name] = { x = bx, y = by } end
                                            end
                                        end
                                    end
                                    for j = 1, #SKELETON_BONES do
                                        local pair = SKELETON_BONES[j]
                                        local a, b = screen[pair[1]], screen[pair[2]]
                                        if a and b then
                                            draw.line(a.x, a.y, b.x, b.y, settings.npc_skeleton_color, 1.5)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            ::continue_npc::
        end
        if settings.btr then
            for i = 1, #cached_data.btr do
                local btr = cached_data.btr[i]
                if btr.root and btr.humanoid then
                    local pos = btr.root.Position
                    if pos then
                        local health = btr.health or 0
                        local max_health = btr.max_health or 100
                        if health > 0 then
                            local dist = get_distance(pos.X, pos.Y, pos.Z, cam_x, cam_y, cam_z)
                            local sx, sy, vis = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                            if vis then
                                local text = format("BTR [%dm] [%d/%d]", dist, health, max_health)
                                local tw = draw.get_text_size(text, settings.esp_text_size)
                                draw.text(sx - tw * 0.5, sy, text, settings.btr_color, settings.esp_text_size)
                            end
                        end
                    end
                    ::continue_player::
                end
            end
        end
    end

    local function draw_base()
        if not settings.base_enabled or #cached_data.base == 0 then return end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local max_dist = settings.base_range

        for i = 1, #cached_data.base do
            local base = cached_data.base[i]
            if #base.parts > 0 then
                local first = base.parts[1]
                local dist = get_distance(first.x, first.y, first.z, cam_x, cam_y, cam_z)

                if dist <= max_dist then
                    local color = menu.get_color(base.color_key)

                    if settings.base_chams and color then
                        for k = 1, #base.parts do
                            local part = base.parts[k]
                            local px, py, pz = part.x, part.y, part.z
                            local hx, hy, hz = part.hx, part.hy, part.hz
                            local rx, ry, rz = part.rx or 1, part.ry or 0, part.rz or 0
                            local ux, uy, uz = part.ux or 0, part.uy or 1, part.uz or 0
                            local lx, ly, lz = part.lx or 0, part.ly or 0, part.lz or 1

                            local corners = {}
                            local signs = {
                                {-1, -1, -1}, {1, -1, -1}, {-1, 1, -1}, {1, 1, -1},
                                {-1, -1, 1}, {1, -1, 1}, {-1, 1, 1}, {1, 1, 1}
                            }

                            for c = 1, 8 do
                                local sx, sy, sz = signs[c][1], signs[c][2], signs[c][3]
                                local local_x, local_y, local_z = sx * hx, sy * hy, sz * hz
                                local wx = px + rx * local_x + ux * local_y - lx * local_z
                                local wy = py + ry * local_x + uy * local_y - ly * local_z
                                local wz = pz + rz * local_x + uz * local_y - lz * local_z
                                corners[c] = {wx, wy, wz}
                            end

                            local screen = {}
                            for c = 1, 8 do
                                local scx, scy, vis = utility.WorldToScreen(corners[c][1], corners[c][2], corners[c][3])
                                if vis then
                                    screen[c] = {x = scx, y = scy}
                                end
                            end

                            local edges = {
                                {1,2}, {1,3}, {2,4}, {3,4},
                                {5,6}, {5,7}, {6,8}, {7,8},
                                {1,5}, {2,6}, {3,7}, {4,8}
                            }

                            for e = 1, #edges do
                                local e1, e2 = edges[e][1], edges[e][2]
                                if screen[e1] and screen[e2] then
                                    draw.line(screen[e1].x, screen[e1].y, screen[e2].x, screen[e2].y, color, 1)
                                end
                            end
                        end
                    end

                    if settings.base_text then
                        local p = base.parts[1]
                        local sx, sy, vis = utility.WorldToScreen(
                            p.x,
                            p.y + p.hy + 0.25,
                            p.z
                        )

                        if vis then
                            local text = base.name

                            if settings.base_distance then
                                text = string.format("%s [%dm]", text, dist)
                            end

                            local color = settings.base_text_color or {1,1,1,1}
                            local tw = draw.get_text_size(text, settings.esp_text_size)

                            draw.text(
                                sx - tw * 0.5,
                                sy,
                                text,
                                color,
                                settings.esp_text_size
                            )
                        end
                    end
                end
            end
        end
    end

    local function draw_turret_range()
        if not settings.turret_range_esp then return end
        local turrets = cached_data.turrets
        if not turrets or #turrets == 0 then return end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local range_color = settings.turret_range_color or {1, 0.2, 0.2, 0.3}
        local segments = 32

        for i = 1, #turrets do
            local t = turrets[i]
            local dist = get_distance(t.x, t.y, t.z, cam_x, cam_y, cam_z)
            if dist > 2000 then goto continue_turret end

            local r = t.range
            local points = {}
            local all_visible = true
            for s = 0, segments - 1 do
                local angle = (s / segments) * 2 * math.pi
                local wx = t.x + cos(angle) * r
                local wz = t.z + sin(angle) * r
                local sx, sy, vis = utility.WorldToScreen(wx, t.y, wz)
                if vis then
                    points[#points + 1] = {x = sx, y = sy}
                else
                    all_visible = false
                end
            end

            if #points >= 2 then
                for s = 1, #points - 1 do
                    draw.line(points[s].x, points[s].y, points[s + 1].x, points[s + 1].y, range_color, 1.5)
                end
                if all_visible and #points == segments then
                    draw.line(points[#points].x, points[#points].y, points[1].x, points[1].y, range_color, 1.5)
                end
            end

            ::continue_turret::
        end
    end

    function draw_players()
        if not settings.player_esp_enabled then return end
        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local max_dist = settings.player_range

        for i = 1, #cached_data.players do
            local player = cached_data.players[i]
            if player.head and player.humanoid then
                local head_pos = player.head.Position
                if head_pos then
                    local health = player.humanoid.Health or 0
                    if health > 0 then
                        local px, py, pz = 0, 0, 0
                        local ok = pcall(function() px, py, pz = head_pos.X, head_pos.Y, head_pos.Z end)
                        if ok then
                            local dist = get_distance(px, py, pz, cam_x, cam_y, cam_z)
                            if dist <= max_dist then
                                local parts_array = {}
                                for _, part_data in pairs(player.parts) do
                                    parts_array[#parts_array + 1] = part_data
                                end

                                local bounds = get_bounds(parts_array)

                                local scale = 1.0
                                if dist > 30 then
                                    scale = math.max(0.4, 1.0 - (dist - 30) / 400)
                                end

                                local draw_x, draw_y = 0, 0
                                local has_bounds = false

                                if bounds then
                                    draw_x = bounds.x + bounds.w + (4 * scale)
                                    draw_y = bounds.y + (bounds.h * 0.1)
                                    has_bounds = true
                                else

                                    local h_sx, h_sy, h_vis = utility.WorldToScreen(px, py, pz)
                                    if h_vis then
                                        draw_x = h_sx + (20 * scale)
                                        draw_y = h_sy
                                        has_bounds = true
                                    end
                                end

                                if has_bounds then
                                    draw_y = draw_y + (settings.player_flags_y or 0) * scale
                                    local mid = bounds and (bounds.x + bounds.w * 0.5) or 0
                                    local text_size = math.max(6, math.floor((settings.esp_text_size - 2) * scale))

                                    local bottom_offset = (settings.player_held_item_y or 0) * scale
                                    if settings.player_held_item and player.held_item and bounds then
                                        local text = player.held_item
                                        local tw = draw.get_text_size(text, text_size)
                                        draw.text(mid - tw * 0.5, bounds.y + bounds.h + bottom_offset, text, settings.player_held_item_color, text_size)
                                        bottom_offset = bottom_offset + text_size
                                    end

                                    if settings.player_flags then
                                        local flags = {}

                                        local speed = 0
                                        if player.root_part then
                                            local ok_v, vel = pcall(function() return player.root_part.Velocity end)
                                            if ok_v and vel then
                                                speed = sqrt(vel.X * vel.X + vel.Z * vel.Z)
                                            end
                                        end

                                        if speed < 1 then
                                            table.insert(flags, "[IDLE]")
                                        elseif speed > 15 then
                                            table.insert(flags, "[SPRINTING]")
                                        else
                                            table.insert(flags, "[WALKING]")
                                        end

                                        local is_mod = false
                                        if player.UserId and (target_set[player.UserId] or target_set[tostring(player.UserId)]) then
                                            is_mod = true
                                        end

                                        if is_mod then
                                            table.insert(flags, "[MOD]")
                                        end

                                        if player.is_vip then
                                            table.insert(flags, "[VIP]")
                                        end

                                        local flag_offset = 0
                                        for _, flag_text in ipairs(flags) do
                                            local color = settings.player_flags_color
                                            if flag_text == "[MOD]" then
                                                color = {1, 0, 0, 1}
                                            elseif flag_text == "[VIP]" then
                                                color = {1, 0.8, 0, 1}
                                            end
                                            draw.text(draw_x, draw_y + flag_offset, flag_text, color, text_size)
                                            flag_offset = flag_offset + text_size
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    local function draw_raids()
        if not settings or not settings.raid_esp_enabled then return end

        local now = tick()
        local cam_pos = Vector3.new(cached_data.camera_x, cached_data.camera_y, cached_data.camera_z)

        if DEBUG_MODE and #cached_data.raids > 0 then
            draw.text(10, 100, "RAID COUNT: " .. #cached_data.raids, {1, 1, 1, 1}, 14)
        end

        for i = 1, #cached_data.projectiles do
            local proj = cached_data.projectiles[i]
            local dist = (proj.pos - cam_pos).Magnitude
            if dist <= settings.raid_range then
                local sx, sy, vis = utility.WorldToScreen(proj.pos.X, proj.pos.Y, proj.pos.Z)
                    if vis then
                        local font_size = settings.esp_text_size or 14
                        local color = {1, 0.2, 0.2, 1}
                        local lines = {
                            string.format("[%s]", proj.name),
                            string.format("[%.0fm]", dist)
                        }

                        local total_h = #lines * (font_size + 2)
                        local start_y = sy - (total_h / 2)

                        for idx, line_text in ipairs(lines) do
                            local lw, lh = draw.get_text_size(line_text, font_size)
                            draw.text(sx - lw/2, start_y + (idx-1) * (font_size + 2), line_text, color, font_size)
                        end

                        draw.box(sx - 5, sy - 5, 10, 10, color, 0)
                    end
            end
        end

        for i = #cached_data.raids, 1, -1 do
            local cl = cached_data.raids[i]

            if (now - cl.last_update) > 600000 then
                table.remove(cached_data.raids, i)
            else
                local dist = (cl.center - cam_pos).Magnitude
                if dist <= settings.raid_range then
                    local sx, sy, vis = utility.WorldToScreen(cl.center.X, cl.center.Y, cl.center.Z)
                    if vis then
                        local time_since = math.floor((now - cl.last_update) / 1000)
                        local last_type = cl.items[#cl.items].type or "Explosion"
                        local font_size = settings.esp_text_size or 14
                        local color = settings.raid_esp_enabled_color or {1, 0.5, 0, 1}

                        local lines = {
                            string.format("Potential Raid (%d items)", cl.count),
                            string.format("Last: %s", last_type),
                            string.format("Updated %ds ago", time_since),
                            string.format("[%.0fm]", dist)
                        }

                        local total_h = #lines * (font_size + 2)
                        local start_y = sy - (total_h / 2)

                        for idx, line_text in ipairs(lines) do
                            local lw, lh = draw.get_text_size(line_text, font_size)
                            draw.text(sx - lw/2, start_y + (idx-1) * (font_size + 2), line_text, color, font_size)
                        end
                    end
                end
            end
        end
    end

    function draw_inventory()
        if not settings.inventory_enabled then return end
        local scx, scy = get_screen_center()
        local best_player = nil
        local best_fov = 200
        for i = 1, #cached_data.inventory do
            local player = cached_data.inventory[i]
            local sx, sy, vis = utility.WorldToScreen(player.head_x, player.head_y, player.head_z)
            if vis then
                local dx = sx - scx
                local dy = sy - scy
                local fov = sqrt(dx * dx + dy * dy)
                if fov < best_fov then
                    best_fov = fov
                    best_player = player
                end
            end
        end
        if not best_player then return end

        local hp, max_hp = 0, 100
        if best_player.humanoid then
            pcall(function()
                hp = best_player.humanoid.Health or 0
                max_hp = best_player.humanoid.MaxHealth or 100
            end)
        end

        local items = {}
        if best_player.held_item then
            items[#items + 1] = { text = "Holding: " .. best_player.held_item, is_held = true }
        end
        if #best_player.clothing > 0 then
            for j = 1, #best_player.clothing do
                items[#items + 1] = { text = best_player.clothing[j], is_held = false }
            end
        end
        if #items == 0 then
            items[1] = { text = "No Equipment", is_held = false }
        end

        local font_size = settings.inventory_text_size or settings.esp_text_size or 14
        local name_font_size = font_size + 4
        local color = settings.inventory_color or {1, 1, 1, 1}
        local held_color = settings.inventory_held_color or {1, 0, 0, 1}
        local name_color = settings.inventory_name_color or {1, 1, 1, 1}
        local start_y = scy + (settings.aimbot_fov or 100) + 35 + (settings.inventory_y_offset or 0)

        local title = "[ " .. best_player.name .. " ]"
        local title_w, title_h = draw.get_text_size(title, name_font_size)

        local hp_text = string.format("HP: %d / %d", math.ceil(hp), math.ceil(max_hp))
        local hp_text_w, hp_text_h = draw.get_text_size(hp_text, font_size)
        local hp_ratio = max_hp > 0 and clamp(hp / max_hp, 0, 1) or 0
        local hp_bar_h = 4

        local padding = 6
        local item_spacing = 10
        local total_w = 0
        local max_h = title_h

        local item_sizes = {}
        for _, item_info in ipairs(items) do
            local w, h = draw.get_text_size(item_info.text, font_size)
            table.insert(item_sizes, {w = w, h = h, text = item_info.text, is_held = item_info.is_held})
            total_w = total_w + w + item_spacing
            if h > max_h then max_h = h end
        end
        if total_w > 0 then total_w = total_w - item_spacing end

        local content_w = math.max(title_w, math.max(total_w, hp_text_w))
        local bg_w = content_w + (padding * 2)
        local bg_h = title_h + hp_text_h + hp_bar_h + max_h + (padding * 5)

        local bg_x = scx - (bg_w / 2)
        local bg_y = start_y

        draw.rect_filled(bg_x, bg_y, bg_w, bg_h, {0, 0, 0, 0.5})
        draw.rect(bg_x, bg_y, bg_w, bg_h, {0, 0, 0, 1}, 1)

        draw.text(scx - title_w/2, bg_y + padding, title, name_color, name_font_size)

        local hp_y = bg_y + padding + title_h + padding
        local hp_color = hp_ratio > 0.6 and {0.3, 0.9, 0.3, 1} or (hp_ratio > 0.3 and {0.9, 0.9, 0.2, 1} or {0.9, 0.2, 0.2, 1})
        draw.text(scx - hp_text_w/2, hp_y, hp_text, hp_color, font_size)

        local bar_y = hp_y + hp_text_h + 2
        local bar_w = content_w
        local bar_x = scx - bar_w / 2
        draw.rect_filled(bar_x, bar_y, bar_w, hp_bar_h, {0.2, 0.2, 0.2, 0.8}, 0)
        draw.rect_filled(bar_x, bar_y, bar_w * hp_ratio, hp_bar_h, hp_color, 0)

        local current_x = scx - (total_w / 2)
        local item_y = bar_y + hp_bar_h + padding

        for _, item_data in ipairs(item_sizes) do
            local draw_color = item_data.is_held and held_color or color
            draw.text(current_x, item_y, item_data.text, draw_color, font_size)
            current_x = current_x + item_data.w + item_spacing
        end
    end

    function draw_mods()
        if not settings.mod_detector_enabled then return end

        local mods = cached_data.mods
        local has_mods = #mods > 0

        local items = {}

        if not has_mods then
            items[1] = "Status: SAFE"
            items[2] = "No players detected from list"
        else
            items[1] = "Status: DETECTED"
            local max_show = settings.moddet_max_list or 6
            for i = 1, math.min(#mods, max_show) do
                local m = mods[i]
                items[#items + 1] = string.format("> %s [%s]", m.name, m.role)
            end
            if #mods > max_show then
                items[#items + 1] = string.format("... and %d more", #mods - max_show)
            end
        end

        if #items > 0 and draw and draw.window then
            draw.window(10, 350, "mod_detector", "STAFF DETECTOR", items)
        end
    end

    local function draw_keybinds_arraylist()
        local keys_to_check = {
            { id = "aimbot_enabled", name = "Aimbot" },
            { id = "aimbot_players", name = "Target Players" },
            { id = "aimbot_npcs", name = "Target NPCs" },
            { id = "world_enabled", name = "World ESP" },
            { id = "loot_enabled", name = "Loot ESP" },
            { id = "npc_enabled", name = "NPC ESP" },
            { id = "base_enabled", name = "Base ESP" },
            { id = "player_esp_enabled", name = "Player ESP" },
            { id = "xhair_enabled", name = "Crosshair" },
            { id = "mod_detector_enabled", name = "Staff Detector" },
            { id = "inventory_enabled", name = "Inventory Viewer" },
            { id = "fullbright_enabled", name = "Fullbright" },
            { id = "spider_enabled", name = "Spider Climb" },
            { id = "slowfall_enabled", name = "Slowfall" },
            { id = "map_enabled", name = "Minimap Radar" },
            { id = "fullbright_enabled_bind", name = "Fullbright Toggle" },
            { id = "waypoints_enabled", name = "Waypoints" },
            { id = "raid_esp_enabled", name = "Raid ESP" },
            { id = "omnisprint_enabled", name = "Omnisprint" },
            { id = "noclip_enabled", name = "Noclip" },
            { id = "recoil_enabled", name = "Recoil Control" },
            { id = "desync_enabled", name = "Desync" }
        }

        local show_inactive = settings.arraylist_show_inactive or false
        local keybind_items = {}
        for _, info in ipairs(keys_to_check) do
            local key = menu.get_key(info.id)
            if key and key > 0 then
                local is_enabled = menu.get(info.id)
                local status = is_enabled and "ON" or "OFF"
                local key_name = get_key_name(key)

                if is_enabled then
                    if info.id == "aimbot_players" and settings.aimbot_player_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "aimbot_npcs" and settings.aimbot_npc_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "spider_enabled" and settings.spider_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "slowfall_enabled" and settings.slowfall_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "omnisprint_enabled" and settings.omnisprint_modeValue == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "noclip_enabled" and settings.noclip_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "desync_enabled" and settings.desync_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    end
                end

                local is_active = (status == "ON" or status == "ACTIVE")
                if not is_active and not show_inactive then goto continue_arraylist end

                local display_text = info.name
                if status ~= "ON" then
                    display_text = display_text .. " " .. status
                end

                local tw, th = draw.get_text_size(display_text, settings.arraylist_text_size or 13)
                table.insert(keybind_items, {
                    name = info.name,
                    text = display_text,
                    text_width = tw,
                    text_height = th,
                    status = status,
                    is_active = is_active
                })
            end
            ::continue_arraylist::
        end

        if #keybind_items == 0 then return end

        table.sort(keybind_items, function(a, b)
            if a.is_active ~= b.is_active then
                return a.is_active
            end
            return a.text_width > b.text_width
        end)

        local right_edge = settings.arraylist_x or 1500
        local start_y = settings.arraylist_y or 200
        local text_size = settings.arraylist_text_size or 13
        local item_spacing = settings.arraylist_item_spacing or 2
        local bg_color = settings.arraylist_bg_color or {0.05, 0.05, 0.05, 0.95}
        local text_color = settings.arraylist_text_color or {1, 1, 1, 1}
        local active_color = settings.arraylist_active_color or {0.2, 0.8, 0.4, 1}
        local inactive_color = settings.arraylist_inactive_color or {0.5, 0.5, 0.5, 0.7}

        local side_bar_width = 2
        local h_padding = 6
        local v_padding = 2
        local row_height = text_size + v_padding * 2

        local mouse_x, mouse_y = 0, 0
        if utility and utility.get_mouse_pos then
            mouse_x, mouse_y = utility.get_mouse_pos()
        elseif input and input.get_screen_center then
            local cx, cy = input.get_screen_center()
            mouse_x, mouse_y = cx, cy
        end

        local total_height = #keybind_items * (row_height + item_spacing)
        local max_width = keybind_items[1].text_width + h_padding * 2 + side_bar_width
        local drag_left = right_edge - max_width
        local is_mouse_in_area = mouse_x >= drag_left and mouse_x <= right_edge and mouse_y >= start_y and mouse_y <= start_y + total_height

        if input.is_key_down(0x01) then
            if is_mouse_in_area and not arraylist_drag_state.is_dragging then
                arraylist_drag_state.is_dragging = true
                arraylist_drag_state.drag_offset_x = mouse_x - right_edge
                arraylist_drag_state.drag_offset_y = mouse_y - start_y
            end
        else
            if arraylist_drag_state.is_dragging then
                arraylist_drag_state.is_dragging = false
            end
        end

        if arraylist_drag_state.is_dragging then
            right_edge = mouse_x - arraylist_drag_state.drag_offset_x
            start_y = mouse_y - arraylist_drag_state.drag_offset_y
            settings.arraylist_x = right_edge
            settings.arraylist_y = start_y
            menu.set("arraylist_x", right_edge)
            menu.set("arraylist_y", start_y)
        end

        local current_y = start_y
        for i, item in ipairs(keybind_items) do
            local row_width = item.text_width + h_padding * 2 + side_bar_width
            local row_x = right_edge - row_width

            draw.rect_filled(row_x, current_y, row_width, row_height, bg_color, 0)

            local bar_color = item.is_active and active_color or inactive_color
            draw.rect_filled(right_edge - side_bar_width, current_y, side_bar_width, row_height, bar_color, 0)

            local item_text_color = item.is_active and text_color or inactive_color
            draw.text(row_x + h_padding, current_y + v_padding, item.text, item_text_color, text_size)

            current_y = current_y + row_height + item_spacing

            if i < #keybind_items then
                local next_width = keybind_items[i + 1].text_width + h_padding * 2 + side_bar_width
                local next_x = right_edge - next_width
                if next_x > row_x then
                    draw.rect_filled(row_x, current_y, next_x - row_x, item_spacing, bg_color, 0)
                end
            end
        end
    end

    local function draw_keybinds()
        if not settings.keybind_window_enabled then return end

        if settings.arraylist_style_enabled then
            draw_keybinds_arraylist()
        end

        if not settings.gui_style_enabled then
            return
        end

        local keys_to_check = {
            { id = "aimbot_enabled", name = "Aimbot" },
            { id = "aimbot_players", name = "Target Players" },
            { id = "aimbot_npcs", name = "Target NPCs" },
            { id = "world_enabled", name = "World ESP" },
            { id = "loot_enabled", name = "Loot ESP" },
            { id = "npc_enabled", name = "NPC ESP" },
            { id = "base_enabled", name = "Base ESP" },
            { id = "player_esp_enabled", name = "Player ESP" },
            { id = "xhair_enabled", name = "Crosshair" },
            { id = "mod_detector_enabled", name = "Staff Detector" },
            { id = "inventory_enabled", name = "Inventory Viewer" },
            { id = "fullbright_enabled", name = "Fullbright" },
            { id = "spider_enabled", name = "Spider Climb" },
            { id = "slowfall_enabled", name = "Slowfall" },
            { id = "map_enabled", name = "Minimap Radar" },
            { id = "fullbright_enabled_bind", name = "Fullbright Toggle" },
            { id = "waypoints_enabled", name = "Waypoints" },
            { id = "raid_esp_enabled", name = "Raid ESP" },
            { id = "omnisprint_enabled", name = "Omnisprint" },
            { id = "noclip_enabled", name = "Noclip" },
            { id = "recoil_enabled", name = "Recoil Control" },
            { id = "desync_enabled", name = "Desync" }
        }

        local gui_show_inactive = settings.gui_show_inactive or false
        local keybind_items = {}
        for _, info in ipairs(keys_to_check) do
            local key = menu.get_key(info.id)
            if key and key > 0 then
                local is_enabled = menu.get(info.id)
                local status = is_enabled and "ON" or "OFF"
                local key_name = get_key_name(key)

                if is_enabled then
                    if info.id == "aimbot_players" and settings.aimbot_player_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "aimbot_npcs" and settings.aimbot_npc_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "spider_enabled" and settings.spider_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "slowfall_enabled" and settings.slowfall_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "omnisprint_enabled" and settings.omnisprint_modeValue == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "noclip_enabled" and settings.noclip_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    elseif info.id == "desync_enabled" and settings.desync_mode == 1 then
                        status = input.is_key_down(key) and "ACTIVE" or "HOLD"
                    end
                end

                local is_active = (status == "ON" or status == "ACTIVE")
                if not is_active and not gui_show_inactive then goto continue_gui end

                table.insert(keybind_items, {
                    name = info.name,
                    key = key_name,
                    status = status,
                    is_active = is_active
                })
            end
            ::continue_gui::
        end

        if #keybind_items == 0 then return end

        table.sort(keybind_items, function(a, b)
            if a.is_active ~= b.is_active then
                return a.is_active
            end
            return false
        end)

        local x = settings.keybind_list_x or 1500
        local y = settings.keybind_list_y or 200
        local padding = settings.keybind_list_padding or 10
        local text_size = settings.keybind_list_text_size or 14
        local bg_color = settings.keybind_list_bg_color or {0.1, 0.1, 0.1, 0.9}
        local text_color = settings.keybind_list_text_color or {1, 1, 1, 1}
        local accent_color = settings.keybind_list_accent_color or {0.3, 0.6, 1, 1}
        local gui_active_color = settings.gui_active_color or {0.3, 0.9, 0.3, 1}
        local gui_inactive_color = settings.gui_inactive_color or {0.8, 0.2, 0.2, 0.8}

        local header_text = "KEYBINDS"
        local header_w, header_h = draw.get_text_size(header_text, text_size + 2)

        local row_height = text_size + 6
        local total_height = header_h + padding * 2 + (#keybind_items * row_height) + padding

        local max_name_width = 0
        local max_key_width = 0
        local max_status_width = 0

        for _, item in ipairs(keybind_items) do
            local name_w, _ = draw.get_text_size(item.name, text_size)
            local key_w, _ = draw.get_text_size(item.key, text_size)
            local status_w, _ = draw.get_text_size(item.status, text_size)

            if name_w > max_name_width then max_name_width = name_w end
            if key_w > max_key_width then max_key_width = key_w end
            if status_w > max_status_width then max_status_width = status_w end
        end

        local total_width = padding * 3 + max_name_width + max_key_width + max_status_width + 30

        local mouse_x, mouse_y = 0, 0
        if utility and utility.get_mouse_pos then
            mouse_x, mouse_y = utility.get_mouse_pos()
        elseif input and input.get_screen_center then
            local cx, cy = input.get_screen_center()
            mouse_x, mouse_y = cx, cy
        end

        local header_height = header_h + padding * 2 + 5
        local is_mouse_in_header = mouse_x >= x and mouse_x <= x + total_width and mouse_y >= y and mouse_y <= y + header_height

        if input.is_key_down(0x01) then
            if is_mouse_in_header and not keybind_drag_state.is_dragging then
                keybind_drag_state.is_dragging = true
                keybind_drag_state.drag_offset_x = mouse_x - x
                keybind_drag_state.drag_offset_y = mouse_y - y
            end
        else
            if keybind_drag_state.is_dragging then
                keybind_drag_state.is_dragging = false
            end
        end

        if keybind_drag_state.is_dragging then
            x = mouse_x - keybind_drag_state.drag_offset_x
            y = mouse_y - keybind_drag_state.drag_offset_y
            settings.keybind_list_x = x
            settings.keybind_list_y = y
            menu.set("keybind_list_x", x)
            menu.set("keybind_list_y", y)
        end

        draw.rect_filled(x, y, total_width, total_height, bg_color, 0)
        draw.rect(x, y, total_width, total_height, accent_color, 0, 1)

        local header_bg_color = {accent_color[1] * 0.2, accent_color[2] * 0.2, accent_color[3] * 0.2, 0.95}
        draw.rect_filled(x, y, total_width, header_height, header_bg_color, 0)
        draw.rect(x, y, total_width, header_height, accent_color, 0, 2)

        local indicator_size = 4
        local indicator_spacing = 8
        local indicator_start_x = x + total_width / 2 - (indicator_spacing * 2)
        local indicator_y = y + 6
        for i = 0, 2 do
            local ix = indicator_start_x + i * indicator_spacing
            draw.rect_filled(ix, indicator_y, indicator_size, indicator_size, {accent_color[1] * 0.5, accent_color[2] * 0.5, accent_color[3] * 0.5, 0.8}, 2)
        end

        local header_x = x + padding
        local header_y = y + padding + 8
        draw.text(header_x, header_y, header_text, {1, 1, 1, 1}, text_size + 2)

        local row_y = header_y + header_h + padding
        for i, item in ipairs(keybind_items) do
            local name_x = x + padding
            local key_x = name_x + max_name_width + 20
            local status_x = key_x + max_key_width + 20

            local status_color = item.is_active and gui_active_color or gui_inactive_color
            local name_color = item.is_active and text_color or gui_inactive_color

            draw.text(name_x, row_y, item.name, name_color, text_size)
            draw.text(key_x, row_y, "[" .. item.key .. "]", name_color, text_size)
            draw.text(status_x, row_y, item.status, status_color, text_size)

            row_y = row_y + row_height
        end
    end

    local function draw_events_list()
        if not settings.events_window_enabled then return end

        local event_names = {}
        local seen_display_strings = {}

        for _, data in pairs(cached_data.events) do
            local display_str = data.name .. " - [" .. data.location .. "]"
            if not seen_display_strings[display_str] then
                seen_display_strings[display_str] = true
                event_names[#event_names + 1] = display_str
            end
        end

        table.sort(event_names)

        if #event_names > 0 then
            local x = settings.events_window_x or 1500
            local y = settings.events_window_y or 400

            draw.window(x, y, "events_list", " EVENTS ", event_names)

            if input and input.is_key_down(VK_LBUTTON) then
                local mx, my = utility.get_mouse_pos()
                local font_size = settings.esp_text_size or 14
                local title_size = font_size + 2
                local padding = 10
                local title_height = title_size + 8

                local max_w = 0
                local tw, th = draw.get_text_size(" EVENTS ", title_size)
                max_w = tw
                for i = 1, #event_names do
                    local iw, ih = draw.get_text_size(event_names[i], font_size)
                    if iw > max_w then max_w = iw end
                end
                local w = max_w + (padding * 2)

                if not cached_data.dragging_events and point_in_rect(mx, my, x, y, w, title_height) then
                    cached_data.dragging_events = true
                    cached_data.drag_offset_x = x - mx
                    cached_data.drag_offset_y = y - my
                end

                if cached_data.dragging_events then
                    local nx, ny = mx + cached_data.drag_offset_x, my + cached_data.drag_offset_y
                    menu.set("events_window_x", nx)
                    menu.set("events_window_y", ny)
                end
            else
                cached_data.dragging_events = false
            end
        end
    end

    local function scan_events()
        local found_set = {}

        local function determine_location(obj, pos)
            local name = obj.Name
            local parent = obj.Parent

            local extra_info = ""
            if name == "Timed Crate" or (parent and parent.Name == "Timed Crate") then
                local text_label = obj:FindFirstDescendant("TextLabel")
                if text_label and text_label:IsA("TextLabel") then
                    local text = text_label.Text
                    if text and text ~= "" then
                        extra_info = " (" .. text .. ")"
                    end
                end
            end

            local current = parent
            while current and current ~= game.Workspace do
                local c_name = current.Name
                if c_name ~= name and
                    c_name ~= "Events" and
                    c_name ~= "Folder" and
                    c_name ~= "Models" and
                    c_name ~= "NPCs" and
                    c_name ~= "World" and
                    c_name ~= "Loners" and
                    c_name ~= "Bases" and
                    c_name ~= "Timed Crate" and
                    c_name ~= "Care Package" and
                    not c_name:find("Model") then
                    return c_name .. extra_info
                end
                current = current.Parent
            end

            if pos then
                local loc = get_nearest_location(pos.X, pos.Y, pos.Z)
                if loc ~= "Unknown" then
                    return loc .. extra_info
                end
            end

            return "Unknown" .. extra_info
        end

        if game_folders.events then
            local children = game_folders.events:GetChildren()
            for i = 1, #children do
                local child = children[i]
                if child and (child:IsA("Model") or child:IsA("BasePart")) then
                    local pos = (child:IsA("Model") and child.PrimaryPart and child.PrimaryPart.Position) or (child:IsA("BasePart") and child.Position) or find_first_part(child) and find_first_part(child).Position
                    local loc = determine_location(child, pos)
                    found_set[child] = { name = child.Name, location = loc }
                end
            end
        end

        if game_folders.bases then
            local loners = game_folders.bases:FindFirstChild("Loners")
            if loners then
                local tc_folder = loners:FindFirstChild("Timed Crate")
                if tc_folder then
                    local crates = tc_folder:GetChildren()
                    for i = 1, #crates do
                        local crate = crates[i]
                        if crate:IsA("Model") then
                            local pos = (crate.PrimaryPart and crate.PrimaryPart.Position) or find_first_part(crate) and find_first_part(crate).Position
                            local loc = determine_location(crate, pos)
                            found_set[crate] = { name = "Timed Crate", location = loc }
                        end
                    end
                end
                local cp_folder = loners:FindFirstChild("Care Package")
                if cp_folder then
                    local packages = cp_folder:GetChildren()
                    for i = 1, #packages do
                        local package = packages[i]
                        if package:IsA("Model") then
                            local pos = (package.PrimaryPart and package.PrimaryPart.Position) or find_first_part(package) and find_first_part(package).Position
                            local loc = determine_location(package, pos)
                            found_set[package] = { name = "Care Package", location = loc }
                        end
                    end
                end
            end
        end

        if game_folders.military then
            local boss_names = { ["Boris"] = true, ["Bruno"] = true, ["Brutus"] = true }
            local monuments = game_folders.military:GetChildren()
            for i = 1, #monuments do
                local mon = monuments[i]
                local npcs = mon:GetChildren()
                for j = 1, #npcs do
                    local npc = npcs[j]
                    if npc:IsA("Model") and boss_names[npc.Name] then
                        local humanoid = npc:FindFirstChildOfClass("Humanoid")
                        if humanoid and humanoid.Health > 0 then
                            local pos = (npc.PrimaryPart and npc.PrimaryPart.Position) or find_first_part(npc) and find_first_part(npc).Position
                            local loc = determine_location(npc, pos)
                            found_set[npc] = { name = npc.Name, location = loc }
                        end
                    end
                end
            end
        end

        for obj, data in pairs(found_set) do

            if cached_data.events[obj] then
                cached_data.events[obj].location = data.location
            else
                cached_data.events[obj] = data

                if not cached_data.notified_events[data.name] then
                    cached_data.notified_events[data.name] = true
                    safe_notify("New Event: " .. data.name .. " - [" .. data.location .. "]", "info")
                end
            end
        end

        for obj, _ in pairs(cached_data.events) do
            if not found_set[obj] then
                cached_data.events[obj] = nil
            end
        end
    end

    local function is_target_valid(target)
        if not target then return false end
        local health = 0
        local exists = false
        pcall(function()
            if target.humanoid and target.humanoid.Parent then
                health = target.humanoid.Health
                exists = true
            end
        end)
        return exists and health > 0
    end

    local function get_local_weapon_stats()
        local lp = game.LocalPlayer
        if not lp or not lp.Character then return nil end

        local held_item_name = nil
        local held_item_obj = nil

        local ok_c, char_children = pcall(function() return lp.Character:GetChildren() end)
        if ok_c and char_children then
            for i = 1, #char_children do
                local child = char_children[i]
                if child and WEAPON_ITEMS[child.Name] then
                    held_item_name = child.Name
                    held_item_obj = child
                    break
                end
            end
        end

        if not held_item_name then
            local viewmodels = game.Workspace:FindFirstChild("Viewmodels")
            if viewmodels then
                local ok_v, children = pcall(function() return viewmodels:GetChildren() end)
                if ok_v and children then
                    for i = 1, #children do
                        local vm = children[i]
                        if vm and vm.Name == "Viewmodel" then
                            local ok_vm, vm_children = pcall(function() return vm:GetChildren() end)
                            if ok_vm and vm_children then
                                for j = 1, #vm_children do
                                    local item = vm_children[j]
                                    if item and item.ClassName == "Model" and WEAPON_ITEMS[item.Name] then
                                        held_item_name = item.Name
                                        held_item_obj = item
                                        break
                                    end
                                end
                            end
                        end
                        if held_item_name then break end
                    end
                end
            end
        end

        if held_item_name then

            local speed, gravity
            pcall(function()
                speed = held_item_obj:GetAttribute("BulletSpeed") or held_item_obj:GetAttribute("MuzzleVelocity")
                gravity = held_item_obj:GetAttribute("BulletGravity") or held_item_obj:GetAttribute("ProjectileGravity")
            end)

            if speed then
                return { speed = speed, gravity = gravity or 35 }
            end

            return WEAPON_STATS[held_item_name]
        end

        return nil
    end

    local function get_held_item_name_robust()
        local lp = game.LocalPlayer
        if not lp or not lp.Character then return "Unknown" end

        local held_item_name = "Unknown"

        local ok_c, char_children = pcall(function() return lp.Character:GetChildren() end)
        if ok_c and char_children then
            for i = 1, #char_children do
                local child = char_children[i]
                if child and WEAPON_ITEMS[child.Name] then
                    return child.Name
                end

                if child and child:IsA("Tool") then
                    held_item_name = child.Name
                end
            end
        end

        if held_item_name ~= "Unknown" then return held_item_name end

        local viewmodels = game.Workspace:FindFirstChild("Viewmodels")
        if viewmodels then
            local ok_v, children = pcall(function() return viewmodels:GetChildren() end)
            if ok_v and children then
                for i = 1, #children do
                    local vm = children[i]
                    if vm and vm.Name == "Viewmodel" then
                        local ok_vm, vm_children = pcall(function() return vm:GetChildren() end)
                        if ok_vm and vm_children then
                            for j = 1, #vm_children do
                                local item = vm_children[j]
                                if item and item.ClassName == "Model" and WEAPON_ITEMS[item.Name] then
                                    return item.Name
                                end
                            end
                        end
                    end
                end
            end
        end

        return held_item_name
    end

    local function update_bullet_tracers()
        if not settings.bullet_tracer_enabled then
            if #bullet_tracers > 0 then bullet_tracers = {} end
            return
        end

        local now = tick()
        local lifetime_ms = (settings.bullet_tracer_lifetime or 0.5) * 1000

        local i = 1
        while i <= #bullet_tracers do
            local tr = bullet_tracers[i]
            if now - tr.created > lifetime_ms then
                table.remove(bullet_tracers, i)
            else
                i = i + 1
            end
        end
    end

    local function draw_bullet_tracers()
        if not settings.bullet_tracer_enabled or #bullet_tracers == 0 then return end

        local now = tick()
        local color = settings.bullet_tracer_color or {1, 0.6, 0.2, 1}
        local thickness = settings.bullet_tracer_thickness or 2
        local num_segs = settings.bullet_tracer_segments or 15
        local lifetime_ms = (settings.bullet_tracer_lifetime or 0.5) * 1000
        local bt_use_gradient = settings.bullet_tracer_gradient_enabled and settings.bullet_tracer_gradient_color2
        local bt_color2 = settings.bullet_tracer_gradient_color2
        local bt_grad_anim = settings.bullet_tracer_gradient_anim or 0
        local bt_grad_speed = settings.bullet_tracer_gradient_speed or 1.0

        for _, tr in ipairs(bullet_tracers) do
            local elapsed_ms = now - tr.created
            local alpha = 1.0 - (elapsed_ms / lifetime_ms)
            if alpha <= 0 then goto next_tracer end

            local prev_sx, prev_sy, prev_vis = nil, nil, false
            local cr, cg, cb, ca = color[1], color[2], color[3], color[4] or 1
            local arc_peak = 0.5 * tr.gravity * tr.flight_time * tr.flight_time

            for i = 0, num_segs do
                local u = i / num_segs
                local px = tr.ox + (tr.tx - tr.ox) * u
                local py = tr.oy + (tr.ty - tr.oy) * u + arc_peak * u * (1 - u)
                local pz = tr.oz + (tr.tz - tr.oz) * u

                local sx, sy, vis = draw.world_to_screen(px, py, pz)

                if i > 0 and vis and prev_vis then
                    local seg_alpha = (0.3 + 0.7 * u) * alpha * ca
                    if bt_use_gradient then
                        local gc = get_gradient_line_color(color, bt_color2, bt_grad_anim, bt_grad_speed, u)
                        draw.line(prev_sx, prev_sy, sx, sy, {gc[1], gc[2], gc[3], seg_alpha}, thickness)
                    else
                        draw.line(prev_sx, prev_sy, sx, sy, {cr, cg, cb, seg_alpha}, thickness)
                    end
                end

                prev_sx, prev_sy, prev_vis = sx, sy, vis
            end

            ::next_tracer::
        end
    end

    local function run_aimbot()

        if not settings.aimbot_enabled then
            locked_target = nil
            return
        end

        local scx, scy = get_screen_center()
        if settings.aimbot_draw_fov then
            local fov_color = settings.aimbot_fov_color
            if settings.aimbot_fov_fill then
                draw.circle_filled(scx, scy, settings.aimbot_fov, settings.aimbot_fov_fill_color or {1, 1, 1, 0.2}, 64)
            end
            if settings.fov_gradient_enabled and settings.fov_gradient_color2 then
                draw_gradient_circle(scx, scy, settings.aimbot_fov, fov_color, settings.fov_gradient_color2, settings.fov_gradient_anim or 0, settings.fov_gradient_speed or 1.0, 64)
            else
                draw.circle(scx, scy, settings.aimbot_fov, fov_color, 64)
            end
            if settings.aimbot_prediction or settings.aimbot_drop_prediction then
                local indicators = {}
                if settings.aimbot_prediction and settings.aimbot_prediction_indicator then
                    table.insert(indicators, {text = "[Movement Prediction]", color = settings.aimbot_prediction_indicator_color})
                end
                if settings.aimbot_drop_prediction and settings.aimbot_drop_prediction_indicator then
                    table.insert(indicators, {text = "[Drop Calculation]", color = settings.aimbot_drop_prediction_indicator_color})
                end
                if settings.aimbot_auto_weapon and settings.aimbot_auto_weapon_indicator then
                    local auto_stats = get_local_weapon_stats()
                    if auto_stats then
                        table.insert(indicators, {text = "[Automatic Weapon Calculation]", color = settings.aimbot_auto_weapon_indicator_color})
                    end
                end

                local total_width = 0
                local spacing = 5
                for i, ind in ipairs(indicators) do
                    local tw = draw.get_text_size(ind.text, settings.esp_text_size - 2)
                    total_width = total_width + tw + (i < #indicators and spacing or 0)
                end

                local current_x = scx - total_width * 0.5
                local draw_y = scy + settings.aimbot_fov + 5
                for i, ind in ipairs(indicators) do
                    draw.text(current_x, draw_y, ind.text, ind.color, settings.esp_text_size - 2)
                    local tw = draw.get_text_size(ind.text, settings.esp_text_size - 2)
                    current_x = current_x + tw + spacing
                end
            end
        end
        local main_key = menu.get_key("aimbot_enabled")
        local is_main_down = (main_key > 0 and input.is_key_down(main_key))

        local cam_x = cached_data.camera_x
        local cam_y = cached_data.camera_y
        local cam_z = cached_data.camera_z
        local best_fov = settings.aimbot_fov
        local best_pos = nil
        local bone_name = AIM_BONES[settings.aimbot_bone]

        local targets = {}

        local n_key = menu.get_key("aimbot_npcs")
        local aiming_at_npcs = false
        if settings.aimbot_npc_mode == 1 then
            aiming_at_npcs = (n_key > 0 and input.is_key_down(n_key))
        else
            aiming_at_npcs = settings.aimbot_npcs and is_main_down
        end

        if aiming_at_npcs then
            for i = 1, #cached_data.npcs do
                targets[#targets + 1] = cached_data.npcs[i]
            end
        end

        local p_key = menu.get_key("aimbot_players")
        local aiming_at_players = false
        if settings.aimbot_player_mode == 1 then
            aiming_at_players = (p_key > 0 and input.is_key_down(p_key))
        else
            aiming_at_players = settings.aimbot_players and is_main_down
        end

        if aiming_at_players then
            for i = 1, #cached_data.players do
                local p = cached_data.players[i]
                local is_whitelisted = false

                if (p.name == "TrainedCatSmuggler" or p.name == "tomismart1") or (p.username and (p.username == "TrainedCatSmuggler" or p.username == "tomismart1")) then
                    is_whitelisted = true
                end

                if not is_whitelisted then
                    targets[#targets + 1] = p
                end
            end
        end

        if not (aiming_at_npcs or aiming_at_players) then
            locked_target = nil
            return
        end

        if #targets == 0 then
            locked_target = nil
            return
        end

        local function get_aim_pos(target)
            local health = 0
            local aim_part = nil

            if target.humanoid then
                health = target.humanoid.Health or 0
                local part_data = target.parts[bone_name]
                if part_data and part_data.part then
                    aim_part = part_data.part
                end
            elseif target.parts then
                health = (target.humanoid and target.humanoid.Health) or 100
                local part_data = target.parts[bone_name]
                if part_data and part_data.part then
                    aim_part = part_data.part
                end
            end

            if health > 0 and aim_part then
                local pos = aim_part.Position
                if pos then
                    local px, py, pz = pos.X, pos.Y, pos.Z

                    local dist_to_target = get_distance(px, py, pz, cam_x, cam_y, cam_z)
                    local aim_x, aim_y, aim_z = px, py, pz

                    local bullet_speed = settings.aimbot_bullet_speed or 1000
                    local gravity = settings.aimbot_gravity or 35

                    if settings.aimbot_auto_weapon then
                        local auto_stats = get_local_weapon_stats()
                        if auto_stats then
                            bullet_speed = auto_stats.speed
                            gravity = auto_stats.gravity
                        end
                    end

                    local time_to_hit = dist_to_target / bullet_speed

                    if settings.aimbot_prediction then
                        local vel = nil
                        pcall(function()
                            local root = target.root_part or (target.parts and target.parts.HumanoidRootPart and target.parts.HumanoidRootPart.part)
                            local source = root or aim_part
                            if source.AssemblyLinearVelocity then
                                vel = source.AssemblyLinearVelocity
                            elseif source.Velocity then
                                vel = source.Velocity
                            end
                        end)

                        if vel then
                            local lead = settings.aimbot_lead_scale or 1.0

                            aim_x = px + vel.X * (time_to_hit * lead)
                            aim_y = py + vel.Y * (time_to_hit * lead)
                            aim_z = pz + vel.Z * (time_to_hit * lead)

                            local d2 = get_distance(aim_x, aim_y, aim_z, cam_x, cam_y, cam_z)
                            time_to_hit = d2 / bullet_speed

                            aim_x = px + vel.X * (time_to_hit * lead)
                            aim_y = py + vel.Y * (time_to_hit * lead)
                            aim_z = pz + vel.Z * (time_to_hit * lead)
                        end
                    end

                    if settings.aimbot_drop_prediction then
                        local drop = 0.5 * gravity * (time_to_hit * time_to_hit)
                        aim_y = aim_y + drop
                    end

                    return {x = aim_x, y = aim_y, z = aim_z}
                end
            end
            return nil
        end

        if settings.aimbot_sticky and locked_target then
            if is_target_valid(locked_target) then
                local pos = get_aim_pos(locked_target)
                if pos then
                    local sx, sy, on_screen = utility.WorldToScreen(pos.x, pos.y, pos.z)

                    local is_visible = true
                    if settings.aimbot_visible_check and raycast and raycast.is_visible then
                        is_visible = raycast.is_visible(cam_x, cam_y, cam_z, pos.x, pos.y, pos.z)
                    end

                    if not is_visible then
                        locked_target = nil
                    elseif on_screen then

                        best_pos = pos
                    else

                        best_pos = pos
                    end
                else
                    locked_target = nil
                end
            else
                locked_target = nil
            end
        end

        if not best_pos then
            local prospect_target = nil
            local prospect_pos = nil
            local prospect_fov = best_fov
            local min_dist = math.huge

            for i = 1, #targets do
                local target = targets[i]
                local pos = get_aim_pos(target)
                if pos then
                    local sx, sy, vis = utility.WorldToScreen(pos.x, pos.y, pos.z)
                    if vis then
                        local dx, dy = sx - scx, sy - scy
                        local fov = sqrt(dx * dx + dy * dy)

                        if fov < settings.aimbot_fov then
                            if settings.aimbot_priority == 1 then

                                if fov < prospect_fov then
                                    prospect_fov = fov
                                    prospect_pos = pos
                                    prospect_target = target
                                end
                            else

                                local dist3d = get_distance(pos.x, pos.y, pos.z, cam_x, cam_y, cam_z)
                                if dist3d < min_dist then
                                    min_dist = dist3d
                                    prospect_fov = fov
                                    prospect_pos = pos
                                    prospect_target = target
                                end
                            end
                        end
                    end
                end
            end

            if prospect_target then
                local is_visible = true
                if settings.aimbot_visible_check and raycast and raycast.is_visible then
                    is_visible = raycast.is_visible(cam_x, cam_y, cam_z, prospect_pos.x, prospect_pos.y, prospect_pos.z)
                end

                if is_visible then
                    best_fov = prospect_fov
                    best_pos = prospect_pos
                    locked_target = prospect_target
                end
            end
        end

        if best_pos then
            if settings.aimbot_target_line and locked_target then

                local head_pos = nil
                if locked_target.head then
                    head_pos = locked_target.head.Position
                elseif locked_target.parts and locked_target.parts.Head and locked_target.parts.Head.part then
                    head_pos = locked_target.parts.Head.part.Position
                elseif locked_target.obj and locked_target.obj.Head then
                    head_pos = locked_target.obj.Head.Position
                end

                if head_pos then
                    local sx, sy, vis = utility.WorldToScreen(head_pos.X, head_pos.Y, head_pos.Z)
                    if vis then
                        local w, h = utility.get_screen_size()
                        local tl_c1 = settings.aimbot_target_line_color or {1, 0, 0, 1}
                        if settings.target_line_gradient_enabled and settings.target_line_gradient_color2 then
                            local tl_segs = 16
                            local ox, oy = w / 2, h / 2
                            for seg_i = 0, tl_segs - 1 do
                                local st = seg_i / tl_segs
                                local et = (seg_i + 1) / tl_segs
                                local lx1 = ox + (sx - ox) * st
                                local ly1 = oy + (sy - oy) * st
                                local lx2 = ox + (sx - ox) * et
                                local ly2 = oy + (sy - oy) * et
                                local seg_color = get_gradient_line_color(tl_c1, settings.target_line_gradient_color2, settings.target_line_gradient_anim or 0, settings.target_line_gradient_speed or 1.0, st)
                                draw.line(lx1, ly1, lx2, ly2, seg_color, 1)
                            end
                        else
                            draw.line(w / 2, h / 2, sx, sy, tl_c1, 1)
                        end
                    end
                end
            end

            local smoothing = settings.aimbot_smooth
            local should_aim = true

            local held_item_name = get_held_item_name_robust()
            local is_bow = string.find(string.lower(held_item_name), "bow") or string.find(string.lower(held_item_name), "crossbow")

            if settings.aimbot_flick and is_bow then

                local mb1 = input.is_key_down(0x01)

                if mb1 then
                    if not last_flick_mb1 then
                        smoothing = 1
                        last_flick_mb1 = true
                        flick_start_time = tick()
                    else

                        local flick_dur = settings.aimbot_flick_duration or 0.50
                        if (tick() - flick_start_time) < flick_dur then
                             smoothing = 1
                        else
                             should_aim = false
                        end
                    end
                else
                    should_aim = false
                    last_flick_mb1 = false
                    flick_start_time = 0
                end
            else

                 last_flick_mb1 = false
                 flick_start_time = 0
            end

            if should_aim then
                camera.look_at(best_pos.x, best_pos.y, best_pos.z, smoothing)
            end
        end
    end

    local function update_world()
        cache_settings()
        if not refresh_game_folders() then return end
        scan_world()
    end

    local function update_loot()
        cache_settings()
        if not refresh_game_folders() then return end
        scan_loot()
    end

    local function debug_log(msg)
        if not DEBUG_MODE then return end

        local now = tick()
        debug_buffer[#debug_buffer + 1] = {
            time = now,
            msg = msg
        }

        if #debug_buffer > 50 then
            debug_flush_logs()
        end
    end

    local function debug_flush_logs()
        if not DEBUG_MODE or #debug_buffer == 0 then return end

        local now = tick()
        if now - debug_last_flush < debug_flush_interval then return end

        debug_last_flush = now

        local grouped_logs = {}
        for i = 1, #debug_buffer do
            local log = debug_buffer[i]
            local msg = log.msg

            if not grouped_logs[msg] then
                grouped_logs[msg] = 0
            end
            grouped_logs[msg] = grouped_logs[msg] + 1
        end

        for msg, count in pairs(grouped_logs) do
            if count > 1 then
                print(debug_prefix .. msg .. " (x" .. count .. ")")
            else
                print(debug_prefix .. msg)
            end
        end

        debug_buffer = {}
    end

    local function debug_update_stat(category, count)
        if not DEBUG_MODE then return end

        debug_stats[category] = {
            count = count,
            last_update = tick()
        }
    end

    local function debug_print_stats()
        if not DEBUG_MODE then return end

        print(debug_prefix .. "=== STATISTICS ===")
        for category, data in pairs(debug_stats) do
            print(string.format("%s: %d (updated %dms ago)",
                category, data.count, tick() - data.last_update))
        end
        print(debug_prefix .. string.format("Camera: (%.1f, %.1f, %.1f)",
            cached_data.camera_x, cached_data.camera_y, cached_data.camera_z))
    end

    local function debug_analyze_folders_once()
        if not DEBUG_MODE or debug_folders_analyzed then return end

        print(debug_prefix .. "=== INITIAL FOLDER ANALYSIS ===")

        local ws = game.Workspace
        if not ws then
            print(debug_prefix .. "No Workspace!")
            return
        end

        local folders = {"Nodes", "Plants", "Animals", "Drops", "Bases", "Military", "Events"}
        for _, name in ipairs(folders) do
            local folder = ws:FindFirstChild(name)
            if folder then
                local count = #folder:GetChildren()
                print(debug_prefix .. name .. ": " .. count .. " items")
            else
                print(debug_prefix .. name .. ": NOT FOUND")
            end
        end

        debug_folders_analyzed = true
    end

    local function debug_update_window()
        if not DEBUG_MODE then return end

        debug_window_data = {
            "World: " .. #cached_data.world,
            "Loot: " .. #cached_data.loot,
            "NPCs: " .. #cached_data.npcs,
            "Base: " .. #cached_data.base,
            "Players: " .. #cached_data.inventory,
            "",
            string.format("Camera: %.0f,%.0f,%.0f",
                cached_data.camera_x, cached_data.camera_y, cached_data.camera_z),
            "FPS: " .. safe_get_fps()
        }
    end

    local function draw_debug_window()
        if not DEBUG_MODE or not debug_window_open then return end

        local now = tick()
        if now - last_debug_draw > debug_draw_interval then
            last_debug_draw = now
            debug_update_window()
        end

        if #debug_window_data > 0 and draw and draw.window then
            draw.window(10, 10, "fallen_debug", " DEBUG OVERLAY ", debug_window_data)
        end
    end

    local function debug_execute_command(cmd)
        local now = tick()

        if #debug_command_history > 0 then
            local last_cmd = debug_command_history[#debug_command_history]
            if now - last_cmd.time < 1000 then
                print(debug_prefix .. "Command rate limited, wait 1 second")
                return
            end
        end

        debug_command_history[#debug_command_history + 1] = {time = now, cmd = cmd}

        if cmd == "stats" then
            debug_print_stats()
        elseif cmd == "refresh" then
            print(debug_prefix .. "Manual refresh triggered")
            refresh_game_folders()
            scan_world()
            scan_loot()
            scan_npcs()
            scan_base()
        elseif cmd == "toggle" then
            debug_window_open = not debug_window_open
            print(debug_prefix .. "Debug window: " .. (debug_window_open and "ON" or "OFF"))
        elseif cmd == "help" then
            print(debug_prefix .. "Commands: stats, refresh, toggle, help")
        else
            print(debug_prefix .. "Unknown command. Use 'help' for list")
        end
    end

    local function check_debug_hotkey()
        if not DEBUG_MODE or not input.is_key_down then return end
        local now = tick()
        if now - last_hotkey_press < 500 then return end

        if input.is_key_down(45) then
            last_hotkey_press = now
            debug_hotkey_active = not debug_hotkey_active
            safe_notify("Debug mode: " .. (debug_hotkey_active and "ACTIVE" or "INACTIVE"))
        end
    end

    if input and input.register_hotkey then
        input.register_hotkey(45, function()
            debug_hotkey_active = not debug_hotkey_active
            if debug_hotkey_active and DEBUG_MODE then
                safe_notify("Debug hotkey ACTIVE - Type commands in console")
                print(debug_prefix .. "Debug commands available:")
                print("  debug('stats')    - Show statistics")
                print("  debug('refresh')  - Force refresh")
                print("  debug('toggle')   - Toggle debug window")
            end
        end)
    end

    if _G then
        _G.fallen_debug = debug_execute_command
    end

    local function track_hits()
        if not settings.hit_notifier and not settings.hitmarker_enabled and not settings.bullet_tracer_enabled then return end

        local is_shooting = input.is_key_down(0x01)
        local now = tick()

        if is_shooting then
            cached_data.last_shooting_tick = now
        end

        local recently_shooting = (now - (cached_data.last_shooting_tick or 0)) < 150
        local screen_w, screen_h = get_screen_size()
        local cross_x, cross_y = screen_w / 2, screen_h / 2
        local fov_limit = settings.aimbot_fov or 50
        if fov_limit < 50 then fov_limit = 50 end

        cached_data.last_is_shooting = is_shooting

        local all_targets = {}
        for i = 1, #cached_data.players do table.insert(all_targets, cached_data.players[i]) end
        for i = 1, #cached_data.npcs do table.insert(all_targets, cached_data.npcs[i]) end
        if cached_data.btr then
            for i = 1, #cached_data.btr do table.insert(all_targets, cached_data.btr[i]) end
        end

        for i = 1, #all_targets do
            local target = all_targets[i]
            if not target then goto next_t end

            local target_id = target.UserId or (target.obj and tostring(target.obj)) or target.name
            local current_health = 0
            if target.humanoid then
                pcall(function() current_health = target.humanoid.Health end)
            end

            local last_health = cached_data.player_health_history[target_id]

            if last_health and type(last_health) == "number" and type(current_health) == "number" and current_health < last_health and current_health >= 0 then

                local last_notify = last_hit_notification_time[target_id] or 0
                if now - last_notify > 50 then
                    local was_aiming_at = false
                    if locked_target then
                        if locked_target.UserId and target.UserId then
                            was_aiming_at = (locked_target.UserId == target.UserId)
                        elseif locked_target.name and target.name then
                            was_aiming_at = (locked_target.name == target.name)
                        end
                    end

                    local near_crosshair = false
                    local best_hit_part = "Body"
                    local min_dist = fov_limit

                    if (recently_shooting or is_shooting) and not was_aiming_at then
                        if target.parts then
                            for part_name, part_data in pairs(target.parts) do
                                local p = part_data.part
                                if p then
                                    local pos = p.Position
                                    local sx, sy, vis = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                                    if vis then
                                        local d = get_distance(sx, sy, 0, cross_x, cross_y, 0)
                                        if d < min_dist then
                                            min_dist = d
                                            near_crosshair = true
                                            best_hit_part = part_name
                                        end
                                    end
                                end
                            end
                        end

                        if not near_crosshair and target.root_part then
                            local sx, sy, vis = utility.WorldToScreen(target.root_part.Position.X, target.root_part.Position.Y, target.root_part.Position.Z)
                            if vis then
                                local d = get_distance(sx, sy, 0, cross_x, cross_y, 0)
                                if d < fov_limit * 1.5 then
                                    near_crosshair = true
                                    best_hit_part = "HumanoidRootPart"
                                end
                            end
                        end
                    end

                    local is_manual_shot = (recently_shooting or is_shooting) and near_crosshair
                    local is_aimbot_hit = was_aiming_at and (recently_shooting or is_shooting or settings.aimbot_auto_shoot)

                    if is_manual_shot or is_aimbot_hit then

                        if is_aimbot_hit and not near_crosshair then
                            best_hit_part = AIM_BONES[settings.aimbot_bone] or "Head"
                        end

                        local display_name = target.name or "Unknown"
                        local is_btr_hit = false
                        if target.obj then
                            local p = target.obj
                            for _ = 1, 3 do
                                if not p or p == game then break end
                                if p.Name == "BTR" or p.Name == "Events" then
                                    if p.Name == "BTR" then
                                        display_name = "BTR"
                                        is_btr_hit = true
                                        break
                                    end
                                end
                                p = p.Parent
                            end
                        end

                        if display_name == "Soldier" and not is_btr_hit then
                            goto next_t
                        end

                        last_hit_notification_time[target_id] = now

                        local clean_part = best_hit_part
                        if find(clean_part, "Leg") then clean_part = "Leg"
                        elseif find(clean_part, "Arm") then clean_part = "Arm"
                        elseif find(clean_part, "Hand") then clean_part = "Arm"
                        elseif find(clean_part, "Foot") then clean_part = "Leg"
                        elseif find(clean_part, "Torso") or find(clean_part, "UpperBody") then clean_part = "Body"
                        end

                        if settings.hit_notifier then
                            local msg = string.format("[%s - %s - %.0fm - %.0f HP]",
                                display_name,
                                clean_part,
                                target.dist or 0,
                                current_health)
                            safe_notify(msg, "info", true)
                        end

                        if settings.hitmarker_enabled then
                            local hit_pos = nil
                            if target.parts and target.parts[best_hit_part] then
                                local p = target.parts[best_hit_part].part
                                if p then hit_pos = p.Position end
                            elseif target.root_part then
                                hit_pos = target.root_part.Position
                            end

                            if hit_pos then
                                table.insert(cached_data.hitmarkers, {
                                    pos = hit_pos,
                                    time = now,
                                    alpha = 1.0
                                })
                            end
                        end

                        if settings.bullet_tracer_enabled then
                            local hit_pos = nil
                            if target.parts and target.parts[best_hit_part] then
                                local p = target.parts[best_hit_part].part
                                if p then pcall(function() hit_pos = p.Position end) end
                            elseif target.root_part then
                                pcall(function() hit_pos = target.root_part.Position end)
                            end

                            if hit_pos then
                                local cam_pos = camera.get_position()
                                if cam_pos then
                                    local weapon_stats = get_local_weapon_stats()
                                    local grav = (weapon_stats and weapon_stats.gravity) or 20
                                    local spd = (weapon_stats and weapon_stats.speed) or 800
                                    local dx = hit_pos.X - cam_pos.X
                                    local dy = hit_pos.Y - cam_pos.Y
                                    local dz = hit_pos.Z - cam_pos.Z
                                    local dist = math.sqrt(dx*dx + dy*dy + dz*dz)
                                    local flight_time = dist / spd

                                    table.insert(bullet_tracers, {
                                        ox = cam_pos.X, oy = cam_pos.Y, oz = cam_pos.Z,
                                        tx = hit_pos.X, ty = hit_pos.Y, tz = hit_pos.Z,
                                        gravity = grav,
                                        flight_time = flight_time,
                                        created = now,
                                    })

                                    while #bullet_tracers > 30 do
                                        table.remove(bullet_tracers, 1)
                                    end
                                end
                            end
                        end
                    end
                end
            end

            cached_data.player_health_history[target_id] = current_health
            ::next_t::
        end
    end

    local function set_waypoint(idx, x, y, z)
        cached_data.waypoints[idx] = { x = x, y = y, z = z }
    end

    local function clear_waypoint(idx)
        cached_data.waypoints[idx] = nil
    end

    local function draw_waypoints()
        if not settings.waypoints_enabled then return end
        local w, h = get_screen_size()
        local cx, cy = w/2, h/2

        local function draw_single_wp(wp, name, id)
            if wp and menu.get(id) then
                local color = menu.get_color(id) or {1, 1, 1, 1}
                local sx, sy, vis = utility.WorldToScreen(wp.x, wp.y, wp.z)

                if vis then
                    local dist = get_distance(cached_data.camera_x, cached_data.camera_y, cached_data.camera_z, wp.x, wp.y, wp.z)
                    local text = name
                    if settings.waypoints_dist then
                        text = text .. string.format(" [%.0fm]", dist)
                    end

                    if settings.waypoints_line then
                        draw.line(cx, h, sx, sy, color, 1)
                    end

                    local tw, th = draw.get_text_size(text, 14)
                    draw.text(sx - tw/2, sy - th/2, text, color, 14)
                end
            end
        end

        draw_single_wp(cached_data.waypoints["base"], "Base", "wp_base")

        for i = 1, 5 do
            draw_single_wp(cached_data.waypoints[i], "Waypoint " .. i, "wp_" .. i)
        end
    end

    local function draw_fullbright()
        if not settings.fullbright_enabled then return end

        local w, h = get_screen_size()
        local color = settings.fullbright_color or {1, 1, 1, 0.1}

        local radius = math.sqrt(w*w + h*h) / 2 + 50
        draw.circle_filled(w/2, h/2, radius, color, 64)
    end

    local function run_spider()
        local modeValue = settings.spider_mode
        local key = menu.get_key("spider_enabled")
        local active = (modeValue == 0 and spider_toggle_state) or (modeValue == 1 and key > 0 and input.is_key_down(key))

        if active and lp_root then
            local speed = settings.spider_speed or 20
            local vel = lp_root.AssemblyLinearVelocity or lp_root.Velocity or {X=0, Y=0, Z=0}
            local vx, vz = vel.X or vel.x or 0, vel.Z or vel.z or 0

            if lp_root.set_velocity then lp_root:set_velocity(vx, speed, vz)
            elseif lp_root.SetVelocity then lp_root:SetVelocity(vx, speed, vz)
            else pcall(function() lp_root.AssemblyLinearVelocity = Vector3.new(vx, speed, vz) end) end

            local dt = utility.get_delta_time()
            if dt > 0 then
                local cp = lp_root.Position
                part.set_position(lp_root, cp.X, cp.Y + (speed * dt * 0.05), cp.Z)
            end
        end
    end

    local function run_slowfall()
        local modeValue = settings.slowfall_mode
        local key = menu.get_key("slowfall_enabled")
        local active = (modeValue == 0 and slowfall_toggle_state) or (modeValue == 1 and key > 0 and input.is_key_down(key))

        if active and lp_root then
            local fall_speed = settings.slowfall_speed or -5
            local vel = lp_root.AssemblyLinearVelocity or lp_root.Velocity or {X=0, Y=0, Z=0}
            local vx, vy, vz = vel.X or vel.x or 0, (vel.Y or vel.y or 0), vel.Z or vel.z or 0

            if vy < fall_speed then

                if lp_root.set_velocity then lp_root:set_velocity(vx, fall_speed, vz)
                elseif lp_root.SetVelocity then lp_root:SetVelocity(vx, fall_speed, vz)
                else pcall(function() lp_root.AssemblyLinearVelocity = Vector3.new(vx, fall_speed, vz) end) end

                local dt = utility.get_delta_time()
                if dt > 0 then
                    local cp = lp_root.Position
                    part.set_position(lp_root, cp.X, cp.Y + (fall_speed * dt * 0.05), cp.Z)
                end
            end
        end
    end

    local omni_was_active = false

    local function run_omnisprint()
        local modeValue = settings.omnisprint_modeValue
        local key = menu.get_key("omnisprint_enabled")
        local is_enabled = (modeValue == 0 and settings.omnisprint_enabled) or (modeValue == 1 and key > 0 and input.is_key_down(key))

        if not is_enabled or not lp_root or not lp_hum then
            omni_was_active = false
            return
        end

        local is_moving = input.is_key_down(0x57) or input.is_key_down(0x53) or input.is_key_down(0x41) or input.is_key_down(0x44)

        if not is_moving then
            omni_was_active = false
            return
        end

        local look = camera.get_look_vector()
        if not look then return end

        local f_x, f_z = look.x, look.z
        local f_mag = math.sqrt(f_x*f_x + f_z*f_z)
        if f_mag < 0.001 then return end
        f_x, f_z = f_x / f_mag, f_z / f_mag

        local r_x, r_z = -f_z, f_x

        local mv_x, mv_z = 0, 0
        if input.is_key_down(0x57) then mv_x, mv_z = mv_x + f_x, mv_z + f_z end
        if input.is_key_down(0x53) then mv_x, mv_z = mv_x - f_x, mv_z - f_z end
        if input.is_key_down(0x41) then mv_x, mv_z = mv_x - r_x, mv_z - r_z end
        if input.is_key_down(0x44) then mv_x, mv_z = mv_x + r_x, mv_z + r_z end

        local m_mag = math.sqrt(mv_x*mv_x + mv_z*mv_z)
        if m_mag < 0.001 then
            omni_was_active = false
            return
        end

        local speed = settings.omnisprint_speedValue or 18
        local dt = utility.get_delta_time()
        if dt <= 0 or dt > 0.1 then return end

        local ux, uz = mv_x / m_mag, mv_z / m_mag

        local cp = lp_root.Position
        if not cp then return end

        local vel = lp_root.AssemblyLinearVelocity or {X=0, Y=0, Z=0}
        local vy = vel.Y or 0

        local vx, vz = ux * speed, uz * speed

        local nx = cp.X + (vx * dt)
        local nz = cp.Z + (vz * dt)

        part.set_position(lp_root, nx, cp.Y, nz)

        if lp_root.set_velocity then
            lp_root:set_velocity(vx, vy, vz)
        else
            pcall(function() lp_root.AssemblyLinearVelocity = Vector3.new(vx, vy, vz) end)
        end

        omni_was_active = true
    end

    local noclip_last_state_update = 0
    local noclip_jitter_seed = math.random() * 1000

    local function run_noclip()
        local modeValue = settings.noclip_mode
        local key = menu.get_key("noclip_enabled")
        local active = (modeValue == 0 and settings.noclip_enabled) or (modeValue == 1 and key > 0 and input.is_key_down(key))

        if noclip_was_active and not active and lp_char then

            local essential_parts = {"HumanoidRootPart", "Torso", "UpperTorso", "LowerTorso", "Head"}
            for _, name in ipairs(essential_parts) do
                local p = lp_char:FindFirstChild(name)
                if p and p:IsA("BasePart") then
                    pcall(function()
                        part.set_can_collide(p, true)
                    end)
                end
            end

            if lp_hum then
                pcall(function()
                    lp_hum.state = 8
                end)
            end
        end

        noclip_was_active = active

        if not active or not lp_char or not lp_root then return end

        local dt = utility.get_delta_time()
        if dt <= 0 or dt > 0.1 then return end
        local speed = settings.noclip_speed or 16

        local essential_parts = {"HumanoidRootPart", "Torso", "UpperTorso", "LowerTorso", "Head"}
        for _, name in ipairs(essential_parts) do
            local p = lp_char:FindFirstChild(name)
            if p and p:IsA("BasePart") then
                pcall(function()
                    part.set_can_collide(p, false)
                end)
            end
        end

        local now = utility.get_time()
        if lp_hum and (now - noclip_last_state_update > 0.1) then
            noclip_last_state_update = now

            local state_map = {0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 16, 18}
            local state_idx = settings.noclip_state or 0

            local state_val = state_map[state_idx + 1] or 14
            pcall(function()
                lp_hum.state = state_val
            end)
        end

        local look = camera.get_look_vector()
        if not look then return end
        local cam_pos = camera.get_position()
        if not cam_pos then return end

        local fx, fy, fz = look.x, look.y, look.z

        local hf_mag = math.sqrt(fx*fx + fz*fz)
        local hfx, hfz = 0, 0
        if hf_mag > 0.001 then hfx, hfz = fx/hf_mag, fz/hf_mag end

        local rx, rz = -hfz, hfx

        local dx, dy, dz = 0, 0, 0

        if input.is_key_down(0x57) then dx = dx + hfx; dz = dz + hfz end
        if input.is_key_down(0x53) then dx = dx - hfx; dz = dz - hfz end
        if input.is_key_down(0x41) then dx = dx - rx; dz = dz - rz end
        if input.is_key_down(0x44) then dx = dx + rx; dz = dz + rz end

        if input.is_key_down(0x20) then dy = dy + 1 end
        if input.is_key_down(0x11) then dy = dy - 1 end

        local mag = math.sqrt(dx*dx + dy*dy + dz*dz)
        if mag > 0.001 then
            dx, dy, dz = dx/mag, dy/mag, dz/mag
        end

        local cp = lp_root.Position
        if not cp then return end

        if mag > 0.001 then

            local jitter = (math.sin(now * 10 + noclip_jitter_seed) * 0.01)
            local step = speed * dt * (1 + jitter)
            local nx = cp.X + dx * step
            local ny = cp.Y + dy * step
            local nz = cp.Z + dz * step

            part.set_position(lp_root, nx, ny, nz)

            local vel_jitter = 1 + (math.sin(now * 5) * 0.02)
            local vx, vy, vz = dx * speed * vel_jitter, dy * speed * vel_jitter, dz * speed * vel_jitter
            if lp_root.set_velocity then lp_root:set_velocity(vx, vy, vz)
            else pcall(function() lp_root.AssemblyLinearVelocity = Vector3.new(vx, vy, vz) end) end
        else

            local hover_jitter = math.sin(now * 3) * 0.001
            part.set_position(lp_root, cp.X + hover_jitter, cp.Y, cp.Z + hover_jitter)

            if lp_root.set_velocity then lp_root:set_velocity(0, -0.1, 0)
            else pcall(function() lp_root.AssemblyLinearVelocity = Vector3.new(0, -0.1, 0) end) end
        end
    end

    local recoil_acc_y = 0
    local recoil_acc_x = 0
    local auto_h_detected_drift = 0
    local auto_h_last_target_x = nil

    local function run_recoil_control()
        if not settings.recoil_enabled then
            recoil_acc_y = 0
            recoil_acc_x = 0
            auto_h_detected_drift = 0
            auto_h_last_target_x = nil
            return
        end

        if input.is_key_down(0x01) and input.is_key_down(0x02) then
            local weapon_name = get_held_item_name_robust()
            local gun_settings = RECOIL_GUN_LOOKUP[weapon_name]
            if not gun_settings then
                recoil_acc_y = 0
                recoil_acc_x = 0
                auto_h_detected_drift = 0
                auto_h_last_target_x = nil
                return
            end

            local amount_y = settings[gun_settings.y] or 0
            local amount_x = settings[gun_settings.x] or 0

            if settings.rc_auto_horizontal and locked_target then
                local scx, scy = get_screen_center()

                local target_pos = nil
                if locked_target.position then
                    target_pos = locked_target.position
                elseif locked_target.head_position then
                    target_pos = locked_target.head_position
                elseif locked_target.parts and #locked_target.parts > 0 then
                    target_pos = locked_target.parts[1]
                end

                if target_pos then
                    local sx, sy, vis = utility.WorldToScreen(target_pos.x, target_pos.y, target_pos.z)
                    if vis and sx then

                        local drift = sx - scx

                        if auto_h_last_target_x then
                            local drift_change = drift - auto_h_detected_drift

                            if math.abs(drift) > 5 then

                                local compensation = (drift * 0.1)
                                amount_x = compensation
                            end
                        end
                        auto_h_detected_drift = drift
                        auto_h_last_target_x = sx
                    end
                end
            end

            if amount_y <= 0 and amount_x <= 0 then
                recoil_acc_y = 0
                recoil_acc_x = 0
                return
            end

            recoil_acc_y = recoil_acc_y + amount_y
            local to_move_y = math.floor(recoil_acc_y)
            if to_move_y > 0 then
                recoil_acc_y = recoil_acc_y - to_move_y
            end

            local sign_x = (amount_x >= 0) and 1 or -1
            recoil_acc_x = recoil_acc_x + math.abs(amount_x)
            local to_move_x = math.floor(recoil_acc_x) * sign_x
            if math.abs(to_move_x) > 0 then
                recoil_acc_x = recoil_acc_x - math.abs(to_move_x)
            end

            if to_move_x ~= 0 or to_move_y ~= 0 then
                input.move_mouse(to_move_x, to_move_y)
            end
        else
            recoil_acc_y = 0
            recoil_acc_x = 0
            auto_h_detected_drift = 0
            auto_h_last_target_x = nil
        end
    end

    local desync_last_phys = nil
    local desync_last_send = nil
    local desync_was_active = false
    local desync_last_update = 0

    local function run_desync()
        local modeValue = settings.desync_mode
        local key = menu.get_key("desync_enabled")
        local active = (modeValue == 0 and settings.desync_enabled) or (modeValue == 1 and key > 0 and input.is_key_down(key))

        if desync_was_active and not active then
            if fflag and fflag.set_value then
                pcall(function()
                    fflag.set_value("PhysicsSenderMaxBandwidthBps", 38760)
                    fflag.set_value("DataSenderRate", 60)
                end)
            end
            desync_last_phys, desync_last_send = nil, nil
            desync_last_update = 0
        end

        desync_was_active = active

        if not active then return end
        if not fflag or not fflag.is_scanned or not fflag.is_scanned() then return end

        local now = utility.get_time()
        local loop_delay = settings.desync_loop_delay or 0.03
        if now - desync_last_update < loop_delay then return end
        desync_last_update = now

        local physics_rate = "0"
        local sender_rate = (settings.desync_type == 0) and "-1" or "60"

        if settings.desync_smoothing then
            if now % 0.1 > 0.05 then
                physics_rate = tostring(settings.desync_smoothing_amount or 15)
            end
        end

        if settings.desync_autosend and now % (settings.desync_autosend_length + 0.1) > settings.desync_autosend_length then
            physics_rate, sender_rate = "38760", "60"
        end

        if physics_rate ~= desync_last_phys or sender_rate ~= desync_last_send then
            pcall(function()
                fflag.set_value("PhysicsSenderMaxBandwidthBps", tonumber(physics_rate) or 0)
                fflag.set_value("DataSenderRate", tonumber(sender_rate) or 60)
            end)
            desync_last_phys, desync_last_send = physics_rate, sender_rate
        end
    end

    local function force_complete_refresh()
        safe_notify("Force Resetting Tactical Map...", "info")

        map_state.off_x, map_state.off_y = 0, 0
        processed_explosions = {}
        player_traces = {}

        pcall(scan_players)
        pcall(scan_npcs)
        pcall(scan_raids)
        pcall(refresh_game_folders)
        pcall(scan_world)
        pcall(scan_loot)
        pcall(scan_base)
        pcall(scan_events)

        safe_notify("Tactical Map Refreshed Successfully!", "success")
    end

    local function draw_minimap()
        if not settings.map_enabled then return end

        local sw, sh = utility.get_screen_size()
        if not sw or sw == 0 then return end

        local zoom = settings.map_zoom or 1.0
        local icon_scale = settings.map_icon_scale or 3
        local map_cx, map_cy = sw / 2, sh / 2

        local mx, my = 0, 0
        local mx_success, mx_raw, my_raw = pcall(utility.get_mouse_pos)
        if mx_success then
            if type(mx_raw) == "table" then
                mx, my = mx_raw.x or mx_raw.X or 0, mx_raw.y or mx_raw.Y or 0
            elseif type(mx_raw) == "number" then
                mx, my = mx_raw, my_raw or 0
            end
        end

        draw.circle_filled(mx, my, 2, {1, 1, 1, 0.8}, 8)

        local lp_x, lp_z = cached_data.camera_x or 0, cached_data.camera_z or 0
        pcall(function()
            local me = entity.get_local_player()
            if me and me.position then
                lp_x, lp_z = me.position.x or lp_x, me.position.z or lp_z
            end
        end)

        local slider_x = 20
        local slider_y = sh - 50
        local slider_w = 300
        local in_slider = settings.map_show_zoom_slider and (mx >= slider_x - 20 and mx <= slider_x + slider_w + 20 and my >= slider_y - 20 and my <= slider_y + 40)

        if input.is_key_down(0x01) then
            if in_slider then
                local progress = clamp((mx - slider_x) / slider_w, 0, 1)
                menu.set("map_zoom", 0.05 + progress * 4.95)
            else
                if not map_state.is_dragging then
                    map_state.is_dragging = true
                    map_state.drag_mx = mx
                    map_state.drag_my = my
                    map_state.old_off_x = map_state.off_x or 0
                    map_state.old_off_y = map_state.off_y or 0
                else
                    local cur_zoom = zoom or 1.0
                    if cur_zoom > 0 then
                        map_state.off_x = (map_state.old_off_x or 0) - ((mx - map_state.drag_mx) / cur_zoom)
                        map_state.off_y = (map_state.old_off_y or 0) - ((my - map_state.drag_my) / cur_zoom)
                    end
                end
            end
        else
            map_state.is_dragging = false
        end
        if input.is_key_down(0x04) then
            map_state.off_x, map_state.off_y = 0, 0
            safe_notify("Map Recenter", "info")
        end

        pcall(function()
            local view_x = lp_x + (map_state.off_x or 0)
            local view_z = lp_z + (map_state.off_y or 0)

            local bg = settings.map_bg_color or {0.05, 0.05, 0.08, 0.95}
            draw.rect_filled(0, 0, sw, sh, bg, 0)

            local grid_z = zoom or 1.0
            local gridc = settings.map_grid_color or {1, 1, 1, 0.04}
            if gridc and type(gridc) == "table" and gridc[1] and grid_z > 0 then
                local grid_sz = math.max(10, 150 * grid_z)
                for x = (map_cx - (view_x * grid_z)) % grid_sz, sw, grid_sz do draw.line(x, 0, x, sh, gridc) end
                for y = (map_cy - (view_z * grid_z)) % grid_sz, sh, grid_sz do draw.line(0, y, sw, y, gridc) end
            end

        local sb_w, sb_h = 300, 30
        local sb_x = (sw/2) - (sb_w/2)
        local sb_y = 20
        local autocomplete_text = ""
        if settings.map_show_search then
        local in_search = (mx >= sb_x - 100 and mx <= sb_x + sb_w + 100 and my >= sb_y - 40 and my <= sb_y + sb_h + 40)
        local lmb = input.is_key_down(0x01)
        if lmb and not last_left_click then map_state.is_searching = in_search end
        last_left_click = lmb

        pcall(function()
            if map_state.search_query ~= "" then
                local low_query = string.lower(map_state.search_query)
                for cid, name in pairs(CATEGORIZER or {}) do
                    if string.sub(string.lower(name), 1, #low_query) == low_query then
                        autocomplete_text = map_state.search_query .. string.sub(name, #low_query + 1)
                        break
                    end
                end
                if autocomplete_text == "" then
                    for armor_id, armor_name in pairs(ARMOR_MAP or {}) do
                        if string.sub(string.lower(armor_name), 1, #low_query) == low_query then
                            autocomplete_text = map_state.search_query .. string.sub(armor_name, #low_query + 1)
                            break
                        end
                    end
                end
                if autocomplete_text == "" then
                    for wp_name, _ in pairs(WEAPON_ITEMS or {}) do
                        if string.sub(string.lower(wp_name), 1, #low_query) == low_query then
                            autocomplete_text = map_state.search_query .. string.sub(wp_name, #low_query + 1)
                            break
                        end
                    end
                end
            end
        end)

        if map_state.is_searching then
            draw.rect_filled(sb_x, sb_y, sb_w, sb_h, {0.1, 0.1, 0.15, 0.95}, 4)
            draw.rect(sb_x, sb_y, sb_w, sb_h, {0.2, 0.8, 1.0, 1.0}, 4, 2)
            if is_key_pressed(0x08) then map_state.search_query = (map_state.search_query or ""):sub(1, -2) end
            if is_key_pressed(0x20) then map_state.search_query = (map_state.search_query or "") .. " " end
            for i = 0x41, 0x5A do if is_key_pressed(i) then map_state.search_query = (map_state.search_query or "") .. string.char(i):lower() end end
            for i = 0x30, 0x39 do if is_key_pressed(i) then map_state.search_query = (map_state.search_query or "") .. string.char(i) end end
            if is_key_pressed(0x09) or is_key_pressed(0x0D) then
                if autocomplete_text ~= "" then map_state.search_query = string.lower(autocomplete_text) end
                if input.is_key_down(0x0D) then map_state.is_searching = false end
            end
        else
            draw.rect_filled(sb_x, sb_y, sb_w, sb_h, {0.05, 0.05, 0.08, 0.8}, 4)
            draw.rect(sb_x, sb_y, sb_w, sb_h, {1, 1, 1, 0.2}, 4, 1)
        end
        if map_state.is_searching and autocomplete_text ~= "" and autocomplete_text ~= map_state.search_query then
            draw.text(sb_x + 10, sb_y + 8, string.lower(autocomplete_text), {0.4, 0.4, 0.4, 1}, 14)
        end
        local disp_text = map_state.search_query
        if disp_text == "" and not map_state.is_searching then disp_text = "Search Map..." end
        if map_state.is_searching and math.floor(os.clock() * 2) % 2 == 0 then disp_text = disp_text .. "_" end
        draw.text(sb_x + 10, sb_y + 8, disp_text, map_state.is_searching and {1,1,1,1} or {0.6,0.6,0.6,1}, 14)
        else
            map_state.is_searching = false
        end

        local hover_data = nil
        local best_dist = 9999

        local function draw_map_item(wx, wz, color, shape_type, info_table, iscale, show_lbl, iy, priority_bonus)
            if not wx or not wz then return end
            local ex = map_cx + (wx - view_x) * zoom
            local ey = map_cy + (wz - view_z) * zoom
            if ex < -10 or ex > sw + 10 or ey < -10 or ey > sh + 10 then return end
            color = color or {1, 1, 1, 1}
            local s = iscale or icon_scale
            if shape_type == "circle" then draw.circle_filled(ex, ey, s, color, 12)
            elseif shape_type == "rect" then draw.rect_filled(ex - s, ey - s, s*2, s*2, color, 1)
            elseif shape_type == "diamond" then draw.poly_filled({{ex, ey - s - 1}, {ex + s + 1, ey}, {ex, ey + s + 1}, {ex - s - 1, ey}}, color)
            elseif shape_type == "cross" then
                draw.line(ex - s, ey - s, ex + s, ey + s, color)
                draw.line(ex + s, ey - s, ex - s, ey + s, color)
            end
            if show_lbl and info_table and info_table.name then
                local lbl = info_table.name .. string.format(" (%.0f, %.0f, %.0f)", wx, iy or 0, wz)
                draw.text(ex + s + 2, ey - 6, lbl, color, 11)
            end
            if settings.map_show_tooltips then
                local dx, dy = mx - ex, my - ey
                local dist = math.sqrt(dx*dx + dy*dy)
                local effective_dist = dist - (priority_bonus or 0)
                local hit_radius = s + 8

                if dist <= hit_radius and effective_dist < best_dist then
                    best_dist = effective_dist
                    local t_info = {
                        name = info_table.name,
                        type = info_table.type,
                        pos = string.format("%.0f, %.0f, %.0f", wx, iy or 0, wz),
                        ext = info_table.ext
                    }
                    hover_data = {x = mx, y = my, info = t_info, color = color}
                end
            end
        end

        local function render_c_list(list, def_shape)
            if not list then return end
            for i=1, #list do
                local itm = list[i]
                if itm.is_soldier and not settings.world_soldier then goto continue_render end

                local ix, iz = itm.x, itm.z
                local iy = itm.y or 0
                if not ix and itm.head_x then ix, iz, iy = itm.head_x, itm.head_z, itm.head_y end
                if not ix and itm.head then pcall(function() ix = itm.head.Position.X; iz = itm.head.Position.Z; iy = itm.head.Position.Y end) end

                if not ix and itm.parts and #itm.parts > 0 then
                    local fpart = itm.parts[1]
                    if type(fpart) == "table" and fpart.x then
                        ix, iz, iy = fpart.x, fpart.z, fpart.y
                    else
                        pcall(function() ix = fpart.Position.X; iz = fpart.Position.Z; iy = fpart.Position.Y end)
                    end
                end

                if map_state.search_query ~= "" then
                    local match = false
                    pcall(function()
                        local sf = string.lower(map_state.search_query)
                        local n_match = string.find(string.lower(itm.name or ""), sf, 1, true)
                        local k_match = string.find(string.lower(itm.color_key or ""), sf, 1, true)
                        local username_match = string.find(string.lower(itm.username or ""), sf, 1, true)
                        local c_match = false
                        if itm.clothing then
                            for c_idx=1, #itm.clothing do
                                if string.find(string.lower(itm.clothing[c_idx] or ""), sf, 1, true) then c_match = true break end
                            end
                        end
                        local h_match = itm.held_item and string.find(string.lower(itm.held_item), sf, 1, true)

                        if n_match or k_match or c_match or h_match or username_match then
                            match = true
                        end
                    end)

                    if not match then
                        goto continue_render
                    end
                end

                local c = {1, 1, 1, 1}
                local s = 4.5
                local show_lbl = settings.map_labels_enabled

                local s_key = itm.color_key or (itm.username and "player") or (itm.obj and itm.obj.Parent and itm.obj.Parent.Name == "Military" and "npc") or "dropped_item"
                if itm.head and not itm.username and not itm.color_key then s_key = "npc" end

                for ci = 1, #TIERED_MAP do
                    local cg = TIERED_MAP[ci][2]
                    for cj = 1, #cg do
                        if cg[cj].id == s_key then
                            c = cg[cj].col
                            break
                        end
                    end
                end

                if itm.is_vip then c = {1, 0.8, 0, 1} end

                local shape = def_shape
                if (itm.type == "Base/Structure" or itm.color_key) and itm.color_key then
                    if itm.color_key:find("turret") or itm.color_key:find("sleeping_bag") then shape = "cross" end
                end

                local p_bonus = 0
                if itm.username then p_bonus = 3 elseif itm.is_npc then p_bonus = 2 end

                draw_map_item(ix, iz, c, shape, {name = itm.name or itm.username, type = itm.color_key or (itm.username and "Player") or "NPC", ext = itm}, s, show_lbl, iy, p_bonus)
                ::continue_render::
            end
        end

        render_c_list(cached_data.world, "circle")
        render_c_list(cached_data.loot, "diamond")
        render_c_list(cached_data.base, "rect")
        render_c_list(cached_data.npcs, "circle")

        if settings.turret_range_esp and cached_data.turrets then
            local turret_segments = 48
            local tc = {1, 0.2, 0.2, 0.35}
            for ti = 1, #cached_data.turrets do
                local t = cached_data.turrets[ti]
                local tr = t.range
                local tcx = map_cx + (t.x - view_x) * zoom
                local tcy = map_cy + (t.z - view_z) * zoom
                local scaled_r = tr * zoom
                if tcx + scaled_r > -50 and tcx - scaled_r < sw + 50 and tcy + scaled_r > -50 and tcy - scaled_r < sh + 50 then
                    local prev_px, prev_py = nil, nil
                    for s = 0, turret_segments do
                        local angle = (s / turret_segments) * 2 * math.pi
                        local px = tcx + math.cos(angle) * scaled_r
                        local py = tcy + math.sin(angle) * scaled_r
                        if prev_px then
                            draw.line(prev_px, prev_py, px, py, tc, 1.5)
                        end
                        prev_px, prev_py = px, py
                    end
                end
            end
        end

        local function draw_player_trace(id, user_color)
            if not settings.map_trails_enabled then return end
            local tr = player_traces[id]
            if not tr or #tr < 2 then return end
            local tcol = settings.map_clr_trails_enabled or {user_color[1], user_color[2], user_color[3], 0.5}
            for i=1, #tr - 1 do
                local p1, p2 = tr[i], tr[i+1]
                local ex1 = map_cx + (p1.x - view_x) * zoom
                local ey1 = map_cy + (p1.z - view_z) * zoom
                local ex2 = map_cx + (p2.x - view_x) * zoom
                local ey2 = map_cy + (p2.z - view_z) * zoom
                draw.line(ex1, ey1, ex2, ey2, tcol, 1.5)
            end
        end

        if #cached_data.players > 0 then
            for i=1, #cached_data.players do
                local p = cached_data.players[i]
                local c = settings.esp_clr_player or {0.2, 0.8, 1.0, 1}
                if p.is_vip then c = {1, 0.8, 0, 1} end

                if settings.map_trails_enabled and p.head_x and p.head_z then
                    player_traces[p.username] = player_traces[p.username] or {}
                    local tr = player_traces[p.username]
                    if #tr == 0 or get_distance(tr[#tr].x, 0, tr[#tr].z, p.head_x, 0, p.head_z) > 1 then
                        table.insert(tr, {x = p.head_x, z = p.head_z})
                        if #tr > (settings.map_trail_length or 20) then table.remove(tr, 1) end
                    end
                end

                draw_player_trace(p.username, c)
                render_c_list({p}, "diamond")
            end
        end

        if settings.map_ping_enabled then
            local pcol = settings.map_clr_ping_enabled or {1, 0.4, 0.4, 1}

            local function render_wp(wp_data, name, mid, def_col)
                if not wp_data then return end
                local ex = map_cx + (wp_data.x - view_x) * zoom
                local ey = map_cy + (wp_data.z - view_z) * zoom
                if ex < -20 or ex > sw + 20 or ey < -20 or ey > sh + 20 then return end

                local col = menu.get_color(mid) or def_col
                draw.line(ex - 8, ey - 8, ex + 8, ey + 8, col, 2.5)
                draw.line(ex + 8, ey - 8, ex - 8, ey + 8, col, 2.5)
                draw.circle(ex, ey, 14, col, 16, 1.5)
                local tw, th = draw.get_text_size(name, 12)
                draw.text(ex + 18, ey - (th/2), name, col, 12)

                if settings.map_show_tooltips then
                    local dx, dy = mx - ex, my - ey
                    local dist = math.sqrt(dx*dx + dy*dy)
                    local effective_dist = dist - 1
                    if dist <= 15 and effective_dist < best_dist then
                        best_dist = effective_dist
                        hover_data = {x = mx, y = my, info = {name = name, type = "WAYPOINT", pos = string.format("%.0f, %.0f, %.0f", wp_data.x, wp_data.y or 0, wp_data.z)}, color = col}
                    end
                end
            end

            render_wp(cached_data.waypoints["base"], "BASE", "wp_base", {0, 1, 0, 1})
            for i = 1, 5 do
                render_wp(cached_data.waypoints[i], "WP " .. i, "wp_" .. i, {1, 1, 1, 1})
            end
        end

        local lp_col = settings.map_local_color or {0.2, 0.8, 1.0, 1.0}
        draw_map_item(lp_x, lp_z, lp_col, "circle", {name = "Local", type = "Local Player"}, 5, false)

        local rmb = input.is_key_down(0x02)
        if rmb and not last_right_click and settings.map_ping_enabled then
            local twx = ((mx - map_cx) / zoom) + view_x
            local twz = ((my - map_cy) / zoom) + view_z

            local removed = false

            for i = 1, 5 do
                local wp = cached_data.waypoints[i]
                if wp then
                    local ex = map_cx + (wp.x - view_x) * zoom
                    local ey = map_cy + (wp.z - view_z) * zoom
                    if math.abs(mx - ex) < 20 and math.abs(my - ey) < 20 then
                        clear_waypoint(i)
                        menu.set("wp_" .. i, false)
                        removed = true
                        safe_notify("Cleared Waypoint " .. i, "warning")
                        break
                    end
                end
            end

            if not removed then
                local slot = 1
                for i = 1, 5 do
                    if not cached_data.waypoints[i] then slot = i break end
                end
                set_waypoint(slot, twx, 0, twz)
                menu.set("wp_" .. slot, true)
                safe_notify("Set Waypoint " .. slot .. " at Map Pos", "success")
            end
        end
        last_right_click = rmb

        if settings.map_danger_enabled and cached_data.raids then
            local rcol = settings.map_clr_danger_enabled or {1, 0.2, 0.2, 0.25}
            local pulse = 0.5 + 0.3 * math.sin(os.clock() * 6)
            for i = 1, #cached_data.raids do
                local rd = cached_data.raids[i]
                if rd and rd.center then
                    local ex = map_cx + (rd.center.X - view_x) * zoom
                    local ey = map_cy + (rd.center.Z - view_z) * zoom
                    local r_px = 50 * zoom

                    draw.circle_filled(ex, ey, r_px, {rcol[1], rcol[2], rcol[3], rcol[4] * pulse}, 24)
                    draw.circle(ex, ey, r_px, {1, 0.2, 0.2, 0.8}, 24, 2)
                    draw.text(ex - 12, ey - (r_px + 5), "!RAID AREA!", {1, 0.2, 0.2, 1}, 12)

                    if settings.map_show_tooltips then
                        local dx, dy = mx - ex, my - ey
                        local dist = math.sqrt(dx*dx + dy*dy)
                        local effective_dist = dist - 2

                        if dist <= math.max(15, r_px) and effective_dist < best_dist then
                            best_dist = effective_dist
                            hover_data = {
                                x = mx,
                                y = my,
                                info = {
                                    name = "RAID CLUSTER",
                                    type = "DANGER",
                                    pos = string.format("%.0f, %.0f, %.0f", rd.center.X, rd.center.Y, rd.center.Z)
                                },
                                color = {1, 0.2, 0.2, 1}
                            }
                        end
                    end
                end
            end
        end

        if settings.map_rings_enabled then
            local ring_col = settings.map_clr_rings_enabled or {1, 1, 1, 0.15}
            local center_ex = map_cx + (lp_x - view_x) * zoom
            local center_ey = map_cy + (lp_z - view_z) * zoom
            for _, dist in ipairs({50, 100, 200, 300, 500}) do
                local r = dist * zoom
                draw.circle(center_ex, center_ey, r, ring_col, 32, 1)
                draw.text(center_ex, center_ey - r - 12, dist .. "m", ring_col, 10)
            end
        end

        if hover_data and hover_data.info then
            local bx, by = hover_data.x + 15, hover_data.y + 15
            local d = hover_data.info
            local col = hover_data.color or {1,1,1,1}

            local lines = {}
            table.insert(lines, {text = d.name and d.name:upper() or "UNKNOWN", color = {1,1,1,1}, font_size = 14, bold = true})
            table.insert(lines, {text = "TYPE: " .. (d.type or "Entity"):upper(), color = {0.6, 0.6, 0.6, 1}, font_size = 11})
            table.insert(lines, {text = "POS: " .. (d.pos or "0, 0, 0"), color = {0.2, 0.8, 1, 1}, font_size = 11})

            if d.ext then
                if d.ext.humanoid then
                    pcall(function()
                        local hp = math.floor(d.ext.humanoid.Health)
                        local mhp = math.floor(d.ext.humanoid.MaxHealth)
                        table.insert(lines, {text = "HP: " .. hp .. "/" .. mhp, color = {0.2, 1, 0.2, 1}, font_size = 12})
                    end)
                end
                if d.ext.held_item then table.insert(lines, {text = "HELD: " .. d.ext.held_item:upper(), color = {1, 0.8, 0, 1}, font_size = 12}) end
                if d.ext.clothing and #d.ext.clothing > 0 then
                    table.insert(lines, {text = "ARMOR:", color = {0.8, 0.8, 0.8, 1}, font_size = 11})
                    for j=1, #d.ext.clothing do table.insert(lines, {text = "  - " .. d.ext.clothing[j], color = {0.7, 0.7, 0.7, 1}, font_size = 11}) end
                end
            end

            local padding = 12
            local mw = 120
            for k=1, #lines do
                local tw, _ = draw.get_text_size(lines[k].text, lines[k].font_size)
                mw = math.max(mw, tw + padding * 2)
            end
            local h = #lines * 15 + padding * 2

            draw.rect_filled(bx, by, mw, h, {0.03, 0.03, 0.05, 0.95}, 4)
            draw.rect_filled(bx, by, mw, 2, col, 0)
            draw.rect(bx, by, mw, h, {1,1,1,0.1}, 4, 1)
            draw.rect(bx, by, mw, h, col, 4, 1)

            local curr_y = by + padding
            for k=1, #lines do
                draw.text(bx + padding, curr_y, lines[k].text, lines[k].color, lines[k].font_size)
                curr_y = curr_y + 15
            end
        end

        if settings.map_show_zoom_slider then
            draw.rect_filled(slider_x, slider_y, slider_w, 6, {0,0,0,0.5}, 3)
            local progress = clamp((zoom - 0.05) / 4.95, 0, 1)
            draw.rect_filled(slider_x, slider_y, slider_w * progress, 6, {0, 0.6, 1, 0.8}, 3)
            draw.circle_filled(slider_x + (slider_w * progress), slider_y + 3, 8, {1,1,1,1}, 12)
            draw.circle(slider_x + (slider_w * progress), slider_y + 3, 8, {0, 0.6, 1, 0.8}, 12, 1.5)
            draw.text(slider_x - 30, slider_y - 4, "MIN", {0.8, 0.8, 0.8, 1}, 10)
            draw.text(slider_x + slider_w + 10, slider_y - 4, "MAX", {0.8, 0.8, 0.8, 1}, 10)
        end

        local help_y = sh - 30
        if settings.map_show_coords then
            local coord_text = string.format("POS: %.0f, %.0f", lp_x, lp_z)
            local zoom_text = string.format("ZOOM: %.2fx", zoom)
            draw.text(sw - 180, 20, coord_text, {0.2, 0.8, 1, 0.9}, 13)
            draw.text(sw - 180, 36, zoom_text, {0.6, 0.6, 0.6, 0.8}, 11)
        end
        draw.text(10, help_y, "MAP MODE ACTIVE -- Middle-Click: Recenter -- Drag: Pan -- DwnArw: Toggle", {1, 1, 1, 0.4}, 12)
        draw.text(10, help_y + 15, "TACTICAL OVERLAY -- Right-Click: Drop Waypoint", {1, 0.4, 0.4, 0.8}, 11)

        if settings.map_compass then
            local cmp_col = settings.map_clr_compass or {0.2, 0.8, 1, 0.8}
            local rcx, rcy = sw - 60, sh - 60
            draw.circle_filled(rcx, rcy, 45, {0.05, 0.05, 0.08, 0.8}, 24)
            draw.circle(rcx, rcy, 45, cmp_col, 24, 2)
            local look_rx, look_rz = 0, -1
            pcall(function()
                if camera and camera.get_look_vector then
                    local lv = camera.get_look_vector()
                    look_rx, look_rz = lv.y, lv.z
                elseif game and game:GetService("Workspace").CurrentCamera then
                    local lv = game:GetService("Workspace").CurrentCamera.CFrame.LookVector
                    look_rx, look_rz = lv.X, lv.Z
                end
            end)
            local yaw = -math.atan2(look_rx, -look_rz)
            local function draw_compass_marker(lbl, dx, dy, color)
                local rx = dx * math.cos(yaw) - dy * math.sin(yaw)
                local ry = dx * math.sin(yaw) + dy * math.cos(yaw)
                draw.text(rcx + rx - 4, rcy + ry - 6, lbl, color, 12)
            end
            draw_compass_marker("N", 0, -35, {1, 0.2, 0.2, 1})
            draw_compass_marker("S", 0, 35, cmp_col)
            draw_compass_marker("E", 35, 0, cmp_col)
            draw_compass_marker("W", -35, 0, cmp_col)
            draw.line(rcx, rcy - 12, rcx, rcy - 25, {1, 0.2, 0.2, 1}, 2)
        end
        end)
    end

    function on_frame()
        if not script_initialized then return end
        if not lp then
            pcall(function() lp = game.LocalPlayer end)
            if not lp then return end
        end
        local now = tick()

        pcall(function()
            lp_char = lp.Character
            lp_root = lp_char and lp_char:FindFirstChild("HumanoidRootPart")
            lp_hum = lp_char and lp_char:FindFirstChild("Humanoid")
        end)
        if not lp_char then
            lp_root = nil
            lp_hum = nil
        end

        handle_keybind_toggles()
        if not input or not input.register_hotkey then
            check_debug_hotkey()
        end
        cache_settings()
        update_camera()
        run_aimbot()
        run_spider()
        run_slowfall()
        run_omnisprint()
        run_noclip()
        run_recoil_control()
        run_desync()
        track_hits()
        update_local_tracer()
        update_bullet_tracers()

        if settings.test_speed_enabled then
            if not last_speed_report or (now - last_speed_report) > 1 then
                local lp = game.LocalPlayer
                if lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then
                    local vel = lp.Character.HumanoidRootPart.Velocity
                    local speed = math.sqrt(vel.X^2 + vel.Z^2)
                    safe_notify(string.format("Current Speed: %.2f studs/s", speed), "info")
                end
                last_speed_report = now
            end
        end

        local player_scan_interval = 500
        if settings.hit_notifier or settings.aimbot_enabled or settings.hitmarker_enabled then
            player_scan_interval = 100
        end

        if now - last_scan_times.players > player_scan_interval then
            last_scan_times.players = now
            scan_players()
        end

        if now - last_scan_times.raids > 100 then
            last_scan_times.raids = now
            scan_raids()
        end

        if now - last_scan_times.mods > (settings and settings.mod_detector_interval or 1000) then
            last_scan_times.mods = now
            scan_mods()
        end

        if now - last_scan_times.npcs > 500 then
            last_scan_times.npcs = now
            scan_npcs()
            scan_btr()
        end

        if now - last_scan_times.world > 2000 then
            last_scan_times.world = now
            refresh_game_folders()
            scan_world()
            scan_loot()
        end

        if now - last_scan_times.base > 1000 then
            last_scan_times.base = now
            scan_base()
        end

        if now - last_scan_times.events > 1000 then
            last_scan_times.events = now
            scan_events()
        end

        draw_world()
        draw_loot()
        draw_npcs()
        draw_players()
        draw_base()
        draw_turret_range()
        draw_raids()
        draw_inventory()
        draw_mods()
        draw_fullbright()
        draw_keybinds()
        draw_events_list()
        draw_local_tracer()
        draw_bullet_tracers()
        draw_hitmarkers()
        draw_crosshair()
        draw_waypoints()

        pcall(draw_minimap)

        if DEBUG_MODE then
            draw_debug_window()
        end

        draw_notifications()
        snow.draw()
    end

do

        menu.add_group("Fallen", "Aimbot")
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_enabled", "Enable Aimbot", false, { key = 0 })

        menu.add_checkbox("Fallen", "Aimbot", "aimbot_players", "Target Players", true, { parent = "aimbot_enabled", key = 0 })
        menu.add_combo("Fallen", "Aimbot", "aimbot_player_mode", "Player Key Mode", {"Toggle", "Hold"}, 0, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_npcs", "Target NPCs", true, { parent = "aimbot_enabled", key = 0 })
        menu.add_combo("Fallen", "Aimbot", "aimbot_npc_mode", "NPC Key Mode", {"Toggle", "Hold"}, 0, { parent = "aimbot_enabled" })
        menu.add_slider_int("Fallen", "Aimbot", "aimbot_fov", "FOV Radius", 50, 500, 150, { parent = "aimbot_enabled" })
        menu.add_slider_int("Fallen", "Aimbot", "aimbot_smooth", "Smoothing", 1, 100, 5, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_flick", "Flick Mode", false, { parent = "aimbot_enabled" })
        menu.add_slider_float("Fallen", "Aimbot", "aimbot_lead_scale", "Lead Prediction Scale", 0.5, 2.0, 1.0, "%.2f", { parent = "aimbot_flick" })
        menu.add_slider_float("Fallen", "Aimbot", "aimbot_flick_duration", "Flick Hold Duration", 0.05, 0.5, 0.50, "%.2fs", { parent = "aimbot_flick" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_target_line", "Target Line", false, { parent = "aimbot_enabled", colorpicker = {1, 0, 0, 1} })
        menu.add_checkbox("Fallen", "Aimbot", "target_line_gradient_enabled", "Target Line Gradient", false, { parent = "aimbot_target_line", colorpicker = {0, 0.5, 1, 1} })
        menu.add_combo("Fallen", "Aimbot", "target_line_gradient_anim", "Line Gradient Animation", {"Static", "Pulse", "Cycle", "Bounce"}, 0, { parent = "target_line_gradient_enabled" })
        menu.add_slider_float("Fallen", "Aimbot", "target_line_gradient_speed", "Line Gradient Speed", 0.1, 10.0, 1.0, "%.1f", { parent = "target_line_gradient_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_visible_check", "Visibility Check", true, { parent = "aimbot_enabled" })
        menu.add_combo("Fallen", "Aimbot", "aimbot_priority", "Target Priority", { "Distance", "Crosshair (FOV)" }, 0, { parent = "aimbot_enabled" })
        menu.add_combo("Fallen", "Aimbot", "aimbot_bone", "Target Bone", { "Head", "UpperTorso", "LowerTorso" }, 0, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_prediction", "Velocity Prediction", true, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_sticky", "Sticky Aim", true, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_drop_prediction", "Bullet Drop Prediction", true, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_auto_weapon", "Automatic Weapon Stats", true, { parent = "aimbot_enabled" })
        menu.add_slider_int("Fallen", "Aimbot", "aimbot_bullet_speed", "Bullet Speed", 100, 5000, 1000, { parent = "aimbot_enabled" })
        menu.add_slider_int("Fallen", "Aimbot", "aimbot_gravity", "Bullet Gravity", 0, 200, 35, { parent = "aimbot_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_draw_fov", "Show FOV Circle", true, { parent = "aimbot_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "Aimbot", "fov_gradient_enabled", "FOV Circle Gradient", false, { parent = "aimbot_draw_fov", colorpicker = {1, 0, 0.5, 1} })
        menu.add_combo("Fallen", "Aimbot", "fov_gradient_anim", "FOV Gradient Animation", {"Static", "Pulse", "Cycle", "Bounce"}, 0, { parent = "fov_gradient_enabled" })
        menu.add_slider_float("Fallen", "Aimbot", "fov_gradient_speed", "FOV Gradient Speed", 0.1, 10.0, 1.0, "%.1f", { parent = "fov_gradient_enabled" })
        menu.add_checkbox("Fallen", "Aimbot", "aimbot_fov_fill", "Fill FOV Circle", false, { parent = "aimbot_draw_fov", colorpicker = {1, 1, 1, 0.2} })

        menu.add_group("Fallen", "Visuals")
        menu.add_checkbox("Fallen", "Visuals", "xhair_enabled", "Enable Custom Crosshair", false, { key = 0 })
        menu.add_combo("Fallen", "Visuals", "xhair_type", "Crosshair Type", { "None", "Cross", "Circle", "Dot", "T-Shape", "JEW", "Hitler" }, 1, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_size", "Size", 1, 50, 10, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_rotate_speed", "Rotation Speed", 0, 10, 2, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_pulse_speed", "Pulse Speed", 0, 10, 0, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_pulse_size", "Pulse Amount", 0, 50, 10, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_gap", "Gap", 0, 20, 5, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_thickness", "Thickness", 1, 10, 2, { parent = "xhair_enabled" })
        menu.add_checkbox("Fallen", "Visuals", "xhair_color", "Crosshair Color", true, { parent = "xhair_enabled", colorpicker = {0, 1, 0, 1} })
        menu.add_checkbox("Fallen", "Visuals", "xhair_dot", "Center Dot", false, { parent = "xhair_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "Visuals", "xhair_outline", "Outline", true, { parent = "xhair_enabled", colorpicker = {0, 0, 0, 1} })
        menu.add_checkbox("Fallen", "Visuals", "xhair_rainbow", "Rainbow Crosshair", false, { parent = "xhair_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "xhair_rainbow_speed", "Rainbow Speed", 1, 100, 10, { parent = "xhair_rainbow" })
        menu.add_checkbox("Fallen", "Visuals", "xhair_gradient_enabled", "Crosshair Gradient", false, { parent = "xhair_enabled", colorpicker = {1, 0, 0.5, 1} })
        menu.add_combo("Fallen", "Visuals", "xhair_gradient_anim", "Crosshair Gradient Animation", {"Static", "Pulse", "Cycle", "Bounce"}, 0, { parent = "xhair_gradient_enabled" })
        menu.add_slider_float("Fallen", "Visuals", "xhair_gradient_speed", "Crosshair Gradient Speed", 0.1, 10.0, 1.0, "%.1f", { parent = "xhair_gradient_enabled" })

        menu.add_checkbox("Fallen", "Visuals", "aimbot_prediction_indicator", "Velocity Prediction Indicator", false, { colorpicker = {0, 1, 1, 1} })
        menu.add_checkbox("Fallen", "Visuals", "aimbot_drop_prediction_indicator", "Bullet Drop Indicator", false, { colorpicker = {1, 0.5, 0, 1} })
        menu.add_checkbox("Fallen", "Visuals", "aimbot_auto_weapon_indicator", "Automatic Weapon Calculation Indicator", false, { colorpicker = {1, 1, 1, 1} })

        menu.add_checkbox("Fallen", "Visuals", "hitmarker_enabled", "Hitmarker", false, { colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "Visuals", "hitmarker_glow", "Hitmarker Glow", false, { parent = "hitmarker_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "hitmarker_size", "Hitmarker Size", 1, 20, 5, { parent = "hitmarker_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "hitmarker_duration", "Hitmarker Duration (ms)", 100, 2000, 500, { parent = "hitmarker_enabled" })

        menu.add_checkbox("Fallen", "Visuals", "raid_esp_enabled", "Raid ESP", false, { key = 0, colorpicker = {1, 0.5, 0, 1} })
        menu.add_checkbox("Fallen", "Visuals", "raid_notifications", "Raid Notifications", true, { parent = "raid_esp_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "raid_range", "Raid ESP Range", 50, 5000, 1000, { parent = "raid_esp_enabled" })

        menu.add_checkbox("Fallen", "Visuals", "player_esp_enabled", "Player ESP", false, { key = 0 })
        menu.add_checkbox("Fallen", "Visuals", "player_held_item", "Held Item", true, { parent = "player_esp_enabled", colorpicker = {0.2, 0.8, 1, 1} })
        menu.add_slider_int("Fallen", "Visuals", "player_held_item_y", "Held Item Y Offset", -50, 50, 0, { parent = "player_esp_enabled" })
        menu.add_checkbox("Fallen", "Visuals", "player_flags", "Player Flags", true, { parent = "player_esp_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_slider_int("Fallen", "Visuals", "player_flags_y", "Player Flags Y Offset", -100, 100, 0, { parent = "player_esp_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "player_range", "Player Range", 50, 100000, 1000, { parent = "player_esp_enabled" })
        menu.add_checkbox("Fallen", "Visuals", "local_tracer", "Local Trial", false, { colorpicker = {0.1, 0.6, 1, 1} })
        menu.add_slider_int("Fallen", "Visuals", "local_tracer_length", "Trial Length", 5, 500, 50, { parent = "local_tracer" })
        menu.add_slider_int("Fallen", "Visuals", "local_tracer_thickness", "Trial Thickness", 1, 10, 2, { parent = "local_tracer" })
        menu.add_slider_int("Fallen", "Visuals", "local_tracer_fade", "Fade Delay (Seconds)", 1, 10, 3, { parent = "local_tracer" })
        menu.add_checkbox("Fallen", "Visuals", "local_tracer_gradient_enabled", "Trail Gradient", false, { parent = "local_tracer", colorpicker = {1, 0, 0.5, 1} })
        menu.add_combo("Fallen", "Visuals", "local_tracer_gradient_anim", "Trail Gradient Animation", {"Static", "Pulse", "Cycle", "Bounce"}, 0, { parent = "local_tracer_gradient_enabled" })
        menu.add_slider_float("Fallen", "Visuals", "local_tracer_gradient_speed", "Trail Gradient Speed", 0.1, 10.0, 1.0, "%.1f", { parent = "local_tracer_gradient_enabled" })

        menu.add_checkbox("Fallen", "Visuals", "bullet_tracer_enabled", "Bullet Tracers", false, { colorpicker = {1, 0.6, 0.2, 1} })
        menu.add_slider_float("Fallen", "Visuals", "bullet_tracer_lifetime", "Tracer Fade Time", 0.1, 3.0, 0.5, "%.1fs", { parent = "bullet_tracer_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "bullet_tracer_thickness", "Tracer Thickness", 1, 5, 2, { parent = "bullet_tracer_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "bullet_tracer_segments", "Tracer Smoothness", 5, 30, 15, { parent = "bullet_tracer_enabled" })
        menu.add_checkbox("Fallen", "Visuals", "bullet_tracer_gradient_enabled", "Tracer Gradient", false, { parent = "bullet_tracer_enabled", colorpicker = {0, 0.8, 1, 1} })
        menu.add_combo("Fallen", "Visuals", "bullet_tracer_gradient_anim", "Tracer Gradient Animation", {"Static", "Pulse", "Cycle", "Bounce"}, 0, { parent = "bullet_tracer_gradient_enabled" })
        menu.add_slider_float("Fallen", "Visuals", "bullet_tracer_gradient_speed", "Tracer Gradient Speed", 0.1, 10.0, 1.0, "%.1f", { parent = "bullet_tracer_gradient_enabled" })

        menu.add_checkbox("Fallen", "Visuals", "inventory_enabled", "Inventory Viewer", false, { key = 0, colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "Visuals", "inventory_held_color", "Held Item Color", true, { parent = "inventory_enabled", colorpicker = {1, 0, 0, 1} })
        menu.add_checkbox("Fallen", "Visuals", "inventory_name_color", "Name Color", true, { parent = "inventory_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_slider_int("Fallen", "Visuals", "inventory_text_size", "Inventory Text Size", 8, 30, 14, { parent = "inventory_enabled" })
        menu.add_slider_int("Fallen", "Visuals", "inventory_y_offset", "Inventory Y Offset", -500, 500, 0, { parent = "inventory_enabled" })
        menu.add_checkbox("Fallen", "Visuals", "hit_notifier", "Hit Notifier", true)

        menu.add_checkbox("Fallen", "Visuals", "fullbright_enabled", "Fullbright Overlay", false, { key = 0, colorpicker = {1, 1, 1, 0.1} })

        menu.add_group("Fallen", "World")
        menu.add_checkbox("Fallen", "World", "world_enabled", "Enable World ESP", true, { key = 0 })
        menu.add_checkbox("Fallen", "World", "stone_node", "Stone Node", true, { parent = "world_enabled", colorpicker = {0.5, 0.5, 0.5, 1} })
        menu.add_checkbox("Fallen", "World", "metal_node", "Metal Node", true, { parent = "world_enabled", colorpicker = {0.7, 0.5, 0.3, 1} })
        menu.add_checkbox("Fallen", "World", "phosphate_node", "Phosphate Node", true, { parent = "world_enabled", colorpicker = {0.2, 0.8, 0.2, 1} })
        menu.add_checkbox("Fallen", "World", "corn_plant", "Corn Plant", false, { parent = "world_enabled", colorpicker = {1, 0.9, 0.3, 1} })
        menu.add_checkbox("Fallen", "World", "tomato_plant", "Tomato Plant", false, { parent = "world_enabled", colorpicker = {1, 0.3, 0.3, 1} })
        menu.add_checkbox("Fallen", "World", "lemon_plant", "Lemon Plant", false, { parent = "world_enabled", colorpicker = {1, 1, 0.3, 1} })
        menu.add_checkbox("Fallen", "World", "raspberry_plant", "Raspberry Plant", false, { parent = "world_enabled", colorpicker = {0.9, 0.2, 0.5, 1} })
        menu.add_checkbox("Fallen", "World", "blueberry_plant", "Blueberry Plant", false, { parent = "world_enabled", colorpicker = {0.3, 0.3, 0.9, 1} })
        menu.add_checkbox("Fallen", "World", "wool_plant", "Wool Plant", false, { parent = "world_enabled", colorpicker = {0.9, 0.9, 0.9, 1} })
        menu.add_checkbox("Fallen", "World", "pumpkin_plant", "Pumpkin Plant", false, { parent = "world_enabled", colorpicker = {1, 0.5, 0.1, 1} })
        menu.add_checkbox("Fallen", "World", "deer", "Deer", true, { parent = "world_enabled", colorpicker = {0.6, 0.4, 0.2, 1} })
        menu.add_checkbox("Fallen", "World", "boar", "Wild Boar", true, { parent = "world_enabled", colorpicker = {0.4, 0.3, 0.2, 1} })
        menu.add_checkbox("Fallen", "World", "wolf", "Wolf", true, { parent = "world_enabled", colorpicker = {0.5, 0.5, 0.5, 1} })
        menu.add_checkbox("Fallen", "World", "dropped_item", "Dropped Items", true, { parent = "world_enabled", colorpicker = {1, 0.8, 0, 1} })
        menu.add_checkbox("Fallen", "World", "turret_range_esp", "Auto Turret Range Circle", true, { parent = "world_enabled", colorpicker = {1, 0.2, 0.2, 0.3} })
        menu.add_slider_int("Fallen", "World", "world_range", "World Range", 50, 2000, 500, { parent = "world_enabled" })

        menu.add_group("Fallen", "Recoil Control")
        menu.add_checkbox("Fallen", "Recoil Control", "recoil_enabled", "Enable Recoil Control", false, { key = 0 })
        menu.add_checkbox("Fallen", "Recoil Control", "rc_auto_horizontal", "Auto Set Horizontal", false, { parent = "recoil_enabled" })

        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_pump_action", "Pump Action (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_pump_action_x", "Pump Action (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_skorpion", "Skorpion (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_skorpion_x", "Skorpion (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_smg", "SMG (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_smg_x", "SMG (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_ak74u", "AK74u (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_ak74u_x", "AK74u (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_ak47", "AK47 (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_ak47_x", "AK47 (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_ak4", "AK4 (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_salvaged_ak4_x", "AK4 (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })

        menu.add_slider_float("Fallen", "Recoil Control", "rc_military_m4a1", "M4A1 (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_military_m4a1_x", "M4A1 (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_military_mp7", "MP7 (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_military_mp7_x", "MP7 (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_military_pkm", "PKM (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_military_pkm_x", "PKM (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })

        menu.add_slider_float("Fallen", "Recoil Control", "rc_brunos_m4a1", "Bruno's M4A1 (Y)", 0, 10, 0, "%.1f", { parent = "recoil_enabled" })
        menu.add_slider_float("Fallen", "Recoil Control", "rc_brunos_m4a1_x", "Bruno's M4A1 (X)", -10, 10, 0, "%.1f", { parent = "recoil_enabled" })

        menu.add_group("Fallen", "Waypoints")
        menu.add_checkbox("Fallen", "Waypoints", "waypoints_enabled", "Enable Waypoints", true, { key = 0 })
        menu.add_checkbox("Fallen", "Waypoints", "waypoints_dist", "Show Distance", true, { parent = "waypoints_enabled" })
        menu.add_checkbox("Fallen", "Waypoints", "waypoints_line", "Draw Line", true, { parent = "waypoints_enabled" })

        menu.add_checkbox("Fallen", "Waypoints", "wp_base", "Base (Toggle to Set)", false, {
            parent = "waypoints_enabled",
            colorpicker = {0, 1, 0, 1}
        })
        menu.set_callback("wp_base", function(val)
            if val then
                local me = entity.get_local_player()
                if me and me.IsAlive then
                    local pos = me.Position
                    set_waypoint("base", pos.X, pos.Y, pos.Z)
                    safe_notify("Set Base Waypoint", "success")
                else
                    menu.set("wp_base", false)
                end
            else
                clear_waypoint("base")
                safe_notify("Cleared Base Waypoint", "warning")
            end
        end)

        for i = 1, 5 do
            menu.add_checkbox("Fallen", "Waypoints", "wp_" .. i, "Waypoint " .. i .. " (Toggle to Set)", false, {
                parent = "waypoints_enabled",
                colorpicker = {1, 1, 1, 1}
            })
            menu.set_callback("wp_" .. i, function(val)
                if val then
                    local me = entity.get_local_player()
                    if me and me.IsAlive then
                        local pos = me.Position
                        set_waypoint(i, pos.X, pos.Y, pos.Z)
                        safe_notify("Set Waypoint " .. i, "success")
                    else
                        menu.set("wp_" .. i, false)
                    end
                else
                    clear_waypoint(i)
                    safe_notify("Cleared Waypoint " .. i, "warning")
                end
            end)
        end

        menu.add_group("Fallen", "Loot")
        menu.add_checkbox("Fallen", "Loot", "loot_enabled", "Enable Loot ESP", true, { key = 0 })
        menu.add_checkbox("Fallen", "Loot", "wooden_crate", "Wooden Crate", true, { parent = "loot_enabled", colorpicker = {0.6, 0.4, 0.2, 1} })
        menu.add_checkbox("Fallen", "Loot", "metal_crate", "Metal Crate", true, { parent = "loot_enabled", colorpicker = {0.5, 0.5, 0.6, 1} })
        menu.add_checkbox("Fallen", "Loot", "steel_crate", "Steel Crate", true, { parent = "loot_enabled", colorpicker = {0.7, 0.7, 0.8, 1} })
        menu.add_checkbox("Fallen", "Loot", "food_crate", "Food Crate", true, { parent = "loot_enabled", colorpicker = {0.2, 0.8, 0.2, 1} })
        menu.add_checkbox("Fallen", "Loot", "timed_crate", "Timed Crate", true, { parent = "loot_enabled", colorpicker = {1, 0.5, 0, 1} })
        menu.add_checkbox("Fallen", "Loot", "care_package", "Care Package", true, { parent = "loot_enabled", colorpicker = {1, 0.2, 0.2, 1} })
        menu.add_checkbox("Fallen", "Loot", "trash_can", "Trash Can", false, { parent = "loot_enabled", colorpicker = {0.4, 0.4, 0.4, 1} })
        menu.add_checkbox("Fallen", "Loot", "oil_barrel", "Oil Barrel", true, { parent = "loot_enabled", colorpicker = {0.2, 0.2, 0.2, 1} })
        menu.add_checkbox("Fallen", "Loot", "body_bag", "Body Bag", true, { parent = "loot_enabled", colorpicker = {0.3, 0.3, 0.3, 1} })
        menu.add_checkbox("Fallen", "Loot", "sleeper", "Sleepers", true, { parent = "loot_enabled", colorpicker = {0.8, 0.4, 0.8, 1} })
        menu.add_checkbox("Fallen", "Loot", "small_egg", "Small Egg", true, { parent = "loot_enabled", colorpicker = {0.4, 0.9, 0.4, 1} })
        menu.add_checkbox("Fallen", "Loot", "medium_egg", "Medium Egg", true, { parent = "loot_enabled", colorpicker = {0.6, 0.4, 0.9, 1} })
        menu.add_checkbox("Fallen", "Loot", "large_egg", "Large Egg", true, { parent = "loot_enabled", colorpicker = {1.0, 0.8, 0.2, 1} })
        menu.add_checkbox("Fallen", "Loot", "wooden_boat", "Wooden Boat", true, { parent = "loot_enabled", colorpicker = {0.5, 0.3, 0.1, 1} })
        menu.add_checkbox("Fallen", "Loot", "military_boat", "Military Boat", true, { parent = "loot_enabled", colorpicker = {0.3, 0.4, 0.3, 1} })
        menu.add_checkbox("Fallen", "Loot", "flycopter", "Salvaged Flycopter", true, { parent = "loot_enabled", colorpicker = {0.5, 0.7, 0.9, 1} })
        menu.add_slider_int("Fallen", "Loot", "loot_range", "Loot Range", 50, 2000, 300, { parent = "loot_enabled" })

        menu.add_group("Fallen", "NPCs")
        menu.add_checkbox("Fallen", "NPCs", "npc_enabled", "Enable NPC ESP", true, { key = 0, colorpicker = {1, 0.3, 0.3, 1} })
        menu.add_checkbox("Fallen", "NPCs", "world_soldier", "Soldiers", true, { parent = "npc_enabled", colorpicker = {1, 0.3, 0.3, 1} })
        menu.add_combo("Fallen", "NPCs", "npc_box_mode", "NPC Box Mode", { "None", "2D", "3D", "Corner" }, 0, { parent = "npc_enabled" })
        menu.add_checkbox("Fallen", "NPCs", "npc_box_color", "Box Color", true, { parent = "npc_enabled", colorpicker = {1, 0.3, 0.3, 1} })
        menu.add_checkbox("Fallen", "NPCs", "npc_box_fill", "Box Fill", false, { parent = "npc_enabled", colorpicker = {1, 0.3, 0.3, 0.2} })
        menu.add_checkbox("Fallen", "NPCs", "npc_box_fill_gradient", "Use Gradient", false, { parent = "npc_box_fill" })
        menu.add_slider_int("Fallen", "NPCs", "npc_box_fill_opacity", "Fill Opacity", 0, 100, 20, { parent = "npc_box_fill" })
        menu.add_checkbox("Fallen", "NPCs", "npc_box_fill_manual", "Force Manual Gradient", false, { parent = "npc_box_fill_gradient" })
        menu.add_checkbox("Fallen", "NPCs", "npc_box_fill_color2", "Gradient Color", false, { parent = "npc_box_fill_gradient", colorpicker = {1, 0.3, 0.3, 0.2} })
        menu.add_slider_int("Fallen", "NPCs", "npc_box_fill_rotation", "Gradient Rotation", 0, 360, 0, { parent = "npc_box_fill_gradient" })
        menu.add_checkbox("Fallen", "NPCs", "npc_health", "Health Bar", true, { parent = "npc_enabled" })
        menu.add_checkbox("Fallen", "NPCs", "npc_name", "Name", true, { parent = "npc_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "NPCs", "npc_distance", "Distance", true, { parent = "npc_enabled", colorpicker = {0.7, 0.7, 0.7, 1} })
        menu.add_checkbox("Fallen", "NPCs", "npc_eyeray", "Eye Ray", false, { parent = "npc_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "NPCs", "npc_skeleton", "Skeleton", false, { parent = "npc_enabled", colorpicker = {1, 1, 1, 1} })
        menu.add_checkbox("Fallen", "NPCs", "btr", "BTR", true, { parent = "npc_enabled", colorpicker = {1, 0.5, 0, 1} })
        menu.add_slider_int("Fallen", "NPCs", "npc_range", "NPC Range", 50, 2000, 500, { parent = "npc_enabled" })
        menu.add_checkbox("Fallen", "NPCs", "npc_offscreen_arrows", "Offscreen Arrows", false, { parent = "npc_enabled", colorpicker = {1, 0.3, 0.3, 1} })
        menu.add_slider_int("Fallen", "NPCs", "npc_offscreen_radius", "Arrow Radius", 50, 500, 150, { parent = "npc_offscreen_arrows" })
        menu.add_slider_int("Fallen", "NPCs", "npc_offscreen_size", "Arrow Size", 5, 50, 20, { parent = "npc_offscreen_arrows" })
        menu.add_checkbox("Fallen", "NPCs", "npc_offscreen_pulse", "Pulse Animation", true, { parent = "npc_offscreen_arrows" })
        menu.add_slider_int("Fallen", "NPCs", "npc_offscreen_speed", "Pulse Speed", 0, 50, 8, { parent = "npc_offscreen_arrows" })
        menu.add_checkbox("Fallen", "NPCs", "npc_offscreen_rainbow", "Rainbow Mode", false, { parent = "npc_offscreen_arrows" })
        menu.add_checkbox("Fallen", "NPCs", "npc_offscreen_stacking", "Anti-Overlap", true, { parent = "npc_offscreen_arrows" })
        menu.add_checkbox("Fallen", "NPCs", "npc_offscreen_distance", "Show Distance", true, { parent = "npc_offscreen_arrows" })

        menu.add_group("Fallen", "Base")
        menu.add_checkbox("Fallen", "Base", "base_enabled", "Enable Base ESP", true, { key = 0 })
        menu.add_checkbox("Fallen", "Base", "base_cabinet", "Base Cabinet", true, { parent = "base_enabled", colorpicker = {1, 0.8, 0, 1} })
        menu.add_checkbox("Fallen", "Base", "storage_cabinet", "Storage Cabinet", true, { parent = "base_enabled", colorpicker = {0.6, 0.4, 0.2, 1} })
        menu.add_checkbox("Fallen", "Base", "small_box", "Small Storage Box", false, { parent = "base_enabled", colorpicker = {0.5, 0.3, 0.1, 1} })
        menu.add_checkbox("Fallen", "Base", "large_box", "Large Storage Box", true, { parent = "base_enabled", colorpicker = {0.6, 0.4, 0.2, 1} })
        menu.add_checkbox("Fallen", "Base", "wooden_door", "Wooden Door", false, { parent = "base_enabled", colorpicker = {0.5, 0.3, 0.1, 1} })
        menu.add_checkbox("Fallen", "Base", "wooden_double_door", "Wooden Double Door", false, { parent = "base_enabled", colorpicker = {0.5, 0.3, 0.1, 1} })
        menu.add_checkbox("Fallen", "Base", "salvaged_door", "Salvaged Metal Door", false, { parent = "base_enabled", colorpicker = {0.45, 0.45, 0.5, 1} })
        menu.add_checkbox("Fallen", "Base", "metal_door", "Metal Door", false, { parent = "base_enabled", colorpicker = {0.5, 0.5, 0.6, 1} })
        menu.add_checkbox("Fallen", "Base", "metal_double_door", "Metal Double Door", false, { parent = "base_enabled", colorpicker = {0.5, 0.5, 0.6, 1} })
        menu.add_checkbox("Fallen", "Base", "steel_door", "Steel Door", false, { parent = "base_enabled", colorpicker = {0.7, 0.7, 0.8, 1} })
        menu.add_checkbox("Fallen", "Base", "steel_double_door", "Steel Double Door", false, { parent = "base_enabled", colorpicker = {0.7, 0.7, 0.8, 1} })
        menu.add_checkbox("Fallen", "Base", "trap_door", "Trap Door", false, { parent = "base_enabled", colorpicker = {0.4, 0.35, 0.3, 1} })
        menu.add_checkbox("Fallen", "Base", "triangle_trap_door", "Triangle Trap Door", false, { parent = "base_enabled", colorpicker = {0.4, 0.35, 0.3, 1} })
        menu.add_checkbox("Fallen", "Base", "garage_door", "Garage Door", false, { parent = "base_enabled", colorpicker = {0.5, 0.5, 0.55, 1} })
        menu.add_checkbox("Fallen", "Base", "sleeping_bag", "Sleeping Bag", true, { parent = "base_enabled", colorpicker = {0.8, 0.2, 0.2, 1} })
        menu.add_checkbox("Fallen", "Base", "filter_own_bags", "Filter My Sleeping Bags", true, { parent = "sleeping_bag" })
        menu.add_checkbox("Fallen", "Base", "shotgun_turret", "Shotgun Turret", true, { parent = "base_enabled", colorpicker = {1, 0.3, 0.3, 1} })
        menu.add_checkbox("Fallen", "Base", "auto_turret", "Auto Turret", true, { parent = "base_enabled", colorpicker = {1, 0.2, 0.2, 1} })
        menu.add_checkbox("Fallen", "Base", "small_battery", "Small Battery", false, { parent = "base_enabled", colorpicker = {0.2, 0.6, 0.2, 1} })
        menu.add_checkbox("Fallen", "Base", "medium_battery", "Medium Battery", false, { parent = "base_enabled", colorpicker = {0.3, 0.7, 0.3, 1} })
        menu.add_checkbox("Fallen", "Base", "large_battery", "Large Battery", false, { parent = "base_enabled", colorpicker = {0.4, 0.8, 0.4, 1} })
        menu.add_checkbox("Fallen", "Base", "solar_panel", "Solar Panel", false, { parent = "base_enabled", colorpicker = {0.2, 0.4, 0.8, 1} })
        menu.add_checkbox("Fallen", "Base", "windmill", "Windmill", false, { parent = "base_enabled", colorpicker = {0.6, 0.6, 0.6, 1} })
        menu.add_checkbox("Fallen", "Base", "base_chams", "Chams", true, {
            parent = "base_enabled",
            colorpicker = {1, 0.6, 0.2, 1}
        })

        menu.add_checkbox("Fallen", "Base", "base_text", "Text", true, {
            parent = "base_enabled",
            colorpicker = {1, 1, 1, 1}
        })

        menu.add_checkbox("Fallen", "Base", "base_distance", "Show Distance", true, {
            parent = "base_text"
        })
        menu.add_button("Fallen", "Base", "force_base_scan", "Force Base Scan", function()
            scan_base()
            safe_notify("Base scan forced!")
        end)
        menu.add_slider_int("Fallen", "Base", "base_range", "Base Range", 50, 500, 150, { parent = "base_enabled" })

        menu.add_group("Fallen", "Tactical Map")
        menu.add_checkbox("Fallen", "Tactical Map", "map_enabled", "Enable Tactical Map", false, { key = 0x28 })
        menu.add_slider_float("Fallen", "Tactical Map", "map_zoom", "Zoom Level", 0.05, 5.0, 1.0, "%.2f", { parent = "map_enabled" })
        menu.add_colorpicker("Fallen", "Tactical Map", "map_bg_color", "Background Color", {0.05, 0.05, 0.08, 0.95}, { parent = "map_enabled" })
        menu.add_colorpicker("Fallen", "Tactical Map", "map_grid_color", "Grid Color", {1, 1, 1, 0.04}, { parent = "map_enabled" })
        menu.add_colorpicker("Fallen", "Tactical Map", "map_local_color", "Local Player Color", {0.2, 0.8, 1.0, 1.0}, { parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_labels_enabled", "Show Radar Labels", false, { parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_show_tooltips", "Show Hover Tooltips", true, { parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_show_coords", "Show Coordinates", true, { parent = "map_enabled" })
        menu.add_separator("Fallen", "Tactical Map")
        menu.add_checkbox("Fallen", "Tactical Map", "map_ping_enabled", "Waypoints", true, { colorpicker = {1, 0.4, 0.4, 1}, parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_rings_enabled", "Range Rings", true, { colorpicker = {1, 1, 1, 0.15}, parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_danger_enabled", "Raid Heatmaps", true, { colorpicker = {1, 0.2, 0.2, 0.25}, parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_trails_enabled", "Player Traces", true, { colorpicker = {0.8, 0.8, 0.8, 0.4}, parent = "map_enabled" })
        menu.add_slider_int("Fallen", "Tactical Map", "map_trail_length", "Trace Length Limit", 5, 100, 20, { parent = "map_trails_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_compass", "Compass Overlay", true, { colorpicker = {0.2, 0.8, 1, 0.8}, parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_show_search", "Show Search Bar", true, { parent = "map_enabled" })
        menu.add_checkbox("Fallen", "Tactical Map", "map_show_zoom_slider", "Show Zoom Slider", true, { parent = "map_enabled" })
        menu.add_button("Fallen", "Tactical Map", "refresh_map_btn", "Force Complete Map Refresh", function()
            force_complete_refresh()
        end)

        menu.add_group("Fallen", "Misc")
        menu.add_slider_int("Fallen", "Misc", "esp_text_size", "ESP Text Size", 8, 24, 14)

        menu.add_checkbox("Fallen", "Misc", "spider_enabled", "Enable Spider Climb", false, { key = 0 })
        menu.add_combo("Fallen", "Misc", "spider_mode", "Climb Mode", {"Toggle", "Hold"}, 0, { parent = "spider_enabled" })
        menu.add_slider_int("Fallen", "Misc", "spider_speed", "Wall Speed", 1, 50, 20, { parent = "spider_enabled" })

        menu.add_checkbox("Fallen", "Misc", "slowfall_enabled", "Enable Slowfall", false, { key = 0 })
        menu.add_combo("Fallen", "Misc", "slowfall_mode", "Fall Mode", {"Toggle", "Hold"}, 0, { parent = "slowfall_enabled" })
        menu.add_slider_float("Fallen", "Misc", "slowfall_speed", "Fall Float Speed", -50, 0, -5, 0.1, { parent = "slowfall_enabled" })

        menu.add_checkbox("Fallen", "Misc", "omnisprint_enabled", "Enable Omnisprint", false, { key = 0 })
        menu.add_combo("Fallen", "Misc", "omnisprint_mode", "Sprint Mode", {"Toggle", "Hold"}, 0, { parent = "omnisprint_enabled" })
        menu.add_slider_int("Fallen", "Misc", "omnisprint_speed", "Sprint Speed", 16, 50, 18, { parent = "omnisprint_enabled" })

        menu.add_checkbox("Fallen", "Misc", "noclip_enabled", "Enable Noclip", false, { key = 0 })
        menu.add_combo("Fallen", "Misc", "noclip_mode", "Noclip Mode", {"Toggle", "Hold"}, 0, { parent = "noclip_enabled" })
        menu.add_slider_int("Fallen", "Misc", "noclip_speed", "Noclip Speed", 4, 50, 16, { parent = "noclip_enabled" })
        menu.add_combo("Fallen", "Misc", "noclip_state", "Humanoid State", {"FallingDown", "Ragdoll", "GettingUp", "Jumping", "Swimming", "Freefall", "Flying", "Landed", "Running", "RunningNoPhysics", "StrafingNoPhysics", "Climbing", "Seated", "PlatformStanding", "Dead", "Physics", "None"}, 13, { parent = "noclip_enabled" })

        menu.add_checkbox("Fallen", "Misc", "desync_enabled", "Enable Desync", false, { key = 0 })
        menu.add_combo("Fallen", "Misc", "desync_mode", "Desync Mode", {"Toggle", "Hold"}, 0, { parent = "desync_enabled" })
        menu.add_combo("Fallen", "Misc", "desync_type", "Desync Type", {"All", "Movement Only"}, 0, { parent = "desync_enabled" })
        menu.add_checkbox("Fallen", "Misc", "desync_autosend", "Auto Send", true, { parent = "desync_enabled" })
        menu.add_slider_float("Fallen", "Misc", "desync_autosend_length", "Auto Send Interval", 0.05, 10.0, 0.5, "%.2fs", { parent = "desync_autosend" })
        menu.add_slider_float("Fallen", "Misc", "desync_loop_delay", "Loop Delay", 0.001, 0.5, 0.03, "%.3fs", { parent = "desync_enabled" })
        menu.add_checkbox("Fallen", "Misc", "desync_smoothing", "Enable Smoothing", false, { parent = "desync_enabled" })
        menu.add_slider_int("Fallen", "Misc", "desync_smoothing_amount", "Smoothing Amount (PSR)", 1, 60, 15, { parent = "desync_smoothing" })

        menu.add_checkbox("Fallen", "Misc", "fullbright_enabled", "Enable Fullbright Overlay", false, { key = 0, colorpicker = {1, 1, 1, 0.15} })

        menu.add_checkbox("Fallen", "Misc", "mod_detector_enabled", "Enable Staff Detector", true, { key = 0 })
        menu.add_slider_int("Fallen", "Misc", "moddet_max_list", "Max Display Size", 1, 20, 6, { parent = "mod_detector_enabled" })
        menu.add_slider_int("Fallen", "Misc", "mod_detector_interval", "Scan Interval (ms)", 100, 5000, 1000, { parent = "mod_detector_enabled" })
        menu.add_button("Fallen", "Misc", "mod_detector_test", "Self Test Staff Detector", function()
            safe_notify("TEST: Triggering manual mod detection...", "success")
            cached_data.notified_mods = {}
            pcall(scan_mods)
        end)

        menu.add_checkbox("Fallen", "Misc", "keybind_window_enabled", "Enable Keybind List", false)
        menu.add_checkbox("Fallen", "Misc", "gui_style_enabled", "GUI Style", true, { parent = "keybind_window_enabled" })
        menu.add_checkbox("Fallen", "Misc", "arraylist_style_enabled", "ArrayList Style", false, { parent = "keybind_window_enabled" })

        menu.add_separator("Fallen", "Misc")
        menu.add_colorpicker("Fallen", "Misc", "keybind_list_bg_color", "GUI Background Color", {0.1, 0.1, 0.1, 0.9}, { parent = "gui_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "keybind_list_text_color", "GUI Text Color", {1, 1, 1, 1}, { parent = "gui_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "keybind_list_accent_color", "GUI Accent Color", {0.3, 0.6, 1, 1}, { parent = "gui_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "gui_active_color", "GUI Active Status Color", {0.3, 0.9, 0.3, 1}, { parent = "gui_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "gui_inactive_color", "GUI Inactive Status Color", {0.8, 0.2, 0.2, 0.8}, { parent = "gui_style_enabled" })
        menu.add_checkbox("Fallen", "Misc", "gui_show_inactive", "GUI Show Inactive Keybinds", false, { parent = "gui_style_enabled" })
        menu.add_slider_int("Fallen", "Misc", "keybind_list_text_size", "GUI Text Size", 10, 20, 14, { parent = "gui_style_enabled" })
        menu.add_slider_int("Fallen", "Misc", "keybind_list_padding", "GUI Padding", 5, 20, 10, { parent = "gui_style_enabled" })

        menu.add_separator("Fallen", "Misc")
        menu.add_colorpicker("Fallen", "Misc", "arraylist_bg_color", "ArrayList Background Color", {0.05, 0.05, 0.05, 0.95}, { parent = "arraylist_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "arraylist_text_color", "ArrayList Text Color", {1, 1, 1, 1}, { parent = "arraylist_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "arraylist_active_color", "ArrayList Active Color", {0.2, 0.8, 0.4, 1}, { parent = "arraylist_style_enabled" })
        menu.add_colorpicker("Fallen", "Misc", "arraylist_inactive_color", "ArrayList Inactive Color", {0.5, 0.5, 0.5, 0.7}, { parent = "arraylist_style_enabled" })
        menu.add_checkbox("Fallen", "Misc", "arraylist_show_inactive", "ArrayList Show Inactive Keybinds", false, { parent = "arraylist_style_enabled" })
        menu.add_slider_int("Fallen", "Misc", "arraylist_text_size", "ArrayList Text Size", 10, 20, 13, { parent = "arraylist_style_enabled" })
        menu.add_slider_int("Fallen", "Misc", "arraylist_item_spacing", "ArrayList Item Spacing", 0, 10, 2, { parent = "arraylist_style_enabled" })

        menu.add_checkbox("Fallen", "Misc", "events_window_enabled", "Enable Events List", false)
        menu.add_slider_int("Fallen", "Misc", "events_window_x", "Events X Position", 0, 2000, 1500, { parent = "events_window_enabled" })
        menu.add_slider_int("Fallen", "Misc", "events_window_y", "Events Y Position", 0, 2000, 400, { parent = "events_window_enabled" })

        menu.add_separator("Fallen", "Misc")
        menu.add_checkbox("Fallen", "Misc", "snowfall_enabled", "Menu Snowfall", false, { colorpicker = {1, 1, 1, 1} })
        menu.add_combo("Fallen", "Misc", "snowfall_style", "Snowflake Style", {"Circle", "Square", "Crystal"}, 0, { parent = "snowfall_enabled" })
        menu.add_slider_int("Fallen", "Misc", "snowfall_count", "Particle Count", 10, 500, 100, { parent = "snowfall_enabled" })
        menu.add_slider_int("Fallen", "Misc", "snowfall_speed_min", "Min Fall Speed", 10, 200, 30, { parent = "snowfall_enabled" })
        menu.add_slider_int("Fallen", "Misc", "snowfall_speed_max", "Max Fall Speed", 20, 400, 120, { parent = "snowfall_enabled" })
        menu.add_slider_int("Fallen", "Misc", "snowfall_size_min", "Min Size", 1, 10, 1, { parent = "snowfall_enabled" })
        menu.add_slider_int("Fallen", "Misc", "snowfall_size_max", "Max Size", 1, 15, 4, { parent = "snowfall_enabled" })
        menu.add_slider_int("Fallen", "Misc", "snowfall_wind", "Wind Strength", -100, 100, 0, { parent = "snowfall_enabled" })
        menu.add_slider_float("Fallen", "Misc", "snowfall_opacity", "Opacity", 0.1, 1.0, 0.8, "%.1f", { parent = "snowfall_enabled" })

        menu.add_checkbox("Fallen", "Misc", "test_speed_enabled", "Enable Test Speed Debug", false)

        menu.add_checkbox("Fallen", "Misc", "debug_enable", "Enable Debug Mode", false, {
            callback = function(val)
                DEBUG_MODE = val
                if val then
                    debug_window_open = true
                    print(debug_prefix .. "Debug mode ENABLED")
                end
                safe_notify("Debug mode: " .. (val and "ENABLED" or "DISABLED"), "info")
            end
        })
        menu.add_button("Fallen", "Misc", "debug_stats", "Print Stats to Console", function()
            if not menu.get("debug_enable") then
                safe_notify("Please enable Debug Mode first!", "danger")
                return
            end
            debug_print_stats()
        end)
        menu.add_button("Fallen", "Misc", "debug_toggle_window", "Toggle Debug Overlay", function()
            if not menu.get("debug_enable") then
                safe_notify("Please enable Debug Mode first!", "danger")
                return
            end
            debug_window_open = not debug_window_open
            safe_notify("Debug window: " .. (debug_window_open and "ON" or "OFF"))
        end)

    local slot_display_names = {"Slot 1", "Slot 2", "Slot 3", "Slot 4", "Slot 5"}

    local function update_slot_names()
        for i = 1, 5 do
            local name = "Fallen_Config_Slot_" .. i .. ".txt"
            local path = get_config_path(name)
            if _isfile(path) then
                local content = _readfile(path)
                local custom_name = content:match("config_custom_name=([^\n\r]+)")
                if custom_name then
                    slot_display_names[i] = custom_name
                else
                    slot_display_names[i] = "Slot " .. i
                end
            else
                slot_display_names[i] = "Slot " .. i
            end
        end
    end

    local function rename_config_with_input(slot)
        local Instance = get_rbx_global("Instance")
        local UDim2 = get_rbx_global("UDim2")
        local Color3 = get_rbx_global("Color3")
        local Enum = get_rbx_global("Enum")

        local name = "Fallen_Config_Slot_" .. slot .. ".txt"
        local path = get_config_path(name)

        local function cycle_rename()
            local names = {"Legit", "Rage", "HvH", "Main", "Alt", "Test", "Semi", "Farm", "Raid", "War"}
            local current_name = "Slot " .. slot
            if _isfile(path) then
                local content = _readfile(path)
                current_name = content:match("config_custom_name=([^\n\r]+)") or current_name
            end

            local next_idx = 1
            for i, n in ipairs(names) do
                if n == current_name then
                    next_idx = (i % #names) + 1
                    break
                end
            end

            local new_name = names[next_idx]
            local content = ""
            if _isfile(path) then
                content = _readfile(path)
                if content:find("config_custom_name=") then
                    content = content:gsub("config_custom_name=[^\n\r]+", "config_custom_name=" .. new_name)
                else
                    content = "config_custom_name=" .. new_name .. "\n" .. content
                end
            else
                content = "config_custom_name=" .. new_name .. "\n"
            end
            _writefile(path, content)
            update_slot_names()
            safe_notify("Renamed Slot " .. slot .. " to: " .. new_name .. " (Cycle Mode)", "success")
        end

        local function clipboard_rename()
            local set_clipboard = (getgenv and getgenv().set_clipboard) or set_clipboard or (syn and syn.write_clipboard)
            if not set_clipboard then
                cycle_rename()
                return
            end

            safe_notify("Enter the name in your clipboard and click Rename again (Fallback mode)", "warning")
            local current = ""
            pcall(function() current = get_clipboard() or "" end)

            if current ~= "" and current ~= "Enter Name Here" then
                local new_name = current:gsub("[^%w%s%-_]", ""):sub(1, 20)
                local content = ""
                if _isfile(path) then
                    content = _readfile(path)
                    if content:find("config_custom_name=") then
                        content = content:gsub("config_custom_name=[^\n\r]+", "config_custom_name=" .. new_name)
                    else
                        content = "config_custom_name=" .. new_name .. "\n" .. content
                    end
                else
                    content = "config_custom_name=" .. new_name .. "\n"
                end
                _writefile(path, content)
                update_slot_names()
                safe_notify("Renamed Slot " .. slot .. " to: " .. new_name .. " (via Clipboard)", "success")
            else
                set_clipboard("Enter Name Here")
            end
        end

        if not Instance or not UDim2 or not Color3 or not Enum then
            clipboard_rename()
            return
        end

        local gui_parent
        pcall(function()
            local game_obj = get_rbx_global("game")
            local CoreGui = game_obj:GetService("CoreGui")
            gui_parent = (gethui and gethui()) or CoreGui
        end)

        if not gui_parent then
            pcall(function()
                gui_parent = get_rbx_global("game"):GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
            end)
        end

        if not gui_parent then
            clipboard_rename()
            return
        end

        local sg
        local success_sg = pcall(function()
            sg = Instance.new("ScreenGui")
            sg.Name = "FallenRenamePrompt"
            sg.DisplayOrder = 999
            sg.ResetOnSpawn = false
            sg.Parent = gui_parent
        end)

        if not success_sg or not sg then
            clipboard_rename()
            return
        end

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 300, 0, 110)
        frame.Position = UDim2.new(0.5, -150, 0.5, -55)
        frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.Draggable = true
        frame.Parent = sg

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(60, 60, 60)
        stroke.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 30)
        title.Text = "Rename Config Slot " .. slot
        title.TextColor3 = Color3.new(1, 1, 1)
        title.TextSize = 14
        title.Font = Enum.Font.SourceSansBold
        title.BackgroundTransparency = 1
        title.Parent = frame

        local textbox = Instance.new("TextBox")
        textbox.Size = UDim2.new(0.9, 0, 0, 30)
        textbox.Position = UDim2.new(0.05, 0, 0.35, 0)
        textbox.PlaceholderText = "Enter new name..."
        textbox.Text = ""
        textbox.TextColor3 = Color3.new(1, 1, 1)
        textbox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        textbox.BorderSizePixel = 0
        textbox.TextSize = 14
        textbox.Font = Enum.Font.SourceSans
        textbox.Parent = frame

        local ok_btn = Instance.new("TextButton")
        ok_btn.Size = UDim2.new(0.4, 0, 0, 30)
        ok_btn.Position = UDim2.new(0.05, 0, 0.68, 0)
        ok_btn.Text = "Save"
        ok_btn.TextColor3 = Color3.new(1, 1, 1)
        ok_btn.BackgroundColor3 = Color3.fromRGB(50, 80, 50)
        ok_btn.BorderSizePixel = 0
        ok_btn.Font = Enum.Font.SourceSansBold
        ok_btn.Parent = frame

        local cancel_btn = Instance.new("TextButton")
        cancel_btn.Size = UDim2.new(0.4, 0, 0, 30)
        cancel_btn.Position = UDim2.new(0.55, 0, 0.68, 0)
        cancel_btn.Text = "Cancel"
        cancel_btn.TextColor3 = Color3.new(1, 1, 1)
        cancel_btn.BackgroundColor3 = Color3.fromRGB(80, 50, 50)
        cancel_btn.BorderSizePixel = 0
        cancel_btn.Font = Enum.Font.SourceSansBold
        cancel_btn.Parent = frame

        local function finish(new_name)
            if new_name and new_name ~= "" then
                new_name = new_name:gsub("[^%w%s%-_]", ""):sub(1, 20)
                local content = ""
                if _isfile(path) then
                    content = _readfile(path)
                    if content:find("config_custom_name=") then
                        content = content:gsub("config_custom_name=[^\n\r]+", "config_custom_name=" .. new_name)
                    else
                        content = "config_custom_name=" .. new_name .. "\n" .. content
                    end
                else
                    content = "config_custom_name=" .. new_name .. "\n"
                end
                _writefile(path, content)
                update_slot_names()
                safe_notify("Renamed Slot " .. slot .. " to: " .. new_name .. ". Reload script to see UI label change.", "success")
            end
            sg:Destroy()
        end

        ok_btn.MouseButton1Click:Connect(function()
            finish(textbox.Text)
        end)

        cancel_btn.MouseButton1Click:Connect(function()
            finish(nil)
        end)

        textbox.FocusLost:Connect(function(enter)
            if enter then
                finish(textbox.Text)
            end
        end)

        textbox:CaptureFocus()
    end

    local function save_autoload_slot(slot)
        local path = get_config_path("Fallen_Autoload.txt")
        _writefile(path, tostring(slot))
    end

    local function get_autoload_slot()
        local path = get_config_path("Fallen_Autoload.txt")
        if _isfile(path) then
            local content = _readfile(path)
            local slot = tonumber(content)
            if slot and slot >= 1 and slot <= 5 then
                return slot
            end
        end
        return nil
    end

        update_slot_names()

        menu.add_group("Fallen", "Config")
        menu.add_combo("Fallen", "Config", "config_slot", "Config Slot", slot_display_names, 0, {
            callback = function(val)
                local slot = val + 1
                update_slot_names()
                local current_name = slot_display_names[slot]
                safe_notify("Selected: " .. current_name, "info")
            end
        })
        menu.add_button("Fallen", "Config", "save_config", "Save Config", function()
            local slot = menu.get("config_slot") + 1
            local name = "Fallen_Config_Slot_" .. slot .. ".txt"
            save_config(name)
            save_autoload_slot(slot)
        end)
        menu.add_button("Fallen", "Config", "load_config", "Load Config", function()
            local slot = menu.get("config_slot") + 1
            local name = "Fallen_Config_Slot_" .. slot .. ".txt"
            load_config(name)
            save_autoload_slot(slot)
        end)
        menu.add_button("Fallen", "Config", "rename_config", "Rename Config Slot", function()
            local slot = menu.get("config_slot") + 1
            rename_config_with_input(slot)
        end)
        menu.add_button("Fallen", "Config", "list_configs", "Refresh Slots", function()
            update_slot_names()
            local found = {}
            for i = 1, 5 do
                table.insert(found, i .. ": " .. slot_display_names[i])
            end
            safe_notify("Current Slots:\n" .. table.concat(found, "\n"), "info")
        end)
        menu.add_button("Fallen", "Config", "delete_config", "Clear Slot", function()
            local slot = menu.get("config_slot") + 1
            local name = "Fallen_Config_Slot_" .. slot .. ".txt"
            local path = get_config_path(name)
            if _isfile(path) then
                _delfile(path)
                safe_notify("Cleared Slot " .. slot, "success")
            else
                safe_notify("Slot " .. slot .. " is already empty", "warning")
            end
        end)

end

cache_settings()
refresh_game_folders()
spider_toggle_state = menu.get("spider_enabled") or false
slowfall_toggle_state = menu.get("slowfall_enabled") or false

local function get_autoload_slot_global()
    local path = get_config_path("Fallen_Autoload.txt")
    if _isfile(path) then
        local content = _readfile(path)
        local slot = tonumber(content)
        if slot and slot >= 1 and slot <= 5 then
            return slot
        end
    end
    return nil
end

local autoload_slot = get_autoload_slot_global()
if autoload_slot then
    local name = "Fallen_Config_Slot_" .. autoload_slot .. ".txt"
    if load_config(name) then
        print("[FALLEN] Autoloaded config slot " .. autoload_slot)
        menu.set("config_slot", autoload_slot - 1)
    else
        load_config("Fallen_Config.txt")
    end
else
    load_config("Fallen_Config.txt")
end

if lp then
    local pid = lp.UserId
    local sid = tostring(pid)
    print("[FALLEN] Initializing target set with " .. #user_ids .. " IDs")
    if target_set[pid] or target_set[sid] then
        print("[FALLEN] Local player ID (" .. sid .. ") is in the tracking list.")
        safe_notify("TESTING: Your ID is in the mod list. Self-detection is ENABLED.", "success")
    else
        print("[FALLEN] Local player ID (" .. sid .. ") is NOT in the tracking list.")
    end
end

if DEBUG_MODE then
    debug_analyze_folders_once()
    print(debug_prefix .. "Optimized debug mode active")
end

    initialize_raid_detection()

    script_initialized = true
    print("Loaded Fallen By Kaytee & Surge edited by Cunzaki")

    pcall(scan_mods)

    if callbacks and callbacks.add then
        callbacks.add("on_frame", on_frame)
        print("[FALLEN] Registered via callbacks.add")
    elseif draw and not draw.callback then
        draw.callback = on_frame
        print("[FALLEN] Registered via draw.callback")
    end

