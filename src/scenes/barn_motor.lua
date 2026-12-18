-- LIS-9. A teleport retry can align Max with the loft, then take her
-- height from the cutscene's distant staging point. Keep the retry and
-- let it use the animated height, as the two barn jumps already do.
local M={}
local motor="E4_6A_OldFarm_LD_PushOldMotorGood_RTC"
local parent="E4_6A_OldFarm_LD:PersistentLevel."..motor.."."
local next_check=0
local reported=false

local function valid(o)
    return o and o:IsValid() and not o:HasAnyFlags(
        EObjectFlags.RF_BeginDestroyed|EObjectFlags.RF_FinishDestroyed)
end

local function apply(controller)
    local world=controller:GetWorld()
    if not valid(world) or world:GetFName():ToString()~="E4_6A" then return end
    local target
    for _,group in ipairs(FindAllOf("InterpGroup") or {}) do
        if valid(group) and group:GetFullName():find(parent,1,true)
            and group.GroupName:ToString()=="Max" then
            if target then return end
            target=group
        end
    end
    if not target then return end
    local data=target:GetOuter()
    local actor=valid(data) and data:GetOuter()
    if not valid(actor) or actor:GetFName():ToString()~=motor
        or not require("cutscenes.scene").belongs(actor,world,motor) then return end
    if target.bSnapToGroundAtEnd==false then return "ready" end
    if target.bSnapToGroundAtEnd~=true or actor.bIsPlaying~=false then return end
    target.bSnapToGroundAtEnd=false
    if target.bSnapToGroundAtEnd==false then return "applied" end
end

function M.tick(controller,world,now,log)
    if world~="E4_6A" then
        next_check=0
        reported=false
        return
    end
    if now<next_check then return end
    -- Reacquire after streaming or checkpoint reload. Never retain a
    -- group wrapper or make a failed lookup interrupt the control loop.
    next_check=now+1
    local ok,result=pcall(apply,controller)
    if ok and result then
        next_check=now+5
        if result=="applied" then log("barn_motor Max end snap disabled") end
    elseif not ok and not reported then
        reported=true
        log("barn_motor_error="..tostring(result))
    end
end

return M
