package.path = "src/?.lua;" .. package.path
local registry = require("cutscenes.registry").default
local episode = require("cutscenes.episode4")
local policy = require("cutscenes.scene_policy")
local dialogue = require("cutscenes.dialogue")
local english = require("lang.en")
local checks = 0
local function check(value, label)
    checks = checks + 1
    assert(value, label)
end

-- Keep whole chapters from disappearing even if their remaining entries
-- would still be valid. These are the reviewed Matinees, windows and
-- distinct English reply menus, excluding the encoded Back aliases.
local expected = {
    E4_1A={2,13,3}, E4_2D={5,13,4}, E4_2B={11,20,31}, E4_2A={8,11,18},
    E4_2C={1,6,0}, E4_3A={16,25,0}, E4_3B={15,20,3}, E4_3E={5,12,11},
    E4_5B={11,25,68}, E4_5A={11,24,1}, E4_5C={1,6,0}, E4_4A={28,54,11},
    E4_3C={6,17,1}, E4_6A={33,56,0}, E4_7A={1,10,0}, E4_8C={2,14,0},
    E4_8B={30,61,41}, E4_9B={18,28,0},
}
local world, language = "E4_1A", "en"
local function valid() return true end
local function controller()
    return {
        IsValid = valid,
        GetCurrentLanguage = function() return language end,
        GetWorld = function()
            return {IsValid = valid, GetFName = function()
                return {ToString = function() return world end}
            end}
        end,
    }
end
local function prompt(labels, previous)
    local options = {}
    for i = #labels, 1, -1 do options[#options + 1] = {text = labels[i]} end
    return dialogue.key(controller, options, previous)
end

-- Check the complete, reordered English button set, including pages of a
-- longer conversation. No match should leak to a different world or language.
require("cutscenes.episode4_choices")(function(level, key, ...)
    local shot = type(key) == "function" and key(nil) or key
    check(english[shot] and english[shot] ~= "", shot)
    for _, labels in ipairs({...}) do
        world, language = level, "en"
        check(#labels >= 1 and #labels <= 4 and prompt(labels) == shot, table.concat(labels, " / "))
        local plain = {}
        local encoded = false
        for i, label in ipairs(labels) do
            plain[i] = label:gsub("&#91;Back&#93;", "[Back]")
            if plain[i] ~= label then encoded = true end
        end
        if encoded then
            check(prompt(plain) == shot, level .. " Back alias has the same shot")
        else
            expected[level][3] = expected[level][3] - 1
        end
        language = "fr"
        check(prompt(labels) == nil, "English framing in French")
        world, language = "E5_1A", "en"
        check(prompt(labels) == nil, "framing outside the authored world")
    end
end)
local function expect(level, name, labels, previous)
    world = level
    local key = prompt(labels, previous and "scene_e4_choice_" .. previous)
    check(key == "scene_e4_choice_" .. name, level .. " " .. name)
end
expect("E4_3C", "stereo", {"Sparklehorse", "Bright Eyes", "Amanda Palmer"})
expect("E4_2B", "morning", {"Kind of.", "No way."})
expect("E4_2B", "morning_bed", {"Too busy.", "Not really."})
expect("E4_2B", "william", {"Chloe.", "Care room.", "Joyce.", "[Next]"})
expect("E4_2B", "william", {"Chloe.", "Care room.", "Paris Trip.", "Leave."})
expect("E4_2B", "william", {"Rachel Amber.", "[Back]"})
expect("E4_2B", "william_prescott", {"Crazy weather.", "Rachel Amber.", "[Back]"})
expect("E4_2B", "william_rachel", {"&#91;Back&#93;", "Crazy weather.", "Prescott Family."})
expect("E4_2B", "william_reply", {"Glad you're here.", "Is she mad at me?"})
expect("E4_2A", "joyce", {"Joyce.", "Chloe.", "Leave."})
expect("E4_2A", "joyce_lamp", {"Joyce.", "Chloe.", "Leave."}, "joyce_william")
expect("E4_2A", "joyce_william", {"William still the same?", "Chloe and William."})
expect("E4_2A", "joyce_work", {"Eco-havoc.", "[Back]", "David Madsen.", "Lot of work."})
expect("E4_2A", "joyce_chloe", {"Chloe needs help.", "I hope so."})
expect("E4_2A", "joyce_lamp", {"Chloe.", "Leave."}, "joyce_william")
expect("E4_2A", "joyce_lamp", {"Chloe.", "Leave."}, "joyce_lamp")
expect("E4_2A", "joyce", {"Chloe.", "Leave."}, "joyce_work")
expect("E4_2A", "joyce", {"Chloe.", "Leave.", "William."}, "joyce_lamp")
expect("E4_2B", "morphine", {"REFUSE", "ACCEPT", "I DON'T KNOW"})
expect("E4_2B", "morphine_again", {"REFUSE", "ACCEPT"})
expect("E4_3E", "kate_topics", {"Victoria.", "Leave.", "Kate.", "Nathan."})
expect("E4_3E", "kate_prescott", {"Vortex Club.", "Prescott Family."})
expect("E4_3E", "kate_topics", {"Leave.", "Nathan.", "Kate."})
expect("E4_3E", "kate_topics", {"Kate.", "Nathan.", "Leave."}, "kate_topics")
expect("E4_3E", "kate", {"Leave.", "Nathan.", "Kate."}, "kate_reply")
expect("E4_3E", "kate", {"Warren?", "No boys allowed."}, "kate_topics")
expect("E4_3E", "kate", {"Leave.", "Nathan."}, "kate")
expect("E4_5A", "warren", {"STOP WARREN", "STAY OUT OF IT"})
check(english.scene_e4_choice_warren:find("gun skids away.*kicks Nathan again"),
    "the second kick precedes either answer")
expect("E4_8B", "warn", {"DON'T WARN HER", "THE DARK ROOM"})
expect("E4_5B", "daniel", {"Kate.", "Nathan.", "Leave."}, "daniel")
expect("E4_5B", "grant", {"Kate.", "Leave."}, "grant")
expect("E4_5B", "brooke_reply", {"He asked you?", "That makes sense."})
expect("E4_5B", "brooke_wide", {"He asked you?", "Sounds fun."})
expect("E4_5B", "daniel_drawing", {"Don't give up.", "I love your drawings.", "Take different photos."})
expect("E4_5B", "grant_wide", {"Dying animals.", "Prophecy."})
expect("E4_5B", "grant_close", {"Study partners.", "No way."})
expect("E4_5B", "grant_club", {"The Prescotts.", "Principal Wells."})
expect("E4_5B", "grant_trees", {"Nathan.", "Leave."}, "grant_club")
expect("E4_5B", "grant_trees", {"Recent events.", "Nathan.", "Leave."}, "grant_club")
expect("E4_5B", "grant", {"Recent events.", "Nathan.", "Leave."}, "grant_close")
expect("E4_5B", "grant_reply", {"Blackwell needs help.", "No, thanks."})
expect("E4_5B", "samuel_reply", {"Beginning of what?", "How do you know?"})
expect("E4_5B", "samuel", {"Leave."}, "samuel_reply")
expect("E4_5B", "grant", {"Kate.", "Leave."}, "grant_reply")
expect("E4_5B", "brooke", {"Nathan.", "Leave."}, "brooke")
expect("E4_5B", "brooke_path", {"Nathan.", "Leave."}, "brooke_reply")
expect("E4_5B", "courtyard", {"Kate.", "Leave."}, "samuel")
expect("E4_5B", "samuel", {"Squirrels.", "&#91;Back&#93;"})
expect("E4_5B", "grant_intro", {"Recent events.", "Nathan.", "Kate.", "Leave."})
expect("E4_5B", "grant", {"Leave."}, "grant_time")
expect("E4_5B", "samuel", {"Leave."}, "samuel_rachel")
expect("E4_8B", "taylor_hostile", {"Keep dancing.", "Eat shit."})
expect("E4_8B", "taylor", {"Victoria.", "Nathan."})
expect("E4_8B", "alyssa_next", {"Kate.", "Nathan.", "Vortex Club.", "[Next]"})
expect("E4_8B", "alyssa_next", {"[Previous]", "Leave.", "I always warned you."})
expect("E4_8B", "luke_reply", {"Vortex Club.", "Sean Prescott."}, "luke")
expect("E4_8B", "luke_reply", {"Vortex Club.", "Sean Prescott."}, "luke_reply")
expect("E4_8B", "pool", {"Vortex Club.", "Sean Prescott."}, "victoria")
check(not prompt({"Vortex Club.", "Sean Prescott.", "?"}, "scene_e4_choice_luke"), "unexpected topic")

local function frame(time, allowed, reverse, rate)
    return {world = "1", allowed = allowed ~= false, stages = {
        intro = {key = "2", time = time, reverse = reverse, rate = rate or 1},
    }}
end
local function begin(name)
    local reader = policy.new(registry.ids[name].data)
    local stage = reader.data.stages.intro
    if stage.after_first_loop then
        check(not reader:update(frame(stage.cues[1].start)), name .. " protects first thoughts")
        reader:update(frame(stage.length - 0.1))
        reader:update(frame(0))
    end
    return reader
end
for name, timeline in pairs(episode.timelines) do
    check(registry.actors[name] == name:match("^(E4_%d%u)_"), name)
    check(not name:find("_Idle") and not name:find("WaitLoop"), name .. " is an event")
    local counts = expected[registry.actors[name]]
    counts[1], counts[2] = counts[1] - 1, counts[2] - #timeline.windows
    local reader = begin(name)
    local last = 0
    for i, window in ipairs(timeline.windows) do
        local start, finish, key = table.unpack(window)
        check(english[key] and english[key] ~= "" and key:match("^scene_e4_"), key)
        if start > last then
            local silent, stop = reader:update(frame((last + start) / 2))
            check(silent == nil and stop, name .. " protected gap " .. i)
        end
        check(reader:update(frame(start + 0.05)) == key, key .. " plays")
        check(not reader:update(frame(start + 0.1)), key .. " fires only once")
        check(reader:update(frame(start + 0.15), true) == key, key .. " rereads in window")
        last = finish
    end
    local silent, stop = reader:update(frame(last))
    check(silent == nil and stop, name .. " stops at end of last window")
end

for level, counts in pairs(expected) do
    check(counts[1] == 0 and counts[2] == 0 and counts[3] == 0, "review chapter coverage for " .. level)
end

-- After Be careful the first observed moment in this shot was
-- already 3.14 seconds in. Chloe starts knocking as the view
-- returns from the conversation.
do
    local knock = begin("E4_4A_Beach_LD_Negotiation_Begin")
    check(not knock:update(frame(3.14)), "the RV is still coming into view")
    check(not knock:update(frame(3.71)), "the camera settles on Chloe")
    check(knock:update(frame(4.27)) == "scene_e4_knock_again", "knock after a rewind")
    local gap = {world = "1", allowed = false, stages = {}}
    knock:update(gap)
    check(not knock:update(frame(4.29)), "a dropped observation cannot repeat the knock")
    for _, reverse in ipairs({true, false}) do
        knock:update(frame(23.97))
        knock:update(gap)
        check(not knock:update(frame(22.64, true, reverse)), "returning from the fight")
        check(not knock:update(frame(9.93, true, reverse)), "no knocking line on rewind")
        knock:update(gap)
        check(not knock:update(frame(3.14)), "the first shot resumes after Be careful")
        check(not knock:update(frame(3.71)), "hold for Chloe to reach the door")
        check(knock:update(frame(4.27)) == "scene_e4_knock_again", "the knock replays on the second visit")
    end
    knock:update(frame(15, true, true))
    knock:update(gap)
    check(not knock:update(frame(4.29)), "no late rearm in the middle of the cue")
    local close = begin("E4_4A_Beach_LD_Negotiation_FrankCloseDoor")
    check(not close:update(frame(1.86)), "Frank faces the girls")
    check(close:update(frame(3.74)) == "scene_e4_close_door", "Frank turns back to the lock")
end

-- The mandatory rewind starts after the last Matinee frame. A paused
-- game, normal cut, lost observation or late freeze cannot cause this shot.
do
    local runtime = require("cutscenes.scene")
    local level = "E4_4A_Beach_LD_RageBattle"
    local spoken, current, now, foreground, playing = {}, nil, 0, true, nil
    local reader = runtime.new({
        sample = function() return current end, now = function() return now end,
        focused = function() return foreground end, allowed = valid,
        text = function(key) return english[key] end,
        stop = function(owner) if playing == owner then playing = nil end end,
        say = function(text, _, owner) playing = owner; spoken[#spoken + 1] = text end,
    })
    local function finish(name, offset, reverse)
        local data = registry.ids[level .. name].data
        current = frame(data.stages.intro.length - (offset or .12), true, reverse)
        current.data = data
        reader:tick()
        spoken = {}
        current = {world = "1", stages = {}, allowed = false}
    end
    for _, name in ipairs({"_Dog", "_NoGun_Dog"}) do
        finish(name)
        reader:tick(nil, true)
        check(playing and #spoken == 1 and spoken[1] == english.scene_e4_battle_freeze, name .. " time stops")
        now = now + .2
        check(reader:reread() and playing, name .. " Home leaves the freeze line playing")
        check(reader:repeat_owned(reader.owner) and playing, name .. " literal repeat during freeze")
        check(reader:help(false) and playing, name .. " help cannot restart the short freeze window")
        now = now + 2.25
        reader:tick(nil, true)
        check(playing and #spoken == 1, name .. " allows line to finish")
        now = now + .25
        reader:tick(nil, true)
        check(not playing and #spoken == 1, name .. " stops before Max calls for rewind")
        finish(name)
        reader:tick(nil, true)
        reader:tick(nil, false)
        check(not playing and #spoken == 1, name .. " quick undo stops speech")
        finish(name)
        reader:tick(nil, false)
        now = now + .13
        reader:tick(nil, true)
        check(#spoken == 1 and playing, name .. " manager changes after first empty frame")
        finish(name)
        reader:tick(nil, false)
        now = now + .3
        reader:tick(nil, true)
        check(#spoken == 0, name .. " no synthetic ending or late start")
        finish(name)
        local empty = current
        current = nil
        reader:tick()
        current = empty
        reader:tick(nil, true)
        check(#spoken == 0, name .. " lost sample")
        finish(name)
        current.world = "2"
        reader:tick(nil, true)
        check(#spoken == 0, name .. " world changed")
        finish(name)
        foreground = false
        reader:tick(nil, true)
        foreground = true
        reader:tick(nil, true)
        check(#spoken == 0, name .. " skips while in background")
        finish(name, .8)
        reader:tick(nil, true)
        check(#spoken == 0, name .. " interrupted mid-action")
        finish(name, .12, true)
        reader:tick(nil, true)
        check(#spoken == 0, name .. " reverse playback")
    end
    finish("")
    reader:tick(nil, true)
    check(#spoken == 0, "fight without Pompidou has no scripted freeze")
    local pool = registry.ids.E4_8B_SwimPool_LD_GuysWalkToMax_IGE.data
    local function step(time, frozen, reverse, rate, allowed)
        current = frame(time, allowed, reverse, rate)
        current.data = pool
        reader:tick(nil, frozen)
    end
    step(1.42, false)
    check(spoken[1] == english.scene_e4_party_approach, "the DJ closes in")
    -- Native log, immediately before and at the stop on the pool deck.
    step(5.27855, false)
    step(5.32522, true, false, 0)
    check(playing and #spoken == 2 and spoken[2] == english.scene_e4_party_freeze, "time stops on deck")
    now = now + .5
    reader:reread()
    step(5.32522, true, false, 0)
    check(playing and #spoken == 2, "the same stopped frame leaves the line playing")
    now = now + 2.2
    step(5.32522, true, false, 0)
    reader:help(false)
    check(not playing and #spoken == 2, "stop before Max's rewind reminder")
    step(5.32, true)
    check(not playing and #spoken == 2, "no repeat while waiting for rewind")
    step(.01, false, true)
    step(.02, false)
    step(1.42, false)
    step(4.65, true)
    check(#spoken == 4 and spoken[4] == english.scene_e4_party_freeze, "the freeze follows distance on replay")
    step(3.12, false, true)
    check(not playing, "rewinding interrupts the freeze line")
    step(.01, false, true)
    step(.04, false)
    step(4.65, false)
    step(5.32, false, false, 0)
    check(not playing and #spoken == 4, "no freeze based on rate zero alone")
    step(4.65, true, true, 0)
    check(not playing and #spoken == 4, "no freeze during reverse")
    step(.01, false, true)
    step(.04, false)
    step(5.17, false)
    foreground = false
    step(5.32, true, false, 0)
    foreground = true
    step(5.32, true, false, 0)
    check(not playing and #spoken == 4, "no late freeze on returning to the game")
    step(.01, false, true)
    step(.04, false)
    step(5.17, false)
    step(5.32, true, false, 0, false)
    step(5.32, true, false, 0)
    check(not playing and #spoken == 4, "pause covers the stop and does not leave a line queued")
    step(.01, false, true)
    step(.04, false)
    step(5.17, false)
    step(5.32, true, false, 0)
    check(playing and #spoken == 5, "a fresh attempt can reach its own scripted stop")
    step(5.32, true, false, 0, false)
    check(not playing and #spoken == 5, "ordinary pause stops a playing time-stop line")
    step(5.32, true, false, 0)
    step(4.66, false, true)
    check(not playing and #spoken == 5, "Quick Undo does not replay a held shot")
end

-- A background animation must not take ownership of an unrelated shot
-- or keep Home from describing objects during free exploration.
do
    local runtime = require("cutscenes.scene")
    local native = controller()
    local level = native:GetWorld()
    level.GetAddress = function() return 4 end
    native.GetWorld = function() return level end
    world, language = "E4_6A", "en"
    local function actor(name, time, id)
        return {
            GetFName = function() return {ToString = function() return "E4_6A_OldFarm_LD_" .. name end} end,
            GetWorld = function() return level end, IsValid = valid, GetAddress = function() return id end,
            bIsPlaying = true, InterpPosition = time, bReversePlayback = false, PlayRate = 1,
        }
    end
    local location = {X=-345,Y=-1065,Z=378}
    native.Pawn = {IsValid = valid, K2_GetActorLocation = function() return location end}
    local bird = actor("BirdRun_IGE", 1, 21)
    local squirrel = actor("Squirrel2Run_IGE", 3.8, 22)
    local photo = actor("Bird01_Photo", 0.7, 23)
    local actors, quiet, spoken = {bird, squirrel}, true, {}
    local api = {
        all = function() return actors end,
        find = function() return {IsValid = valid, IsGamePaused = function() return false end} end,
    }
    local function sample() return runtime.sample(native, api) end
    local reader = runtime.new({
        sample = sample, focused = valid, allowed = valid, quiet = function() return quiet end,
        text = function(key) return key end, stop = function() end,
        say = function(text) spoken[#spoken + 1] = text end,
    })
    for _, time in ipairs({0/0, math.huge, -1, 15}) do
        bird.InterpPosition = time
        check(sample().stages.intro.key == "22", "invalid clock cannot hide an open cue")
    end
    bird.InterpPosition = 1
    reader:tick()
    check(spoken[1] == "scene_e4_squirrel_darts", "bird still perched")
    bird.InterpPosition, squirrel.InterpPosition = 5.7, 5.78
    reader:tick()
    check(spoken[2] == "scene_e4_bird_flies", "bird photo window closes during the second run")
    actors = {photo, squirrel, bird}
    reader:tick()
    check(spoken[3] == "scene_e4_bird_photo", "camera takes precedence over movement")
    actors = {squirrel, bird, photo}
    reader:tick()
    check(#spoken == 3, "order of playing actors does not matter")
    actors = {bird}
    bird.InterpPosition = 0.1
    check(not reader:tick(), "no free-roam ownership outside the window")
    quiet = false
    bird.InterpPosition = 5.67
    check(not reader:tick(), "unrelated thought protects the whole cue")
    quiet = true
    bird.InterpPosition = 5.82
    reader:tick()
    check(#spoken == 3, "no late wildlife narration after dialogue")
    bird.InterpPosition = 8.6
    check(not reader:tick(), "no silent tail blocking Home")
    bird.InterpPosition = 0.2
    reader:tick()
    bird.InterpPosition = 5.67
    reader:tick()
    check(#spoken == 4 and spoken[4] == spoken[2], "bird can fly away again after rewind")

    -- On the walk to the metal sheet the second squirrel starts about
    -- 4.53 seconds after the first. Leave the climb audible before the dash.
    local tree = actor("SquirrelRun_IGE", 4.3, 24)
    actors = {tree}
    reader:tick()
    check(spoken[5] == "scene_e4_squirrel_tree", "first squirrel climbs")
    actors = {squirrel, tree}
    for i = 1, 37 do
        squirrel.InterpPosition, tree.InterpPosition = i / 10, 4.53 + i / 10
        reader:tick()
        if tree.InterpPosition < 7.17 then
            check(reader.last_spoken_key == spoken[5], "keep the climb available through its window")
        end
        check(#spoken == 5, "no early interruption")
    end
    squirrel.InterpPosition, tree.InterpPosition = 3.8, 8.33
    reader:tick()
    check(spoken[6] == "scene_e4_squirrel_darts", "second squirrel follows")

    -- At the fence the second squirrel led the bird by 0.81 seconds.
    -- Quick Undo restarted them together. Both times the bird is still
    -- flying when the squirrel line finishes. Use the same real clocks.
    for _, lead in ipairs({0.81, 0}) do
        if lead > 0 then
            actors, squirrel.InterpPosition = {squirrel}, 0.01
            reader:tick()
        end
        actors = {bird, squirrel}
        local first,second,base=nil,nil,#spoken
        for i = 0, 87 do
            bird.InterpPosition, squirrel.InterpPosition = i/10, i/10 + lead
            reader:tick()
            if #spoken == base+1 and not first then first=i/10 end
            if #spoken == base+2 and not second then second=i/10 end
        end
        check(#spoken == base+2 and spoken[base+1] == "scene_e4_squirrel_darts"
            and spoken[base+2] == "scene_e4_bird_flies", "both animals described at the fence")
        check(first-1.45 >= 1.25, "leave room for the visible Photo prompt at the fence")
        check(second-first >= 1.8, "give the squirrel a full line before describing the bird")
    end
    -- In play BirdRun began on the return to Max after unlocking
    -- the bunker. The yard is out of sight from the supply shelves.
    bird.InterpPosition, squirrel.InterpPosition, tree.InterpPosition = 5.7, 3.8, 4.3
    for _, animal in ipairs({bird, squirrel, tree}) do
        actors = {animal}
        location = {X=151,Y=-882,Z=83}
        check(not sample().data, "no outdoor wildlife while browsing the supplies")
        location = {X=-28,Y=368,Z=852}
        check(not sample().data, "no outdoor wildlife inside the barn")
        location = {X=-361,Y=-1063,Z=381}
        check(sample().data, "outdoor wildlife returns in the yard")
    end
    native.Pawn = nil
    check(not sample().data, "no wildlife with an unknown player location")
    actors = {photo, bird}
    check(sample().stages.intro.key == "23", "a cutscene still uses its own clock")
end

local function event(actor, key)
    for _, window in ipairs(episode.timelines[actor].windows) do
        if window[3] == "scene_e4_" .. key then return window end
    end
    error(actor .. " missing " .. key)
end
event("E4_2B_Garage_LD_MajorChoice_Dont_Give_Medicine", "refuse")
event("E4_2B_Garage_LD_MajorChoice_Dont_Know", "again")
event("E4_2B_Garage_LD_MajorChoice_Give_Medicine", "last_breath")
local jay = event("E4_3A_ChloeRoom_LD_ChloeRoomDoor_Interact03", "jay_passes")
check(jay[1] > 1 and jay[2] < 3.059, "the jay crosses the hall just before Max speaks")
event("E4_3B_LivingRoom_LD_BayWindow_Interact01", "patio_out")
event("E4_3B_LivingRoom_LD_BayWindow_Interact02", "patio_in")
-- The lamp is back on before David starts back toward the keys.
local fuse = "E4_3B_Garage_LD_DavidRestoreFuseBox_IGE"
local power = event(fuse, "power")
local returning = event(fuse, "david_returns")
check(power[1] > 13.77 and power[2] < 18.917 and returning[1] > 18.917
    and returning[2] < 25.715, "David's return begins after he resets the fuse")
local locker = "E4_3B_Garage_LD_Locker02_"
event(locker .. "TakeWithKey", "key")
event(locker .. "TakeWithCrowbar", "crowbar")
check(not episode.timelines[locker .. "TakeWithCode"], "only the open shackle confirms the code")
check(event(locker .. "FindFiles", "files")[2] < 9.911, "the viewer owns the first file page")
check(event("E4_5A_Corridor_LD_Confrontation", "nathan")[1] >= 20.6, "wait for the hall door to open")
event("E4_5A_Corridor_LD_PreventNathanFromBeat", "stop")
event("E4_5A_Corridor_LD_LetNathanGetBeat", "beating")
local curl = event("E4_5A_Corridor_LD_LetNathanGetBeat", "curl")
check(curl[1] >= 30.8 and curl[1] < 31.38, "Nathan covers his face after Max speaks")
local shove = event("E4_4A_Beach_LD_RageBattle_Dog", "battle_dog")
check(shove[1] > 3.67 and shove[2] < 7.056, "the shove fits between Frank and Max")
event("E4_4A_Beach_LD_Success", "ledger")
event("E4_4A_Beach_LD_RageGunV2", "wound")
event("E4_4A_Beach_LD_RageDog", "shots_dog")
local knife = event("E4_4A_Beach_LD_FrankHurt_Knife", "give_paper_knife")
local gun = event("E4_4A_Beach_LD_FrankHurt", "give_paper")
check(knife[1] >= 8.937 and knife[2] <= 13.48 and gun[1] >= 16.106 and gun[2] <= 20.65,
    "Frank offers the code earlier after the knife wound")
local search = event("E4_4A_Beach_LD_FrankDead", "search_frank")
local found = event("E4_4A_Beach_LD_FrankDead", "found_code")
check(search[2] < found[1] and found[1] >= 29.8 and found[2] < 32.55,
    "the paper appears at the end of the search, before Max speaks")
check(not english[search[3]]:find("paper") and english[found[3]]:find("paper"),
    "do not reveal what Chloe finds during the search")
local truck = event("E4_4A_Beach_LD_DialTruck_Gun", "truck_gun")
check(truck[1] > 22.25 and truck[2] < 28.9, "wait for Max to finish before the gun")
for _, window in ipairs(episode.timelines.E4_4A_Beach_LD_DialTruck_NoGun.windows) do
    check(not english[window[3]]:find("pistol"), "no gun on the unarmed route")
end
local handoff = event("E4_5B_CampusB_LD_ExtractionBis", "meet_chloe")
check(handoff[1] > 4.02 and handoff[2] < 6.48 and english[handoff[3]]:find("Justin"),
    "leave room for Max's objective before the fist bump and her first line at the door")
local kitchen = event("E4_3B_LivingRoom_LD_Stool_ZenLoop", "kitchen")
check(kitchen[1] >= 8.2, "Max finishes her thought during the next pass of the kitchen")
local hospital = event("E4_3E_Hospital_LD_Chair_ZenLoop", "hospital_rest")
check(hospital[1] >= 12 and hospital[2] <= 22, "the chairs appear after the bedside photo")
local motor = "E4_6A_OldFarm_LD_PushOldMotorRightFail"
check(event(motor .. "01_RTC", "motor_falls")[1] >= 10, "untied motor hits the floor")
check(event(motor .. "02_RTC", "motor_hangs")[1] >= 10, "the rope catches the motor after the drop")
local victoria = "E4_8B_VIP_LD_Victoria_MajorChoice_"
event(victoria .. "DontWarnVictoriaFoe", "party_foe_turn")
event(victoria .. "DontWarnVictoriaFriend", "party_friend_eyes")
event(victoria .. "DontWarnVictoriaFoe", "party_foe_no_warning")
event(victoria .. "DontWarnVictoriaFriend", "party_friend_no_warning")
event(victoria .. "WarnVictoriaFoe", "party_foe_warning")
event(victoria .. "WarnVictoriaFriend", "party_friend_warning")
local finale = "E4_9B_Junkyard_LD_JeffReveal_RTC"
for i = 0, 9 do
    local walk = "E4_9B_Junkyard_LD_ChloeWalk" .. i .. "_IGE"
    local search = event(walk, "night_search")
    check(episode.timelines[walk].ambient and search[1] > 30.64 and search[2] < 42.36,
        "only the final uninterrupted approach, before Chloe calls")
end
local reveal = event(finale, "night_jefferson")
for _, request in ipairs({"scene_e4_night_man", "scene_help_keys", true}) do
    local reader = policy.new(registry.ids[finale].data)
    check(reader:update(frame(53.51)) == "scene_e4_night_man", "identity still hidden")
    check(not reader:update(frame(61.0), request), "requests wait through the protected gap")
    check(reader:update(frame(61.6)) == reveal[3], "a queued request cannot hide the reveal")
    check(not reader:update(frame(61.7)), "no stale request after the reveal")
    reader = policy.new(registry.ids[finale].data)
    reader:update(frame(53.51))
    reader:update(frame(61.48))
    check(reader:update(frame(61.52), request) == reveal[3], "a simultaneous request cannot hide the reveal")
    check(not reader:update(frame(61.57)), "no stale request on the next beat")
end
for _, window in ipairs(episode.timelines[finale].windows) do
    if window[1] < reveal[1] then
        check(not english[window[3]]:find("Jefferson"), "identity disclosed before the reveal")
    end
end

-- Measured English speech around short or overlapping shots. Check the
-- entire allowed interval, including time for an in-progress reread.
local function protected(actor, ...)
    local intervals = {...}
    for i = 1, #intervals, 2 do
        local start, finish = intervals[i], intervals[i + 1]
        for _, window in ipairs(episode.timelines[actor].windows) do
            check(window[2] <= start or window[1] >= finish, window[3] .. " overlaps Max")
        end
    end
end
protected("E4_2D_Garage_LD_water_chloe", 2.8, 3.88, 13.97, 17.18)
protected("E4_2D_Garage_LD_water_chloe_DialOut", 8.681, 11.46, 21.112, 30.54, 30.828, 37.53)
protected("E4_2B_Garage_LD_MajorChoice_Main", 20.474, 24.7, 81.221, 82.81)
protected("E4_2B_Garage_LD_MajorChoice_Dont_Give_Medicine", 64.301, 68.11)
protected("E4_2B_Garage_LD_MajorChoice_Give_Medicine", 41.825, 42.37, 48.963, 50.08)
protected("E4_5A_Corridor_LD_Confrontation", 10.188, 11.283, 29.256, 30.72)
protected("E4_5A_Corridor_LD_LetNathanGetBeat", 27.337, 30.195, 43.277, 43.923)
protected("E4_5A_Corridor_LD_PreventNathanFromBeat", 0.213, 2.238)
protected("E4_3C_ChloeRoom_LD_ChloeCheeredUp", 1.101, 15.4, 37.826, 47.9, 60.508, 80.96, 86.146, 97.79, 109.665, 111.02)
protected("E4_4A_Beach_LD_RageGunV2", 0, 2.329, 7.285, 8.126)
protected("E4_4A_Beach_LD_RageKnife", 0, 2.329, 8.806, 9.647)
protected("E4_6A_DarkRoom_LD_Cupboard02_Interact01", 26.671, 29.563, 32.465, 37.149,
    38.916, 45.33, 55.138, 59.01, 63.258, 68.311)
protected(victoria .. "DontWarnVictoriaFoe", 18.44, 21.47, 27.479, 28.36)
protected(victoria .. "DontWarnVictoriaFriend", 22.605, 27.51, 35.7, 36.46)
protected("E4_8B_Extraction_LD_JeffersonSpeech_RTC", 100.289, 108.97, 115.235, 118.22)
protected(victoria .. "WarnVictoriaFoe", 2.574, 21.248, 99.557, 100.352)
protected(victoria .. "WarnVictoriaFriend", 42.513, 50.752, 102.371, 105.336)
protected("E4_8B_VIP_LD_JeffersonArrival", 13.879, 16.396, 21.194, 24.918)
local phone = "E4_8C_CampusPark_LD_GirlsLeaveToJunkyard_Bink"
protected(phone, 7.43, 12.222, 13.743, 17.518)
local message = event(phone, "party_threat")
check(english[message[3]] == "“Nathan”\n“glad you got one last look at rachel\nnobody will ever find her again after im done”",
    "preserve the sender and both lines on Chloe's phone")
check(message[1] > 17.518 and message[2] - message[1] >= 7.2,
    "leave room for the threat after Max finishes speaking")
protected(finale, 7.509, 8.814, 14.967, 16.492, 24.112, 26.467, 45.51, 46.329)

-- A missed shot must not be announced over the following line. The same
-- actor can start over after a rewind, with a new chance to hear that shot.
-- Quick Undo winds the clock all the way down, leaving the same actor
-- at a few hundredths of a second before it disappears and can be used again.
for _, name in ipairs({"E4_6A_OldFarm_LD_OldMotor_Interact01",
        "E4_3A_Corridor_LD_ScareSpot3_WindowClose", "E4_4A_Beach_LD_RageBattle_Dog"}) do
    local absent = {world = "1", allowed = false, stages = {}}
    for _, reverse in ipairs({true, false}) do
        local reader = begin(name)
        local stage = reader.data.stages.intro
        for pass = 1, 2 do
            reader:update(frame(0))
            for _, cue in ipairs(stage.cues) do
                check(reader:update(frame(cue.start + .05)) == cue.key, name .. " attempt " .. pass)
            end
            reader:update(frame(stage.length - .01))
            reader:update(absent)
            for _, t in ipairs({stage.length - .1, 2.26, 1.09, .01, .01}) do
                check(not reader:update(frame(t, true, reverse)), name .. " no speech during Quick Undo")
            end
            reader:update(absent)
        end
    end
end

do
    local data = registry.ids.E4_4A_Beach_LD_FrankDead.data
    local current, heard
    local reader = require("cutscenes.scene").new({
        sample = function() return current end, allowed = valid, focused = valid,
        say = function(text) heard = text end, text = function(key) return key end, stop = function() end,
    })
    local function step(time, reverse)
        current = frame(time, true, reverse)
        current.data = data
        reader:tick()
    end
    step(38.41)
    check(heard == "scene_e4_walk_away", "Chloe walks away on the first pass")
    heard = nil
    step(22.68, true)
    step(22.73)
    current.stages.intro.time = 22.85
    reader:repeat_owned(reader.owner)
    check(not heard, "repeat cannot describe a future visual after reversing to the search")
    step(23.61)
    check(not heard, "the current search stays silent without an explicit request")
    reader:reread()
    check(heard == "scene_e4_search_frank", "Home recovers the search after the automatic onset")
    heard = nil
    reader:repeat_owned(reader.owner)
    check(heard == "scene_e4_search_frank", "literal repeat now belongs to the recovered shot")
    heard = nil
    step(30.01)
    check(not heard, "a recovered line does not rearm the later code shot")
    reader:reread()
    check(heard == "scene_e4_found_code", "Home follows the new shot instead of repeating the search")
    heard = nil
    step(28.89, true)
    reader:reread()
    step(29.08)
    reader:reread()
    check(not heard, "a request during reverse or at the very end cannot start a truncated search")
    step(30.01)
    check(not heard, "no late request survives into the code shot")
    current.stages.intro.time = 38.41
    current.stages.intro.key = "new pass"
    reader:tick()
    check(heard == "scene_e4_walk_away", "a new actor can play the final shot")
    heard = nil
    current.stages.intro.time = 23.61
    current.stages.intro.key = "another pass"
    reader:repeat_owned(reader.owner)
    check(not heard, "literal repeat at actor change cannot leak a future shot")
    reader:reread()
    check(heard == "scene_e4_search_frank", "Home still describes the current actor")
    heard = nil
    current.stages.intro.time = .01
    reader:repeat_owned(reader.owner)
    check(not heard and not reader.policy.requested, "a repeat at the restart expires with its pass")
end

-- A later cycle is accessible on demand, even though its automatic
-- description only fires once. Keep the introductory voices protected.
for _, name in ipairs({"E4_3E_Hospital_LD_Chair_ZenLoop", "E1_3A_CampusA_LD_DroneControl_ZenLoop"}) do
    local reader = begin(name)
    local stage = reader.data.stages.intro
    local cue = stage.cues[1]
    reader:update(frame(.1))
    check(reader:update(frame(cue.start + .05)) == cue.key, name .. " first scheduled read")
    reader:update(frame(stage.length - .1))
    reader:update(frame(.01))
    reader:update(frame(.1))
    check(not reader:update(frame(cue.start + .05)), name .. " no automatic loop repeat")
    check(reader:update(frame(cue.start + 1), true) == cue.key, name .. " Home on a later loop")
    check(not reader:update(frame(cue.start + 1.1)), name .. " one read per request")
    local silent, stop = reader:update(frame(cue.deadline))
    check(not silent and stop, name .. " still stops at the authored deadline")
end

do
    local reader = begin("E4_2B_Garage_LD_MajorChoice_Main")
    check(not reader:update(frame(22), true), "Home waits while Max talks about the photo")
    check(reader:update(frame(25.3)) == "scene_e4_portrait", "a scheduled cue wins over a waiting request")
    check(not reader:update(frame(25.4)), "the photo is announced once")
    check(reader:update(frame(88.1), true) == "scene_e4_request", "Home at onset keeps the new cue")
    local jay = begin("E4_3A_Corridor_LD_ScareSpot2")
    check(jay:update(frame(.67), true) == "scene_e4_bird_shelf",
        "the short flight still starts normally past the tighter Home recovery limit")
    check(not jay:update(frame(.71)), "the overlapping request does not play the flight twice")
end

do
    local scene = require("cutscenes.scene")
    local car = registry.ids.E4_9B_Junkyard_LD_RatFromBoatToRedCar_IGE.data
    local boat = registry.ids.E4_9B_Junkyard_LD_RatFromRedCarToBoat_IGE.data
    local now, current, heard, quiet, queued = 0, nil, {}, true, true
    local reader = scene.new({
        now = function() return now end, sample = function() return current end,
        focused = valid, allowed = valid, quiet = function() return quiet end,
        text = function(key) return key end, stop = function() end,
        say = function(key)
            if queued then heard[#heard + 1] = key end
            return queued
        end,
    })
    local function pass(data, start, zone)
        current = {data = data, stages = {}, allowed = true, world = zone or "junkyard"}
        for _, pos in ipairs({.1, .53, 1, 3}) do
            now = start + pos
            current.stages.intro = {time = pos, rate = 1, key = "clock"}
            reader:tick()
        end
        local active = reader.active
        current = {stages = {}, allowed = false, world = current.world}
        reader:tick()
        return active
    end
    check(pass(car, 0) and pass(boat, 10), "hear both directions")
    for t = 20, 60, 20 do
        check(not pass(car, t) and not pass(boat, t + 10), "standing by the boat leaves speech free")
    end
    check(#heard == 2 and heard[1] == "scene_e4_night_rat_car" and heard[2] == "scene_e4_night_rat_boat",
        "the two clocks alternate every ten seconds")
    check(pass(car, 100) and #heard == 3, "turning back after a break")
    quiet = false
    pass(boat, 110)
    quiet = true
    check(not pass(car, 120) and pass(boat, 130) and #heard == 4, "a masked pass can play next time")
    queued = false
    pass(car, 140, "return")
    queued = true
    check(pass(boat, 150, "return") and pass(car, 160, "return") and #heard == 6,
        "change of world and a missed dispatch both allow fresh descriptions")
end

local actor = "E4_1A_Beach_LD_Insertion"
local surf = event(actor, "surf")
for _, sample in ipairs({frame(surf[1], false), frame(surf[1], true, true), frame(surf[1], true, false, 2)}) do
    local reader = begin(actor)
    check(not reader:update(sample), "paused, reversed or accelerated")
    check(not reader:update(frame(surf[1] + 0.2)), "no delayed narration")
    reader:update(frame(0))
    check(reader:update(frame(surf[1])) == surf[3], "rewind followed by restart")
    local cue, stop = reader:update(nil, true)
    check(not cue and stop, "missing sample cancels repeat")
end
print("Episode 4 scene and choice descriptions: " .. checks .. " checks passed")
return checks
