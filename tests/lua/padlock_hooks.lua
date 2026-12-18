-- Actual module callbacks: absence, early unready functions, partial registration,
-- first SpawnDigits, native dial changes, reopen and class reload. No game needed.
local count=0
local function check(ok,label)count=count+1;assert(ok,label)end
local view_path='/Game/Packages/Widgets/TimeTravel/BP_LiSPickLockWidget_View.BP_LiSPickLockWidget_View_C'
local graph='ExecuteUbergraph_BP_LiSPickLockWidget_View'
local submit='BndEvt__ButtonApply_K2Node_ComponentBoundEvent_1_MenuButtonPressed__DelegateSignature'
local names={'OpenMenuImplementable','SpawnDigits','DialFocused','Up Pressed','Down Pressed','Left Pressed','Right Pressed','Code_Touched','Apply','Confirm Pressed',submit,graph,'Exit','Cancel Pressed'}
local addresses,ready,callbacks,registered={},{},{},{}
for i,name in ipairs(names)do addresses[name]=i end
local notify,notifications,searches,reads,presences= nil,0,0,0,0
local available=false
local visible_view
-- This suite isolates construction timing. The separate uncached suite executes
-- the real typed resolver/provider against userdata, including class reloads.
local snapshot_reader={configure=function()return true end,configured=function()return true end}
local env=setmetatable({
    require=function(name)
        if name=='hud.padlock_view' then return snapshot_reader end
        return require(name)
    end,
    NotifyOnNewObject=function(class,callback)
        check(class=='/Script/LiS.LiSPickLockWidget','notification targets the native base')
        notifications=notifications+1;notify=callback
    end,
    StaticFindObject=function(path)
        searches=searches+1
        local name=path:match(':([^:]+)$');check(addresses[name]~=nil,'only expected padlock functions are searched')
        if not available then return nil end
        return{IsValid=function()return true end,GetAddress=function()return addresses[name]end}
    end,
    RegisterHook=function(path,callback)
        local name=path:match(':([^:]+)$')
        if not ready[name]then error('UFunction::Func: 0x0')end
        registered[name]=(registered[name]or 0)+1;callbacks[name]=callback
    end,
    FindAllOf=function(class)
        check(class=='BP_LiSPickLockWidget_View_C','presence uses the view class')
        presences=presences+1;return visible_view and{visible_view}or{}
    end,
},{__index=_G})
local P=assert(loadfile('src/hud/padlock.lua','t',env))()
local now=0;P.clock=function()return now end
P.text=function(key,p)
    if key=='padlock_code'then return p.digits end
    if key=='padlock_digit'then return p.value..':'..p.position..'/'..p.count end
    return key
end
P.start();P.start()
check(notifications==1 and searches==0,'startup registers once without any function search')
for _=1,20 do P.check_presence()end
check(presences==0,'inactive presence check does no engine lookup')
local opaque=setmetatable({},{__index=function()error('notification must not read the new object')end})
notify(opaque)
check(searches==#names and not next(callbacks),'absent class is harmless; no speculative hook')
available=true;notify(opaque)
check(not next(callbacks),'early unbound functions are not marked installed')
for _,name in ipairs(names)do ready[name]=name~='SpawnDigits'end
notify(opaque)
check(callbacks.OpenMenuImplementable~=nil and callbacks.SpawnDigits==nil,'partial readiness installs only ready functions')
ready.SpawnDigits=true;notify(opaque)
for _,name in ipairs(names)do check(registered[name]==1,'ready instance retries without duplicate hook: '..name)end
notify(opaque)
for _,name in ipairs(names)do check(registered[name]==1,'later notification is idempotent: '..name)end
local digits,texture={}
local v={Digit=-1,id=101,visible=true}
function v:GetAddress()return self.id end
function v:IsValid()return true end
function v:IsVisible()return self.visible end
function v:IsInViewport()return self.visible end
v.DigitWidgets_Array={ForEach=function(_,fn)
    reads=reads+1
    for i,value in ipairs(digits)do fn(i,{TextBlock_Digit={GetText=function()return{ToString=function()return value end}end}})end
end}
snapshot_reader.snapshot=function(view)
    local values={}
    view.DigitWidgets_Array:ForEach(function(i,d)values[i]=d.TextBlock_Digit:GetText():ToString()end)
    return true,{id=view:GetAddress(),digits=values,selected=view.Digit,texture=texture}
end
local background_reads=0
snapshot_reader.current_texture=function(view,id)
    if view:GetAddress()~=id then return end
    background_reads=background_reads+1
    return texture
end
check(reads==0,'installation never dereferences widget fields')
callbacks.OpenMenuImplementable(v)
check(not P.active(),'empty pre-spawn view does not invent opening digits')
digits={'0','0','0','0'};visible_view=v;callbacks.SpawnDigits(v);now=.11
local opening=P.due()
check(opening and opening:find('0, 0, 0, 0',1,true),'first SpawnDigits announces actual opening digits')
check(opening:find('padlock_no_selection',1,true),'first open preserves native unselected dial')
v.Digit=1;callbacks.DialFocused(v);now=.22
check(P.due()=='0:2/4','native focus change is spoken')
digits[2]='1';callbacks['Up Pressed'](v);now=.33
check(P.due()=='1:2/4','native dial value change is spoken')
P.check_presence();check(P.active(),'visible current view remains active')
callbacks['Cancel Pressed'](v);check(not P.active(),'native cancel clears state')
v.id=102;v.Digit=-1;callbacks.SpawnDigits(v);now=.44
check(P.due():find('0, 1, 0, 0',1,true),'reopening reads current digits rather than stale initial values')
v.visible=false;P.check_presence();check(not P.active(),'native removal without cancel clears state')
local before=presences;P.check_presence();check(presences==before,'inactive cleanup returns to zero lookups')
for _,name in ipairs(names)do addresses[name]=addresses[name]+100 end
notify(opaque)
for _,name in ipairs(names)do check(registered[name]==2,'class reload receives fresh hooks: '..name)end
v.visible=true;callbacks.SpawnDigits(v)
local next_view=setmetatable({id=103,Digit=-1},{__index=v})
digits={'0','0','0','0','0','0','0','0'}
callbacks.SpawnDigits(next_view);now=.55
check(P.due():find('0, 0, 0, 0, 0, 0, 0, 0',1,true),'new keypad takes ownership')
local previous_reads=reads
callbacks['Right Pressed'](v);callbacks.Apply(v);callbacks[graph](v);callbacks.Exit(v)
check(reads==previous_reads and background_reads==0 and P.active(),'old keypad cannot read or close the new keypad')
next_view.Digit=0;callbacks['Right Pressed'](next_view);now=.66
check(P.due()=='0:1/8','new keypad announces just the selected digit')
callbacks.Exit(next_view);check(not P.active(),'exit hook also clears state')

-- Replay the exact backgrounds independently of any digit values. A four-
-- wheel lock and Nathan's PIN use the same digit count and different art.
P.text=require('core.localization').text
local function display(name)
    texture='Texture2D /Game/Packages/Gameplay/Journey/TX_Picklock_E4/'..name..'.'..name
end
local function open(name,count,phrase)
    display(name)
    digits={}
    for i=1,count do digits[i]='0' end
    v.id=v.id+1;v.Digit=-1
    callbacks.SpawnDigits(v)
    now=now+.11
    local speech=P.due()
    check(speech:find(phrase,1,true) and speech:find('Code: 0, 0, 0',1,true),name..' context and live digits')
    check(P.current()==speech and P.due()==nil,name..' repeats on demand only')
end
local function result(name,phrase,terminal,event)
    display(name)
    local before=reads
    callbacks[event or 'Apply'](v)
    check(reads==before,name..' result never rereads the wheels')
    local speech=P.due()
    check(speech and speech:find(phrase,1,true) and not speech:find('Code:',1,true),name..' speaks just the result')
    check(P.current():find(phrase,1,true) and (P.current():find('Code:',1,true)==nil)==terminal,
        name..' repeat reflects whether digits are still editable')
    callbacks.Apply(v)
    check(not P.due(),name..' unchanged result stays quiet')
end
open('E4_3B_padlock_locked',4,'brass padlock')
callbacks.Apply(v)
check(not P.due(),'submitting alone implies no result')
result('E4_3B_padlock_Failed','stays shut',false,'Confirm Pressed')
display('E4_3B_padlock_locked');callbacks[graph](v)
check(not P.due() and P.current():find('brass padlock',1,true),'delayed image reset silently restores the lock')
result('E4_3B_padlock_Failed','stays shut',false,submit)
callbacks[graph](v);callbacks['Confirm Pressed'](v)
check(not P.due(),'nested callbacks for the same failure are silent')
local last=P.current()
texture=nil;callbacks[graph](v)
display('E4_6A_Failure');callbacks[graph](v)
check(not P.due() and P.current()==last,'missing or incompatible background preserves the prior display')
result('E4_3B_padlock_unlocked','shackle',true)
open('E4_3C_EnterPin',4,'Enter PIN')
v.Digit=0;digits[1]='6';callbacks['Up Pressed'](v);now=now+.11
check(P.due()=='6, digit 1 of 4.','editing avoids repeating the background')
result('E4_3C_EnterPin_Fail','PIN Incorrect',false)
result('E4_3C_PhoneLocked','Phone Locked',true)
open('E4_3C_EnterPuk',8,'Enter PUK')
result('E4_3C_EnterPuk_fail','PUK Incorrect',false)
result('E4_3C_PhoneUnlocked','red home screen',true)
open('E4_6A_Locked',3,'2, 4 and 5 keys are worn')
result('E4_6A_Failure','right light turns red',false,graph)
result('E4_6A_Success','left light turns green',true)
for _,source in ipairs({'poll','controller help'}) do
    open('E4_6A_Locked',3,'2, 4 and 5 keys are worn')
    display('E4_6A_Success');callbacks[graph](v)
    v.visible=false
    if source=='controller help' then P.observe_buttons(0x41);P.controller_help() end
    local closed=P.check_presence()
    check(closed and closed:find('left light turns green',1,true) and not P.active(),
        source..' preserves the confirmation seen just before the view hides')
    check(not P.check_presence() and not P.due(),'no stale result or digits after removal')
    v.visible=true
end
open('E4_6A_Locked',3,'2, 4 and 5 keys are worn')
display('E4_6A_Success');callbacks[graph](v);callbacks['Cancel Pressed'](v)
check(not P.check_presence() and not P.due(),'explicit cancellation drops the terminal image')
open('E4_3C_EnterPin',4,'Enter PIN')
display('E4_3C_EnterPin_Fail')
callbacks.Apply(v);callbacks.Exit(v)
check(not P.active() and not P.due(),'closing cancels an unspoken result')
local after_close=background_reads
callbacks.Apply(v);callbacks[graph](v);callbacks[submit](v);callbacks['Confirm Pressed'](v)
check(not P.active() and background_reads==after_close,'late submission callbacks cannot read or resurrect a closed view')
display('E4_3C_EnterPuk')
callbacks.SpawnDigits(v);now=now+.11
check(P.due():find('Combination lock, 4 digits',1,true),'inconsistent texture and wheel count use ordinary readout')
display('E4_3C_EnterPin')
texture=texture:gsub('TX_Picklock_E4','AnotherFolder')
callbacks.Exit(v);callbacks.SpawnDigits(v);now=now+.11
check(P.due():find('Combination lock, 4 digits',1,true),'a matching basename in another folder is insufficient')
callbacks.Exit(v)
print('Padlock construction hooks: '..count..' checks passed')
return count
