-- Execute the actual integration function, not a parallel model of its queue.
local f=assert(io.open('src/main.lua'));local source=f:read('*a');f:close()
local first=assert(source:find('local pending_notices,notice_world=',1,true))
local last=assert(source:find('local function tooltip_step()',first,true))
local count=0
local function check(ok,message)count=count+1;assert(ok,message)end
local function fixture()
    local state={menu=false,owned=true,name='E1_2A',id=42,lines={},spoken={}}
    local world={IsValid=function()return true end,GetAddress=function()return state.id end,
        GetFName=function()return{ToString=function()return state.name end}end}
    local env=setmetatable({
        scanner={controller=function()
            if state.missing then return nil end
            if state.error then error('transient controller failure')end
            return{GetWorld=function()return world end}
        end},
        icons={reset=function()state.resets=(state.resets or 0)+1 end,
            tick=function()local lines=state.lines;state.lines={};return lines end},
        sms={reset=function()state.message=nil end,
            tick=function()local message=state.message;state.message=nil;return message end},
        in_menu=function()return state.menu end,
        speech={has_owner=function()return state.owned end},
        world_draw_pending=function()return state.draw_pending end,
        say=function(text,interrupt)check(interrupt==false,'HUD delivery stays queued');state.spoken[#state.spoken+1]=text end,
        log=function()end,
    },{__index=_G})
    return state,assert(load(source:sub(first,last-1)..'\nreturn notices_step','HUD integration','t',env))()
end
local s,step=fixture()
s.owned=false;s.draw_pending=true;s.lines={'Consequences.'};step()
check(#s.spoken==0,'consequence waits while Draw is pending behind dialogue')
s.draw_pending=false;step();step()
check(#s.spoken==1 and s.spoken[1]=='Consequences.','consequence queues once after Draw')
s,step=fixture()
s.lines={'This action will have consequences.','New fact.','Saving.'};step()
check(#s.spoken==0,'all notices wait during narration')
s.menu=true;s.owned=false;step();step();check(#s.spoken==0,'pause never drains pending notices')
s.menu=false;step();step()
check(table.concat(s.spoken,'|')=='This action will have consequences.|New fact.|Saving.','pause retains all notices in order, exactly once')
s,step=fixture()
s.name='E4_3C';s.message='A message from Frank.';s.lines={'Saving.'};step()
check(#s.spoken==0 and not s.message,'a one-shot message waits through narration')
s.menu=true;s.owned=false;step()
s.menu=false;step();step()
check(table.concat(s.spoken,'|')=='A message from Frank.|Saving.','the message and icon queue once in observation order')
for _,kind in ipairs({'missing','error'})do
    s,step=fixture();s.lines={'Saving.'};step();s[kind]=true;step();s[kind]=false;s.owned=false;step()
    check(#s.spoken==1,kind..' world observation does not discard a queued event')
end
for _,transition in ipairs({'main menu','other map','same-map reload'})do
    s,step=fixture();s.lines={'Old notice'};s.message='Old message';step()
    if transition=='main menu'then s.name='WhatIf_Menu';s.menu=true
    elseif transition=='other map'then s.name='E1_3A';s.id=43
    else s.id=43 end
    step();s.menu=false;s.name='E1_2A';s.owned=false;step()
    check(#s.spoken==0,transition..' drops old-session notices')
    s.lines={'New notice'};step();check(s.spoken[1]=='New notice',transition..' does not disable future notices')
end
do
    local begin=assert(source:find("local last_prompt,last_button",1,true))
    local finish=assert(source:find("-- Ending nightmare guide",begin,true))
    local walking,button,activity,reading=true,"Leave The Party, Space",nil,false
    local history={}
    local env=setmetatable({
        control_world="E4_8B",in_menu=function()return false end,
        autowalk={walking=function()return walking end},
        board={active=function()return reading end},
        tooltip={prompt=function()return activity end,button_prompt=function()return button end},
        say=function(text,interrupt)history[#history+1]={text,interrupt}end,log=function()end,
    },{__index=_G})
    local poll=assert(load(source:sub(begin,finish-1).."\nreturn prompt_step","HUD prompts","t",env))()
    poll()
    check(#history==0,"autowalk arrival should not clip the party exit")
    walking=false
    poll();poll()
    check(#history==1 and history[1][1]==button and history[1][2],"announce the party button once at Chloe")
    button=nil;poll()
    walking=true;button="Leave The Party, Space";poll();button=nil;poll()
    walking=false;poll()
    check(#history==1,"discard a party button which disappeared while walking")
    walking=true;env.control_world="E3_3A";button="Leave The Swimming Pool, A";poll()
    check(#history==2 and history[2][2],"other worlds retain their immediate level prompts")
    env.control_world="E4_3C";button=nil;activity="Quit, Space";reading=true;poll()
    check(#history==3 and history[3][2]==false,"Quit queues behind the first clue")
end
print('HUD notification queue: '..count..' checks passed')
return count
