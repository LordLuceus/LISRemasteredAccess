local B=require("scanner.blackwell")
local count=0
local function check(ok,msg)
    assert(ok,msg)
    count=count+1
end
local function at(x,y)return {X=x,Y=y,Z=10}end
local function text(k,p)return p and p.name or require("lang.en")[k] end
local function clear()return true end
local function closed()return false end
for _,case in ipairs({
    {112,-1049,"lobby"},{-641,-1488,"girls"},{979,-1483,"boys"},
    {-211,-1918,"girls_showers"},{459,-1888,"boys_showers"},
    {294,-1693,"controls"},{294,-2003,"controls"},{99,-2798,"deck"},
    {-82,-2265,"deck"},{524,-2263,"boys_showers"},{1144,-2468,"deck"},
    {1940,-1100,"deck"},{-826,-2243,"girls_showers"}
}) do
    local area=B.area(B.pool,at(case[1],case[2]))
    check(area==case[3],case[3])
    local ways=B.filter({},B.pool,area,clear,text)
    check(#ways>0,"stranded in "..area)
    for _,way in ipairs(ways) do
        check(way.label and B.area(B.pool,way.stand)==way.way_area,"wrong way endpoint")
        local back=false
        for _,rev in ipairs(B.filter({},B.pool,way.way_area,clear,text)) do
            if rev.way_area==area then back=true end
        end
        check(back,"missing return")
    end
end
local function object(room,x,y)
    return {kind="interaction",sublevel=room,pos=at(x,y)}
end
local lobby=object(B.pool,112,-1049)
local wall=object(B.pool,350,-1344)
wall.stand=at(470,-1344)
local list={lobby,wall,object(B.pool,-641,-1488),object(B.pool,294,-1693)}
local kept=B.filter(list,B.pool,"lobby",closed,text)
check(#kept==1 and kept[1]==lobby,"closed doors or cross-room leakage")
kept=B.filter(list,B.pool,"lobby",function(a)return a.X>0 end,text)
check(#kept==2 and kept[2].way_area=="boys","boys only")
check(#B.filter(list,B.pool,"lobby",function()end,text)==1,"unknown door clearance")
local office=object(B.office,-525,-1793)
local hat=object(B.office,-371,-2098)
local remote=object("E3_2A_Corridor_LD",100,500)
remote.is_door=true
local unlock=object("E3_2A_Corridor_LD",46,-2004)
unlock.is_door=true
check(B.filter({unlock,remote},B.office,"principal",closed,text)[1]==unlock,"keep corridor-owned unlock")
kept=B.filter({office,hat,remote},B.office,"principal",closed,text)
check(#kept==1 and kept[1]==office,"office while locked")
kept=B.filter({office,hat,remote},B.office,"reception",clear,text)
check(#kept==1 and kept[1]==hat,"reception")
check(B.area("E2_5A_PrinOffice_LD",at(0,0))==nil,"other episodes")
local board=object(B.pool,294,-1693)
local goggles=object(B.pool,540,-1675)
board.id,board.label="whiteboard","Whiteboard"
goggles.id,goggles.label="goggles","Goggles"
local all={board,goggles}
local calls=0
local player=at(469,-1699)
B.distances(all,B.pool,"boys",player,function(a) calls=calls+1;return a.X>0 end)
check(board.walk_distance>2000 and not goggles.walk_distance,"distance around the wall")
check(calls==2,"survey only once per door")
board.name=board.label
local chain=B.walk_chain(board)
check(chain.way_area=="boys_showers" and chain.blackwell_next.way_area=="deck","shower exit")
local last=chain.blackwell_next.blackwell_next
check(last.way_area=="controls" and last.blackwell_next.id==board.id,"finish at real target")
check(last.blackwell_next.pool_path==nil and board.pool_path and not board.blackwell_next,"no restart or scanner mutation")
local sorted=require("scanner.list").new():update(all,player)
check(sorted[1]==goggles and sorted[2].distance==board.walk_distance,"walking order")
B.distances(all,B.pool,"lobby",at(112,-1049),closed)
check(not board.walk_distance,"no stale route through closed doors")
-- After the swim only the girls' return door is available. The door
-- clips the centre trace while Max can fit beside it on the south side.
local leaf="blocked:E3_3A_SwimPool_LD:PersistentLevel.SkeletalMeshActorMAT_6"
local function after_swim(a,b)
    if a.X>0 then return false,"blocked:BlockingVolume_30" end
    if a.Y==-1350 and b.Y==a.Y and b.X-a.X==160 then return true end
    return false,leaf
end
local guard=require("scenes.pool_guard")
local hall={id="pool_hall_way",kind="goal",name="Way to the hall",
    pos=guard.ENTRANCE_VOLUME,stand=guard.ENTRANCE,extent=guard.ENTRANCE_EXTENT}
for _,case in ipairs({
    {-503,-2195,"girls,lobby"},{-883,-1649,"lobby"},{-169,-1297,"lobby"},
    {-361,-1507,"lobby"},{436,-2404,"girls_showers,girls,lobby"},
    {980,-1483,"boys_showers,deck,girls_showers,girls,lobby"}
}) do
    local entry=B.hall_route(hall,at(case[1],case[2]),after_swim)
    local step=B.walk_chain(entry)
    local areas={}
    while step.blackwell_next do
        areas[#areas+1]=step.way_area
        step=step.blackwell_next
    end
    check(table.concat(areas,",")==case[3],"wrong hall path "..case[3])
    check(step.id==hall.id and step.extent==hall.extent and not step.pool_path,"finish at Leave prompt")
end
check(not hall.pool_path and not hall.sublevel,"hall selection reusable")
check(B.hall_route(hall,at(0,-1100),after_swim)==hall,"already in lobby")
check(not B.hall_route(hall,at(-503,-2195),closed).pool_path,"no crossing through shut door")
check(not B.hall_route(hall,at(-503,-2195),function()return false,leaf end).pool_path,"solid leaf")
return count
