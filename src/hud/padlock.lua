-- Combination entry. Never submit, change digits, or infer the answer.
-- Blueprint fields are read ONLY in the live view's own callbacks. Between
-- callbacks we retain Lua strings/numbers, never engine objects.
local M={}
local reader=require('hud.padlock_view')
local VIEW='/Game/Packages/Widgets/TimeTravel/BP_LiSPickLockWidget_View.BP_LiSPickLockWidget_View_C'
local CLASS='BP_LiSPickLockWidget_View_C'
M.text=function(key,p)return key end
M.log=function(_)end
M.clock=os.clock
local state,pending,changed_at=nil,nil,nil
local unavailable=nil
local help_up,repeat_right=false,false
local installed,reported={},{}
local notified=false
local function unwrap(p)local ok,v=pcall(function()return p:get()end);return ok and v or p end

-- Several locks have four digits. Match the complete displayed texture
-- identity, never the number of digits, an attempted code or a story fact.
local screens={}
local function register(image,count,key,status)
    local path='Texture2D /Game/Packages/Gameplay/Journey/TX_Picklock_E4/'..image..'.'..image
    screens[path:lower()]={count=count,key=key,status=status}
end
register('E4_3B_padlock_locked',4,'padlock_garage')
register('E4_3B_padlock_Failed',4,'padlock_garage_failed','error')
register('E4_3B_padlock_unlocked',4,'padlock_garage_open','done')
register('E4_3C_EnterPin',4,'padlock_pin')
register('E4_3C_EnterPin_Fail',4,'padlock_pin_incorrect','error')
register('E4_3C_PhoneLocked',4,'padlock_phone_locked','done')
register('E4_3C_EnterPuk',8,'padlock_puk')
register('E4_3C_EnterPuk_fail',8,'padlock_puk_incorrect','error')
register('E4_3C_PhoneUnlocked',nil,'padlock_phone_open','done')
register('E4_6A_Locked',3,'padlock_bunker')
register('E4_6A_Failure',3,'padlock_bunker_failed','error')
register('E4_6A_Success',3,'padlock_bunker_open','done')
local function screen_for(texture,count)
    local screen=type(texture)=='string' and screens[texture:lower()]
    if not screen then return end
    if screen.count==count or (not screen.count and (count==4 or count==8)) then return screen end
end

function M.clear(reason)
    if state then M.log('padlock_closed reason='..tostring(reason)) end
    state,pending,changed_at=nil,nil,nil
    unavailable=nil
    help_up,repeat_right=false,false
end
function M.active()return state~=nil or unavailable~=nil end
local function selected_text()
    if not state then return nil end
    local n=state.selected
    if n<0 or n>=#state.digits then return M.text('padlock_no_selection') end
    return M.text('padlock_digit',{value=state.digits[n+1],position=n+1,count=#state.digits})
end
function M.current()
    if unavailable then return M.text('padlock_unavailable') end
    if not state then return nil end
    local screen=state.screen
    if screen and screen.status=='done' then return M.text(screen.key) end
    local digits=M.text('padlock_code',{digits=table.concat(state.digits,', ')})..' '..selected_text()
    return screen and M.text(screen.key)..' '..digits or digits
end
-- A full Home reading includes the selected digit and any error.
-- Do not interrupt it with the same change on the next beat.
function M.reread()
    pending=nil
    if unavailable then unavailable.pending=false end
    return M.current()
end
-- Track the actual help gesture, not a speech-duration timer. The game also
-- receives Up: keep its changed value, but don't let that Up press/repeats
-- interrupt help. If L3 is released first, protect until Up is released too.
-- The existing controller command decoder identifies the chord. Raw Up alone
-- (or Up followed by L3) must not arm this protection.
function M.observe_buttons(buttons)
    if type(buttons)~='number' or buttons<0 then buttons=0 end
    if (buttons&0x8)==0 then repeat_right=false end
    if (buttons&0x1)==0 then
        if help_up then M.log('padlock_help_chord released') end
        help_up=false
    end
end
-- On an Episode 4 keypad the game can also act on the Right in
-- Repeat. Let the player finish hearing the requested line, then
-- announce where the game left the cursor. Either callback may run first.
function M.controller_repeat()
    if not state or not state.screen then return end
    repeat_right=true
    if pending=='right' then pending='repeat_selection' end
end
function M.controller_help()
    if not M.active() then return end
    help_up=true
    -- The help dispatcher checks for a just-closed keypad next. Leave
    -- its final image available while silencing edits from the chord.
    if pending~='status' then pending=nil end
    if unavailable then unavailable.pending=false end
    M.log('padlock_help_chord start')
end
-- Pure state reducer. Digit is zero-based; -1 means no wheel selected, as
-- observed on first open and reopen. Do not substitute a guessed first wheel.
function M.update(id,digits,selected,event,texture)
    if type(selected)~='number' or selected%1~=0 or selected< -1 or selected>=#digits or #digits==0 then
        M.clear('invalid_snapshot');return false
    end
    local copy={}
    for i,d in ipairs(digits) do
        if type(d)~='string' or not d:match('^%d$') then M.clear('invalid_snapshot');return false end
        copy[i]=d
    end
    local fresh=not state or state.id~=id
    local screen=screen_for(texture,#copy)
    local new_screen=screen and (fresh or screen~=state.screen)
    local edited=fresh or state.selected~=selected or table.concat(state.digits)~=table.concat(copy)
    state={id=id,digits=copy,selected=selected,screen=screen}
    unavailable=nil
    if pending=='status' and not (screen and screen.status) then pending=nil end
    if new_screen then M.log('padlock_background='..screen.key) end
    if edited or new_screen then
        if help_up and event=='Up Pressed' then
            pending=nil
        elseif new_screen and screen.status then
            pending='status'
        elseif screen and screen.status=='done' then
            -- The view hides the editable digits when it shows the result.
            if pending~='status' then pending=nil end
        elseif edited or pending=='open' then
            if fresh or pending=='open' then pending='open'
            elseif event=='Right Pressed' and screen then
                pending=repeat_right and 'repeat_selection' or 'right'
            else pending='change' end
        else
            pending=nil
        end
        changed_at=M.clock()
        M.log('padlock_capture event='..event..' selected='..selected..' digits='..table.concat(copy,',')..' speech_suppressed='..tostring(help_up and event=='Up Pressed'))
    end
    return edited or new_screen or false
end
function M.help(gamepad)
    if not M.active() then return nil end
    -- A deliberate help request supersedes speech already queued by its key.
    pending=nil
    if unavailable then unavailable.pending=false end
    return M.text(gamepad and 'padlock_controller' or 'padlock_keyboard')
end
function M.due()
    if unavailable then
        if unavailable.pending then unavailable.pending=false;return M.text('padlock_unavailable') end
        return nil
    end
    if pending=='status' then
        pending=nil
        return M.text(state.screen.key)
    end
    if not pending or M.clock()-changed_at<0.10 then return nil end
    if pending=='repeat_selection' then
        if repeat_right then return nil end
        pending=nil
        return selected_text(),false
    end
    local opening=pending=='open';pending=nil
    if not opening then return selected_text() end
    if state.screen then return M.current() end
    return M.text('padlock_open',{count=#state.digits})..' '..M.current()
end
-- Nathan's four-digit view keeps receiving input after the eight-digit
-- view opens. Only a new opening can transfer ownership of the keypad.
local function owns_input(view)
    local current=state or unavailable
    return not current or (view and view:IsValid() and view:GetAddress()==current.id)
end
local function capture(self,event)
    local view=unwrap(self)
    if event~='SpawnDigits' and event~='OpenMenuImplementable' and not owns_input(view) then return end
    local ok,snapshot,id=reader.snapshot(view)
    if ok then
        M.update(snapshot.id,snapshot.digits,snapshot.selected,event,snapshot.texture)
    else
        local previous=unavailable
        M.clear('read_error')
        if id then
            unavailable={id=id,pending=not previous or previous.id~=id or previous.pending}
        end
        if not previous or previous.id~=id then M.log('padlock_read_error='..tostring(snapshot)) end
    end
end
-- The mouse button and Confirm can reach the same submission graph without
-- a separate Apply callback. Its latent continuation restores the image on
-- failure. All four are script post-hooks on this widget alone.
local graph='ExecuteUbergraph_BP_LiSPickLockWidget_View'
local submit='BndEvt__ButtonApply_K2Node_ComponentBoundEvent_1_MenuButtonPressed__DelegateSignature'
local function capture_background(self,event)
    local current=state
    if not current then return end
    local texture=reader.current_texture(unwrap(self),current.id)
    if state~=current then return end
    local screen=screen_for(texture,#current.digits)
    if event~=graph then
        M.log('padlock_submit event='..event..' background='..(screen and screen.key or 'unknown'))
    end
    if screen and screen~=current.screen then
        M.update(current.id,current.digits,current.selected,event,texture)
    end
end
function M.configure_reader(provider)return reader.configure(provider)end
local function hook_failure(path,address,err)
    -- Construction notifications also occur while class defaults are loading,
    -- before UFunction::Func is bound. Keep retrying, but don't dump a stack on
    -- every construction notification. The real instance notification succeeds before
    -- SpawnDigits (native first-open test, 9 Nov).
    if reported[path]==address then return end
    reported[path]=address
    local message=tostring(err)
    if message:find('UFunction::Func: 0x0',1,true) then
        M.log('padlock_hook_pending='..path)
    else M.log('padlock_hook_error='..path..' '..(message:match('^[^\r\n]+') or message)) end
end
function M.install()
    if not RegisterHook then return end
    local function install(event,callback)
        local path=VIEW..':'..event
        local f=StaticFindObject(path)
        if f and f:IsValid() and installed[path]~=f:GetAddress() then
            local address=f:GetAddress()
            local ok,err=pcall(RegisterHook,path,function(self)callback(self,event)end)
            if ok then installed[path]=address;reported[path]=nil;M.log('padlock_hook='..event)
            else hook_failure(path,address,err) end
        end
    end
    for _,event in ipairs({'OpenMenuImplementable','SpawnDigits','DialFocused','Up Pressed','Down Pressed','Left Pressed','Right Pressed','Code_Touched'}) do
        install(event,capture)
    end
    for _,event in ipairs({'Apply','Confirm Pressed',submit,graph}) do
        install(event,capture_background)
    end
    for _,event in ipairs({'Exit','Cancel Pressed'}) do
        install(event,function(self,name)
            if owns_input(unwrap(self)) then M.clear(name) end
        end)
    end
end
-- The native base exists at startup. Its construction notification installs
-- Blueprint hooks before the first OpenMenuImplementable, even when the asset
-- was just loaded. No widget fields are touched in this notification.
-- Retry on subsequent notifications when early class-loading functions are not
-- ready. Do not scan from the gameplay loop: missing-function searches stall
-- unrelated scenes during native fast-forward.
function M.start()
    if not reader.configured() then reader.configure() end
    if notified or not NotifyOnNewObject then return end
    local ok,err=pcall(NotifyOnNewObject,'/Script/LiS.LiSPickLockWidget',function()
        local good,why=pcall(M.install)
        if not good then M.log('padlock_install_error='..tostring(why)) end
    end)
    if ok then notified=true else M.log('padlock_notify_error='..tostring(err)) end
end
-- Presence only, using fresh objects and native methods, like the choices
-- reader. No cached object and no Blueprint property dereferences here.
-- This also clears on successful native submission, map changes and removal
-- by routes other than Escape; Apply itself says nothing about the result.
function M.check_presence()
    local current=state or unavailable
    if not current then return end
    local found=false
    local ok=pcall(function()
        for _,v in ipairs(FindAllOf(CLASS) or {}) do
            if v:IsValid() and v:GetAddress()==current.id and v:IsInViewport() and v:IsVisible() then found=true;break end
        end
    end)
    if not ok or not found then
        -- A successful submission can remove the view before the next
        -- polling beat. Preserve only a terminal image seen in its own
        -- callback. Explicit Exit and Cancel already clear the state.
        local result
        if ok and pending=='status' and current.screen and current.screen.status=='done' then
            result=M.due()
        end
        M.clear(ok and 'hidden' or 'presence_error')
        return result
    end
end
return M
