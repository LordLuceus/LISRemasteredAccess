-- Episode 3 only. Keep the streamed room for descriptions and use the
-- standing side of the walls for scanning and for checking walk arrival.
local M={}
M.pool="E3_3A_SwimPool_LD"
M.office="E3_2A_PrinOffice_LD"

function M.prepare(e)
    if e.sublevel~="E3_2A_Corridor_LD" or not e.id then return end
    -- At 140-170 cm neither classroom offered Open. Allow for the
    -- follower stopping up to 30 cm short of its final waypoint.
    if e.id:match("LiSInteractionActor_SciDoor0[12]_%d+$") or e.id:match("LiSInteractionActor_ArtDoor_5$") then
        e.reach=75
        e.classroom_door=true
    end
    -- Both these interactions are beside the reception desk, even
    -- though they are streamed with the corridor.
    if (e.id:match("LiSInteractionActor_CHChloe_1$") or e.id:match("LiSInteractionActor_SugarPowder_4$"))
        and e.pos and (e.pos.X-46)^2+(e.pos.Y+2004)^2<550^2 then
        e.sublevel=M.office
    end
end

-- These three door planes run along Y. Standing diagonally at the
-- jamb can miss Open even within the usual interaction radius.
function M.at_classroom_door(p,door)
    return math.abs(p.Y-door.Y)<=32 and (p.X-door.X)^2+(p.Y-door.Y)^2<=75^2
end

-- Reception shares the office sublevel. Use a distinct catalogue key for
-- speech, leaving the streamed identity intact for routing and object facts.
function M.setting_room(room,area)
    if room~=M.office then return room end
    if area=="reception" then return "E3_2A_Reception" end
    if area=="principal" then return room end
end

function M.area(room,p)
    if room==M.office then
        return p.Y < -2000 and "reception" or "principal"
    end
    if room~=M.pool then return nil end
    -- Thresholds from the locker door centres and recorded path bends.
    -- The central strip is the lobby, then the control room, then the deck.
    -- Mirrors and graffiti are on the shower face of the wall at
    -- Y=-2331. The pool toy is on its deck face. The deck also runs
    -- up the outside of the boys' locker room (wall at X=1266).
    if p.Y < -2331 or p.X > 1266 or p.X < -1020 then return "deck" end
    if p.Y < -2200 and p.X > -128 and p.X < 372 then return "deck" end
    if p.X < -128 then return p.Y < -1830 and "girls_showers" or "girls" end
    if p.X > 372 then return p.Y < -1830 and "boys_showers" or "boys" end
    return p.Y < -1600 and "controls" or "lobby"
end

-- Approach points based on the recorded routes, inset from the door planes.
-- Only the three doors need a live capsule check across the threshold.
local function at(x,y)return {X=x,Y=y,Z=10} end
local links={
    {"lobby",at(-35,-1305),"girls",at(-210,-1235),-128,-1344},
    {"lobby",at(280,-1344),"boys",at(470,-1344),372,-1344},
    {"girls",at(-880,-1610),"girls_showers",at(-805,-2120)},
    {"boys",at(1125,-1590),"boys_showers",at(1065,-2120)},
    {"girls_showers",at(-785,-2140),"deck",at(-345,-2375)},
    {"boys_showers",at(1045,-2140),"deck",at(485,-2405)},
    {"deck",at(20,-2255),"controls",at(205,-1930)},
    {"principal",at(45,-1900),"reception",at(55,-2110),65,-2000,true},
}

local function passable(link,clear)
    local x,y,vertical=link[5],link[6],link[7]
    if not x then return true end
    if vertical then return clear(at(x,y-80),at(x,y+80))==true end
    return require("nav.clearance").pool_lane(x,clear)~=nil
end

-- With all objects visible, estimate walking distance via area entrances.
-- This small loop has at most two simple routes to each pool area. Check
-- each door once per refresh, without issuing a native path query per item.
function M.distances(entries,room,area,player,clear)
    local ground=require("scanner.list").ground
    local visiting,open,arrivals={},{},{}
    local function visit(here,p,d,prev)
        visiting[here]=true
        for _,link in ipairs(links) do
            local a,u,b,v=table.unpack(link)
            if b==here then a,u,b,v=b,v,a,u end
            if a==here and not visiting[b] then
                if open[link]==nil then open[link]=passable(link,clear) end
                if open[link] then
                    local cost=d+ground(p,u)+ground(u,v)
                    local paths=arrivals[b] or {}
                    arrivals[b]=paths
                    local path={cost=cost,pos=v,area=b,from=a,prev=prev}
                    paths[#paths+1]=path
                    visit(b,v,cost,path)
                end
            end
        end
        visiting[here]=nil
    end
    visit(area,player,0)
    for _,e in ipairs(entries) do
        e.walk_distance,e.pool_path=nil,nil
        local p=e.stand or e.pos
        if e.sublevel==room and p and not e.is_door then
            local dest=M.area(room,p)
            for _,path in ipairs(arrivals[dest] or {}) do
                local distance=path.cost+ground(path.pos,p)
                if not e.walk_distance or distance<e.walk_distance then
                    e.walk_distance=distance
                    if room==M.pool and (e.kind=="interaction" or e.id=="pool_hall_way") then e.pool_path=path end
                end
            end
        end
    end
end

-- Scene goals are added after room filtering. Resolve the hall route at
-- walk time so both scanner modes use the current locker door states.
function M.hall_route(entry,player,clear)
    local area=M.area(M.pool,player)
    if area=="lobby" then return entry end
    local goal={}
    for k,v in pairs(entry) do goal[k]=v end
    goal.sublevel=M.pool
    M.distances({goal},M.pool,area,player,clear)
    return goal
end

-- Route via the main hall for reception and the scanner ways for pool
-- objects exposed by F4. Keep the chain local to this walk so cancelling it
-- discards the remaining steps and never changes the scanner selection.
function M.walk_chain(entry)
    if entry.reception_approach then
        local target={}
        for k,v in pairs(entry) do if k~="reception_approach" then target[k]=v end end
        local p=at(0,-3160)
        return {name=entry.name,kind="goal",stand=p,pos=p,blackwell_next=target}
    end
    local target={}
    for k,v in pairs(entry) do if k~="pool_path" then target[k]=v end end
    local path=entry.pool_path
    while path do
        target={name=entry.name,kind="goal",stand=path.pos,pos=path.pos,
            way_room=M.pool,way_area=path.area,way_from=M.pool,blackwell_next=target}
        path=path.prev
    end
    return target
end

function M.filter(entries,room,area,clear,text)
    local out={}
    for _,e in ipairs(entries) do
        local p=e.stand or e.pos
        local keep=true
        if p and e.kind=="interaction" then
            if e.is_door then
                -- An unclassified corridor door is not an office exit.
                -- The actual unlock interaction lives in Corridor_LD.
                local threshold=room==M.office and e.pos and
                    (e.pos.X-46)^2+(e.pos.Y+2004)^2<=150^2
                keep=threshold or e.joins~=nil or e.sublevel==room or not e.sublevel
            elseif e.sublevel==room then
                keep=M.area(room,p)==area
            end
        end
        if keep then out[#out+1]=e end
    end
    -- sources.collect adds the dedicated timed crossing in both directions.
    if room==M.office then return out end
    for _,link in ipairs(links) do
        local a,u,b,v=table.unpack(link)
        if b==area then a,u,b,v=b,v,a,u end
        if a==area and passable(link,clear) then
            out[#out+1]={id="way:blackwell:"..b,kind="goal",pos=v,stand=v,
                label=text("room_way",{name=text("blackwell_"..b)}),
                way_room=room,way_area=b,way_from=room}
        end
    end
    return out
end
return M
