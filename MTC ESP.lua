menu.add_tab("Visuals", "V")
menu.add_group("Visuals", "ESP")
menu.add_checkbox("Visuals", "ESP", "esp_on", "Enable ESP", false)
menu.add_checkbox("Visuals", "ESP", "esp_boxes", "Boxes", true, { parent = "esp_on" })
menu.add_combo("Visuals", "ESP", "box_style", "Box Style", {"Normal", "Corner"}, 0)
menu.add_colorpicker("Visuals", "ESP", "esp_col", "Color", {1, 1, 1, 1})

-- Alt key toggle for ESP (0x12 is Alt)
utility.on_key(0x12, "toggle", function(state)
    menu.set("esp_on", state)
    print("ESP: " .. (state and "ON" or "OFF"))
end)

function get_distance(a, b)
    local dx = a.x - b.x
    local dy = a.y - b.y
    local dz = a.z - b.z
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end

function on_frame()
    if not menu.get("esp_on") then return end
    local color = menu.get_color("esp_col")
    local style = menu.get("box_style")
    local me = entity.get_local_player()
    if not me then return end
    local me_pos = me.position
    
    for _, p in ipairs(entity.get_players()) do
        if p.is_local or not p.is_alive then goto continue end
        local b = p:get_bounds()
        if not b.valid then goto continue end
        
        draw.box(b.x, b.y, b.w, b.h, color, 0, style)
        local dist = math.floor(get_distance(me_pos, p.position) * 0.355)
        local text = "[" .. dist .. "]"
        local tw, th = draw.get_text_size(text, 14)
        draw.text(
            b.x + b.w / 2 - tw / 2,
            b.y - th - 2,
            text,
            {1, 1, 1, 1},
            14
        )
        ::continue::
    end
end