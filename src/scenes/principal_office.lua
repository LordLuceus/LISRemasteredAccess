-- Episode 3, night at the school (level E3_2A): getting into the principal's
-- office. Chloe blows the door, Max walks in, then rewinds time; the door is
-- whole again and Max must unlock it from the inside, in a short window.
--
-- From the level data (E3_2A_Corridor_LD.umap): the inside of the door is
-- LiSInteractionActor_LockDoor ("Door"; actions Open/Use/Unlock), usable from
-- one side only and only while the story fact E3_2A_Corridor_LD_Unlock is on.
-- A sighted player sees its prompt appear; "You can unlock the door now." says
-- so (confirmed in play 31 Oct: spoken when the window opened).
--
-- The scanner also gets an entry "Other side of the principal's door": a point
-- 130 cm past the door on whichever side Max is not on (the user's design, 31
-- Oct), so autowalk takes her through the blown doorway in time. The door's
-- wall runs along X; the principal's office is on its +Y side (from logged
-- positions). Inside/outside announcements were tried and removed: unreliable.
local M={}
M.LEVEL="E3_2A"
M.FACT="E3_2A_Corridor_LD_Unlock"
M.DOOR="LockDoor"
M.MARGIN=40
M.INSIDE_SIGN=1 -- the office is on the +Y side of the door
M.STEP=130   -- cm past the door line to stand
M.log=function(_)end
local function valid(o)local ok,r=pcall(function()return o~=nil and o:IsValid()end);return ok and r==true end
local function xy(v)return {X=v.X,Y=v.Y} end
-- Pure: which side of the door p is on. door: {X,Y}. Returns "inside",
-- "outside", or nil within MARGIN of the door line.
function M.side(p,door,margin)
    if not (p and door) then return nil end
    margin=margin or M.MARGIN
    local along=(p.Y-door.Y)*M.INSIDE_SIGN
    if along>margin then return "inside" end
    if along< -margin then return "outside" end
    return nil
end
-- Pure: the standing point on the other side of the door from p (nil in the
-- doorway). door: {X,Y,Z} (the door actor, about 1 m above the floor).
function M.other_side(p,door)
    local s=M.side(p,door)
    if not s then return nil end
    local sign=(s=="inside" and -1 or 1)*M.INSIDE_SIGN
    return {X=door.X,Y=door.Y+sign*M.STEP,Z=door.Z-100},(s=="inside" and "outside" or "inside")
end
-- Pure: what to say for a change. prev/now: {open=}. Only the unlock window
-- is announced; inside/outside announcements were removed (31 Oct, user:
-- "still wonky, take them out").
function M.changes(prev,now)
    local out={}
    if now.open and prev.open==false then out[#out+1]="office_door_unlockable" end
    return out
end
-- Use the door plane, not the office sublevel (shared with reception).
-- Native paths funnel through X=65 while the interaction sits at X=46.
-- Try the centre and adjacent lanes using Max's actual collision capsule.
function M.passage(door,clear)
    local why
    for _,offset in ipairs({19,0,32}) do
        local x=door.X+offset
        local a={X=x,Y=door.Y-80,Z=door.Z-100}
        local b={X=x,Y=door.Y+80,Z=door.Z-100}
        local ok,reason=clear(a,b)
        if ok==true then return x end
        why=reason or why
    end
    return nil,why
end

-- Keep the final approach square to the opening. The reception desk can
-- require a turn at the end of its left aisle. All bends are relative to
-- the live door and every segment has to pass a fresh sweep.
function M.crossing(from,door,clear)
    local goal,side=M.other_side(from,door)
    if not goal then return nil,"threshold" end
    local x,reason=M.passage(door,clear)
    if not x then return nil,reason or "blocked" end
    local sign=side=="inside" and 1 or -1
    local function at(dx,dy)return {X=door.X+dx,Y=door.Y-sign*dy,Z=goal.Z} end
    local near=at(x-door.X,105)
    local finish=at(x-door.X,-M.STEP)
    local routes={{near,finish},{at(x-door.X,220),near,finish},
        {at(-101,246),near,finish},{at(-46,370),near,finish},
        {at(-46,650),at(-46,370),near,finish}}
    -- The cutscene leaves Max in the left aisle behind the reception desk.
    if side=="inside" and from.X<door.X-125 then
        local bend=at(-71,106)
        for _,x0 in ipairs({-336,-361,-386}) do
            local turn=at(x0,175)
            routes[#routes+1]={turn,bend,near,finish}
            routes[#routes+1]={at(x0,360),turn,bend,near,finish}
        end
    end
    if math.abs(from.Y-door.Y)<105 then table.insert(routes,1,{finish}) end
    for _,points in ipairs(routes) do
        local prev=from
        local good=true
        for _,p in ipairs(points) do
            if clear(prev,p)~=true then good=false;break end
            prev=p
        end
        if good then return points,side end
    end
    return nil,"approach"
end

-- Max can spawn wedged against the displaced door. Only recover from the
-- recorded pocket and only while that same prop blocks the aisle. Search
-- for a clear landing in reception with a checked walk through the opening.
function M.recovery(from,door,clear,ground)
    if math.abs(from.X+223)>35 or math.abs(from.Y+2518)>50 or math.abs(from.Z)>15
        or not M.passage(door,clear) then return end
    local wedged=false
    for _,dx in ipairs({-65,-35,0,35,65}) do
        local ok,why=clear(from,{X=from.X+dx,Y=from.Y+65,Z=1})
        if ok==false and (why or ""):match("E3_2A_Corridor_LD.*%.SkeletalMeshActorMAT_17$") then
            wedged=true
            break
        end
    end
    if not wedged then return end
    for _,y in ipairs({-2460,-2410,-2360,-2310,-2260,-2210,-2160}) do
        for _,x in ipairs({-285,-315,-345}) do
            local z=ground(x,y)
            if z and math.abs(z)<10 then
                local p={X=x,Y=y,Z=z+1}
                if clear(p,p)==true and M.crossing(p,door,clear) then return p end
            end
        end
    end
end

function M.arrived(p,door,side)
    return M.side(p,door)==side and math.abs(p.Y-door.Y)>=90
        and math.abs(p.X-door.X)<=65 and math.abs(p.Z-(door.Z-100))<=45
end

local door,found_at=nil,-10
local state={}
local function find_door()
    for _,a in ipairs(FindAllOf("LiSInteractionActor") or {}) do
        local ok,d=pcall(function()
            if valid(a) and a:GetFullName():find(M.DOOR,1,true) then local v=a:K2_GetActorLocation();return {X=v.X,Y=v.Y,Z=v.Z} end
        end)
        if ok and d then return d end
    end
end
local function in_level(controller)
    local w=nil;pcall(function()w=controller:GetWorld():GetFName():ToString()end)
    return w==M.LEVEL
end
local function refresh(now)
    if not door or now-found_at>=1 then
        found_at=now
        local d=find_door()
        if d and not door then M.log(string.format("office door=%.0f,%.0f,%.0f",d.X,d.Y,d.Z)) end
        door=d or door
    end
end
-- Rewind restores the door and enables a different, real interaction.
function M.prioritize_unlock(entries,side,open)
    if side~="outside" or not open then return end
    for _,e in ipairs(entries) do
        if e.id and e.id:match("LiSInteractionActor_LockDoor_%d+$") then
            e.priority=true
            return
        end
    end
end
-- Scanner entry for the other side of the door, or nil.
function M.entry(controller,entries)
    if not in_level(controller) then return nil end
    refresh(os.clock())
    if not door then return nil end
    local p=nil;pcall(function()local v=controller.Pawn:K2_GetActorLocation();p={X=v.X,Y=v.Y} end)
    local target,side=M.other_side(p,door)
    if not target then return nil end
    if entries then M.prioritize_unlock(entries,side,state.open) end
    local priority=false
    if side=="inside" and math.abs(p.X-door.X)<550 and door.Y-p.Y<850 then
        priority=M.passage(door,function(a,b)
            return require("nav.clearance").checked_segment(controller,controller.Pawn,a,b)
        end)~=nil
    end
    return {id="principal_door_other_side",label=M.text("office_other_side"),pos=target,
        stand=target,kind="goal",office_door=door,office_side=side,priority=priority}
end
M.text=function(key)return key end
-- Called every main step. Returns text keys to speak.
function M.tick(controller,now)
    if not in_level(controller) then door=nil;state={};return {} end
    local open=false;pcall(function()open=controller:IsFactActive(FName(M.FACT))==true end)
    local cur={open=open}
    local out=M.changes(state,cur)
    if open~=state.open then M.log("office unlock_fact="..tostring(open)) end
    state=cur
    return out
end
return M
