local office=require("scenes.principal_office")
local list=require("scanner.list").new()
local count=0
local function check(ok)
    assert(ok)
    count=count+1
end
local door={X=46,Y=-2004,Z=108}
local start={X=-223,Y=-2518,Z=0}
local function clear()return true end
local path,side=office.crossing(start,door,clear)
check(side=="inside" and #path==2)
check(path[1].X==65 and path[2].X==65 and path[1].Y<door.Y)
check(office.arrived(path[2],door,side))
check(not office.arrived(start,door,side))
check(not office.arrived({X=65,Y=-1950,Z=0},door,side))
check(not office.arrived({X=-100,Y=-1874,Z=0},door,side))
check(not office.arrived({X=65,Y=-1874,Z=100},door,side))
local back,outside=office.crossing(path[2],door,clear)
check(outside=="outside" and office.arrived(back[#back],door,outside))
check(not office.crossing(start,door,function()return false end))
check(not office.crossing(start,door,function()return nil end))
check(not office.crossing(door,door,clear))
local detour=office.crossing(start,door,function(a,b)
    return a~=start or b.X<0
end)
check(#detour==3 and detour[1].X<0)
local none,why=office.crossing(start,door,function(a,b)return a~=start end)
check(not none and why=="approach")
check(office.passage(door,function(a,b)return a.X==46 end)==46)
local entry={pos=path[2],priority=true,id="principal_door_other_side",label="Cross"}
local exit={pos=start,id="exit",label="Leave"}
list:update({exit,entry},start)
check(list:move(1)==entry)
entry.priority=false
check(list:update({entry,exit},start)[1]==exit)
check(list:current()==entry)
local chloe={pos=start,id="chloe",label="Chloe"}
list:update({chloe,exit,entry},start)
list.selected=chloe.id
entry.priority=true
list:update({chloe,exit,entry},start)
check(list:current()==chloe)
check(list:move(1)==entry)
list:update({chloe,exit,entry},start)
check(list:move(1)==chloe)
list:update({chloe,exit,entry},start)
check(list:move(1)==exit)
local blackwell=require("scanner.blackwell")
local function actor(name,room,pos)
    local e={id="PersistentLevel.LiSInteractionActor_"..name,sublevel=room or "E3_2A_Corridor_LD",pos=pos}
    blackwell.prepare(e)
    return e
end
for _,name in ipairs({"SciDoor01_2","SciDoor02_4","ArtDoor_5"}) do
    check(actor(name).reach==75)
    check(not actor(name,"E1_2A_Corridor_LD").reach)
end
check(actor("CHChloe_1",nil,{X=59,Y=-2056}).sublevel==blackwell.office)
check(actor("SugarPowder_4",nil,{X=-222,Y=-2138}).sublevel==blackwell.office)
check(actor("CHChloe_1",nil,{X=0,Y=-3200}).sublevel~=blackwell.office)
local art={X=345,Y=162}
check(blackwell.at_classroom_door({X=409,Y=153},art))
check(not blackwell.at_classroom_door({X=400,Y=115},art))
check(not blackwell.at_classroom_door({X=431,Y=162},art))
local selected={id="chloe",name="Chloe",reception_approach=true,kind="interaction"}
local stage=blackwell.walk_chain(selected)
check(stage.stand.X==0 and stage.stand.Y==-3160)
check(stage.blackwell_next.id=="chloe" and not stage.blackwell_next.reception_approach)
check(selected.reception_approach and not selected.blackwell_next)
local function floor()return 0 end
local function trapped(a,b)
    if a==start then return false,"blocked:E3_2A_Corridor_LD.PersistentLevel.SkeletalMeshActorMAT_17" end
    return true
end
local landing=office.recovery(start,door,trapped,floor)
check(landing and landing.Y<door.Y-120 and landing.X<start.X)
check(office.crossing(landing,door,trapped)~=nil)
check(not office.recovery(start,door,clear,floor))
check(not office.recovery(start,door,trapped,function()return nil end))
check(not office.recovery(start,door,trapped,function()return 88 end))
check(not office.recovery({X=0,Y=-2518,Z=0},door,trapped,floor))
check(not office.recovery(start,door,function(a,b)
    if a.Y<door.Y and b.Y>=door.Y then return false end
    return trapped(a,b)
end,floor))
check(not office.recovery(start,door,function(a,b)
    if a==b then return false end
    return trapped(a,b)
end,floor))
check(not office.recovery(start,door,function(a,b)
    if a==start then return false,"blocked:unrelated" end
    return true
end,floor))
local lock=actor("LockDoor_1",nil,door)
lock.label="Principal's office door"
local items={exit,entry,lock}
list.selected=entry.id
office.prioritize_unlock(items,"inside",true)
check(not lock.priority)
office.prioritize_unlock(items,"outside",false)
check(not lock.priority)
office.prioritize_unlock(items,"outside",true)
entry.priority=false
list:update(items,start)
check(list:move(1)==lock)
return count
