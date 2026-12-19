-- The yard and barn share OldFarm_LD. The underground rooms overlap
-- them in plan, below the barn floor (Z 296).
local M={room="E4_6A_OldFarm_LD"}

local function inside(p)
    return p.X>=-908 and p.X<=116 and p.Y>=-512 and p.Y<=1024
end

function M.area(p)
    if p.Z<250 then return end
    if not inside(p) then return "barn_outside" end
    -- Floors at 293, 533 and 766. The thresholds work for both the
    -- pawn centre and the interaction dummies at foot height.
    if p.Z>=700 then return "barn_loft" end
    if p.Z>=470 then return "barn_platform" end
    return "barn_inside"
end

-- Photo tests BirdPhotoFail but the flight sets BirdFailPhoto. The
-- registered actor follows the bird's head, over 50 m beyond the yard.
-- Keep the post as a landmark, with the original approach for rewind.
function M.perch(entries,text,read,hide_post)
    for i,e in ipairs(entries) do
        if e.sublevel==M.room and e.kind=="interaction" and e.pos
            and e.id:match("PersistentLevel%.LiSInteractionActor_Bird01_1$") then
            local post={X=-346,Y=-1137,Z=416}
            if read("E4_6A_OldFarm_BirdFailPhoto")==true then
                if hide_post then table.remove(entries,i);return end
                entries[i]={kind="goal",id="barn_perch",label=text("goal_e4_perch"),
                    description_room=M.room,description_actor="LiSInteractionActor_Bird01_1",
                    pos=post,stand={X=-361,Y=-1063,Z=297}}
            elseif (e.pos.X-post.X)^2+(e.pos.Y-post.Y)^2>140^2 then
                -- Between leaving the post and the fact update. Never
                -- offer Photo on a target beyond the interaction zone.
                table.remove(entries,i)
            end
            return
        end
    end
end

-- Search is offered a second after Max steps on each of five patches
-- of straw. Until then use the real trigger as a walking destination.
-- Home describes the surface without indicating what is underneath it.
local function straw(volume,fact,actor,label,x,y)
    return {level=M.room,class="DNEVolume",actor="DNEVolume_"..volume,
        fact="E4_6A_OldFarm_LD_WalkedOn"..fact,
        description_actor="LiSInteractionActor_"..actor,
        label_key="goal_e4_straw_"..label,stand={X=x,Y=y,Z=304}}
end
-- Leave room for the follower to stop up to 30 cm short. The
-- corner and aisle need a wider angle for the camera to tilt down
-- to the Ground prompt. Each destination is inside its trigger.
local floor_triggers={
    straw(11,"Fake01","RustyPlank02_0","bales",-450,313),
    straw(4,"Fake02","WoodenPlank_22","wall",-418,797),
    straw(5,"Fake03","RustyPlank01_19","post",-705,840),
    straw(8,"Fake04","RustyPlank03_3","aisle",-300,512),
    straw(3,"TrapDoor","Hatch01_33","shelf",-16,638),
}
function M.straw(is_active)
    local list={}
    if is_active("E4_6A_OldFarm_Inside")==true
        and is_active("E4_6A_OldFarm_LD_DiscoveredTrapDoor")==false then
        for _,patch in ipairs(floor_triggers) do
            if is_active(patch.fact)==false then list[#list+1]=patch end
        end
    end
    return list
end

-- The two thin jump triggers overlap the platform edges. Walk towards
-- the far edge of the trigger so the capsule crosses before arrival.
function M.descent(area,text,is_active)
    local p,key
    if area=="barn_loft" then
        p,key={X=-16,Y=228,Z=766},"barn_down_platform"
    elseif area=="barn_platform" then
        p,key={X=-140,Y=119,Z=536},"barn_down_floor"
    elseif area=="barn_inside" and is_active("E4_6A_OldFarm_TrapOpened")==true then
        -- The stairs are walkable after Open. The keypad's stand point
        -- is on the other side of the room filter, at the end of them.
        p,key={X=-71,Y=-438,Z=17},"barn_down_stairs"
    else return end
    return {id=key,label=text(key),kind="goal",pos=p,stand=p,
        jump_trigger=area=="barn_loft" or area=="barn_platform"}
end

-- Pick a stand point before filtering, including when F4 shows all floors.
-- The target the camera faces remains the real hook or motor.
function M.approaches(entries)
    for _,e in ipairs(entries) do
        if e.sublevel==M.room and e.kind=="interaction" and e.id then
            if e.id:match("PersistentLevel%.LiSInteractionActor_Hook01B_4$") then
                -- Max calls down to Chloe from the loft. This action shares
                -- a dummy with the hook Max attaches on the ground floor.
                e.stand={X=-170,Y=450,Z=766}
            elseif e.pos and e.id:match("PersistentLevel%.LiSInteractionActor_OldMotor4_1$") then
                -- After a failed attempt the motor hangs from the rope or
                -- lies on the floor, out of reach from the fixed dummy.
                e.stand={X=e.pos.X-58,Y=e.pos.Y,Z=304}
            end
        end
    end
end

function M.filter(entries,area,p)
    local kept={}
    for _,e in ipairs(entries) do
        local keep=e.kind~="interaction" or not e.sublevel
        if e.kind=="interaction" and e.sublevel==M.room then
            local id=e.id or ""
            local target=e.stand or e.pos
            if id:match("LiSInteractionActor_BarnEntrance2?_%d+$") then
                -- Both directions share the interior dummy. Approach from
                -- the BarnDoor dummy on the yard side until Max crosses.
                if area=="barn_outside" then
                    e.stand={X=-41,Y=-593,Z=297}
                else
                    e.stand={X=-36,Y=-423,Z=302}
                end
                keep=area=="barn_outside" or area=="barn_inside"
            elseif id:match("LiSInteractionActor_TrapLock_%d+$") then
                -- The hanging padlock has no stand point and sits at Z 479.
                keep=area=="barn_inside"
            elseif id:match("LiSInteractionActor_2ndFloor_%d+$") then
                -- The dummy is on the landing. Climb is offered below it.
                keep=area=="barn_platform"
            else
                -- Chloe can come inside while her dummy stays in the yard.
                if id:match("LiSInteractionActor_CHChloe_%d+$") and e.pos then
                    target=e.pos
                    if e.stand and inside(e.stand)~=inside(target) then e.stand=nil end
                end
                keep=not target or M.area(target)==area
                -- The fallen motor blocks the direct path from the jump
                -- landing. Approach the hatch down the aisle on its left.
                if keep and id:match("LiSInteractionActor_Hatch02_%d+$") and p and p.Y<420 and p.X>-355 and e.stand then
                    -- Both legs need navmesh height, not the dummy's Z 298.
                    e.way_via={{X=-355,Y=450,Z=304},{X=e.stand.X,Y=e.stand.Y,Z=304}}
                end
            end
        end
        if keep then kept[#kept+1]=e end
    end
    return kept
end

-- The washbasin's collision covers the psychiatrist's letter. Native
-- visibility rays hit StaticMeshActor_164 even at the authored stand.
-- Leave Look, focus selection and the 100 cm interaction radius to the game.
function M.prepare_letter(e)
    if e.sublevel~="E4_6A_DarkRoom_LD" or e.kind~="interaction"
        or not e.id:match("%.LiSInteractionActor_PsychiatristLetter_43$") then return end
    if e.actor and e.actor.bByPassVisiblityTest==false then
        e.actor.bByPassVisiblityTest=true
    end
    -- Allow for the follower stopping up to 30 cm short of the goal.
    e.stand={X=112,Y=-1180,Z=14}
end

-- DarkRoom_LD DNEVolume_0 uses Fact ZoneActive. Its behaviour can be
-- running before the cupboard opens. Use Model_3's local brush bounds
-- relative to the unrotated root, excluding distant helper components.
function M.exit_bounds(volume,controller,is_active)
    if is_active("E4_6A_DarkRoom_CupboardOpened")~=true then return end
    local p=volume:K2_GetActorLocation()
    -- The whole Dark Room fits within 25 m of this doorway. Ignore a
    -- displaced volume even if the story fact is still set.
    local max=controller.Pawn:K2_GetActorLocation()
    if M.area(max) or (p.X-max.X)^2+(p.Y-max.Y)^2>2500^2 then return end
    return {X=p.X+56.84,Y=p.Y-67.5,Z=p.Z+38.83},{X=74.55,Y=73.5,Z=124.17}
end

return M
