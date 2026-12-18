-- Non-close-up Look actions. The game sets Triggered during Max's comment.
-- Discard the visual readout if the object or context changes while waiting.
local availability=require("scanner.availability")
local M={}
local objects,worlds={},{}
local function register(room,actor,entry)
    local world=room:match("^(E%d+_%d+%u)_")
    objects[room]=objects[room] or {}
    worlds[world]=worlds[world] or {}
    objects[room][actor]=entry
    table.insert(worlds[world],entry)
end

local function fixed(room,actor,facts,line,aliases,selected_lines)
    local entry={facts=facts,description=function()return line end,selected_lines=selected_lines}
    register(room,actor,entry)
    -- Copies share their Look facts, but Home can select any instance.
    for _,alias in ipairs(aliases or {}) do
        objects[room][alias]=entry
    end
end

-- Catalogue order and each catalogue's registration order are significant.
for _,catalogue in ipairs(require("descriptions.world_catalogues")) do
    catalogue.register(register,fixed)
    for room,entries in pairs(catalogue.fixed) do
        for _,entry in ipairs(entries) do
            fixed(room,table.unpack(entry))
        end
    end
end

local function object_for(entry)
    local room=objects[entry.description_room or entry.sublevel]
    if not room then return end
    local actor=entry.description_actor or entry.id:match("PersistentLevel%.([^%.]+)$")
    return room[actor],actor
end

function M.describe(entry,controller)
    local object,actor=object_for(entry)
    if object and object.selected_lines and object.selected_lines[actor] then
        return object.selected_lines[actor]
    end
    if object then return object.description(availability.fact_reader(controller), nil, entry.view_from) end
end

local function identity_of(world,controller)
    return tostring(world:GetAddress())..":"..tostring(controller:GetAddress())
end

function M.new(is_quiet)
    is_quiet=is_quiet or require("dialogue.playback").quiet
    local previous,identity,pending={},nil,nil
    local departed=false
    local function request(entry,controller,reread)
        local object=object_for(entry)
        if not object then return false end
        local current=identity_of(controller:GetWorld(),controller)
        if current~=identity then previous,identity,departed={},current,false end
        if departed then return false end
        pending={entry=object,line=object.description(availability.fact_reader(controller)),
            id=entry.id,reread=reread}
        return true
    end
    local function tick(controller,enabled,say,other_narration,movie)
        local world=controller and controller:GetWorld()
        local name=world and world:GetFName():ToString()
        local entries=worlds[name]
        if not entries then previous,identity,pending={},nil,nil;return end
        local current=identity_of(world,controller)
        if identity~=current then previous,identity,pending,departed={},current,nil,false end
        -- The driveway film ends both routes out of the house. The old
        -- level can briefly report fresh Look facts for untouched objects
        -- as it unloads, even after the film has finished.
        if name=="E4_3B" and movie then pending,departed=nil,true end
        if departed then return end
        if not enabled then pending=nil end
        local read=availability.fact_reader(controller)
        for _,entry in ipairs(entries) do
            for _,fact in ipairs(entry.facts) do
                local active=read(fact)
                local requested=pending and pending.reread and pending.entry==entry
                local action=entry.actions and entry.actions[fact]
                if enabled and active==true and previous[fact]==false then
                    local line=entry.description(read,fact)
                    -- An Episode 4 action can reveal something new while
                    -- Home is waiting for Max. Keep an equivalent reread,
                    -- but don't let a closed drawer hide what Max found.
                    -- Look often gives an abridged version of the same
                    -- writing. Preserve a requested full reading.
                    local revealed=requested and name:match("^E4_") and line and line~=pending.line
                        and not fact:match("_Look%d+_Triggered$")
                    if not requested or revealed or (action and action.supersedes_reread) then
                        pending={entry=entry,fact=fact,line=line}
                        if action then pending.action=require("lang.en")[action.key] end
                    end
                end
                previous[fact]=active
            end
        end
        if pending then
            if (pending.fact and not previous[pending.fact]) or pending.line~=pending.entry.description(read,pending.fact) then
                pending=nil
            elseif not other_narration and is_quiet(controller,name)==true then
                local ready=pending
                pending=nil
                local function repeat_when_quiet()
                    if identity==current then pending=ready end
                end
                if ready.reread then ready.reread(ready.id,repeat_when_quiet)
                elseif ready.line then say(ready.action or ready.line,false,repeat_when_quiet) end
            end
        end
    end
    local function action_pending()return pending~=nil and pending.action~=nil end
    return tick,request,action_pending
end
return M
