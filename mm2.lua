local knife_color  = {1, 0.2, 0.2, 1}
local gun_color    = {0.2, 0.4, 1, 1}
local inno_color   = {0.2, 1, 0.4, 1}

local function get_role(p)
    local char    = p.character
    local player  = p.player

    -- check character (equipped/hotbar)
    if char then
        if char:find_first_child("Knife") then return "MURDERER", knife_color end
        if char:find_first_child("Gun")   then return "Sheriff",  gun_color  end
    end

    -- check backpack (inventory)
    if player then
        local backpack = player:find_first_child("Backpack")
        if backpack then
            if backpack:find_first_child("Knife") then return "MURDERER", knife_color end
            if backpack:find_first_child("Gun")   then return "Sheriff",  gun_color  end
        end
    end

    return "Innocent", inno_color
end

function on_frame()
    local players = entity.get_players()

    for _, p in ipairs(players) do
        if p.is_local or not p.is_alive then goto continue end

        local b = p:get_bounds()
        if not b.valid then goto continue end

        local role, color = get_role(p)

        draw.box(b.x, b.y, b.w, b.h, color)
        draw.health_bar(b.x - 5, b.y, b.h, p.health, p.max_health)

        local label = p.name .. " [" .. role .. "]"
        local tw, th = draw.get_text_size(label, 14)
        draw.text(b.x + b.w / 2 - tw / 2, b.y - th - 2, label, color)

        ::continue::
    end

    -- gun dropped indicator
    local gun_drop = game.workspace:find_first_child("GunDrop")
    if gun_drop then
        local w, h = utility.get_screen_size()
        local tw, th = draw.get_text_size("GUN DROPPED", 18)
        draw.text(w / 2 - tw / 2, 40, "GUN DROPPED", {1, 0.5, 0, 1}, 18)
    end
end