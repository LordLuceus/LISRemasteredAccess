-- Remastered Episode 4 LD inventory. Each pair counts scanner instances
-- (including aliases), then distinct automatic facts for that room.
local expected = {
    E4_1A_Beach_LD={1,1}, E4_2D_Garage_LD={26,24},
    E4_2B_Garage_LD={26,21}, E4_2B_LivingRoom_LD={12,5}, E4_2B_Garden_LD={5,5},
    E4_2A_Corridor_LD={2,2}, E4_2A_Bathroom_LD={6,11}, E4_2A_ChloeRoom_LD={10,7},
    E4_2A_ParentsRoom_LD={8,1}, E4_3A_ChloeRoom_LD={18,10}, E4_3A_Corridor_LD={4,5},
    E4_3A_Bathroom_LD={3,4}, E4_3B_LivingRoom_LD={15,11}, E4_3B_Garden_LD={3,3},
    E4_3B_Garage_LD={17,22}, E4_3E_Hospital_LD={10,5}, E4_5B_CampusB_LD={19,20},
    E4_5A_Corridor_LD={20,13}, E4_5A_NathanRoom_LD={22,13}, E4_4A_Beach_LD={20,16},
    E4_3C_ChloeRoom_LD={79,7}, E4_6A_OldFarm_LD={39,26}, E4_6A_DarkRoom_LD={24,15},
    E4_8B_Cloakroom_LD={1,0}, E4_8B_MenToilets_LD={10,9}, E4_8B_Pool_LD={14,20},
    E4_8B_VIP_LD={19,21}, E4_8B_SwimPool_LD={6,2},
}
local catalogue = require("descriptions.episode4_world_objects")
local settings = require("descriptions.rooms")
local rooms = require("scanner.rooms")
local looks = require("descriptions.world_looks")
local scenes = require("cutscenes.episode4").timelines
local actors, owners, checks = {}, {}, 0
local function check(ok, label)
    assert(ok, label)
    checks = checks + 1
end
local function claim(room, actor, entry)
    local id = room.."."..actor
    local totals = assert(expected[room], room)
    check(not actors[id], "duplicate scanner description for "..id)
    actors[id] = true
    totals[1] = totals[1] - 1
    local prefix = room:gsub("_LD$", "").."_"
    for _, fact in ipairs(entry.facts) do
        local owner = room:match("^(E4_%d+%u)_").."."..fact
        check(not owners[owner], "duplicate automatic description for "..owner)
        owners[owner] = id
        totals[2] = totals[2] - 1
        check(fact:sub(1, #prefix)==prefix
            or (room=="E4_3A_ChloeRoom_LD" and fact=="E4_3C_ChloeRoom_HiFi_Interact01_Triggered")
            or (room=="E4_8B_Pool_LD" and fact=="E4_8B_AlyssaFallLoopON"), "wrong room for "..fact)
        local scene = room.."_"..fact:sub(#prefix+1):gsub("_Triggered$", "")
        check(not scenes[scene] and not scenes[scene:gsub("%d+$", "")], "timed scene already owns "..fact)
    end
end
catalogue.register(claim)
for room, rows in pairs(catalogue.fixed) do
    for _, row in ipairs(rows) do
        claim(room, row[1], {facts=row[2]})
        for _, alias in ipairs(row[4] or {}) do claim(room, alias, {facts={}}) end
    end
end
for room, remaining in pairs(expected) do
    check(remaining[1]==0 and remaining[2]==0 and settings[room], "incomplete room "..room)
end
for _, fact in ipairs({
    "E4_2D_Garage_Tissues_Interact01_Triggered", "E4_2D_Garage_Pinboard_Look02_Triggered",
    "E4_3A_ChloeRoom_DarkRoom_Look01_Triggered", "E4_3C_ChloeRoom_FrankBoard_Look01_Triggered",
    "E4_5A_NathanRoom_CouchMarks_Interact01_Triggered", "E4_5A_Corridor_Door109Slate_Interact01_Triggered",
    "E4_6A_DarkRoom_Cupboard02_Interact01_Triggered", "E4_8B_SwimPool_LineDrum_Interact01_Triggered",
}) do
    check(not owners[fact:match("^(E4_%d+%u)_").."."..fact], "two readers for "..fact)
end

-- These twelve positions all returned the same floor during play.
for _, sample in ipairs({
    {2803,-4052,"Cloakroom"}, {2723,-3922,"Cloakroom"}, {1953,-2812,"Pool"},
    {3053,-2907,"Pool"}, {488,-2717,"Pool"}, {1050,-4460,"Pool"},
    {913,-1922,"MenToilets"}, {1118,-2207,"MenToilets"}, {-637,-3072,"VIP"},
    {-332,-2407,"VIP"}, {18,-2302,"VIP"}, {-760,-3950,"VIP"},
}) do
    local src = {room="E4_8B_SwimPool_LD",position={X=sample[1],Y=sample[2]}}
    local key = rooms.setting_room(src)
    check(key=="E4_8B_"..sample[3].."_LD" and settings[key], table.concat(sample, ","))
    check(src.room=="E4_8B_SwimPool_LD" and not src.area, "party routing stays on the native floor")
end
for area, key in pairs({
    barn_outside="E4_6A_OldFarm_LD", barn_inside="E4_6A_BarnInside",
    barn_platform="E4_6A_BarnPlatform", barn_loft="E4_6A_BarnLoft",
}) do
    check(rooms.setting_room({room="E4_6A_OldFarm_LD",area=area})==key and settings[key], area)
end
local studio = {room="E4_6A_DarkRoom_LD",position={X=-200}}
local upstairs = {room="E4_2A_ChloeRoom_LD",position={X=41,Y=-523}}
check(rooms.floor_key(upstairs.room,{X=150,Y=-505})=="E4_2A_Corridor_LD",
    "a way endpoint on the landing does not constitute a visit to Chloe's room")
check(rooms.floor_key(upstairs.room,{X=-23,Y=-348})==upstairs.room,"a way into the room crosses the door")
check(rooms.setting_room(upstairs)=="E4_2A_Corridor_LD","the bedroom floor projects into the hallway outside the door")
upstairs.position={X=-23,Y=-348}
check(rooms.setting_room(upstairs)==upstairs.room,"inside the angled doorway")
upstairs.position={X=-160,Y=-456}
check(rooms.setting_room(upstairs)==upstairs.room,"beside the aunt's letter")
for _,loc in ipairs({{61,-517,"Corridor"},{-22,-386,"ChloeRoom"},{69,-491,"Corridor"},{-12,-384,"ChloeRoom"}}) do
    upstairs.position={X=loc[1],Y=loc[2],Z=84}
    check(rooms.setting_room(upstairs)=="E4_2A_"..loc[3].."_LD","both visits to the packed room from "..loc[3])
end
local after_jay={room="E4_3A_ChloeRoom_LD",position={X=61,Y=-525}}
check(rooms.setting_room(after_jay)=="E4_3A_Corridor_LD","the landing outside WRONG WAY after the jay")
after_jay.position={X=-36,Y=-393}
check(rooms.setting_room(after_jay)==after_jay.room,"the bedroom side stays inside on the next visit")
check(rooms.setting_room(studio)==studio.room, "supply shelves")
studio.position.X = -300
check(rooms.setting_room(studio)=="E4_6A_Studio_LD", "beyond the strip curtain")

local original, original_find, original_flags = FName, FindAllOf, EObjectFlags
FName = function(name)return name end
local ok, failure = pcall(function()
    local states, world_name, quiet = {}, "E4_9B", true
    local world = {
        GetFName=function()return {ToString=function()return world_name end} end,
        GetAddress=function()return world_name end,
    }
    local player = {
        GetWorld=function()return world end, GetAddress=function()return 2 end,
        IsFactActive=function(_,name)return states[name] end,
    }
    local sources = dofile("src/scanner/sources.lua")
    sources.standing_room = function()return nil end
    local function yard(x,y,z,tagged,key)
        states.E2_3A_MIN_RachelWasHere = tagged
        sources.by_room(player, {}, {X=x,Y=y,Z=z})
        check(rooms.setting_room(sources)=="E4_9B_"..key.."_LD", "night junkyard "..key)
    end
    yard(-1152,2208,144,false,"Hideout")
    yard(-1152,2208,144,true,"HideoutTagged")
    yard(-1152,2208,330,true,"Junkyard")
    yard(-952,2408,144,true,"Junkyard")
    yard(-888,2208,144,false,"Hideout")
    local function marker(key,level,x,y,z)
        return {
            GetFName=function()return {ToString=function()return key end} end,
            GetFullName=function()return level..":PersistentLevel."..key end,
            K2_GetActorLocation=function()return {X=x,Y=y,Z=z} end,
            IsValid=function()return true end, HasAnyFlags=function()return false end,
        }
    end
    local triggers={
        DNEVolume={marker("DNEVolume_1","E4_9B_Junkyard_LD",-1152,2208,144)},
        FaceTrigger={marker("FaceTrigger_1","E4_9B_Junkyard_LD",1796,38,28),
            marker("FaceTrigger_1","E2_3A_Junkyard_LD",0,0,0)},
    }
    FindAllOf=function(name)return triggers[name] or {} end
    EObjectFlags={RF_BeginDestroyed=1,RF_FinishDestroyed=2}
    player.Pawn=marker("Max","E4_9B",-2411,2590,79)
    local night=sources.collect(player)
    check(#night==2 and night[1].label=="goal_e4_hideout" and night[2].label=="goal_e4_grave",
        "only the two live night landmarks")
    check(night[1].stand.Z==19 and night[2].stand.Y<night[2].pos.Y,"inside the hut and beyond the path trigger")
    triggers.FaceTrigger={}
    check(#sources.collect(player)==1,"no invented actor when the level drops a trigger")
    world_name = "E4_3A"
    check(#sources.collect(player)==0,"night markers cannot follow the player out of the junkyard")
    local standing=sources.standing_room
    sources.standing_room=function()return "E4_3A_Bathroom_LD" end
    triggers.DNEVolume[2]=marker("DNEVolume_1","E4_3A_Corridor_LD",-41,-674,125)
    states.BirdSpot2=true
    check(#sources.collect(player)==0,"a missing jay has no landing destination")
    states.E1_5A_MIN_SaveBird=true
    local perch=sources.collect(player)
    check(#perch==1 and perch[1].label=="goal_e4_banister" and perch[1].kind=="goal"
        and perch[1].stand.Y==-674 and not perch[1].actor,"reach the landing brush without an interaction")
    check(looks.describe(perch[1],player):find("banister"),"Home describes the jay at the middle perch")
    states.BirdSpot3=true
    check(#sources.collect(player)==0,"jay no longer on the banister")
    states.BirdSpot3,states.BirdSpot1=false,true
    check(#sources.collect(player)==0,"rewinding to the shower hides the landing brush")
    states.BirdSpot1,states.BirdSpot2,states.E1_5A_MIN_SaveBird=nil,nil,nil
    sources.standing_room=standing
    do
        world_name="E4_6A"
        player.Pawn=marker("Max",world_name,-25,-302,380)
        states.E4_6A_OldFarm_Inside=true
        states.E4_6A_OldFarm_LD_DiscoveredTrapDoor=false
        local prefix="E4_6A_OldFarm_LD_WalkedOn"
        local targets={
            {11,"Fake01","bales",-451,363}, {4,"Fake02","wall",-418,846},
            {5,"Fake03","post",-747,782}, {8,"Fake04","aisle",-263,570},
            {3,"TrapDoor","shelf",-20,587},
        }
        for _,patch in ipairs(targets) do
            states[prefix..patch[2]]=false
            table.insert(triggers.DNEVolume,marker("DNEVolume_"..patch[1],"E4_6A_OldFarm_LD",-20,585,395))
        end
        local floor=sources.collect(player)
        check(#floor==5,"approach all five floor triggers before Search is offered")
        for i,patch in ipairs(targets) do
            local e=floor[i]
            check(e.label=="goal_e4_straw_"..patch[3] and e.kind=="goal" and not e.actor,"no forced Search")
            local radius=((e.stand.X-patch[4])^2+(e.stand.Y-patch[5])^2)^.5
            local offset=patch[3]=="post" or patch[3]=="aisle"
            check(radius>=(offset and 68 or 40) and radius<=75 and e.stand.Z==304,
                "within reach and away from the camera's blind spot")
            local detail=looks.describe(e,player)
            check(detail and not detail:lower():find("hatch"),"Home only describes the visible surface")
            states[prefix..patch[2]]=true
            check(#sources.collect(player)==5-i,"a patch gives way to the real action on contact")
        end
        states[prefix.."TrapDoor"]=false
        check(#sources.collect(player)==1,"undoing the last step restores its marker")
        states.E4_6A_OldFarm_LD_DiscoveredTrapDoor=true
        check(#sources.collect(player)==0,"the floor search ends when Max finds the hatch")
        states.E4_6A_OldFarm_LD_DiscoveredTrapDoor=false
        states.E4_6A_OldFarm_Inside=false
        check(#sources.collect(player)==0,"no patches outside")
        world_name="E4_3A"
    end
    player.Pawn=nil
    FindAllOf,EObjectFlags=original_find,original_flags
    sources.by_room(player, {}, {X=-1152,Y=2208,Z=144})
    check(not rooms.setting_room(sources), "night hut cannot follow Max to a different world")

    -- Simulate the scanner after its story and visibility checks. The floor
    -- stays the same as Max walks through the party's curtains and door.
    local function interaction(room, name)
        return {kind="interaction", sublevel=room, id=room..":PersistentLevel.LiSInteractionActor_"..name}
    end
    local door=interaction(upstairs.room,"ChloeDoor_21")
    door.joins={E4_2A_Corridor_LD=true,E4_2A_ChloeRoom_LD=true}
    local items={door,interaction("E4_2A_Corridor_LD","E4Window_8"),interaction(upstairs.room,"Box02_4")}
    local landing=rooms.filter(items,upstairs.room,{X=64,Y=-452})
    check(#landing==2 and landing[1]==door and landing[2]==items[2],"the hallway still has the door and window")
    local inside=rooms.filter(items,upstairs.room,{X=-23,Y=-348})
    check(#inside==2 and inside[1]==door and inside[2]==items[3],"the bedroom has the door and box")
    local floor="E4_2B_Garage_LD"
    sources.standing_room=function()return floor end
    world_name,floor="E4_2A","E4_2A_Corridor_LD"
    sources.by_room(player,{door},{X=13,Y=-617,Z=84})
    local function can_open(stand)
        -- The approach must work even when the follower stops early.
        local d=((stand.X-19.86427)^2+(stand.Y+455.58328)^2)^.5
        return (d+require("nav.arrival").RADIUS)^2+24^2<=100^2
    end
    check(door.stand.X>20 and door.stand.Y<-456 and can_open(door.stand),"reach Open from the landing")
    floor="E4_2A_ChloeRoom_LD"
    sources.by_room(player,{door},{X=99,Y=80,Z=84})
    check(door.stand.X<20 and door.stand.Y>-456 and can_open(door.stand),"reach Open from the height marks or spool")
    world_name,floor="E4_3A","E4_3A_ChloeRoom_LD"
    local present=interaction(floor,"ChloeRoomDoor_3")
    present.door_like=true
    present.pos={X=19,Y=-454,Z=109}
    sources.by_room(player,{present},{X=-38,Y=-228,Z=84})
    check(present.stand.X<20 and present.stand.Y>-456 and can_open(present.stand),"reach the present-day door from the board")
    check(looks.describe(present,player):find("DEATH ON DEMAND"),"the bedroom side has the poster")
    floor="E4_3A_Corridor_LD"
    sources.by_room(player,{present},{X=66,Y=-586,Z=84})
    check(looks.describe(present,player):find("WRONG WAY"),"the hall side has the red sign")
    check(present.stand.X>20 and present.stand.Y<-456 and can_open(present.stand),"walk back to Open after the jay passes")
    floor,states.BirdSpot1="E4_3A_Bathroom_LD",true
    local bird=interaction("E4_3A_Corridor_LD","BlueBird_0")
    local sink=interaction(floor,"Sink_41")
    local window=interaction("E4_3A_Corridor_LD","Window_32")
    local function bird_list()
        return sources.by_room(player,{sink,bird,window},{X=1,Y=2,Z=3})
    end
    check(bird_list()[2]==bird and looks.describe(bird,player):find("shower"),"first sighting on the shower")
    check(bird.stand and bird.stand.X==530 and bird.stand.Z==2,"approach the jay at floor height")
    local switch=interaction(floor,"LightSwitch_3")
    sources.by_room(player,{switch},{X=337,Y=-990,Z=84})
    check(switch.stand and switch.stand.Y==-990,"stand inside the bathroom to face the switch")
    states.BirdSpot1,states.BirdSpot3=false,true
    check(#bird_list()==1,"flying to the shelf removes the bird from the bathroom")
    floor="E4_3A_Corridor_LD"
    check(bird_list()[1]==bird and looks.describe(bird,player):find("landing"),"the hall now owns the bird")
    check(bird.stand and bird.stand.X==-243 and bird.stand.Z==2,"stand in front of the bookshelf")
    states.BirdSpot1,states.BirdSpot3=true,false
    check(#bird_list()==1 and bird.stand.X==530,"rewinding restores the original perch")
    world_name,floor="E4_2A","E4_2A_ParentsRoom_LD"
    local parents=interaction(floor,"ParentRoom_4")
    parents.pos={X=-135,Y=-834,Z=108}
    sources.by_room(player,{parents},{X=-305,Y=-1276,Z=84})
    check(parents.stand and parents.stand.Y==-883 and parents.reach==25 and parents.pos.Z==108,"approach the door from Joyce's bed")
    floor="E4_2A_Corridor_LD"
    parents.stand=nil
    sources.by_room(player,{parents},{X=-163,Y=-755,Z=84})
    check(not parents.stand,"keep the original approach from the landing")
    for _,room in ipairs({"E4_2A_Corridor_LD","E4_2A_Bathroom_LD"}) do
        floor=room
        local light=interaction("E4_2A_Bathroom_LD","LightSwitch_35")
        light.pos={X=399,Y=-913,Z=103}
        sources.by_room(player,{light},{X=367,Y=-932,Z=85})
        check(light.stand and light.stand.Y==-990 and light.pos.Y==-913,"step clear of the door to face the switch")
    end
    world_name,floor="E4_2B","E4_2B_Garage_LD"
    local glass=interaction(floor,"Window_21")
    glass.door_like=true
    glass.pos={X=1466,Y=507,Z=70}
    local views={glass,interaction("E4_2B_Garden_LD","Drawing_3")}
    local bedroom=sources.by_room(player,views,{X=1102,Y=520,Z=54})
    check(#bedroom==1 and bedroom[1]==glass and glass.stand.X<1466,"the window is visible from Chloe's bed")
    check(looks.describe(glass,player):find("white railings"),"Home looks out across the garden")
    floor="E4_2B_Garden_LD"
    local outside=sources.by_room(player,views,{X=1775,Y=427,Z=70})
    check(#outside==2 and glass.stand.X>1466,"approach the window from the garden")
    check(looks.describe(glass,player):find("red blanket"),"Home looks in at Chloe")
    floor="E4_2B_Garage_LD"
    do
        local first,second="E4_2B_Garage_Window_Look01_Triggered","E4_2B_Garage_Window_Look02_Triggered"
        local update=looks.new(function() return true end)
        local heard={}
        local function poll()
            update(player,true,function(line)heard[#heard+1]=line end)
        end
        states[first],states[second]=false,false
        poll()
        states[first]=true
        poll()
        states[second]=true
        poll()
        check(#heard==2 and heard[1]:find("picket fence") and heard[2]:find("blanket"),"the two Looks face opposite ways")
        states[first],states[second]=false,false
    end
    local album=interaction(floor,"PhotoAlbum_2")
    sources.by_room(player,{album},{X=1197,Y=599,Z=52})
    check(album.stand and math.sqrt((album.stand.X-1404)^2+(album.stand.Y-667)^2)+30<90,
        "an early stop approaching the books leaves room inside the album's one metre radius")
    local sickroom=interaction("E4_2B_Garage_LD","SickRoomDoor_4")
    sources.by_room(player,{sickroom},{X=883,Y=364,Z=85})
    check(sickroom.stand and sickroom.stand.Y==289,"approach the handle from Chloe's bed")
    floor="E4_2B_LivingRoom_LD"
    sickroom.stand=nil
    sources.by_room(player,{sickroom},{X=884,Y=138,Z=85})
    check(not sickroom.stand,"keep the original approach from William's table")
    check(looks.describe(sickroom,player):find("bedroom side"),"the bedroom tag belongs on one side")
    world_name,floor="E4_3B","E4_3B_LivingRoom_LD"
    local patio=interaction(floor,"BayWindow_1")
    sources.by_room(player,{patio},{X=678,Y=-331,Z=80})
    check(patio.stand.X==1195 and patio.reach==25,"stop short of the glass on the dining room side")
    floor="E4_3B_Garden_LD"
    sources.by_room(player,{patio},{X=1800,Y=-46,Z=68})
    check(patio.stand.X==1342 and patio.stand.Z<0,"the return path starts on the lower patio")
    floor="E4_3B_LivingRoom_LD"
    local hall=interaction(floor,"Door02_5")
    local garage=interaction(floor,"Door01_4")
    garage.door_like,hall.door_like=true,true
    local sides={hall,garage,interaction("E4_3B_Garage_LD","BigLockers_1")}
    local function from(room)
        floor=room
        return sources.by_room(player,sides,{X=69,Y=0,Z=80})
    end
    local side=from("E4_3B_LivingRoom_LD")
    check(#side==1 and side[1]==hall and hall.stand.Y<0,"test the garage lock from the hall")
    side=from("E4_3B_Garage_LD")
    check(#side==2 and side[1]==garage and garage.stand.Y>0,"open the lock from the garage")
    check(#from("E4_3B_Garden_LD")==0,"no indoor door on the lawn")
    sources.toggle_room_filter()
    check(#from("E4_3B_Garage_LD")==3 and hall.label=="goal_e4_garage_hall"
        and garage.label=="goal_e4_garage_inside","both sides have distinct F4 names")
    sources.toggle_room_filter()
    do
        world_name,floor="E4_4A","E4_4A_Beach_LD"
        local dog=interaction(floor,"Pompidou_3")
        local copy=interaction(floor,"Pompidou_17")
        local frank=interaction(floor,"Frank_0")
        local bowl=interaction(floor,"DogPlate_4")
        local chloe=interaction(floor,"CHChloe_1")
        dog.pos={X=1588,Y=3731,Z=90}
        copy.pos={X=1300,Y=3281,Z=1325}
        local function beach()
            return sources.by_room(player,{dog,copy,frank,bowl},{X=973,Y=3821,Z=133})
        end
        check(#beach()==1 and not looks.describe(dog,player) and not looks.describe(frank,player),
            "unknown outcomes cannot reveal either shooting")
        states.E4_4A_Beach_PompidouDead,states.E4_4A_FrankDead=false,false
        check(beach()[1]==bowl and not looks.describe(copy,player),
            "Pompidou is still alive at the forced rewind")
        states.E4_4A_Beach_InteractionOff=true
        check(looks.describe(chloe,player):find("knit cap"),
            "Chloe no longer waits with folded arms during the struggle")
        states.E4_4A_Beach_InteractionOff=false
        check(looks.describe(chloe,player):find("arms crossed"),
            "rewinding to before the knock restores Chloe's waiting pose")
        sources.toggle_room_filter()
        check(#beach()==1,"F4 cannot restore the two live dog targets")
        states.E4_4A_Beach_PompidouDead=true
        check(#beach()==2 and beach()[1]==dog and not looks.describe(frank,player),
            "the dog's outcome alone cannot reveal Frank's")
        states.E4_4A_Beach_PompidouDead,states.E4_4A_FrankDead=true,true
        local targets=beach()
        check(#targets==3 and targets[1]==dog and targets[2]==frank and targets[3]==bowl,
            "one reachable Pompidou target after the shooting")
        check(looks.describe(dog,player):find("blue collar") and looks.describe(frank,player):find("left shoulder"),
            "each body has its own description")
        sources.toggle_room_filter()
        check(#beach()==3,"normal filtering keeps both bodies without the duplicate")
        local translate=sources.translate
        sources.translate=function(key)
            if key=="Frank" then return key end
            assert(key=="$GT_HUD_Int_LeaveBeach")
            return "[action_interact] Leave The Beach"
        end
        states.E4_4A_Beach_MeetingDoneOnce=true
        states.E4_4A_FrankAlive_Friend,states.E4_4A_FrankAlive_Foe=false,false
        states.E4_4A_Beach_InteractionOff=true
        check(looks.describe(chloe,player):find("passenger door"),
            "Chloe waits in the cab by the nearer exit after Frank's death")
        states.Chloe_End=true
        check(not looks.describe(chloe,player):find("pickup"),"the pickup has left")
        states.Chloe_End=false
        local point=beach()[1]
        check(point.id==dog.id and point.kind=="goal" and not point.actor and point.pos.X==849
            and point.pos.Y==3836 and point.stand.X==937 and point.stand.Y==3695,
            "the old dog dish is not a Look prompt after the meeting")
        check(point.center_view,"recenter on the dog after the camera orbits Max")
        check(looks.describe(point,player)==looks.describe(dog,player),
            "the landmark keeps the exact description at Pompidou's body")
        states.E4_4A_Beach_InteractionOff=false
        check(beach()[1]==dog,"keep a normal interaction while enabled")
        states.E4_4A_Beach_InteractionOff=true
        dog.pos={X=849,Y=3836,Z=48}
        check(beach()[1]==dog,"keep a native target already at the body")
        dog.pos={X=1588,Y=3731,Z=90}
        local exit=beach()[4]
        check(exit.kind=="exit" and exit.native_prompt and exit.stand.Y==2710 and exit.pos.X==826,
            "the fatal outcome activates the smaller exit near the RV")
        check(looks.describe(exit,player):find("passenger door"),
            "Home on the exit identifies Chloe's position even without her own interaction")
        -- Exercise collection before the room filter. Frank is present
        -- and the real outcome is set, but the native Look asks for an
        -- older spelling of the fact.
        local actor=marker("LiSInteractionActor_Frank_0",floor,1380,3660,74)
        local function array(entry)
            return {ForEach=function(_,fn)fn(1,{get=function()return entry end})end}
        end
        local gate="E4_4A_Beach_FrankDead"
        actor.Actions=array({bEnabled=true,FactCondAND=array({
            FactName={ToString=function()return gate end},bFactActive=true})})
        actor.objectName={ToString=function()return "Frank" end}
        actor.ObjectActor=marker("Frank",floor,1380,3660,74)
        actor.bIsRegistered=true
        actor.ObjectActor.bHidden=false
        FindAllOf=function()return {} end
        EObjectFlags={RF_BeginDestroyed=1,RF_FinishDestroyed=2}
        player.Pawn=marker("Max",world_name,875,3833,115)
        local registered=sources.registered
        sources.registered=function()return {actor} end
        states[gate]=false
        local target=sources.collect(player)[1]
        check(target and target.kind=="goal" and target.label=="Frank" and not target.actor
            and target.pos.X==1380 and looks.describe(target,player):find("left shoulder"),
            "Home can read the visible body without a native Look action")
        check(target.stand.X==981,"Frank can be approached without crossing his body")
        check(target.center_view and not exit.center_view,"settle on Frank but keep a single turn for the truck")
        player.Pawn=marker("Max",world_name,1570,3725,116)
        check(sources.collect(player)[1].stand.X==1240,"approach Frank from the other side at the rear of the RV")
        actor.ObjectActor.bHidden=true
        check(#sources.collect(player)==1,"no landmark while the body is hidden")
        actor.ObjectActor.bHidden=false
        states[gate]=true
        target=sources.collect(player)[1]
        check(target and target.kind=="interaction" and target.actor==actor,"prefer the real Look when available")
        states[gate]=false
        states.E4_4A_FrankDead=false
        check(#sources.collect(player)==0,"rewinding removes the landmark and exit together")
        states.E4_4A_FrankDead=true
        sources.registered=registered
        player.Pawn=nil
        FindAllOf,EObjectFlags=original_find,original_flags
        states.E4_4A_Beach_PompidouDead,states.E4_4A_FrankDead=false,false
        check(#beach()==1,"rewinding the shooting removes the exit with the outcome")
        states.E4_4A_FrankAlive_Friend=true
        exit=beach()[2]
        states.E4_4A_Beach_InteractionOff=true
        check(looks.describe(chloe,player):find("pickup"),"Chloe is now waiting by the truck")
        check(looks.describe(exit,player):find("arms at her sides"),
            "after Knock the exit is the only target by the parked truck")
        check(exit.kind=="exit" and exit.native_prompt and exit.pos.X==1306 and exit.stand.Y==796
            and exit.prompt=="[action_interact] Leave The Beach","peaceful departure uses the far exit")
        states.E4_4A_FrankAlive_Friend,states.E4_4A_FrankAlive_Foe=false,true
        check(beach()[2].id==exit.id,"Frank being hurt uses the same exit as making peace")
        states.Chloe_End=true
        check(#beach()==1,"drop the exit during departure")
        states.Chloe_End=false
        states.E4_4A_Beach_PompidouDead,states.E4_4A_FrankDead=true,true
        check(#beach()==3 and not looks.describe(chloe,player):find("pickup"),
            "contradictory outcomes suppress both exits and the waiting pose")
        states.E4_4A_Beach_InteractionOff=false
        states.E4_4A_FrankAlive_Foe,states.E4_4A_Beach_MeetingDoneOnce=false,false
        sources.translate=translate

        local heard,repeat_look={},nil
        local update=looks.new(function()return true end)
        local function poll()
            update(player,true,function(line,_,again)
                heard[#heard+1],repeat_look=line,again
            end)
        end
        states.E4_4A_Beach_Pompidou_Look01_Triggered=false
        poll()
        states.E4_4A_Beach_Pompidou_Look01_Triggered=true
        poll()
        check(#heard==1 and heard[1]:find("Pompidou"),"the shared Look fact speaks once")
        states.E4_4A_Beach_PompidouDead,states.E4_4A_FrankDead=false,false
        repeat_look()
        poll()
        check(#heard==1 and #beach()==1 and not looks.describe(dog,player)
            and not looks.describe(copy,player) and not looks.describe(frank,player),
            "rewinding cancels the last Look even before the shared trigger clears")
    end
    world_name,floor="E4_5A","E4_5A_NathanRoom_LD"
    local dorm_door=interaction("E4_5A_Corridor_LD","NathanDoorEntry_4")
    dorm_door.door_like=true
    dorm_door.pos={X=-111,Y=1265,Z=110}
    sources.by_room(player,{dorm_door},{X=-356,Y=1414,Z=84})
    check(looks.describe(dorm_door,player):find("diploma"),"Nathan's diploma is inside")
    check(dorm_door.stand and dorm_door.stand.X==-185 and dorm_door.stand.Y==1265,
        "approach the door from the couch for Leave")
    floor="E4_5A_Corridor_LD"
    dorm_door.stand=nil
    sources.by_room(player,{dorm_door},{X=50,Y=1317,Z=84})
    check(not dorm_door.stand,"keep the original approach from the corridor")
    check(looks.describe(dorm_door,player):find("111"),"the number plate faces the hall")
    floor="E4_8B_SwimPool_LD"
    world_name="E4_8B"
    local shared=interaction(floor,"LineDrum_1")
    local party={shared,
        interaction("E4_8B_Cloakroom_LD","CHStella_1"),
        interaction("E4_8B_Pool_LD","VortexClubLogo_3"),
        interaction("E4_8B_MenToilets_LD","Graffiti01_41"),
        interaction("E4_8B_VIP_LD","AlcoholBottles_1")}
    local way_clock=sources.way_clock
    sources.way_clock=function()error("the shared pool floor has no open doorway routes")end
    for _, sample in ipairs({{2803,-4052,2}, {488,-2717,3}, {913,-1922,4}, {-965,-3428,5}}) do
        local visible=sources.by_room(player,party,{X=sample[1],Y=sample[2],Z=8})
        local local_object=party[sample[3]]
        check(#visible==2 and visible[1]==shared and visible[2]==local_object, "local party objects and shared floor")
        check(sources.room==floor and rooms.setting_room(sources)==local_object.sublevel, "party keeps route identity")
        check(looks.describe(local_object,player), "party object keeps its Home description")
    end
    sources.way_clock=way_clock
    local moons=interaction("E4_8B_Pool_LD","TwoMoons_2")
    moons.pos={X=2069,Y=-4669,Z=811}
    local reel=interaction(floor,"LineDrum_1")
    reel.pos={X=1051,Y=-4542,Z=123}
    local targets=sources.by_room(player,{moons,reel},{X=1937,Y=-2810,Z=90})
    check(#targets==2 and moons.stand.X==2496 and moons.stand.Y==-3776 and moons.stand.Z==8
        and moons.pos.Z==811, "face the high windows from the photo trigger on deck")
    check(reel.stand.X>reel.pos.X and reel.stand.Z==8, "stand on the pool side of the reel")
    local function alyssa_approach()
        local e=interaction("E4_8B_Pool_LD","CHAlyssa_2")
        e.pos={X=1953,Y=-2812,Z=129}
        return sources.by_room(player,{e},{X=1937,Y=-2810,Z=90})[1]
    end
    check(not alyssa_approach().stand,"keep the approach for Warn")
    states.E4_8B_AlyssaWarnedLoopON=true
    local dry=alyssa_approach()
    check(dry.stand.X==1865 and dry.stand.Y==-2759 and dry.pos.X==1953,"speak to Alyssa on the deck")
    states.E4_8B_AlyssaWarnedLoopON=false
    check(not alyssa_approach().stand,"rewinding restores Warn")
    local entrance=interaction(floor,"VIPFrontCurtain_4")
    local function curtain(x)
        local e=interaction(floor,"VIPFrontCurtain_4")
        e.pos={X=397,Y=-2733,Z=125}
        return sources.by_room(player,{e},{X=x,Y=-2717,Z=83})[1]
    end
    local leave=curtain(-340)
    check(leave.stand.X==342 and leave.stand.Y==leave.pos.Y and leave.reach==25,
        "approach the curtain from inside the lounge to leave")
    check(not curtain(535).stand,"keep the approach to Enter from the pool")
    local remote=interaction("E4_8B_VIP_LD","door_1")
    entrance.joins={[floor]=true}
    remote.joins={E4_8B_VIP_LD=true}
    local way={kind="goal",id="way:test"}
    local kept=rooms.filter({entrance,remote,way,party[3]},floor,{X=488,Y=-2717})
    check(#kept==3 and kept[1]==entrance and kept[2]==way and kept[3]==party[3],
        "party preserves door joins, route goals and entry order")
    check(#rooms.filter(party,floor)==1, "an unknown party position cannot guess a section")
    sources.toggle_room_filter()
    check(sources.by_room(player,party,{X=488,Y=-2717,Z=8})==party, "F4 exposes the full party")
    local bathroom=interaction(floor,"MenToiletsDoor_1")
    bathroom.pos={X=663,Y=-2338,Z=108}
    local poster=interaction("E4_8B_Pool_LD","VortexClubLogo_3")
    poster.pos={X=0,Y=0,Z=0}
    local origin={kind="goal",id="way:test",pos=poster.pos}
    local live=sources.by_room(player,{bathroom,poster,origin},{X=802,Y=-2210,Z=90})
    check(#live==2 and live[1]==bathroom and live[2]==origin,
        "unloaded interactions cannot appear among the restroom objects even with F4")
    check(bathroom.stand.Y > bathroom.pos.Y and looks.describe(bathroom,player),
        "approach the door from the men's room with its original description")
    local look={X=568,Y=-1867,Z=14}
    local exit={X=bathroom.stand.X,Y=bathroom.stand.Y,Z=14}
    local back=rooms.restroom_path(look,exit)
    local out=rooms.restroom_path(exit,look)
    check(bathroom.party_restroom and exit.Y<=-2270 and #back==3 and back[3]==exit
        and back[1].X>=1150 and back[2].X>=1150 and back[1].Y>-1950 and back[2].Y<-2140,
        "walk from the Look door around both partition corners to the Open prompt")
    check(#out==3 and out[3]==look and out[1].Y==back[2].Y and out[2].Y==back[1].Y,
        "reverse the restroom turns on the way to the Look door")
    check(not rooms.restroom_path({X=1118,Y=-2207},exit)
        and not rooms.restroom_path(look,{X=655,Y=-2400}),
        "keep direct paths from Justin and exclude the deck")
    check(#rooms.restroom_path({X=1150,Y=-2050,Z=14},exit)==2,
        "starting in the aisle only needs the remaining turn")
    poster.pos={X=1900,Y=-2680,Z=26}
    live=sources.by_room(player,{bathroom,poster},{X=803,Y=-2520,Z=90})
    check(#live==2 and not bathroom.party_restroom and bathroom.stand.Y < bathroom.pos.Y and poster.sublevel=="E4_8B_Pool_LD",
        "return to the deck restores loaded pool objects and the outside approach")
    sources.toggle_room_filter()

    -- The two adjacent stand points face the steel door from the corridor.
    world_name, floor="E4_6A","E4_6A_Corridor_LD"
    local farm, studio="E4_6A_OldFarm_LD","E4_6A_DarkRoom_LD"
    local function yard_bird(x,y,away,here)
        local e=interaction(farm,"Bird01_1")
        e.pos={X=x,Y=y,Z=416}
        states.E4_6A_OldFarm_BirdFailPhoto=away
        return sources.by_room(player,{e},here or {X=-220,Y=-996,Z=384})[1]
    end
    for _=1,2 do
        local bird=yard_bird(-346,-1137,false)
        check(bird.kind=="interaction" and looks.describe(bird,player):find("yellow"), "the bird is perched")
        check(not yard_bird(80,-2543,false), "the moving bird is out of reach")
        local post=yard_bird(2008,-6220,true)
        check(post.kind=="goal" and post.label=="goal_e4_perch" and not post.actor
            and post.stand.X==-361 and post.stand.Y==-1063 and post.pos.Z==416, "the empty post stays in the yard")
        check(looks.describe(post,player):find("flown away"), "Home describes the post after flight")
        local inside=yard_bird(2008,-6220,true,{X=-180,Y=330,Z=380})
        check((inside~=nil)==not sources.ROOM_FILTER, "the post belongs to the yard in room mode")
        check(not yard_bird(657,-4445,nil), "unreadable fact cannot move the scanner out of the yard")
        check(yard_bird(-346,-1137,false).kind=="interaction", "rewind restores the real actor")
        sources.toggle_room_filter()
    end
    do
        local function after_motor(x,y,z,above)
            states.E4_6A_OldFarm_MaxOn2ndFloor=above
            sources.by_room(player,{},{X=x,Y=y,Z=z})
            return rooms.setting_room(sources)
        end
        check(after_motor(7,260,851,true)=="E4_6A_BarnLoft","normal return from the motor")
        local key=after_motor(6,260,377,true)
        check(key=="E4_6A_BarnBelowLoft" and settings[key]:find("hay bale")
            and sources.area=="barn_inside","Max is under the loft with the upper floor flag")
        check(after_motor(-78,117,620,true)=="E4_6A_BarnPlatform","the first jump leaves the loft")
        check(after_motor(-210,124,377,true)=="E4_6A_BarnInside","no warning elsewhere on the floor")
        check(after_motor(7,260,377,true)==key,"both observed positions give the same warning")
        check(after_motor(7,260,377,false)=="E4_6A_BarnInside","the ground flag agrees with the location")
        check(after_motor(7,260,377,nil)=="E4_6A_BarnInside","an unknown floor flag cannot imply a fault")
    end
    local hook=interaction(farm,"Hook01_3")
    local remote=interaction(farm,"Hook01B_4")
    hook.pos,hook.stand={X=-170,Y=750,Z=418},{X=-226,Y=737,Z=308}
    remote.pos,remote.stand=hook.pos,hook.stand
    local loft=sources.by_room(player,{hook,remote},{X=-170,Y=432,Z=849})
    check(#loft==2 and loft[1]==remote and loft[2].id=="barn_down_platform",
        "the loft can reach the lower hook through Chloe")
    check(remote.stand.Z==766 and remote.pos.Z==418 and looks.describe(remote,player):find("From the loft"),
        "walk on the loft but face the lower hook")
    local below=sources.by_room(player,{hook,remote},{X=-226,Y=737,Z=390})
    check(#below==1 and below[1]==hook and hook.stand.Z==308,"preserve the downstairs action")
    local fallen=interaction(farm,"OldMotor4_1")
    fallen.pos={X=-136,Y=566,Z=332}
    fallen.stand={X=-276,Y=507,Z=308}
    sources.by_room(player,{fallen},{X=-246,Y=151,Z=377})
    check(fallen.stand.X==-194 and fallen.stand.Y==566 and fallen.stand.Z==304,
        "approach the fallen motor from the floor")
    fallen.pos={X=-102,Y=465,Z=450}
    sources.by_room(player,{fallen},{X=-246,Y=151,Z=377})
    check(fallen.stand.X==-160 and fallen.stand.Y==465 and fallen.stand.Z==304,
        "the hanging motor has a different approach but the same Look")
    local keypad=interaction(farm,"PicklockReinforcedDoor_5")
    local door=interaction(studio,"ReinforcedDoor_2")
    local entries={keypad,door,interaction(farm,"Owl_1"),interaction(studio,"Tripod_36")}
    for _, x in ipairs({-71,34}) do
        local visible=sources.by_room(player,entries,{X=x,Y=-438,Z=17})
        check(#visible==2 and visible[1]==keypad and visible[2]==door, "corridor door and keypad only")
        check(sources.room==floor and not sources.area, "corridor route stays underground")
    end
    check(looks.describe(keypad,player):find("worn") and looks.describe(door,player), "both entrance descriptions")
    check(#rooms.filter({entries[3],entries[4]},floor)==0, "missing or gated entrances stay absent")
    check(#rooms.filter(entries,"E3_2A_Corridor_LD")==0, "no alias for another episode")
    sources.toggle_room_filter()
    check(sources.by_room(player,entries,{X=-71,Y=-438,Z=17})==entries, "F4 restores original entries without duplicates")

    local function home(room, actor, moved_to)
        local entry = {sublevel=moved_to or room, description_room=moved_to and room,
            id="PersistentLevel.LiSInteractionActor_"..actor}
        return looks.describe(entry, player)
    end
    -- World suffixes do not follow the numbering in the picture viewer.
    local clues="E4_3C_ChloeRoom_LD"
    local right,left=home(clues,"Nathan_10"),home(clues,"Nathan_9")
    check(right:find("rightmost") and right:find("September 30") and right:find("October 1"),
        "final Nathan Clue05 spans midnight")
    check(left:find("upper left") and left:find("October 7"),"final Nathan Clue02 has four late texts")
    check(home(clues,"Frank_2"):find("all in black") and home(clues,"Frank_29"):find("two colors"),
        "only the upper right of those two ledger pages changes ink")
    local function motor()return home("E4_6A_OldFarm_LD","OldMotor4_1") end
    local function on_platform(actor) return home("E4_6A_OldFarm_LD",actor) end
    states.E4_6A_OldFarm_Hook02Attached = true
    check(on_platform("OldMotor_4"):find("hooked") and on_platform("OldMotor2_0"):find("still hooked"),
        "rope stays attached if Max jumps down and pulls the motor from below")
    check(motor():find("hangs from the rope") and not motor():find("floor"), "upper hook only")
    states.E4_6A_OldFarm_Hook02Attached = false
    check(not on_platform("OldMotor_4"):find("hooked") and not on_platform("OldMotor2_0"):find("hooked"),
        "rewind past the upper hook restores both unfastened views")
    check(motor():find("barn floor") and not motor():find("hangs"), "motor pushed with no rope")
    local bedroom="E4_2B_Garage_LD"
    local heights=home("E4_2A_ChloeRoom_LD","MesuringMarks_25")
    check(heights:find("3 MONTHS.*14 MONTHS.*25 MONTHS.*7%.6%.2000.*2%.1%.2001.*3%.24%.03.*3%.21%.04.*7%.11%.05.*12%.2%.05"),
        "all nine dates and ages on Home")
    check(settings.E4_3A_ChloeRoom_LD:find("DAD IS GONE"),"height chart after the timeline changes")
    check(home(bedroom,"Bathroom_22"):find("corkboard") and home(bedroom,"SickRoomDoor_4"):find("grinning white face"),
        "the warning sign and grinning face hang on different doors")
    check(home("E4_3A_ChloeRoom_LD","GunMagazine_28"):find("crossed%-out height marks"),"changed bedroom height chart")
    local intact=home("E4_3A_ChloeRoom_LD","SnowDoe_22")
    local broken=home("E4_3A_ChloeRoom_LD","BrokenSnowDoe_1")
    check(intact:find("inside a glass globe.*WRONG WAY") and broken:find("broken.*WRONG WAY"),
        "both versions of the snow doe are under the second sign")
    check(home("E4_3B_Garage_LD","GunRack02_2"):find("bare pegs"),"missing pistol leaves empty pegs")
    check(home("E4_3C_ChloeRoom_LD","Gun_1"):find("smaller box"),"gun rests outside the open carton")
    check(home("E4_5A_Corridor_LD","ToiletPaper_6"):find("Welcome 2 BLACKSMELL"),"Home includes the dorm graffiti")
    check(not home(studio,"CupBoard02_50"):find("KATE"), "no names on the closed cupboard")
    for _, file in ipairs({"KateFile_54","RachelFile_52"}) do
        local labels=home(studio,file)
        check(labels:find("DEANNA.*CAROL%-ANN.*KAYLA") and labels:find("TYRA.*KELLY.*RACHEL.*KATE.*VICTORIA"),
            "Home on either binder gives both rows of labels")
    end
    for _, actor in ipairs({"Projector_11","Computer_4"}) do
        local function screen()return home("E4_5A_NathanRoom_LD",actor) end
        states.E4_5A_NathanRoom_ComputerUsed=nil
        check(not screen():find("inbox"), "unknown projection keeps the object description")
        states.E4_5A_NathanRoom_ComputerUsed=true
        check(screen():find("inbox"), "Nathan's email stays on the screen after Use")
        states.E4_5A_NathanRoom_ComputerUsed=false
        check(screen():find("Black and white") and not screen():find("inbox"), "rewind restores the slideshow")
    end
    states.BirdSpot1 = true
    check(home("E4_3A_Corridor_LD","BlueBird_0","E4_3A_Bathroom_LD"):find("shower"), "moved bird")
    states.BirdSpot1, states.BirdSpot3 = false, true
    check(home("E4_3A_Corridor_LD","BlueBird_0"):find("landing"), "bird on the landing")
    local function permit()return home("E4_5B_CampusB_LD","PermitPanel_3") end
    check(permit()==nil, "unknown fund choice")
    states.E3_2A_Take_Money = true
    check(permit():find("Delayed"), "permit delayed")
    states.E3_2A_Take_Money, states.E3_2A_Dont_Take_Money = false, true
    check(permit():find("Oct 18 / Oct 25"), "permit dates")
    states.E4_4A_FrankDead = true
    local function chloe()return home("E4_3C_ChloeRoom_LD","CHChloe_1") end
    check(chloe():find("knees"), "Chloe after the shooting")
    states.E4_3C_ChloeCheeredUp = true
    check(chloe():find("desk"), "Chloe returns to the desk")
    states.E4_8B_AlyssaFallLoopON = true
    local function alyssa()return home("E4_8B_Pool_LD","CHAlyssa_2") end
    check(alyssa():find("legs in the water"), "Alyssa after falling")
    states.E4_8B_AlyssaFallLoopON, states.E4_8B_AlyssaWarnedLoopON = false, true
    check(alyssa():find("dances"), "Alyssa after a warning")
    states.E4_8B_AlyssaWarnedLoopON = false
    check(alyssa():find("Behind her") and alyssa():find("pool noodles"), "Alyssa before the accident")

    local heard, repeat_last = {}, nil
    local poll = looks.new(function()return quiet end)
    local function tick(busy,movie)
        poll(player, true, function(line,interrupt,again)
            assert(interrupt==false)
            heard[#heard+1], repeat_last = line, again
        end, busy, movie)
    end
    world_name = "E4_2D"
    local drawer = "E4_2D_Garage_E4Drawer03_Interact01_Triggered"
    states[drawer] = false
    tick()
    check(home("E4_2D_Garage_LD","E4Drawer03_4"):find("black cabinet"), "closed drawer")
    quiet, states[drawer] = false, true
    tick()
    quiet = true
    tick(true)
    check(#heard==0, "Max or timed narration holds the action")
    tick()
    check(#heard==1 and heard[1]:find("DVD"), "the search reveals the disc")
    repeat_last()
    states[drawer] = false
    tick()
    check(#heard==1, "rewind discards the repeated search")
    world_name = "E4_3B"
    states.E4_3B_Garage_Plank_Interact01_Triggered, states.E4_3B_Garage_PlankMoved = false, false
    tick()
    states.E4_3B_Garage_Plank_Interact01_Triggered, states.E4_3B_Garage_PlankMoved = true, true
    tick()
    check(#heard==2 and heard[2]:find("aside"), "uncover the nest")
    repeat_last()
    states.E4_3B_Garage_PlankMoved = false
    tick()
    check(#heard==2 and home("E4_3B_Garage_LD","Nest_6"):find("partly hides"), "covered nest after rewind")
    for i = 1, 3 do
        local take = "E4_3B_Garage_Locker02_Take0"..i.."_Triggered"
        states[take] = false
        tick()
        states[take] = true
        tick()
        check(#heard==2, "keypad or timed shot owns locker route "..i)
    end
    states.E4_3B_Garage_WilliamStuff_Look01_Triggered=false
    tick()
    tick(true,true)
    states.E4_3B_Garage_WilliamStuff_Look01_Triggered=true
    tick()
    check(#heard==2, "no fresh object after the driveway film")
    world_name = "E4_5A"
    local slate = "E4_5A_Corridor_WarrenSlateChanged"
    states[slate] = false
    tick()
    check(home("E4_5A_Corridor_LD","Door109Slate_22"):find("Stephen Hawking"), "original slate")
    quiet, states[slate] = false, true
    tick()
    quiet = true
    tick()
    tick()
    check(#heard==3 and heard[3]:find("copper and tellurium"), "writing read just once after Max")

    -- The sitting pose is a new event after the fall, even if background
    -- voices have occupied the entire timed sequence. A rewind can undo it.
    world_name = "E4_8B"
    states.E4_8B_AlyssaWarnedLoopON = false
    tick()
    quiet, states.E4_8B_AlyssaFallLoopON = false, true
    tick()
    states.E4_8B_AlyssaFallLoopON = false
    tick()
    quiet, states.E4_8B_AlyssaWarnedLoopON = true, true
    tick()
    check(#heard==3 and alyssa():find("dances"), "warning cancels the wet pose after rewind")
    states.E4_8B_AlyssaWarnedLoopON, states.E4_8B_AlyssaFallLoopON = false, true
    tick(true)
    quiet=false
    tick()
    check(#heard==3, "wait through the shot and Max's thought")
    quiet=true
    tick()
    tick()
    check(#heard==4 and heard[4]:find("pool noodle") and heard[4]:find("legs in the water"),
        "read the cause and aftermath once in the next gap")

    local hifi = "E4_3C_ChloeRoom_HiFi_Interact01_Triggered"
    world_name, states[hifi], states.E4_3A_MusicOn = "E4_3A", false, false
    tick()
    states.E4_3A_MusicOn = true
    tick()
    check(#heard==4, "the opening music is automatic while Max sits on the bed")
    states[hifi] = true
    tick()
    check(#heard==5 and heard[5]:find("switches on"), "direct use of the stereo in 3A")
    world_name = "E4_3C"
    tick()
    states[hifi] = false
    tick()
    states[hifi] = true
    tick()
    check(#heard==5, "the artist menu describes the stereo in 3C")
    check(looks.describe(interaction("E4_3C_ChloeRoom_LD","HIFI_0"),player):find("red display"),
        "Home describes the stereo before Play")

    local function reveal(room, actor, fact, word)
        local entry=interaction(room,actor)
        world_name,quiet,states[fact]=room:sub(1,5),false,false
        local update,request=looks.new(function()return quiet end)
        local count,home_count=0,0
        local function read(line)
            count=count+1
            check(line:find(word), "new description after Home "..fact)
        end
        update(player,true,read)
        request(entry,player,function()home_count=home_count+1 end)
        states[fact]=true
        update(player,true,read)
        quiet=true
        update(player,true,read)
        update(player,true,read)
        check(count==1 and home_count==0, "queued Home yields to a new visible action "..fact)
    end
    reveal("E4_2D_Garage_LD","E4Drawer03_4",drawer,"DVD")
    reveal("E4_5A_Corridor_LD","Door109Slate_22",slate,"tellurium")
    reveal("E4_8B_Pool_LD","CHAlyssa_2","E4_8B_AlyssaFallLoopON","pool noodle")

    -- An automatic Look can give a shorter version of the same sign.
    -- Keep Home's detailed description and its position/direction readout.
    for _,sample in ipairs({
        {"E4_4A_Beach_LD","WildLifeSign_6","E4_4A_Beach_WildLifeSign_Look01_Triggered"},
        {"E4_4A_Beach_LD","NoSwimmingSign_13","E4_4A_Beach_NoSwimmingSign_Look01_Triggered"},
        {"E4_5A_Corridor_LD","ToiletPaper_6","E4_5A_Corridor_ToiletPaper_Look01_Triggered"},
        {"E4_2A_ChloeRoom_LD","MesuringMarks_25","E4_2A_ChloeRoom_MesuringMarks_Look01_Triggered"},
        {"E4_5B_CampusB_LD","PermitPanel_3","E4_5B_CampusB_PermitPanel_Look01_Triggered"},
    }) do
        local entry,fact=interaction(sample[1],sample[2]), sample[3]
        world_name,quiet,states[fact]=sample[1]:sub(1,5),false,false
        local update,request=looks.new(function() return quiet end)
        local home_count=0
        local function unwanted() error("duplicate Look "..fact) end
        update(player,true,unwanted)
        request(entry,player,function(id)
            check(id==entry.id, "same object "..fact)
            home_count=home_count+1
        end)
        states[fact]=true
        update(player,true,unwanted)
        quiet=true
        update(player,true,unwanted)
        update(player,true,unwanted)
        check(home_count==1, "full Home survives Look "..fact)
    end

    -- world_looks.lua already exercises the fixed rows and their aliases.
    -- Exercise every changing row through the same shared reader, including
    -- Search, Take and Open actions whose captions differ from Home.
    player.IsFactActive = function(_,name)return states[name]==true end
    catalogue.register(function(room, actor, entry)
        states = {E3_2A_Dont_Take_Money=true, BirdSpot1=true}
        if room=="E4_4A_Beach_LD" then
            states.E4_4A_Beach_PompidouDead,states.E4_4A_FrankDead=true,true
        end
        world_name = room:match("^(E4_%d+%u)_")
        local selected = {sublevel=room,id="PersistentLevel."..actor}
        local description = looks.describe(selected, player)
        check(type(description)=="string" and description:find("%a"), "Home for "..room.."."..actor)
        for _, fact in ipairs(entry.facts) do
            poll = looks.new(function()return true end)
            heard, states[fact] = {}, true
            tick()
            check(#heard==0, "save already contains "..fact)
            states[fact] = false
            tick()
            local moving = fact:find("Interact01",1,true)~=nil
            states.E4_2A_Bathroom_LightsON, states.E4_3A_Bathroom_LightsON = moving, moving
            states.E4_3A_Corridor_WindowOpen, states.E4_3B_Garage_PlankMoved = moving, moving
            states[fact] = true
            tick()
            tick()
            check(#heard==1 and heard[1]:find("%a"), "one automatic line for "..fact)
        end
    end)
end)
FName,FindAllOf,EObjectFlags = original,original_find,original_flags
assert(ok, failure)
-- The same Dana cue remained registered from the corridor all the way
-- into 111. Max's slate remark played alongside both offscreen sequences.
local find=FindAllOf
local success,err=pcall(function()
    local function valid()return true end
    local function voice(name,live)
        return {
            GetFName=function()return {ToString=function()return name end} end,
            IsValid=valid, bPlayFinished=false,
            AudioComponent={IsValid=function()return live end},
        }
    end
    local playback=require("dialogue.playback")
    local function quiet()return playback.quiet(nil,"E4_5A")end
    local dana="Cue_E4_5A_Corridor_DanaTrevor_IGE_Dana_030_C_2147461453"
    local logan="Cue_E4_5A_Corridor_Logan_IGE_Logan_070_C_2147460556"
    local max="Act_E4_5A_Corridor_NathanSlate_Look01_Max_010_C_2147461284"
    local cues={voice(dana,false),voice(logan,false),voice(max,true)}
    local widget={IsValid=valid,bIsShowSubtitle=false}
    local iterating=false
    local env={IsValid=valid,RegisteredDNECues={ForEach=function(_,fn)
        iterating=true
        for i,cue in ipairs(cues) do fn(i,{get=function()return cue end}) end
        iterating=false
    end}}
    local first_name=cues[1].GetFName
    cues[1].GetFName=function()
        assert(not iterating,"no nested lookup during a live array walk")
        return first_name()
    end
    FindAllOf=function(name)return name=="AudioEnvironment" and {env} or {widget} end
    check(quiet()==false,"Max's remark still blocks the slate")
    cues[3].bPlayFinished=true
    check(quiet()==true,"dorm background registrations do not strand room and Look requests")
    local read_name=cues[1].GetFName
    cues[1].GetFName=function()error("unexpected object lookup")end
    check(playback.quiet(nil,"E4_8B")==false and playback.quiet()==false,
        "non-dorm reads need no object names, even while a level changes")
    cues[1].IsValid=function()return false end
    check(quiet()==false,"an invalid dorm cue blocks the reader without a name lookup")
    cues[1].IsValid=function()return iterating end
    check(quiet()==false,"a cue invalidated after iteration still blocks speech")
    cues[1].IsValid,cues[1].GetFName=valid,read_name
    widget.bIsShowSubtitle=true
    check(quiet()==false,"the last subtitle still blocks speech")
    widget.bIsShowSubtitle=false
    cues[3]=voice(dana,true)
    check(quiet()==false,"a live audio component holds the description")
    cues[3].AudioComponent=nil
    check(quiet()~=true,"no component information cannot establish silence")
    for _,name in ipairs({max,dana:gsub("Dana_030","Max_030"),dana:gsub("E4_","E3_"),
            "Cue_E4_5A_Corridor_NathanBeaten_IGE_Nathan_010_C_2147461277"}) do
        cues[3]=voice(name,false)
        check(quiet()==false,"unrecognized dialogue protected "..name)
    end
end)
FindAllOf=find
assert(success,err)
return checks
