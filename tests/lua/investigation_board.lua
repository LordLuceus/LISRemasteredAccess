local board=require("scenes.investigation_board")
local count=0
local function check(ok,msg)
    assert(ok,msg)
    count=count+1
end
local prefix="LiSInteractionActor /Game/Maps/Episode04/Sequence03/E4_3C_ChloeRoom_LD.E4_3C_ChloeRoom_LD:PersistentLevel.LiSInteractionActor_"
local clues={{id="f",owner="Frank",number=1},{id="d",owner="David",number=10},
    {id="n",owner="Nathan",number=3},{id="b",owner="David",number=2}}
check(board.cursor(clues,"b",-1)==4,"wrap backwards")
check(board.cursor(clues,"n",1)==1,"wrap forwards")
check(clues[1].id=="b" and clues[2].id=="d","numeric order within a group")
check(board.cursor(clues,"gone",0)==1,"lost clue")
check(board.cursor({},nil,0)==nil,"empty board")
local h,v=board.offsets(-350,7.4,100,100,70)
check(math.abs(h-10/19.74)<.001 and math.abs(v+.5)<.001,"wrap yaw and invert pitch")
h,v=board.offsets(-35,-17,150,90,70)
check(h==-1 and v==1,"constrain camera travel at edge clues")
h,v=board.offsets(-15.2,-11.7,120,150,55)
check(math.abs(h+.817)<.002 and math.abs(v-.671)<.002,"final board scales movement to the narrower field of view")
check(board.offsets(10,0,0,100,70)==nil,"ignore cameras without horizontal movement")
local function gate(fact,want)
    return {["and"]={{fact="phase",want=true},{fact=fact,want=want}}}
end
local rules={[1]=gate("seen",false),[5]=gate("first",true),[6]=gate("second",true),
    [8]=gate("used",false),[9]=gate("seen",true)}
local raw={{index=0,name="Look01"},{index=4,name="Interact01",override="$GT_Sensen_Int_Deselect"},
    {index=5,name="Interact02",override="$GT_Sensen_Int_Deselect"},
    {index=7,name="Interact04",override="$GT_Sensen_Int_Select"},{index=8,name="Look02"}}
local facts={phase=true,seen=false,first=false,second=false,used=false}
local function offers()return board.offers(raw,rules,function(k)return facts[k] end)end
check(offers()[1].index==0 and offers()[2].index==7,"first look and select")
facts.seen,facts.used,facts.second=true,true,true
check(offers()[1].index==8 and offers()[2].index==5,"repeat look and correct occupied slot")
facts.second=nil
check(not offers()[2],"unknown gate never authorizes deselection")
facts.phase=false
check(not next(offers()),"inactive phase")
check(not next(board.offers(raw,{},function()return true end)),"missing condition metadata")
local phone={{index=4,name="Interact01",override="$GT_Sensen_Action_Unlock02"},
    {index=5,name="Interact02",override="$GT_Sensen_Action_Read"}}
facts.phase=true
local function phone_action(unlocked)
    return board.offers(phone,{[5]=gate("unlocked",false),[6]=gate("unlocked",true)},function(k)
        if k=="unlocked" then return unlocked end
        return facts[k]
    end)
end
check(phone_action(false)[2].index==4,"offer unlock")
check(phone_action(true)[2].index==5,"offer read after unlock")

-- Replay a stationary mouse over one clue while the keyboard moves to
-- another. Replace engine adapters in this chunk only.
local function value(s)return {ToString=function()return s end} end
local function array(items)
    return {ForEach=function(_,fn)
        for i,v in ipairs(items) do fn(i,{get=function()return v end}) end
    end}
end
local calls,spoken,queued={},{},{}
local function clue(n)
    return {
        bIsRegistered=true,IsValid=function()return true end,
        GetFullName=function()return prefix.."David_"..n end,
        objectName=value("Paper"),
        D9FactNamesForSelected=array({value("David_phase"),value("E4_3C_ChloeRoom_LD_David_Clue0"..n.."_is_Used")}),
        Actions=array({{bEnabled=true,ActionName=value("Look01"),OverrideDisplayName=value("None")}}),
        TriggerActionBP=function(_,i)calls[#calls+1]={n,i} end,
    }
end
local first,second=clue(1),clue(2)
local phase_open=false
local modules={
    ["scanner.sources"]={
        registered=function()return {first,second} end,
        action_conditions=function()return {gate("phase",true)} end,
        translate=function(s)return s end,
    },
    ["scanner.actions"]={
        focused=function()return first,true end,
        log=function()end,
        say=function(s,automatic)
            spoken[#spoken+1]=s
            queued[#spoken]=automatic==true
        end,
        text=require("core.localization").text,
        translate=function()return "Look" end,
        label_key=function()return "Look" end,
    },
    ["scanner.availability"]={
        action_ok=require("scanner.availability").action_ok,
        fact_reader=function()return function(k)return phase_open and k=="David_phase" or k=="phase" end end,
    },
}
modules["descriptions.world_looks"]=require("descriptions.world_looks")
local env=setmetatable({require=function(k)return assert(modules[k]) end},{__index=_G})
local live=assert(loadfile("src/scenes/investigation_board.lua","t",env))()
local world="E4_3C"
local c={GetWorld=function()return {GetFName=function()return value(world) end} end,GetAddress=function()return 1 end}
check(not live.update(c,1) and #calls==0 and #spoken==0,"before the board opens, 1 passes through to Investigate")
phase_open=true
check(live.update(c),"board takes focus")
live.update(c)
check(#spoken==1,"unchanged ticks stay quiet")
live.update(c,"next")
live.update(c,1)
check(#calls==1 and calls[1][1]==2 and calls[1][2]==0,"look follows the keyboard cursor")
second.bHidden=true
live.update(c,1)
check(#calls==1 and #spoken==3,"stale key announces replacement without firing")
world="WhatIf_Menu"
check(not live.update(c,1) and #calls==1,"world change drops board input")
world="E4_3C"
second.bHidden=false
phase_open=true
local pointer=first
modules["scanner.actions"].focused=function()return pointer,true end
live.update(c)
check(queued[#spoken] and spoken[#spoken]:find("Investigation board"),"automatic layout can follow the Quit prompt")
pointer=second
live.update(c)
check(queued[#spoken] and spoken[#spoken]:find("clue 2"),"first focus correction preserves the layout")
live.update(c,"next",false)
check(not queued[#spoken],"explicit browsing interrupts")
for _,automatic in ipairs({false,true}) do
    live.reset()
    pointer=first
    if automatic then live.update(c) end
    live.update(c,"describe",false)
    check(not queued[#spoken] and spoken[#spoken]:find("middle left"),
        "keyboard Home reads the board immediately, even before the first tick")
    pointer=second
    live.update(c)
    check(queued[#spoken] and spoken[#spoken]:find("clue 2"),
        "the camera settling on another clue cannot cut off the early Home read")
    pointer=first
    live.update(c)
    check(not queued[#spoken],"only the first keyboard focus change waits")
end
live.reset()
second.Actions=array({
    {bEnabled=true,ActionName=value("Look01"),OverrideDisplayName=value("None")},
    {bEnabled=true,ActionName=value("Interact01"),OverrideDisplayName=value("$GT_Sensen_Int_Select")},
})
modules["scanner.sources"].action_conditions=function()return {gate("phase",true),gate("phase",true)} end
local target=first
modules["core.controls"]=require("core.controls")
modules["scanner.actions"].focused=function()return target,true end
modules["scanner.actions"].offered=function(actor)
    assert(actor==target)
    return {{slot=2,label="Look"},{slot=4,label="Select"}}
end
local b={Rotation={Pitch=-15,Yaw=1},fConstraintH=120,fConstraintV=100,
    IsValid=function()return true end,IsA=function(_,name)return name=="/Script/LiS.CB_LevelFixed_Follow" end}
c.PlayerCameraManager={CamBhv_Current=b,GetCameraLocation=function()return {} end,GetFOVAngle=function()return 70 end}
env.StaticFindObject=function()return {FindLookAtRotation=function(_,_,pos)return pos end} end
first.K2_GetActorLocation=function()return {Yaw=-29,Pitch=-8} end
second.K2_GetActorLocation=function()return {Yaw=13,Pitch=-19} end
target=nil
modules["scanner.actions"].focused=function()return target,target~=nil end
live.update(c,nil,true)
check(live.active() and queued[#spoken] and spoken[#spoken]:find("D-pad left",1,true)
    and spoken[#spoken]:find("Not focused",1,true),"controller introduction before the pop-up appears")
target=first
live.update(c,nil,true)
check(queued[#spoken] and spoken[#spoken]:find("Y, Look",1,true),"first gamepad buttons preserve the layout")
target=nil
live.update(c,nil,true)
target=first
live.update(c,nil,true)
check(not queued[#spoken],"ordinary refocusing does not build a queue")
local function advance(ticks)
    for i=1,ticks do if live.focus_due() then live.update(c,nil,true) end end
end
-- Up may arrive before the first pop-up, or just after a D-pad move.
-- The print and layout must finish before the newly confirmed buttons.
live.reset()
live.language=function()return "en" end
target=nil
live.update(c,"describe",true)
check(not queued[#spoken] and spoken[#spoken]:find("Red marks",1,true)
    and spoken[#spoken]:find("Not focused",1,true),"Up describes the first print before focus settles")
target=first
live.update(c,nil,true)
check(queued[#spoken] and spoken[#spoken]:find("Y, Look",1,true),"initial focus preserves an explicit Up read")
live.update(c,"next",true)
live.update(c,"describe",true)
check(not queued[#spoken] and spoken[#spoken]:find("Nathan and Warren",1,true)
    and spoken[#spoken]:find("Not focused",1,true),"Up after Right describes the new print immediately")
target=second
live.update(c,nil,true)
check(queued[#spoken] and spoken[#spoken]:find("A, Select",1,true),"the next prompt queues after the print")
target=nil
live.update(c,nil,true)
target=second
live.update(c,nil,true)
check(not queued[#spoken],"only one correction queues after a description")
target=nil
live.update(c,"describe",true)
live.update(c,"previous",true)
target=first
advance(2)
check(not queued[#spoken] and spoken[#spoken]:find("clue 1",1,true),"another move supersedes the pending correction")
live.update(c,"next",true)
live.update(c,"help",true)
target=second
advance(2)
check(queued[#spoken] and spoken[#spoken]:find("clue 2",1,true),"waiting for a clue cannot interrupt help")
live.update(c,"previous",true)
live.update(c,"help",true)
advance(15)
check(queued[#spoken] and spoken[#spoken]:find("Not focused",1,true),"focus timeout cannot interrupt help")
target=first
live.update(c,nil,true)
live.language=nil
local intro=#spoken
live.update(c,"next",true)
check(b.fCurConstraintH>.5 and b.fCurConstraintV>.26,"D-pad aims the board camera at the next clue")
advance(10)
check(#spoken==intro,"no stale prompt while focus settles")
advance(5)
check(spoken[#spoken]:find("Not focused",1,true) and not spoken[#spoken]:find("Select",1,true),"no face prompts for an unfocused clue")
local before=#spoken
live.update(c,nil,false)
check(#spoken==before,"stale device poll cannot redirect controller cursor")
target=second
live.update(c,nil,true)
check(spoken[#spoken]:find("Y, Look",1,true) and spoken[#spoken]:find("A, Select",1,true),"native face buttons announced when focus matches")
live.update(c,1,true)
live.update(c,2,true)
check(#calls==1,"controller never triggers duplicate actions")
target=first
live.update(c,nil,true)
check(spoken[#spoken]:find("clue 2",1,true) and spoken[#spoken]:find("Not focused",1,true),"camera cannot move the D-pad cursor")
live.update(c,"previous",true)
check(b.fCurConstraintH==-1 and b.fCurConstraintV<0,"previous steers back to the edge")
live.update(c,"previous",true)
target=second
advance(2)
check(spoken[#spoken]:find("clue 2",1,true) and spoken[#spoken]:find("A, Select",1,true),"only latest press speaks after native focus opens")
live.update(c,"next",true)
phase_open=false
check(not live.update(c,"next",true) and not live.active(),"leaving board releases the D-pad")
check(not live.focus_due(),"leaving board cancels pending focus")

-- A separate final-board actor offers Look on the same party flyer as
-- Nathan's first stage. It carries no D9 metadata and occupies no slot.
local flyer=clue(8)
flyer.GetFullName=function()return prefix.."Nathan_8" end
flyer.D9FactNamesForSelected=nil
flyer.objectName=value("$GT_Sensen_Int_Flyer")
local phase,fact,selected,in_lock
modules["scanner.sources"].registered=function()return {flyer,first} end
modules["scanner.sources"].action_conditions=function(actor)
    if actor==flyer then return {{["and"]={{fact="Puzzle_FinalPhase",want=true}}}} end
    return {gate("phase",true)}
end
modules["scanner.actions"].focused=function()return nil,false end
modules["scanner.availability"].fact_reader=function()
    return function(k)
        if k==fact then return selected end
        if k=="E4_3C_InPicklock" then return in_lock end
        return k=="phase" or k==phase
    end
end
for _,row in ipairs({
    {"David_phase","David","middle left",3},
    {"Frank_phase","Frank","notebook",2},
    {"Nathan_phase","Nathan","school papers",4},
    {"David_phase_Step2","David","coordinates",3},
    {"Frank_phase_Step2","Frank","two rows",3},
    {"Nathan_phase_Step2","Nathan","Four items remain"},
    {"Puzzle_FinalPhase","David","framed board",3},
}) do
    phase,selected=row[1],false
    fact="E4_3C_ChloeRoom_LD_"..row[2].."_Clue01_is_Used"
    first.D9FactNamesForSelected=array({value(phase),value(fact)})
    check(live.update(c) and spoken[#spoken]:find(row[3],1,true),phase.." introduces the visible layout")
    local counter=row[4] and "0 of "..row[4].." slots filled" or nil
    check(counter and spoken[#spoken]:find(counter,1,true) or
        not counter and not spoken[#spoken]:find("slots filled",1,true),phase.." selection counter")
    check(spoken[#spoken]:find(phase=="Puzzle_FinalPhase" and "1 of 2" or "1 of 1",1,true),
        phase.." only includes the flyer in the final phase")
    live.update(c,"describe")
    check(spoken[#spoken]:find(row[3],1,true),phase.." overview can be repeated")
    local total=#spoken
    live.update(c)
    check(#spoken==total,phase.." overview does not repeat on idle ticks")
end
selected=true
live.update(c)
check(spoken[#spoken]:find("Selected. 1 of 3 slots filled",1,true),"selection progress follows the game fact")
selected=nil
live.update(c)
check(not spoken[#spoken]:find("slots filled",1,true),"unreadable selection facts have no guessed count")
selected=true
live.update(c,"next")
check(spoken[#spoken]:find("Vortex Club flyer. 2 of 2. 1 of 3 slots filled",1,true)
    and not spoken[#spoken]:find("clue",1,true),"the flyer is neither numbered nor counted as selected")
local language="en"
live.language=function()return language end
live.update(c,"describe")
check(spoken[#spoken]:find("spiral on its chest",1,true) and spoken[#spoken]:find("framed board",1,true),
    "Home describes the flyer and the board")
check(not spoken[#spoken]:find("..",1,true),"no duplicate sentence end")
language="fr"
live.update(c,"describe")
check(not spoken[#spoken]:find("spiral on its chest",1,true),"no English visual in a different game language")
language="en"
live.update(c,1)
check(#calls==2 and calls[2][1]==8 and calls[2][2]==0,"flyer opens with its own Look action")
live.update(c,2)
check(#calls==2 and spoken[#spoken]:find("No action",1,true),"flyer cannot be selected")
flyer.bHidden=true
live.update(c,1)
check(#calls==2 and spoken[#spoken]:find("1 of 1",1,true),"hidden flyer drops out without firing a stale action")
live.update(c,"help")
check(spoken[#spoken]:find("White outlines",1,true),"board help explains the selection marks")
-- When all the slots are filled, David's third coordinate sheet can
-- still be on the board with just Deselect. No synthetic Look action.
local log=clue(12)
phase,fact,selected="David_phase_Step2","E4_3C_ChloeRoom_LD_David_Clue03_is_Used_Step2",true
log.D9FactNamesForSelected=array({value(phase),value(fact)})
log.Actions=array({{bEnabled=true,ActionName=value("Interact02"),
    OverrideDisplayName=value("$GT_Sensen_Int_Deselect")}})
modules["scanner.sources"].registered=function()return {log} end
modules["scanner.actions"].translate=function()return "Deselect" end
live.update(c)
check(not spoken[#spoken]:find("yellow stripe",1,true),"browsing stays brief")
live.update(c,"describe")
check(spoken[#spoken]:find("yellow stripe highlights T P F T H L K",1,true)
    and spoken[#spoken]:find("2, Deselect",1,true),"Home includes the clue even with no Look")
live.update(c,1)
check(#calls==2 and spoken[#spoken]:find("No action",1,true),"Home adds no action")
live.update(c,"describe",true)
check(spoken[#spoken]:find("yellow stripe",1,true)
    and spoken[#spoken]:find("Not focused",1,true),"describe an unfocused clue with D-pad up")
-- Home can arrive in the interval between a board's stage fact
-- and its interaction actors. Only the description may wait.
local shown=modules["scanner.sources"].registered
live.reset()
modules["scanner.sources"].registered=function()return {} end
local quiet_at=#spoken
check(live.update(c,"describe") and live.update(c) and #spoken==quiet_at,"no clue before the board appears")
modules["scanner.sources"].registered=shown
live.update(c)
check(#spoken==quiet_at+1 and spoken[#spoken]:find("yellow stripe",1,true),
    "an early Home request accompanies the first layout")
live.update(c)
check(#spoken==quiet_at+1,"the pending description is consumed only once")
live.reset()
modules["scanner.sources"].registered=function()return {} end
live.update(c,"describe",true)
live.update(c,2)
modules["scanner.sources"].registered=shown
live.update(c)
check(#calls==2 and not spoken[#spoken]:find("yellow stripe",1,true),
    "a new command cancels Home without queuing a selection")
modules["scanner.sources"].registered=function()return {} end
live.update(c,"describe",true)
in_lock=true
check(not live.update(c,"describe") and not live.active(),"keypad retains its own reader")
in_lock=false
modules["scanner.sources"].registered=shown
live.update(c)
check(not spoken[#spoken]:find("yellow stripe",1,true),"leaving the board cancels pending detail")
local pad=require("scanner.pad").new()
pad:update(8,true,0)
check(#pad:update(8,false,1,false,true)==0,"held scanner direction cannot move the first clue")
pad:update(0,false,1.1,false,true)
check(pad:update(4,false,1.2,false,true)[1]=="previous" and
    pad:update(4,false,1.8,false,true)[1]=="previous","controller repeats while Max is held")
check(#pad:update(4,true,2.2,false,false)==0,"leaving the board cancels repeat")
pad:update(0x40,false,3,false,true)
check(#pad:update(0,true,3.1,false,false)==0,"leaving the board cancels a pending stick click")
return count
