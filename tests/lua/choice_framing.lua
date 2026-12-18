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
local controller_id,world_id=27,104
local player={IsValid=function()return true end,GetCurrentLanguage=function()return 'en' end,
    GetAddress=function()return controller_id end,
    GetWorld=function()return {IsValid=function()return true end,GetAddress=function()return world_id end,
        GetFName=function()return {ToString=function()return world end}end}end,Pawn={}}
local text=require('lang.en')
C.clock=function()return now end
C.text=function(key,p)
    if key=='choice_option' then return p.key..', '..p.text end
    return 'Choose: '..p.options
end
local owner={}
local env=setmetatable({choices=C,dialogue_scene=require('cutscenes.dialogue'),
    choice_history=history,choice_scene=owner,control=control,polarewind={album_step=function()end},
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
-- In Episode 4 the last few buttons of a conversation may not identify
-- the speaker. Only use the context of a successfully spoken prompt.
world='E4_5B';sample();C.clear('fixture')
local brooke=text.scene_e4_choice_brooke
local courtyard=text.scene_e4_choice_courtyard
check(offer({'Nathan.','End of the World Party.','Leave.','Kate.'}):find(text.scene_e4_choice_daniel,1,true),
    "Daniel under the tree")
hooks.ChooseSentense()
check(offer({'Go to the party.',"Don't go to the party."}):find(text.scene_e4_choice_daniel_reply,1,true),
    "Daniel in close-up at the invitation")
hooks.ChooseSentense()
check(offer({'Nathan.','Kate.','Leave.'}):find(text.scene_e4_choice_daniel,1,true),
    "the invitation cuts back to both of them")
hooks.ChooseSentense()
local daniel=offer({'Nathan.','Leave.'})
check(daniel:find(text.scene_e4_choice_daniel_kate,1,true),"Daniel's shirt is visible after the Kate topic")
before=#spoken
repeat_last()
check(#spoken==before+1 and spoken[#spoken]==daniel,"repeating a shared list keeps the closer shot")
hooks.ChooseSentense();C.set_all({},false);ready=true;sample();now=now+0.5;sample();ready=false
hooks.Destruct()
check(offer({'He asked you?','That makes sense.'}):find(text.scene_e4_choice_brooke_reply,1,true),
    "Brooke and Warren after the question about whales")
hooks.ChooseSentense()
check(offer({'Leave.','Drone.','Nathan.'}):find(text.scene_e4_choice_brooke_path,1,true),
    "the whale replies return to the path")
hooks.ChooseSentense()
local hill=offer({'Drone.','Leave.'})
check(hill:find(text.scene_e4_choice_brooke_nathan,1,true),"Nathan returns to Max against the slope")
before=#spoken
repeat_last()
check(#spoken==before+1 and spoken[#spoken]==hill,"Brooke's Nathan reply keeps the new shot")
hooks.ChooseSentense();C.set_all({},false);ready=true;sample();now=now+0.5;sample();ready=false
hooks.Destruct()
local club={'Vortex Club.','[Back]'}
offer(club)
hooks.ChooseSentense()
local warning=offer({'Animals.','People.','Leave.'})
check(warning:find(text.scene_e4_choice_samuel_warning,1,true),"the Vortex Club warning holds on Max")
before=#spoken
repeat_last()
check(#spoken==before+1 and spoken[#spoken]==warning,"the warning remains in a repeat")
hooks.ChooseSentense()
offer({'Vortex Club.','Rachel.','&#91;Back&#93;'})
hooks.ChooseSentense()
check(offer({'&#91;Back&#93;','Rachel.'}):find(text.scene_e4_choice_samuel_warning,1,true),
    "Samuel's warning with a remaining topic")
hooks.ChooseSentense()
offer(club)
hooks.ChooseSentense()
offer({'Arcadia Bay.','People.','Leave.'})
check(history.key=='scene_e4_choice_samuel',"taking Back keeps the topic open, without the warning")
hooks.ChooseSentense()
offer({'Destiny?','Kate bullied.'})
hooks.ChooseSentense()
check(offer({'[Back]','Nathan.'}):find(text.scene_e4_choice_samuel_kate,1,true),
    "the Kate question returns to a closer shot of Samuel")
hooks.ChooseSentense();C.set_all({},false);ready=true;sample();now=now+0.5;sample();ready=false
local topics={'Drone.','Nathan.','Whales.','Leave.'}
check(offer(topics):find(brooke,1,true),'Brooke introduced with her first full set of topics')
hooks.ChooseSentense()
local rest=offer({'Nathan.','Leave.'})
check(history.key=='scene_e4_choice_brooke' and rest:find('Nathan.',1,true)
    and not rest:find(brooke,1,true) and not rest:find(courtyard,1,true),
    'depleted topics retain Brooke without repeating the framing')
before=#spoken;repeat_last()
check(#spoken==before+1 and spoken[#spoken]==rest,'repeat accepts a shared follow-up while the view is live')
hooks.ChooseSentense()
check(offer({'Kate.','Leave.'}):find(courtyard,1,true),'incompatible speaker does not carry over')
hooks.ChooseSentense()
check(offer({'Recent events.','Kate.','Leave.'}):find(text.scene_e4_choice_grant,1,true),'Grant introduced')
hooks.ChooseSentense()
local last=offer({'Leave.'})
check(history.key=='scene_e4_choice_grant' and not last:find(courtyard,1,true),'Grant retained through last topic')
hooks.ChooseSentense();C.set_all({},false);ready=true;sample();now=now+0.5;sample();ready=false
check(offer({'Leave.'}):find(courtyard,1,true),'regaining control drops the speaker')
hooks.ChooseSentense();world='WhatIf_Menu';sample();world='E4_5B';sample()
queued=false;offer(topics);queued=true;hooks.ChooseSentense()
check(offer({'Nathan.','Leave.'}):find(courtyard,1,true),'failed output cannot supply a speaker')
hooks.ChooseSentense();world='WhatIf_Menu';sample();world='E4_5B';sample()
check(offer({'The Prescotts.','Principal Wells.'}):find(text.scene_e4_choice_grant_club,1,true),
    'Grant in close-up before the reply')
hooks.ChooseSentense()
local trees=offer({'Nathan.','Leave.'})
check(trees:find(text.scene_e4_choice_grant_trees,1,true),'Max in front of trees on return from the club replies')
before=#spoken;repeat_last()
check(#spoken==before+1 and spoken[#spoken]==trees,'repeat retains the right shot with two shared answers')
hooks.ChooseSentense();world='E4_8B';sample()
check(offer({'Trevor.','End Of The World.'}):find(text.scene_e4_choice_dana,1,true),'Dana introduced')
hooks.ChooseSentense()
local party=offer({'Sean Prescott.','Vortex Club.'})
check(history.key=='scene_e4_choice_dana' and not party:find(text.scene_e4_choice_pool,1,true),
    'party follow-up keeps Dana distinct from Luke')
hooks.ChooseSentense()
check(offer({'Dangerous.','No big deal.'}):find(text.scene_e4_choice_luke,1,true),'Luke introduced')
hooks.ChooseSentense()
local lamps=offer({'Sean Prescott.','Vortex Club.'})
check(lamps:find(text.scene_e4_choice_luke_reply,1,true),'Luke follow-up changes to a closer shot of Max')
before=#spoken;repeat_last()
check(#spoken==before+1 and spoken[#spoken]==lamps,'Luke follow-up remains stable on repeat')
hooks.Destruct();world='WhatIf_Menu';sample();world='E4_8B';sample()
check(offer({'Sean Prescott.','Vortex Club.'}):find(text.scene_e4_choice_pool,1,true),
    'world transition clears context for identical party topics')
hooks.ChooseSentense()
check(offer({'Business with Nathan.','None of your business.'}):find(text.scene_e4_choice_logan,1,true),
    'Logan first appears over the shoulder')
hooks.ChooseSentense()
local logan=offer({"You're a dick.",'Talk about what?'})
check(logan:find(text.scene_e4_choice_logan_reply,1,true),'Logan follow-up holds on Max in close-up')
repeat_last()
check(spoken[#spoken]==logan,'repeat retains the new shot')
-- Same remaining answers, different held shots. Exercise the sequence
-- observed at the dining table, including William's two nested menus.
hooks.Destruct();world='E4_2B';sample()
local function dining(name,labels)
    hooks.ChooseSentense()
    local line=offer(labels)
    local key="scene_e4_choice_william"..name
    check(history.key==key and line:find(text[key],1,true),"William framing "..key)
    local n=#spoken
    repeat_last()
    check(#spoken==n+1 and spoken[#spoken]==line,"William still on screen "..key)
end
dining("",{"Care room.","Chloe.","Joyce.","Leave."})
dining("_reply",{"Is she mad at me?","Glad you're here."})
dining("_chloe",{"Care room.","Joyce.","Leave."})
dining("_care",{"Joyce.","Leave."})
dining("",{"Crazy weather.","Rachel Amber.","Prescott Family.","[Back]"})
dining("_weather",{"Rachel Amber.","Prescott Family.","[Back]"})
dining("_prescott",{"Rachel Amber.","[Back]"})
hooks.ChooseSentense();C.set_all({},false);ready=true;sample();now=now+0.5;sample();ready=false
dining("",{"Joyce.","Leave."})
dining("_rachel",{"Crazy weather.","Prescott Family.","[Back]"})
dining("_weather",{"[Back]","Prescott Family."})
-- A checkpoint can recreate the world or its controller between polls.
-- A stale shot with the same map name must neither repeat nor change
-- the framing of a fresh conversation.
hooks.Destruct();world='E4_3E';sample()
local kate_topics={"Kate.","Nathan.","Leave."}
local reply={"She's a bitch.","She's insecure."}
check(offer(reply):find(text.scene_e4_choice_kate_reply,1,true),"Kate reply")
local at=#spoken
world_id=105
repeat_last()
check(#spoken==at,"a new visit cannot repeat a matching answer list from the old visit")
hooks.Destruct()
check(offer(kate_topics):find(text.scene_e4_choice_kate_topics,1,true),
    "checkpoint reload in the same hospital starts with Max and the balloon")
hooks.Destruct();controller_id=28
check(offer(kate_topics):find(text.scene_e4_choice_kate_topics,1,true),
    "the first shot is not suppressed after the controller changes")
hooks.Destruct()
offer(reply)
hooks.Destruct()
world_id=nil
sample()
world_id=105
check(offer(kate_topics):find(text.scene_e4_choice_kate,1,true),
    "a missing observation does not reset a continuing conversation")
StaticFindObject,RegisterHook=saved.StaticFindObject,saved.RegisterHook
FindAllOf=saved.FindAllOf
package.loaded['dialogue.choices']=saved.choices
print('Choice framing: '..count..' checks passed')
return count
