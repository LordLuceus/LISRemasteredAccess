package.path='src/?.lua;'..package.path
local old_notify,old_find,old_register,old_find_all=NotifyOnNewObject,StaticFindObject,RegisterHook,FindAllOf
local old_view,old_padlock=package.loaded['hud.padlock_view'],package.loaded['hud.padlock']
-- Reducer/help tests use copied snapshots. Real fresh-property userdata and
-- registered callback coverage lives in padlock_uncached.lua.
package.loaded['hud.padlock_view']={configured=function()return true end,configure=function()return true end,
    snapshot=function(view)
        local digits={}
        view.DigitWidgets_Array:ForEach(function(i,p)
            digits[i]=p:get().TextBlock_Digit:GetText():ToString()
        end)
        return true,{id=view:GetAddress(),digits=digits,selected=view.Digit}
    end}
package.loaded['hud.padlock']=nil
local p=require('hud.padlock')
local l=require('core.localization')
p.text=l.text
local now=0;p.clock=function()return now end
local n=0
local function eq(a,b)assert(a==b,tostring(a)..' ~= '..tostring(b));n=n+1 end
local function due(gamepad)now=now+0.11;return p.due(gamepad)end
-- Recorded native states, 9 Nov: initial -1, then 0..3; D and A wrap.
eq(p.update(1,{'0','0','0','0'},-1,'OpenMenuImplementable'),true)
eq(p.due(false),nil)
local initial=due(false)
eq(initial:find('No digit selected.',1,true)~=nil,true)
eq(initial,'Combination lock, 4 digits. Code: 0, 0, 0, 0. No digit selected.')
eq(p.help(false),l.text('padlock_keyboard'))
eq(p.help(false):find('Home',1,true)~=nil,true)
eq(p.help(true),l.text('padlock_controller'))
eq(p.help(true):find('D-pad or left stick',1,true)~=nil,true)
eq(p.help(true):find('A applies; B goes back.',1,true)~=nil,true)
eq(p.help(true):find('Home',1,true),nil)
eq(p.help(true):find('W and S',1,true),nil)
eq(p.current(),'Code: 0, 0, 0, 0. No digit selected.')
eq(p.update(1,{'0','0','0','0'},-1,'SpawnDigits'),false)
eq(due(false),nil)
do
    local function texture(name)
        return "Texture2D /Game/Packages/Gameplay/Journey/TX_Picklock_E4/"..name.."."..name
    end
    p.update(3,{'0','1','0'},1,'Up Pressed',texture('E4_6A_Locked'))
    local current=p.reread()
    eq(current:find('1, digit 2 of 3.',1,true)~=nil,true)
    eq(due(false),nil)
    p.update(3,{'0','1','0'},1,'Apply',texture('E4_6A_Failure'))
    eq(p.reread(),l.text('padlock_bunker_failed')..' Code: 0, 1, 0. 1, digit 2 of 3.')
    eq(due(false),nil)
    p.update(1,{'0','0','0','0'},-1,'OpenMenuImplementable')
    due(false)
end
local records={
 {0,{'0','0','0','0'},'0, digit 1 of 4.'},
 {0,{'9','0','0','0'},'9, digit 1 of 4.'},
 {1,{'9','0','0','0'},'0, digit 2 of 4.'},
 {1,{'9','1','0','0'},'1, digit 2 of 4.'},
 {2,{'9','1','0','0'},'0, digit 3 of 4.'},
 {2,{'9','1','1','0'},'1, digit 3 of 4.'},
 {3,{'9','1','1','0'},'0, digit 4 of 4.'},
 {3,{'9','1','1','1'},'1, digit 4 of 4.'},
 {0,{'9','1','1','1'},'9, digit 1 of 4.'},
 {3,{'9','1','1','1'},'1, digit 4 of 4.'},
}
for _,r in ipairs(records) do eq(p.update(1,r[2],r[1],'recorded'),true);eq(due(false),r[3]) end
eq(p.current(),'Code: 9, 1, 1, 1. 1, digit 4 of 4.')
p.clear('cancel');eq(p.active(),false);eq(p.current(),nil);eq(due(false),nil)
eq(p.help(false),nil);eq(p.help(true),nil)
p.update(2,{'0','0','0','0'},-1,'reopen')
local controller=due(true)
eq(controller,initial)
eq(controller:find('A and D',1,true),nil)
eq(controller:find('Home',1,true),nil)
eq(p.current(),'Code: 0, 0, 0, 0. No digit selected.')
eq(p.update(2,{'0','0','0','0'},4,'invalid'),false)
eq(p.current(),nil)
eq(p.update(2,{'0','bad','0','0'},0,'invalid'),false)
eq(due(false),nil)
p.update(2,{'1','0','0','0'},0,'pending');p.clear('closed');eq(due(false),nil)
-- Native adapter: hooks use the owning callback, and metadata creation only
-- installs hooks. A fake object explodes on any access after callback return.
local hooks,notify={},nil
function NotifyOnNewObject(path,cb)eq(path,'/Script/LiS.LiSPickLockWidget');notify=cb end
function StaticFindObject()return {IsValid=function()return true end,GetAddress=function()return 5 end}end
function RegisterHook(path,cb)hooks[path]=cb end
p.start();notify();p.install()
local live=true
local fields={Digit=0,GetAddress=function()assert(live);return 10 end,IsValid=function()return live end,DigitWidgets_Array={}}
function fields.DigitWidgets_Array:ForEach(fn)
    assert(live)
    for i=1,4 do fn(i,{get=function()return {TextBlock_Digit={GetText=function()assert(live);return {ToString=function()return '0'end}end}}end}) end
end
local view=setmetatable({},{__index=function(_,k)assert(live,'cached object accessed');return fields[k]end})
local prefix='/Game/Packages/Widgets/TimeTravel/BP_LiSPickLockWidget_View.BP_LiSPickLockWidget_View_C:'
hooks[prefix..'OpenMenuImplementable']({get=function()return view end})
live=false;eq(p.current(),'Code: 0, 0, 0, 0. 0, digit 1 of 4.');due(false)
live=true;hooks[prefix..'Exit'](view);live=false;eq(p.current(),nil)
p.update(10,{'0','0','0','0'},0,'open')
function FindAllOf()return {}end
p.check_presence();eq(p.active(),false);eq(due(false),nil)
eq(p.help(true),nil)
p.update(10,{'0','0','0','0'},0,'open')
function FindAllOf()error('unavailable native view')end
p.check_presence();eq(p.active(),false)
eq(p.help(false),nil)
-- Existing controller help chord remains available with gameplay disabled.
local pad=require('scanner.pad').new()
pad:update(0,false,0)
pad:update(0x40,false,1)
eq(table.concat(pad:update(0x41,false,2),','),'help')
-- Early class-default construction has metadata but no bound function yet.
-- Failed registrations must be retried, not permanently marked installed.
package.loaded['hud.padlock']=nil
local retry=require('hud.padlock')
local attempts,messages=0,{}
retry.log=function(s)messages[#messages+1]=s end
function RegisterHook()attempts=attempts+1;error('UFunction::Func: 0x0')end
local events=14
retry.install();eq(attempts,events);eq(#messages,events)
retry.install();eq(attempts,2*events);eq(#messages,events)
function RegisterHook()attempts=attempts+1 end
retry.install();eq(attempts,3*events)
retry.install();eq(attempts,3*events)
-- Exercise the actual shared F1/controller-help dispatcher without booting
-- main.lua or touching game objects. Closing must restore ordinary help.
local f=assert(io.open('src/main.lua','r'));local source=f:read('*a');f:close()
local body=assert(source:match('local function show_help%(from_pad%)%s*\n(.-)\nend'))
local gamepad,closed,heard,checks=false,false,nil,0
local show=assert(load('return function(from_pad) '..body..' end','@show_help_test','t',{
    take_lock_result=function()checks=checks+1;if closed then p.clear('hidden') end end,
    padlock={help=p.help,active=p.active},
    control={suppressed=false},board_command=function()return false end,
    controls={using_gamepad=function()return gamepad end},
    keybindings={active=false},picture={active=function()return false end},
    help={speech=function(g)return g and 'general controller help' or 'general keyboard help' end},
    say=function(t,interrupt)eq(interrupt,true);heard=t end,
}))()
p.update(10,{'0','0','0','0'},-1,'help-test')
show();eq(heard,l.text('padlock_keyboard'))
show(true);eq(heard,l.text('padlock_controller'))
gamepad=true;show();eq(heard,l.text('padlock_controller'))
closed=true;show();eq(heard,'general controller help')
gamepad=false;show();eq(heard,'general keyboard help')
eq(checks,5)
-- Help and native Up can arrive in either order. Exercise the real controller
-- decoder as well as the reader; snapshots stay current even when speech loses
-- priority to the help gesture. No speech-length timer masks later edits.
local function start_lock()
    p.clear('test');p.observe_buttons(0)
    p.update(20,{'0','0','0','0'},0,'OpenMenuImplementable');due(false)
end
local function edit(value,event)
    p.update(20,{tostring(value),'0','0','0'},0,event or 'Up Pressed')
end
for _,order in ipairs({'before','after'}) do
    start_lock()
    local decoder=require('scanner.pad').new()
    decoder:update(0,false,now);decoder:update(0x40,false,now)
    if order=='before' then edit(1);now=now+0.2 end
    p.observe_buttons(0x41)
    local commands=decoder:update(0x41,false,now)
    eq(table.concat(commands,','),'help')
    for _,cmd in ipairs(commands) do
        if cmd=='help' then p.controller_help();eq(p.help(true),l.text('padlock_controller')) end
    end
    if order=='after' then edit(1) end
    eq(due(true),nil)
    eq(p.current(),'Code: 1, 0, 0, 0. 1, digit 1 of 4.')
    edit(2);eq(due(true),nil) -- held-Up repeats
    p.observe_buttons(0x1) -- release L3 first; Up still belongs to help
    edit(3);eq(due(true),nil)
    edit(2,'Down Pressed');eq(due(true),'2, digit 1 of 4.')
    p.observe_buttons(0) -- release Up; next deliberate edit speaks immediately
    edit(4);eq(due(true),'4, digit 1 of 4.')
end
start_lock();p.controller_help();p.observe_buttons(0x40) -- Up released first
edit(1);eq(due(true),'1, digit 1 of 4.')
p.controller_help();p.observe_buttons(-1) -- disconnect cannot leave it muted
edit(2);eq(due(true),'2, digit 1 of 4.')
p.controller_help();p.clear('Exit')
p.update(21,{'0','0','0','0'},-1,'OpenMenuImplementable')
eq(due(true),initial)
-- Repeat and the native keypad can both see Right. Preserve the final
-- selection after the repeated line irrespective of callback order.
do
    local texture="Texture2D /Game/Packages/Gameplay/Journey/TX_Picklock_E4/"
    local function move(cursor,event,name)
        local image=name or "E4_6A_Locked"
        p.update(23,{'2','3','1'},cursor,event or 'Right Pressed',texture..image..'.'..image)
    end
    for _,order in ipairs({'before','after'}) do
        p.clear('test');p.observe_buttons(0)
        move(-1,'SpawnDigits')
        eq(due(true):find(l.text('padlock_bunker'),1,true),1)
        local decoder=require('scanner.pad').new()
        decoder:update(0x40,false,now)
        if order=='before' then move(0) end
        p.observe_buttons(0x48)
        eq(table.concat(decoder:update(0x48,false,now),','),'repeat')
        p.controller_repeat()
        if order=='after' then move(0) end
        eq(due(true),nil)
        p.observe_buttons(0x08)
        move(1)
        eq(due(true),nil)
        p.observe_buttons(0)
        local text,interrupt=due(true)
        eq(text,'3, digit 2 of 3.')
        eq(interrupt,false)
        eq(due(true),nil)
        move(2)
        text,interrupt=due(true)
        eq(text,'1, digit 3 of 3.')
        eq(interrupt~=false,true)
    end
    p.controller_repeat();move(0);move(0,'Apply','E4_6A_Success')
    eq(p.due(),l.text('padlock_bunker_open'))
    p.observe_buttons(-1)
    eq(due(true),nil)
end
-- Up alone, and Up THEN L3, must remain ordinary native edits.
start_lock()
local reverse=require('scanner.pad').new()
reverse:update(0,false,now);reverse:update(0x1,false,now)
p.observe_buttons(0x41)
eq(#reverse:update(0x41,false,now),0)
edit(1);eq(due(true),'1, digit 1 of 4.')
local loop=assert(source:match('LoopInGameThreadWithDelay%(50,function%(%)\n(.*)'))
eq(assert(loop:find('pad_step()',1,true))<assert(loop:find('padlock.due()',1,true)),true)
eq(source:find('elseif cmd=="help" then padlock.controller_help();show_help(true)',1,true)~=nil,true)
print('padlock reader: '..n..' checks passed')
package.loaded['hud.padlock_view'],package.loaded['hud.padlock']=old_view,old_padlock
NotifyOnNewObject,StaticFindObject,RegisterHook,FindAllOf=old_notify,old_find,old_register,old_find_all
return n
