local rs = game.ReplicatedStorage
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
end