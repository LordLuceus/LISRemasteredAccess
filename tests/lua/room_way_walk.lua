-- Room ways reuse object routing; room membership, not object radius, is arrival.
package.path='src/?.lua;'..package.path
local n,failed=0,0
local function check(ok,label)n=n+1;if not ok then failed=failed+1;print('FAIL room way walk: '..label) end end
local modules={'autowalk.autowalk','nav.follow','nav.route','nav.doors','nav.offmesh','scanner.sources','nav.grid'}
local saved={};for _,k in ipairs(modules) do saved[k]=package.loaded[k];package.loaded[k]=nil end
local oldloop,oldcancel=LoopInGameThreadWithDelay,CancelDelayedAction
local x,near,projected,plan_calls,approach_calls=0,true,true,0,0
local emit,loop,done,accept,reach,planned_target,walk_accept
local follow={active=false,ready=function()return true end,tick=function()end}
follow.start=function(_,_,_,log)follow.active=true;emit=log end
follow.stop=function(result)follow.active=false;emit('follow_end='..result) end
package.loaded['nav.follow']=follow
package.loaded['nav.route']={project=function(_,p)return projected,p end}
package.loaded['nav.doors']={plan=function(_,_,_,goal)plan_calls=plan_calls+1;planned_target=goal;return nil end,
    approach=function(_,_,_,pts)approach_calls=approach_calls+1;return pts end}
local source={room='source',standing_room=function(_,p)assert(p.Z==100);return p.X>=500 and 'destination' or 'source' end}
package.loaded['scanner.sources']=source
local status='found'
local off={cancel=function()end,planner=function(_,_,_,target,r,_,a)
    reach,accept,planned_target=r,a,target
    return {g={samples=1},reason='no_path',waypoints={{X=800,Y=0,Z=0}},closest_waypoints={{X=400,Y=0,Z=0}},closest_d=100,
        step=function()return status end}
end,walk=function(_,_,_,cb,a)done=cb;walk_accept=a end}
package.loaded['nav.offmesh']=off
LoopInGameThreadWithDelay=function(_,cb)loop=cb;return 1 end
CancelDelayedAction=function()end
local pawn={K2_GetActorLocation=function()return {X=x,Y=0,Z=100} end,
    CapsuleComponent={K2_GetComponentLocation=function()return {X=x,Y=0,Z=100} end,GetScaledCapsuleHalfHeight=function()return 100 end}}
local controller={Pawn=pawn}
local obj={id='object',kind='interaction',name='Cup',actor={},pos={X=800,Y=0,Z=0},stand={X=800,Y=0,Z=0},zone=2000,sublevel='destination'}
local way={id='way:destination',name='Way to room',kind='goal',way_room='destination',way_from='source',way_via={{X=999,Y=0,Z=0}},way_avoid={},way_target=obj}
local aw=require('autowalk.autowalk')
local said={}
aw.text=function(k,p)return k..(p and p.name and ':'..p.name or '') end
aw.say=function(s)said[#said+1]=s end
aw.in_reach=function()return near end
local function last()return said[#said] or '' end
local function reset()aw.cancel_quiet();follow.active=false;x=0;near=false;said={};status='found';done=nil end
near=true
check(aw.start(controller,way),'reachable from source still starts')
local entry=aw.active and aw.active.entry
check(entry and entry~=obj and entry.kind=='interaction' and entry.id==way.id and entry.actor==obj.actor and entry.sublevel==obj.sublevel,'independent normal interaction with room identity')
check(entry and entry.stand~=obj.stand and entry.way_via==nil and entry.way_avoid==nil,'no custom route metadata, copied coordinates')
check(obj.id=='object' and obj.name=='Cup' and obj.way_room==nil,'underlying object unchanged')
check(plan_calls==1 and approach_calls==0 and planned_target.X==800,'same normal planner and target as object')
aw.tick();check(follow.active,'early in reach ignored in source')
x=600;aw.tick();check(not aw.active and last()=='walk_arrived:Way to room','early in reach accepted in destination')
reset();x=600;near=true
check(not aw.start(controller,way) and last()=='walk_in_reach:Way to room','already reachable in destination')
for _,result in ipairs({'arrived','arrived_test_region','stalled','input_ignored','paused','cinematic_movement_track'}) do
    reset();aw.start(controller,way);emit('follow_progress remaining=10');follow.stop(result);aw.tick()
    check(not last():find('walk_arrived',1,true),'native source rejects '..result)
end
reset();local vote=source.standing_room;source.standing_room=function()error('unavailable')end
aw.start(controller,way);follow.stop('arrived');aw.tick();check(last()=='walk_no_route:Way to room','failed room vote fails closed');source.standing_room=vote
reset();aw.start(controller,obj);check(aw.active.entry==obj,'ordinary object remains unchanged');near=true;aw.tick();check(last()=='walk_arrived:Cup','ordinary object reach unchanged')
reset();local legacy={id='old',name='Legacy way',kind='goal',way_room='destination',way_from='source',stand=obj.stand,way_via=way.way_via,way_avoid={}}
aw.start(controller,legacy);check(approach_calls>0,'no target retains legacy custom route')
projected=false
for _,result in ipairs({'arrived','stalled','input_ignored','paused','cancelled'}) do
    reset();aw.start(controller,way);loop()
    check(reach==1850 and type(accept)=='function','large radius kept with room predicate')
    check(walk_accept==accept,'final follower shares the planner room predicate')
    check(not accept({X=0,Y=0,Z=0}) and accept({X=600,Y=0,Z=0}),'predicate uses capsule-height room vote')
    done(result,10);check(not last():find('walk_arrived',1,true),'offmesh source rejects '..result)
end
reset();aw.start(controller,way);loop();x=600;done('arrived',0);check(last()=='walk_arrived:Way to room','offmesh destination arrives')
for _,result in ipairs({'arrived','stalled','input_ignored','cancelled'}) do
    reset();status='failed';aw.start(controller,way);loop();check(done~=nil,'closest fallback available');done(result,0)
    check(not last():find('arrived',1,true),'closest source does not claim arrival '..result)
end
reset();aw.start(controller,obj);loop();check(accept==nil and reach==1850,'ordinary offmesh object has no room predicate')
-- Exercise real offmesh predicate wiring on both grid resolutions without engine traces.
reset();package.loaded['nav.offmesh']=nil
local grids={}
package.loaded['nav.grid']={new=function(_,_,opts)
    local g={samples=0,reason='no_path',best_d=10,cell=opts.cell or 50,is_goal=function()return true end,
        pos=function(_,i,j)return i,j end,step=function()return 'failed' end,report=function()return {} end,closest_path=function()end}
    grids[#grids+1]=g;return g
end}
local real=require('nav.offmesh')
local p=real.planner(controller,pawn,{X=0,Y=0,Z=0},obj.stand,1850,nil,function(point)return point.X>=500 end)
check(not p.g:is_goal(0,0,0) and p.g:is_goal(600,0,0),'real planner narrows initial grid goal')
p:step(1)
check(p.retried and p.g.cell==35 and not p.g:is_goal(0,0,0) and p.g:is_goal(600,0,0),'retry preserves goal predicate')
local normal=real.planner(controller,pawn,{X=0,Y=0,Z=0},obj.stand,1850)
check(normal.g:is_goal(0,0,0),'ordinary real planner remains unrestricted')
-- Execute the real steering callback at several offsets where the ordinary
-- 30 cm radius reaches back across a room boundary.
pawn.IsValid=function()return true end;controller.IsValid=pawn.IsValid
pawn.GetAddress=function()return 1 end
local moves=0
pawn.AddMovementInput=function(_,v)check(v.X==v.X and v.Y==v.Y,'steering vector stays finite');moves=moves+1 end
real.moving=function()return false end
for _,offset in ipairs({1,10,25}) do
    x=490;local ended=nil;local before=moves
    real.walk(controller,pawn,{{X=500+offset,Y=0,Z=0}},function(result)ended=result end,function(q)return q.X>=500 end)
    loop()
    check(real.active and ended==nil and moves==before+1,'grid follower continues across boundary at offset '..offset)
    x=501;loop()
    check(not real.active and ended=='arrived_test_region','grid follower accepts off-centre arrival inside the room '..offset)
end
x=490;local ended=nil
real.walk(controller,pawn,{{X=510,Y=0,Z=0}},function(result)ended=result end)
loop();check(ended=='arrived_test_region','ordinary grid follower keeps its normal tolerance')
x=510;ended=nil
real.walk(controller,pawn,{{X=510,Y=0,Z=0}},function(result)ended=result end,function()return false end)
loop();check(ended=='arrived_test_region','unavailable room at exact goal terminates for owner validation, without division by zero')
for _,k in ipairs(modules) do package.loaded[k]=saved[k] end
LoopInGameThreadWithDelay,CancelDelayedAction=oldloop,oldcancel
print(string.format('room_way_walk: %d checks, %d failed',n,failed))
assert(failed==0,'room_way_walk failures')
return n
