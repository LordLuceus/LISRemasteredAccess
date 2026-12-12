-- Each automatic read has one owner, even when several actors share a label.
local catalogue = require("descriptions.episode3_world_objects")
local scenes = require("cutscenes.episode3").timelines
local actors, owners = {}, {}
local checks = 0

local function claim(room, actor, entry)
    local id = room.."."..actor
    assert(not actors[id], "duplicate scanner caption for "..id)
    actors[id] = true
    checks = checks + 1
    for _, fact in ipairs(entry.facts) do
        assert(not owners[fact], "duplicate automatic caption for "..fact)
        owners[fact] = id
        local prefix = room:gsub("_LD$", "").."_"
        assert(fact:sub(1, #prefix)==prefix, "wrong room for "..fact)
        local action = room.."_"..fact:sub(#prefix+1):gsub("_Triggered$", "")
        local short = action:gsub("%d+$", "")
        assert(not scenes[action] and not scenes[short], "timed scene already owns "..fact)
        checks = checks + 3
    end
end

catalogue.register(claim)
for room, rows in pairs(catalogue.fixed) do
    for _, row in ipairs(rows) do
        claim(room, row[1], {facts=row[2]})
        for _, alias in ipairs(row[4] or {}) do
            -- Aliases share a single polled entry.
            claim(room, alias, {facts={}})
        end
    end
end

local function expect(room, actor, action)
    local id = "E3_"..room.."_LD.LiSInteractionActor_"..actor
    assert(actors[id], "missing Home caption for "..id)
    if action then
        local fact = "E3_"..room.."_"..action.."_Triggered"
        assert(owners[fact]==id, "wrong or missing owner for "..fact)
    end
    checks = checks + 1
end

expect("2A_PrinOffice", "WhiskyBottle_4", "WhiskyBottle_Look01")
expect("3A_SwimPool", "FloatingDummy_16", "FloatingDummy_Look01")
expect("5A_ChloeRoom", "DavidGun_1", "DavidGun_Look01")
expect("5A_Corridor", "ArcadiaBayPoster_16", "ArcadiaBayPoster_Look01")
expect("6B_Diner", "Graffiti02_22", "Graffiti02_Look01")
expect("6B_InsideRV", "Object1_18", "Object1_Look01")
expect("8A_LivingRoom", "Object3_16", "Object3_Look01")
expect("8A_LivingRoom", "Snowball_3", "Snowball_Look01")
expect("8A_LivingRoom", "Snowball_3", "Snowball_Look02")
expect("6B_InsideRV", "Vent_3", "Vent_Interact01")
expect("6B_InsideRV", "Vent2_1", "Vent2_Interact01")
expect("2A_SciClass", "Skeleton_2")
expect("8A_LivingRoom", "WilliamCarKeys_0")
expect("8A_LivingRoom", "StashWindow_5")
expect("8A_LivingRoom", "Graffiti_0")

-- Choice, picture and story owners with different names from their action facts.
for _, fact in ipairs({
    "E3_6B_InsideRV_HighCupboardSalon01_Interact01_Triggered",
    "E3_5A_ChloeRoom_Drawer01_Interact01_Triggered",
    "E3_8A_LivingRoom_StashWindow_Interact01_Triggered",
    "E3_8A_LivingRoom_Graffiti_Interact01_Triggered",
    "E3_8A_LivingRoom_WilliamCarKeys_Interact01_Triggered",
}) do
    assert(not owners[fact], "unexpected automatic caption for "..fact)
    checks = checks + 1
end
assert(scenes.E3_2A_SciClass_LD_Skeleton_Look.windows[1][3]=="scene_e3_lab_skeleton")
return checks + 1
