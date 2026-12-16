-- Doorway-aware route choice. Read-only queries plus a planned waypoint list.
-- Doorways come from wall meshes; passability from a step-aware capsule sweep
-- with mutual live collision responses. No collision, door or fact changes.
local M={}
local function valid(o)return o~=nil and o:IsValid() and not o:HasAnyFlags(EObjectFlags.RF_BeginDestroyed|EObjectFlags.RF_FinishDestroyed)end
local function name(o)return valid(o) and o:GetFullName() or "none" end
local function d2(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)end
local route=require("nav.route")

local function bounds(actor)
    local o,e={X=0,Y=0,Z=0},{X=0,Y=0,Z=0}
    local ok=pcall(function()actor:GetActorBounds(true,o,e,false)end)
    if not ok then ok=pcall(function()actor:GetActorBounds(true,o,e)end) end
    return ok,o,e
end
-- Pool leaves rotate into the wall when opened. Survey the passage at
-- its fixed closed position even when the mesh bounds have swung away.
function M.pool_threshold(full)
    if not full:find("E3_3A_SwimPool_LD:PersistentLevel.",1,true) then return nil end
    local actor=full:match("%.SkeletalMeshActorMAT_(%d+)$")
    if actor=="5" then return 372,-1344 end
    if actor=="6" then return -128,-1344 end
end
function M.doorways(emit)
    local raw={}
    local actors=FindAllOf("StaticMeshActor") or {}
    local seen,named,matched,bounded=0,0,0,0
    for _,a in ipairs(actors) do
        if valid(a) then
            seen=seen+1
            -- Check each link before following it: an actor with no mesh
            -- component (or a component with no mesh) gives a null object, and
            -- reading a field through it crashes the loader outright - pcall
            -- cannot catch that. Seen on the Main Campus (1561 actors).
            local ok,mesh=pcall(function()
                local comp=a.StaticMeshComponent
                if not (comp and comp:IsValid()) then return nil end
                local sm=comp.StaticMesh
                if not (sm and sm:IsValid()) then return nil end
                return sm:GetFName():ToString()
            end)
            if ok and type(mesh)=="string" then named=named+1 end
            if ok and type(mesh)=="string" and string.find(mesh,"ST_Walls_",1,true) and string.find(mesh,"Door",1,true) then
                matched=matched+1
                local bok,o,e=bounds(a)
                if not bok then emit("door_bounds_error actor="..a:GetFName():ToString()) end
                if bok and (e.X>0 or e.Y>0) then
                    bounded=bounded+1
                    local p=a:K2_GetActorLocation()
                    local nx,ny=1,0;if e.X>e.Y then nx,ny=0,1 end
                    raw[#raw+1]={centre={X=o.X,Y=o.Y,Z=p.Z},nx=nx,ny=ny,mesh=mesh,actor=a:GetFName():ToString()}
                end
            end
        end
    end
    -- Movable doors themselves (SkeletalMeshActorMAT with a door mesh). Where
    -- the wall meshes are not named for their doorway, these are the only
    -- sign of one: the swimming pool's two locker-room doors (SK_Doors_
    -- SwimmingPooll01, 31 Oct) were never found, so autowalk kept routing
    -- through them while they were shut. The door's bounds give the opening:
    -- the longer horizontal side is its width, the shorter its thickness.
    local doors=0
    for _,a in ipairs(FindAllOf("SkeletalMeshActorMAT") or {}) do
        if valid(a) then
            local ok,mesh=pcall(function()
                local comp=a.SkeletalMeshComponent
                if not (comp and comp:IsValid()) then return nil end
                local sm=comp.SkeletalMesh
                if not (sm and sm:IsValid()) then return nil end
                return sm:GetFName():ToString()
            end)
            if ok and type(mesh)=="string" and string.find(mesh,"Door",1,true) then
                local bok,o,e=bounds(a)
                if bok and (e.X>0 or e.Y>0) then
                    doors=doors+1
                    local nx,ny=1,0;if e.X>e.Y then nx,ny=0,1 end
                    local x,y=M.pool_threshold(name(a))
                    if x then nx,ny=1,0 end
                    raw[#raw+1]={pool_x=x,centre={X=x or o.X,Y=y or o.Y,Z=a:K2_GetActorLocation().Z},nx=nx,ny=ny,mesh=mesh,actor=a:GetFName():ToString()}
                end
            end
        end
    end
    emit(string.format("door_search found=%d valid=%d named=%d matched=%d bounded=%d doors=%d",#actors,seen,named,matched,bounded,doors))
    -- Double-sided walls describe one doorway: merge nearby, same orientation.
    local list={}
    for _,w in ipairs(raw) do
        local merged=false
        for _,d in ipairs(list) do
            if d.nx==w.nx and math.abs(d.centre.Z-w.centre.Z)<60 and d2(d.centre,w.centre)<40 then
                merged=true;d.walls=d.walls..","..w.actor
            end
        end
        if not merged then w.walls=w.actor;list[#list+1]=w end
    end
    emit("door_candidates walls="..#raw.." doorways="..#list)
    return list
end
local function blockers(controller,pawn,from,to)
    -- Keep Dana's known-open static door exclusion for discovery only. After a
    -- native walk fails, clearance.checked_segment checks its actual segment,
    -- including static blockers, rather than treating this survey as clearance.
    return require("nav.clearance").blockers(controller,pawn,from,to,true)
end
function M.survey(controller,pawn,emit)
    local list=M.doorways(emit)
    for i,d in ipairs(list) do
        local s1={X=d.centre.X+d.nx*80,Y=d.centre.Y+d.ny*80,Z=d.centre.Z+10}
        local s2={X=d.centre.X-d.nx*80,Y=d.centre.Y-d.ny*80,Z=d.centre.Z+10}
        local ok1,p1=route.project(controller,s1);local ok2,p2=route.project(controller,s2)
        d.index=i;d.sides={p1,p2}
        if not ok1 or not ok2 then
            d.state="unprojected"
        else
            local b,reason
            if d.pool_x then
                local clearance=require("nav.clearance")
                local y,why=clearance.pool_lane(d.pool_x,function(a,b)
                    return clearance.checked_segment(controller,pawn,a,b)
                end)
                if y then
                    b={}
                    d.sides={{X=s1.X,Y=y,Z=s1.Z},{X=s2.X,Y=y,Z=s2.Z}}
                    emit("pool_lane x="..d.pool_x.." y="..y)
                elseif why and why:match("^blocked:") then
                    b={why:sub(9)}
                else
                    reason=why or "unknown"
                end
            else
                b,reason=blockers(controller,pawn,p1,p2)
            end
            if not b then
                d.state="unknown";d.trace_error=reason
                M.last_trace_error=reason
            else
                d.state=#b==0 and "open" or "blocked";d.blocker=b[1]
            end
        end
        emit(string.format("doorway=%d state=%s centre=%.0f,%.0f,%.0f normal=%d,%d walls=%s blocker=%s trace_error=%s",
            i,d.state,d.centre.X,d.centre.Y,d.centre.Z,d.nx,d.ny,d.walls,tostring(d.blocker),tostring(d.trace_error):gsub("[\r\n]"," "):sub(1,240)))
    end
    return list
end
local function crosses(points,d)
    -- 2D segment intersection with the doorway line (opening half-width 42).
    local tx,ty=-d.ny,d.nx
    local ax,ay=d.centre.X-tx*42,d.centre.Y-ty*42;local bx,by=d.centre.X+tx*42,d.centre.Y+ty*42
    for i=2,#points do
        local p,q=points[i-1],points[i]
        if math.abs((p.Z+q.Z)/2-d.centre.Z)<100 then
            local function side(x1,y1,x2,y2,x,y)return (x2-x1)*(y-y1)-(y2-y1)*(x-x1)end
            local s1=side(ax,ay,bx,by,p.X,p.Y);local s2=side(ax,ay,bx,by,q.X,q.Y)
            local s3=side(p.X,p.Y,q.X,q.Y,ax,ay);local s4=side(p.X,p.Y,q.X,q.Y,bx,by)
            if s1*s2<0 and s3*s4<0 then return true end
        end
    end
    return false
end
local function closed_crossing(points,list)
    for _,d in ipairs(list) do if (d.state=="blocked" or d.state=="unknown") and crosses(points,d) then return d end end
    return nil
end
-- Would a native path (points) cross a doorway the survey found closed?
-- Exposed so other code can reject goals autowalk would refuse (2 Nov: the
-- pool's hiding spot was reachable on the navmesh only through a shut door).
function M.crosses_closed(points,list)return closed_crossing(points,list)~=nil end
function M.crosses(points,door)return crosses(points,door) end
-- A represented threshold also owns goals ending within the follower's arrival
-- radius of its finite opening. Strict crossing misses terminal/near touches.
-- Keep collision crossing semantics unchanged: this is representation only.
function M.represents(points,d)
    if crosses(points,d) then return true end
    local p=points[#points]
    if not p or math.abs(p.Z-d.centre.Z)>=100 then return false end
    local x,y=p.X-d.centre.X,p.Y-d.centre.Y
    local normal=x*d.nx+y*d.ny
    local tangent=math.max(0,math.abs(-x*d.ny+y*d.nx)-42)
    return normal*normal+tangent*tangent<=require("nav.arrival").RADIUS^2
end
-- Validate an explicit approach without replacing it by a shortest path to its
-- final goal. `avoid` contains represented portals, even if surveyed false-open.
function M.approach(controller,pawn,start,via,emit,survey,avoid)
    local list=survey or M.survey(controller,pawn,emit)
    local points={}
    local from=start
    for i,to in ipairs(via) do
        local ok,_,leg=route.query(controller,pawn,"approach"..i,from,to,emit)
        if not ok or not leg or #leg<2 or closed_crossing(leg,list) then return false end
        for _,d in ipairs(avoid or {}) do if M.represents(leg,d) then return false end end
        for j,v in ipairs(leg) do if #points==0 or j>1 then points[#points+1]=v end end
        from=to
    end
    return points,list
end
-- Pure: is a point inside an exit's trigger volume (centre pos, half-size
-- extent), kept `inset` cm inside its sides? Walking into the volume is what
-- the exit needs; its centre may be off the walkable ground.
function M.inside(p,entry,inset)
    local e=entry and entry.extent
    if not (p and e and entry.pos) then return false end
    inset=inset or 0
    return math.abs(p.X-entry.pos.X)<=e.X-inset and math.abs(p.Y-entry.pos.Y)<=e.Y-inset
        and math.abs(p.Z-entry.pos.Z)<=e.Z+100
end
-- Returns nil for the direct native path, a waypoint list for a detour, or false.
-- accept(point): optional; a partial route ending at an accepted point (inside
-- an exit's volume) is used as a route to that point.
-- Optional shared survey avoids repeating actor discovery for multiple goals.
-- Second result is the actual native polyline (not waypoint chords); complete
-- unless the caller explicitly accepts a partial endpoint through `accept`.
function M.plan(controller,pawn,start,goal,emit,accept,survey)
    local list=survey or M.survey(controller,pawn,emit)
    local ok,len,pts=route.query(controller,pawn,"direct",start,goal,emit)
    local moved=nil
    if not ok and accept and pts and #pts>=2 and accept(pts[#pts]) then
        -- 29 Oct (Episode 3, outside the dorms): the route to "Go To The Main
        -- Campus" ended 56 cm from the volume's centre, inside it, but was
        -- partial, so no route was offered.
        local e=pts[#pts]
        emit(string.format("door_plan=partial_inside_target end=%.0f,%.0f,%.0f",e.X,e.Y,e.Z))
        goal={X=e.X,Y=e.Y,Z=e.Z};moved={{e.X,e.Y,e.Z}};ok=true
    end
    if not ok then emit("door_plan=no_direct_path");return false end
    local closed=closed_crossing(pts,list)
    if not closed then emit("door_plan=direct length="..string.format("%.0f",len));return moved,pts end
    emit("door_plan=direct_crosses_closed doorway="..closed.index.." blocker="..tostring(closed.blocker))
    local best,best_len=nil,math.huge
    for _,d in ipairs(list) do
        if d.state=="open" then
            for order=1,2 do
                local near,far=d.sides[order],d.sides[3-order]
                -- Lua's `a and f()` keeps only f's first result, so query explicitly.
                local ok1,l1,p1=route.query(controller,pawn,"via"..d.index.."a"..order,start,near,emit)
                local ok2,l2,p2,ok3,l3,p3=false
                if ok1 then ok2,l2,p2=route.query(controller,pawn,"via"..d.index.."b"..order,near,far,emit) end
                if ok2 then ok3,l3,p3=route.query(controller,pawn,"via"..d.index.."c"..order,far,goal,emit) end
                local clear=ok3 and not closed_crossing(p1,list) and not closed_crossing(p2,list) and not closed_crossing(p3,list)
                emit("door_option doorway="..d.index.." order="..order.." complete="..tostring(ok3==true).." avoids_closed="..tostring(clear==true))
                if clear then
                    local total=l1+l2+l3
                    if total<best_len then
                        local points={}
                        for _,leg in ipairs({p1,p2,p3}) do
                            for i,v in ipairs(leg) do if #points==0 or i>1 then points[#points+1]=v end end
                        end
                        best_len=total;best={near,far,goal,doorway=d.index,points=points}
                    end
                end
            end
        end
    end
    if not best then emit("door_plan=no_open_detour");return false end
    emit(string.format("door_plan=detour doorway=%d length=%.0f",best.doorway,best_len))
    return {{best[1].X,best[1].Y,best[1].Z},{best[2].X,best[2].Y,best[2].Z},{best[3].X,best[3].Y,best[3].Z}},best.points
end
return M
