-- Autowalk to the selected scanner entry, using the game's own navigation:
-- * route from Max's feet to the entry's stand point (the game's authored
--   approach point for objects, the floor of a goal volume);
-- * the door-aware planner detours through an open doorway when the direct
--   route crosses a closed one;
-- * each leg is walked by the proven follower, which stands down when a
--   cutscene, dialogue or pause takes control, when Max makes no progress,
--   or after a time limit scaled to the distance.
-- Announcements: the start, then arrival, stop, hand-over or blockage.
local M={active=nil}
local follow=require("nav.follow")
local route=require("nav.route")
local doors=require("nav.doors")
local plan=require("autowalk.plan")
local offmesh=require("nav.offmesh")
M.say=function(_)end
M.log=function(_)end
M.text=function(key,p)return key end
-- An object with no way to it is approached when the closest reachable point
-- is at least this much nearer (cm) than Max is now.
M.CLOSEST_GAIN=200
M.ZONE_MARGIN=150 -- cm inside an object's interaction radius
M.NATIVE_STALL_RETRIES=1 -- retain a useful native retry, not repeated failed corridors
-- Movement input (WASD, arrows, left stick) cancels a walk. Supplied by the
-- caller; returns true while the player is moving Max by hand.
M.moving=function()return false end
-- in_reach(controller,entry) -> true when the game lists the object as actionable.
M.in_reach=function()return nil end
-- The follower reports how each leg ended as "follow_end=<reason>".
local last_result,last_remaining=nil,nil
local function emit(line)
    local r=line:match("^follow_end=(%S+)")
    if r then last_result=r end
    local d=line:match("^follow_progress .-remaining=([%d%.]+)")
    if d then last_remaining=tonumber(d) end
    M.log("autowalk "..line)
end
local function point(p)return {X=p.X,Y=p.Y,Z=p.Z}end
local function feet(pawn)
    local c=pawn.CapsuleComponent;local p=point(c:K2_GetComponentLocation());p.Z=p.Z-c:GetScaledCapsuleHalfHeight();return p
end
local function speak(key,params,entry)
    if key=="" then return end
    M.say(M.text(key,params),key=="walk_arrived",key,entry and entry.id)
end
-- Room ways use normal object navigation, but proximity is not room arrival.
local function in_room(controller,pawn,entry,position)
    if not entry.way_room then return true end
    local ok,room=pcall(function()
        local sources=require("scanner.sources")
        return sources.standing_room(controller,position or pawn:K2_GetActorLocation(),sources.room or entry.way_from)
    end)
    if ok and room==entry.way_room and entry.way_area then
        local area=require("scanner.blackwell").area(room,position or pawn:K2_GetActorLocation())
        return area==entry.way_area,area
    end
    return ok and room==entry.way_room,room
end
local function room_outcome(outcome,controller,pawn,entry,result)
    if outcome.say~="walk_arrived" then return end
    if entry.office_door and not require("scenes.principal_office").arrived(feet(pawn),entry.office_door,entry.office_side) then
        outcome.say="walk_blocked";outcome.params={name=entry.name}
        return
    end
    if entry.extent then
        local ok,inside=pcall(function()return doors.inside(feet(pawn),entry,0)end)
        if not ok or not inside then
            emit("volume_arrival_outside target="..tostring(entry.name))
            local takeover=result=="cinematic_movement_track" or result=="input_ignored" or result=="paused"
            outcome.say=takeover and "walk_interrupted" or "walk_no_route"
            outcome.params={name=entry.name}
            return
        end
    end
    local inside,room=in_room(controller,pawn,entry)
    if not inside then
        emit("way_arrival_not_in_room expected="..entry.way_room.." actual="..tostring(room))
        local takeover=result=="cinematic_movement_track" or result=="input_ignored" or result=="paused"
        outcome.say=takeover and "walk_interrupted" or "walk_no_route"
        outcome.params={name=entry.name}
    end
end
-- Point `extra` cm past `centre`, continuing the horizontal line from `from`.
function M.beyond(from,centre,extra)
    local dx,dy=centre.X-from.X,centre.Y-from.Y
    local len=math.sqrt(dx*dx+dy*dy)
    if len<1 then return centre end
    return {X=centre.X+dx/len*extra,Y=centre.Y+dy/len*extra,Z=centre.Z}
end
function M.walking()return M.active~=nil end
-- Guide walks (the ending nightmare): on arrival, the next step is fetched
-- and walked straight away, until a step that waits (the shelter), the end,
-- a failure or the player stopping it. M.next_guide(controller) supplies the
-- fresh guide entry.
M.next_guide=function(_)return nil end
-- stalled_guide(entry,result) -> message key to say instead of the usual
-- failure for a guide walk (caught by a hazard), or nil.
M.stalled_guide=function(_,_)return nil end
-- fact_active(controller,name) -> true/false (the game's story facts).
M.fact_active=function(_,_)return true end
local guide_chain=nil
local function chain_after(entry,result,controller)
    if not (entry and entry.kind=="guide") then return false end
    if result~="arrived_test_region" and result~="arrived" then guide_chain=nil;return false end
    local nxt=M.next_guide(controller)
    if not nxt or nxt.step==entry.step then
        guide_chain=nil
        -- What to say instead of "Arrived": the shelter waits, the newspaper ends.
        if nxt and nxt.step_id=="shelter" then return "guide_wait" end
        if nxt and nxt.step_id=="newspaper" then return "guide_done" end
        return nil
    end
    guide_chain=nxt
    return nil
end
M.pending_guide=function()local g=guide_chain;guide_chain=nil;return g end
-- Continue only after a confirmed area arrival. Cancellation or a scene
-- taking control must not start another leg.
local function continue_blackwell(controller,entry,outcome,result)
    if entry and entry.blackwell_next and outcome.say=="walk_arrived"
        and (result=="arrived" or result=="arrived_test_region" or result=="stalled") then
        emit("blackwell_crossed area="..(entry.way_area or "hall").." target="..entry.name)
        M.start(controller,entry.blackwell_next,true)
        return true
    end
end
local function start_offmesh(controller,pawn,entry,target,why,quiet,recovery_guard)
    offmesh.moving=M.moving
    offmesh.log=function(line)M.log("autowalk "..line)end
    local from=feet(pawn)
    -- Without the game's standing spot, the target is the actor's own origin -
    -- for a person, the middle of the body, about 1.3 m up. Arrival compares
    -- ground heights, so measure from the ground under it.
    if not entry.stand then
        local gz=offmesh.ground_below(controller,pawn,target)
        if gz then target={X=target.X,Y=target.Y,Z=gz} end
    end
    emit(string.format("offmesh_plan reason=%s from=%.0f,%.0f,%.0f target=%.0f,%.0f,%.0f",why,from.X,from.Y,from.Z,target.X,target.Y,target.Z))
    -- The game's standing spot is a point to stand ON; an actor's centre is
    -- inside its own collision, so stand next to it instead.
    -- A guide leg is short and runs along the doe's route: search a corridor
    -- around it (quick), not the whole cliff.
    local corridor=entry.kind=="guide" and 600 or nil
    -- An object with its own interaction radius: anywhere inside it will do -
    -- that is what walking to an object is for (user, 3 Nov: "go to its
    -- interaction zone instead"). A margin keeps the stop inside the zone.
    local reach=entry.reach or (entry.stand and 60 or 150)
    if entry.zone and entry.zone-M.ZONE_MARGIN>reach then reach=entry.zone-M.ZONE_MARGIN;emit(string.format("offmesh_zone reach=%.0f",reach)) end
    local accept=nil
    if entry.extent then
        -- Occupying the native prompt region is the goal, not reaching an
        -- arbitrary centre/overshoot point beyond the available floor.
        target=point(entry.stand or entry.pos)
        reach=math.sqrt(entry.extent.X^2+entry.extent.Y^2)
        accept=function(p)return doors.inside(p,entry,0)end
    elseif entry.classroom_door then
        local blackwell=require("scanner.blackwell")
        accept=function(p)return blackwell.at_classroom_door(p,entry.pos) end
    elseif entry.way_room then
        local height=pawn.CapsuleComponent:GetScaledCapsuleHalfHeight()
        accept=function(p)return in_room(controller,pawn,entry,{X=p.X,Y=p.Y,Z=p.Z+height}) end
    end
    local hint
    if why=="native_stalled" then
        local ok,points=pcall(offmesh.native_hint,controller,pawn,from,target)
        if ok then hint=points end
    end
    local p=offmesh.planner(controller,pawn,from,target,reach,corridor,accept,hint)
    local s={controller=controller,pawn=pawn,offmesh=true,planning=true,armed=not M.moving()}
    M.active=s
    local t0,told=os.clock(),false
    local handle
    handle=LoopInGameThreadWithDelay(1,function()
        if M.active~=s then CancelDelayedAction(handle);return end
        local moving=M.moving()
        if not s.armed then s.armed=not moving
        elseif moving then CancelDelayedAction(handle);M.active=nil;speak("walk_stopped");return end
        if recovery_guard then
            local allowed=recovery_guard()
            if not allowed then CancelDelayedAction(handle);M.active=nil;speak("walk_interrupted");return end
        end
        -- Batch cheap expansions, yielding when traces are expensive.
        local ok,st=pcall(function()
            local deadline=os.clock()+0.003
            for _=1,6 do
                local state=p:step(20)
                if state~="running" or os.clock()>=deadline then return state end
            end
            return "running"
        end)
        if not ok then CancelDelayedAction(handle);emit("offmesh_plan_error="..tostring(st));M.active=nil;speak("walk_no_route",{name=entry.name});return end
        if st=="running" then
            if not told and os.clock()-t0>1 then told=true;speak("walk_finding",{name=entry.name}) end
            return
        end
        CancelDelayedAction(handle)
        emit(string.format("offmesh_plan result=%s reason=%s samples=%d retried=%s waypoints=%d secs=%.2f",st,tostring(p.reason),p.g.samples+(p.first and p.first.samples or 0)+(p.hint_samples or 0),tostring(p.retried),p.waypoints and #p.waypoints or 0,os.clock()-t0))
        if st~="found" then
            if p.trace_error then
                emit("offmesh_trace_error="..tostring(p.trace_error):gsub("[\r\n]"," "):sub(1,480))
                M.active=nil;speak("walk_failed",{name=entry.name});return
            end
            pcall(function()
                for _,line in ipairs(p.reports or {}) do emit("first_"..line) end
                for _,line in ipairs(p.g:report(100)) do emit(line) end
            end)
            -- A guide step whose way opens and closes with a hazard: keep
            -- looking, every 0.3 s, until there is a way, the player stops
            -- it, or the step changes (a rewind moved Max).
            if entry.persist and entry.kind=="guide" then
                if not s.waiting_told then s.waiting_told=true;speak("guide_waiting") end
                local again=os.clock()+0.3
                local retry
                retry=LoopInGameThreadWithDelay(100,function()
                    if M.active~=s then CancelDelayedAction(retry);return end
                    if os.clock()<again then return end
                    CancelDelayedAction(retry)
                    local nxt=M.next_guide(controller)
                    -- The step changed (a rewind or the player moved Max): carry on
                    -- with the new step rather than retrying the old one.
                    if not nxt then M.active=nil;return end
                    if nxt.step~=entry.step then M.active=nil;guide_chain=nxt;speak("guide_next",{name=nxt.step_name,index=nxt.step,count=nxt.steps});return end
                    M.active=nil
                    emit("guide_retry step="..tostring(entry.step))
                    local ok2=pcall(start_offmesh,controller,pawn,nxt,{X=nxt.stand.X,Y=nxt.stand.Y,Z=nxt.stand.Z},"guide_retry",true)
                    if ok2 and M.active then M.active.waiting_told=true end
                end)
                return
            end
            -- An object with no way to it: walk as close as Max can get, when
            -- that is meaningfully closer than she is now (objects only: a goal
            -- or exit with no route is better reported plainly).
            local here=nil;pcall(function()here=feet(pawn)end)
            local now_d=here and math.sqrt((here.X-target.X)^2+(here.Y-target.Y)^2) or 0
            if entry.kind=="interaction" and p.closest_waypoints and #p.closest_waypoints>=1 and p.closest_d and now_d-p.closest_d>=M.CLOSEST_GAIN then
                emit(string.format("offmesh_closest closest=%.0f now=%.0f waypoints=%d",p.closest_d,now_d,#p.closest_waypoints))
                s.planning=false
                speak("walk_closest_start",{name=entry.name})
                offmesh.walk(controller,pawn,p.closest_waypoints,function(result,remaining)
                    if M.active~=s then return end
                    M.active=nil
                    emit("leg_end result="..result.." leg=closest")
                    if result=="cancelled" then speak("walk_stopped");return end
                    if entry.way_room then
                        local w=plan.new(entry.name,{p.closest_waypoints[#p.closest_waypoints]});w:next_leg()
                        local outcome=w:leg_result(result,remaining)
                        room_outcome(outcome,controller,pawn,entry,result)
                        if outcome.say then speak(outcome.say,outcome.params,entry) end
                        return
                    end
                    local d=p.closest_d;pcall(function()local f=feet(pawn);d=math.sqrt((f.X-target.X)^2+(f.Y-target.Y)^2)end)
                    speak("walk_closest_arrived",{name=entry.name,value=require("scanner.readout").metres(d)})
                end,accept)
                return
            end
            M.active=nil;speak("walk_no_route",{name=entry.name});return
        end
        s.planning=false
        if quiet~=true then speak("walk_start",{name=entry.name}) end
        offmesh.walk(controller,pawn,p.waypoints,function(result,remaining)
            if M.active~=s then return end
            M.active=nil
            local w=plan.new(entry.name,{p.waypoints[#p.waypoints]});w:next_leg()
            local outcome=w:leg_result(result,remaining)
            room_outcome(outcome,controller,pawn,entry,result)
            emit("leg_end result="..result.." leg=offmesh")
            if continue_blackwell(controller,entry,outcome,result) then return end
            if entry.kind=="guide" and result~="arrived_test_region" and result~="arrived" and result~="cancelled" then
                local key,params=M.stalled_guide(entry,result)
                if key then speak(key,params);return end
            end
            if entry.kind=="guide" and (result=="arrived_test_region" or result=="arrived") then
                local instead=chain_after(entry,result,controller)
                if guide_chain then speak("guide_next",{name=guide_chain.step_name,index=guide_chain.step,count=guide_chain.steps});return end
                if instead then speak(instead);return end
            end
            if outcome.say then speak(outcome.say,outcome.params,entry) end
        end,accept)
    end)
    return true
end
-- Stops any walk without announcing it (the guide speaks instead).
function M.cancel_quiet()
    local s=M.active
    if not s then return false end
    M.active=nil
    if s.offmesh then pcall(offmesh.cancel) else pcall(follow.stop,"cancelled") end
    return true
end
-- Stops a walk the player cancelled (pressing the key again).
function M.cancel()
    if not M.active then return false end
    if M.active.offmesh then
        if M.active.planning then M.active=nil;speak("walk_stopped") else offmesh.cancel() end
        return true
    end
    follow.stop("cancelled")
    return true
end
local function pool_walk(entry)
    if not entry then return false end
    local level=require("scanner.blackwell").pool
    return (entry.way_area and entry.way_room==level)
        or (entry.kind=="interaction" and entry.sublevel==level)
end

local function start_leg(s)
    local leg=s.walk:next_leg()
    if not leg then return end
    local ok,goal=route.project(s.controller,leg)
    if not ok then M.active=nil;speak("walk_no_route",{name=s.walk.target});return end
    if s.entry.way_via then
        -- Revalidate from actual feet at every leg. Do not let the native
        -- shortest path silently switch back to another listed entrance.
        local good,pts=pcall(doors.approach,s.controller,s.pawn,feet(s.pawn),{goal},emit,s.way_survey,s.entry.way_avoid)
        s.way_survey=nil -- subsequent legs re-read live door state
        if not good or not pts then M.active=nil;speak("walk_no_route",{name=s.walk.target});return end
    end
    last_result,last_remaining=nil,nil
    follow.start(s.controller,s.pawn,goal,emit,false,pool_walk(s.entry) and 2 or nil)
    if not follow.active then
        -- The follower refused (it logs why); report it plainly.
        M.active=nil;speak("walk_not_now")
    end
end
-- The timed office crossing cannot afford the normal sequence of native
-- stalls. Drive the short checked path with the cancellable grid follower.
local function cross_office(controller,pawn,entry)
    local office=require("scenes.principal_office")
    local fresh=office.entry(controller)
    if not fresh or fresh.office_side~=entry.office_side then
        speak("walk_not_now");return false
    end
    local door=fresh.office_door
    local clearance=require("nav.clearance")
    local function clear(a,b)return clearance.checked_segment(controller,pawn,a,b) end
    local function rewinding()return require("rewind.policy").rewinding(require("rewind.native").sample()) end
    if rewinding() then speak("walk_not_now");return false end
    local from=feet(pawn)
    local points,side=office.crossing(from,door,clear)
    if side=="approach" and entry.office_side=="inside" then
        local landing=office.recovery(from,door,clear,function(x,y)
            return clearance.ground(controller,pawn,x,y,60)
        end)
        if landing then
            local ok,moved=pcall(function()
                local r=pawn:K2_GetActorRotation()
                local height=pawn.CapsuleComponent:GetScaledCapsuleHalfHeight()
                controller:StopMovement()
                return pawn:K2_TeleportTo({X=landing.X,Y=landing.Y,Z=landing.Z+height},
                    {Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll})
            end)
            local actual=feet(pawn)
            emit(string.format("office_unstick moved=%s at=%.0f,%.0f,%.0f",tostring(ok and moved),actual.X,actual.Y,actual.Z))
            if not ok or not moved or office.side(actual,door)~="outside" then
                speak("walk_blocked",{name=entry.name});return false
            end
            points,side=office.crossing(actual,door,clear)
        end
    end
    if not points then
        emit("office_crossing refused="..tostring(side))
        if side=="approach" then return nil end
        speak("walk_blocked",{name=entry.name});return false
    end
    local s={controller=controller,pawn=pawn,entry=entry,offmesh=true}
    M.active=s
    offmesh.moving=M.moving
    offmesh.log=emit
    local function arrived(p)return office.arrived(p,door,side) end
    emit("office_crossing start side="..side.." points="..#points)
    speak("walk_start",{name=entry.name})
    offmesh.walk(controller,pawn,points,function(result)
        if M.active~=s then return end
        M.active=nil
        local success=result=="arrived_test_region" and arrived(feet(pawn))
        emit("office_crossing end="..result.." verified="..tostring(success))
        if success then speak("walk_arrived",{name=entry.name})
        elseif result=="cancelled" then speak("walk_stopped")
        elseif result=="stalled" or result=="blocked" then speak("walk_blocked",{name=entry.name})
        else speak("walk_interrupted") end
    end,arrived,function(p,w)
        return not rewinding() and clear(p,w)==true
    end)
    return true
end
-- Starts walking to an entry {name,stand,pos}. Returns false when refused.
function M.start(controller,entry,quiet)
    if M.active then speak(plan.refusal("busy"));return false end
    if not entry then speak(plan.refusal("no_target"));return false end
    if entry.way_target then
        local way=entry
        emit("way_target object="..tostring(way.way_target.id).." room="..tostring(way.way_room))
        entry={};for k,v in pairs(way.way_target) do entry[k]=v end
        -- Keep scanner identity/speech without changing the selected object.
        entry.id=way.id;entry.name=way.name or way.label;entry.label=way.label
        entry.kind="interaction";entry.way_room=way.way_room;entry.way_from=way.way_from
        entry.way_target=nil;entry.way_via=nil;entry.way_avoid=nil
        for _,k in ipairs({"pos","stand"}) do if entry[k] then entry[k]=point(entry[k]) end end
    end
    -- Every message names the target; an entry built outside the scanner list
    -- may only have its label.
    if not entry.name then entry.name=entry.label or "?" end
    -- A guide step that opens on a story fact (the lighthouse crossing):
    -- wait for it, checking every 0.1 s, then walk at once.
    if entry.kind=="guide" and entry.wait_fact and not M.fact_active(controller,entry.wait_fact) then
        local s={controller=controller,pawn=controller.Pawn,offmesh=true,planning=true,entry=entry}
        M.active=s
        speak("guide_waiting")
        emit("guide_wait_fact fact="..entry.wait_fact)
        local h
        h=LoopInGameThreadWithDelay(100,function()
            if M.active~=s then CancelDelayedAction(h);return end
            if M.moving() then CancelDelayedAction(h);M.active=nil;speak("walk_stopped");return end
            if not M.fact_active(controller,entry.wait_fact) then return end
            CancelDelayedAction(h)
            M.active=nil
            emit("guide_wait_fact_done fact="..entry.wait_fact)
            local nxt=M.next_guide(controller) or entry
            nxt.wait_fact=nil
            M.start(controller,nxt,true)
        end)
        return true
    end
    local pawn=controller.Pawn
    local ready,reason=follow.ready(controller,pawn)
    if not ready then speak(plan.refusal(reason));emit("refused reason="..tostring(reason));return false end
    if entry.id=="principal_door_other_side" and entry.office_door then
        local started=cross_office(controller,pawn,entry)
        if started~=nil then return started end
    end
    -- Already within reach of the object (the game lists it as actionable):
    -- there is nothing to walk to. 29 Oct (Episode 3 dorm): next to objects
    -- against walls the route search ran and was cancelled, or failed, while
    -- the player could already use the object.
    if entry.actor and quiet~=true and entry.kind=="interaction" then
        local rok,near=pcall(M.in_reach,controller,entry)
        if rok and near==true and in_room(controller,pawn,entry) then emit("start target="..entry.name.." already_in_reach");speak("walk_in_reach",{name=entry.name});return false end
    end
    local start_feet=feet(pawn)
    if entry.id=="pool_hall_way" and not entry.sublevel then
        entry=require("scanner.blackwell").hall_route(entry,start_feet,function(a,b)
            return require("nav.clearance").checked_segment(controller,pawn,a,b)
        end)
    end
    if entry.pool_path or entry.reception_approach then entry=require("scanner.blackwell").walk_chain(entry) end
    if entry.extent and doors.inside(start_feet,entry,0) then
        emit("start target="..entry.name.." already_in_volume")
        speak("walk_in_reach",{name=entry.name});return false
    end
    local sok,start=route.project(controller,start_feet)
    local target=entry.stand or entry.pos
    -- Pass-through goals: aim `through` cm beyond the centre, along the line
    -- from Max to it, so she crosses the trigger instead of stopping in it.
    if entry.through then target=M.beyond(feet(pawn),target,entry.through) end
    local gok,goal=route.project(controller,target)
    if not gok and entry.through then gok,goal=route.project(controller,entry.stand or entry.pos) end
    if not sok or not gok then
        emit("navmesh_unavailable start="..tostring(sok).." goal="..tostring(gok))
        if entry.way_via then speak("walk_no_route",{name=entry.name});return false end
        return start_offmesh(controller,pawn,entry,target,"unprojected",quiet)
    end
    -- Direct route, or a detour around a closed door; false means no route.
    -- An exit only needs Max inside its volume: a partial route that ends in it will do.
    local accept=nil
    if entry.extent then accept=function(p)return doors.inside(p,entry,20) end end
    local ok,legs,way_survey
    if entry.way_via then
        local good,pts,survey=pcall(doors.approach,controller,pawn,start,entry.way_via,emit,nil,entry.way_avoid)
        if not good or not pts then speak("walk_no_route",{name=entry.name});return false end
        way_survey=survey
        ok=true;legs={}
        for _,v in ipairs(entry.way_via) do legs[#legs+1]={v.X,v.Y,v.Z} end
    else
        ok,legs=pcall(doors.plan,controller,pawn,start,goal,emit,accept)
    end
    if not ok then emit("plan_error="..tostring(legs));legs=false end
    if legs==false then return start_offmesh(controller,pawn,entry,target,"native_plan_rejected",quiet) end
    local list={}
    if legs then for _,l in ipairs(legs) do list[#list+1]={X=l[1],Y=l[2],Z=l[3]} end
    else list={goal} end
    if entry.party_restroom and not legs then
        local via=require("scanner.rooms").restroom_path(start,goal)
        if via then
            local good,pts=pcall(doors.approach,controller,pawn,start,via,emit)
            if good and pts then list=via end
        end
    end
    -- Movement already held when the walk starts must be released first, so
    -- it is never mistaken for a cancel.
    M.active={controller=controller,pawn=pawn,entry=entry,target=point(target),native_from=point(start_feet),walk=plan.new(entry.name,list,entry.through and entry.through+plan.NEAR or nil),armed=not M.moving(),way_survey=way_survey}
    emit("start target="..entry.name.." legs="..#list)
    -- An authored approach (for example the barn hatch) need not
    -- involve a closed door.
    if quiet~=true then speak(#list>1 and not entry.way_via and "walk_start_detour" or "walk_start",{name=entry.name}) end
    start_leg(M.active)
    if entry.way_via then return M.active~=nil end
    return true
end
-- Called regularly on the game thread.
function M.tick()
    local s=M.active
    if s and s.offmesh then return end -- driven by its own per-frame loop
    if s then
        local moving=M.moving()
        if not s.armed then s.armed=not moving
        elseif moving and follow.active then follow.stop("cancelled") end
    end
    -- The point of walking to an object is to use it: once the game lists it
    -- as within reach (its pop-up is up), stop there rather than walking on
    -- to the standing point (user, 31 Oct). Final leg, objects only.
    if s and follow.active and s.entry and s.entry.kind=="interaction" and s.entry.actor and s.walk.index>=#s.walk.legs then
        local rok,near=pcall(M.in_reach,s.controller,s.entry)
        if rok and near==true and in_room(s.controller,s.pawn,s.entry) then follow.stop("arrived") end
    end
    follow.tick()
    -- Native movement often stops 40 cm short of an area waypoint.
    -- Apply the existing final stall tolerance only inside that area.
    if s and follow.active and s.entry and s.entry.way_area and s.walk.index==#s.walk.legs then
        local goal=s.walk.legs[s.walk.index]
        local here=feet(s.pawn)
        if (here.X-goal.X)^2+(here.Y-goal.Y)^2<=plan.STALL_ARRIVED^2
            and math.abs(here.Z-goal.Z)<=40 and in_room(s.controller,s.pawn,s.entry) then
            follow.stop("arrived")
        end
    end
    if not s or follow.active then return end
    local result=last_result or "observation_error";last_result=nil
    -- An exit walk that stops anywhere inside the exit's volume has arrived:
    -- its prompt is available there (3 Nov: "Leave Chloe's House" stalled every
    -- time 2.5 m short of the volume's centre, against a blocking volume by the
    -- door, while already inside the volume; the player then took the prompt).
    if result=="stalled" and s.entry and s.entry.extent and s.walk.index>=#s.walk.legs then
        local here=nil;pcall(function()here=feet(s.pawn)end)
        if here and doors.inside(here,s.entry,0) then
            emit(string.format("exit_stall_inside at=%.0f,%.0f",here.X,here.Y))
            result="arrived"
        end
    end
    local outcome=s.walk:leg_result(result,last_remaining)
    if s.entry then room_outcome(outcome,s.controller,s.pawn,s.entry,result) end
    emit("leg_end result="..result.." leg="..s.walk.index)
    if outcome.continue then start_leg(s);return end
    M.active=nil
    -- Barn jump volumes are just past the navmesh edge. The native
    -- follower stops 35-50 cm short. Finish the last step with normal
    -- movement until the game takes over, respecting manual cancellation.
    if s.entry and s.entry.jump_trigger and outcome.say=="walk_arrived"
        and (result=="arrived_test_region" or result=="arrived" or result=="stalled") then
        local target=s.entry.stand
        local function near(p)
            return (p.X-target.X)^2+(p.Y-target.Y)^2<=95^2 and math.abs(p.Z-target.Z)<40
        end
        if not near(feet(s.pawn)) then speak("walk_blocked",{name=s.entry.name});return end
        s.offmesh=true
        M.active=s
        offmesh.walk(s.controller,s.pawn,{target},function(reason)
            if M.active~=s then return end
            M.active=nil
            emit("jump_end result="..tostring(reason))
            if reason=="cancelled" then speak("walk_stopped")
            elseif reason=="cinematic_movement_track" or reason=="input_ignored" then
                speak("walk_arrived",{name=s.entry.name},s.entry)
            else speak("walk_blocked",{name=s.entry.name}) end
        end,function()return false end,near)
        return
    end
    if continue_blackwell(s.controller,s.entry,outcome,result) then return end
    -- Stalled short of the point: plan again from here while it helps.
    if outcome.say=="walk_blocked" and s.entry then
        local here=nil;pcall(function()local v=s.pawn:K2_GetActorLocation();here={X=v.X,Y=v.Y}end)
        local moved=nil
        local constrained=s.entry.way_via or s.entry.kind=="guide"
        local origin=s.stall_at or (not constrained and s.native_from)
        if here and origin then moved=math.sqrt((here.X-origin.X)^2+(here.Y-origin.Y)^2) end
        local tries=s.stall_tries or 0
        -- Several pool bends can each stop the native follower. One
        -- additional attempt is useful only after gaining 30 cm
        -- toward the same waypoint. A repeated collision gets no extra try.
        local pool=pool_walk(s.entry)
        local pool_progress=pool and tries==1 and s.stall_remaining and last_remaining
            and s.stall_remaining-last_remaining>=30
        -- The turn from the showers to Brooke's locker moves Max just
        -- 38 cm before the first stop. Replanning there clears the bend.
        if here and (constrained or tries<M.NATIVE_STALL_RETRIES or pool_progress)
            and plan.retry_stall(moved,tries,pool and 30 or nil) then
            emit(string.format("stall_retry try=%d moved=%s remaining=%.0f",tries+1,moved and string.format("%.0f",moved) or "first",last_remaining or -1))
            local entry,controller=s.entry,s.controller
            if entry.way_via then
                local copy={};for k,v in pairs(entry) do copy[k]=v end
                copy.way_via={}
                for i=s.walk.index,#s.walk.legs do copy.way_via[#copy.way_via+1]=s.walk.legs[i] end
                entry=copy
            end
            speak("walk_retry",{name=s.walk.target})
            local prior_remaining=last_remaining
            if M.start(controller,entry,true) and M.active then
                M.active.stall_remaining=prior_remaining
                M.active.stall_tries=tries+1;M.active.stall_at=here
            end
            -- Started: the new walk reports its own end. Refused: M.start
            -- already said why. Either way, nothing more to say here.
            return
        end
        -- A native path can be complete but physically unusable. Ordinary
        -- walks get one collision-grid recovery, from the actual stopped feet.
        -- Prescribed entrances and guide sequences retain their own constraints.
        -- A failed grid walk is terminal: it cannot recurse into native retries.
        if here and not constrained then
            local function recovery_guard()
                local ok,ready=pcall(function()
                    return s.controller:IsValid() and s.pawn:IsValid()
                        and s.controller.Pawn:IsValid()
                        and s.controller.Pawn:GetAddress()==s.pawn:GetAddress()
                        and follow.ready(s.controller,s.pawn)
                end)
                return ok and ready==true
            end
            if not recovery_guard() then speak("walk_interrupted");return end
            emit("stall_recovery=collision_grid tries="..tries)
            start_offmesh(s.controller,s.pawn,s.entry,s.target or s.entry.stand or s.entry.pos,
                "native_stalled",false,recovery_guard)
            return
        end
    end
    if s.entry and s.entry.kind=="guide" and result~="arrived_test_region" and result~="arrived" and result~="cancelled" then
        local key,params=M.stalled_guide(s.entry,result)
        if key then speak(key,params);return end
    end
    if s.entry and s.entry.kind=="guide" and (result=="arrived_test_region" or result=="arrived") then
        local instead=chain_after(s.entry,result,s.controller)
        if guide_chain then speak("guide_next",{name=guide_chain.step_name,index=guide_chain.step,count=guide_chain.steps});return end
        if instead then speak(instead);return end
    end
    if outcome.say then speak(outcome.say,outcome.params,s.entry) end
end
-- Starts the walk to the next guide step queued by an arrival. Called on
-- the game-thread loop (never from inside the walk that just ended).
function M.continue_guide(controller)
    if M.active then return end
    local g=M.pending_guide()
    if g then M.start(controller,g,true) end
end
return M
