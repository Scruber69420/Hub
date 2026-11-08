menu.AddTab("Visuals", "V")
menu.AddGroup("Visuals", "ESP")
menu.AddCheckbox("Visuals", "ESP", "esp_on", "Enable ESP", false)
menu.AddColorpicker("Visuals", "ESP", "esp_col", "Color", {1, 1, 1, 1})

-- Alt key toggle for ESP (0x12 is Alt)
utility.OnKey(0x12, "toggle", function(state)
    menu.Set("esp_on", state)
    print("ESP: " .. (state and "ON" or "OFF"))
end)

OnFrame = function()
    if not menu.Get("esp_on") then return end

    local color = menu.GetColor("esp_col")
    local me = entity.GetLocalPlayer()
    if not me then return end

    local me_pos = me.Position
    if not me_pos then return end

    for _, p in ipairs(entity.GetPlayers()) do
        if not p.IsLocal and p.IsAlive then
            local b = p:GetBounds()
            if b.valid then
                local dist = math.floor(p:DistanceTo(me_pos) * 0.355)
                local text = "[" .. dist .. "]"
                local tw, th = draw.GetTextSize(text, 14)
                draw.Text(
                    b.x + b.w / 2 - tw / 2,
                    b.y - th - 2,
                    text,
                    color,
                    14
                )
            end
        end
    end
end
