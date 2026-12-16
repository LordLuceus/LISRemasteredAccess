-- Walking where the level has no navigation mesh (game side of nav/grid.lua).
-- Proven in a test session (Dormitories, 27 Oct): a downward line trace that
-- keeps only surfaces which physically block Max finds the real ground; a
-- Max-sized capsule (bottom raised by her step height) finds obstacles; and
-- movement input given every frame walks her at normal pace.
--
-- plan(): searches our own grid, a bounded number of cells per call, and
-- returns waypoints. walk(): steers through them every frame, stopping on
-- arrival, when the player moves, when the game takes control (same checks as
-- the navmesh follower), when Max stops making progress, or on a time limit.
local M={}
local grid=require("nav.grid")
local follow=require("nav.follow")
local function valid(o)local ok,r=pcall(function()return o~=nil and o:IsValid()end);return ok and r==true end
local clearance=require("nav.clearance")
M.checked_segment=clearance.checked_segment
M.log=function(_)end
M.moving=function()return false end

local ground=clearance.ground
-- Ground under a point that may be inside an object (a person, a bench):
-- checks the point itself and a ring 60-120 cm around it, returning the most
-- common ground height near the point's own base, or nil.
function M.ground_below(controller,pawn,p)
    local found={}
    for _,r in ipairs({0,60,120}) do
        for k=0,(r==0 and 0 or 7) do
            local a=k*math.pi/4
            local z,why=ground(controller,pawn,p.X+math.cos(a)*r,p.Y+math.sin(a)*r,p.Z+50)
            if why and why:find("trace_unavailable:",1,true)==1 then return nil,why end
            if z and z<=p.Z+20 then found[#found+1]=z end
        end
        if #found>=3 then break end
    end
    if #found==0 then return nil end
    table.sort(found)
    return found[(#found+1)//2]
end
-- First blocking actor in Max's capsule moved from a to b (feet points), or nil.
local function sweep_blocker(controller,pawn,a,b)
    local clear,reason=clearance.checked_segment(controller,pawn,a,b)
    -- Legacy callers interpret nil as clear: unknown must remain non-nil.
    if clear~=true then return reason end
    return nil
end
M.sweep_blocker=sweep_blocker

-- Planner session for start (feet) -> target. Returns an object with :step().
-- reach: arrival radius (cm) - small for the game's own standing spot, larger
-- for an actor's centre, which is inside its own collision (a person).
-- Near a target, alternate the coarse search with a bounded 35 cm pass.
-- A narrow gap can fall between 50 cm cells depending on the starting point.
M.NEAR_MISS=400
-- A coarse grid can miss the only doorway out of a small starting pocket,
-- even when the destination is far away. Give that case a bounded finer pass
-- too; do not require the coarse search to have crossed the missing passage.
M.SMALL_FRONTIER=512
function M.native_hint(controller,pawn,start,target)
    local route=require("nav.route")
    local ok,a=route.project(controller,start)
    local projected,b=route.project(controller,target)
    if not ok or not projected then return end
    local complete,_,points=route.query(controller,pawn,"recovery",a,b,M.log)
    if complete and #points<=80 then return points end
end

-- A 50 cm lattice can miss the passage along a row of lockers. Search
-- a narrow strip at 20 cm spacing first when a native path just stalled.
-- Its bends guide the search only. Every step still needs ground and a
-- capsule sweep. A bad hint falls back to the unrestricted search.
local function guide(g,points)
    local remaining={}
    remaining[#points]=0
    for i=#points-1,1,-1 do
        local a,b=points[i],points[i+1]
        remaining[i]=remaining[i+1]+math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)
    end
    local function estimate(x,y)
        local best,cost=math.huge,math.huge
        for i=2,#points do
            local a,b=points[i-1],points[i]
            local d=grid.segment_distance(x,y,a,b)
            if d<best then
                best=d
                cost=remaining[i]+math.sqrt((x-b.X)^2+(y-b.Y)^2)+d*2
            end
        end
        return best,cost
    end
    function g:h(i,j)
        local _,cost=estimate(self:pos(i,j))
        return cost/self.cell
    end
    local sample=g.o.sample
    g.o.sample=function(x,y,z)
        if estimate(x,y)>100 then return nil,"outside_hint" end
        return sample(x,y,z)
    end
end

-- Optional accept(point) narrows arrival for ways and activation regions
-- at every resolution, including searches guided by a native path.
function M.planner(controller,pawn,start,target,reach,corridor,accept,hint)
    local trace_error
    local function remember(reason)
        if reason and reason:find("trace_unavailable:",1,true)==1 then
            trace_error=trace_error or reason
        end
    end
    local function edge(a,b)
        if trace_error then return nil,trace_error end
        local clear,reason=clearance.checked_segment(controller,pawn,a,b)
        remember(reason)
        return clear,reason
    end
    local sampler=function(x,y,zref)
        if trace_error then return nil,trace_error end
        local z,why=ground(controller,pawn,x,y,zref+150)
        remember(why)
        if not z then return nil,why end
        local clear,reason=edge({X=x,Y=y,Z=z},{X=x,Y=y,Z=z})
        if not clear then return nil,reason end
        return z
    end
    local function constrain(g)
        if accept then
            local is_goal=g.is_goal
            function g:is_goal(i,j,z)
                if not is_goal(self,i,j,z) then return false end
                local x,y=self:pos(i,j)
                return accept({X=x,Y=y,Z=z})==true
            end
        end
        return g
    end
    local function search(cell,limit)
        return constrain(grid.new(start,target,{sample=sampler,edge=edge,reach=reach,
            corridor=corridor,cell=cell,max_samples=limit,weight=1.15}))
    end
    local p={g=search(50,12000),controller=controller,pawn=pawn,retried=false,reports={}}
    if hint and #hint>=2 and not corridor then
        p.fallback=p.g
        p.g=search(20,1800)
        guide(p.g,hint)
    end
    -- A wall close to the destination can leave A* expanding the entire
    -- source room. Try a finer lattice while the coarse detour is still
    -- available. Neither resolution can starve the other or restart itself.
    function p:step(budget)
        local g=self.g
        local st=g:step(budget)
        if trace_error then
            self.reason="trace_unavailable";self.trace_error=trace_error
            return "failed"
        end
        if self.fallback then
            if st=="running" then return st end
            M.log("offmesh_hint result="..st.." samples="..g.samples)
            if st=="failed" then
                self.hint_samples=g.samples
                self.g,self.fallback=self.fallback,nil
                return "running"
            end
        end
        if not self.retried and st~="found" then
            local near=g.best_d<=M.NEAR_MISS
            local pocket=st=="failed" and g.reason=="no_path" and g.samples<=M.SMALL_FRONTIER
            if pocket or (near and (st=="failed" or g.samples>=600)) then
                self.retried=true
                local distance=math.sqrt((start.X-target.X)^2+(start.Y-target.Y)^2)
                local limit=math.min(10000,math.max(512,math.ceil(distance/35)*16))
                if near and st=="failed" and g.reason=="no_path" then limit=10000 end
                self.first=g
                self.g=search(35,limit)
                M.log(string.format("offmesh_plan retry closest=%.0f cell=35 limit=%d",g.best_d,limit))
                return "running"
            end
        end
        if st~="found" and self.first and self.first.state=="running" then
            self.g,self.first=self.first,g
            return "running"
        end
        if st=="found" then
            local why
            self.waypoints,why=g:waypoints(edge)
            if not self.waypoints then self.reason=why or "blocked_segment";st="failed" end
        elseif st=="failed" then
            if self.first and self.first.best_d<g.best_d then
                self.g,self.first=self.first,g
                g=self.g
            end
            if self.first then self.reports=self.first:report(100) end
            self.reason=g.reason
            local pts=g:closest_path()
            if pts and #pts>=2 then
                self.closest_waypoints=g:waypoints(edge,pts)
                self.closest_d=g.best_d
            end
        end
        if trace_error then
            self.reason="trace_unavailable";self.trace_error=trace_error
            self.waypoints=nil;self.closest_waypoints=nil
            return "failed"
        end
        return st
    end
    return p
end

-- Steering ------------------------------------------------------------------
M.active=nil
local function horizontal(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)end
local function feet(pawn)
    local c=pawn.CapsuleComponent;local p=c:K2_GetComponentLocation()
    return {X=p.X,Y=p.Y,Z=p.Z-c:GetScaledCapsuleHalfHeight()}
end
-- done(result, remaining_cm) when the walk ends; result as the navmesh
-- follower's: arrived_test_region, cancelled, stalled, timeout, or a hand-over
-- reason (cinematic_movement_track, input_ignored, paused).
-- accept, when supplied, keeps the final 30 cm tolerance from stopping on the
-- wrong side of a room boundary. Ordinary object walking has no extra condition.
function M.walk(controller,pawn,waypoints,done,accept,guard)
    if M.active then M.stop("busy") end
    local s={controller=controller,pawn=pawn,wps=waypoints,i=1,done=done,accept=accept,guard=guard,t0=os.clock()}
    local total=0;local prev=feet(pawn)
    for _,w in ipairs(waypoints) do total=total+horizontal(prev,w);prev=w end
    s.limit=math.max(15,math.min(120,total/100*2.5))
    s.last=feet(pawn);s.last_progress=os.clock();s.armed=not M.moving()
    M.active=s
    M.log(string.format("offmesh_walk start waypoints=%d length=%.0f limit=%.0f",#waypoints,total,s.limit))
    s.handle=LoopInGameThreadWithDelay(1,function()M.tick()end)
end
function M.stop(reason)
    local s=M.active
    if not s then return end
    M.active=nil
    pcall(function()CancelDelayedAction(s.handle)end)
    local remaining=-1
    pcall(function()remaining=horizontal(feet(s.pawn),s.wps[#s.wps])end)
    M.log(string.format("offmesh_walk end=%s waypoint=%d/%d remaining=%.0f secs=%.1f",reason,s.i,#s.wps,remaining,os.clock()-s.t0))
    if s.done then pcall(s.done,reason,remaining) end
end
function M.cancel()if M.active then M.stop("cancelled");return true end;return false end
function M.tick()
    local s=M.active
    if not s then return end
    local ok,err=pcall(function()
        if not (valid(s.pawn) and valid(s.controller) and valid(s.controller.Pawn) and s.controller.Pawn:GetAddress()==s.pawn:GetAddress()) then M.stop("ownership_changed");return end
        local ready,reason=follow.ready(s.controller,s.pawn)
        if not ready then M.stop(reason);return end
        local moving=M.moving()
        if not s.armed then s.armed=not moving elseif moving then M.stop("cancelled");return end
        local p=feet(s.pawn)
        local w=s.wps[s.i]
        local last=s.i==#s.wps
        local d=horizontal(p,w)
        -- At the point itself, stop even if the room read failed; the owner's
        -- final vote reports failure rather than steering with a zero divisor.
        if d<=(last and 30 or 45) and (not last or not s.accept or s.accept(p) or d<1) then
            if last then M.stop("arrived_test_region");return end
            -- Being 45 cm from a checked corner is not occupying that corner.
            -- Certify the shortcut from actual feet before turning early.
            local clear,why=clearance.checked_segment(s.controller,s.pawn,p,s.wps[s.i+1])
            if clear==nil then M.log("offmesh_walk clearance_error="..tostring(why));M.stop("observation_error");return end
            if clear then
                s.i=s.i+1;w=s.wps[s.i];d=horizontal(p,w)
            elseif d<1 then
                M.log("offmesh_walk blocked_segment="..tostring(why));M.stop("stalled");return
            end
        end
        -- Advancing can select a waypoint already under Max. Handle its
        -- arrival on the next tick, never send a NaN movement direction.
        if d<1 then return end
        local now=os.clock()
        if horizontal(p,s.last)>=5 then s.last=p;s.last_progress=now end
        if now-s.last_progress>=3 then M.stop("stalled");return end
        if now-s.t0>=s.limit then M.stop("timeout");return end
        if s.guard and not s.guard(p,w) then M.stop("blocked");return end
        s.pawn:AddMovementInput({X=(w.X-p.X)/d,Y=(w.Y-p.Y)/d,Z=0},1.0,false)
    end)
    if not ok then M.log("offmesh_walk error="..tostring(err));M.stop("observation_error") end
end
return M
