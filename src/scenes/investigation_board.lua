-- The investigation camera holds Max still. Its pointer can stay on one
-- picture indefinitely. Keep a separate clue cursor, never move Max or
-- change story facts. Rebuild the legal action list before each key press.
local sources=require("scanner.sources")
local actions=require("scanner.actions")
local availability=require("scanner.availability")
local M={}
local phases={"David_phase","Frank_phase","Nathan_phase","David_phase_Step2",
    "Frank_phase_Step2","Nathan_phase_Step2","Puzzle_FinalPhase"}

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
    local group,fact,owner,number=metadata(actor)
    if group~=phase then return end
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
    if not next(offers) then return end
    return {id=id,actor=actor,owner=owner,number=number,selected=is_active(fact),offers=offers,
        name=sources.translate(actor.objectName:ToString())}
end

function M.cursor(list,id,delta)
    table.sort(list,function(a,b)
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
function M.active()return phase_id~=nil end
function M.reset()
    phase_id,cursor,last,anchor,input_pad,pending=nil,nil,nil,nil,nil,nil
end
-- Allow the native interaction component to open its own pop-up. Never set
-- its actor pointer or synthesize a face button. Only the newest move wins.
function M.focus_due()
    if not pending then return false end
    pending=pending+1
    return pending==2 or pending==5 or pending==10 or pending>=15
end
local function read(e,i,count,gamepad,focused)
    local parts={actions.text("board_clue",{owner=e.owner,number=e.number,name=e.name,index=i,count=count})}
    if e.selected then parts[#parts+1]=actions.text("board_selected") end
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
    local phase
    for _,p in ipairs(phases) do if active(p) then phase=p;break end end
    if not phase or active("E4_3C_InPicklock") then M.reset();return false end
    local identity=tostring(c:GetAddress())..phase
    if phase_id~=identity then M.reset();phase_id=identity end
    -- Input mode is polled less often than the board. Keep the last explicit
    -- browsing device across idle ticks, even if the camera changes focus.
    if cmd and cmd~="help" then input_pad=gamepad==true end
    if input_pad~=nil and not cmd then gamepad=input_pad end
    local help=gamepad and "board_help_pad" or "board_help"
    if cmd=="help" then actions.say(actions.text(help));return true end
    local list={}
    for _,a in ipairs(sources.registered(c) or {}) do
        local ok,e=pcall(entry,a,phase,active)
        if ok and e then list[#list+1]=e end
    end
    if #list==0 then last,pending=nil,nil;return true end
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
    if cmd or previous~=cursor or not gamepad then pending=nil end
    if gamepad and (cmd=="next" or cmd=="previous") then
        local ok,moved=pcall(aim,c,e.actor)
        if not ok then actions.log("board_camera_error "..tostring(moved)) end
        if ok and moved then
            pending,last=0,nil
            return true
        end
    end
    if pending then
        if pending<15 and (pending<2 or focus~=cursor) then return true end
        pending=nil
    end
    local text,clue=read(e,i,#list,gamepad,focus==cursor)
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
    elseif cmd or last~=text then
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
        actions.say(text)
        actions.log("board_read "..text)
    end
    return true
end
return M
