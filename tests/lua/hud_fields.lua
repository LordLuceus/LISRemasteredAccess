local count=0
local function check(ok,msg)
    assert(ok,msg)
    count=count+1
end
local env=setmetatable({EObjectFlags={RF_BeginDestroyed=1,RF_FinishDestroyed=2,
    RF_ClassDefaultObject=4,RF_ArchetypeObject=8}},{__index=_G})
env._G=env
local fields=assert(loadfile("src/hud/fields.lua","t",env))()
local function name(s)return {ToString=function()return s end} end
local function object(id)
    return {IsValid=function()return true end,HasAnyFlags=function(self,f)return ((self.flags or 0)&f)~=0 end,
        GetAddress=function()return id end}
end
local w,child,class=object(1),object(2),object(3)
local prop=object(4)
local offset=32
local kind="ObjectProperty"
function w:GetClass()return class end
function class:GetFName()return name("NewFactIcon_C") end
function class:ForEachProperty(fn)fn(prop)end
function prop:GetFName()return name("Switcher") end
function prop:type()return kind end
function prop:GetClass()return {GetFName=function()return name(kind)end} end
function prop:GetOffset_Internal()return offset end
local calls=0
local observed
local function native(owner,key)
    local a,p,o,t=env.__lisr_hud_resolve_v1(owner,key)
    assert(a==1 and p==4 and t==2)
    calls=calls+1
    observed=o
    return child
end
check(fields.configure(native),"configure HUD reader")
check(fields.get(w,"Switcher")==child and observed==32,"current icon switcher")
offset=80
check(fields.get(w,"Switcher")==child and observed==80,"same class address resolves new offset")
check(not pcall(env.__lisr_hud_resolve_v1,w,"Switcher"),"resolver confined to call")
check(not fields.get(w,"Sender"),"cross-class access rejected")
kind="IntProperty"
check(not fields.get(w,"Switcher"),"wrong metadata rejected")
kind="ObjectProperty"
w.flags=2
check(not fields.get(w,"Switcher") and calls==2,"destroying owner rejected")
w.flags=0
child.flags=1
check(not fields.get(w,"Switcher"),"destroying child rejected")
child.flags=0
check(fields.get(w,"Switcher")==child,"failure releases scope")
return count
