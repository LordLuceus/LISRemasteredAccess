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
speech.keys=function()return 0 end
local keys=fake_require('core.keys')
keys.vks={};keys.update=function()return {} end
keys.bind=function(_,key,mods,fn)bound[key..':'..mods]=fn end
local picture=fake_require('descriptions.picture')
picture.request=function(page)requested[#requested+1]=page end
picture.automatic=function(page)requested[#requested+1]='auto:'..page.key;return true end
picture.active=function()return current_page~=nil end
fake_require('menus.main_menu').snapshot=function()return current_menu end
fake_require('menus.keybindings').active=false
fake_require('cutscenes.runtime').active=false
fake_require('cutscenes.scene').active=false
fake_require('cutscenes.scene').new=function(o)local s=fake_require('cutscenes.scene');s.o=o;return s end
fake_require('hud.padlock').active=function()return false end
local padlock_starts,padlock_installs,padlock_presence=0,0,0
fake_require('hud.padlock').start=function()padlock_starts=padlock_starts+1 end
fake_require('hud.padlock').install=function()padlock_installs=padlock_installs+1 end
fake_require('hud.padlock').check_presence=function()padlock_presence=padlock_presence+1 end
fake_require('hud.icons').tick=function()return {} end
fake_require('core.controls').using_gamepad=function()return false end
local Key=setmetatable({F5=0x74},{__index=function(t,k)rawset(t,k,k);return k end})
local env=setmetatable({require=fake_require,Key=Key,ModifierKey={CONTROL=1,SHIFT=2},
    pcall=function(fn,...)
        local args=table.pack(...)
        return xpcall(function()return fn(table.unpack(args,1,args.n))end,debug.traceback)
    end,
    print=function(line)logs[#logs+1]=tostring(line)end,LoopInGameThreadWithDelay=function(ms,fn)if ms==50 then game_loop=fn end;return 1 end,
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
speech.has_owner=function()return true end
local saved=0
speech.say=function(t,interrupt)
    if t=='Saving.' then assert(interrupt==false);saved=saved+1 end
end
for _=1,20 do game_loop() end
check(saved==0 and #notices==0,'a save during owned narration waits')
speech.has_owner=function()return false end
for _=1,30 do game_loop() end
check(saved==1,'the pending save queues once after narration releases speech')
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
print('Main description wiring: '..checks..' checks passed')
return checks
