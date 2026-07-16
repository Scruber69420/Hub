-- Combined: No Recoil + Hide UI overlay on RMB

-- No recoil
local rs = game.replicated_storage
local weapons = rs and rs:find_first_child("RangedWeapons")
if weapons and utility.is_valid(weapons) then
    for _, weapon in ipairs(weapons:get_children()) do
        if not utility.is_valid(weapon) then goto continue_weapon end
        local recoil = weapon:find_first_child("RecoilPattern")
        if not recoil then goto continue_weapon end
        for _, pattern in ipairs(recoil:get_children()) do
            if not utility.is_valid(pattern) then goto continue_pattern end
            for _, v in ipairs(pattern:get_children()) do
                if utility.is_valid(v) and v.value ~= nil then
                    v.value = 0
                end
            end
            ::continue_pattern::
        end
        ::continue_weapon::
    end
    print("[INFO] No recoil applied")
else
    print("[WARN] RangedWeapons not found")
end

-- Hide UI overlay while holding RMB
utility.on_key(0x02, "hold", function(state)
    if not fflag.is_scanned() then return end
    if state then
        fflag.set_value("DebugDontRenderUI", 1)
    else
        fflag.set_value("DebugDontRenderUI", 0)
    end
end)

function on_frame()
    if not fflag.is_scanned() then
        draw.text(10, 30, "scanning fflags...", {1, 1, 0, 1}, 14)
    end
end

print("[INFO] Loaded - hold RMB to hide UI overlay")