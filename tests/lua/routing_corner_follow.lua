-- A clear polyline does not license cutting its corner within45cm.
local modules={'nav.offmesh','nav.follow','nav.clearance'}
local saved={};for _,n in ipairs(modules)do saved[n]=package.loaded[n]end
local old_loop,old_cancel=LoopInGameThreadWithDelay,CancelDelayedAction
local count=0
local function check(x)count=count+1;assert(x)end
local pos={X=70,Y=0,Z=0}
local clear=false
local direction,result
local pawn={IsValid=function()return true end,GetAddress=function()return 1 end,
    CapsuleComponent={K2_GetComponentLocation=function()return pos end,GetScaledCapsuleHalfHeight=function()return 0 end},
    AddMovementInput=function(_,d)direction=d end}
local c={IsValid=function()return true end,Pawn=pawn}
package.loaded['nav.follow']={ready=function()return true end}
package.loaded['nav.clearance']={checked_segment=function(_,_,from,to)
    check(from.X==pos.X and to.X==100 and to.Y==100)
    return clear,clear==nil and 'trace_unavailable:test' or 'blocked:test'
end}
package.loaded['nav.offmesh']=nil
LoopInGameThreadWithDelay=function()return 1 end;CancelDelayedAction=function()end
local o=require('nav.offmesh')
local function start()
    result=nil;direction=nil
    o.walk(c,pawn,{{X=100,Y=0,Z=0},{X=100,Y=100,Z=0}},function(r)result=r end)
end
start();o.tick()
check(o.active.i==1 and direction.X==1 and direction.Y==0)
clear=true;o.tick();check(o.active.i==2 and direction.Y>0)
o.cancel();clear=nil;start();o.tick();check(result=='observation_error' and not o.active and not direction)
clear=false;pos={X=100,Y=0,Z=0};start();o.tick();check(result=='stalled' and not direction)
local adapter=package.loaded['nav.clearance']
local checked=adapter.checked_segment
adapter.checked_segment=function()return true end
pos={X=100,Y=30,Z=0};direction=nil;result=nil
o.walk(c,pawn,{{X=100,Y=0,Z=0},{X=100,Y=30,Z=0}},function(r)result=r end)
o.tick();check(direction==nil and o.active~=nil)
o.tick();check(result=='arrived_test_region' and not o.active)
adapter.checked_segment=checked
-- Empty/invalid shortened routes must never be returned as found.
local old_grid=package.loaded['nav.grid']
package.loaded['nav.grid']={new=function()return {step=function()return 'found'end,
    waypoints=function()return nil,'blocked_segment'end}end}
package.loaded['nav.offmesh']=nil
local planner=require('nav.offmesh').planner(c,pawn,pos,{X=200,Y=0,Z=0},30)
check(planner:step(20)=='failed' and planner.reason=='blocked_segment' and not planner.waypoints)
package.loaded['nav.grid']=old_grid
-- A small coarse-grid pocket can be far from its goal. Free-centre geometry
-- below is synthetic, i.e. already incorporates the capsule's clearance.
local gap=true
local function floor(x,y)
    if x< -60 or x>1200 or math.abs(y)>60 then return nil end
    if x>=40 and x<=110 and (not gap or math.abs(y-35)>8) then return nil end
    return 0
end
package.loaded['nav.clearance']={ground=function(_,_,x,y)return floor(x,y)end,
    checked_segment=function(_,_,a,b)
        local n=math.max(1,math.ceil(math.sqrt((b.X-a.X)^2+(b.Y-a.Y)^2)/2))
        for i=0,n do if not floor(a.X+(b.X-a.X)*i/n,a.Y+(b.Y-a.Y)*i/n)then return false,'blocked:wall'end end
        return true
    end}
package.loaded['nav.offmesh']=nil
local function search()
    local q=require('nav.offmesh').planner(c,pawn,{X=0,Y=0,Z=0},{X=1000,Y=0,Z=0},30)
    for _=1,1000 do local state=q:step(20);if state~='running'then return state,q end end
    error('unbounded search')
end
local state,q=search()
check(state=='found' and q.retried and q.first.best_d>400 and q.first.samples<=256)
check(q.g.max_samples<10000 and q.waypoints and #q.waypoints>0)
gap=false;state,q=search();check(state=='failed' and q.retried and q.reason=='no_path')
-- A near miss in a large room should try the narrow passage before
-- exhausting the coarse grid. The alternate route still needs every sweep.
gap=true
floor=function(x,y)
    if x>=790 and x<=880 and math.abs(y-35)>8 then return nil end
    return 0
end
state,q=search()
check(state=="found" and q.g.cell==35 and q.first.state=="running")
check(q.first.samples<2000 and q.waypoints and #q.waypoints>=2)
gap=false
floor=function(x,y)
    if x>=790 or math.abs(y)>250 or x<0 then return nil end
    return 0
end
state,q=search()
check(state=="failed" and q.closest_d==math.min(q.first.best_d,q.g.best_d))
-- A blocked goal on open ground must not spend both sample budgets.
floor=function(x,y)
    if (x-1000)^2+y^2<=30^2 then return nil end
    return 0
end
state,q=search()
check(state=="failed" and q.retried and q.closest_waypoints)
check(q.g.samples+q.first.samples<1500,"exhausted a map for an occupied goal")
-- A route around a bend needs narrower spacing than the main grid.
floor=function(x,y)
    if x>=40 and x<=110 and math.abs(y-20)>4 then return nil end
    return 0
end
local function guided()
    local a,b={X=0,Y=0,Z=0},{X=500,Y=0,Z=0}
    local p=require("nav.offmesh").planner(c,pawn,a,b,30,nil,nil,{a,{X=60,Y=20,Z=0},b})
    for i=1,2000 do
        local st=p:step(20)
        if st~="running" then return st,p end
    end
    error("unbounded hint")
end
state,q=guided()
check(state=="found" and q.g.cell==20 and #q.waypoints>1)
floor=function(x,y)
    if x>=40 and x<=110 and y<150 then return nil end
    return 0
end
state,q=guided()
check(state=="found" and q.hint_samples and q.g.cell==50)
for _,n in ipairs(modules)do package.loaded[n]=saved[n]end
LoopInGameThreadWithDelay,CancelDelayedAction=old_loop,old_cancel
return count
