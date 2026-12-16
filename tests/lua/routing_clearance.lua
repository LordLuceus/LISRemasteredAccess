-- Boundary contract regression, not evidence that the game executed a trace.
package.path='src/?.lua;'..package.path
local saved={}
for _,n in ipairs({'nav.clearance','nav.offmesh','nav.doors','nav.route'}) do saved[n]=package.loaded[n];package.loaded[n]=nil end
local oldStatic=StaticFindObject
local count=0
local function check(v,label)count=count+1;assert(v,label)end
local function p(x,y,z)return {X=x,Y=y or 0,Z=z or 0}end
local function object(id)
    return {IsValid=function()return true end,GetAddress=function()return id end,
        GetFullName=function()return 'actor'..id end,IsA=function()return false end}
end
local pawn=object(1)
local capsule=object(2)
pawn.CapsuleComponent=capsule;pawn.CharacterMovement={MaxStepHeight=40}
capsule.GetScaledCapsuleRadius=function()return 30 end
capsule.GetScaledCapsuleHalfHeight=function()return 90 end
capsule.GetCollisionObjectType=function()return 2 end
local pawn_response=2
capsule.GetCollisionResponseToChannel=function()return pawn_response end
local component,actor=object(3),object(4)
component.GetCollisionObjectType=function()return 0 end
local component_response=2
component.GetCollisionResponseToChannel=function()return component_response end
local function hit(c,a,z,nz)
    return {get=function()return {Component={Get=function()return c end},Actor={Get=function()return a end},
        ImpactPoint=p(0,0,z or 0),ImpactNormal=p(0,0,nz or 1)}end}
end
local controller={}
local hits,throw,decode_error={},false,false
local allow_legacy_mask=false
local calls=0
local last_a,last_b
local lib={}
local function boundary(args,caps)
    calls=calls+1
    assert(#args==(caps and 14 or 12),'native argument count')
    assert(args[1]==controller,'world context')
    local offset=caps and 2 or 0
    if caps then assert(args[4]==30 and args[5]==70,'capsule dimensions') end
    local query=args[4+offset]
    if not allow_legacy_mask then assert(table.concat(query,',')=='0,1,2,3,4,5','object channels include Pawn')end
    assert(args[5+offset]==false,'simple collision')
    assert(#args[6+offset]==1 and args[6+offset][1]==pawn,'ignore own pawn')
    assert(args[7+offset]==0 and args[9+offset]==true,'draw and ignore self')
    assert(args[10+offset].R==1 and args[11+offset].G==1 and args[12+offset]==0,'trace colour/time')
    -- Table length includes trailing draw time; see exact reflected call layout.
    if throw then error('fake native failure') end
    last_a,last_b=args[2],args[3]
    local out=args[8+offset]
    -- Default object-query mapping skips the Visibility/Camera trace channels.
    -- Filter at the fake native boundary; feeding every hit regardless of the
    -- requested mask would conceal the actual omitted-Pawn regression.
    local object_channel={[0]=0,[1]=1,[2]=2,[3]=5,[4]=6,[5]=7}
    local wanted={};for _,q in ipairs(query)do wanted[object_channel[q]]=true end
    for _,h in ipairs(hits) do
        if wanted[h:get().Component:Get():GetCollisionObjectType()]then out[#out+1]=h end
    end
    if decode_error then out[1]={get=function()error('fake hit decode')end} end
    return #hits>0
end
-- There are 12 line arguments and 14 capsule arguments after self.
lib.LineTraceMultiForObjects=function(self,...)
    local args={...};assert(self==lib);assert(select('#',...)==12)
    return boundary(args,false)
end
lib.CapsuleTraceMultiForObjects=function(self,...)
    local args={...};assert(self==lib);assert(select('#',...)==14)
    return boundary(args,true)
end
StaticFindObject=function(path)assert(path=='/Script/Engine.Default__KismetSystemLibrary');return lib end
local C=require('nav.clearance')
local clear,reason=C.checked_segment(controller,pawn,p(10,20,5),p(110,40,9))
check(clear==true and reason==nil,'empty successful sweep clear')
check(last_a.X==10 and last_b.X==110 and last_b.Y==40,'actual segment endpoints')
check(last_a.Z==116 and math.abs(last_b.Z-120.1)<0.001,'step-raised capsule')
hits={hit(component,actor)}
clear,reason=C.checked_segment(controller,pawn,p(0),p(100))
check(clear==false and reason=='blocked:actor4','mutual blocking')
component_response=1
check(C.checked_segment(controller,pawn,p(0),p(100))==true,'overlap does not block')
component_response=2;pawn_response=0
check(C.checked_segment(controller,pawn,p(0),p(100))==true,'pawn must block too')
pawn_response=2
hits={hit(capsule,pawn)}
check(C.checked_segment(controller,pawn,p(0),p(100))==true,'own pawn excluded even in returned hits')
actor.IsA=function(_,class)assert(class=='/Script/Engine.StaticMeshActor');return true end
hits={hit(component,actor)}
check(#C.blockers(controller,pawn,p(0),p(100),true)==0,'Dana static survey exclusion')
check(C.checked_segment(controller,pawn,p(0),p(100))==false,'static actual segment still checked')
actor.IsA=function()return false end
check(#C.blockers(controller,pawn,p(0),p(100),true)==1,'movable doorway blocks survey')
-- Captured metadata, NOT a reconstruction of the door's exact contact shape:
-- routing-contact-probe-2026-12-12/pool/contact-analysis.json, nearby4.
local door_actor=object(6)
door_actor.GetFullName=function()return 'SkeletalMeshActorMAT /Game/Maps/Episode03/Sequence03/E3_3A_SwimPool_LD.E3_3A_SwimPool_LD:PersistentLevel.SkeletalMeshActorMAT_6'end
local door_component=object(7)
door_component.GetCollisionObjectType=function()return 2 end
door_component.GetCollisionResponseToChannel=function()return 2 end
hits={hit(door_component,door_actor)}
check(C.checked_segment(controller,pawn,p(-101.137,-1329.9995,2.0355),p(-151.137,-1329.9995,0))==false,
    'captured Pawn-category door is not omitted from segment queries')
check(#C.blockers(controller,pawn,p(0),p(100),true)==1,'Pawn-category door also blocks doorway survey')
local file=assert(io.open('src/nav/clearance.lua','r'));local source=file:read('*a');file:close()
local legacy=assert(load((source:gsub('local OBJECTS=%{0,1,2,3,4,5%}','local OBJECTS={0,1,3,4,5}',1)),
    'legacy-clearance-mask','t',_G))()
allow_legacy_mask=true
check(legacy.checked_segment(controller,pawn,p(0),p(100))==true,'old mask demonstrably misses that same supplied hit')
allow_legacy_mask=false
door_component.GetCollisionResponseToChannel=function()return 1 end
check(C.checked_segment(controller,pawn,p(0),p(100))==true,'nonblocking Pawn-category overlap stays passable')
hits={hit(capsule,pawn),hit(component,actor,0)}
check(C.ground(controller,pawn,0,0,150)==0,'including Pawn does not mistake Max for the floor')
hits={hit(component,actor,12)}
check(C.ground(controller,pawn,10,20,150)==12,'ground height')
check(last_a.Z==150 and last_b.Z==-350,'ground range')
hits={hit(component,actor,12,0.5)}
local z,why=C.ground(controller,pawn,10,20,150)
check(z==nil and why=='steep','steep floor')
hits={}
z,why=C.ground(controller,pawn,10,20,150)
check(z==nil and why=='noground','legitimate missing ground')
throw=true
clear,reason=C.checked_segment(controller,pawn,p(0),p(100))
check(clear==nil and reason:find('trace_unavailable:capsule:',1,true)==1,'native failure not clear')
check(reason:find('fake native failure',1,true)~=nil and C.last_error==reason,'persistent original error')
z,why=C.ground(controller,pawn,0,0,150)
check(z==nil and why:find('trace_unavailable:ground:',1,true)==1,'ground failure distinct from missing ground')
throw=false;decode_error=true
clear,reason=C.checked_segment(controller,pawn,p(0),p(100))
check(clear==nil and reason:find('fake hit decode',1,true)~=nil,'hit decode failure not clear')
decode_error=false
component.GetCollisionResponseToChannel=function()error('fake response failure')end
hits={hit(component,actor)}
clear,reason=C.checked_segment(controller,pawn,p(0),p(100))
check(clear==nil and reason:find('fake response failure',1,true)~=nil,'response failure not clear')
component.GetCollisionResponseToChannel=function()return 2 end
local O=require('nav.offmesh')
throw=true
check(O.sweep_blocker(controller,pawn,p(0),p(100))~=nil,'legacy sweep fail closed')
local planner=O.planner(controller,pawn,p(0),p(500),30)
check(planner:step(20)=='failed' and planner.reason=='trace_unavailable','planner distinguishes unavailable trace')
check(planner.trace_error and not planner.retried and not planner.closest_waypoints,'planner preserves error without retry or partial route')
z,why=O.ground_below(controller,pawn,p(0))
check(z==nil and why:find('trace_unavailable:',1,true)==1,'ground ring preserves error')
throw=false;hits={}
local line_call,capsule_call=lib.LineTraceMultiForObjects,lib.CapsuleTraceMultiForObjects
lib.LineTraceMultiForObjects=function(self,...)
    hits={hit(component,actor,0)}
    return line_call(self,...)
end
lib.CapsuleTraceMultiForObjects=function(self,...)
    local args={...}
    hits={}
    throw=args[2].X~=args[3].X or args[2].Y~=args[3].Y
    return capsule_call(self,...)
end
planner=O.planner(controller,pawn,p(0),p(500),30)
check(planner:step(20)=='failed' and planner.reason=='trace_unavailable','edge failure fails planner despite clear endpoint occupancy')
check(planner.trace_error:find('capsule:',1,true)~=nil,'edge failure source retained')
lib.LineTraceMultiForObjects=line_call;lib.CapsuleTraceMultiForObjects=capsule_call
throw=false;hits={}
package.loaded['nav.route']={project=function(_,q)return true,q end}
local D=require('nav.doors')
local x,y=D.pool_threshold(door_actor:GetFullName())
check(x==-128 and y==-1344,"fixed girls doorway despite rotating mesh")
check(D.pool_threshold(door_actor:GetFullName():gsub("_6$","_5"))==372,"boys doorway")
check(D.pool_threshold("Other:PersistentLevel.SkeletalMeshActorMAT_6")==nil,"other levels unchanged")
D.doorways=function()return {{centre=p(0),nx=1,ny=0,walls='test'}}end
local survey=D.survey(controller,pawn,function()end)
check(survey[1].state=='open','successful empty survey open')
throw=true
survey=D.survey(controller,pawn,function()end)
check(survey[1].state=='unknown' and survey[1].trace_error==D.last_trace_error,'failed survey unknown not open')
check(D.crosses_closed({p(-100),p(100)},survey),"unknown door cannot certify a shortcut")
-- Return to the hall after swimming. The girls' door clips the middle
-- of the opening while the boys' doorway has a separate blocking volume.
D.doorways=function()return {
    {pool_x=-128,centre={X=-128,Y=-1344,Z=0},nx=1,ny=0,walls="girls"},
    {pool_x=372,centre={X=372,Y=-1344,Z=0},nx=1,ny=0,walls="boys"},
}end
local original=C.checked_segment
local boys=0
C.checked_segment=function(_,_,a,b)
    if a.X>0 then boys=boys+1;return false,"blocked:BlockingVolume_30" end
    if a.Y==-1350 then return true end
    return false,"blocked:"..door_actor:GetFullName()
end
survey=D.survey(controller,pawn,function()end)
check(survey[1].state=="open" and survey[1].sides[1].Y==-1350,"alternate girls lane")
check(survey[2].state=="blocked" and boys==1,"solid volume stays blocked")
local path={{X=-150,Y=-1325,Z=10},{X=-115,Y=-1330,Z=10}}
check(not D.crosses_closed(path,survey),"allow the native hall path")
C.checked_segment=function()return false,"blocked:"..door_actor:GetFullName() end
check(D.crosses_closed(path,D.survey(controller,pawn,function()end)),"shut girls door still rejected")
C.checked_segment=function()return nil,"trace_unavailable" end
check(D.crosses_closed(path,D.survey(controller,pawn,function()end)),"unknown lane is not an opening")
C.checked_segment=original
check(calls>0,'native boundary exercised')
StaticFindObject=oldStatic
for n,v in pairs(saved) do package.loaded[n]=v end
for _,n in ipairs({'nav.clearance','nav.offmesh','nav.doors','nav.route'}) do if saved[n]==nil then package.loaded[n]=nil end end
print('routing_clearance: '..count..' checks passed')
return count
