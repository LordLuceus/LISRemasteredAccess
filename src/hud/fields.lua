-- Blueprint classes can be recreated between two polls. Resolve each named
-- child on its current owner. Never retry through UObject's cached __index.
local M={log=function(_)end}
local NAME="__lisr_hud_resolve_v1"
local fields={
    ButterflyIcon_C={Switcher=true},
    NewFactIcon_C={Switcher=true},
    BP_Widget_HUD_View_C={Sender=true,UnreadCount=true,PhotoSMSSwitcher=true,
        NewDiaryInfo=true,TextBlock_Tolltip=true},
    BP_LiSTooltipsHigh_View_C={TextBlock_Tolltip=true},
    BP_LiSNotificationWidget_View_C={TextBlock_Notification=true},
    BP_LiSPromptWidget_View_C={SkipWordText=true,KeyText=true},
    BP_LiSLVLWidget_View_C={TextBlock_Button=true},
    BWFTutorial_Widget_C={WidgetSwitcher_TutoStep=true},
}
local reader,active
local reported={}
local function live(o)
    local f=EObjectFlags
    return o and o:IsValid() and not o:HasAnyFlags(f.RF_BeginDestroyed|f.RF_FinishDestroyed|
        f.RF_ClassDefaultObject|f.RF_ArchetypeObject)
end
local function resolve(owner,name)
    assert(active and owner==active.owner and name==active.name and active.thread==coroutine.running(),
        "outside HUD read")
    assert(rawget(_G,NAME)==resolve and live(owner),"invalid HUD owner")
    local class=owner:GetClass()
    local allowed=fields[class:GetFName():ToString()]
    assert(allowed and allowed[name],"wrong HUD class or field")
    local seen,found={}
    for _=1,16 do
        if not class or not class:IsValid() then break end
        local id=class:GetAddress()
        assert(not seen[id],"HUD class cycle")
        seen[id]=true
        class:ForEachProperty(function(p)
            if p:GetFName():ToString()~=name then return end
            assert(p:type()=="ObjectProperty" and p:GetClass():GetFName():ToString()=="ObjectProperty",
                "wrong HUD property type")
            found=p
            return true
        end)
        if found then break end
        class=class:GetSuperStruct()
    end
    assert(found,"missing HUD property")
    local a,p,o=owner:GetAddress(),found:GetAddress(),found:GetOffset_Internal()
    assert(a>0 and p>0 and o>0 and o%1==0 and o<=2147483647,"invalid HUD address")
    return a,p,o,2
end

function M.configure(provider)
    if not provider then
        local here=debug.getinfo(1,"S").source:gsub("^@",""):gsub("[^/\\]+$","")
        provider=package.loadlib(here:gsub("hud[/\\]$","").."lisr_reflection.dll","lisr_hud_read")
    end
    reader=provider
    if type(reader)~="function" then M.log("hud_reader_unavailable");return false end
    rawset(_G,NAME,resolve)
    return true
end

function M.get(owner,name)
    if active or not reader then return nil end
    active={owner=owner,name=name,thread=coroutine.running()}
    local ok,value,why=pcall(reader,owner,name)
    active=nil
    if ok and live(value) then return value end
    if (not ok or why) and not reported[name] then
        reported[name]=true
        M.log("hud_read_error "..name.." "..tostring(why or value))
    end
end
return M
