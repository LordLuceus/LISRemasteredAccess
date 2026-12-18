-- LIS Remastered Access entry point, loaded by UE4SS on every launch.
-- The barn motor workaround changes one cutscene setting in memory.
-- The development test session (dev/session.lua) loads only for a request
-- naming an exact disposable saved directory.
local prefix="[LISAccess] "
local function log(line)print(prefix..line.."\n")end
local l10n=require("core.localization")
local controls=require("core.controls")
local speech=require("core.speech")
l10n.set_logger(log)
log("loaded speech_module "..speech.status())

local last_speech=""
local last_speech_owner=nil
local repeat_world_look=nil
local focus_delay,objective_focus_until
local last_was_arrival=false
local pending_arrival
local menu_snapshot=nil
local function say(text,interrupt,owner)
    if type(text)~="string" or text=="" then return end
    if pending_arrival and pending_arrival.owner~=owner then pending_arrival=nil end
    if interrupt~=false then focus_delay,objective_focus_until=nil,nil end
    last_speech=text
    last_speech_owner=owner
    repeat_world_look=nil
    last_was_arrival=false
    return speech.say(text,interrupt~=false,owner)
end

-- Follow the game's language and input mode; both getters are side-effect free.
local settings_logged=false
local game_language
local function refresh_settings()
    local controller
    for _,c in ipairs(FindAllOf("LiSPlayerController") or {}) do
        if c:IsValid() then controller=c;break end
    end
    if not controller then return end
    local ok,lang=pcall(function()return controller:GetCurrentLanguage()end)
    if ok then
        lang=type(lang)=="string" and lang or lang:ToString()
        game_language=lang
        l10n.set_language(lang)
    end
    local changed=controls.refresh(controller)
    if not settings_logged then
        settings_logged=true
        log("settings game_language="..tostring(lang).." catalog="..l10n.language().." gamepad="..tostring(controls.using_gamepad()))
    elseif changed then
        log("input_mode gamepad="..tostring(controls.using_gamepad()))
    end
end

-- Keys. Home describes: the live menu readout in menus (so a countdown is
-- current), the selected scanner object in play. Ctrl+Home repeats the last
-- announcement. Page Up/Down select scanner objects in play. Each key runs on
-- the game thread; the loader only fires a binding for its exact modifiers.
local reread=nil
local picture_reread=nil
local journal_photo_reread=nil
local cutscenes=nil
local scene_descriptions=nil
local choice_scene={}
local function repeat_last()
    if repeat_world_look then repeat_world_look();return end
    if last_speech_owner==choice_scene then
        if choice_scene.current() then speech.say(last_speech,true,choice_scene)
        else choice_scene.cancel() end
        return
    end
    if scene_descriptions and scene_descriptions:repeat_owned(last_speech_owner)then return end
    if cutscenes and last_speech_owner==cutscenes.owner then cutscenes:reread(true);return end
    speech.say(last_speech,true)
end
local room_tick,room_last,room_pending,room_spoken,room_announced_once=0,nil,nil,nil,false
local room_visit
local scanner=require("scanner.scanner")
local function in_menu()return menu_snapshot and menu_snapshot()~=nil end
-- Scanner and autowalk work only while the player controls Max (see core/control.lua).
local control=require("core.control").new()
local control_world=nil
local rewind=require('rewind.runtime').new({
    control=control,log=log,text=function(k)return l10n.text(k)end,
    say=function(t)say(t,false)end,
    play=function(file)return speech.play and speech.play(speech.audio_dir..file)end,
    focused=function()return speech.focused and speech.focused()end,
    in_menu=in_menu,
    identity=function()
        local c=scanner.controller()
        if not c then return nil end
        local w=c:GetWorld()
        if not w or not w:IsValid() or w:GetFName():ToString()=='WhatIf_Menu' then return nil end
        return tostring(w:GetAddress())..':'..w:GetFullName(),c:GetAddress()
    end,
})
local function playable()return not in_menu() and control:has_control() end
local board=require("scenes.investigation_board")
-- The scanner, facing and Home also work while Max chooses a shooting target
-- in the junkyard (the game holds her, but the camera aims; keyboard players
-- have no other way to turn it).
local function can_scan()
    if playable() then return true end
    if in_menu() then return false end
    local c=nil;pcall(function()c=scanner.controller()end)
    local ok,on=pcall(require("scenes.junkyard_shooting").aiming,c)
    return ok and on==true
end
-- Keyboard shortcuts are polled by the game-thread loop below (core/keys.lua):
-- no mod code ever runs on the loader's input thread. bind_key keeps the
-- loader's call shape: bind_key(key, fn) or bind_key(key, {modifier}, fn).
local keys=require("core.keys").new()
local keybindings=require('menus.keybindings')
local consent=require('menus.consent')
consent.text=function(key,p)return l10n.text(key,p)end
consent.log=log
keybindings.text=function(key,p)return l10n.text(key,p)end
keybindings.log=log
local padlock=require("hud.padlock")
local polarewind=require("scenes.polarewind")
padlock.text=function(key,p)return l10n.text(key,p)end
padlock.log=log
padlock.start()
local function on_game(fn)return fn end
local function bind_key(key,mods,fn,opts)
    if type(mods)=="function" then fn,mods,opts=mods,nil,fn end
    local m="none"
    if type(mods)=="table" then
        if mods[1]==ModifierKey.CONTROL then m="ctrl" elseif mods[1]==ModifierKey.SHIFT then m="shift" end
    end
    keys:bind(key,m,fn,opts)
end
local keys_reported=false
local keybind_move=nil
local function run_keys()
    if not speech.keys then
        if not keys_reported then keys_reported=true;log("keys_unavailable: lisr_keys missing from lisr_speech.dll") end
        return
    end
    local mask=speech.keys(table.unpack(keys.vks))
    for _,fn in ipairs(keys:update(mask,os.clock(),keybindings.block_keyboard(mask))) do
        local ok,err=pcall(fn)
        if not ok then log("key_error="..tostring(err)) end
    end
end
local board_command
-- The widget can disappear between the periodic presence check and a
-- shortcut. Read a final result exactly once, whichever sees it first.
local lock_result
local function take_lock_result()
    local result=lock_result or padlock.check_presence()
    lock_result=nil
    return result
end
bind_key(Key.HOME,on_game(function()
    if cutscenes and cutscenes:reread() then return end
    if not playable() and scene_descriptions and scene_descriptions:reread()then return end
    local result=take_lock_result()
    if result then say(result,true);return end
    if padlock.active() then say(padlock.reread(),true);log('padlock_home');return end
    local focus_photo=not in_menu() and polarewind.current()
    if focus_photo then say(focus_photo,true);return end
    if journal_photo_reread and journal_photo_reread() then return end
    if picture_reread and picture_reread() then return end
    if board_command("describe") then return end
    if not can_scan() then
        local ok,text,remember=pcall(reread)
        if not ok then text=nil end
        if text and remember then say(text,true);return end
        if text then speech.say(text,true)else repeat_last()end
    else
        scanner.command("describe")
    end
end))
bind_key(Key.HOME,{ModifierKey.CONTROL},on_game(repeat_last))
bind_key(Key.PAGE_DOWN,on_game(function()if not board_command("next") and can_scan() then scanner.command("next") end end),{["repeat"]=true})
bind_key(Key.PAGE_UP,on_game(function()if not board_command("previous") and can_scan() then scanner.command("previous") end end),{["repeat"]=true})
-- These letters retain their native behavior elsewhere and are suppressed,
-- along with other mod shortcuts, while the native editor captures a key.
bind_key(Key.W,on_game(function()if keybindings.active and keybind_move then keybind_move(-1) end end),{["repeat"]=true})
bind_key(Key.S,on_game(function()if keybindings.active and keybind_move then keybind_move(1) end end),{["repeat"]=true})
bind_key(Key.A,on_game(function()if keybindings.active and keybind_move then keybind_move(0,1) end end))
bind_key(Key.D,on_game(function()if keybindings.active and keybind_move then keybind_move(0,2) end end))
-- Shift+Home walks to the selected object; pressing it again while walking stops.
local autowalk=require("autowalk.autowalk")
local function walk_toggle()
    if autowalk.cancel() then return end
    if not playable() then return end
    local c=scanner.controller()
    -- One value only: selected() also returns the list index.
    if c then local e=scanner.selected();autowalk.start(c,e) end
end
bind_key(Key.HOME,{ModifierKey.SHIFT},on_game(walk_toggle))
-- F faces the selected object; F1 help; F2 sound preview (help and preview
-- also work in menus and while the game has control).
local face=require("scanner.face")
local face_probe_tick=nil
local face_probe_tick_reader=nil
local help=require("core.help")
local preview=require("core.preview")
do
    local fields=require("hud.fields")
    fields.log=log
    fields.configure()
end
local tutorial=require("hud.tutorial")
local tooltip=require("hud.tooltip")
local sms=require("hud.sms")
local icons=require("hud.icons")
local shooting=require("scenes.junkyard_shooting")
local office=require("scenes.principal_office")
local rooms=require("scanner.rooms")
local pool_guard=require("scenes.pool_guard")
local viewer=require("hud.viewer")
local picture=require("descriptions.picture")
local journal=require("hud.journal")
local pad=require("scanner.pad").new()
local choice_stats=require("menus.choice_stats")
local stats_cursor=choice_stats.cursor()
local stats_open=false
local function stats_page()
    local ok,page=pcall(choice_stats.page)
    if ok and page and page.loading then
        -- Holding a direction through the spinner should neither repeat
        -- the loading notice nor skip the first newly visible photo.
        keys:cancel_repeat(Key.UP_ARROW)
        keys:cancel_repeat(Key.DOWN_ARROW)
        pad:reader_cancel_repeat()
    end
    return ok,page
end
-- The results, loading overlay and page can change between the journal
-- polls. Resolve an explicit request against the book on screen now.
local function read_stats(direction)
    local ok,page=stats_page()
    if not ok then return l10n.text("stats_loading") end
    local entry=stats_cursor:update(page)
    if not page then return end
    if direction then return entry or stats_cursor:move(direction) end
    return stats_cursor:current()
end
local journal_cursor=journal.cursor()
local journal_open=false
local journal_move -- defined with the journal step below
local choices=require("dialogue.choices")
board_command=function(cmd,c,gamepad)
    if in_menu() or journal_open then return false end
    c=c or scanner.controller()
    if not c or c:GetWorld():GetFName():ToString()~="E4_3C" then board.reset();return false end
    if control.suppressed then board.reset();return true end
    if padlock.active() or picture.active() then return true end
    if gamepad==nil then gamepad=not cmd and controls.using_gamepad() end
    return board.update(c,cmd,gamepad)
end
local dialogue_scene=require("cutscenes.dialogue")
local choice_history=require("dialogue.framing").new()
function choice_scene.cancel()
    if not choice_scene.key then return end
    choice_scene.key,choice_scene.previous,choice_scene.topics,choice_scene.visit=nil,nil,nil,nil
    speech.stop_owned(choice_scene)
    if last_speech_owner==choice_scene then last_speech_owner=nil;last_speech="" end
end
function choice_scene.current()
    if not choice_scene.key or speech.focused()~=true or in_menu() then return false end
    local key,_,_,visit=dialogue_scene.key(scanner.controller,choices.options(),
        choice_scene.previous,choice_scene.topics,choice_scene.visit)
    return key==choice_scene.key and (not choice_scene.visit or visit==choice_scene.visit)
end
choices.on_change=choice_scene.cancel
cutscenes=require('cutscenes.runtime').new({
    root=debug.getinfo(1,'S').source:gsub('^@',''):gsub('[^/\\]+$','')..'cutscenes',
    language=function()return game_language end,focused=function()return speech.focused and speech.focused()end,
    allowed=function()return not in_menu() and not choices.options()end,
    say=say,stop=speech.stop_owned,log=log,text=function(key)return l10n.text(key)end,
})
scene_descriptions=require('cutscenes.scene').new({
    controller=scanner.controller,focused=function()return speech.focused and speech.focused()end,
    allowed=function()return not in_menu()and not choices.options()and not cutscenes.active end,
    say=say,stop=speech.stop_owned,log=log,text=function(key)return l10n.text(key)end,
})
local function face_selected()
    if not can_scan() then return end
    local c=scanner.controller()
    if c then face.start(c,scanner.selected()) end
end
local function show_help(from_pad)
    local gamepad=from_pad==true or controls.using_gamepad()
    if scene_descriptions and scene_descriptions.active and not playable() then
        scene_descriptions:help(gamepad);return
    end
    if cutscenes and cutscenes.active then
        say(l10n.text(gamepad and 'cutscene_help_pad' or 'cutscene_help_keys'),true);return
    end
    local result=take_lock_result()
    if not control.suppressed and not padlock.active() and not picture.active()
        and board_command("help",nil,gamepad) then
        if result then say(result,false) end
        return
    end
    local current=menu_snapshot and menu_snapshot()
    local consent_help=current and current.consent and consent.help(gamepad)
    local text=consent_help or padlock.help(gamepad) or (keybindings.active and l10n.text(gamepad and 'keybind_help_pad' or 'keybind_help_keys'))
        or (journal_open and journal.photo_context(journal_cursor) and l10n.text(gamepad and 'journal_photo_help_pad' or 'journal_photo_help_keys'))
        or (picture.active() and l10n.text(gamepad and "picture_help_pad" or "picture_help_keys")) or help.speech(gamepad)
    say(result and (result.." "..text) or text,true)
end
-- The cue plays ~0.9 s after its name (18 loop beats), on the game-thread loop.
local delayed={}
local function after_beats(n,fn)delayed[#delayed+1]={n=n,fn=fn} end
local function run_delayed()
    for i=#delayed,1,-1 do
        local d=delayed[i];d.n=d.n-1
        if d.n<=0 then table.remove(delayed,i);pcall(d.fn) end
    end
end
local function next_preview()preview.next(function(play)after_beats(18,play)end)end
bind_key(Key.F,on_game(face_selected))
-- 1-4 use the actions of the object the game has focused.
local actions=require("scanner.actions")
for n,k in ipairs({Key.ONE,Key.TWO,Key.THREE,Key.FOUR}) do
    bind_key(k,on_game(function()
        local current=menu_snapshot and menu_snapshot()
        if current and current.consent then
            local handled,message=consent.open_document(n)
            if handled then if message then say(message,true)end;return end
        end
        if in_menu() then return end
        -- An open dialogue choice takes the number keys (control is not
        -- required: the game holds Max during conversations).
        if choices.options() then choices.choose(n);return end
        -- An open pop-up takes the number keys too, with or without control.
        local c0=scanner.controller()
        if board_command(n,c0) then return end
        local pop=false;pcall(function()local _,open=actions.focused(c0);pop=open==true end)
        if not pop and not playable() then return end
        local c=scanner.controller();if c then actions.trigger(c,n) end
    end))
end
bind_key(Key.UP_ARROW,on_game(function()journal_move(-1)end),{["repeat"]=true})
bind_key(Key.DOWN_ARROW,on_game(function()journal_move(1)end),{["repeat"]=true})
-- Choices screen: Space switches World / Friends stats (Y on a controller;
-- the game has no keyboard key for it). Space does nothing else there.
bind_key(Key.SPACE,on_game(function()
    if not stats_open then return end
    if choice_stats.swap() then
        -- The flag flips a moment later (the swap is the game's own event); say
        -- the new mode as soon as the screen reports it, or after half a second.
        local before=stats_cursor.page and stats_cursor.page.world
        local tries=0
        local h
        h=LoopInGameThreadWithDelay(100,function()
            tries=tries+1
            local ok,p=stats_page()
            if ok and p and (p.world~=before or tries>=5) then
                CancelDelayedAction(h)
                -- The regular journal poll can win the race. Its new
                -- readout already includes the photo and should finish.
                local text=stats_cursor:update(p)
                if not text and not p.loading and p.world==before then text=stats_cursor:current() end
                if text then say(text,true);log("choice_stats swap spoken="..text) end
            elseif tries>=10 then CancelDelayedAction(h) end
        end)
    end
end))

bind_key(Key.F1,on_game(show_help))
bind_key(Key.F2,on_game(next_preview))
-- Pool guard bypass (Episode 3): F3 during the patrol toggles whether he can see Max.
local function toggle_pool_bypass()
    if not pool_guard.in_patrol() then return end
    say(l10n.text(pool_guard.toggle_bypass(),{key=controls.name("pool_bypass")}),true)
end
bind_key(Key.F3,on_game(toggle_pool_bypass))
-- Room filter on/off: the whole level's objects, for rooms the filter gets wrong.
local function toggle_room_filter()
    local on=require("scanner.sources").toggle_room_filter()
    say(l10n.text(on and "room_filter_on" or "room_filter_off",{key=controls.name("room_filter")}),true)
end
bind_key(Key.F4,on_game(toggle_room_filter))
require("scanner.scanner").filter_key=function()return controls.name("room_filter") end

-- Menu narration: notices, the title prompt and highlighted menu options,
-- observed by the existing game-thread loop.
local menu=require("menus.main_menu")
require('menus.notices').log=log
menu_snapshot=menu.snapshot
menu.card=function(title)
    if game_language~="en" then return end
    local key=require("descriptions.episode4_chapters")(title)
    if key then return l10n.text(key) end
end
menu.format_percent=function(p)return l10n.text("percent",{value=p})end
menu.format_choices=function(confirm,cancel)
    local keys={confirm_key=controls.name("confirm"),back_key=controls.name("back")}
    if confirm and cancel then return l10n.text("dialog_confirm_cancel",keys) end
    if confirm then return l10n.text("dialog_confirm",keys) end
end
menu.using_gamepad=controls.using_gamepad
menu.gamma_title=l10n.text("gamma_title")
-- Test sessions can ask for details of options the reader cannot label.
do
    local ok,req=pcall(require,"LISNavRequest")
    if ok and type(req)=="table" and req.expected_saved_directory and req.describe_unlabelled then menu.describe_unlabelled=require("dev.unlabelled").describe(log) end
    if ok and type(req)=="table" and req.expected_saved_directory and req.trace_dialogs then
        local trace=require("dev.dialog_trace")
        LoopInGameThreadWithDelay(500,function()pcall(trace.tick,log)end)
    end
end
local tracker=require("menus.tracker").new()
keybind_move=function(row_delta,column)
    local snap,detail=keybindings.move(row_delta,column)
    if not snap then return end
    local text=tracker:update(snap)
    if text then say(text,true);log('menu_readout '..tostring(detail)..' spoken='..text) end
end
require("core.text").report=log
reread=function()
    if stats_open then
        local text=read_stats()
        -- Home may be the first to observe the spinner or the new page.
        -- Let Ctrl+Home repeat that read, including the current photo.
        if text then return text,true end
    end
    if choices.options() then return choices.current(controls.using_gamepad()) end
    local snap=menu.snapshot()
    if not snap or not snap.label or snap.label=="" then return nil end
    if snap.photo and not snap.reread then
        -- Home can beat the next menu poll. Acknowledge this card now and
        -- remember its full readout, even if only the count or action changed.
        local entering=snap.context and snap.screen~=tracker.screen
        local text=tracker:update(snap)
        return (entering and text) or tracker:current(),true
    end
    local join=require("core.text").join
    return snap.reread or join(join(snap.label,snap.value),snap.photo)
end
-- Tutorial prompts: spoken once when a new one appears (Ctrl+Home repeats it).
local last_tutorial=nil
local function tutorial_step()
    if in_menu() then return end
    local ok,text,names,rewrite=pcall(tutorial.current,controls.using_gamepad())
    if not ok then return end
    if text~=last_tutorial then
        last_tutorial=text
        if text then
            say(text,false)
            log("tutorial_prompt blocks="..tostring(names).." rewrite="..tostring(rewrite).." spoken="..text)
        end
    end
end
-- Dialogue choices: announced once when a new set of answers appears.
local choice_install_tick=0
local function choices_step()
    -- Hook the dialogue view's events (once its class is loaded; re-checked
    -- every two seconds in case the game loads a new copy).
    choice_install_tick=choice_install_tick+1
    -- Every step until hooked (the class appears with the first conversation),
    -- then every two seconds in case the game loads a new copy.
    if not choices.hooked() or choice_install_tick%8==1 then choices.install() end
    if choice_scene.key and not choice_scene.current() then choice_scene.cancel() end
    if in_menu() then return end
    choices.tick()
    local text,options=choices.due(controls.using_gamepad())
    if text then
        local shot,world,labels,visit=dialogue_scene.key(scanner.controller,options,
            choice_history.key,choice_history.topics,choice_history.visit)
        if shot and speech.focused()==true then
            choice_history:observe(world,false,visit)
            -- Repeat checks the same transition, even after remember()
            -- advances the history to the list now on screen.
            choice_scene.key,choice_scene.visit=shot,choice_history.visit
            choice_scene.previous,choice_scene.topics=choice_history.key,choice_history.topics
            local description=l10n.text(shot)
            local changed=choice_history:changed(world,description)
            if changed then text=text.." "..description end
            if say(text,true,choice_scene) then choice_history:remember(description,shot,labels) end
        else say(text,true) end
        local d={};for _,o in ipairs(options) do d[#d+1]=tostring(o.slot) end
        log("choice_announce slots="..table.concat(d,",").." spoken="..text)
    end
end
-- Prompts: the game's tooltip line (thoughts such as "I need to get Victoria
-- out of my way" and the objective), spoken once when it changes; and the exit
-- prompt, spoken when Max walks into an active exit. The game draws the exit
-- prompt in a way no widget reports, so it comes from the exit itself (the
-- same text the scanner uses, with the interact key for the device).
local last_tooltip,waiting_tooltip,spoken_tooltip,resuming_tooltip
local exit_inside,exit_check=nil,0
local function exit_step()
    -- Before David's departure the world puts Max in both exit brushes
    -- while the player is still looking at a loading screen.
    if control_world=="E4_3B" and (os.clock()<control.quiet_until
        or scene_descriptions.active or cutscenes.active) then return end
    exit_check=exit_check+1
    if exit_check%2~=0 then return end -- twice a second is plenty
    local c=scanner.controller()
    if not (c and control:has_control()) then return end
    local ok,list=pcall(require("scanner.sources").exits,c)
    if not ok then return end
    local p=nil
    pcall(function()local cap=c.Pawn.CapsuleComponent;local l=cap:K2_GetComponentLocation();p={X=l.X,Y=l.Y,Z=l.Z-cap:GetScaledCapsuleHalfHeight()}end)
    if not p then return end
    local e=tooltip.exit_at(list,p,exit_inside and 50 or 0)
    local id=e and e.id or nil
    if id~=exit_inside then
        exit_inside=id
        if e then
            local text=tooltip.speakable(e.prompt,tooltip.key_name)
            if text then say(text,true);log("exit_prompt spoken="..text) end
        end
    end
end
-- Activity prompts are their own line: the thought line can stay on screen
-- the whole time, so a shared "latest text" would never let the prompt through.
local last_prompt,last_button=nil,nil
local function prompt_step()
    if in_menu() then last_prompt=nil;last_button=nil;return end
    local ok,text=pcall(tooltip.prompt)
    if not ok then return end
    if text~=last_prompt then
        last_prompt=text
        -- On the investigation board, Quit can appear a tick after the
        -- first clue and cut off the whole layout and controls.
        if text then say(text,not board.active());log("activity_prompt spoken="..text) end
    end
    -- A scene's own button prompt ("Leave The Swimming Pool"): announced once
    -- when it appears, interrupting, since taking it moves the story on.
    local bok,btext=pcall(tooltip.button_prompt)
    -- Some level buttons appear just before arrival. Read them
    -- once the walk has ended if they are still visible.
    if bok and btext and (control_world=="E4_8B" or control_world=="E4_3B"
        or control_world=="E4_3E" or control_world=="E4_5B" or control_world=="E4_4A")
        and autowalk.walking() then return end
    if bok and btext~=last_button then
        last_button=btext
        if btext then say(btext,true);log("button_prompt spoken="..btext.." widget="..tostring(tooltip.button_class)) end
    end
end
-- Ending nightmare guide: hazard and shelter announcements from the game's
-- own danger facts, while the scene is loaded.
local guide=require("nightmare.guide")
local guide_facts=nil
local lighthouse_track=require("nightmare.rewind").tracker()
local pending_guide_restart=false
local lighthouse_closed_told=false
local lighthouse_rewinding=false
local lighthouse_let_go_said=false
local lighthouse_done=false
local lighthouse_matinee=nil
-- The lighthouse falling sequence (not its reversed twin), or nil.
local function lighthouse_obs()
    local m=lighthouse_matinee
    local ok=pcall(function()if not (m and m:IsValid()) then m=nil end end)
    if not ok then m=nil end
    if not m then
        for _,a in ipairs(FindAllOf("MatineeActor") or {}) do
            local n="";pcall(function()n=a:GetFullName()..";"..a.MatineeData:GetFullName()end)
            if n:find("E1_6B",1,true) and n:find("LighthouseFalling",1,true) and not n:find("_REV",1,true) then m=a;break end
        end
        lighthouse_matinee=m
    end
    if not m then return nil end
    local o={}
    pcall(function()o.pos=m.InterpPosition;o.playing=m.bIsPlaying==true;o.reverse=m.bReversePlayback==true;o.rate=m.PlayRate end)
    return o
end
-- Every 50 ms in the ending: being caught by the lighthouse, rewinding past
-- its tree (let go), and walking again from the restart point.
local function lighthouse_fast_step()
    local c=scanner.controller()
    if not c then return end
    local sources=require("scanner.sources")
    if not sources.in_ending(c) then lighthouse_done=false;return end
    if lighthouse_done then return end
    pcall(function()
        local p=c.Pawn:K2_GetActorLocation()
        if (p.X-guide.NEWSPAPER.X)^2+(p.Y-guide.NEWSPAPER.Y)^2<300^2 then lighthouse_done=true;log("guide_lighthouse done") end
    end)
    if lighthouse_done then return end
    local cur={}
    for _,f in ipairs({"LighthouseTree","LighthouseFallingDanger"}) do
        local ok,v=pcall(function()return c:IsFactActive(FName(f))end);cur[f]=ok and v==true
    end
    -- Let go: on the near side, when the tree is standing again (Max is at
    -- the game's restart point); past the hole, once the debris has passed.
    local maxp=nil;pcall(function()maxp=c.Pawn:K2_GetActorLocation()end)
    if lighthouse_rewinding and not lighthouse_let_go_said then
        local o=lighthouse_obs()
        if o and guide.let_go(o.pos,maxp,cur.LighthouseTree) then
            lighthouse_let_go_said=true
            say(l10n.text("guide_let_go"),true);log(string.format("guide_lighthouse let_go pos=%.2f past_hole=%s",o.pos or -1,tostring(guide.past_hole(maxp))))
        end
    end
    -- The lighthouse: its sequence shows being caught (frozen), the rewind
    -- (playing backwards) and its end. Rewound back before the tree, the game
    -- puts Max before the tree; the guide then walks to the newspaper again.
    -- (Pawn:IsRewinding stays false while rewinding - measured - so it is
    -- not used.)
    local obs=lighthouse_obs()
    if obs then
        local ev=lighthouse_track:update(obs)
        if ev then log(string.format("guide_lighthouse event=%s pos=%.2f",ev,obs.pos)) end
        if ev=="rewind_started" then lighthouse_rewinding=true;lighthouse_let_go_said=false elseif ev=="rewind_done" or ev=="caught" then lighthouse_rewinding=false end
        if ev=="caught" then
            autowalk.cancel_quiet()
            say(l10n.text("guide_lighthouse_caught",{key=controls.name("rewind")}),true)
        elseif ev=="rewind_done" and guide.past_hole(maxp) then
            -- Past the hole: walk on now, whatever the tree is doing.
            say(l10n.text("guide_rewound"),true)
            local g=require("scanner.sources").guide_entry(c)
            if g then g.wait_fact=nil;autowalk.start(c,g,true) end
        elseif ev=="rewind_done" then
            if cur.LighthouseTree then
                say(l10n.text("guide_lighthouse_more",{key=controls.name("rewind")}),true)
            else
                say(l10n.text("guide_rewound"),true)
                pending_guide_restart=true
            end
        end
    end
    -- Still on the near side when the floor drops: this fall can't be crossed.
    if obs and obs.reverse~=true then
        local p=nil;pcall(function()p=c.Pawn:K2_GetActorLocation()end)
        if guide.lighthouse_closed(obs.pos,p) and not guide.past_hole(p) then
            if not lighthouse_closed_told then
                lighthouse_closed_told=true
                autowalk.cancel_quiet()
                say(l10n.text("guide_lighthouse_closed",{key=controls.name("rewind")}),true);log("guide_lighthouse closed")
            end
        elseif obs.pos and obs.pos<guide.FLOOR_DROP then lighthouse_closed_told=false end
    end
    if pending_guide_restart and cur.LighthouseTree and control:has_control() and not autowalk.walking() then
        pending_guide_restart=false
        local g=require("scanner.sources").guide_entry(c)
        if g then autowalk.start(c,g,true) end
    end
end
local function guide_step(c)
    if not c then return end
    local sources=require("scanner.sources")
    if not sources.in_ending(c) then guide_facts=nil;return end
    local cur={}
    for _,f in ipairs(guide.FACTS) do
        local ok,v=pcall(function()return c:IsFactActive(FName(f))end)
        cur[f]=ok and v==true
    end
    for _,key in ipairs(guide.changes(guide_facts,cur)) do
        say(l10n.text(key),true);log("guide_hazard "..key)
    end
    guide_facts=cur
end
-- SMS previews, consequences and new facts can arrive together or while
-- a description is playing. Capture their edges and deliver them in order.
local world_draw_pending
local pending_notices,notice_world={},nil
local function notices_step()
    -- A pause menu is not the end of the gameplay session. Keep already observed
    -- events until narration releases speech, but never replay them in another
    -- loaded world (including a reload of the same map or the title screen).
    local valid_world,world,name=pcall(function()
        local c=scanner.controller();if not c then return end
        local w=c:GetWorld();if not w or not w:IsValid()then return end
        local n=w:GetFName():ToString()
        return tostring(w:GetAddress())..':'..n,n
    end)
    if not valid_world or not world then icons.reset();return end
    if name=='WhatIf_Menu'or(notice_world and notice_world~=world)then
        pending_notices={};icons.reset();sms.reset()
    end
    notice_world=world
    if name~='WhatIf_Menu' then
        local ok,text=pcall(sms.tick)
        if ok and text then
            pending_notices[#pending_notices+1]={text=text,source="sms_notification trigger="..tostring(sms.trigger)}
        end
    end
    if in_menu()or name=='WhatIf_Menu'then icons.reset();return end
    local ok,lines=pcall(icons.tick)
    if ok then
        for _,t in ipairs(lines) do pending_notices[#pending_notices+1]={text=t,source="icon"} end
    end
    -- An owned description can be stopped at its next dialogue boundary.
    -- Keep notices here until that stop has released the native speech queue.
    if #pending_notices==0 or speech.has_owner() or (world_draw_pending and world_draw_pending()) then return end
    for _,notice in ipairs(pending_notices) do
        say(notice.text,false)
        log(notice.source.." spoken="..notice.text)
    end
    pending_notices={}
end
local function tooltip_step()
    if in_menu() then
        last_tooltip,waiting_tooltip,spoken_tooltip,resuming_tooltip=nil,nil,nil,nil
        return
    end
    -- The HUD hides the objective during the board and keypad, then
    -- briefly shows the old one over the unlock and first picture.
    if padlock.active() or board.active() then
        resuming_tooltip=spoken_tooltip
        return
    end
    local ok,text=pcall(tooltip.current)
    if not ok then return end
    if text and resuming_tooltip then
        if text==resuming_tooltip then last_tooltip,waiting_tooltip=text,nil end
        resuming_tooltip=nil
    end
    if text~=waiting_tooltip then waiting_tooltip=nil end
    if text~=last_tooltip then
        -- A reminder can cut off owned speech even when queued. After
        -- deferring one, skip the first clear sample too. David's exit
        -- and the car pulling away can have a single empty tick between
        -- them. Only read an objective which is still on the HUD.
        if text and (speech.has_owner() or cutscenes.active or scene_descriptions.active) then
            waiting_tooltip=text
            return
        end
        if waiting_tooltip then waiting_tooltip=nil;return end
        last_tooltip=text
        -- Queued, not interrupting: a new thought often appears at the same
        -- moment as a choice list, and cut it off (28 Oct, diner).
        if text then
            spoken_tooltip=text
            say(text,false)
            -- A new objective can be followed by Saving and an
            -- automatic popup as control returns. The Lens appeared
            -- 0.43 seconds later, the album drawer up to 2.39 seconds.
            if control_world and control_world:match("^E4_") then
                objective_focus_until=os.clock()+2.5
            end
            log("tooltip source="..tostring(tooltip.source).." spoken="..text)
        end
    end
end
-- Object viewer: each page read when it is shown (Ctrl+Home repeats).
local picture_reader=require("descriptions.reader").new(viewer,picture,say,log,function()
    if speech.has_owner() then return last_speech_owner end
end)
picture.on_close=picture_reader.closed
picture.on_described=picture_reader.described
local function viewer_step()
    local ok,page=pcall(viewer.current)
    if not ok then return end
    if page then picture.install() end
    picture_reader.step(page)
    return page
end
picture_reread=function()
    if in_menu() then return false end
    local ok,page=pcall(viewer.current)
    if not ok or not page then return false end
    picture.install()
    return picture_reader.reread(page)
end
-- Journal: a new tab or page is announced with its first item; Up/Down
-- (D-pad up/down) step through items one at a time.
local function journal_step()
    local sok,sp=stats_page()
    stats_open=sok and sp~=nil
    if stats_open then
        local text=stats_cursor:update(sp)
        if text then say(text,true);log("choice_stats spoken="..text) end
        journal_open=true
        return
    end
    stats_cursor:update(nil)
    local ok,page=pcall(journal.page)
    if not ok then return end
    journal_open=page~=nil
    -- The contact remembered from the list is only valid while the journal
    -- stays open; a thread the game opens itself must never inherit it.
    if not journal_open then journal.last_contact=nil end
    local text=journal_cursor:update(page)
    if text then say(text,true);log("journal "..tostring(page and page.kind).." spoken="..text) end
end
local function photo_command(direction)
    if not journal_open or not journal.photo_context(journal_cursor) then return false end
    local ok,text,handled=pcall(journal.photo_read,journal_cursor,direction)
    if not ok then
        log('journal_photo_error='..tostring(text))
        say(l10n.text('journal_photo_unknown'),true)
        return true
    end
    if handled and text then say(text,true) end
    return handled==true
end
journal_photo_reread=function()return photo_command()end
journal_move=function(direction)
    if not journal_open then return false end
    if stats_open then
        local text=read_stats(direction)
        if text then say(text,true) end
        return true
    end
    if photo_command(direction) then return true end
    local text=journal_cursor:move(direction)
    if text then say(text,true) end
    return true
end
local menu_errors,settings_tick=0,0
local arrows_done=false
local function menu_step()
        local ok,err=pcall(function()
            settings_tick=settings_tick+1
            if settings_tick%8==1 then picture.install() end
            -- Arrow keys mirror WASD. Applied once the title screen exists, so the
            -- player's input has been created and can rebuild its key maps.
            if not arrows_done and menu.title_ready() then arrows_done=true;pcall(require("core.arrow_keys").apply,log) end
            tutorial_step()
            choices_step()
            tooltip_step()
            prompt_step()
            notices_step()
            viewer_step()
            journal_step()
            if settings_tick%8==1 then refresh_settings() end
            local snap,detail=menu.snapshot()
            local text,fallback,interrupt=tracker:update(snap)
            if fallback then text=l10n.text("menu_unlabelled") end
            if text then
                say(text,interrupt~=false)
                -- Log exactly what was spoken, so a readout can be checked from the log.
                log("menu_readout "..tostring(detail).." spoken="..text)
            end
        end)
        if not ok and menu_errors<5 then menu_errors=menu_errors+1;log("menu_error="..tostring(err)) end
end

-- Scanner speech, wording and controller input (gameplay only).
local function say_world_look(text,interrupt,repeat_request)
    say(text,interrupt)
    repeat_world_look=repeat_request
    -- The camera pans back across the chair at Kate's table and the
    -- drawer by Chloe's album. The second popup can replace the first
    -- a second later, interrupting the object description. Poll the
    -- settled focus once, unless the player moves or asks for it first.
    if not interrupt and (control_world=="E4_3E" or control_world=="E4_2B") then
        focus_delay={world=control_world,until_time=os.clock()+1.3}
    else focus_delay=nil end
end
scanner.say=function(text,repeat_request)say_world_look(text,true,repeat_request)end
-- Home can reach the new room before the two stable samples in the
-- entry reader. In that case the player has already heard the setting.
scanner.on_setting=function(room,area,visit)
    -- The night pool has one setting but separate spoken area names.
    -- Reading the whole pool cannot acknowledge an area transition.
    if area and room==require("scanner.blackwell").pool then return end
    room_visit=visit
    room_spoken,room_last,room_pending,room_announced_once=room,area or room,nil,true
end
local function describing_world()
    local setting=room_spoken and require("descriptions.rooms")[room_spoken]
    return repeat_world_look or (type(setting)=="string" and last_speech:sub(-#setting)==setting)
end
local function ambient_speech()
    return scene_descriptions.ambient==true and last_speech_owner==scene_descriptions.owner
        and speech.has_owner()
end
local function jay_flying()
    return control_world=="E4_3A" and scene_descriptions.active
        and scene_descriptions.last_spoken_key=="scene_e4_bird_shelf"
end
local function arrival_step()
    if not pending_arrival then return end
    if pending_arrival.world~=control_world or control.suppressed
        or not speech.focused() or autowalk.moving() or autowalk.active then
        pending_arrival=nil
    elseif jay_flying() then return
    elseif not playable() or (scene_descriptions.active and not scene_descriptions.ambient) then
        pending_arrival=nil
    elseif not ambient_speech() then
        local text=pending_arrival.text
        pending_arrival=nil
        autowalk.say(text,true,"walk_arrived")
    end
end
autowalk.say=function(text,arrival,key,target_id)
    -- At the barn ledges the jump starts the instant the game takes
    -- control. The jump description would cut off the arrival mid-word.
    if arrival and control_world=="E4_6A" and scanner.language()=="en"
        and (target_id=="barn_down_floor" or target_id=="barn_down_platform") then return end
    -- If Photo is already open at the fence, let the action reader
    -- use the short time left instead of saying the bird's name twice.
    if arrival and control_world=="E4_6A" and actions.fence_bird(target_id) then
        local c=scanner.controller()
        if c then
            local f,open=actions.focused(c)
            if open and f then
                local ok,id=pcall(function()return f:GetFullName()end)
                if ok and id==target_id then return end
            end
        end
    end
    -- The old perch disappears in flight. Other destinations on this
    -- landing, such as the picture, still need their arrival notice.
    if arrival and jay_flying() and target_id
        and target_id:match("E4_3A_Corridor_LD:PersistentLevel%.DNEVolume_1$") then return end
    -- A nearby animal can move during the walk. Queuing another owner
    -- would stop that line. Wait for its window, then poll focus afresh.
    if arrival and (jay_flying() or ambient_speech()) then
        pending_arrival={text=text,world=control_world,owner=last_speech_owner}
        return
    end
    -- The cut to the garage can start before autowalk learns the game
    -- took control. The cut already explains why Max stopped walking.
    if key=="walk_interrupted" and control_world and control_world:match("^E4_")
        and scene_descriptions.active then return end
    -- Arriving can trigger the last action, the arrival notice and
    -- automatic focus in that order. Preserve all three announcements.
    local queue=arrival and describing_world()
    say(text,not queue)
    last_was_arrival=arrival==true
end
face.say=function(text)say(text,true)end
face.controller=scanner.controller
actions.say=function(text,automatic,quick)
    if quick then say(text,true);return end
    -- Taking the album, for example, opens the drawer prompt on the
    -- very tick that describes the album. Queue the automatic prompt
    -- behind the description. Explicit requests still speak immediately.
    local party_exit=control_world=="E4_8B" and last_button and last_speech==last_button
    -- A queued objective can arrive between Take and the desk coming
    -- back into view. Preserve both lines through the first focus poll.
    local objective=objective_focus_until and os.clock()<objective_focus_until
    local queue=automatic and (describing_world() or focus_delay or objective
        or last_was_arrival or party_exit or board.active())
    focus_delay,objective_focus_until=nil,nil
    say(text,not queue)
end
actions.log=log
actions.text=function(key,p)return l10n.text(key,p)end
actions.key_name=function(position,slot)
    if controls.using_gamepad() and slot then return controls.slot_buttons[slot] end
    return tostring(position)
end
actions.translate=function(key)return require("scanner.sources").translate(key)end
face.focused_announce=function(c)actions.announce(c)end
face.log=log
-- Test sessions: record what the game does after each face request.
do local ok,req=pcall(require,"LISNavRequest")
    if ok and type(req)=="table" and req.expected_saved_directory and req.trace_focus then
        local probe=require("dev.focus_probe")
        face.watch=function(c,e)probe.watch(c,e,log)end
        face_probe_tick=probe.tick
        actions.trace_popup=true
        tutorial.trace=true
        require("scanner.sources").trace_gates=true
    end
    if ok and type(req)=="table" and req.expected_saved_directory and req.trace_reader then
        local rp=require("dev.reader_probe");local n=0
        face_probe_tick_reader=function()n=n+1;if n%2==0 then pcall(rp.tick,log) end end
    end
end
face.text=function(key,p)return l10n.text(key,p)end
help.text=function(key,p)return l10n.text(key,p)end
preview.text=function(key)return l10n.text(key)end
tutorial.text=function(key,p)return l10n.text(key,p)end
tutorial.log=log
viewer.text=function(key,p)return l10n.text(key,p)end
viewer.clean=require("core.text").clean
viewer.log=log
picture.text=function(key,p)return l10n.text(key,p)end
picture.clean=require("core.text").clean
picture.read_mode=viewer.reading
picture.native_text=viewer.describe
picture.language=function()return game_language end
picture.log=log
picture.stop=speech.stop_owned
picture.say=function(text,owner)say(text,true,owner);log("picture_description spoken="..text)end
journal.text=function(key,p)return l10n.text(key,p)end
journal.language=function()return l10n.language()end
journal.clean=require("core.text").clean
journal.translate=function(key)return require("scanner.sources").translate(key)end
journal.say=function(text)say(text,true)end
choice_stats.text=function(key,p)return l10n.text(key,p)end
choice_stats.clean=require("core.text").clean
choice_stats.language=function()return game_language end
choice_stats.log=log
journal.log=log
-- Legacy diary fallback when native layout positions are unavailable. Map
-- translated text back to a sortable key; keys are not always reading order.
do
    local keys=require("hud.diary_keys")
    local map,map_lang=nil,nil
    journal.key_order=function(paragraph)
        local lang=l10n.language()
        if map_lang~=lang then
            map,map_lang={},lang
            local translate=require("scanner.sources").translate
            for _,k in ipairs(keys) do
                local ok,s=pcall(translate,"$GT_Menus_Diary_"..k)
                if ok and type(s)=="string" then map[require("core.text").clean(s)]=journal.sort_key(k) end
            end
        end
        return map[paragraph]
    end
end
sms.text=function(key,p)return l10n.text(key,p)end
icons.text=function(key,p)return l10n.text(key,p)end
shooting.text=function(key,p)return l10n.text(key,p)end
office.log=function(line)log(line)end
office.text=function(key,p)return l10n.text(key,p)end
pool_guard.log=log
polarewind.log=log
polarewind.say=function(t)say(t,false)end
polarewind.photo=function()
    if control_world=="E4_2B" and game_language=="en" then
        return l10n.text("scene_e4_focus_photo")
    end
end
polarewind.tick_fn=function(...)if speech.tick then speech.tick(...) end end
polarewind.load_fn=function(...)if speech.tick_load then return speech.tick_load(...) end return false end
polarewind.audio_dir=speech.audio_dir
pool_guard.announce=function(key)say(l10n.text(key,{key=controls.name("pool_bypass")}),false)end
pool_guard.text=function(key,p)return l10n.text(key,p)end
pool_guard.play=function(file)if speech.play then speech.play(speech.audio_dir..file) end end
icons.clean=require("core.text").clean
icons.translate=function(key)return require("scanner.sources").translate(key)end
tooltip.key_name=function(action)if action:lower()=="action_interact" then return controls.name("exit_confirm") end end
-- The widget's own key text on the keyboard (it follows the player's binding);
-- the controller button by name, since the controller shows a picture.
tooltip.button_key=function()return controls.name("exit_confirm") end
tooltip.prompt_key=function(shown)
    if controls.using_gamepad() or not shown or not shown:find("%S") then return controls.name("stop_activity") end
    return shown
end
choices.text=function(key,p)return l10n.text(key,p)end
choices.log=log
choices.is_major=function()
    local c=scanner.controller();if not c then return nil end
    local ok,v=pcall(function()return c:IsFactActive(FName("MajorChoiceOn"))end)
    if ok and type(v)=="boolean" then return v end
end
choices.say=function(text)say(text,true)end
preview.say=function(text)say(text,true)end
preview.play=function(file)return speech.play and speech.play(speech.audio_dir..file) end
autowalk.log=log
autowalk.moving=function()return speech.moving and speech.moving() or false end
autowalk.in_reach=function(c,e)return require("scanner.face").in_reach(c,e) end
autowalk.text=function(key,p)return l10n.text(key,p)end
autowalk.next_guide=function(c)local ok,g=pcall(require("scanner.sources").guide_entry,c);return ok and g or nil end
autowalk.fact_active=function(c,f)local ok,v=pcall(function()return c:IsFactActive(FName(f))end);return ok and v==true end
autowalk.stalled_guide=function(_,result)
    if result~="stalled" and result~="timeout" then return nil end
    if guide_facts and guide_facts.LighthouseFallingDanger then return "",nil end
    local key=guide_facts and guide.stall_message(guide_facts)
    if key then log("guide_caught result="..result);return key,{key=controls.name("rewind")} end
end
-- Control tracking, autowalk, facing and focus announcements.
local walk_errors=0
local world_look_step
world_look_step,scanner.request_world_look,world_draw_pending=require("descriptions.world_looks").new()
local function main_step()
    -- Junkyard shooting: describe where Chloe's shot went, just after she
    -- fires (bottles 1 and 2). Every main step (four times a second): the
    -- moment is read from the shot sequence's own position.
    do
        local c0=scanner.controller()
        local look_ok,look_error=pcall(world_look_step,c0,game_language=="en" and speech.focused and speech.focused()
            and not in_menu() and not control.suppressed,say_world_look,
            scene_descriptions.active or cutscenes.active or choices.options()~=nil,cutscenes.active)
        if not look_ok then log("world_look_error="..tostring(look_error)) end
        if c0 then
            local action_ok,action_error=pcall(require("cutscenes.actions").tick,c0,
                l10n.language()=="en" and speech.focused and speech.focused() and not in_menu()
                    and not choices.options() and not scene_descriptions.active and not cutscenes.active,say)
            if not action_ok then log("episode1_action_error="..tostring(action_error)) end
            if control_world=="E4_2B" and game_language=="en" then
                local available=require("scanner.availability").fact_reader(c0)("E4_2B_Focus_Available")
                polarewind.album_step(available,last_button,function()
                    return speech.focused() and not control.suppressed and not in_menu()
                        and not scene_descriptions.active and not choices.options()
                        and require("dialogue.playback").quiet(c0,control_world)==true
                end,function()return l10n.text("scene_e4_album_position")end)
            elseif control_world=="E4_2B" then
                polarewind.album_step(false)
            end
            local ok,lines=pcall(shooting.tick,c0)
            if ok then for _,k in ipairs(lines) do local t=l10n.text(k);say(t,true);log("shooting spoken="..t) end end
            -- A doorway can flip the floor vote for a moment. Require
            -- consecutive readings of the same location before speaking.
            room_tick=room_tick+1
            -- A location can register before its entrance scene starts.
            -- Don't count that sample toward a delayed objective line.
            if room_pending and scene_descriptions.active and rooms.entry_samples(room_last)>2 then
                room_pending=0
            end
            if room_tick%4==0 and playable() then
                local src=require("scanner.sources")
                pcall(src.collect,c0)
                -- A checkpoint can reload straight into the same setting.
                if src.visit and src.visit~=room_visit then
                    room_visit,room_last,room_pending,room_spoken=src.visit,nil,nil,nil
                end
                local r=rooms.setting_room(src)
                local key=src.area or r
                if key~=room_last then room_last=key;room_pending=1
                elseif room_pending then
                    room_pending=room_pending+1
                    local setting=r~=room_spoken and game_language=="en" and require("descriptions.rooms")[r]
                    local wait_for_quiet=setting and not require("descriptions.episode1_rooms")[r]
                    local narration_busy=scene_descriptions.active or cutscenes.active or choices.options()
                    if room_pending>=rooms.entry_samples(r) and (not wait_for_quiet or (not narration_busy
                        and require("dialogue.playback").quiet(c0,control_world)==true)) then
                        room_pending=nil
                        -- The barn camera can briefly move the pawn into
                        -- the yard. Each actual elevation has its own r.
                        if r~=room_spoken or (src.area and not src.area:match("^barn_")) then
                            room_spoken=r
                            local name=src.area and l10n.text(src.area:match("^barn_") and src.area or "blackwell_"..src.area) or rooms.room_name(r)
                            if setting and not narration_busy then
                                say(setting,not wait_for_quiet)
                                log("room described="..r)
                            elseif name and room_announced_once then
                                say(l10n.text("room_changed",{name=name}))
                                log("room spoken="..name)
                            end
                            room_announced_once=true
                        end
                    end
                end
            end
            -- Pool guard (Episode 3): spotted / hidden cues while he patrols.
            do local okp,errp=pcall(pool_guard.tick,c0,os.clock());if not okp then log("pool_guard_error="..tostring(errp)) end end
            -- Principal's office (Episode 3): when the door can be unlocked
            -- from the inside.
            local ok2,lines2=pcall(office.tick,c0,os.clock())
            if ok2 then for _,k in ipairs(lines2) do local t=l10n.text(k);say(t,k=="office_door_unlockable");log("office spoken="..t) end
            elseif lines2 then log("office_error="..tostring(lines2)) end
        end
    end
        local ok,err=pcall(function()
            local state="unknown"
            local c=scanner.controller()
            -- Gameplay worlds only: the menu world has a stand-in Max. A world
            -- change restarts tracking quietly (see core/control.lua).
            local world=nil
            if c then pcall(function()world=c:GetWorld():GetFName():ToString()end) end
            if world=="E4_6A" or control_world=="E4_6A" then
                require("scenes.barn_motor").tick(c,world,os.clock(),log)
            end
            if world~=control_world then
                if control_world=="E4_2B" then polarewind.album_step(false) end
                spoken_tooltip,resuming_tooltip,objective_focus_until=nil,nil,nil
                control_world=world;control:reset(os.clock())
            end
            if c and world and world~="WhatIf_Menu" and not in_menu() then
                local ready,reason=require("nav.follow").ready(c,c.Pawn)
                if ready then state="control"
                elseif reason=="cinematic_movement_track" or reason=="input_ignored" then state="none" end
            end
            local event=control:update(state,os.clock())
            -- An empty/hidden choice widget also occurs between replies. Only
            -- confirmed free control (or a world change) ends description history.
            choice_history:observe(world,state=="control" and control:has_control() and not choices.options())
            if event then
                log("control "..event)
                if speech.play then speech.play(speech.audio_dir..(event=="lost" and "control_lost.wav" or "control_back.wav")) end
            end
            autowalk.tick()
            arrival_step()
            if c and control:has_control() then pcall(autowalk.continue_guide,c) end
            pcall(guide_step,c)
            face.tick()
            -- The focused object's pop-up is announced whenever the game opens
            -- one, even while it holds Max (the alarm at the start of Episode 2:
            -- "Snooze" while she lies in bed, before control returns).
            if not c then board.reset()
            elseif not in_menu() and not board_command(nil,c) then
                -- Loading either version of the house briefly focuses
                -- furniture or doors before Max reaches the right room.
                -- Get Up on the bed is a separate activity prompt. On
                -- the landing a picture can take focus during the flight.
                local loading_house=world and world:match("^E4_[23][AB]$") and os.clock()<control.quiet_until
                local leaving=world=="E4_3B" and (scene_descriptions.active or cutscenes.active)
                if focus_delay and (focus_delay.world~=world or autowalk.moving()) then focus_delay=nil end
                if (not focus_delay or os.clock()>=focus_delay.until_time)
                    and not loading_house and not leaving and not ambient_speech()
                    and (world~="E4_3A" or (control:has_control() and not jay_flying())) then
                    actions.tick(c,world)
                    focus_delay=nil
                end
            end
            if c and control:has_control() and not in_menu() then pcall(exit_step) end
            if face_probe_tick then face_probe_tick() end
            if face_probe_tick_reader then face_probe_tick_reader() end
        end)
        if not ok and walk_errors<5 then walk_errors=walk_errors+1;log("autowalk_error="..tostring(err)) end
end
scanner.log=log
scanner.language=function()return game_language end
board.language=scanner.language
do local ok,req=pcall(require,"LISNavRequest");scanner.trace=ok and type(req)=="table" and req.expected_saved_directory~=nil end
scanner.text=function(key,p)return l10n.text(key,p)end
require("scanner.readout").text=function(key,p)return l10n.text(key,p)end
local sources=require("scanner.sources")
sources.translate_ready=true
sources.report=log
sources.text=function(key,p)return l10n.text(key,p)end
sources.language=function()return l10n.language()end
local pad_read=speech.pad
local pad_errors=0
local function pad_step()
        local ok,err=pcall(function()
            local buttons=pad_read and pad_read() or -1
            if keybindings.block_pad(buttons) then
                pad:reader_reset();pad:update(0,false,os.clock(),false);return
            end
            padlock.observe_buttons(buttons)
            if journal_open and buttons>=0 then
                local dir=pad:reader(buttons,os.clock())
                if dir then journal_move(dir) end
            else pad:reader_reset() end
            -- While the journal is open the D-pad reads it; scanner commands
            -- (D-pad down = autowalk) must not fire behind it.
            local movie_open=cutscenes and cutscenes.active
            local scene_open=scene_descriptions and scene_descriptions.active and not playable()
            local focus_photo=polarewind.current()
            local picture_open=not journal_open and not in_menu() and (movie_open or scene_open or focus_photo~=nil or picture.active())
            local available=buttons>=0 and not journal_open and not picture_open and not padlock.active()
            local board_open=available and board.active() and not control.suppressed and not in_menu()
            -- Let a pending move time out even if the pad disconnects.
            if board.active() and board.focus_due() and board_open then board_command(nil,nil,true) end
            local active=available and not board.active() and can_scan()
            for _,cmd in ipairs(pad:update(buttons,active,os.clock(),picture_open,board_open)) do
                if board_open and (cmd=="previous" or cmd=="next" or cmd=="describe") then
                    if not choices.options() then board_command(cmd,nil,true) end
                elseif cmd=="repeat" then padlock.controller_repeat();repeat_last()
                elseif cmd=="picture_reread" then
                    if movie_open then cutscenes:reread()
                    elseif scene_open then scene_descriptions:reread()
                    elseif focus_photo then say(focus_photo,true)
                    else picture_reread() end
                elseif cmd=="autowalk" then walk_toggle()
                elseif cmd=="face" then face_selected()
                elseif cmd=="help" then padlock.controller_help();show_help(true)
                elseif cmd=="preview" then next_preview()
                elseif cmd=="pool_bypass" then toggle_pool_bypass()
                elseif cmd=="room_filter" then toggle_room_filter()
                else scanner.command(cmd) end
            end
        end)
        if not ok and pad_errors<5 then pad_errors=pad_errors+1;log("pad_error="..tostring(err)) end
end

-- ONE background loop for everything that polls the game, run directly on the
-- game thread by the loader (LoopInGameThreadWithDelay). The earlier design
-- created each step on the loader's async thread and handed it to the game
-- thread (LoopAsync + ExecuteInGameThread); the loader dropped such steps at
-- random ("Ref was not function") and the game crashed inside that hand-off.
-- Controller buttons every 50 ms; menus and the main step alternate on the
-- 250 ms beats, so no beat does both.
local beat=0
LoopInGameThreadWithDelay(50,function()
    beat=beat+1
    local ok,err=pcall(function()
        lock_result=nil
        if beat%5==0 then
            lock_result=padlock.check_presence()
        end
        run_keys()
        picture.poll()
        run_delayed()
        -- Fresh native state before the slower control-cue poll. Short/fast
        -- rewinds can begin and finish between those polls.
        local rok,frozen=pcall(rewind.tick,rewind,os.clock())
        if control.suppressed then board.reset() end
        if not rok then rewind:cancel();log('rewind_error='..tostring(frozen))end
        local cok,cerr=pcall(cutscenes.tick,cutscenes)
        if not cok then cutscenes:cancel();log('cutscene_error='..tostring(cerr))end
        local sok,serr=pcall(scene_descriptions.tick,scene_descriptions,nil,rok and frozen==true)
        if not sok then scene_descriptions:cancel();log('scene_description_error='..tostring(serr))end
        pad_step()
        -- Recognize a chord before announcing the native digit change
        -- from that same controller press.
        local code_text,interrupt=lock_result,true
        lock_result=nil
        if not code_text then code_text,interrupt=padlock.due() end
        if code_text then say(code_text,interrupt~=false);log('padlock_spoken='..code_text) end
        -- The lighthouse rewind cue needs a fresh reading: the rewind runs at
        -- twice speed and the safe moment to let go is short (measured).
        pcall(lighthouse_fast_step)
        -- Focus minigame ticks: fresh every 100 ms so they follow the controls.
        if beat%2==0 then local okp,errp=pcall(polarewind.tick,os.clock());if not okp then log("polarewind_error="..tostring(errp)) end end
        if beat%5==0 then
            if (beat//5)%2==0 then menu_step() else main_step() end
            -- Facing corrections need a fresh camera reading every 250 ms.
            if (beat//5)%2==0 then face.tick() end
        end
    end)
    if not ok then log("loop_error="..tostring(err)) end
end)

-- Development test session, only with an explicit disposable-profile request.
local request_ok,request=pcall(require,"LISNavRequest")
if not request_ok then
    if not tostring(request):find("not found",1,true) then log("request_error="..tostring(request)) end
elseif type(request)=="table" and request.expected_saved_directory then
    log("test session requested")
    require("dev.session")(request,{l10n=l10n,controls=controls,speech=speech,say=say,bind_key=bind_key})
end
