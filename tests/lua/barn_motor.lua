local motor=require("scenes.barn_motor")
local old_all,old_flags=FindAllOf,EObjectFlags
local count=0
local function check(value)
    assert(value)
    count=count+1
end
local function object(name,id)
    return {
        IsValid=function()return true end,
        HasAnyFlags=function(self)return self.destroyed end,
        GetFName=function()return {ToString=function()return name end}end,
        GetAddress=function()return id end,
    }
end
local scene="E4_6A_OldFarm_LD_PushOldMotorGood_RTC"
local world=object("E4_6A",1)
local controller={GetWorld=function()return world end}
local actor=object(scene,2)
actor.GetWorld=controller.GetWorld
actor.bIsPlaying=false
actor.bRetryTeleportMaxOnFinish=true
local data=object("InterpData",3)
data.GetOuter=function()return actor end
local function group(name,owner)
    local g=object("InterpGroup",4)
    g.GetFullName=function()
        return "InterpGroup /Game/Maps/E4_6A_OldFarm_LD:PersistentLevel."..owner..".InterpData_51.InterpGroup_561"
    end
    g.GetOuter=function()return data end
    g.GroupName={ToString=function()return name end}
    g.bSnapToGroundAtEnd=true
    return g
end
local max=group("Max",scene)
local chloe=group("Chloe",scene)
local other=group("Max","E4_6A_OldFarm_LD_PushOldMotorRightFail01_RTC")
local groups,scans,logs={},0,{}
EObjectFlags={RF_BeginDestroyed=1,RF_FinishDestroyed=2}
FindAllOf=function(class)
    assert(class=="InterpGroup")
    scans=scans+1
    return groups
end
local function tick(now,level)
    motor.tick(controller,level or "E4_6A",now,function(s)logs[#logs+1]=s end)
end
tick(0,"WhatIf_Menu")
check(scans==0)
tick(1)
groups={max,group("Max",scene)}
tick(2)
check(max.bSnapToGroundAtEnd and groups[2].bSnapToGroundAtEnd)
groups={max,chloe,other}
actor.bIsPlaying=true
tick(3)
check(max.bSnapToGroundAtEnd)
actor.bIsPlaying=false
max.destroyed=true
tick(4)
check(max.bSnapToGroundAtEnd)
max.destroyed=false
actor.GetWorld=function()return object("unloaded",9)end
tick(5)
check(max.bSnapToGroundAtEnd)
actor.GetWorld=controller.GetWorld
tick(6)
check(max.bSnapToGroundAtEnd==false and actor.bRetryTeleportMaxOnFinish)
check(chloe.bSnapToGroundAtEnd and other.bSnapToGroundAtEnd)
tick(7)
check(scans==6)
tick(11)
check(#logs==1)
groups={group("Max",scene)}
tick(16)
check(groups[1].bSnapToGroundAtEnd==false and #logs==2)
tick(17,"WhatIf_Menu")
groups={group("Max",scene)}
tick(18)
check(groups[1].bSnapToGroundAtEnd==false and #logs==3)
FindAllOf,EObjectFlags=old_all,old_flags
return count
