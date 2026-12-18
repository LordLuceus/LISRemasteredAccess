-- Execute the real entry point with engine/services replaced by inert fakes.
-- This checks actual Home/Read-mode wiring, not just strings in source.
package.path='src/?.lua;'..package.path
local checks=0
local function check(v,label)checks=checks+1;assert(v,label)end
local bound,modules,spoken,requested={},{},{},{}
local current_page,current_menu=nil,nil
local buttons,game_loop=0,nil
local logs={}
local real_require=require
local function stub()
    local s=setmetatable({},{__index=function()return function()end end})
    s.new=function()return s end;s.cursor=s.new
    return s
end
local function fake_require(name)
    if name=='LISNavRequest' then return {} end
    if modules[name] then return modules[name] end
    local s
    if name=='core.localization' or name=='core.text' or name=='core.help' or name=='descriptions.reader' or name=='scanner.pad' or name=='menus.tracker' then
        s=real_require(name)
    elseif name=='hud.viewer' then
        s=real_require(name)
        s.current=function()return current_page end
    else s=stub() end
    modules[name]=s
    return s
end
local speech=fake_require('core.speech')
speech.status=function()return 'offline test' end
speech.say=function(t)spoken[#spoken+1]=t end
speech.pad=function()return buttons end
local key_mask=0
speech.keys=function()return key_mask end
local keys=real_require('core.keys').new()
local bind=keys.bind
function keys:bind(key,mods,fn,opts)
    bound[key..':'..mods]=fn
    bind(self,key,mods,fn,opts)
end
modules['core.keys']={new=function()return keys end}
local picture=fake_require('descriptions.picture')
picture.request=function(page)requested[#requested+1]=page end
picture.automatic=function(page)requested[#requested+1]='auto:'..page.key;return true end
picture.active=function()return current_page~=nil end
fake_require('menus.main_menu').snapshot=function()return current_menu end
fake_require('menus.keybindings').active=false
local stats=assert(loadfile('src/menus/choice_stats.lua'))()
local stats_page,swap_poll
stats.page=function()return stats_page end
modules['menus.choice_stats']=stats
fake_require('cutscenes.runtime').active=false
fake_require('cutscenes.scene').active=false
fake_require('cutscenes.scene').new=function(o)local s=fake_require('cutscenes.scene');s.o=o;return s end
fake_require('hud.padlock').active=function()return false end
local padlock_starts,padlock_installs,padlock_presence=0,0,0
fake_require('hud.padlock').start=function()padlock_starts=padlock_starts+1 end
fake_require('hud.padlock').install=function()padlock_installs=padlock_installs+1 end
fake_require('hud.padlock').check_presence=function()padlock_presence=padlock_presence+1 end
fake_require('hud.icons').tick=function()return {} end
fake_require('scenes.junkyard_shooting').tick=function()return {} end
fake_require('scenes.principal_office').tick=function()return {} end
local auto_look
fake_require('descriptions.world_looks').new=function()
    return function(_,_,say)
        if auto_look then
            say(auto_look,false,function()end)
            auto_look=nil
        end
    end
end
fake_require('core.controls').using_gamepad=function()return false end
local Key=setmetatable({F5=0x74},{__index=function(t,k)rawset(t,k,k);return k end})
local env=setmetatable({require=fake_require,Key=Key,ModifierKey={CONTROL=1,SHIFT=2},
    pcall=function(fn,...)
        local args=table.pack(...)
        return xpcall(function()return fn(table.unpack(args,1,args.n))end,debug.traceback)
    end,
    print=function(line)logs[#logs+1]=tostring(line)end,
    LoopInGameThreadWithDelay=function(ms,fn)
        if ms==50 then game_loop=fn elseif ms==100 then swap_poll=fn end
        return 1
    end,
    CancelDelayedAction=function()end,RegisterHook=function()end,FindAllOf=function()return {} end},
    {__index=_G})
env._G=env
assert(loadfile('src/main.lua','t',env))()
check(padlock_starts==1 and padlock_installs==0,'padlock hooks start through construction notifications only')
check(bound['116:none']==nil,'extra F5 binding removed')
check(bound['ENTER:none']==nil and bound['RETURN:none']==nil,'native Enter is not intercepted or reimplemented')
local home,repeat_last=bound['HOME:none'],bound['HOME:ctrl']
local editor=fake_require('menus.keybindings')
editor.active=true
local directions={}
editor.move=function(d,column)
    directions[#directions+1]={d,column}
    return {screen='keybinds@test',index=#directions,label='Quick Undo',value='U'},'screen=keybinds'
end
bound['S:none']();bound['W:none']();bound['A:none']();bound['D:none']()
check(directions[1][1]==1 and directions[2][1]==-1,'S/W move between actions')
check(directions[3][1]==0 and directions[3][2]==1 and directions[4][2]==2,'A/D select primary/secondary')
check(spoken[#spoken]=='Quick Undo, U','editor movement announces the selected native binding immediately')
bound['PAGE_DOWN:none']();bound['PAGE_UP:none']()
check(#directions==4,'Page keys no longer navigate the editor')
editor.active=false
bound['W:none']();bound['S:none']();bound['A:none']();bound['D:none']()
check(#directions==4,'WASD mod handlers do nothing outside the editor')
check(type(home)=='function' and type(repeat_last)=='function','contextual Home and literal repeat remain distinct')
do
    local lock=fake_require('hud.padlock')
    local poll=lock.check_presence
    lock.check_presence=function()return 'The keypad turns green.' end
    home()
    check(spoken[#spoken]=='The keypad turns green.', 'Home preserves the result when the keypad just closed')
    bound['F1:none']()
    check(spoken[#spoken]:find('The keypad turns green. ',1,true)==1,
        'help includes a final keypad result returned between ordinary polls')
    lock.check_presence=poll
    local reread,active=lock.reread,lock.active
    lock.active=function()return true end
    lock.reread=function()return 'The complete code.' end
    home()
    check(spoken[#spoken]=='The complete code.', 'Home acknowledges pending digits with the full readout')
    lock.active,lock.reread=active,reread
end
-- The book can change between the twice-a-second menu polls. Exercise
-- the actual Home and Down handlers against the live page at each edge.
do
    local en=real_require('lang.en')
    stats.language=function()return 'en' end
    local major={episode='Dark Room',world=true,major=true,decisions={
        {{text="You accepted Chloe's request.",pct='65'},{text="You refused Chloe's request.",pct='35'}},
        {{text='You let Warren beat up Nathan.'},{text='You stopped Warren from beating up Nathan.'}},
    }}
    local spinner={episode='Dark Room',world=true,major=false,loading=true,decisions={}}
    local minor={episode='Dark Room',world=true,major=false,decisions={
        {{text='You saved the blue jay.'},{text='You let the blue jay die.'}},
        {{text="You found David's code."},{text="You got David's files in another way."}},
    }}
    local function poll(page)
        stats_page=page
        for _=1,10 do game_loop() end
    end
    for _,key in ipairs({'HOME:none','DOWN_ARROW:none'}) do
        poll(major)
        check(spoken[#spoken]:find(en.stats_e4_chloe,1,true),'start on the illustrated major choice')
        stats_page=spinner
        local before=#spoken
        bound[key]()
        check(#spoken==before+1 and spoken[#spoken]:find(en.stats_loading,1,true)
            and not spoken[#spoken]:find('percent',1,true),key..' suppresses stale outcomes behind the spinner')
        if key=='HOME:none' then
            local loading=spoken[#spoken]
            repeat_last()
            check(#spoken==before+2 and spoken[#spoken]==loading,'Ctrl Home repeats the loading notice without old results')
        end
        poll(spinner)
        stats_page=minor
        before=#spoken
        bound[key]()
        check(#spoken==before+1 and (spoken[#spoken]:find(en.stats_e4_jay,1,true)
            or (key=='DOWN_ARROW:none' and spoken[#spoken]:find(en.stats_e4_locker,1,true))),
            key..' reads the new minor photo as soon as the spinner clears')
        if key=='HOME:none' then
            local result=spoken[#spoken]
            poll(minor)
            repeat_last()
            check(#spoken==before+2 and spoken[#spoken]==result,'Ctrl Home retains the new photo that Home read before the poll')
        end
    end
    -- The regular poll can see Friends 50 ms before the swap callback.
    poll(major)
    for _=1,9 do game_loop() end
    local before,swapped=#spoken,false
    stats.swap=function()swapped=true;return true end
    bound['SPACE:none']()
    stats_page={episode='Dark Room',world=false,major=true,decisions=major.decisions}
    game_loop();game_loop()
    if swap_poll then swap_poll() end
    check(swapped and #spoken==before+1 and spoken[#spoken]:find(en.stats_friends,1,true)
        and spoken[#spoken]:find(en.stats_e4_chloe,1,true),'Space reads the new stats mode and photo once')
    stats_page=nil
    for _=1,9 do game_loop() end
    -- Replay real held keys and controller polling across loading and
    -- dismissal, including a new press just after the spinner disappears.
    local beat=0
    env.os={clock=function()return beat/20 end}
    local function step(count)
        for _=1,count do beat=beat+1;game_loop() end
    end
    for _,device in ipairs({'keyboard','controller'}) do
        local function press(direction)
            buttons,key_mask=0,0
            if not direction then return end
            if device=='controller' then buttons=direction<0 and 1 or 2
            else key_mask=1<<(keys.slot[direction<0 and Key.UP_ARROW or Key.DOWN_ARROW]-1) end
        end
        stats_page=major;step(20)
        local first=#spoken
        stats_page=spinner;press(1);step(20)
        check(#spoken==first+1 and spoken[#spoken]==en.stats_loading,device..' held Down announces loading once')
        stats_page=minor;step(20)
        check(#spoken==first+2 and spoken[#spoken]:find(en.stats_e4_jay,1,true),
            device..' held Down cannot advance past the first new picture')
        press();step(1);press(1);step(12)
        check(spoken[first+3]:find(en.stats_e4_locker,1,true) and spoken[#spoken]==en.journal_last,
            device..' fresh Down navigates and repeats normally')
        press();step(7)
        stats_page=spinner;press(-1);step(18)
        check(#spoken==first+5 and spoken[#spoken]==en.stats_loading,device..' held Up announces loading once')
        press();step(2)
        stats_page=major;press(1);step(1)
        check(#spoken==first+6 and spoken[#spoken]:find(en.stats_e4_chloe,1,true),
            device..' release during loading allows a fresh press on the first visible beat')
        stats_page=spinner;step(9)
        local paused=#spoken
        stats_page=minor;step(20)
        check(#spoken==paused+1 and spoken[#spoken]:find(en.stats_e4_jay,1,true),
            device..' a hold begun before the spinner cannot skip the next photo')
        stats_page=spinner;press(-1);step(2)
        stats_page=nil;press();step(10)
        stats_page=major;step(20);press(-1);step(1)
        check(spoken[#spoken]==en.journal_first,device..' a release while hidden permits fresh navigation after reopening')
        stats_page=nil;press();step(7)
    end
    env.os=nil
end
-- A manual read can arrive after moving to another card but before the
-- normal menu poll. The player should hear the full card once.
do
    local en=real_require('lang.en')
    local function poll()for _=1,10 do game_loop() end end
    current_menu={screen='chapters@AB#3',index='8:2',label='Episode 4: Hospital',photo=en.chapter_e4_hospital}
    poll()
    current_menu={screen='chapters@AB#3',index='9:2',label='Episode 4: Dormitories',photo=en.chapter_e4_dormitories}
    local before=#spoken
    home();poll()
    local dorm='Episode 4: Dormitories, '..en.chapter_e4_dormitories
    check(#spoken==before+1 and spoken[#spoken]==dorm,'Home before the next poll reads the new chapter just once')
    repeat_last()
    check(spoken[#spoken]==dorm,'Ctrl Home remembers the chapter just read')
    current_menu.value='1/1 Collected'
    before=#spoken
    home();poll()
    check(#spoken==before+1 and spoken[#spoken]=='Episode 4: Dormitories, 1/1 Collected, '..en.chapter_e4_dormitories,
        'Home includes a newly visible count without a second count announcement')
    current_menu={screen='episodes@AC#3',index=0,context='Episode 4: Dark Room',label='Continue',photo=en.chapter_e4_cover}
    before=#spoken
    home();poll()
    check(#spoken==before+1 and spoken[#spoken]=='Episode 4: Dark Room, Continue, '..en.chapter_e4_cover,
        'Home on entering the episode preserves the heading and reads the cover once')
    current_menu.index=1;current_menu.label='Restart'
    before=#spoken
    home();poll()
    check(#spoken==before+1 and spoken[#spoken]=='Restart, '..en.chapter_e4_cover,
        'Home on a new action includes the cover even when automatic navigation would omit it')
    current_menu=nil;poll()
end
-- The reader must get the live owner from main, including when a native
-- text version loads one menu poll after the automatic image description.
do
    local old_say,old_owned=speech.say,speech.has_owner
    local owner,spoken_owner,queued={}
    speech.say=function(text,interrupt,who)
        spoken_owner=who
        if not interrupt then queued=text end
    end
    speech.has_owner=function()return spoken_owner~=nil end
    current_page={id=51,index=1,count=1,text='',reading=false,key='51:1:image'}
    for _=1,10 do game_loop() end
    picture.on_described(51,1,false,false,owner)
    picture.say('A photograph.',owner)
    current_page.text='Letter.';current_page.key='51:1:image:letter'
    for _=1,10 do game_loop() end
    check(queued==real_require('lang.en').picture_has_text and spoken_owner==owner,
        'the entry point queues late text availability under the same image owner')
    current_page=nil
    for _=1,10 do game_loop() end
    speech.say,speech.has_owner=old_say,old_owned
end
local focus=fake_require('scenes.polarewind')
local current_photo=real_require('lang.en').scene_e4_focus_photo
focus.current=function()return current_photo end
home()
check(spoken[#spoken]==current_photo,'Home describes the active focus puzzle')
local before_pad=#spoken
buttons=0;game_loop();buttons=1;game_loop()
check(#spoken>before_pad and spoken[#spoken]==current_photo,'D-pad Up describes the active focus puzzle')
buttons=0;game_loop()
focus.current=function()end
current_page={id=1,index=1,count=1,text='Native page text.',reading=false,key='1:1:picture'}
home();check(requested[#requested]==current_page,'Home requests description in picture mode')
picture.say('Image description. Has text version.')
current_page={id=1,index=1,count=1,text='Native page text.',reading=true,key='1:1:read'}
home();check(spoken[#spoken]=='Native page text.','Home in Read mode reads text even when description was last')
bound['F1:none']();local help=spoken[#spoken]
repeat_last();check(spoken[#spoken]==help,'Control Home repeats help literally')
home();check(spoken[#spoken]=='Native page text.','Home still returns current native text after help')
current_menu={label='Pause'};local n=#requested;home()
check(#requested==n,'Home cannot request an image behind a menu')
current_menu=nil;current_page={id=2,index=1,count=1,text='Controller text.',reading=true,key='2:1:read'}
game_loop();buttons=1;game_loop()
check(spoken[#spoken]=='Controller text.','actual D-pad Up reads current text mode, not description')
n=#spoken;game_loop();check(#spoken==n,'controller hold does not repeat')
buttons=0;game_loop();buttons=0x41;n=#requested;game_loop()
check(#requested==n,'controller help chord does not also reread')
buttons=0;current_page.reading=false;current_page.key='2:1:picture';game_loop()
buttons=1;game_loop()
check(requested[#requested]==current_page,'D-pad Up back in picture mode requests description')
-- A journal photo page must win over an underlying picture widget, and its
-- real handlers must refresh current photo state rather than repeat old speech.
local journal=fake_require('hud.journal')
local photo_commands={}
local journal_reads=0
journal.page=function()journal_reads=journal_reads+1;return {kind='photo_detail'}end
journal.photo_context=function()return true end
journal.photo_read=function(_,direction)
    photo_commands[#photo_commands+1]=direction or 0
    return 'Current journal photo.',true
end
buttons=0
for _=1,10 do game_loop() end
check(journal_reads>0,'real journal polling reached the photo page: '..table.concat(logs,'; '))
n=#requested;home()
check(spoken[#spoken]=='Current journal photo.' and #requested==n,'Home reads the journal photo, not an underlying close-up')
bound['DOWN_ARROW:none']();bound['UP_ARROW:none']()
check(photo_commands[#photo_commands-1]==1 and photo_commands[#photo_commands]==-1,'real arrows reach fresh photo commands')
bound['F1:none']()
check(spoken[#spoken]==real_require('lang.en').journal_photo_help_keys,'photo F1 help uses keyboard controls')
fake_require('core.controls').using_gamepad=function()return true end
n=#photo_commands;buttons=0x41;game_loop()
check(#photo_commands==n,'controller help chord cannot also browse a journal photo')
check(spoken[#spoken]==real_require('lang.en').journal_photo_help_pad,'controller photo help uses controller controls')
journal.page=function()return nil end
buttons=0;for _=1,10 do game_loop() end
n=#photo_commands;home()
check(#photo_commands==n,'photo command gate releases when the journal closes')
local movies=fake_require('cutscenes.runtime');local movie_reads=0
movies.owner={}
movies.reread=function()
    if not movies.active then return false end
    movie_reads=movie_reads+1;return true
end
movies.active=true
home();check(movie_reads==1,'real Home reaches the movie reader')
buttons=0;game_loop();buttons=1;game_loop()
check(movie_reads==2,'real D-pad Up reaches the movie reader without world actions')
fake_require('core.controls').using_gamepad=function()return false end
bound['F1:none']();check(spoken[#spoken]==real_require('lang.en').cutscene_help_keys,'movie keyboard help')
fake_require('core.controls').using_gamepad=function()return true end
bound['F1:none']();check(spoken[#spoken]==real_require('lang.en').cutscene_help_pad,'movie controller help')
movies.active=false;home();check(movie_reads==2,'movie gate releases to the existing readers')
local scenes=fake_require('cutscenes.scene');local scene_reads,scene_repeats=0,0;local scene_owner={}
scenes.o.say('Owned movie description',true,movies.owner)
n=#spoken;repeat_last();check(#spoken==n,'global repeat cannot speak a movie cue after the movie ends')
movies.active=true;repeat_last()
check(movie_reads==3 and #spoken==n,'global repeat follows movie dialogue protection')
movies.active=false
scenes.reread=function()if not scenes.active then return false end;scene_reads=scene_reads+1;return true end
scenes.repeat_owned=function(_,owner)if owner~=scene_owner then return false end;scene_repeats=scene_repeats+1;return true end
scenes.help=function(_,pad)scenes.o.say(pad and 'scene pad help'or'scene keyboard help',true,scene_owner)end
scenes.active=true;home();check(scene_reads==1,'Home reaches the classroom reader')
buttons=0;game_loop();buttons=1;game_loop();check(scene_reads==2,'D-pad Up reaches classroom without scanner')
scenes.o.say('Owned classroom description',true,scene_owner)
repeat_last();check(scene_repeats==1,'Ctrl Home cannot bypass classroom ownership guard')
fake_require('core.controls').using_gamepad=function()return false end
bound['F1:none']();check(spoken[#spoken]=='scene keyboard help','classroom help uses current keyboard')
fake_require('core.controls').using_gamepad=function()return true end
bound['F1:none']();check(spoken[#spoken]=='scene pad help','classroom help uses current controller')
scenes.active=false
current_page=nil
local control=fake_require('core.control')
control.has_control=function()return true end
local scanner_reads=0
fake_require('scanner.scanner').command=function(cmd)
    if cmd=='describe' then scanner_reads=scanner_reads+1 end
end
scenes.active=true
home()
buttons=0;game_loop();buttons=1;game_loop()
check(scanner_reads==2 and scene_reads==2,'Home and D-pad Up read the scanner during a playable scene')
control.has_control=function()return false end
scenes.active=false
local icons=fake_require('hud.icons')
fake_require('scanner.scanner').controller=function()return{GetWorld=function()return{
    IsValid=function()return true end,GetAddress=function()return 42 end,
    GetFName=function()return{ToString=function()return'E1_2A'end}end,
}end}end
local notices={'Saving.'}
icons.tick=function()local result=notices;notices={};return result end
local tooltip=fake_require('hud.tooltip')
local objective,reminders,expired='Go downstairs.',0,0
tooltip.current=function()return objective end
speech.has_owner=function()return true end
local saved=0
speech.say=function(t,interrupt)
    if t=='Saving.' then assert(interrupt==false);saved=saved+1 end
    if t=='Go downstairs.' then assert(interrupt==false);reminders=reminders+1 end
    if t=='Expired reminder.' then expired=expired+1 end
end
for _=1,20 do game_loop() end
check(saved==0 and #notices==0,'a save during owned narration waits')
check(reminders==0,'a tooltip cannot stop the opening description')
speech.has_owner=function()return false end
scenes.active=true
for _=1,20 do game_loop() end
check(reminders==0,'a reminder cannot start immediately before an opening cue')
scenes.active=false
for _=1,10 do game_loop() end
scenes.active=true
for _=1,10 do game_loop() end
check(reminders==0,'one empty sample between David and his car cannot release a deferred objective')
scenes.active=false
for _=1,30 do game_loop() end
check(saved==1,'the pending save queues once after narration releases speech')
check(reminders==1,'a still-visible objective queues once when narration releases speech')
speech.has_owner=function()return true end
objective='Expired reminder.'
for _=1,20 do game_loop() end
objective=nil
speech.has_owner=function()return false end
for _=1,20 do game_loop() end
check(expired==0,'an expired tooltip must not return after a scene')
local padlock=fake_require('hud.padlock')
local lock_active=padlock.active
padlock.active=function()return true end
for _=1,20 do game_loop() end
padlock.active=lock_active
for _=1,10 do game_loop() end
objective='Go downstairs.'
for _=1,20 do game_loop() end
check(reminders==1,'the previous objective does not repeat over a keypad result')
padlock.active=function()return true end
objective=nil
for _=1,20 do game_loop() end
padlock.active=lock_active
objective='Meet Chloe.'
local new_objectives=0
speech.say=function(t)if t==objective then new_objectives=new_objectives+1 end end
for _=1,30 do game_loop() end
check(new_objectives==1,'a new objective after a lock still speaks once')
objective=nil
current_menu={screen='notice',label='Current native notice',reread='Full native notice'}
local interrupted=nil
speech.say=function(t,interrupt)spoken[#spoken+1]=t;interrupted=interrupt end
home();check(spoken[#spoken]=='Full native notice'and interrupted==true,'actual Home notice reread still interrupts')
current_menu=nil
for _,name in ipairs({'hud.viewer','core.help','core.text','core.localization','descriptions.reader'}) do package.loaded[name]=nil end
for _=1,100 do game_loop() end
check(padlock_presence>=20,'actual gameplay loop retains padlock presence checks')
check(padlock_installs==0,'actual gameplay loop never polls padlock hook installation')
local board=fake_require('scenes.investigation_board')
control.suppressed=false
local commands={}
board.active=function()return true end
board.update=function(_,cmd,pad)
    if cmd then commands[#commands+1]=pad and tostring(cmd) or 'keyboard' end
    return true
end
fake_require('scanner.scanner').controller=function()return {GetWorld=function()return {
    GetFName=function()return {ToString=function()return 'E4_3C' end} end,
}end}end
local function tap(mask)
    buttons=mask;game_loop();buttons=0;game_loop()
end
buttons=0;game_loop()
tap(8);tap(4);tap(1);tap(0x40);tap(2);tap(0x41)
tap(0x1000);tap(0x2000);tap(0x4000);tap(0x8000)
check(table.concat(commands,',')=='next,previous,describe,help','board only binds browsing, reread and help: '..table.concat(commands,','))
tap(0xA)
check(#commands==5 and commands[5]=='next','diagonal cannot select while browsing')
fake_require('hud.padlock').active=function()return true end
tap(8);tap(2)
fake_require('hud.padlock').active=function()return false end
current_page={id=2,index=1,count=1,text='Photo',reading=false,key='2:1:picture'}
tap(4);tap(8)
current_page=nil
check(#commands==5,'keypad and picture keep their own D-pad input')
local focus=fake_require('scanner.actions')
local scanner=fake_require('scanner.scanner')
local quit='Quit, Space'
tooltip.prompt=function()return quit end
focus.say('First board layout.',true)
for _=1,20 do game_loop() end
check(spoken[#spoken]==quit and interrupted==false,'late Quit queues behind the first clue')
focus.say('Second board layout.',true)
check(interrupted==false,'late layout queues behind Quit')
focus.say('First focused clue.',true)
check(interrupted==false,'delayed native focus also preserves the board layout')
focus.say('Next clue.')
check(interrupted==true,'explicit board reads interrupt')
quit=nil
for _=1,20 do game_loop() end
board.active=function()return false end
quit='Leave the seat'
for _=1,20 do game_loop() end
check(spoken[#spoken]==quit and interrupted==true,'activity prompts outside the board still interrupt')
scanner.say('Max picks up the album.',function()end)
focus.say('Drawer. 1, Open.',true)
check(interrupted==false,'automatic focus queues behind an object description')
focus.say('Desk. 1, Look.',true)
check(interrupted==true,'later movement does not queue obsolete focus announcements')
scanner.say('Max picks up the album.',function()end)
focus.say('Drawer. 1, Open.')
check(interrupted==true,'explicit focus can interrupt the description')
local room='E4_5A_NathanRoom_LD'
fake_require('descriptions.rooms')[room]='A projection screen fills the wall.'
scanner.on_setting(room)
scanner.say('A projection screen fills the wall.')
focus.say('Lens. 1, Look.',true)
check(interrupted==false,'automatic focus does not interrupt a new room')
local walk=fake_require('autowalk.autowalk')
scanner.say('Exit, one metre ahead. A projection screen fills the wall.')
walk.say('Arrived at the exit.',true,'walk_arrived')
check(interrupted==false,'arrival keeps a setting appended to a location or exit')
scanner.say('A projection screen fills the wall.')
walk.say('Arrived at the desk.',true)
check(interrupted==false,'arrival keeps the room description')
focus.say('Desk. 1, Look.',true)
check(interrupted==false,'the first focus queues behind that arrival')
focus.say('Window. 1, Look.',true)
check(interrupted==true,'later focus interrupts normally')
scanner.say('Four wheels sit on the lock.',function()end)
walk.say('Arrived at the locker.',true)
check(interrupted==false,'arrival preserves a world action')
walk.say('Stopped.',false)
check(interrupted==true,'a manual stop is immediate')
walk.say('Arrived at Chloe.',true)
check(interrupted==true,'a new arrival can speak immediately')
focus.say('Drawer. 1, Open.',true)
check(interrupted==false,'a nearby drawer cannot cancel the destination on arrival')
focus.say('Chloe. 1, Photo Album.')
check(interrupted==true,'facing Chloe explicitly still reads the current action')
local automatic_reads=0
board.update=function()return false end
scanner.controller=function()return {GetWorld=function()return {
    GetFName=function()return {ToString=function()return 'E4_3A' end} end,
}end}end
focus.tick=function()automatic_reads=automatic_reads+1 end
control.has_control=function()return true end
control.quiet_until=math.huge
quit='Get Up, Space'
for _=1,20 do game_loop() end
check(automatic_reads==0 and spoken[#spoken]==quit,'ignore the loading bed but keep Get Up')
control.quiet_until=0
control.has_control=function()return false end
for _=1,20 do game_loop() end
check(automatic_reads==0,'no automatic Sit while Max is already seated')
control.has_control=function()return true end
for _=1,20 do game_loop() end
check(automatic_reads>0,'bedroom popups resume when Max gets up')
local timed=fake_require('cutscenes.scene')
timed.active,timed.last_spoken_key=true,'scene_e4_bird_shelf'
local before_flight,reads=#spoken,automatic_reads
walk.active=false
speech.focused=function()return true end
walk.say('Arrived at the banister.',true,'walk_arrived','E4_3A_Corridor_LD:PersistentLevel.DNEVolume_1')
for _=1,20 do game_loop() end
check(automatic_reads==reads and #spoken==before_flight,'the picture and old perch cannot cut off the flight')
timed.active=false
for _=1,20 do game_loop() end
check(automatic_reads>reads and #spoken==before_flight,'the old perch is gone after the flight')
timed.active=true
walk.say('Arrived at Picture.',true,'walk_arrived','E4_3A_Corridor_LD:PersistentLevel.LiSInteractionActor_ArcadiaBayPoster_35')
for _=1,20 do game_loop() end
check(#spoken==before_flight,'a different arrival waits for the flight')
timed.active=false
for _=1,20 do game_loop() end
check(#spoken==before_flight+1 and spoken[#spoken]=='Arrived at Picture.','a different destination still announces arrival')
local exits=0
local house_world
scanner.controller=function()return {GetWorld=function()return {
    IsValid=function()return true end, GetAddress=function()return 114 end,
    GetFName=function()return {ToString=function()return house_world end} end,
}end}end
do
    local source,rooms=fake_require('scanner.sources'),fake_require('scanner.rooms')
    local pool=real_require('scanner.blackwell').pool
    local pool_data=fake_require('scanner.blackwell')
    pool_data.pool=pool
    local old_room,old_samples=rooms.setting_room,rooms.entry_samples
    local old_area,old_visit=source.area,source.visit
    local old_quiet=fake_require('dialogue.playback').quiet
    fake_require('dialogue.playback').quiet=function()return true end
    fake_require('descriptions.rooms')[pool]='Swimming pool.'
    house_world='E3_3A'
    rooms.setting_room=function()return pool end
    rooms.entry_samples=function()return 2 end
    source.area,source.visit='lobby','night'
    for _=1,80 do game_loop() end
    source.area='girls_showers'
    for _=1,40 do game_loop() end
    scanner.on_setting(pool,source.area,source.visit)
    local before=#spoken
    for _=1,40 do game_loop() end
    check(#spoken==before+1 and spoken[#spoken]:find("girls' showers",1,true),
        'reading the whole pool with Home preserves the pending shower announcement')
    rooms.setting_room,rooms.entry_samples=old_room,old_samples
    source.area,source.visit=old_area,old_visit
    fake_require('dialogue.playback').quiet=old_quiet
end
for _,world in ipairs({'E4_2A','E4_2B','E4_3B'}) do
    house_world=world
    local previous=automatic_reads
    control.quiet_until=math.huge
    for _=1,20 do game_loop() end
    check(automatic_reads==previous,'ignore the loading popup in '..world)
    control.quiet_until=0
    for _=1,20 do game_loop() end
    check(automatic_reads>previous,'resume normal popup speech in '..world)
end
do
    local old_os,now=env.os,400
    env.os={clock=function()return now end}
    local function step(n)
        for _=1,n do now=now+.05;game_loop() end
    end
    local old_tick=focus.tick
    local popup
    focus.tick=function()
        old_tick()
        if popup then focus.say(popup,true);popup=nil end
    end
    quit=nil
    for _,sample in ipairs({
        {"E4_3E","An umbrella on the cover.","Chair. 1, Sit.","Book. 1, Look."},
        {"E4_2B","Snapshots on the album.","Drawer. 1, Open.","Photo Album. 1, Look."},
    }) do
        house_world=sample[1]
        step(12)
        local before=#spoken
        auto_look,popup=sample[2],sample[3]
        step(20)
        check(#spoken==before+1 and spoken[#spoken]==sample[2],"wait for the camera to settle in "..house_world)
        popup=sample[4]
        step(20)
        check(#spoken==before+2 and spoken[#spoken]==sample[4] and interrupted==false,
            "only the settled popup queues behind Look in "..house_world)
        auto_look,popup=sample[2],sample[3]
        step(5)
        focus.say(sample[4])
        check(spoken[#spoken]==sample[4] and interrupted,"explicit action still interrupts Look")
        popup=nil
    end
    local before=#spoken
    auto_look="Max takes the photo album."
    step(6)
    objective="I should get back to Chloe with the photo album"
    popup="Drawer. 1, Open."
    step(18)
    check(spoken[before+1]=="Max takes the photo album." and spoken[before+2]==objective
        and not interrupted,"queue the visible objective behind Take")
    step(16)
    check(#spoken==before+3 and spoken[before+3]=="Drawer. 1, Open." and not interrupted,
        "an intervening objective cannot let the drawer interrupt Take")
    objective=nil
    house_world="E4_5A"
    step(10)
    before=#spoken
    objective="I should go back to Chloe"
    notices={"Saving."}
    step(9)
    popup="Lens. 1, Look."
    step(6)
    check(spoken[before+1]==objective and spoken[before+2]=="Saving."
        and spoken[before+3]=="Lens. 1, Look." and not interrupted,
        "arrival of the lens action preserves the objective and saving notice")
    focus.say("Couch. 1, Look.",true)
    check(interrupted,"only the first automatic prompt queues behind a reminder")
    objective="I should examine the board"
    step(55)
    focus.say("Board. 1, Examine.",true)
    check(interrupted,"a later prompt does not queue behind a stale reminder")
    objective=nil
    local old_button,old_walking=tooltip.button_prompt,walk.walking
    for _,exit in ipairs({{"E4_3E","Hospital"},{"E4_4A","Beach"}}) do
        local walking=true
        house_world=exit[1]
        step(10)
        local before=#spoken
        local prompt="Leave The "..exit[2]..", Space"
        tooltip.button_prompt=function()return prompt end
        walk.walking=function()return walking end
        step(12)
        check(#spoken==before,"wait to read the exit until arrival at the "..exit[2])
        walking=false
        step(22)
        check(#spoken==before+1 and spoken[#spoken]==prompt,"read the "..exit[2].." button once")
    end
    tooltip.button_prompt,walk.walking=old_button,old_walking
    env.os,focus.tick,house_world=old_os,old_tick,'E4_3B'
    step(10)
end
fake_require('scanner.sources').exits=function()exits=exits+1;return {} end
control.quiet_until=math.huge
for _=1,20 do game_loop() end
check(exits==0,'do not announce Call Chloe or Go Upstairs during the downstairs load')
control.quiet_until=0
local during_load=automatic_reads
timed.active=true
for _=1,20 do game_loop() end
check(exits==0 and automatic_reads==during_load,'the stairs cannot interrupt David even after a slow load')
timed.active=false
for _=1,20 do game_loop() end
check(exits>0,'scan the exits when control is stable')
fake_require('cutscenes.scene').active=true
local before=#spoken
walk.say('Walking stopped.',false,'walk_interrupted')
check(#spoken==before,'the cut to the garage has the first word')
fake_require('cutscenes.scene').active=false
walk.say('Walking stopped.',false,'walk_interrupted')
check(#spoken==before+1 and interrupted==true,'ordinary loss of control is still announced')
do
    house_world='E4_6A'
    quit=nil
    for _=1,20 do game_loop() end
    walk.active=false
    local owner={}
    timed.owner=owner
    speech.focused=function()return true end
    do
        local id='E4_6A_OldFarm_LD:PersistentLevel.LiSInteractionActor_Bird01_1'
        local old_focus=focus.focused
        focus.fence_bird=real_require('scanner.actions').fence_bird
        focus.focused=function()return {GetFullName=function()return id end},true end
        local before=#spoken
        walk.say('Arrived at Bird.',true,'walk_arrived',id)
        check(#spoken==before,'arrival yields to the open bird prompt')
        focus.focused=old_focus
        walk.say('Arrived at Bird.',true,'walk_arrived',id)
        check(#spoken==before+1,'an arrival without the prompt stays audible')
        focus.say('1 Photo',true,true)
        check(interrupted and spoken[#spoken]=='1 Photo','an urgent action does not queue behind arrival')
    end
    do
        local before=#spoken
        local language=scanner.language
        scanner.language=function()return 'en' end
        walk.say("Arrived at Jump down to the barn floor.",true,"walk_arrived","barn_down_floor")
        walk.say("Arrived at Jump down to the platform.",true,"walk_arrived","barn_down_platform")
        check(#spoken==before,"barn jumps yield to the shot when the game takes over")
        walk.say("Arrived at stairs.",true,"walk_arrived","barn_down_stairs")
        check(#spoken==before+1,"the walk down the stairs still announces arrival")
        scanner.language=language
        walk.say("Arrived at Jump down to the platform.",true,"walk_arrived","barn_down_platform")
        check(#spoken==before+2,"without English scene narration the arrival stays audible")
    end
    local function animal()
        timed.active,timed.ambient=true,true
        speech.has_owner=function()return true end
        timed.o.say('A squirrel darts away.',true,owner)
        walk.say('Arrived at Metal Sheet.',true,'walk_arrived')
    end
    local function finish()
        speech.has_owner=function()return false end
        timed.active,timed.ambient=false,false
        for _=1,20 do game_loop() end
    end
    local reads=automatic_reads
    animal()
    for _=1,20 do game_loop() end
    check(spoken[#spoken]=='A squirrel darts away.' and automatic_reads==reads,
        'arrival and automatic focus wait for the squirrel')
    finish()
    check(spoken[#spoken]=='Arrived at Metal Sheet.' and automatic_reads>reads,
        'arrival resumes and the current focus is polled')
    focus.say('Metal Sheet. 1, Move.',true)
    check(interrupted==false,'the prompt queues after the deferred arrival')
    animal()
    focus.say('Haystack. 1, Look.')
    finish()
    check(spoken[#spoken]=='Haystack. 1, Look.','a deliberate focus supersedes the deferred arrival')
    animal()
    speech.moving=function()return true end
    finish()
    check(spoken[#spoken]=='A squirrel darts away.','no stale arrival after moving away')
    speech.moving=function()return false end
    animal()
    house_world='E4_5A'
    finish()
    check(spoken[#spoken]=='A squirrel darts away.','no arrival from the previous world')
end
print('Main description wiring: '..checks..' checks passed')
return checks
