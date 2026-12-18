-- The investigation camera holds Max still. Its pointer can stay on one
-- picture indefinitely. Keep a separate clue cursor, never move Max or
-- change story facts. Rebuild the legal action list before each key press.
local sources=require("scanner.sources")
local actions=require("scanner.actions")
local availability=require("scanner.availability")
local M={}
-- The selection counter is independent of the number of clues currently
-- offering actions. The phone stage has a keypad instead of a counter.
local stages={
    {fact="David_phase",overview="board_david",slots=3},
    {fact="Frank_phase",overview="board_frank",slots=2},
    {fact="Nathan_phase",overview="board_nathan",slots=4},
    {fact="David_phase_Step2",overview="board_coordinates",slots=3},
    {fact="Frank_phase_Step2",overview="board_ledger",slots=3},
    {fact="Nathan_phase_Step2",overview="board_phone"},
    {fact="Puzzle_FinalPhase",overview="board_final",slots=3},
}

local function allowed(c,is_active)
    if not c or #(c["and"] or {})==0 then return false end
    local known=true
    local ok=availability.action_ok(c,function(f)
        local value=is_active(f)
        if value==nil then known=false end
        return value
    end)
    return ok and known
end

local function metadata(actor)
    local names={}
    actor.D9FactNamesForSelected:ForEach(function(_,v)
        names[#names+1]=v:get():ToString()
    end)
    local owner,number=(names[2] or ""):match("^E4_3C_ChloeRoom_LD_(%a+)_Clue(%d+)_is_Used")
    if owner then return names[1],names[2],owner,tonumber(number) end
end

-- Several enabled actions share a label. Deselect in particular needs the
-- exact slot occupied by this clue. Never use a guessed index.
function M.offers(raw,conditions,is_active)
    local out={}
    for _,a in ipairs(raw) do
        local c=conditions[a.index+1]
        local slot
        if a.name:match("^Look%d+$") then slot=1
        elseif a.override=="$GT_Sensen_Int_Select" or a.override=="$GT_Sensen_Int_Deselect"
            or a.override=="$GT_Sensen_Action_Unlock02" or a.override=="$GT_Sensen_Action_Read" then slot=2 end
        if slot and not out[slot] and allowed(c,is_active) then out[slot]=a end
    end
    return out
end

local function entry(actor,phase,is_active)
    if not actor:IsValid() or not actor.bIsRegistered or actor.bHidden or actor.bNeedToHide then return end
    local id=actor:GetFullName()
    if not id:find("E4_3C_ChloeRoom_LD:PersistentLevel.LiSInteractionActor_",1,true) then return end
    -- The Vortex Club flyer can be examined on the final board. It has a
    -- native Look action but no selection fact, owner or clue number.
    local flyer=phase=="Puzzle_FinalPhase" and id:match("%.LiSInteractionActor_Nathan_8$")~=nil
    local group,fact,owner,number
    if not flyer then
        group,fact,owner,number=metadata(actor)
        if group~=phase then return end
    end
    local model=actor.ObjectActor
    if model and model:IsValid() and model.bHidden then return end
    local raw={}
    actor.Actions:ForEach(function(i,v)
        local a=v:get()
        if a.bEnabled then
            raw[#raw+1]={index=i-1,name=a.ActionName:ToString(),override=a.OverrideDisplayName:ToString()}
        end
    end)
    local offers=M.offers(raw,sources.action_conditions(actor),is_active)
    if flyer then offers[2]=nil end
    if not next(offers) then return end
    return {id=id,actor=actor,owner=owner,number=number,flyer=flyer,selected=fact and is_active(fact),offers=offers,
        name=sources.translate(actor.objectName:ToString())}
end

function M.cursor(list,id,delta)
    table.sort(list,function(a,b)
        if a.flyer or b.flyer then return not a.flyer end
        if a.owner~=b.owner then return a.owner<b.owner end
        return a.number<b.number
    end)
    if #list==0 then return end
    for i,e in ipairs(list) do
        if e.id==id then return (i-1+delta)%#list+1 end
    end
    return 1
end

-- CB_LevelFixed_Follow stores stick position in [-1,1]. Measured travel at
-- constraint 100 is about 28.2% of the field of view horizontally and 21.15%
-- vertically. The final board narrows the field of view from 70 to 55.
function M.offsets(yaw,pitch,h,v,fov)
    if not (h>0 and v>0 and fov>0) then return end
    local function limit(x)return math.max(-1,math.min(1,x)) end
    return limit(((yaw+180)%360-180)/(h*fov*.00282)),limit(-pitch/(v*fov*.002115))
end
local function aim(c,actor)
    local camera=c.PlayerCameraManager
    local b=camera.CamBhv_Current
    if not b:IsValid() or not b:IsA("/Script/LiS.CB_LevelFixed_Follow") then return false end
    local mathlib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local r=mathlib:FindLookAtRotation(camera:GetCameraLocation(),actor:K2_GetActorLocation())
    local base=b.Rotation
    local h,v=M.offsets(r.Yaw-base.Yaw,r.Pitch-base.Pitch,b.fConstraintH,b.fConstraintV,camera:GetFOVAngle())
    if not h then return false end
    b.fCurConstraintH=h
    b.fCurConstraintV=v
    return true
end

local phase_id,cursor,last,anchor,input_pad,pending
local queue_focus,awaiting_description=false,false
function M.active()return phase_id~=nil end
function M.reset()
    phase_id,cursor,last,anchor,input_pad,pending=nil,nil,nil,nil,nil,nil
    queue_focus,awaiting_description=false,false
end
-- Allow the native interaction component to open its own pop-up. Never set
-- its actor pointer or synthesize a face button. Only the newest move wins.
function M.focus_due()
    if not pending then return false end
    pending=pending+1
    return pending==2 or pending==5 or pending==10 or pending>=15
end
local function progress(list,slots)
    if not slots then return end
    local selected=0
    for _,e in ipairs(list) do
        if not e.flyer and e.selected==nil then return end
        if e.selected then selected=selected+1 end
    end
    if selected<=slots then
        return actions.text("board_count",{count=selected,total=slots})
    end
end
local function read(e,i,count,gamepad,focused,counter)
    local label=e.flyer and "board_flyer" or "board_clue"
    local parts={actions.text(label,{owner=e.owner,number=e.number,name=e.name,index=i,count=count})}
    if e.selected then parts[#parts+1]=actions.text("board_selected") end
    if counter then parts[#parts+1]=counter end
    if gamepad and not focused then
        parts[#parts+1]=actions.text("board_unfocused")
        return table.concat(parts,". ")
    end
    local clue=table.concat(parts,". ")
    for n=1,2 do
        local a=e.offers[n]
        if a then
            local label=actions.translate(actions.label_key(a.name,a.override))
            parts[#parts+1]=gamepad and label or actions.text("focus_action",{index=n,label=label})
        end
    end
    return table.concat(parts,". "),clue
end

function M.update(c,cmd,gamepad)
    if not c or c:GetWorld():GetFName():ToString()~="E4_3C" then M.reset();return false end
    local active=availability.fact_reader(c)
    local stage
    for _,s in ipairs(stages) do if active(s.fact) then stage=s;break end end
    if not stage or active("E4_3C_InPicklock") then M.reset();return false end
    local phase=stage.fact
    local identity=tostring(c:GetAddress())..phase
    if phase_id~=identity then M.reset();phase_id=identity end
    -- Input mode is polled less often than the board. Keep the last explicit
    -- browsing device across idle ticks, even if the camera changes focus.
    if cmd and cmd~="describe" then queue_focus,awaiting_description=false,false end
    if cmd and cmd~="help" then input_pad=gamepad==true end
    if input_pad~=nil and not cmd then gamepad=input_pad end
    local help=gamepad and "board_help_pad" or "board_help"
    if cmd=="help" then
        if pending then queue_focus=true end
        actions.say(actions.text(help).." "..actions.text("board_markings"))
        return true
    end
    local list={}
    for _,a in ipairs(sources.registered(c) or {}) do
        local ok,e=pcall(entry,a,phase,active)
        if ok and e then list[#list+1]=e end
    end
    -- The stage can be active before any prints are registered. Carry
    -- an early Home request to the first read in this stage. Never carry
    -- a selection or Look across this gap.
    if #list==0 then
        last,pending=nil,nil
        if cmd=="describe" then awaiting_description=true end
        return true
    end
    local describe=cmd=="describe" or awaiting_description
    awaiting_description=false
    local f,open=actions.focused(c)
    local focus=open and f:GetFullName()
    local previous=cursor
    if focus and focus~=anchor and (not gamepad or not cursor) then
        for _,e in ipairs(list) do
            if focus==e.id then
                if anchor or not cursor then cursor=focus end
                anchor=focus
                break
            end
        end
    end
    local i=M.cursor(list,cursor,cmd=="next" and 1 or cmd=="previous" and -1 or 0)
    local e=list[i]
    cursor=e.id
    if gamepad and previous~=cursor then queue_focus=false end
    if cmd or previous~=cursor or not gamepad then pending=nil end
    if gamepad and (cmd=="next" or cmd=="previous") then
        local ok,moved=pcall(aim,c,e.actor)
        if not ok then actions.log("board_camera_error "..tostring(moved)) end
        if ok and moved then
            pending,last=0,nil
            return true
        end
    end
    local settling=pending~=nil
    if pending then
        if pending<15 and (pending<2 or focus~=cursor) then return true end
        pending=nil
    end
    local text,clue=read(e,i,#list,gamepad,focus==cursor,progress(list,stage.slots))
    if not gamepad and type(cmd)=="number" and previous==cursor and last==text then
        local a=e.offers[cmd]
        if not a then
            actions.say(actions.text("focus_no_slot",{index=cmd}))
            return true
        end
        if cmd==2 then last=nil end
        local ok,result=pcall(function()return e.actor:TriggerActionBP(a.index)end)
        actions.log("board_action "..cursor.." "..a.name.." ok="..tostring(ok))
        if not ok or result==false then actions.say(actions.text("focus_failed")) end
    elseif cmd or describe or last~=text then
        last=text
        -- Query the native button layout only when speaking a focused clue.
        if gamepad and focus==cursor then
            local buttons=require("core.controls").slot_buttons
            local prompts={}
            for _,a in ipairs(actions.offered(f)) do
                local button=buttons[a.slot]
                if button then
                    prompts[#prompts+1]=actions.text("focus_action",{index=button,label=a.label})
                end
            end
            if #prompts>0 then
                text=clue..". "..table.concat(prompts,". ")
            end
        end
        if not previous then text=actions.text(help).." "..text end
        -- Browsing needs short, stable action labels. On request also
        -- describe the print at the cursor. A selected item can lose Look
        -- when the slots fill, even though its picture stays on the board.
        if describe and M.language and M.language()=="en" then
            local printout=require("descriptions.world_looks").describe(
                {id=e.id,sublevel="E4_3C_ChloeRoom_LD"},c)
            if printout then text=text..". "..printout end
        end
        if not previous or describe then
            local separator=text:match("[.!?]$") and " " or ". "
            text=text..separator..actions.text(stage.overview)
        end
        -- The pop-up may settle after the initial layout or a request
        -- to describe a print while the camera is moving. Queue one
        -- focus correction. Explicit commands can always interrupt.
        local queue=not cmd and (not previous or (queue_focus and (settling or focus==cursor)))
        if describe and gamepad and focus~=cursor then queue_focus=true
        elseif not previous then queue_focus=not cmd or describe
        elseif queue then queue_focus=false end
        actions.say(text,queue)
        actions.log("board_read "..text)
    end
    return true
end
return M
