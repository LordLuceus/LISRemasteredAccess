-- Captured pool stall positions; geometry below is deliberately synthetic.
-- This tests dispatch/lifecycle, not native collision or live traversal.
local checks=0
local function check(ok,why)checks=checks+1;assert(ok,why)end
local names={'scanner.sources','nav.follow','nav.route','nav.doors','nav.offmesh','autowalk.autowalk'}
local saved={};for _,n in ipairs(names)do saved[n]=package.loaded[n]end
local old_loop,old_cancel=LoopInGameThreadWithDelay,CancelDelayedAction
local inside=dofile('src/nav/doors.lua').inside
local function run(o)
    o=o or {}
    local pos={X=104,Y=-1220,Z=2.035}
    local target=o.volume and {X=122.60132,Y=-763,Z=0} or {X=294,Y=-2003,Z=10}
    if o.inside then pos={X=184.168,Y=-745.449,Z=1.544}end
    local starts,plans,walks=0,0,0
    local callbacks,said={},{}
    local emit,done
    local follow={ready=function()return not o.paused end}
    function follow.start(_,_,goal,f)
        starts=starts+1;emit=f;follow.active=true;follow.goal=goal
    end
    function follow.stop(reason)follow.active=nil;emit('follow_end='..reason)end
    function follow.tick()
        if not follow.active then return end
        if o.bend then
            pos=({{X=1037,Y=-1509,Z=1},{X=1107,Y=-1563,Z=1},target})[starts]
            emit("follow_progress remaining="..({612,559,0})[starts])
            follow.stop(starts<3 and "stalled" or "arrived")
            return
        end
        if o.locker then
            pos=({{X=-888,Y=-1612,Z=1},{X=-814,Y=-1534,Z=1},{X=-679,Y=-1496,Z=1}})[starts]
            emit("follow_progress remaining="..({276,179,39})[starts])
            follow.stop("stalled")
            return
        end
        if o.progress and starts<=2 then
            pos=starts==1 and {X=487,Y=-2412,Z=0} or {X=172,Y=-2369,Z=0}
            emit("follow_progress remaining="..(starts==1 and "558" or "440"))
            follow.stop("stalled")
            return
        end
        if o.chain then
            pos=follow.goal
            follow.stop(o.result or 'arrived')
            return
        end
        if not o.stationary then
            pos={X=starts==1 and -102.464 or -101.127,Y=starts==1 and -1412.458 or -1360,Z=2.035}
        end
        emit('follow_progress remaining='..(o.near and '35' or '754.659'))
        follow.stop(o.result or 'stalled')
    end
    local pawn={IsValid=function()return true end,GetAddress=function()return 1 end,
        K2_GetActorLocation=function()return pos end,
        CapsuleComponent={K2_GetComponentLocation=function()return pos end,GetScaledCapsuleHalfHeight=function()return 0 end}}
    local controller={IsValid=function()return true end,Pawn=pawn}
    package.loaded['nav.follow']=follow
    package.loaded['nav.route']={project=function(_,p)return true,p end}
    package.loaded['nav.doors']={inside=inside,plan=function()return nil end,approach=function()return {pos,target},{}end}
    package.loaded['nav.offmesh']={
        planner=function(_,_,from,to,reach,_,accept)
            plans=plans+1
            check(from.X==pos.X and from.Y==pos.Y,'search starts at actual stopped feet')
            check(to.X==target.X and to.Y==target.Y,'selected goal is preserved')
            if o.volume then
                check(reach>95 and accept({X=184.168,Y=-745.449,Z=1.544}),'off-centre hall point is eligible')
                check(not accept({X=184.168,Y=-695,Z=1.544}),'outside region is not eligible')
            end
            return {g={samples=1,report=function()return {}end},waypoints={target},step=function()return o.grid_fail and 'failed' or 'found'end}
        end,
        walk=function(_,_,_,f,accept)walks=walks+1;done=f;check(not o.volume or type(accept)=='function','region reaches follower')end,
        cancel=function()if done then done('cancelled')end end}
    LoopInGameThreadWithDelay=function(_,f)callbacks[#callbacks+1]=f;return #callbacks end
    CancelDelayedAction=function(id)callbacks[id]=false end
    package.loaded['autowalk.autowalk']=nil
    local aw=require('autowalk.autowalk')
    aw.text=function(k)return k end;aw.say=function(k)said[#said+1]=k end
    aw.in_reach=function()return o.reached==true end
    local entry={name='Control Cabinet',kind='interaction',stand=target,pos=target,actor={}}
    if o.volume then entry={name='Way to the hall',kind='goal',stand=target,
        pos={X=target.X,Y=target.Y,Z=101.5},extent={X=76.00696,Y=57,Z=101.5}}end
    if o.bend then
        pos={X=432,Y=-1341,Z=1}
        target.X,target.Y=1065,-2120
        entry.sublevel=require("scanner.blackwell").pool
    end
    if o.locker then
        pos={X=-875,Y=-1648,Z=1}
        target.X,target.Y=-641,-1488
        entry.sublevel=require("scanner.blackwell").pool
    end
    if o.chain then
        local b=require("scanner.blackwell")
        package.loaded["scanner.sources"]={standing_room=function()return b.pool end}
        pos=o.progress and {X=570,Y=-2397,Z=0} or {X=436,Y=-2405,Z=0}
        entry.sublevel=b.pool
        if not o.progress then target.X,target.Y=719,-968 end
        b.distances({entry},b.pool,"deck",pos,function()return false end)
    end
    if o.via then entry.way_via={target}end
    if o.guide then entry.kind='guide' end
    local started=aw.start(controller,entry)
    if o.inside then
        check(not started and starts==0 and plans==0,'already in region needs no walk')
        return {said=table.concat(said,',')}
    end
    check(started,'native walk starts first')
    if o.native_reach then o.reached=true end
    for _=1,5 do aw.tick()end
    if o.cancel then aw.cancel()end
    if o.replace_pawn then controller.Pawn={IsValid=function()return true end,GetAddress=function()return 2 end}end
    if o.pause_search then o.paused=true end
    for _,f in ipairs(callbacks)do if f then f()end end
    if done then
        if o.volume and o.arrive and not o.outside then pos={X=184.168,Y=-745.449,Z=1.544}end
        done(o.arrive and 'arrived_test_region' or 'stalled',754)
    end
    for _=1,3 do aw.tick()end
    return {starts=starts,plans=plans,walks=walks,said=table.concat(said,','),active=aw.active}
end
local ok,why=pcall(function()
    local r=run();check(r.starts==2 and r.plans==1 and r.walks==1 and not r.active,'one native retry then one grid; grid stall terminal')
    r=run{chain=true}
    check(r.starts==3 and not r.active and r.said=="walk_start,walk_arrived","one request through showers and locker room")
    r=run{bend=true}
    check(r.starts==3 and r.plans==0 and not r.active,"53 cm of progress at boys shower bend")
    r=run{locker=true}
    check(r.starts==3 and r.plans==0 and not r.active,"locker corner retries")
    r=run{chain=true,progress=true}
    check(r.starts==4 and not r.active and r.plans==0,"progress past consecutive pool corners")
    r=run{chain=true,result="cancelled"}
    check(r.starts==1 and not r.active and not r.said:find("walk_arrived"),"cancel discards later rooms")
    r=run{stationary=true};check(r.starts==1 and r.plans==1,'no-progress native stall goes directly to recovery')
    r=run{near=true};check(r.plans==0 and r.said:find('walk_arrived',1,true),'near-point existing acceptance retained')
    r=run{native_reach=true};check(r.plans==0 and r.said:find('walk_arrived',1,true),'native interaction reach retained')
    r=run{grid_fail=true};check(r.plans==1 and r.walks==0 and not r.active,'failed search remains bounded')
    for _,kind in ipairs({'cancelled','paused','cinematic_movement_track','timeout'})do
        r=run{result=kind};check(r.plans==0,'non-stall does not invoke fallback: '..kind)
    end
    for _,o in ipairs({{via=true},{guide=true},{cancel=true},{replace_pawn=true},{pause_search=true}})do
        r=run(o);check(r.walks==0,'constraints and lifecycle stop grid movement')
    end
    r=run{arrive=true};check(r.said:find('walk_arrived',1,true),'grid success reports arrival')
    r=run{volume=true,arrive=true};check(r.said:find('walk_arrived',1,true),'off-centre region arrival accepted')
    r=run{volume=true,arrive=true,outside=true};check(not r.said:find('walk_arrived',1,true),'outside region cannot claim arrival')
    r=run{volume=true,inside=true};check(r.said:find('walk_in_reach',1,true),'already inside region stays put')
end)
for _,n in ipairs(names)do package.loaded[n]=saved[n]end
LoopInGameThreadWithDelay,CancelDelayedAction=old_loop,old_cancel
assert(ok,why)
return checks
