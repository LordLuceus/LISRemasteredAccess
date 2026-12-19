-- Rooms. The game builds most indoor scenes from one sub-level per room
-- (E3_1A_MaxRoom_LD, E3_1A_Corridor_LD, ...), and every actor's full name
-- carries its sub-level ("/Game/Maps/Episode03/Sequence01/E3_1A_MaxRoom_LD.
-- E3_1A_MaxRoom_LD:PersistentLevel.LiSInteractionActor_Bed_3"). The scanner
-- lists only the current room's objects, plus the connections to other rooms
-- (doors and exits), the user's design (31 Oct). Scenes built as one level
-- (the junkyard, the diner, the campus) usually have one room. Episode 3
-- Blackwell adds spatial subdivisions in scanner.blackwell.
--
-- Which room Max is in: the room of the objects nearest her. Her own actor is
-- in the persistent level, so it says nothing; the nearest few non-door objects
-- vote. Doors are excluded from the vote because a door's sub-level is the
-- room on one of its sides.
--
-- Names: a hand table from the sub-level and door actor names (the game ships
-- no room or "door to" strings). Unlisted rooms fall back to the sub-level's
-- own word ("MaxRoom"); unlisted doors keep the game's "Door".
local M={}
M.VOTERS=3
-- Sub-level room word -> spoken name.
-- Room and door names use the game's own words: its chapter titles, objective
-- text and object names (5 Nov, user: be consistent with the game, e.g.
-- "parking lot" and "RV", not "car park" and "camper van").
M.ROOMS={
    Corridor="corridor",MaxRoom="Max's room",DanaRoom="Dana's room",VicRoom="Victoria's room",
    Bathroom="bathroom",Toilets="bathroom",ArtClass="art class",PrinOffice="principal's office",
    ChloeRoom="Chloe's room",ParentsRoom="parents' room",Garage="garage",Garden="garden",
    LivingRoom="living room",SwimPool="swimming pool",Junkyard="junkyard",Diner="diner",
    DinerPark="parking lot",InsideRV="RV",
    Railroad="railroad",CampusA="campus",CampusB="campus",CampusPark="campus park",
    CHouseFront="front of Chloe's house",ChloeCar="Chloe's truck",CliffNow="cliff",CliffFuture="cliff",
    -- Episodes 4 and 5, named as the game's chapters and objects name them.
    ArtGallery="art gallery",Beach="beach",DarkRoom="dark room",DormsCorridor="corridor",
    Hospital="hospital",JeffCar="Jefferson's car",KateRoom="Kate's room",NathanRoom="Nathan's room",
    Cloakroom="cloakroom",MenToilets="men's room",VIP="VIP section",Studio="photography studio",
    Hideout="junkyard hideout",HideoutTagged="junkyard hideout",
    OldFarm="old barn",Plane="plane",SciClass="science room",Pool="swimming pool",
}
-- All four party areas trace to SwimPool. Use the same boundaries for
-- setting descriptions and local objects, keeping the floor for routing.
local function party_section(room,p)
    if room~="E4_8B_SwimPool_LD" or not p then return end
    -- The cloakroom curtain turns at (2584,-3885). The men's room opens at
    -- Y=-2337. The VIP partition turns at (393,-2865) and runs back to X=-320.
    if p.X>2584 and p.Y < -3885 then return "E4_8B_Cloakroom_LD" end
    if p.X>=393 and p.X<=1266 and p.Y > -2337 then return "E4_8B_MenToilets_LD" end
    if p.X < -320 or (p.X<393 and p.Y>=-2865) then return "E4_8B_VIP_LD" end
    return "E4_8B_Pool_LD"
end
-- Unloaded party sections leave registered interactions at the origin.
-- Do this before the movement vote, which would otherwise reassign those
-- objects to the shared pool floor, even inside the men's room.
function M.party_entries(entries,p)
    local section=party_section("E4_8B_SwimPool_LD",p)
    for i=#entries,1,-1 do
        local e=entries[i]
        if e.kind=="interaction" and e.pos then
            e.party_restroom=section=="E4_8B_MenToilets_LD"
            if e.pos.X==0 and e.pos.Y==0 and e.pos.Z==0 then
                table.remove(entries,i)
            elseif e.id:match("PersistentLevel%.LiSInteractionActor_VIPFrontCurtain_4$") then
                -- Enter works from the pool. From the lounge the actor's
                -- origin projects across the partition and the route can
                -- end short of Leave, with only the object name visible.
                if section=="E4_8B_VIP_LD" then
                    e.stand={X=342,Y=-2733,Z=4}
                    e.reach=25
                end
            elseif e.id:match("PersistentLevel%.LiSInteractionActor_MenToiletsDoor_1$") then
                -- Both sides share an actor in the closed doorway. Walk
                -- up to the handle from Max's side and face the real door.
                -- Allow for the follower stopping about 25 cm short.
                if e.party_restroom then e.stand={X=648,Y=-2278,Z=4}
                elseif section=="E4_8B_Pool_LD" then e.stand={X=655,Y=-2400,Z=4} end
            end
        end
    end
end
-- The native path hugs the partition at X=1065. Max catches on both
-- corners. Turn in the clear aisle beside Justin, in travel order.
function M.restroom_path(start,goal)
    if party_section("E4_8B_SwimPool_LD",start)~="E4_8B_MenToilets_LD"
        or party_section("E4_8B_SwimPool_LD",goal)~="E4_8B_MenToilets_LD" then return end
    local function turn(p)
        if p.Y<=-2140 then return -2185 end
        if p.Y>=-1950 then return -1800 end
    end
    local a,b=turn(start),turn(goal)
    if a==b or (start.X>=1120 and goal.X>=1120) then return end
    local via={}
    if a and start.X<1120 then via[#via+1]={X=1170,Y=a,Z=start.Z} end
    if b and goal.X<1120 then via[#via+1]={X=1170,Y=b,Z=goal.Z} end
    if #via==0 then return end
    via[#via+1]=goal
    return via
end
-- The room vote runs every fourth main step, at least two seconds apart.
-- Allow the first scripted conversations and delayed objective lines to
-- start, then the usual quiet check waits until the line has finished.
function M.entry_samples(room)
    if room=="E4_2B_Garage_LD" or room=="E4_3B_LivingRoom_LD" then return 4 end
    if room=="E4_2B_LivingRoom_LD" or room=="E4_5B_CampusB_LD"
        or room=="E4_8B_Cloakroom_LD" or room=="E4_8B_Pool_LD" then return 3 end
    return 2
end
-- Presentation keys shared by room entry and Home.
local barn_settings={
    barn_inside="E4_6A_BarnInside",
    barn_platform="E4_6A_BarnPlatform",
    barn_loft="E4_6A_BarnLoft",
}
function M.floor_key(room,p)
    -- The floor vote can put Max inside Chloe's room before she opens
    -- the door. Its 45-degree threshold is centred at (8.5, -472.1).
    if (room=="E4_2A_ChloeRoom_LD" or room=="E4_3A_ChloeRoom_LD")
        and p and p.Y < -392 and p.Y-p.X < -480.6 then
        return room=="E4_2A_ChloeRoom_LD" and "E4_2A_Corridor_LD" or "E4_3A_Corridor_LD"
    end
    return room
end
function M.setting_room(src)
    local room,area,p=M.floor_key(src.room,src.position),src.area,src.position
    -- There are no interaction actors to vote for a room on this
    -- night visit. Model_6 of DNEVolume_1 encloses the tilted hut.
    if src.junkyard then
        local x,y=p.X+1152,p.Y-2208
        if math.abs(.923879*x-.382684*y)<=253.43 and math.abs(.382684*x+.923879*y)<=253.43
            and math.abs(p.Z-144)<=151.74 then
            return src.junkyard.tagged and "E4_9B_HideoutTagged_LD" or "E4_9B_Hideout_LD"
        end
        return "E4_9B_Junkyard_LD"
    end
    if room=="E4_6A_OldFarm_LD" then
        if area=="barn_inside" and src.below_loft then return "E4_6A_BarnBelowLoft" end
        return barn_settings[area] or room
    end
    -- The supply area and studio share one underground floor. The strip
    -- curtain lies on X=-253.
    if room=="E4_6A_DarkRoom_LD" and p and p.X < -253 then
        return "E4_6A_Studio_LD"
    end
    return party_section(room,p) or require("scanner.blackwell").setting_room(room,area)
end
-- Door interaction actor name (without the trailing _N) -> label. Each from
-- the level data; "door" is appended by the caller's text key.
M.DOORS={
    ArtClassDoor="Art class",ArtDoor="Art class",ScienceDoor="Science room",SciDoor01="Science room",
    SciDoor02="Science room",PrincipalDoor="Principal's office",LockDoor="Principal's office",
    ToiletDoor="Bathroom",LadiesRoomDoor="Bathroom",SwimmingPoolDoor="Swimming pool",
    JanitorDoor="Janitor's",KateDoor="Kate's",VicRoomDoor="Victoria's",MaxRoomDoor="Max's",
    ChloeDoor="Chloe's",Door01="Garage",Door02="Garage",DinerDoor="Diner",DinerDoor2="Diner",
    BoysDoor="Boys' locker room",GirlsDoor="Girls' locker room", -- read as "...locker room door"ShedDoor="Shed",DoorLock="Shed",
}
-- Pure: the sub-level key of an actor's full name, e.g. "E3_1A_MaxRoom_LD",
-- or nil for actors in the persistent level (".../E3_1A.E3_1A:PersistentLevel").
function M.sublevel(fullname)
    if type(fullname)~="string" then return nil end
    local lvl=fullname:match("/Game/Maps/[%w_/]-/([%w_]+)%.%1:PersistentLevel")
    if not lvl then return nil end
    if not lvl:find("_LD$") then return nil end
    return lvl
end
-- Pure: the room key of ANY sub-level an actor lives in. Each room has its own
-- geometry levels (E3_5A_ChloeRoom_GRC / _GR2 hold its floor and walls) beside
-- its object level (_LD): all map to the same key, "E3_5A_ChloeRoom_LD".
-- nil for the persistent level.
function M.room_of(fullname)
    if type(fullname)~="string" then return nil end
    local lvl=fullname:match("/Game/Maps/[%w_/]-/([%w_]+)%.%1:PersistentLevel")
    if not lvl then return nil end
    local base=lvl:match("^(.-)_GR[%dC]$") or lvl:match("^(.-)_LD$") or lvl:match("^(.-)_SD$")
    if not base then return nil end
    return base.."_LD"
end
-- Native entrance names that need no replacement label. Room14 is the dorm
-- entrance "Showers" (E2_1A Bathroom_2), not the Shower01 stall object.
-- Its actor, key and translated label need not contain the word "door".
function M.is_door_key(key)
    return key=="$GT_Sensen_Int_Door01" or key=="$GT_Sensen_Int_Room14"
end
-- Pure: could this interaction be a way between rooms? Doors, and what the
-- game names a door in another word (3 Nov: the living room's "Sliding Door"
-- is BayWindow_87, key $GT_Sensen_Int_Window02). The floor test decides.
function M.door_like(fullname,key,label)
    if M.is_door_key(key) then return true end
    local s=(tostring(fullname)..":"..tostring(key)..":"..tostring(label)):lower()
    return s:find("door",1,true) or s:find("window",1,true) or s:find("gate",1,true) or false
end
-- Pure: the rooms whose floors are found around a door (list of room keys,
-- nils allowed): a set, and whether it is a connection (two rooms or more).
function M.joins(keys,count)
    -- Not ipairs: a missed trace leaves a nil in the list, and ipairs stops
    -- there, losing the rooms after it.
    local set,n={},0
    for i=1,(count or 8) do local k=keys[i];if k and not set[k] then set[k]=true;n=n+1 end end
    return set,n>=2
end
-- Pure: the room from floor samples around Max (list of n keys, nils for
-- missed traces). A different room needs a majority of the samples; otherwise
-- the current room stays (3 Nov: one step onto the diner's doorstep, whose
-- floor is the diner's, switched the list to the diner's inside).
function M.vote(keys,n,current)
    local c,seen={},0
    for i=1,n do local k=keys[i];if k then c[k]=(c[k] or 0)+1;seen=seen+1 end end
    if seen==0 then return nil end
    local best,bn=nil,0
    for k,v in pairs(c) do if v>bn or (v==bn and k==current) then best,bn=k,v end end
    if best~=current and current and c[current] and bn*2<=n then return current end
    return best
end
-- Pure: the first room other than `current` met along a route, from the
-- rooms of floors sampled along it (list of n keys, nils allowed for missed
-- traces). Returns its index and key, or nil. A room reached this way, with
-- no other room in between, is a neighbour even when no door joins them (3
-- Nov: the upstairs bathroom has an open doorway, so nothing led there).
function M.entered(keys,n,current)
    for i=1,n do local k=keys[i];if k and k~=current then return i,k end end
    return nil
end
-- Pure: "Way to the bathroom", "Way to Chloe's room".
function M.way_name(name)
    if not name then return nil end
    if name:find("'",1,true) then return name end
    return "the "..name
end
-- Pure: the room word of a sub-level key ("E3_1A_MaxRoom_LD" -> "MaxRoom").
function M.room_word(sublevel)
    if not sublevel then return nil end
    return sublevel:match("^E%d_%d%u_(.-)_LD$") or sublevel:match("^(.-)_LD$")
end
function M.room_name(sublevel)
    local w=M.room_word(sublevel)
    if not w then return nil end
    return M.ROOMS[w] or w
end
-- Pure: the door label for an interaction actor name, or nil.
function M.door_label(fullname)
    if type(fullname)~="string" then return nil end
    local short=fullname:match("LiSInteractionActor_([%w]+)_%d+$") or fullname:match("LiSInteractionActor_([%w]+)$")
    if not short then return nil end
    return M.DOORS[short]
end
-- Pure: which room Max is in. entries: {pos={X,Y,Z},sublevel=,is_door=};
-- p: Max's position. The nearest VOTERS non-door entries with a sub-level
-- vote, each weighted by 1/distance, so a corridor's one nearby object
-- outweighs a furnished room's several behind the wall. nil when nothing has
-- a sub-level.
function M.current(entries,p)
    local c={}
    for _,e in ipairs(entries) do
        if e.sublevel and not e.is_door and e.pos then
            c[#c+1]={d=math.sqrt((e.pos.X-p.X)^2+(e.pos.Y-p.Y)^2),s=e.sublevel}
        end
    end
    if #c==0 then return nil end
    table.sort(c,function(a,b)return a.d<b.d end)
    local votes,order={},{}
    for i=1,math.min(M.VOTERS,#c) do
        local s=c[i].s
        if not votes[s] then votes[s]=0;order[#order+1]=s end
        votes[s]=votes[s]+1/math.max(c[i].d,30)
    end
    local best=order[1]
    for _,s in ipairs(order) do if votes[s]>votes[best] then best=s end end
    return best
end
-- These two approaches are on the corridor side of the bunker door,
-- although the keypad and door belong to different object levels.
local bunker_entrance={
    LiSInteractionActor_PicklockReinforcedDoor_5="E4_6A_OldFarm_LD",
    LiSInteractionActor_ReinforcedDoor_2="E4_6A_DarkRoom_LD",
}
-- Pure: keep the current room's objects and the ways out of it. Entries
-- without a sub-level (goals, exits, scene entries) are kept. When the scene
-- has only one sub-level among its objects, nothing is removed.
-- e.joins: the set of rooms a door's floors touch (from the floor test), when
-- known. A door that joins the current room is shown whichever room's level
-- holds it (Chloe's room door lives in her level but is the corridor's way
-- back); one that does not is hidden (the parents' door, from Chloe's room).
-- Without that knowledge, a door is shown as before.
function M.filter(entries,room,p)
    if not room then return entries end
    room=M.floor_key(room,p)
    local levels={}
    for _,e in ipairs(entries) do if e.sublevel then levels[e.sublevel]=true end end
    local n=0;for _ in pairs(levels) do n=n+1 end
    if n<2 then return entries end
    local section=party_section(room,p)
    local out={}
    for _,e in ipairs(entries) do
        local keep
        if e.joins then keep=e.joins[room]==true
        elseif e.is_door then keep=true
        else
            keep=not e.sublevel or e.kind~="interaction" or e.sublevel==room or e.sublevel==section
            if not keep and room=="E4_6A_Corridor_LD" then
                local actor=(e.id or ""):match("PersistentLevel%.([^%.]+)$")
                keep=bunker_entrance[actor]==e.sublevel
            end
        end
        if keep then out[#out+1]=e end
    end
    return out
end
return M
