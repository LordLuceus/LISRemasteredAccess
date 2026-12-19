-- Where scanner entries come from, in the live game. Read-only.
-- 1. The game's own interaction list: the player controller's interaction
--    component keeps RegisteredActors (LiSInteractionActor). An actor counts
--    when it is registered, not hidden, and has at least one enabled action.
--    Its name is objectName ("$GT_Sensen_Int_Bottle01"), translated by the game.
-- 2. Scene goals without a popup, keyed by the level and actor name.
local M={}
local rooms=require("scanner.rooms")
local barn=require("scanner.barn")
local function valid(o)
    local ok,r=pcall(function()return o~=nil and o:IsValid() and not o:HasAnyFlags(EObjectFlags.RF_BeginDestroyed|EObjectFlags.RF_FinishDestroyed)end)
    return ok and r==true
end
local function point(p)return {X=p.X,Y=p.Y,Z=p.Z}end
-- Scene goals. label_key is a mod catalog key (a goal has no game name).
M.goals={
    {level="E1_1A_CliffFuture_LD",actor="FaceTrigger_0",class="FaceTrigger",label_key="goal_lighthouse",through=200},
}
-- There are no interaction actors on the last visit to the junkyard.
-- The hideout has its own brush. The path crosses a wide trigger by
-- the bus. Aim beyond it so Max reaches the scene from the north.
local night_goals={
    {level="E4_9B_Junkyard_LD",actor="DNEVolume_1",class="DNEVolume",label_key="goal_e4_hideout",
        stand={X=-1152,Y=2208,Z=19}},
    {level="E4_9B_Junkyard_LD",actor="FaceTrigger_1",class="FaceTrigger",label_key="goal_e4_grave",
        stand={X=1890,Y=-220,Z=20}},
}
-- The jay has no interaction on the banister. Crossing the landing
-- sends it to the shelf. The waypoint uses that brush and the bird's
-- current description, without adding a Scare action.
local landing_goal={
    {level="E4_3A_Corridor_LD",actor="DNEVolume_1",class="DNEVolume",label_key="goal_e4_banister",
        stand={X=-41,Y=-674,Z=2},description_actor="LiSInteractionActor_BlueBird_0"},
}
M.report=function(_)end
M.trace_gates=false
M.gate_seen={}
local reported={}
local function report_once(id,line)if not reported[id] then reported[id]=true;M.report(line) end end
-- Object names: the game's own translator (LiSWidget:GetLocalizedString),
-- through a live widget or else the widget class's default object, cached per
-- language. If it fails, a readable name is made from the key itself
-- ("$GT_Sensen_Int_AnsweringMachine01" -> "Answering Machine") and reported.
M.language=function()return "" end
local cache,cache_lang,source_logged={},nil,false
local function as_string(v)
    if type(v)=="string" then return v end
    local ok,s=pcall(function()return v:ToString()end)
    if ok and type(s)=="string" then return s end
end
local function translators()
    local list={}
    for _,w in ipairs(FindAllOf("LiSWidget") or {}) do
        if valid(w) and not w:GetFullName():find("Default__",1,true) then list[#list+1]={w,"widget"};break end
    end
    local cdo=StaticFindObject("/Script/LiS.Default__LiSWidget")
    if valid(cdo) then list[#list+1]={cdo,"default_object"} end
    return list
end
function M.readable(key)
    local s=key:gsub("^%$GT_[%a]+_[%a]+_",""):gsub("%d+$","")
    s=s:gsub("(%l)(%u)","%1 %2"):gsub("_"," ")
    return s~="" and s or key
end
function M.translate(key)
    local lang=M.language()
    if lang~=cache_lang then cache,cache_lang={},lang end
    if cache[key] then return cache[key] end
    for _,t in ipairs(translators()) do
        local ok,v=pcall(function()return t[1]:GetLocalizedString(key)end)
        local s=ok and as_string(v) or nil
        if s and s~="" and not s:find("^%$") then
            if not source_logged then source_logged=true;M.report("scanner_translator source="..t[2]) end
            cache[key]=s;return s
        end
    end
    local s=M.readable(key)
    report_once("label:"..key,"scanner_source untranslated key="..key.." spoken="..s)
    cache[key]=s
    return s
end
M.text=function(key)return key end
local function component_of(controller)
    local found
    for _,c in ipairs(FindAllOf("LiSInteractionComponent") or {}) do
        local ok,own=pcall(function()return valid(c) and c:GetOwner():GetAddress()==controller:GetAddress()end)
        if ok and own then found=c;break end
    end
    return found
end
local availability=require("scanner.availability")
-- Enabled actions' conditions, copied out as plain values inside the walk.
-- Conditions are authored map data and do not change while the level is
-- loaded, so each object's are read once and kept (keyed by its full name,
-- which includes its level). Reading them walks arrays nested inside each
-- action - and another object's actions for actor conditions - the nested-walk
-- pattern that crashed the loader when repeated often (the cutscene check), so
-- it is not done on every scanner key press. Whether an action is enabled DOES
-- change in play, so that is read fresh each time with the same flat walk the
-- scanner has always used.
local condition_cache={}
local function all_conditions(actor)
    local key=nil;pcall(function()key=actor:GetFullName()end)
    if key and condition_cache[key] then return condition_cache[key] end
    local by_index={}
    local actions={}
    pcall(function()
        actor.Actions:ForEach(function(i,v)
            local ok,a=pcall(function()return v:get()end)
            if ok then actions[#actions+1]={i,a} end
        end)
    end)
    for _,p in ipairs(actions) do by_index[p[1]]=availability.read_conditions(p[2]) end
    if key then condition_cache[key]=by_index end
    return by_index
end
local function enabled_indices(actor)
    local list={}
    pcall(function()
        actor.Actions:ForEach(function(i,v)
            local ok,e=pcall(function()return v:get().bEnabled end)
            if ok and e==true then list[#list+1]=i end
        end)
    end)
    return list
end
local function enabled_conditions(actor)
    local on=enabled_indices(actor)
    if #on==0 then return {} end
    local all=all_conditions(actor)
    local list={}
    for _,i in ipairs(on) do list[#list+1]=all[i] or {} end
    return list
end
local function any_enabled(actor)return #enabled_conditions(actor)>0 end
-- Available now: some enabled action's story conditions hold (the game's rule).
local function available(actor,is_active)
    local list=enabled_conditions(actor)
    if #list==0 then return false end
    if not is_active then return true end
    for _,c in ipairs(list) do if availability.action_ok(c,is_active) then return true end end
    -- Diagnostic (test sessions): which story facts kept the object out.
    if M.trace_gates then pcall(function()
        local facts={}
        for _,c in ipairs(list) do for _,f in ipairs(c["and"]) do facts[#facts+1]=f.fact.."="..tostring(f.want).."/now="..tostring(is_active(f.fact)) end end
        M.report("scanner_story_gated id="..actor:GetFName():ToString().." conditions="..table.concat(facts,","))
    end) end
    return false
end
-- Story facts the game switches on only while the camera points at an object
-- (5 Nov). From all 158 object levels: facts that a level behaviour holding an
-- IA_CheckVisibility node both sets and clears, reviewed by hand to the ones
-- that are camera conditions (the rest are story state such as "Finished").
-- Each gates an object the player is meant to turn and look at.
M.LOOK_FACTS={
    E2_1A_Corridor_LD_Check_TP=true,
    E2_3A_Junkyard_LD_AllowLookFromBottomBottle=true,  -- bottle (look from below)
    E2_3A_Junkyard_LD_AllowPhotoBus=true,              -- school bus photo
    E2_4B_Corridor_LD_VortexBannerInScreen=true,       -- Vortex banner
    E3_1B_Corridor_LD_BrokenLampInScreen=true,         -- broken lamp, campus
    E3_6B_DinerPark_LD_Check_Truck=true,               -- truck photo, diner
}
-- Objects registered at any point during this level visit: id -> actor.
local remembered,remembered_world={},nil
local dropout_logged={}
M.action_conditions=all_conditions
function M.registered(controller)
    local component=component_of(controller)
    if not component then report_once("component","scanner_source error=no_interaction_component");return end
    -- Copy the actor references out first, then read them. Reading names
    -- inside the array iteration (calling GetLocalizedString there) broke the
    -- iteration in play: "Property type 'LiSInteractionActor' not supported".
    local actors={}
    component.RegisteredActors:ForEach(function(_,v)
        local ok,a=pcall(function()return v:get()end)
        if ok and valid(a) then actors[#actors+1]=a end
    end)
    return actors
end
-- Frank's Look tests E4_4A_Beach_FrankDead. The scene sets
-- E4_4A_FrankDead instead. Keep his visible model as a landmark
-- for Home if Look is unavailable. Never create an action for it.
local function beach_landmark(a,model,read)
    if a:GetFName():ToString()~="LiSInteractionActor_Frank_0"
        or not valid(model) or model.bHidden~=false
        or read("E4_4A_FrankDead")~=true
        or read("E4_4A_Beach_MeetingDoneOnce")~=true then return end
    return {id=a:GetFullName(),label=M.translate(a.objectName:ToString()),
        kind="goal",description_room="E4_4A_Beach_LD",pos=point(a:K2_GetActorLocation())}
end
local function interactions(controller,out)
    local w=nil;pcall(function()w=controller:GetWorld():GetFName():ToString()end)
    if w~=remembered_world then remembered={};remembered_world=w;dropout_logged={} end
    local is_active=availability.fact_reader(controller)
    local actors=M.registered(controller)
    if not actors then return end
    local seen={}
    local function read(a,registered)
            local ok,entry=pcall(function()
                if (registered and a.bIsRegistered~=true) or a.bNeedToHide==true then return nil end
                -- Hidden by the story (seen in the classroom: six students not yet in
                -- the scene are registered with their actor hidden).
                if a.bHidden==true then return nil end
                -- The object's visible model (ObjectActor) is hidden until the story
                -- shows it: the bathroom butterfly's model starts hidden and is
                -- revealed when it flies in, though its actions have no conditions.
                local model=nil;pcall(function()model=a.ObjectActor end)
                if valid(model) and model.bHidden==true then
                    if M.trace_gates then pcall(function()M.report("scanner_model_hidden id="..a:GetFName():ToString())end) end
                    return nil
                end
                if not available(a,is_active) then
                    -- "Look at it" conditions: a level script sets a *_Check_* fact
                    -- only while the camera points at the object (4 Nov: the diner
                    -- truck's Photo needs E3_6B_DinerPark_LD_Check_Truck, set by a
                    -- screen-centre check). Facing it is how the player meets
                    -- them, so the object stays listed for Face to turn to.
                    -- bObjectInDisplay is NOT permission to bypass story gates:
                    -- the classroom camera/pencilcase have it set before their
                    -- photo prerequisite. Relax only the reviewed camera facts.
                    local looking=function(f)if M.LOOK_FACTS[f] then return true end;return is_active(f) end
                    if not available(a,looking) then
                        if w=="E4_4A" then return beach_landmark(a,model,is_active) end
                        return nil
                    end
                end
                local key=a.objectName:ToString()
                if key=="" or key=="None" then return nil end
                local label=M.translate(key)
                local id=a:GetFullName()
                -- Doors are named for the room they lead to ("Science lab door").
                local door=rooms.door_label(id)
                if door then label=M.text("door_label",{name=door}) end
                -- Where to stand: the game's authored approach point, else the actor.
                local stand=nil
                local dummy=a.TapToMoveActor
                if valid(dummy) then stand=point(dummy:K2_GetActorLocation()) end
            -- The object's own interaction radius, when the level sets one (the
            -- diner truck: 23.5 m; the Photo action appeared at about 23 m).
            local zone=nil;pcall(function()local z=a.OverrideInnerZoneRadius;if type(z)=="number" and z>0 then zone=z end end)
                return {id=id,label=label,pos=point(a:K2_GetActorLocation()),stand=stand,actor=a,kind="interaction",zone=zone,
                    sublevel=rooms.sublevel(id),is_door=door~=nil or rooms.is_door_key(key),
                    door_like=door~=nil or rooms.door_like(id,key,label)~=false}
            end)
            if ok and entry then
                if w=="E4_6A" then
                    local prepared,err=pcall(barn.prepare_letter,entry)
                    if not prepared then report_once("letter","scanner_source letter_error="..tostring(err)) end
                end
                out[#out+1]=entry;seen[entry.id]=true;if registered then remembered[entry.id]=a end
            elseif not ok then report_once("read:"..tostring(#out),"scanner_source read_error="..tostring(entry)) end
    end
    for _,a in ipairs(actors) do
        -- Diagnostic (test sessions): the visibility state of every registered
        -- object, once per object, to find what marks story-gated ones.
        if M.trace_gates then pcall(function()
            local id=a:GetFName():ToString()
            local v={}
            for _,f in ipairs({"bHidden","bIsRegistered","bNeedToHide","bObjectInDisplay","bByPassVisiblityTest","bShowNameEvenIfNoActionAvailable","CurrentZoneStatus"}) do
                local ok,x=pcall(function()return a[f]end);v[#v+1]=f.."="..(ok and tostring(x) or "err")
            end
            local ok,h=pcall(function()return a:IsHidden()end);v[#v+1]="IsHidden="..(ok and tostring(h) or "err")
            local oa=nil;pcall(function()oa=a.ObjectActor end)
            if oa then local ok2,h2=pcall(function()return oa:IsHidden()end);v[#v+1]="object_hidden="..(ok2 and tostring(h2) or "err") end
            v[#v+1]="enabled="..tostring(any_enabled(a))
            local line=table.concat(v," ")
            if M.gate_seen[id]~=line then M.gate_seen[id]=line;M.report("scanner_gate id="..id.." "..line) end
        end) end
        read(a,true)
    end
    -- Objects the game registered earlier on this visit and has since dropped
    -- (3 Nov: the diner's truck and the dorms' broken lamp went on and off the
    -- list; the game deregisters some objects by distance). Kept, with the same
    -- story and visibility checks, so the list does not flicker.
    for id,a in pairs(remembered) do
        if not seen[id] then
            local before=#out
            local ok_valid=valid(a)
            if ok_valid then read(a,false) end
            -- Why a remembered object is or is not back on the list (3 Nov: the
            -- diner's truck still flickered; logged on each change).
            local why=not ok_valid and "invalid" or (#out>before and "kept") or "dropped"
            if why~="kept" and ok_valid then
                pcall(function()
                    local parts={}
                    for _,f in ipairs({"bIsRegistered","bNeedToHide","bHidden"}) do local ok2,x=pcall(function()return a[f]end);parts[#parts+1]=f.."="..(ok2 and tostring(x) or "err") end
                    local m=nil;pcall(function()m=a.ObjectActor end)
                    parts[#parts+1]="model_hidden="..tostring(valid(m) and m.bHidden==true)
                    parts[#parts+1]="enabled="..tostring(any_enabled(a))
                    -- Which story conditions say no (3 Nov: the truck is dropped
                    -- with every visible flag fine, so a condition must fail).
                    local is=availability.fact_reader(controller)
                    local bad={}
                    for _,c in ipairs(enabled_conditions(a)) do
                        for _,f in ipairs(c["and"] or {}) do local now=is(f.fact);if now~=nil and now~=f.want then bad[#bad+1]=f.fact.."="..tostring(now) end end
                        for _,f in ipairs(c["or"] or {}) do bad[#bad+1]="or:"..f.fact.."="..tostring(is(f.fact)) end
                    end
                    parts[#parts+1]="failing="..(#bad>0 and table.concat(bad,",") or "none")
                    why=why.." "..table.concat(parts," ")
                end)
            end
            local short=id:match("LiSInteractionActor_(.+)$") or id
            if dropout_logged[id]~=why then dropout_logged[id]=why;M.report("scanner_remembered "..short.." "..why) end
        end
    end
end
local function goals(out,definitions)
    local classes={}
    for _,g in ipairs(definitions) do
        classes[g.class]=classes[g.class] or FindAllOf(g.class) or {}
        for _,a in ipairs(classes[g.class]) do
            local ok,match=pcall(function()return valid(a) and a:GetFName():ToString()==g.actor and a:GetFullName():find(g.level,1,true)~=nil end)
            if ok and match then
                local o,e={X=0,Y=0,Z=0},{X=0,Y=0,Z=0}
                local centre=point(a:K2_GetActorLocation())
                if pcall(function()a:GetActorBounds(true,o,e)end) then centre=point(o) end
                -- A doorway-style trigger (FaceTrigger: width, height, front and
                -- back actor lists) fires when Max passes through it, not when she
                -- stands inside it. The walk aims past its centre (see through=).
                local stand=g.stand and point(g.stand) or {X=centre.X,Y=centre.Y,Z=centre.Z-(e.Z or 0)}
                out[#out+1]={id=a:GetFullName(),label=M.text(g.label_key),pos=centre,stand=stand,kind="goal",
                    through=g.through,description_room=g.description_actor and g.level,description_actor=g.description_actor}
            end
        end
    end
end
-- Exits (loading zones). They are not interaction objects: a DNEVolume whose
-- behaviour components show the game's own exit prompt ("[action_interact] Go
-- To The Main Campus"), stored in the volume's string parameters
-- (ExposParam_STRING, $GT_HUD_Int_...). Found that way in every Episode 1 map
-- that has one. Listed only while one of its behaviour components is active
-- (the corridor has four, one per story stage), and named from the prompt with
-- the key placeholder removed. Max walks into the volume (its live bounds, not
-- the actor pivot, which can lie outside it); the game's own prompt then
-- appears and is used as usual.
local exit_keys_cache={}
local function exit_key(volume)
    local id=nil;pcall(function()id=volume:GetFullName()end)
    if id and exit_keys_cache[id]~=nil then return exit_keys_cache[id] or nil end
    local key=false
    for _,p in ipairs(FindAllOf("ExposParam_STRING") or {}) do
        local ok,hit=pcall(function()
            if p:GetOuter():GetAddress()~=volume:GetAddress() then return nil end
            local v=p.ParamValue:ToString()
            if v:find("^%$GT_HUD_Int_") then return v end
        end)
        if ok and hit then key=hit;break end
    end
    if id then exit_keys_cache[id]=key end
    return key or nil
end
local function exit_active(volume)
    local active=false
    pcall(function()
        for _,c in ipairs(FindAllOf("DNEBehaviorComponent") or {}) do
            local ok,on=pcall(function()return c:GetOuter():GetAddress()==volume:GetAddress() and c.bActive==true end)
            if ok and on then active=true;break end
        end
    end)
    return active
end
function M.exit_label(text)
    -- "[action_interact] Go To The Main Campus" -> "Go To The Main Campus"
    local s=text:gsub("%[[%w_]+%]",""):gsub("^%s+",""):gsub("%s+$","")
    return s
end
local function exits(out,controller)
    for _,v in ipairs(FindAllOf("DNEVolume") or {}) do
        local ok,entry=pcall(function()
            if not valid(v) then return nil end
            local key=exit_key(v)
            if not key then return nil end
            if not exit_active(v) then return nil end
            local o,e={X=0,Y=0,Z=0},{X=0,Y=0,Z=0}
            local native_prompt=key=="$GT_HUD_Int_GoToTheJunkyard" and v:GetFullName():find("E4_6A_DarkRoom_LD",1,true)~=nil
            if native_prompt then
                o,e=barn.exit_bounds(v,controller,availability.fact_reader(controller))
                if not o then return nil end
            else
                -- This engine's GetActorBounds takes three arguments.
                v:GetActorBounds(false,o,e)
                -- The VIP brush can register before Chloe arrives. All
                -- four Victoria endings set this fact. The level widget
                -- itself shows the exit button when Max reaches Chloe.
                if key=="$GT_HUD_Int_LeavePartyChloe" and v:GetFullName():find("E4_8B_VIP_LD",1,true) then
                    if availability.fact_reader(controller)("E4_8B_ChloeInVIP")~=true then return nil end
                    native_prompt=true
                elseif key=="$GT_HUD_Int_CallChloe" and v:GetFullName():find("E4_3B_LivingRoom_LD",1,true) then
                    native_prompt=true
                elseif key=="$GT_HUD_Int_LeaveHospital" and v:GetFullName():find("E4_3E_Hospital_LD",1,true) then
                    native_prompt=true
                elseif key=="$GT_HUD_Int_GoToBoy" and v:GetFullName():find("E4_5B_CampusB_LD",1,true) then
                    native_prompt=true
                elseif key=="$GT_HUD_Int_GoToCampusB03" and v:GetFullName():find("E4_5A_Corridor_LD",1,true) then
                    -- Max is already in the exit when the fight ends.
                    -- The button appears before walking control returns.
                    native_prompt=true
                end
            end
            local centre=point(o)
            local prompt=M.translate(key)
            local label=M.exit_label(prompt)
            return {id=v:GetFullName(),label=M.text("exit_label",{name=label}),pos=centre,
                stand={X=centre.X,Y=centre.Y,Z=centre.Z-(e.Z or 0)},kind="exit",
                prompt=prompt,native_prompt=native_prompt,extent={X=e.X,Y=e.Y,Z=e.Z}}
        end)
        if ok and entry then
            out[#out+1]=entry
            report_once("exit_found:"..entry.id,string.format("scanner_exit label=%s at=%.0f,%.0f,%.0f",entry.label,entry.pos.X,entry.pos.Y,entry.pos.Z))
        elseif not ok then report_once("exit:"..tostring(#out),"scanner_source exit_error="..tostring(entry)) end
    end
end
-- Active exits only (for announcing the exit prompt when Max is inside one).
function M.exits(controller)
    local out={}
    exits(out,controller)
    return out
end
-- The ending nightmare's guide (nightmare/guide.lua): one entry, at the next
-- step along the doe's route, worked out afresh from Max's position.
M.guide=require("nightmare.guide")
local function in_ending(controller)
    local ok,name=pcall(function()return controller:GetWorld():GetFName():ToString()end)
    return ok and name=="E1_6B"
end
M.in_ending=in_ending
function M.guide_entry(controller)
    if not in_ending(controller) then return nil end
    local G=M.guide
    local p=nil;pcall(function()p=point(controller.Pawn:K2_GetActorLocation())end)
    if not p then return nil end
    local is_active=availability.fact_reader(controller)
    local held=function(h)if h=="logs" then return G.logs_held(function(f)return is_active(f)==true end) end end
    local i=G.current(p,held)
    local st=G.STEPS[i]
    local name=M.text(st.label)
    local label=M.text("guide_entry",{name=name})
    -- name as well as label: the scanner list adds name, but a chained guide
    -- walk takes this entry straight from here.
    return {id="nightmare_guide",label=label,name=label,pos={X=st.X,Y=st.Y,Z=st.Z},
        stand={X=st.X,Y=st.Y,Z=st.Z},kind="guide",through=st.through,persist=st.persist,reach=st.reach,wait_fact=st.wait_fact,step=i,steps=#G.STEPS,step_name=name,step_id=st.id}
end
-- While Max chooses a shooting target, only the targets: objects whose
-- enabled action is "Shoot" (the plank, monitors, barrel and rim; then the gas
-- tank, bumper, windshield and tire), in the scanner's usual order.
M.shoot_action=function(actor)
    local found=false
    pcall(function()
        actor.Actions:ForEach(function(_,v)
            local ok,x=pcall(function()return v:get()end)
            if ok and not found then
                local on=false;pcall(function()on=x.bEnabled==true end)
                -- The pop-up says "Shoot" from the action's display override
                -- ($GT_HUD_Action_Shoot); its ActionName may be a generic one.
                local n,o="",""
                pcall(function()n=x.ActionName:ToString()end)
                pcall(function()o=x.OverrideDisplayName:ToString()end)
                if on and (n:find("Shoot") or o:find("Shoot")) then found=true end
            end
        end)
    end)
    return found
end
-- The room Max is in (sub-level key) after the last collect, and its spoken name.
M.room=nil
M.ROOM_REACH=50  -- cm: floor samples around Max for the room vote
-- Room filtering on/off (F4 / hold left stick + click right stick). On by
-- default; off lists every object as before, with room names still spoken.
M.ROOM_FILTER=true
function M.toggle_room_filter()M.ROOM_FILTER=not M.ROOM_FILTER;M.report("scanner_room_filter="..tostring(M.ROOM_FILTER));return M.ROOM_FILTER end
-- Floors. Every room's floor is in that room's own geometry level, so the
-- floor under a point names its room exactly (3 Nov: the object vote said
-- "Chloe's room" well into the corridor, because her objects were still the
-- nearest).
local function floor_room(controller,p,ignore,depth)
    local room=nil
    pcall(function()
        local lib=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
        local hit={}
        local ok=lib:LineTraceSingle(controller,{X=p.X,Y=p.Y,Z=p.Z+60},{X=p.X,Y=p.Y,Z=p.Z-(depth or 300)},0,false,ignore or {},0,hit,true,{R=1,G=0,B=0,A=1},{R=0,G=1,B=0,A=1},0)
        if ok then room=rooms.room_of(hit.Actor:Get():GetFullName()) end
    end)
    return room
end
M.floor_room=floor_room
-- Same standing-position vote for scanner classification and way arrival.
-- p is capsule/standing position, not a navigation point at the feet.
function M.standing_room(controller,p,current)
    local pawn=nil;pcall(function()pawn=controller.Pawn end)
    local keys={floor_room(controller,p,{pawn})}
    for i=0,3 do
        local a=i*math.pi/2
        keys[i+2]=floor_room(controller,{X=p.X+math.cos(a)*M.ROOM_REACH,Y=p.Y+math.sin(a)*M.ROOM_REACH,Z=p.Z},{pawn})
    end
    return rooms.floor_key(rooms.vote(keys,5,current),p)
end
-- The room of the GROUND below a high point: every surface down the line, the
-- lowest one that names a room (3 Nov: the scared bird at 2513,-659, 1.5 m up
-- over the garden; the first surface below it was the living room's - the
-- house's eaves - so it stayed on the living-room list).
local function ground_room(controller,p)
    local found,n=nil,0
    local ok,err=pcall(function()
        local lib=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
        local hits={}
        lib:LineTraceMulti(controller,{X=p.X,Y=p.Y,Z=p.Z+60},{X=p.X,Y=p.Y,Z=p.Z-5000},0,true,{},0,hits,true,{R=1,G=0,B=0,A=1},{R=0,G=1,B=0,A=1},0)
        local low=nil
        local function one(h)
            pcall(function()
                local hit=h
                if type(h)=="userdata" or (type(h)=="table" and h.get) then local ok2,g=pcall(function()return h:get()end);if ok2 and g then hit=g end end
                local r=rooms.room_of(hit.Actor:Get():GetFullName())
                local z=hit.ImpactPoint.Z
                n=n+1
                if r and (not low or z<low) then low=z;found=r end
            end)
        end
        -- UE4SS fills an out array as a plain Lua list (3 Nov: the earlier
        -- hits:ForEach failed silently, so every moved object fell back).
        if type(hits)=="table" and #hits>0 then for _,h in ipairs(hits) do one(h) end
        else pcall(function()hits:ForEach(function(_,h)one(h)end)end) end
    end)
    if not ok then report_once("ground_room","scanner_ground_error="..tostring(err)) end
    return found,n
end
M.ground_room=ground_room
-- Rooms around each door-like object, measured once per level visit: floors
-- 120 cm away in eight directions. Two or more rooms = a way between them.
local joins_cache,joins_world={},nil
-- Objects that move (3 Nov: the scared bird flies from the living room out to
-- the garden, but its level is still the living room's). An object more than
-- MOVED_CM from where it was first seen takes its room from the floor under
-- it now; re-measured only when it has moved again.
M.MOVED_CM=150
-- Short-lived route evidence: doors can change without a level/room change.
local ways_cache={}
M.way_clock=os.time
M.WAY_REFRESH=3 -- seconds; includes previously empty results
M.WAY_MOVE=150  -- cm; re-evaluate from a meaningfully different position
M.WAY_STEP=50     -- cm between floor samples along a route
M.WAY_INTO=120    -- cm past the threshold for the entry's point
M.WAY_TRIES=12    -- candidate points tried per room
M.WAY_DOOR_NEAR=250 -- cm: a door this close to a route's threshold is the way
-- Rooms' geometry, measured once per level visit: for every room, the
-- positions of its geometry actors (floors, walls). Lets a way be found into a
-- room none of whose objects the game has registered (3 Nov: no bathroom
-- object was ever in the list, so the first version had nothing to aim at).
-- Also logs, once, how many interaction objects each room has in the world
-- against how many the player's component registered.
local geometry=nil
local world_objects={}
local function room_geometry(controller)
    if geometry then return geometry end
    geometry={}
    pcall(function()
        for _,a in ipairs(FindAllOf("StaticMeshActor") or {}) do
            pcall(function()
                local r=rooms.room_of(a:GetFullName())
                if not r then return end
                local g=geometry[r];if not g then g={};geometry[r]=g end
                if #g<400 then local v=a:K2_GetActorLocation();g[#g+1]={X=v.X,Y=v.Y,Z=v.Z} end
            end)
        end
    end)
    world_objects={}
    pcall(function()
        local world={}
        for _,a in ipairs(FindAllOf("LiSInteractionActor") or {}) do
            pcall(function()
                local r=rooms.sublevel(a:GetFullName());if not r then return end
                world[r]=(world[r] or 0)+1
                local v=a:K2_GetActorLocation()
                -- Placeholders sit at the level origin (the bathroom bird at 0,-2).
                if math.abs(v.X)+math.abs(v.Y)>50 then
                    local l=world_objects[r];if not l then l={};world_objects[r]=l end
                    l[#l+1]={X=v.X,Y=v.Y,Z=v.Z}
                end
            end)
        end
        local parts={}
        for r,n in pairs(world) do parts[#parts+1]=r.."="..n end
        table.sort(parts)
        local g={};for r,list in pairs(geometry) do g[#g+1]=r.."="..#list end;table.sort(g)
        M.report("scanner_rooms_world objects "..table.concat(parts,",").." | geometry "..table.concat(g,","))
    end)
    return geometry
end
-- Pure: the room whose geometry point is nearest to p on the ground plan.
function M.nearest_room(geo,p)
    local best,bd=nil,math.huge
    for r,list in pairs(geo or {}) do
        for _,v in ipairs(list) do
            local d=(v.X-p.X)^2+(v.Y-p.Y)^2
            if d<bd then bd=d;best=r end
        end
    end
    return best
end
-- Ways follow complete, doorway-aware native paths, not room-pair proxies.
local function ways_from(controller,out,room,p)
    local now=M.way_clock()
    local signature={}
    for _,e in ipairs(out) do
        if e.pos then signature[#signature+1]=tostring(e.id)..":"..tostring(e.sublevel)..":"..math.floor(e.pos.X/100)..","..math.floor(e.pos.Y/100)..","..math.floor(e.pos.Z/100) end
    end
    table.sort(signature);signature=table.concat(signature,";")
    local cached=ways_cache[room]
    if cached and now-cached.time<M.WAY_REFRESH and cached.signature==signature
        and (p.X-cached.pos.X)^2+(p.Y-cached.pos.Y)^2+(p.Z-cached.pos.Z)^2<M.WAY_MOVE^2 then return cached.found end
    local found={}
    ways_cache[room]={time=now,pos={X=p.X,Y=p.Y,Z=p.Z},signature=signature,found=found}
    M.report("scanner_room_ways_check room="..tostring(room))
    local route=require("nav.route")
    local doors=require("nav.doors")
    local survey -- shared lazily across all candidate rooms in this refresh
    -- Candidate points per other room: its registered objects, else its
    -- objects in the world, else its geometry; nearest to Max first.
    local cands={}
    local function add(r,v)
        if r==room then return end
        local l=cands[r];if not l then l={};cands[r]=l end
        l[#l+1]={d=(v.X-p.X)^2+(v.Y-p.Y)^2,pos=v}
    end
    for _,e in ipairs(out) do
        if e.kind=="interaction" and e.sublevel and e.pos then add(e.sublevel,e.pos) end
    end
    local best={}
    -- Rooms with no registered object: aim at their objects in the world (the
    -- game had not registered any of the bathroom's six), else their geometry.
    local geo=room_geometry(controller)
    for r,list in pairs(world_objects) do for _,v in ipairs(list) do add(r,v) end end
    for r,list in pairs(geo) do for _,v in ipairs(list) do add(r,v) end end
    for r,l in pairs(cands) do table.sort(l,function(a,c)return a.d<c.d end);best[r]=l end
    for target,list in pairs(best) do
        local okw,errw=pcall(function()
            -- Objects hang on walls and above the floor (3 Nov: the mirror, 1 m
            -- up a wall, never projected with a 50 cm search): try each
            -- candidate at floor height with a 150 cm search, nearest first.
            local oks,start=route.project(controller,p)
            if not oks then M.report("scanner_room_way_none "..room.." -> "..target.." reason=unprojected_start");return end
            local tried,planned,complete=0,0,0
            local represented={}
            local function prepare()
                if not survey then survey=doors.survey(controller,controller.Pawn,function()end) end
                for _,e in ipairs(out) do
                    if e.door_like and e.pos then
                        local nearest,dist=nil,M.WAY_DOOR_NEAR^2
                        for _,d in ipairs(survey) do
                            local dd=(e.pos.X-d.centre.X)^2+(e.pos.Y-d.centre.Y)^2
                            if math.abs(e.pos.Z-d.centre.Z)<200 and dd<dist then nearest=d;dist=dd end
                        end
                        if nearest then represented[nearest]=true end
                    end
                end
            end
            local function evaluate(pts)
                complete=complete+1
                -- Sample actual native legs, retaining their bends for activation.
                local samples,keys,segments={},{},{}
                for i=2,#pts do
                    local a,c=pts[i-1],pts[i]
                    local len=math.sqrt((c.X-a.X)^2+(c.Y-a.Y)^2)
                    local steps=math.max(1,math.ceil(len/M.WAY_STEP))
                    for s=0,steps-1 do
                        local f=s/steps
                        samples[#samples+1]={X=a.X+(c.X-a.X)*f,Y=a.Y+(c.Y-a.Y)*f,Z=a.Z+(c.Z-a.Z)*f}
                        segments[#samples]=i
                    end
                end
                samples[#samples+1]=pts[#pts];segments[#samples]=#pts
                for i,sp in ipairs(samples) do
                    local floor=floor_room(controller,{X=sp.X,Y=sp.Y,Z=sp.Z+40},{})
                    keys[i]=rooms.floor_key(floor,sp)
                end
                local i,k=rooms.entered(keys,#samples,room)
                if k~=target then
                    M.report(string.format("scanner_room_way_none %s -> %s first=%s samples=%d",room,target,tostring(k),#samples))
                    return false
                end
                local j=i
                for n=i+1,math.min(#samples,i+math.floor(M.WAY_INTO/M.WAY_STEP)) do
                    if keys[n]~=target then break end
                    j=n
                end
                local via,avoid,prefix={},{},{pts[1]}
                for n=2,segments[j]-1 do via[#via+1]=pts[n];prefix[#prefix+1]=pts[n] end
                via[#via+1]=samples[j];prefix[#prefix+1]=samples[j]
                for d in pairs(represented) do
                    -- A listed portal represents only itself, regardless of
                    -- whether the collision survey reports it open or closed.
                    if doors.represents(prefix,d) then
                        M.report(string.format("scanner_room_way_skip %s -> %s reason=represented_portal doorway=%s",room,target,tostring(d.index)))
                        return false
                    end
                    avoid[#avoid+1]={centre=d.centre,nx=d.nx,ny=d.ny}
                end
                -- The current standing vote is NOT target. A goal already in
                -- follower acceptance range could announce arrival without a
                -- room transition; keep looking for a meaningful approach.
                local arrival=require("nav.arrival")
                if (samples[j].X-p.X)^2+(samples[j].Y-p.Y)^2<=arrival.RADIUS^2
                    and math.abs(samples[j].Z-start.Z)<=arrival.HEIGHT then return false end
                found[#found+1]={room=target,pos=samples[j],via=via,avoid=avoid}
                M.report(string.format("scanner_room_way %s -> %s at=%.0f,%.0f via=%d",room,target,samples[j].X,samples[j].Y,#via))
                return true
            end
            -- First keep the usual geometry/object route, including openings
            -- the mesh-name survey does not discover. Duplicates reject THIS
            -- route, never the whole target room.
            for _,c in ipairs(list) do
                if tried>=M.WAY_TRIES then break end
                tried=tried+1
                local o,goal=route.project(controller,{X=c.pos.X,Y=c.pos.Y,Z=p.Z},{X=150,Y=150,Z=300})
                if o and goal and floor_room(controller,{X=goal.X,Y=goal.Y,Z=goal.Z+40},{})==target then
                    prepare()
                    planned=planned+1
                    local plan,pts=doors.plan(controller,controller.Pawn,start,goal,function()end,nil,survey)
                    if plan~=false and pts and #pts>=2 and evaluate(pts) then return end
                end -- projected candidate in target room
            end -- try other candidates, including after a missing/blocked route
            -- A shorter represented entrance must not hide a distinct portal.
            -- Query its near side and crossing explicitly, not another final
            -- destination whose shortest route could use the same bad door.
            prepare()
            local avoid={};for d in pairs(represented) do avoid[#avoid+1]=d end
            for _,d in ipairs(survey) do
                if d.state=="open" and not represented[d] and d.sides then
                    for order=1,2 do
                        local near,far=d.sides[order],d.sides[3-order]
                        if near and far and floor_room(controller,{X=far.X,Y=far.Y,Z=far.Z+40},{})==target then
                            local pts=doors.approach(controller,controller.Pawn,start,{near,far},function()end,survey,avoid)
                            if pts and evaluate(pts) then return end
                        end
                    end
                end
            end
            M.report(string.format("scanner_room_way_none %s -> %s reason=no_usable_route tried=%d planned=%d complete=%d",room,target,tried,planned,complete))
        end)
        if not okw then M.report("scanner_room_way_none "..room.." -> "..target.." reason=error "..tostring(errw)) end
    end
    return found
end
local first_seen,moved_room={},{}
local function joins_of(controller,e)
    if joins_cache[e.id]~=nil then return joins_cache[e.id] or nil end
    local keys={}
    for i=0,7 do
        local a=i*math.pi/4
        keys[i+1]=floor_room(controller,{X=e.pos.X+math.cos(a)*120,Y=e.pos.Y+math.sin(a)*120,Z=e.pos.Z})
    end
    local set,isjoin=rooms.joins(keys,8)
    joins_cache[e.id]=isjoin and set or false
    if isjoin then
        local names={};for k in pairs(set) do names[#names+1]=k end;table.sort(names)
        M.report("scanner_door_joins "..tostring(e.label).." rooms="..table.concat(names,","))
    end
    return isjoin and set or nil
end
-- The room step of collect, on its own so it can be tested with a fake world:
-- room from the floor under Max (the object vote where no room floor is
-- found: open areas built as one level, or a missed trace), doors judged by
-- the floors around them, then the filter.
-- Choose from the exact available interaction entries used when F4 exposes the
-- full list. Do not retain actors in the room-way route cache or invent points.
-- Doors can be usable from the wrong side of a boundary; prefer room contents.
function M.way_target(entries,target,p)
    local best,distance
    for _,e in ipairs(entries) do
        if e.kind=="interaction" and e.actor and e.sublevel==target
            and not e.is_door and not e.door_like and e.pos then
            local at=e.stand or e.pos
            local d=(at.X-p.X)^2+(at.Y-p.Y)^2+(at.Z-p.Z)^2
            if not best or d<distance or (d==distance and tostring(e.id)<tostring(best.id)) then
                best,distance=e,d
            end
        end
    end
    return best
end
-- These actors lack a usable approach from one or both sides.
-- Pick the standing point by Max's room. Keep the actor as the camera target.
local bathroom_switch={X=392,Y=-990,Z=2}
-- The same threshold in both timelines. Allow for the follower stopping
-- 30 cm short of the stand, with the handle about 24 cm above Max's centre.
local chloe_inside={X=-17,Y=-408,Z=1}
local chloe_outside={X=59,Y=-503,Z=1}
local approaches={
    -- Coming straight from the stairs in the other timeline puts Max
    -- farther to the left of the handle. Leave room for the camera.
    E4_2A_Corridor_LD={ChloeDoor_21={X=71,Y=-496,Z=1},LightSwitch_35=bathroom_switch},
    E4_2A_Bathroom_LD={LightSwitch_35=bathroom_switch},
    E4_2A_ChloeRoom_LD={ChloeDoor_21=chloe_inside},
    -- No navmesh by Joyce's bed. A large stopping radius leaves Max just
    -- outside the 100 cm interaction zone when she returns to the hall.
    E4_2A_ParentsRoom_LD={ParentRoom_4={X=-152,Y=-883,Z=1,reach=25}},
    E4_2B_Garage_LD={
        SickRoomDoor_4={X=907,Y=289,Z=2},Window_21={X=1388,Y=507,Z=-22,reach=20},
        -- The drawer and album share an approach. Stand closer to the
        -- books so the edge of the dresser doesn't obscure the album.
        PhotoAlbum_2={X=1354,Y=650,Z=-22},
    },
    E4_2B_Garden_LD={Window_21={X=1545,Y=507,Z=-16,reach=20}},
    E4_3A_ChloeRoom_LD={ChloeRoomDoor_3=chloe_inside},
    E4_3A_Corridor_LD={ChloeRoomDoor_3=chloe_outside,LightSwitch_3=bathroom_switch},
    E4_3A_Bathroom_LD={LightSwitch_3=bathroom_switch},
    -- The patio door closes behind Max in both directions. Its pivot
    -- is in the glass. Stop within the 125 cm zone on the current side.
    E4_3B_LivingRoom_LD={BayWindow_1={X=1195,Y=-321,Z=1,reach=25}},
    E4_3B_Garden_LD={BayWindow_1={X=1342,Y=-321,Z=-16,reach=25}},
    E4_5A_NathanRoom_LD={NathanDoorEntry_4={X=-185,Y=1265,Z=2}},
    E4_8B_SwimPool_LD={
        -- Pool DNEVolume_0 enables Photo in a narrow strip on the
        -- deck. The actor itself is up at the windows, over the pool.
        TwoMoons_2={X=2496,Y=-3776,Z=8},
        LineDrum_1={X=1125,Y=-4580,Z=8},
    },
}
-- One closed garage door has separate interaction actors ten centimetres
-- apart. One tests the lock from the hall, the other opens it from inside.
local garage_sides={
    Door01_4={room="E4_3B_Garage_LD",label="goal_e4_garage_inside",stand={X=70,Y=90,Z=-25}},
    Door02_5={room="E4_3B_LivingRoom_LD",label="goal_e4_garage_hall",stand={X=69,Y=-46,Z=1}},
}
-- Pompidou's two ungated targets become visible while he is still
-- lunging. Only the ground placement can be approached after the shot.
-- The duplicate is a placeholder attached high above Frank's spine.
local function beach_entries(entries,read,player)
    for i=#entries,1,-1 do
        local e=entries[i]
        if e.kind=="interaction" and e.sublevel=="E4_4A_Beach_LD" then
            local actor=e.id:match("PersistentLevel%.LiSInteractionActor_([%w_]+)$")
            if actor=="Pompidou_17"
                or (actor=="Pompidou_3" and read("E4_4A_Beach_PompidouDead")~=true)
                or (actor=="Frank_0" and read("E4_4A_FrankDead")~=true) then
                table.remove(entries,i)
            end
        end
    end

    -- The RV has two distance tests, neither backed by a DNEVolume.
    -- The completed conversation starts just one exit. During a forced
    -- rewind the meeting flag alone cannot tell us whether Max can leave.
    if read("E4_4A_Beach_MeetingDoneOnce")~=true or read("Chloe_End")==true then return end
    local dead=read("E4_4A_FrankDead")
    local alive=read("E4_4A_FrankAlive_Friend") or read("E4_4A_FrankAlive_Foe")
    if dead==nil or alive==nil or dead==alive then return end
    if dead and read("E4_4A_Beach_InteractionOff")==true then
        for i,e in ipairs(entries) do
            -- Pompidou's Look stays at the old dish, over seven metres
            -- from him. There is no actionable prompt there. Point Home
            -- and Face at his body by the blood decal (InterpActor_31).
            if e.kind=="interaction" and e.sublevel=="E4_4A_Beach_LD" and e.pos
                and e.id:match("PersistentLevel%.LiSInteractionActor_Pompidou_3$")
                and (e.pos.X-1588)^2+(e.pos.Y-3731)^2<30^2 then
                entries[i]={id=e.id,kind="goal",label=e.label,description_room=e.sublevel,center_view=true,
                    pos={X=849,Y=3836,Z=48},stand={X=937,Y=3695,Z=43}}
            elseif e.kind=="goal" and e.description_room=="E4_4A_Beach_LD"
                and e.id:match("PersistentLevel%.LiSInteractionActor_Frank_0$") then
                -- Stand on the nearer side of Frank. His body blocks a
                -- straight path to the landmark's point on his chest.
                e.center_view=true
                e.stand=player.X<1100 and {X=981,Y=3700,Z=43} or {X=1240,Y=3700,Z=43}
            end
        end
    end
    -- ExitPromptManager uses Dummy 7 (150 cm) or Dummy 5 (300 cm).
    local p=dead and {X=826,Y=2710,Z=111} or {X=1306,Y=656,Z=131}
    -- Chloe stands on the second marker. Stop in front of her.
    local stand=dead and p or {X=1244,Y=796,Z=32}
    local prompt=M.translate("$GT_HUD_Int_LeaveBeach")
    entries[#entries+1]={
        id=dead and "beach_exit_7" or "beach_exit_5",kind="exit",
        -- Knock before Chloe reaches the steps and her interaction
        -- stays disabled even when she is waiting at the truck.
        description_room="E4_4A_Beach_LD",description_actor="LiSInteractionActor_CHChloe_1",
        label=M.text("exit_label",{name=M.exit_label(prompt)}),
        pos=p,stand=stand,native_prompt=true,prompt=prompt,
    }
end
function M.by_room(controller,out,p)
    M.position=p
    local world=nil;pcall(function()
        local w=controller:GetWorld()
        world=w:GetFName():ToString()
        pcall(function()world=world..":"..tostring(w:GetAddress())end)
    end)
    M.visit=world
    if world then pcall(function()M.visit=world..":"..tostring(controller:GetAddress())end) end
    if world~=joins_world then joins_cache={};joins_world=world;first_seen={};moved_room={};ways_cache={};geometry=nil end
    M.junkyard,M.below_loft=nil,nil
    if world and world:match("^[^:]+")=="E4_9B" then
        M.junkyard={tagged=availability.fact_reader(controller)("E2_3A_MIN_RachelWasHere")}
    elseif world and world:match("^[^:]+")=="E4_4A" then
        beach_entries(out,availability.fact_reader(controller),p)
    elseif world and world:match("^[^:]+")=="E4_6A" then
        -- Goals survive the normal room filter. Keep the empty fence
        -- post out of the barn and underground lists unless F4 is on.
        local read=availability.fact_reader(controller)
        barn.perch(out,M.text,read,M.ROOM_FILTER and barn.area(p)~="barn_outside")
        -- Two observed returns from the motor scene put the pawn on
        -- the ground directly under its intended loft position. Keep
        -- routing on the real floor and explain the mismatch on entry.
        if (p.X-7)^2+(p.Y-260)^2+(p.Z-377)^2<=45^2 then
            M.below_loft=read("E4_6A_OldFarm_MaxOn2ndFloor")==true
        end
    elseif world and world:match("^[^:]+")=="E4_8B" then
        rooms.party_entries(out,p)
    end
    for _,e in ipairs(out) do
        if (e.description_room or e.sublevel)=="E4_3A_Corridor_LD" and e.kind=="interaction"
            and e.id:match("PersistentLevel%.LiSInteractionActor_BlueBird_0$") then
            -- The actor belongs to the hall even when the bird is
            -- already on the shower on the first scan or after rewind.
            e.description_room="E4_3A_Corridor_LD"
            local read=availability.fact_reader(controller)
            local shower=read("BirdSpot1")==true
            e.sublevel=shower and "E4_3A_Bathroom_LD" or e.description_room
            -- At both perches the bird's own position is above the floor.
            if shower then e.stand={X=530,Y=-1028,Z=2}
            elseif read("BirdSpot3")==true then e.stand={X=-243,Y=-770,Z=2}
            else e.stand=nil end
        elseif e.kind=="interaction" and e.pos and e.sublevel then
            local f=first_seen[e.id]
            if not f then first_seen[e.id]={X=e.pos.X,Y=e.pos.Y}
            elseif (e.pos.X-f.X)^2+(e.pos.Y-f.Y)^2>M.MOVED_CM^2 then
                local m=moved_room[e.id]
                if not m or (e.pos.X-m.X)^2+(e.pos.Y-m.Y)^2>100^2 then
                    -- A flying or perched object can be metres up: trace far
                    -- down; if that finds no room, the room whose geometry is
                    -- nearest on the ground plan (3 Nov: the bird, 14 m out,
                    -- never got a room from a 3 m trace).
                    local r,hits=ground_room(controller,e.pos)
                    local how="ground"..(hits and ("/"..hits) or "")
                    if not r then r=floor_room(controller,e.pos,{},5000);how="floor" end
                    if not r then r=M.nearest_room(room_geometry(controller),e.pos);how="geometry" end
                    moved_room[e.id]={X=e.pos.X,Y=e.pos.Y,room=r}
                    M.report(string.format("scanner_moved %s at=%.0f,%.0f,%.0f room=%s by=%s",tostring(e.label),e.pos.X,e.pos.Y,e.pos.Z,tostring(r),how))
                    m=moved_room[e.id]
                end
                if m.room then
                    -- A moving interaction may be on another room's
                    -- floor now. Its authored description stays with it.
                    if e.sublevel:match("^E4_") then e.description_room=e.sublevel end
                    e.sublevel=m.room
                end
            end
        end
    end
    -- Floor under Max and 50 cm out in four directions; a new room needs a
    -- majority of them.
    local blackwell=require("scanner.blackwell")
    for _,e in ipairs(out) do blackwell.prepare(e) end
    local farm=world and world:match("^[^:]+")=="E4_6A" and barn.area(p)
    if farm then
        M.room,M.area,M.total,M.filtered=barn.room,farm,#out,M.ROOM_FILTER
        barn.approaches(out)
        local kept=M.filtered and barn.filter(out,farm,p) or out
        local down=barn.descent(farm,M.text,availability.fact_reader(controller))
        if down then kept[#kept+1]=down;M.total=M.total+1 end
        if M.room_logged~=farm then
            M.room_logged=farm
            M.report(string.format("scanner_area=%s shown=%d of=%d",farm,#kept,#out))
        end
        return kept
    end
    local room=M.standing_room(controller,p,M.room)
    local how="floor"
    if not room then room=rooms.current(out,p);how="objects" end
    for _,e in ipairs(out) do
        if e.door_like and e.kind=="interaction" then
            e.view_from=room
            local side=e.sublevel=="E4_3B_LivingRoom_LD" and garage_sides[e.id:match("PersistentLevel%.LiSInteractionActor_([%w_]+)$")]
            if side then
                e.label=M.text(side.label)
                e.stand=point(side.stand)
                e.joins={[side.room]=true}
            elseif e.sublevel=="E4_2B_Garage_LD" and e.id:match("PersistentLevel%.LiSInteractionActor_Window_21$") then
                -- The same glass offers a different Look from each side.
                e.joins={E4_2B_Garage_LD=true,E4_2B_Garden_LD=true}
            else e.joins=joins_of(controller,e) end
        end
        if approaches[room] and e.kind=="interaction" and e.id then
            local actor=e.id:match("PersistentLevel%.LiSInteractionActor_([%w_]+)$")
            local stand=approaches[room][actor]
            if stand then
                e.stand=point(stand)
                e.reach=stand.reach or e.reach
            end
            if room=="E4_8B_SwimPool_LD" and actor=="CHAlyssa_2"
                and availability.fact_reader(controller)("E4_8B_AlyssaWarnedLoopON")==true then
                -- Once she dodges the noodle the original approach puts
                -- Max beside her, with the popup out of the camera's view.
                e.stand={X=1865,Y=-2759,Z=8}
            end
        end
    end
    -- From the side corridor the shortest native route cuts the corner
    -- at the reception wall. Line up in the main hall before turning in.
    if room=="E3_2A_Corridor_LD" and p.X>180 and p.Y>-3000 then
        for _,e in ipairs(out) do
            if e.sublevel==blackwell.office and e.pos and e.pos.Y < -2000 then
                e.reception_approach=true
            end
        end
    end
    if room~=M.room then M.room=room;M.report("scanner_room="..tostring(room).." by="..how) end
    -- Totals for the "N in all" hint: everything here, before the filter.
    M.area=blackwell.area(room,p)
    M.total=#out
    -- Room filter switched off by the player (F4): everything, as before rooms.
    local function clear(a,b)
        return require("nav.clearance").checked_segment(controller,controller.Pawn,a,b)
    end
    if not M.ROOM_FILTER then
        M.filtered=false
        if M.area then blackwell.distances(out,room,M.area,p,clear) end
        return out
    end
    M.filtered=true
    local kept=rooms.filter(out,room,p)
    -- Ways into neighbouring rooms reached through an open doorway.
    if M.area then
        kept=blackwell.filter(kept,room,M.area,clear,M.text)
    end
    -- At the party all four sections use the same floor. Their doors
    -- and curtains are actual interactions. Inferring an open way from
    -- the object level can point back into Max's current section.
    if room and how=="floor" and room~=blackwell.pool and room~="E4_8B_SwimPool_LD"
        and M.area~="principal" then
        for _,w in ipairs(ways_from(controller,out,room,p)) do
            local name=rooms.room_name(w.room)
            local target=M.way_target(out,w.room,p)
            local destination=rooms.way_name(name)
            if room=="E3_2A_Corridor_LD" and w.room==blackwell.office then
                destination=M.text("blackwell_reception")
            end
            kept[#kept+1]={id="way:"..w.room,label=M.text("room_way",{name=destination}),
                pos=target and target.pos or w.pos,stand=target and (target.stand or target.pos) or w.pos,
                kind="goal",way_target=target,way_via=w.via,way_avoid=w.avoid,way_room=w.room,way_from=room}
        end
    end
    -- When the room changes, which objects of that room were dropped and why
    -- (3 Nov: the bathroom mirror was missing and no log said why).
    local logged=M.area or room
    if M.room_logged~=logged then
        M.room_logged=logged
        if M.area then M.report("scanner_area="..M.area) end
        local shown={};for _,e in ipairs(kept) do shown[e]=true end
        local hidden=0
        for _,e in ipairs(out) do if not shown[e] and e.sublevel==room then hidden=hidden+1;M.report("scanner_room_hidden "..tostring(e.label).." joins="..tostring(e.joins~=nil)) end end
        M.report(string.format("scanner_room_list room=%s shown=%d of=%d own_hidden=%d",tostring(room),#kept,#out,hidden))
    end
    return kept
end
function M.collect(controller)
    local out={}
    interactions(controller,out)
    -- Only the current room's objects, plus doors and everything else.
    local p=nil;pcall(function()p=point(controller.Pawn:K2_GetActorLocation())end)
    if p then out=M.by_room(controller,out,p) end
    -- Episode 3 principal's office: walk through the door to its other side.
    do
        local ok,e=pcall(require("scenes.principal_office").entry,controller,out)
        if ok and e then out[#out+1]=e
        elseif not ok then report_once("office","scanner_source office_error="..tostring(e)) end
    end
    -- Episode 3 pool: the way to the hall and the hiding spot behind the lockers.
    do local ok,list=pcall(require("scenes.pool_guard").entries,controller);if ok then for _,e in ipairs(list) do out[#out+1]=e end else report_once("pool_guard","scanner_source pool_guard_error="..tostring(list)) end end
    local aok,aiming=pcall(require("scenes.junkyard_shooting").aiming,controller)
    if aok and aiming then
        local before=#out
        local names={}
        for i=#out,1,-1 do
            local e=out[i]
            local keep=false;pcall(function()keep=M.shoot_action(e.actor)end)
            if not keep then names[#names+1]=tostring(e.label);table.remove(out,i) end
        end
        -- Never fail silently: once per aiming phase, what was kept and dropped.
        local line="scanner_aiming before="..before.." kept="..#out.." dropped="..table.concat(names,"|")
        if M.last_aiming~=line then M.last_aiming=line;M.report(line) end
        return out
    end
    goals(out,p and M.junkyard and night_goals or M.goals)
    if p and M.area=="barn_inside" then
        goals(out,barn.straw(availability.fact_reader(controller)))
    end
    if p and M.visit and M.visit:match("^[^:]+")=="E4_3A" and
        (not M.ROOM_FILTER or M.room=="E4_3A_Corridor_LD" or M.room=="E4_3A_Bathroom_LD") then
        local read=availability.fact_reader(controller)
        if read("BirdSpot2")==true and read("BirdSpot1")~=true and read("BirdSpot3")~=true
            and read("E1_5A_MIN_SaveBird")==true then
            goals(out,landing_goal)
        end
    end
    exits(out,controller)
    local ok,g=pcall(M.guide_entry,controller)
    if ok and g then
        -- The newspaper is the guide's last step: listed on its own only once
        -- the guide has reached it, so the guide is the one entry until then.
        if g.step_id~="newspaper" then
            for i=#out,1,-1 do if out[i].kind=="interaction" then table.remove(out,i) end end
        end
        out[#out+1]=g
    elseif not ok then report_once("guide","scanner_source guide_error="..tostring(g)) end
    return out
end
return M
