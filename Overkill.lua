menu.add_tab("OVERKILL", "O")
menu.add_group("OVERKILL", "Aimbot")
menu.add_group("OVERKILL", "ESP")

menu.add_checkbox("OVERKILL", "Aimbot", "aim_enabled", "Enable Aimbot", true)
menu.add_combo("OVERKILL", "Aimbot", "aim_target_part", "Aim At", {"Head", "Torso"}, 0, { parent = "aim_enabled" })
menu.add_slider_float("OVERKILL", "Aimbot", "aim_fov", "FOV Radius", 50, 400, 200, { parent = "aim_enabled" })
menu.add_slider_float("OVERKILL", "Aimbot", "aim_speed", "Aim Speed", 0.01, 1, 0.08, { parent = "aim_enabled" })
menu.add_slider_int("OVERKILL", "Aimbot", "aim_snap_radius", "Snap Radius", 0, 200, 60, { parent = "aim_enabled" })
menu.add_checkbox("OVERKILL", "Aimbot", "aim_target_lock", "Target Lock", true, { parent = "aim_enabled" })
menu.add_checkbox("OVERKILL", "Aimbot", "aim_fov_visible", "Show FOV Circle", true, { parent = "aim_enabled" })
menu.add_colorpicker("OVERKILL", "Aimbot", "aim_fov_color", "FOV Circle Color", {1, 1, 1, 0.4}, { parent = "aim_fov_visible" })
menu.add_colorpicker("OVERKILL", "Aimbot", "aim_fov_locked_color", "FOV Locked Color", {1, 0.3, 0.3, 0.7}, { parent = "aim_fov_visible" })
menu.add_hotkey("OVERKILL", "Aimbot", "aim_key", "Aim Key", 0x02)

menu.add_checkbox("OVERKILL", "ESP", "esp_enabled", "Enable ESP", true)
menu.add_checkbox("OVERKILL", "ESP", "esp_box", "Box", true, { parent = "esp_enabled" })
menu.add_combo("OVERKILL", "ESP", "esp_box_style", "Box Style", {"Full", "Corner"}, 0, { parent = "esp_box" })
menu.add_colorpicker("OVERKILL", "ESP", "esp_box_color", "Box Color", {0, 1, 0, 1}, { parent = "esp_box" })
menu.add_checkbox("OVERKILL", "ESP", "esp_skeleton", "Skeleton", false, { parent = "esp_enabled" })
menu.add_colorpicker("OVERKILL", "ESP", "esp_skeleton_color", "Skeleton Color", {1, 1, 0, 1}, { parent = "esp_skeleton" })
menu.add_checkbox("OVERKILL", "ESP", "esp_distance", "Distance", true, { parent = "esp_enabled" })
menu.add_checkbox("OVERKILL", "ESP", "esp_tracer", "Tracer Line", false, { parent = "esp_enabled" })
menu.add_colorpicker("OVERKILL", "ESP", "esp_tracer_color", "Tracer Color", {1, 1, 1, 0.5}, { parent = "esp_tracer" })
menu.add_combo("OVERKILL", "ESP", "esp_tracer_origin", "Tracer From", {"Bottom", "Center", "Top"}, 0, { parent = "esp_tracer" })
menu.add_checkbox("OVERKILL", "ESP", "esp_chams", "Chams", false, { parent = "esp_enabled" })
menu.add_combo("OVERKILL", "ESP", "esp_chams_style", "Chams Style", {"Filled", "Outline"}, 0, { parent = "esp_chams" })
menu.add_colorpicker("OVERKILL", "ESP", "esp_chams_color", "Chams Color", {0, 0.6, 1, 0.55}, { parent = "esp_chams" })
menu.add_checkbox("OVERKILL", "ESP", "esp_offscreen", "Off-Screen Arrows", false, { parent = "esp_enabled" })
menu.add_colorpicker("OVERKILL", "ESP", "esp_offscreen_color", "Arrow Color", {1, 0.6, 0, 0.9}, { parent = "esp_offscreen" })
menu.add_slider_int("OVERKILL", "ESP", "esp_max_distance", "Max Distance", 0, 2000, 500, { parent = "esp_enabled" })

local R6_BONES = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

local R15_BONES = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}

local npcs = {}
local localNpc = nil
local lockedTarget = nil
local dataReady = false

-- Double-buffer: scan thread writes here, on_frame swaps atomically
local pendingNpcs = nil
local pendingLocal = nil

local function readPosition(part) return part.Position end
local function readSize(part) return part.Size end

local function getCharacterFromHead(head)
    local current = head.Parent
    while current do
        if current.ClassName == "Model" then
            local humanoid = current:find_first_child("Humanoid")
            if humanoid then
                return current
            end
        end
        current = current.Parent
    end
    return nil
end

local function findRootAndRig(character)
    local upperTorso = character:find_first_child("UpperTorso")
    local lowerTorso = character:find_first_child("LowerTorso")
    if upperTorso and lowerTorso then
        return upperTorso, "R15"
    end

    local torso = character:find_first_child("Torso")
    if torso then
        return torso, "R6"
    end

    local hrp = character:find_first_child("HumanoidRootPart")
    if hrp then
        return hrp, nil
    end

    return nil, nil
end

local function collectBoneParts(character, rig)
    local bones = rig == "R15" and R15_BONES or (rig == "R6" and R6_BONES or nil)
    if not bones then return nil end

    local parts = {}
    for _, bone in ipairs(bones) do
        for _, name in ipairs(bone) do
            if not parts[name] then
                parts[name] = character:find_first_child(name)
            end
        end
    end
    return parts
end

local function buildNpcEntry(head)
    local character = getCharacterFromHead(head)
    if not character then return nil end

    local root, rig = findRootAndRig(character)
    if not root then return nil end

    return {
        character = character,
        head = head,
        root = root,
        humanoid = character:find_first_child("Humanoid"),
        parts = rig and collectBoneParts(character, rig) or nil,
        rig = rig,
        name = character.Name,
    }
end

local CHUNK_NODES = 90
local scanStack = nil
local scanHeads = nil
local existingByCharacter = {}

local function beginScan()
    local ws = game.workspace
    if not ws then return end
    scanStack = { ws }
    scanHeads = {}

    existingByCharacter = {}
    for _, npc in ipairs(npcs) do
        existingByCharacter[npc.character] = npc
    end
end

local function finishScan()
    local found = {}
    local seen = {}
    for _, head in ipairs(scanHeads) do
        local character = getCharacterFromHead(head)
        if character and not seen[character] then
            seen[character] = true
            local entry = existingByCharacter[character] or buildNpcEntry(head)
            if entry then
                found[#found + 1] = entry
            end
        end
    end

    local camPos = camera.get_position()
    local closest, closestDist = nil, math.huge
    if camPos then
        for _, npc in ipairs(found) do
            local ok, pos = pcall(readPosition, npc.head)
            if ok and pos then
                local dx, dy, dz = pos.x - camPos.x, pos.y - camPos.y, pos.z - camPos.z
                local dist = dx * dx + dy * dy + dz * dz
                if dist < closestDist then
                    closestDist = dist
                    closest = npc
                end
            end
        end
    end

    -- Write to pending buffer — on_frame will swap on next tick
    pendingNpcs  = found
    pendingLocal = closest
end

local function discoveryStep()
    if not scanStack then
        beginScan()
        return
    end

    local budget = CHUNK_NODES
    while budget > 0 and #scanStack > 0 do
        local node = table.remove(scanStack)
        local ok, children = pcall(function() return node:get_children() end)
        if ok and children then
            for _, child in ipairs(children) do
                local okName, isHead = pcall(function()
                    return (child.ClassName == "Part" or child.ClassName == "MeshPart")
                        and (child.Name == "Head" or child.Name == "HeadHitbox")
                end)
                if okName and isHead then
                    scanHeads[#scanHeads + 1] = child
                end
                scanStack[#scanStack + 1] = child
            end
        end
        budget = budget - 1
    end

    if #scanStack == 0 then
        finishScan()
        scanStack = nil
    end
end

local function discoveryTick()
    local ok = pcall(discoveryStep)
    if not ok then
        scanStack = nil
    end
end

local function getBounds(npc)
    local okHead, headPos = pcall(readPosition, npc.head)
    local okRoot, rootPos = pcall(readPosition, npc.root)
    if not okHead or not headPos or not okRoot or not rootPos then return nil end

    local hx, hy, hOnScreen = utility.world_to_screen(headPos.x, headPos.y, headPos.z)
    local rx, ry, rOnScreen = utility.world_to_screen(rootPos.x, rootPos.y, rootPos.z)
    if not hOnScreen and not rOnScreen then return nil end

    local halfHeight = math.abs(ry - hy)
    if halfHeight < 1 then halfHeight = 1 end

    local top = hy - halfHeight * 0.4
    local bottom = ry + halfHeight * 1.3
    local height = bottom - top
    local width = height * 0.45
    local centerX = (hx + rx) / 2

    return {
        x = centerX - width / 2,
        y = top,
        w = width,
        h = height,
        screenX = centerX,
        screenY = (top + bottom) / 2,
    }
end

local function getPartScreen(part)
    if not part then return nil end
    local ok, pos = pcall(readPosition, part)
    if not ok or not pos then return nil end
    local sx, sy, onScreen = utility.world_to_screen(pos.x, pos.y, pos.z)
    if not onScreen then return nil end
    return sx, sy
end

local function drawSkeleton(npc, color)
    local bones = npc.rig == "R15" and R15_BONES or (npc.rig == "R6" and R6_BONES or nil)
    if not bones then return end

    for _, bone in ipairs(bones) do
        local a, b = npc.parts[bone[1]], npc.parts[bone[2]]
        if a and b then
            local ax, ay = getPartScreen(a)
            local bx, by = getPartScreen(b)
            if ax and bx then
                draw.line(ax, ay, bx, by, color)
            end
        end
    end
end

local function getAimPoint(npc, targetPart)
    if targetPart == 1 then
        return getPartScreen(npc.root)
    else
        return getPartScreen(npc.head)
    end
end

local function collectHullPoints(npc)
    local points = {}

    local function addCorners(part)
        if not part then return end
        local okP, pos = pcall(readPosition, part)
        if not okP or not pos then return end
        local okS, size = pcall(readSize, part)
        local hx = (okS and size and size.x or 1.6) / 2
        local hy = (okS and size and size.y or 1.6) / 2
        local hz = (okS and size and size.z or 1.6) / 2

        for dx = -1, 1, 2 do
            for dy = -1, 1, 2 do
                for dz = -1, 1, 2 do
                    local sx, sy, onScreen = utility.world_to_screen(
                        pos.x + dx * hx, pos.y + dy * hy, pos.z + dz * hz)
                    if onScreen then
                        points[#points + 1] = { sx, sy }
                    end
                end
            end
        end
    end

    addCorners(npc.head)
    addCorners(npc.root)
    if npc.parts then
        for _, part in pairs(npc.parts) do
            addCorners(part)
        end
    end

    return points
end

local function drawChams(npc, color, style)
    local points = collectHullPoints(npc)
    if #points < 3 then return end

    local okHull, hull = pcall(draw.compute_hull, points)
    if not okHull or not hull then return end

    if style == 1 then
        pcall(draw.poly_closed, hull, color)
    else
        pcall(draw.poly_filled, hull, color)
    end
end

local function drawOffscreenArrow(npc, color, screenW, screenH)
    local camPos = camera.get_position()
    if not camPos then return end
    local okL, look = pcall(camera.get_look_vector)
    if not okL or not look then return end
    local okP, pos = pcall(readPosition, npc.root)
    if not okP or not pos then return end

    local dx, dz = pos.x - camPos.x, pos.z - camPos.z
    local rx, rz = -look.z, look.x
    local fwd = dx * look.x + dz * look.z
    local right = dx * rx + dz * rz
    local angle = math.atan2(right, -fwd)

    local cx, cy = screenW / 2, screenH / 2
    local radius = math.min(screenW, screenH) * 0.38
    local dirX, dirY = math.sin(angle), math.cos(angle)
    local ax, ay = cx + dirX * radius, cy + dirY * radius
    local perpX, perpY = -dirY, dirX
    local tip = { ax + dirX * 12, ay + dirY * 12 }
    local baseL = { ax - dirX * 4 + perpX * 7, ay - dirY * 4 + perpY * 7 }
    local baseR = { ax - dirX * 4 - perpX * 7, ay - dirY * 4 - perpY * 7 }
    pcall(draw.poly_filled, { tip, baseL, baseR }, color)
end

local function pruneDead()
    local alive = {}
    for _, npc in ipairs(npcs) do
        local ok, isAlive = pcall(function()
            return npc.humanoid ~= nil and npc.humanoid.Health > 0 and npc.character.Parent ~= nil
        end)
        if ok and isAlive then
            table.insert(alive, npc)
        elseif npc == lockedTarget then
            lockedTarget = nil
        end
    end
    npcs = alive
end

local function runAimbot()
    if not menu.get("aim_enabled") then return end

    local vk = menu.get_key("aim_key")
    local keyHeld = vk and input.is_key_down(vk)

    if not keyHeld then
        lockedTarget = nil
        return
    end

    local targetPart = menu.get("aim_target_part")
    local useLock = menu.get("aim_target_lock")
    local screenW, screenH = utility.get_screen_size()
    local centerX, centerY = screenW / 2, screenH / 2
    local sx, sy = nil, nil

    if useLock and lockedTarget then
        local stillTracked = false
        for _, npc in ipairs(npcs) do
            if npc == lockedTarget then
                stillTracked = true
                break
            end
        end
        if stillTracked then
            sx, sy = getAimPoint(lockedTarget, targetPart)
        end
        if not sx then
            lockedTarget = nil
        end
    end

    if not sx then
        local fov = menu.get("aim_fov")
        local bestNpc, bestScore = nil, fov * fov
        for _, npc in ipairs(npcs) do
            if npc ~= localNpc then
                local px, py = getAimPoint(npc, targetPart)
                if px then
                    local dx, dy = px - centerX, py - centerY
                    local distSq = dx * dx + dy * dy
                    if distSq < bestScore then
                        bestScore = distSq
                        bestNpc, sx, sy = npc, px, py
                    end
                end
            end
        end
        if bestNpc and useLock then
            lockedTarget = bestNpc
        end
    end

    if sx then
        local dx, dy = sx - centerX, sy - centerY
        local dist = math.sqrt(dx * dx + dy * dy)
        local snapRadius = menu.get("aim_snap_radius")

        local speed
        if snapRadius > 0 and dist <= snapRadius then
            speed = 1
        else
            speed = menu.get("aim_speed") * utility.get_delta_time() * 60
            if speed > 1 then speed = 1 end
        end

        if math.abs(dx) > 0.5 or math.abs(dy) > 0.5 then
            utility.mouse_move(dx * speed, dy * speed)
        end
    end
end

local frameCount = 0

function on_frame()
    -- Run one discovery chunk every 2 frames (no background thread = no mid-draw preemption)
    frameCount = frameCount + 1
    if frameCount % 2 == 0 then
        discoveryTick()
    end

    -- Swap in the latest scan result atomically at frame start
    if pendingNpcs then
        npcs      = pendingNpcs
        localNpc  = pendingLocal
        dataReady = true
        pendingNpcs  = nil
        pendingLocal = nil
    end

    if not dataReady then
        return
    end

    if menu.get("esp_enabled") then
        local showBox = menu.get("esp_box")
        local boxStyle = menu.get("esp_box_style")
        local showSkeleton = menu.get("esp_skeleton")
        local showDistance = menu.get("esp_distance")
        local showTracer = menu.get("esp_tracer")
        local tracerOrigin = menu.get("esp_tracer_origin")
        local showChams = menu.get("esp_chams")
        local chamsStyle = menu.get("esp_chams_style")
        local showOffscreen = menu.get("esp_offscreen")
        local maxDistance = menu.get("esp_max_distance")
        local screenW, screenH = utility.get_screen_size()
        local camPos = camera.get_position()
        local tracerY = screenH
        if tracerOrigin == 1 then tracerY = screenH / 2
        elseif tracerOrigin == 2 then tracerY = 0 end

        for _, npc in ipairs(npcs) do
            local withinRange = true
            local camDist = nil
            if camPos then
                local ok, pos = pcall(readPosition, npc.root)
                if ok and pos then
                    local dx, dy, dz = pos.x - camPos.x, pos.y - camPos.y, pos.z - camPos.z
                    camDist = math.sqrt(dx * dx + dy * dy + dz * dz)
                    if maxDistance > 0 then
                        withinRange = camDist <= maxDistance
                    end
                end
            end

            if npc ~= localNpc and withinRange then
                local okBounds, bounds = pcall(getBounds, npc)
                if not okBounds then bounds = nil end

                if bounds then
                    if showChams then
                        pcall(drawChams, npc, menu.get_color("esp_chams_color"), chamsStyle)
                    end

                    if showBox then
                        if boxStyle == 1 then
                            pcall(draw.corner_box, bounds.x, bounds.y, bounds.w, bounds.h, menu.get_color("esp_box_color"))
                        else
                            pcall(draw.box, bounds.x, bounds.y, bounds.w, bounds.h, menu.get_color("esp_box_color"))
                        end
                    end

                    if showSkeleton then
                        pcall(drawSkeleton, npc, menu.get_color("esp_skeleton_color"))
                    end

                    if showDistance and camDist then
                        pcall(draw.text, bounds.x, bounds.y + bounds.h + 2, string.format("%.0f studs", camDist), {0.8, 0.8, 0.8, 0.9})
                    end

                    if showTracer then
                        pcall(draw.line, screenW / 2, tracerY, bounds.screenX, bounds.y + bounds.h, menu.get_color("esp_tracer_color"))
                    end
                elseif showOffscreen then
                    pcall(drawOffscreenArrow, npc, menu.get_color("esp_offscreen_color"), screenW, screenH)
                end
            end
        end
    end

    if menu.get("aim_enabled") and menu.get("aim_fov_visible") then
        local screenW, screenH = utility.get_screen_size()
        local color = lockedTarget and menu.get_color("aim_fov_locked_color") or menu.get_color("aim_fov_color")
        pcall(draw.circle, screenW / 2, screenH / 2, menu.get("aim_fov"), color, 48)
    end

    pcall(runAimbot)

    pcall(draw.text, 10, 10, "Made By DarkSweden", {1, 1, 1, 0.9})
end

print("[OVERKILL] Loaded")

