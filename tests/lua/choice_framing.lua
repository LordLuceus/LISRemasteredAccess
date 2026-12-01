-- Run the production announcement/control blocks and real choice callbacks.
-- No game objects are read outside the existing production paths.
package.path='src/?.lua;'..package.path
local saved={StaticFindObject=StaticFindObject,RegisterHook=RegisterHook,
    FindAllOf=FindAllOf,
    choices=package.loaded['dialogue.choices']}
RegisterHook=nil
package.loaded['dialogue.choices']=nil
local C=require('dialogue.choices')
C.configure_uncached({enabled=false})
local hooks={}
StaticFindObject=function()return {IsValid=function()return true end,GetAddress=function()return 123 end}end
RegisterHook=function(path,fn)hooks[path:match(':([^:]+)$')]=fn end
FindAllOf=function(name)
    assert(name=='BP_LiSDialogWidget_View_C')
    return {{IsValid=function()return true end,IsInViewport=function()return true end,IsVisible=function()return true end}}
end
local count=0
local function check(v,label)count=count+1;assert(v,label)end
local now,world,menu,focused,ready,queued=0,'E2_1B',false,true,false,true
local spoken,stops={},0
local history=require('dialogue.framing').new()
local control=require('core.control').new()
local player={IsValid=function()return true end,GetCurrentLanguage=function()return 'en' end,
    GetWorld=function()return {IsValid=function()return true end,
        GetFName=function()return {ToString=function()return world end}end}end,Pawn={}}
local text=require('lang.en')
C.clock=function()return now end
C.text=function(key,p)
    if key=='choice_option' then return p.key..', '..p.text end
    return 'Choose: '..p.options
end
local owner={}
local env=setmetatable({choices=C,dialogue_scene=require('cutscenes.dialogue'),
    choice_history=history,choice_scene=owner,control=control,
    scanner={controller=function()return player end},in_menu=function()return menu end,
    controls={using_gamepad=function()return false end},l10n={text=function(k)return text[k]end},
    speech={focused=function()return focused end,stop_owned=function()stops=stops+1 end},
    log=function()end,os={clock=function()return now end},
    require=function(name)
        assert(name=='nav.follow')
        return {ready=function()return ready,ready and nil or 'input_ignored' end}
    end},{__index=_G})
env.say=function(line,interrupt,who)
    if type(line)~='string' or line=='' then return false end
    spoken[#spoken+1]=line;env.last_speech=line;env.last_speech_owner=who
    return queued
end
env.speech.say=env.say
local f=assert(io.open('src/main.lua'));local source=f:read('a');f:close()
local function between(first,last)
    local a=assert(source:find(first,1,true),'missing start: '..first)
    check(not source:find(first,a+1,true),'unique production anchor: '..first)
    local b=assert(source:find(last,a+1,true),'missing end: '..last)
    return source:sub(a,b-1)
end
assert(load(between('function choice_scene.cancel()','cutscenes=require'), 'choice callbacks','t',env))()
local step=assert(load(between('local choice_install_tick=0','-- Prompts:')..'\nreturn choices_step','choice step','t',env))()
local sample=assert(load(between('            local state="unknown"','            autowalk.tick()'),'control sample','t',env))
local repeat_last=assert(load(between('local function repeat_last()','local room_tick,')..'\nreturn repeat_last','repeat','t',env))()
local function offer(answers)
    C.set_all(answers,false);now=now+0.2;step();return spoken[#spoken]
end
local samuel=text.scene_e2_choice_samuel
local full={'Animals.','Rachel.','Snow.','Talk later.'}
local shorter={'Animals.','Rachel.','Talk later.'}
check(offer(full):find(samuel,1,true),'first actual Samuel prompt includes framing')
check(type(hooks.ChooseSentense)=='function','production step installs real lifecycle callbacks')
hooks.ChooseSentense();sample();step()
check(C.options()==nil,'answer selected clears the current options')
check(not offer(shorter):find(samuel,1,true),'different answer list with same description stays quiet')
check(spoken[#spoken]:find('Animals.',1,true) and spoken[#spoken]:find('Rachel.',1,true),'all current answers still spoken')
repeat_last();check(not spoken[#spoken]:find(samuel,1,true),'repeat does not reinsert a suppressed description')
check(not C.current(false):find(samuel,1,true),'Home remains an answers-only readout')
hooks.Destruct();sample();step()
check(not offer({'Animals.','Talk later.'}):find(samuel,1,true),'view destruction between replies does not reset framing')
local taylor=text.scene_e2_choice_taylor
check(offer({'About your mom.','Leave.',"Let's not fight."}):find(taylor,1,true),'changed description is announced')
repeat_last();check(spoken[#spoken]:find(taylor,1,true),'repeat includes a description when it was in the announcement')
check(offer(full):find(samuel,1,true),'A to B to A describes the changed shot again')
-- Menu, unavailable controller/world reads and brief free-control candidates
-- must not masquerade as the end of a conversation.
hooks.ChooseSentense();menu=true;ready=true;sample();menu=false
world=nil;sample();world='E2_1B'
ready=false;sample();now=now+0.5;sample()
ready=true;now=now+0.1;sample();ready=false;now=now+0.1;sample()
check(not offer(shorter):find(samuel,1,true),'pause/loading and a transient control candidate preserve history')
hooks.ChooseSentense();ready=true;sample();now=now+0.5;sample()
check(control:has_control(),'real control tracker confirms return to free movement')
ready=false
check(offer(full):find(samuel,1,true),'new conversation after free movement gets its description')
-- A pending old control state must not erase history while replies are active.
sample();now=now+0.5;sample()
check(not offer(shorter):find(samuel,1,true),'control sampling with answers present retains description history')
hooks.ChooseSentense();world='WhatIf_Menu';sample();world='E2_1B';sample()
check(offer(full):find(samuel,1,true),'world transition resets history without needing free movement')
-- Same wording under different keys is still unchanged; failed output does not
-- count as a delivered description.
local h=require('dialogue.framing').new()
check(h:changed('E2_1B',samuel),'fresh wording differs')
h:remember(samuel);check(not h:changed('E2_1B',samuel),'comparison uses text rather than registration identity')
world='WhatIf_Menu';sample();world='E2_1B';sample();C.clear('fixture')
queued=false;offer(full);queued=true;hooks.ChooseSentense()
check(offer(shorter):find(samuel,1,true),'failed speech output does not consume the description')
world='WhatIf_Menu';sample();world='E2_1B';sample();C.clear('fixture')
focused=false;offer(full);focused=true;hooks.ChooseSentense()
check(offer(shorter):find(samuel,1,true),'unfocused prompt does not consume the description')
-- Episode 1 uses exactly the same suppression path.
world='E1_3A';C.clear('fixture')
local hayden=text.scene_choice_hayden
check(offer({'Vortex Club.','Nathan Prescott.',"Let's talk later."}):find(hayden,1,true),'Episode 1 first prompt still described')
hooks.ChooseSentense()
check(not offer({'Vortex Club.','Nathan Prescott.',"Let's talk later.",'Rachel.'}):find(hayden,1,true),'Episode 1 unchanged framing also stays quiet')
world='E2_1A';C.clear('fixture')
local juliet=offer({'Are you sure?','What about Victoria?','What about Zachary?'})
check(juliet:find('Juliet stands facing Max, waiting for her response.',1,true),'real Juliet registration speaks the corrected roles')
hooks.ChooseSentense();local before=#spoken;repeat_last()
check(#spoken==before,'expired owned framing cannot be repeated')
check(stops>0,'real callbacks still cancel expired owned speech')
StaticFindObject,RegisterHook=saved.StaticFindObject,saved.RegisterHook
FindAllOf=saved.FindAllOf
package.loaded['dialogue.choices']=saved.choices
print('Choice framing: '..count..' checks passed')
return count
