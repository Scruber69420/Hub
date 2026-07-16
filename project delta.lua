menu.add_tab("Project Delta", "D", "full")
menu.add_group("Project Delta", "ESP")
menu.add_checkbox("Project Delta", "ESP", "delta_container_enabled", "Enable Containers", true, { colorpicker = {0.5, 0.5, 1, 1} })
menu.add_checkbox("Project Delta", "ESP", "delta_container_contents", "Show Contents", false, { parent = "delta_container_enabled" })
menu.add_slider_int("Project Delta", "ESP", "delta_container_range", "Container Range", 50, 2000, 300, { parent = "delta_container_enabled" })
menu.add_checkbox("Project Delta", "ESP", "delta_quest_enabled", "Enable Quest Items", true, { colorpicker = {1, 0.5, 1, 1} })
menu.add_slider_int("Project Delta", "ESP", "delta_quest_range", "Quest Range", 50, 2000, 500, { parent = "delta_quest_enabled" })
menu.add_checkbox("Project Delta", "ESP", "delta_items_enabled", "Enable Dropped Items", true, { colorpicker = {1, 0.8, 0, 1} })
menu.add_slider_int("Project Delta", "ESP", "delta_items_range", "Item Range", 50, 2000, 200, { parent = "delta_items_enabled" })
menu.add_checkbox("Project Delta", "ESP", "delta_corpse_enabled", "Enable Corpses", true, { colorpicker = {1, 0, 0, 1} })
menu.add_checkbox("Project Delta", "ESP", "delta_corpse_contents", "Show Corpse Loot", true, { parent = "delta_corpse_enabled" })
menu.add_slider_int("Project Delta", "ESP", "delta_corpse_range", "Corpse Range", 50, 2000, 300, { parent = "delta_corpse_enabled" })
menu.add_checkbox("Project Delta", "ESP", "delta_npc_enabled", "Enable NPCs", true, { colorpicker = {1, 0.3, 0.3, 1} })
menu.add_checkbox("Project Delta", "ESP", "delta_npc_box", "Box", true, { parent = "delta_npc_enabled", colorpicker = {1, 0.3, 0.3, 1} })
menu.add_checkbox("Project Delta", "ESP", "delta_npc_health", "Health Bar", true, { parent = "delta_npc_enabled" })
menu.add_checkbox("Project Delta", "ESP", "delta_npc_name", "Name", true, { parent = "delta_npc_enabled", colorpicker = {1, 0.3, 0.3, 1} })
menu.add_checkbox("Project Delta", "ESP", "delta_npc_dist", "Distance", true, { parent = "delta_npc_enabled", colorpicker = {0.7, 0.7, 0.7, 1} })
menu.add_checkbox("Project Delta", "ESP", "delta_npc_skeleton", "Skeleton", false, { parent = "delta_npc_enabled", colorpicker = {1, 1, 1, 1} })
menu.add_slider_int("Project Delta", "ESP", "delta_npc_range", "NPC Range", 50, 2000, 500, { parent = "delta_npc_enabled" })
menu.add_separator("Project Delta", "ESP", "delta_sep1")
menu.add_checkbox("Project Delta", "ESP", "delta_player_inspect", "Player Inventory Viewer", true, { colorpicker = {0.4, 0.8, 1, 1} })
menu.add_group("Project Delta", "NPC Aimbot", 0, true)
menu.add_checkbox("Project Delta", "NPC Aimbot", "delta_npc_aim_enabled", "Enable NPC Aimbot", false, { key = 2, show_mode = false })
menu.add_slider_int("Project Delta", "NPC Aimbot", "delta_npc_aim_fov", "FOV Radius", 50, 500, 150, { parent = "delta_npc_aim_enabled" })
menu.add_slider_int("Project Delta", "NPC Aimbot", "delta_npc_aim_smooth", "Smoothing", 1, 20, 5, { parent = "delta_npc_aim_enabled" })
menu.add_combo("Project Delta", "NPC Aimbot", "delta_npc_aim_bone", "Target Bone", { "Head", "Chest", "Pelvis" }, 0, { parent = "delta_npc_aim_enabled" })
menu.add_checkbox("Project Delta", "NPC Aimbot", "delta_npc_aim_prediction", "Velocity Prediction", true, { parent = "delta_npc_aim_enabled" })
menu.add_checkbox("Project Delta", "NPC Aimbot", "delta_npc_aim_draw_fov", "Show FOV Circle", true, { parent = "delta_npc_aim_enabled" })

local sqrt = math.sqrt
local format = string.format

local CONFIG_NAME = "delta_esp_config.txt"

local function get_config_path()
    local appdata = os.getenv("LOCALAPPDATA")
    if appdata then
        return appdata .. "\\Project Vector\\Scripts\\" .. CONFIG_NAME
    end
    return CONFIG_NAME
end

local function safe_menu_get(id)
    local ok, val = pcall(function() return menu.get(id) end)
    return ok and val or false
end

local function safe_menu_get_color(id)
    local ok, col = pcall(function() return menu.get_color(id) end)
    return ok and col or {1, 1, 1, 1}
end

local function safe_menu_get_key(id)
    local ok, key = pcall(function() return menu.get_key(id) end)
    return ok and key or 0
end

local SAVE_ITEMS = {
    { id = "delta_container_enabled", type = "bool", color = true },
    { id = "delta_container_contents", type = "bool" },
    { id = "delta_container_range", type = "int" },
    { id = "delta_quest_enabled", type = "bool", color = true },
    { id = "delta_quest_range", type = "int" },
    { id = "delta_items_enabled", type = "bool", color = true },
    { id = "delta_items_range", type = "int" },
    { id = "delta_corpse_enabled", type = "bool", color = true },
    { id = "delta_corpse_contents", type = "bool" },
    { id = "delta_corpse_range", type = "int" },
    { id = "delta_npc_enabled", type = "bool", color = true },
    { id = "delta_npc_box", type = "bool", color = true },
    { id = "delta_npc_health", type = "bool" },
    { id = "delta_npc_name", type = "bool", color = true },
    { id = "delta_npc_dist", type = "bool", color = true },
    { id = "delta_npc_skeleton", type = "bool", color = true },
    { id = "delta_npc_range", type = "int" },
    { id = "delta_player_inspect", type = "bool", color = true },
    { id = "delta_npc_aim_enabled", type = "bool", key = true },
    { id = "delta_npc_aim_fov", type = "int" },
    { id = "delta_npc_aim_smooth", type = "int" },
    { id = "delta_npc_aim_bone", type = "int" },
    { id = "delta_npc_aim_prediction", type = "bool" },
    { id = "delta_npc_aim_draw_fov", type = "bool" },
}

local function save_config()
    local ok, result = pcall(function()
        local path = get_config_path()
        local file = io.open(path, "w")
        if not file then
            print("[Project Delta] Failed to open config file for writing")
            return false
        end
        for _, item in ipairs(SAVE_ITEMS) do
            local id = item.id
            local val = safe_menu_get(id)
            if item.type == "bool" then
                file:write(id .. "=" .. (val and "1" or "0") .. "\n")
            elseif item.type == "int" then
                file:write(id .. "=" .. tostring(tonumber(val) or 0) .. "\n")
            end
            if item.color then
                local col = safe_menu_get_color(id)
                if col then
                    file:write(id .. "_color=" .. string.format("%.4f,%.4f,%.4f,%.4f", col[1] or 1, col[2] or 1, col[3] or 1, col[4] or 1) .. "\n")
                end
            end
            if item.key then
                file:write(id .. "_key=" .. tostring(safe_menu_get_key(id)) .. "\n")
            end
        end
        file:close()
        print("[Project Delta] Config saved successfully")
        return true
    end)
    if not ok then
        print("[Project Delta] Config save error: " .. tostring(result))
        return false
    end
    return result
end

local function load_config()
    local ok, result = pcall(function()
        local path = get_config_path()
        local file = io.open(path, "r")
        if not file then
            print("[Project Delta] No config file found")
            return false
        end
        local data = {}
        for line in file:lines() do
            local key, value = line:match("^([^=]+)=(.*)$")
            if key and value then
                data[key] = value
            end
        end
        file:close()
        for _, item in ipairs(SAVE_ITEMS) do
            local id = item.id
            if data[id] then
                if item.type == "bool" then
                    pcall(function() menu.set(id, data[id] == "1") end)
                elseif item.type == "int" then
                    pcall(function() menu.set(id, tonumber(data[id]) or 0) end)
                end
            end
            if item.color and data[id .. "_color"] then
                local r, g, b, a = data[id .. "_color"]:match("([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)")
                if r then
                    pcall(function() menu.set_color(id, { tonumber(r), tonumber(g), tonumber(b), tonumber(a) }) end)
                end
            end
            if item.key and data[id .. "_key"] then
                pcall(function() menu.set_key(id, tonumber(data[id .. "_key"]) or 0) end)
            end
        end
        print("[Project Delta] Config loaded successfully")
        return true
    end)
    if not ok then
        print("[Project Delta] Config load error: " .. tostring(result))
        return false
    end
    return result
end

menu.add_group("Project Delta", "Config")
menu.add_button("Project Delta", "Config", "delta_save_config", "Save Config", function() save_config() end)
menu.add_button("Project Delta", "Config", "delta_load_config", "Load Config", function() load_config() end)

local world = {
    items = {},
    corpses = {},
    containers = {},
    quests = {},
    npcs = {},
    players = {},
    cam_x = 0, cam_y = 0, cam_z = 0
}

local folders = {
    workspace = nil,
    drops = nil,
    containers = nil,
    quests = nil,
    ai_zones = nil,
    last_update = 0
}

local cfg = {}

local colors = {
    gray = { 0.7, 0.7, 0.7, 1 }
}

local skeleton_pairs = {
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

local aim_bones = { [0] = "Head", [1] = "UpperTorso", [2] = "LowerTorso" }

local function is_valid(inst)
    if not inst then return false end
    local ok, parent = pcall(function() return inst.Parent end)
    return ok and parent ~= nil
end

local function get_root(model)
    if not model then return nil end
    local root = model:FindFirstChild("Root") or model:FindFirstChild("MainPart") or model:FindFirstChild("Part")
    if root then return root end
    return model:FindFirstChildOfClass("BasePart")
end

local function get_dist(x1, y1, z1, x2, y2, z2)
    local dx, dy, dz = x1 - x2, y1 - y2, z1 - z2
    return sqrt(dx*dx + dy*dy + dz*dz)
end

local function refresh_folders()
    local now = utility.get_tick_count()
    if folders.workspace and (now - folders.last_update) < 500 then
        return true
    end
    folders.last_update = now
    local ws = game.Workspace
    if not ws then return false end
    if folders.workspace ~= ws or not is_valid(folders.workspace) then
        folders.workspace = ws
        folders.drops = nil
        folders.containers = nil
        folders.quests = nil
        folders.ai_zones = nil
        world.items = {}
        world.corpses = {}
        world.containers = {}
        world.quests = {}
        world.npcs = {}
    end
    if not folders.drops or not is_valid(folders.drops) then
        folders.drops = ws:FindFirstChild("DroppedItems") or ws:FindFirstChild("RuntimeItems") or ws:FindFirstChild("Drops")
    end
    if not folders.containers or not is_valid(folders.containers) then
        folders.containers = ws:FindFirstChild("Containers")
    end
    if not folders.quests or not is_valid(folders.quests) then
        folders.quests = ws:FindFirstChild("QuestItems")
    end
    if not folders.ai_zones or not is_valid(folders.ai_zones) then
        folders.ai_zones = ws:FindFirstChild("AiZones")
    end
    return true
end

local function get_inventory_contents(model)
    local inv = model:FindFirstChild("Inventory")
    if not inv then return nil end
    local children = inv:GetChildren()
    if #children == 0 then return nil end
    local counts = {}
    for i = 1, #children do
        local item = children[i]
        if item.Name ~= "" then
            counts[item.Name] = (counts[item.Name] or 0) + 1
        end
    end
    local contents = {}
    for name, count in pairs(counts) do
        contents[#contents + 1] = count > 1 and (name .. " x" .. count) or name
    end
    return #contents > 0 and contents or nil
end

local function scan_items()
    if not folders.drops then
        world.items = {}
        world.corpses = {}
        return
    end
    local items_result = {}
    local corpses_result = {}
    
    local function process_model(model)
        if model.ClassName ~= "Model" or model.Name == "" then return end
        local part = get_root(model)
        if not part then return end
        
        -- Check if it's a corpse (has Humanoid with 0 health)
        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum then
            local hp = hum.Health or 0
            if hp <= 0 then
                -- It's a dead player/corpse
                local contents = get_inventory_contents(model)
                corpses_result[#corpses_result + 1] = {
                    name = model.Name,
                    part = part,
                    contents = contents
                }
                return
            end
        end
        
        -- Regular dropped item
        items_result[#items_result + 1] = { name = model.Name, part = part }
    end
    
    local children = folders.drops:GetChildren()
    for i = 1, #children do
        local child = children[i]
        if child.ClassName == "Folder" then
            local items = child:GetChildren()
            for j = 1, #items do
                process_model(items[j])
            end
        elseif child.ClassName == "Model" then
            process_model(child)
        end
    end
    
    world.items = items_result
    world.corpses = corpses_result
end

local function scan_containers()
    if not folders.containers then
        world.containers = {}
        return
    end
    local result = {}
    local function process(model)
        if model.ClassName ~= "Model" or model.Name == "" then return end
        local part = get_root(model)
        if not part then return end
        local contents = get_inventory_contents(model)
        if not contents then return end
        result[#result + 1] = { name = model.Name, part = part, contents = contents }
    end
    local children = folders.containers:GetChildren()
    for i = 1, #children do
        local child = children[i]
        if child.ClassName == "Folder" then
            local models = child:GetChildren()
            for j = 1, #models do
                process(models[j])
            end
        else
            process(child)
        end
    end
    world.containers = result
end

local function scan_quests()
    if not folders.quests then
        world.quests = {}
        return
    end
    local result = {}
    local function process(model)
        if model.ClassName ~= "Model" or model.Name == "" then return end
        local part = get_root(model)
        if part then
            result[#result + 1] = { name = model.Name, part = part }
        end
    end
    local children = folders.quests:GetChildren()
    for i = 1, #children do
        local child = children[i]
        if child.ClassName == "Folder" then
            local models = child:GetChildren()
            for j = 1, #models do
                process(models[j])
            end
        else
            process(child)
        end
    end
    world.quests = result
end

local function scan_npcs()
    if not folders.ai_zones then
        world.npcs = {}
        return
    end
    local result = {}
    local zones = folders.ai_zones:GetChildren()
    for i = 1, #zones do
        local zone = zones[i]
        if zone.ClassName == "Folder" then
            local npcs = zone:GetChildren()
            for j = 1, #npcs do
                local npc = npcs[j]
                if npc.ClassName == "Model" and npc.Name ~= "" then
                    local hum = npc:FindFirstChildOfClass("Humanoid")
                    local head = npc:FindFirstChild("Head")
                    if hum and head then
                        local hp = hum.Health
                        if hp and hp > 0 then
                            local parts = {}
                            local npc_children = npc:GetChildren()
                            for k = 1, #npc_children do
                                local p = npc_children[k]
                                if p:IsA("BasePart") then
                                    local size = p.Size
                                    if size then
                                        parts[p.Name] = {
                                            part = p,
                                            hx = size.X * 0.5,
                                            hy = size.Y * 0.5,
                                            hz = size.Z * 0.5
                                        }
                                    end
                                end
                            end
                            result[#result + 1] = {
                                name = npc.Name,
                                hum = hum,
                                head = head,
                                parts = parts
                            }
                        end
                    end
                end
            end
        end
    end
    world.npcs = result
end

local function scan_players()
    local result = {}
    if not entity or not entity.GetPlayers then
        world.players = result
        return
    end
    local players = entity.GetPlayers()
    if not players then
        world.players = result
        return
    end
    local rep = game.ReplicatedStorage
    local rep_players = rep and rep:FindFirstChild("Players")
    for i = 1, #players do
        local p = players[i]
        if p and p.IsValid and p.IsAlive then
            local pname = p.Name or ""
            local inv = {}
            local equipped = nil
            if rep_players then
                local data = rep_players:FindFirstChild(pname)
                if data then
                    local inv_folder = data:FindFirstChild("Inventory")
                    if inv_folder then
                        local items = inv_folder:GetChildren()
                        for j = 1, #items do
                            local item = items[j]
                            if item.Name ~= "" then
                                inv[#inv + 1] = item.Name
                            end
                        end
                    end
                    local status = data:FindFirstChild("Status")
                    if status then
                        local gv = status:FindFirstChild("GameplayVariables")
                        if gv then
                            local eq = gv:FindFirstChild("EquippedTool")
                            if eq and eq.Value then
                                local val = eq.Value
                                if type(val) == "string" and val ~= "" then
                                    equipped = val
                                elseif type(val) == "userdata" then
                                    equipped = val.Name
                                end
                            end
                        end
                    end
                end
            end
            result[#result + 1] = {
                name = p.DisplayName or pname,
                entity = p,
                inventory = inv,
                equipped = equipped
            }
        end
    end
    world.players = result
end

local function update_world()
    if not refresh_folders() then return end
    scan_items()
    scan_containers()
    scan_quests()
end

local function update_npcs()
    if not refresh_folders() then return end
    scan_npcs()
end

local function update_camera()
    local pos = camera.get_position()
    if pos then
        world.cam_x = pos.X
        world.cam_y = pos.Y
        world.cam_z = pos.Z
    end
end

local function cache_settings()
    cfg.container = safe_menu_get("delta_container_enabled")
    cfg.container_col = safe_menu_get_color("delta_container_enabled")
    cfg.container_range = safe_menu_get("delta_container_range")
    cfg.contents = safe_menu_get("delta_container_contents")
    cfg.quest = safe_menu_get("delta_quest_enabled")
    cfg.quest_col = safe_menu_get_color("delta_quest_enabled")
    cfg.quest_range = safe_menu_get("delta_quest_range")
    cfg.items = safe_menu_get("delta_items_enabled")
    cfg.items_col = safe_menu_get_color("delta_items_enabled")
    cfg.items_range = safe_menu_get("delta_items_range")
    cfg.corpse = safe_menu_get("delta_corpse_enabled")
    cfg.corpse_col = safe_menu_get_color("delta_corpse_enabled")
    cfg.corpse_range = safe_menu_get("delta_corpse_range")
    cfg.corpse_contents = safe_menu_get("delta_corpse_contents")
    cfg.npc = safe_menu_get("delta_npc_enabled")
    cfg.npc_range = safe_menu_get("delta_npc_range")
    cfg.npc_box = safe_menu_get("delta_npc_box")
    cfg.npc_box_col = safe_menu_get_color("delta_npc_box")
    cfg.npc_hp = safe_menu_get("delta_npc_health")
    cfg.npc_name = safe_menu_get("delta_npc_name")
    cfg.npc_name_col = safe_menu_get_color("delta_npc_name")
    cfg.npc_dist = safe_menu_get("delta_npc_dist")
    cfg.npc_dist_col = safe_menu_get_color("delta_npc_dist")
    cfg.npc_skel = safe_menu_get("delta_npc_skeleton")
    cfg.npc_skel_col = safe_menu_get_color("delta_npc_skeleton")
    cfg.inspect = safe_menu_get("delta_player_inspect")
    cfg.inspect_col = safe_menu_get_color("delta_player_inspect")
    cfg.aim = safe_menu_get("delta_npc_aim_enabled")
    cfg.aim_fov = safe_menu_get("delta_npc_aim_fov")
    cfg.aim_smooth = safe_menu_get("delta_npc_aim_smooth")
    cfg.aim_bone = safe_menu_get("delta_npc_aim_bone")
    cfg.aim_prediction = safe_menu_get("delta_npc_aim_prediction")
    cfg.aim_draw_fov = safe_menu_get("delta_npc_aim_draw_fov")
end

local function draw_items()
    if not cfg.items or #world.items == 0 then return end
    local cx, cy, cz = world.cam_x, world.cam_y, world.cam_z
    local max_dist = cfg.items_range
    local col = cfg.items_col
    for i = 1, #world.items do
        local d = world.items[i]
        if d.part then
            local pos = d.part.Position
            if pos then
                local dist = get_dist(pos.X, pos.Y, pos.Z, cx, cy, cz)
                if dist <= max_dist then
                    local sx, sy, vis = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                    if vis then
                        local txt = format("%s [%dm]", d.name, dist)
                        local tw = draw.get_text_size(txt, 14)
                        draw.text(sx - tw * 0.5, sy, txt, col, 14)
                    end
                end
            end
        end
    end
end

local function draw_corpses()
    if not cfg.corpse or #world.corpses == 0 then return end
    local cx, cy, cz = world.cam_x, world.cam_y, world.cam_z
    local max_dist = cfg.corpse_range
    local col = cfg.corpse_col
    for i = 1, #world.corpses do
        local d = world.corpses[i]
        if d.part then
            local pos = d.part.Position
            if pos then
                local dist = get_dist(pos.X, pos.Y, pos.Z, cx, cy, cz)
                if dist <= max_dist then
                    local sx, sy, vis = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                    if vis then
                        local txt = format("Corpse: %s [%dm]", d.name, dist)
                        local tw = draw.get_text_size(txt, 14)
                        draw.text(sx - tw * 0.5, sy, txt, col, 14)
                        -- Draw corpse inventory
                        if cfg.corpse_contents and d.contents then
                            local ly = sy + 14
                            for j = 1, #d.contents do
                                local itxt = d.contents[j]
                                local itw = draw.get_text_size(itxt, 11)
                                draw.text(sx - itw * 0.5, ly, itxt, colors.gray, 11)
                                ly = ly + 12
                            end
                        end
                    end
                end
            end
        end
    end
end

local function draw_containers()
    if not cfg.container or #world.containers == 0 then return end
    local cx, cy, cz = world.cam_x, world.cam_y, world.cam_z
    local max_dist = cfg.container_range
    local col = cfg.container_col
    for i = 1, #world.containers do
        local d = world.containers[i]
        if d.part then
            local pos = d.part.Position
            if pos then
                local dist = get_dist(pos.X, pos.Y, pos.Z, cx, cy, cz)
                if dist <= max_dist then
                    local sx, sy, vis = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                    if vis then
                        local txt = format("%s [%dm]", d.name, dist)
                        local tw = draw.get_text_size(txt, 14)
                        draw.text(sx - tw * 0.5, sy, txt, col, 14)
                        if cfg.contents and d.contents then
                            local ly = sy + 14
                            for j = 1, #d.contents do
                                local itxt = d.contents[j]
                                local itw = draw.get_text_size(itxt, 11)
                                draw.text(sx - itw * 0.5, ly, itxt, colors.gray, 11)
                                ly = ly + 12
                            end
                        end
                    end
                end
            end
        end
    end
end

local function draw_quests()
    if not cfg.quest or #world.quests == 0 then return end
    local cx, cy, cz = world.cam_x, world.cam_y, world.cam_z
    local max_dist = cfg.quest_range
    local col = cfg.quest_col
    for i = 1, #world.quests do
        local d = world.quests[i]
        if d.part then
            local pos = d.part.Position
            if pos then
                local dist = get_dist(pos.X, pos.Y, pos.Z, cx, cy, cz)
                if dist <= max_dist then
                    local sx, sy, vis = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                    if vis then
                        local txt = format("%s [%dm]", d.name, dist)
                        local tw = draw.get_text_size(txt, 14)
                        draw.text(sx - tw * 0.5, sy, txt, col, 14)
                    end
                end
            end
        end
    end
end

local function get_bounds(parts)
    local min_x, min_y, max_x, max_y = 10000, 10000, -10000, -10000
    local valid = false
    for _, d in pairs(parts) do
        if d.part then
            local p = d.part.Position
            if p then
                local px, py, pz = p.X, p.Y, p.Z
                local hx, hy, hz = d.hx, d.hy, d.hz
                for ox = -1, 1, 2 do
                    for oy = -1, 1, 2 do
                        for oz = -1, 1, 2 do
                            local sx, sy, vis = utility.WorldToScreen(px + hx*ox, py + hy*oy, pz + hz*oz)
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
        end
    end
    return valid and { x = min_x, y = min_y, w = max_x - min_x, h = max_y - min_y } or nil
end

local function draw_npcs()
    if not cfg.npc or #world.npcs == 0 then return end
    local cx, cy, cz = world.cam_x, world.cam_y, world.cam_z
    local max_dist = cfg.npc_range
    for i = 1, #world.npcs do
        local n = world.npcs[i]
        if n.head and n.hum then
            local hpos = n.head.Position
            if hpos then
                local hp = n.hum.Health or 0
                local max_hp = n.hum.MaxHealth or 100
                if hp > 0 then
                    local dist = get_dist(hpos.X, hpos.Y, hpos.Z, cx, cy, cz)
                    if dist <= max_dist then
                        local b = get_bounds(n.parts)
                        if b then
                            if cfg.npc_box then
                                draw.box(b.x, b.y, b.w, b.h, cfg.npc_box_col, 0)
                            end
                            if cfg.npc_hp then
                                draw.health_bar(b.x, b.y, b.h, hp, max_hp)
                            end
                            local mid = b.x + b.w * 0.5
                            if cfg.npc_name then
                                local tw = draw.get_text_size(n.name, 14)
                                draw.text(mid - tw * 0.5, b.y - 16, n.name, cfg.npc_name_col, 14)
                            end
                            if cfg.npc_dist then
                                local txt = format("%dm", dist)
                                local tw = draw.get_text_size(txt, 12)
                                draw.text(mid - tw * 0.5, b.y + b.h + 2, txt, cfg.npc_dist_col, 12)
                            end
                            if cfg.npc_skel then
                                local screen = {}
                                for name, pd in pairs(n.parts) do
                                    if pd.part then
                                        local pos = pd.part.Position
                                        if pos then
                                            local bx, by, bv = utility.WorldToScreen(pos.X, pos.Y, pos.Z)
                                            if bv then screen[name] = { x = bx, y = by } end
                                        end
                                    end
                                end
                                for j = 1, #skeleton_pairs do
                                    local pair = skeleton_pairs[j]
                                    local a, sb = screen[pair[1]], screen[pair[2]]
                                    if a and sb then
                                        draw.line(a.x, a.y, sb.x, sb.y, cfg.npc_skel_col, 1.5)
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

local function draw_inventory()
    if not cfg.inspect or #world.players == 0 then return end
    local scx, scy = input.get_screen_center()
    local closest, closest_dist, closest_pos = nil, 250, nil
    for i = 1, #world.players do
        local d = world.players[i]
        local p = d.entity
        if p and p.IsValid and p.IsAlive then
            local pos = p.Position
            if pos then
                local hx, hy, hv = utility.WorldToScreen(pos.X, pos.Y + 2.5, pos.Z)
                local fx, fy, fv = utility.WorldToScreen(pos.X, pos.Y - 3, pos.Z)
                if hv and fv then
                    local cx, cy = (hx + fx) * 0.5, (hy + fy) * 0.5
                    local dx, dy = cx - scx, cy - scy
                    local dist = sqrt(dx * dx + dy * dy)
                    if dist < closest_dist then
                        closest_dist = dist
                        closest = d
                        closest_pos = { x = cx, y = math.max(hy, fy) + 5 }
                    end
                end
            end
        end
    end
    if closest and closest_pos then
        local sx, sy = closest_pos.x, closest_pos.y + 16
        if closest.equipped then
            local txt = "Weapon: " .. closest.equipped
            local tw = draw.get_text_size(txt, 12)
            draw.text(sx - tw * 0.5, sy, txt, cfg.inspect_col, 12)
            sy = sy + 14
        end
        for j = 1, #closest.inventory do
            local txt = closest.inventory[j]
            local tw = draw.get_text_size(txt, 12)
            draw.text(sx - tw * 0.5, sy, txt, colors.gray, 12)
            sy = sy + 14
        end
    end
end

local function run_aimbot()
    if not cfg.aim then return end
    local scx, scy = input.get_screen_center()
    if cfg.aim_draw_fov then
        draw.circle(scx, scy, cfg.aim_fov, { 1, 1, 1, 0.3 }, 64)
        if cfg.aim_prediction then
            local tw = draw.get_text_size("[PREDICT]", 12)
            draw.text(scx - tw * 0.5, scy + cfg.aim_fov + 5, "[PREDICT]", {0,1,1,1}, 12)
        end
    end
    local key = safe_menu_get_key("delta_npc_aim_enabled")
    if key == 0 then key = 2 end
    if not input.is_key_down(key) then return end
    local cx, cy, cz = world.cam_x, world.cam_y, world.cam_z
    local best_fov = cfg.aim_fov
    local best_pos = nil
    local bone_name = aim_bones[cfg.aim_bone]
    for i = 1, #world.npcs do
        local n = world.npcs[i]
        if n.hum and n.hum.Health > 0 then
            local pd = n.parts[bone_name]
            if pd and pd.part then
                local pos = pd.part.Position
                if pos then
                    local dist_to_target = get_dist(pos.X, pos.Y, pos.Z, cx, cy, cz)
                    local aim_x, aim_y, aim_z = pos.X, pos.Y, pos.Z
                    if cfg.aim_prediction then
                        local vel = pd.part.Velocity
                        if vel then
                            local pred_scale = dist_to_target / 1000
                            aim_x = pos.X + vel.X * pred_scale
                            aim_y = pos.Y + vel.Y * pred_scale
                            aim_z = pos.Z + vel.Z * pred_scale
                        end
                    end
                    local sx, sy, vis = utility.WorldToScreen(aim_x, aim_y, aim_z)
                    if vis then
                        local dx, dy = sx - scx, sy - scy
                        local fov = sqrt(dx * dx + dy * dy)
                        if fov < best_fov then
                            best_fov = fov
                            best_pos = { x = aim_x, y = aim_y, z = aim_z }
                        end
                    end
                end
            end
        end
    end
    if best_pos then
        camera.look_at(best_pos.x, best_pos.y, best_pos.z, cfg.aim_smooth)
    end
end

function on_frame()
    cache_settings()
    update_camera()
    draw_items()
    draw_corpses()
    draw_containers()
    draw_quests()
    draw_npcs()
    draw_inventory()
    run_aimbot()
end

thread.Create(update_world, 2000)
thread.Create(update_npcs, 500)
thread.Create(scan_players, 500)

update_camera()
scan_players()
update_world()
update_npcs()
load_config()

print("Loaded Delta ESP")