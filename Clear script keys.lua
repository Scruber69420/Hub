-- When script runs:
local my_key_id = utility.on_key(0x4F, "toggle", function(state)
    print("Key pressed!")
end)

-- To unload the script, you need to call:
utility.remove_key(my_key_id)

-- Or remove ALL keys at once:
utility.clear_keys()