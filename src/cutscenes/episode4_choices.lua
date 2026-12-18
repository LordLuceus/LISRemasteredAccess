-- Answer sets from the shipped English dialogue graphs and level menus.
-- A depleted topic list may no longer identify its speaker. Reuse a known
-- framing only within that conversation and only for a compatible speaker.
-- Both replies about William end on Joyce in profile. A return to the
-- same choices after reentering the room can show her from the front.
local function joyce_topics(previous)
    if previous == "scene_e4_choice_joyce_william" or previous == "scene_e4_choice_joyce_lamp" then
        return "scene_e4_choice_joyce_lamp"
    end
    return "scene_e4_choice_joyce"
end

-- Only infer a topic from one missing button in the same conversation.
local function removed(topics, labels)
    if not topics or not labels or #topics ~= #labels + 1 then return end
    local missing = {}
    for _, name in ipairs(topics) do missing[name] = true end
    for _, name in ipairs(labels) do missing[name] = nil end
    local name = next(missing)
    if name and not next(missing, name) then return name end
end

-- The final Vortex Club warning cuts to Max. Taking Back instead
-- retains Arcadia Bay in the topic list. Kate ends on Samuel 053.
local function has(labels, topic)
    for _, name in ipairs(labels or {}) do
        if name == topic then return true end
    end
    return false
end

local function samuel_topics(previous, topics, labels)
    if previous and previous:match("^scene_e4_choice_samuel") then
        if has(topics, "Kate bullied.") then return "scene_e4_choice_samuel_kate" end
        if has(topics, "Vortex Club.") and not has(labels, "Vortex Club.") and not has(labels, "Arcadia Bay.") then
            return "scene_e4_choice_samuel_warning"
        end
    end
    return "scene_e4_choice_samuel"
end

-- The whale replies end on two wide shots. Both Nathan branches
-- return to Max against the slope, even if other questions remain.
local function brooke_topics(previous, topics, labels)
    if previous == "scene_e4_choice_brooke_reply" then return "scene_e4_choice_brooke_path" end
    if previous and previous:match("^scene_e4_choice_brooke") and removed(topics, labels) == "Nathan." then
        return "scene_e4_choice_brooke_nathan"
    end
    return "scene_e4_choice_brooke"
end

-- Daniel 062 cuts in from the two-shot at the tree after the Kate topic.
local function daniel_topics(previous, topics, labels)
    if previous and previous:match("^scene_e4_choice_daniel") and removed(topics, labels) == "Kate." then
        return "scene_e4_choice_daniel_kate"
    end
    return "scene_e4_choice_daniel"
end

-- At the dining table the same short list can follow different shots.
local william_shots = {
    ["Care room."] = "scene_e4_choice_william_care",
    ["Crazy weather."] = "scene_e4_choice_william_weather",
    ["Prescott Family."] = "scene_e4_choice_william_prescott",
    ["Rachel Amber."] = "scene_e4_choice_william_rachel",
}
local function william_topics(previous, topics, labels)
    if previous == "scene_e4_choice_william_reply" then return "scene_e4_choice_william_chloe" end
    if previous and previous:match("^scene_e4_choice_william") then
        local name = removed(topics, labels)
        if william_shots[name] then return william_shots[name] end
    end
    return "scene_e4_choice_william"
end

-- On first speaking to Kate, the camera can be on Max even if Victoria
-- is absent from the topic list. Returning from a topic shows Kate.
local function kate_menu(previous)
    if previous == "scene_e4_choice_kate" or previous == "scene_e4_choice_kate_prescott"
        or previous == "scene_e4_choice_kate_reply" then return "scene_e4_choice_kate" end
    return "scene_e4_choice_kate_topics"
end

local function pool_reply(previous)
    if previous == "scene_e4_choice_luke" or previous == "scene_e4_choice_luke_reply" then
        return "scene_e4_choice_luke_reply"
    end
    if previous == "scene_e4_choice_dana" then return previous end
    return "scene_e4_choice_pool"
end

-- Both replies about the Vortex Club lead to Grant 072, held on Max.
local function grant_topics(previous)
    if previous == "scene_e4_choice_grant_club" then return "scene_e4_choice_grant_trees" end
    return "scene_e4_choice_grant"
end

local function shared(fallback, ...)
    local possible = {}
    for _, name in ipairs({...}) do possible["scene_e4_choice_" .. name] = true end
    return function(previous, topics, labels)
        local speaker = previous and previous:match("^(scene_e4_choice_%a+)")
        if possible[speaker] then
            if speaker == "scene_e4_choice_grant" then return grant_topics(previous) end
            if speaker == "scene_e4_choice_samuel" then return samuel_topics(previous, topics, labels) end
            if speaker == "scene_e4_choice_brooke" then return brooke_topics(previous, topics, labels) end
            if speaker == "scene_e4_choice_daniel" then return daniel_topics(previous, topics, labels) end
            return speaker
        end
        return "scene_e4_choice_" .. fallback
    end
end

return function(register)
    register("E4_5B", shared("courtyard", "brooke", "daniel", "grant", "samuel"),
        {"Leave."})
    register("E4_5B", shared("courtyard", "brooke", "daniel", "grant"),
        {"Leave.", "Nathan."})
    register("E4_5B", shared("courtyard", "daniel", "grant"),
        {"Kate.", "Leave."},
        {"Kate.", "Leave.", "Nathan."})
    register("E4_8B", pool_reply,
        {"Sean Prescott.", "Vortex Club."})
    register("E4_1A", "scene_e4_choice_accident",
        {"Blame William?", "Talk about accident?"})
    register("E4_1A", "scene_e4_choice_missing",
        {"What missing girl?", "You mean Rachel?"})
    register("E4_1A", "scene_e4_choice_weather",
        {"Don't say that.", "It might be.", "You think?"})
    register("E4_2A", "scene_e4_choice_joyce",
        {"Chloe.", "Joyce.", "Leave.", "William."},
        {"Chloe.", "Leave.", "William."},
        {"Joyce.", "Leave.", "William."},
        {"Leave.", "William."},
        {"&#91;Back&#93;"},
        {"&#91;Back&#93;", "David Madsen."},
        {"&#91;Back&#93;", "David Madsen.", "Eco-havoc."},
        {"&#91;Back&#93;", "David Madsen.", "Lot of work."},
        {"&#91;Back&#93;", "Eco-havoc."},
        {"&#91;Back&#93;", "Eco-havoc.", "Lot of work."},
        {"&#91;Back&#93;", "Lot of work."},
        {"[Back]"},
        {"[Back]", "David Madsen."},
        {"[Back]", "David Madsen.", "Eco-havoc."},
        {"[Back]", "David Madsen.", "Lot of work."},
        {"[Back]", "Eco-havoc."},
        {"[Back]", "Eco-havoc.", "Lot of work."},
        {"[Back]", "Lot of work."})
    register("E4_2A", joyce_topics,
        {"Chloe.", "Joyce.", "Leave."},
        {"Chloe.", "Leave."},
        {"Joyce.", "Leave."},
        {"Leave."})
    register("E4_2A", "scene_e4_choice_joyce_chloe",
        {"Chloe needs help.", "I hope so."})
    register("E4_2A", "scene_e4_choice_joyce_william",
        {"Chloe and William.", "William still the same?"})
    register("E4_2A", "scene_e4_choice_joyce_work",
        {"&#91;Back&#93;", "David Madsen.", "Eco-havoc.", "Lot of work."},
        {"[Back]", "David Madsen.", "Eco-havoc.", "Lot of work."})
    register("E4_2B", "scene_e4_choice_morning",
        {"Kind of.", "No way."})
    register("E4_2B", "scene_e4_choice_morning_bed",
        {"Not really.", "Too busy."})
    register("E4_2B", "scene_e4_choice_morning_reply",
        {"How is William?", "That's okay."})
    register("E4_2B", "scene_e4_choice_morphine",
        {"ACCEPT", "REFUSE", "I DON'T KNOW"})
    register("E4_2B", "scene_e4_choice_morphine_again",
        {"ACCEPT", "REFUSE"})
    register("E4_2B", william_topics,
        {"Care room.", "Chloe.", "Joyce.", "Leave."},
        {"Care room.", "Chloe.", "Leave."},
        {"Care room.", "Chloe.", "Leave.", "Paris Trip."},
        {"Care room.", "Joyce.", "Leave."},
        {"Care room.", "Joyce.", "Leave.", "Paris Trip."},
        {"Care room.", "Leave."},
        {"Care room.", "Leave.", "Paris Trip."},
        {"Chloe.", "Joyce.", "Leave."},
        {"Chloe.", "Joyce.", "Leave.", "Paris Trip."},
        {"Chloe.", "Leave."},
        {"Chloe.", "Leave.", "Paris Trip."},
        {"Joyce.", "Leave."},
        {"Joyce.", "Leave.", "Paris Trip."},
        {"Leave."},
        {"Leave.", "Paris Trip."},
        {"Chloe.", "Care room.", "Joyce.", "[Next]"},
        {"[Previous]", "Paris Trip.", "Leave."},
        {"&#91;Back&#93;"},
        {"&#91;Back&#93;", "Crazy weather."},
        {"&#91;Back&#93;", "Crazy weather.", "Prescott Family.", "Rachel Amber."},
        {"&#91;Back&#93;", "Prescott Family."},
        {"&#91;Back&#93;", "Rachel Amber."},
        {"[Back]"},
        {"[Back]", "Crazy weather."},
        {"[Back]", "Crazy weather.", "Prescott Family.", "Rachel Amber."},
        {"[Back]", "Prescott Family."},
        {"[Back]", "Rachel Amber."})
    register("E4_2B", "scene_e4_choice_william_prescott",
        {"&#91;Back&#93;", "Crazy weather.", "Rachel Amber."},
        {"[Back]", "Crazy weather.", "Rachel Amber."})
    register("E4_2B", "scene_e4_choice_william_rachel",
        {"&#91;Back&#93;", "Crazy weather.", "Prescott Family."},
        {"[Back]", "Crazy weather.", "Prescott Family."})
    register("E4_2B", "scene_e4_choice_william_reply",
        {"Glad you're here.", "Is she mad at me?"})
    register("E4_2B", "scene_e4_choice_william_weather",
        {"&#91;Back&#93;", "Prescott Family.", "Rachel Amber."},
        {"[Back]", "Prescott Family.", "Rachel Amber."})
    register("E4_2D", "scene_e4_choice_family",
        {"Are they okay?", "Are you lonely?", "They love you."},
        {"Can they pay?", "I bet."})
    register("E4_2D", "scene_e4_choice_friends",
        {"Which friends?", "You have me."})
    register("E4_2D", "scene_e4_choice_pirates",
        {"Seems like yesterday.", "What do you remember?", "You're right."})
    register("E4_3B", "scene_e4_choice_david",
        {"No.", "Pan Estates."},
        {"I tried to help Kate.", "Nobody helped Kate."},
        {"He isn't like this.", "Why say that?"})
    register("E4_3C", "scene_e4_choice_stereo",
        {"Bright Eyes", "Amanda Palmer", "Sparklehorse"})
    register("E4_3E", "scene_e4_choice_kate",
        {"No boys allowed.", "Warren?"})
    register("E4_3E", kate_menu,
        {"Kate.", "Leave."},
        {"Kate.", "Leave.", "Nathan."},
        {"Kate.", "Leave.", "Victoria."},
        {"Leave."},
        {"Leave.", "Nathan."},
        {"Leave.", "Nathan.", "Victoria."},
        {"Leave.", "Victoria."})
    register("E4_3E", "scene_e4_choice_kate_prescott",
        {"Prescott Family.", "Vortex Club."})
    register("E4_3E", "scene_e4_choice_kate_reply",
        {"She's a bitch.", "She's insecure."})
    register("E4_3E", "scene_e4_choice_kate_topics",
        {"Kate.", "Leave.", "Nathan.", "Victoria."})
    register("E4_4A", "scene_e4_choice_deal",
        {"Help or else.", "I'm sorry.", "You already did.", "You don't get it."})
    register("E4_4A", "scene_e4_choice_dog",
        {"Dog rescue.", "Gave dog a bone.", "Pompidou is cute.", "Trained to kill."},
        {"Gave dog a bone.", "I love dogs.", "Pompidou is cute.", "Trained to kill."})
    register("E4_4A", "scene_e4_choice_door",
        {"Close the door.", "No fight.", "No weapons."},
        {"No fight.", "No weapons."})
    register("E4_4A", "scene_e4_choice_gun",
        {"Helping Chloe.", "No bullets.", "Our old hideout.", "You scared me."})
    register("E4_4A", "scene_e4_choice_money",
        {"Give money.", "Keep money."})
    register("E4_4A", "scene_e4_choice_rachel",
        {"Bracelet.", "Rachel Photo.", "Rachel's Letter.", "What are you hiding?"},
        {"Bracelet.", "Rachel's Letter.", "What are you hiding?", "You know Rachel."})
    register("E4_4A", "scene_e4_choice_rewind",
        {"Be careful.", "Get rid of gun.", "Watch your mouth."},
        {"Be careful.", "Watch your mouth."})
    register("E4_5A", "scene_e4_choice_warren",
        {"STAY OUT OF IT", "STOP WARREN"})
    register("E4_5B", brooke_topics,
        {"Drone.", "Leave."},
        {"Drone.", "Leave.", "Nathan."},
        {"Drone.", "Leave.", "Nathan.", "Whales."},
        {"Drone.", "Leave.", "Whales."},
        {"Leave.", "Nathan.", "Whales."},
        {"Leave.", "Whales."})
    register("E4_5B", "scene_e4_choice_brooke_reply",
        {"He asked you?", "That makes sense."})
    register("E4_5B", "scene_e4_choice_brooke_wide",
        {"He asked you?", "Sounds fun."})
    register("E4_5B", daniel_topics,
        {"End of the World Party.", "Kate.", "Leave."},
        {"End of the World Party.", "Kate.", "Leave.", "Nathan."},
        {"End of the World Party.", "Leave."},
        {"End of the World Party.", "Leave.", "Nathan."})
    register("E4_5B", "scene_e4_choice_daniel_drawing",
        {"Don't give up.", "Draw your photos.", "Take different photos."},
        {"Don't give up.", "Take different photos."},
        {"Don't give up.", "I love your drawings.", "Take different photos."})
    register("E4_5B", "scene_e4_choice_daniel_reply",
        {"Don't go to the party.", "Go to the party."})
    register("E4_5B", grant_topics,
        {"Kate.", "Leave.", "Recent events."},
        {"Leave.", "Nathan.", "Recent events."},
        {"Leave.", "Recent events."})
    register("E4_5B", "scene_e4_choice_grant_close",
        {"Hell no.", "You know him better."},
        {"No way.", "Study partners."},
        {"Beyond science.", "Scientific explanation."})
    register("E4_5B", "scene_e4_choice_grant_club",
        {"Principal Wells.", "The Prescotts."})
    register("E4_5B", "scene_e4_choice_grant_intro",
        {"Kate.", "Leave.", "Nathan.", "Recent events."})
    register("E4_5B", "scene_e4_choice_grant_reply",
        {"Blackwell needs help.", "No, thanks."})
    register("E4_5B", "scene_e4_choice_grant_time",
        {"Time travel.", "Tobanga."})
    register("E4_5B", "scene_e4_choice_grant_wide",
        {"Dying animals.", "Prophecy."})
    register("E4_5B", samuel_topics,
        {"Animals.", "Arcadia Bay.", "Leave."},
        {"Animals.", "Arcadia Bay.", "Leave.", "People."},
        {"Animals.", "Leave."},
        {"Animals.", "Leave.", "People."},
        {"Arcadia Bay.", "Leave."},
        {"Arcadia Bay.", "Leave.", "People."},
        {"Leave.", "People."},
        {"&#91;Back&#93;"},
        {"&#91;Back&#93;", "David."},
        {"&#91;Back&#93;", "David.", "Kate."},
        {"&#91;Back&#93;", "David.", "Kate.", "Nathan."},
        {"&#91;Back&#93;", "David.", "Nathan."},
        {"&#91;Back&#93;", "Kate."},
        {"&#91;Back&#93;", "Kate.", "Nathan."},
        {"&#91;Back&#93;", "Nathan."},
        {"[Back]"},
        {"[Back]", "David."},
        {"[Back]", "David.", "Kate."},
        {"[Back]", "David.", "Kate.", "Nathan."},
        {"[Back]", "David.", "Nathan."},
        {"[Back]", "Kate."},
        {"[Back]", "Kate.", "Nathan."},
        {"[Back]", "Nathan."},
        {"&#91;Back&#93;", "Beached Whales."},
        {"&#91;Back&#93;", "Beached Whales.", "Dead Birds."},
        {"&#91;Back&#93;", "Beached Whales.", "Dead Birds.", "Squirrels."},
        {"&#91;Back&#93;", "Beached Whales.", "Squirrels."},
        {"&#91;Back&#93;", "Dead Birds."},
        {"&#91;Back&#93;", "Dead Birds.", "Squirrels."},
        {"&#91;Back&#93;", "Squirrels."},
        {"[Back]", "Beached Whales."},
        {"[Back]", "Beached Whales.", "Dead Birds."},
        {"[Back]", "Beached Whales.", "Dead Birds.", "Squirrels."},
        {"[Back]", "Beached Whales.", "Squirrels."},
        {"[Back]", "Dead Birds."},
        {"[Back]", "Dead Birds.", "Squirrels."},
        {"[Back]", "Squirrels."},
        {"&#91;Back&#93;", "Eclipse."},
        {"&#91;Back&#93;", "Eclipse.", "Rachel."},
        {"&#91;Back&#93;", "Eclipse.", "Rachel.", "Vortex Club."},
        {"&#91;Back&#93;", "Eclipse.", "Vortex Club."},
        {"&#91;Back&#93;", "Rachel."},
        {"&#91;Back&#93;", "Rachel.", "Vortex Club."},
        {"&#91;Back&#93;", "Vortex Club."},
        {"[Back]", "Eclipse."},
        {"[Back]", "Eclipse.", "Rachel."},
        {"[Back]", "Eclipse.", "Rachel.", "Vortex Club."},
        {"[Back]", "Eclipse.", "Vortex Club."},
        {"[Back]", "Rachel."},
        {"[Back]", "Rachel.", "Vortex Club."},
        {"[Back]", "Vortex Club."},
        {"He deserved it.", "You don't sound sad."},
        {"What do you know?", "You don't like Nathan."},
        {"He wishes.", "Why?"},
        {"Tobanga.", "What happened?"},
        {"Eco-disaster.", "They're not alone."})
    register("E4_5B", "scene_e4_choice_samuel_rachel",
        {"Where is she?", "You think she is alive?"})
    register("E4_5B", "scene_e4_choice_samuel_reply",
        {"Destiny?", "Kate bullied."},
        {"Beginning of what?", "How do you know?"})
    register("E4_8B", "scene_e4_choice_alyssa",
        {"I always warned you.", "Kate.", "Leave."},
        {"I always warned you.", "Kate.", "Leave.", "Nathan."},
        {"I always warned you.", "Kate.", "Leave.", "Vortex Club."},
        {"I always warned you.", "Leave."},
        {"I always warned you.", "Leave.", "Nathan."},
        {"I always warned you.", "Leave.", "Nathan.", "Vortex Club."},
        {"I always warned you.", "Leave.", "Vortex Club."},
        {"Kate.", "Leave."},
        {"Kate.", "Leave.", "Nathan."},
        {"Kate.", "Leave.", "Nathan.", "Vortex Club."},
        {"Kate.", "Leave.", "Vortex Club."},
        {"Leave."},
        {"Leave.", "Nathan."},
        {"Leave.", "Nathan.", "Vortex Club."},
        {"Leave.", "Vortex Club."})
    register("E4_8B", "scene_e4_choice_alyssa_next",
        {"Kate.", "Nathan.", "Vortex Club.", "[Next]"},
        {"[Previous]", "I always warned you.", "Leave."})
    register("E4_8B", "scene_e4_choice_alyssa_reply",
        {"Revenge.", "Viral Video."})
    register("E4_8B", "scene_e4_choice_alyssa_victoria",
        {"Rachel.", "Victoria."})
    register("E4_8B", "scene_e4_choice_bathroom",
        {"Dana.", "Nathan.", "Rachel."})
    register("E4_8B", "scene_e4_choice_brooke_party",
        {"Not the only one.", "Why are you here?"},
        {"Double moon.", "Superpowers."})
    register("E4_8B", "scene_e4_choice_dana",
        {"End Of The World.", "Trevor."})
    register("E4_8B", "scene_e4_choice_daniel_party",
        {"I know.", "It's nothing."})
    register("E4_8B", "scene_e4_choice_hayden",
        {"Nathan?", "No, thanks."},
        {"Sean Prescott.", "Victoria."})
    register("E4_8B", "scene_e4_choice_logan",
        {"Business with Nathan.", "None of your business."})
    register("E4_8B", "scene_e4_choice_logan_reply",
        {"Talk about what?", "You're a dick."})
    register("E4_8B", "scene_e4_choice_luke",
        {"Dangerous.", "No big deal."})
    register("E4_8B", "scene_e4_choice_poem",
        {"Tell me later.", "Tell me now."})
    register("E4_8B", "scene_e4_choice_stella",
        {"Anything unusual?", "Who hired you?"})
    register("E4_8B", "scene_e4_choice_stella_max",
        {"Nathan's creepy?", "What girl?"})
    register("E4_8B", "scene_e4_choice_taylor",
        {"Nathan.", "Victoria."},
        {"Kate was dosed.", "Why come?"})
    register("E4_8B", "scene_e4_choice_taylor_hostile",
        {"Eat shit.", "Keep dancing."})
    register("E4_8B", "scene_e4_choice_victoria",
        {"Blame.", "Don't blame.", "Nathan."})
    register("E4_8B", "scene_e4_choice_victoria_contest",
        {"Jefferson.", "You have talent.", "You suck."})
    register("E4_8B", "scene_e4_choice_victoria_friends",
        {"No need.", "Not enemies."},
        {"No need.", "Not enemies.", "Why not?"})
    register("E4_8B", "scene_e4_choice_warn",
        {"THE DARK ROOM", "DON'T WARN HER"})
end
