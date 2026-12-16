-- Read-only physical clearance. Native call layout matches dev/offmesh_probe.lua.
-- An exception is unknown clearance, never an empty (clear) hit list.
local M={}
-- Object queries: WorldStatic, WorldDynamic, Pawn, PhysicsBody, Vehicle,
-- Destructible. Pawn is not synonymous with Max: the pool locker doors use it
-- too (captured SkeletalMeshActorMAT_6, mutual blocking2/2). Exclude Max by
-- ownership below and in ActorsToIgnore, not by dropping this whole category.
local OBJECTS={0,1,2,3,4,5}
local function library()return StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")end
local function unavailable(source,err)
    local reason="trace_unavailable:"..source..":"..tostring(err)
    M.last_error=reason
    return nil,reason
end
local function same(a,b)
    return a==b or (a and b and a:IsValid() and b:IsValid() and a:GetAddress()==b:GetAddress())
end
local function blocks(pawn,hit)
    local c=pawn.CapsuleComponent
    local comp=hit.Component:Get()
    if not comp or not comp:IsValid() then error("invalid hit component") end
    local actor=hit.Actor:Get()
    if same(comp,c) or same(actor,pawn) then return false end
    return c:GetCollisionResponseToChannel(comp:GetCollisionObjectType())==2
        and comp:GetCollisionResponseToChannel(c:GetCollisionObjectType())==2
end
function M.ground(controller,pawn,x,y,top)
    local ok,z,why=pcall(function()
        local hits={}
        library():LineTraceMultiForObjects(controller,{X=x,Y=y,Z=top},{X=x,Y=y,Z=top-500},OBJECTS,false,{pawn},0,hits,true,{R=1,G=0,B=0,A=1},{R=0,G=1,B=0,A=1},0)
        for _,v in ipairs(hits) do
            local hit=v:get()
            if blocks(pawn,hit) then
                local height,nz=hit.ImpactPoint.Z,hit.ImpactNormal.Z
                if type(height)~="number" or type(nz)~="number" then error("invalid ground hit") end
                if nz<0.7 then return nil,"steep" end
                return height
            end
        end
        return nil,"noground"
    end)
    if not ok then return unavailable("ground",z) end
    return z,why
end
-- Feet-point segment, including stationary occupancy checks. Door surveying may
-- request movable-only blockers to retain Dana's known-open static door policy;
-- recovery and grid edges must check every mutually blocking component instead.
function M.blockers(controller,pawn,a,b,movable_only)
    local ok,result=pcall(function()
        local c=pawn.CapsuleComponent
        local radius,half=c:GetScaledCapsuleRadius(),c:GetScaledCapsuleHalfHeight()
        local step=pawn.CharacterMovement.MaxStepHeight
        local h=half-step/2
        local lift=step+h+1
        local hits={}
        library():CapsuleTraceMultiForObjects(controller,{X=a.X,Y=a.Y,Z=a.Z+lift},{X=b.X,Y=b.Y,Z=b.Z+lift+0.1},radius,h,OBJECTS,false,{pawn},0,hits,true,{R=1,G=0,B=0,A=1},{R=0,G=1,B=0,A=1},0)
        local found={}
        for _,v in ipairs(hits) do
            local hit=v:get()
            if blocks(pawn,hit) then
                local actor=hit.Actor:Get()
                if not actor or not actor:IsValid() then error("invalid blocking actor") end
                if not movable_only or not actor:IsA("/Script/Engine.StaticMeshActor") then
                    found[#found+1]=actor:GetFullName()
                end
            end
        end
        return found
    end)
    if not ok then return unavailable("capsule",result) end
    return result
end
-- true = checked clear; false = checked blocked; nil = query unavailable.
function M.checked_segment(controller,pawn,a,b)
    local found,reason=M.blockers(controller,pawn,a,b)
    if not found then return nil,reason end
    if #found>0 then return false,"blocked:"..found[1] end
    return true
end
-- A swung locker door can clip the centre sweep. Probe parallel lanes
-- within the jambs with the same capsule. Never waive a collision, and
-- don't keep probing after an unknown result or a story blocking volume.
function M.pool_lane(x,clear)
    local leaf=x==-128 and "6" or "5"
    local pattern="E3_3A_SwimPool_LD:PersistentLevel%.SkeletalMeshActorMAT_"..leaf.."$"
    local blocker
    for _,offset in ipairs({0,-6,-12,-18,6,12,18}) do
        local y=-1344+offset
        local a,b={X=x-80,Y=y,Z=10},{X=x+80,Y=y,Z=10}
        local ok,why=clear(a,b)
        if ok==true then return y end
        if ok~=false or not (why or ""):match(pattern) then return nil,why end
        blocker=why
    end
    return nil,blocker
end
return M
