-- Read-only registered scene adapter. Reacquire actor wrappers on the game thread;
-- retain only scalar identities/times. Never walk GroupInst/InterpTracks live.
local Registry=require('cutscenes.registry').default
local Data=Registry.startup
local Policy=require('cutscenes.scene_policy')
local M={};M.__index=M
local ids,levels=Registry.ids,Registry.levels
local function valid(o)return o and o:IsValid()end
local function text(v)return type(v)=='string'and v or v:ToString()end
-- UE4SS returns a streamed actor's package world on the remaster. Match the
-- level loaded by the controller's world, as well as actors in that world itself.
function M.belongs(actor,world,actor_name)
    if not Registry.actors[actor_name]then return false end
    local aw=actor:GetWorld()
    if not valid(aw)then return false end
    if aw:GetAddress()==world:GetAddress()then return true end
    local package=actor_name:match('^(E%d+_%d+%u_.-_LD%d*)_')
    if not package or not aw.GetFName or aw:GetFName():ToString()~=package then return false end
    local matched=false
    world.StreamingLevels:ForEach(function(_,item)
        local level=item:get()
        if valid(level) and level:IsLevelVisible() then
            local loaded=level.LoadedLevel
            if valid(loaded) and loaded:GetAddress()==aw.PersistentLevel:GetAddress() then matched=true end
        end
    end)
    return matched
end
-- Free-roam events can run behind a camera sequence or each other. A
-- squirrel can still be climbing when the bird by the barn takes flight.
-- Only an open narration window competes for speech. Observe the rest of
-- a lone clock too, so a real restart is distinguishable from a lost frame.
local function ambient_rank(data,sample)
    if sample.reverse or sample.rate~=1 or type(sample.time)~='number' then return 0 end
    local stage=data.stages.intro
    if not (sample.time>=0 and sample.time<stage.length) then return 0 end
    for _,span in ipairs(stage.protect)do
        if sample.time>=span[1] and sample.time<span[2] then return 0 end
    end
    return data.ambient
end
function M.sample(controller,api)
    api=api or {all=FindAllOf,find=StaticFindObject}
    local ok,frame=pcall(function()
        if not valid(controller)then return nil end
        local world=controller:GetWorld()
        if not valid(world)or not levels[world:GetFName():ToString()] then return nil end
        -- Do not use the mod catalog's English fallback as a language detector.
        if text(controller:GetCurrentLanguage())~='en'then return nil end
        local wid=world:GetAddress();local stages={};local selected
        local ambient,observation,best,tied
        for _,a in ipairs(api.all('MatineeActor')or{})do
            if valid(a)then
                local actor=a:GetFName():ToString()
                local entry=ids[actor]
                if entry and a.bIsPlaying==true and Registry.actors[actor]==world:GetFName():ToString() then
                    if M.belongs(a,world,actor) then
                        local sample={key=tostring(a:GetAddress()),time=a.InterpPosition,
                            reverse=a.bReversePlayback==true,rate=a.PlayRate}
                        if entry.data.ambient then
                            local rank=ambient_rank(entry.data,sample)
                            -- Between windows keep watching the highest-priority
                            -- clock. An empty sample would look like a pause
                            -- and swallow the first line when the gap ends.
                            if not best or rank>best or (rank==0 and best==0
                                and entry.data.ambient>ambient.ambient) then
                                ambient,observation,best,tied=entry.data,sample,rank,false
                            elseif rank==best and entry.data.ambient==ambient.ambient then
                                tied=true
                            end
                        else
                            if selected and selected~=entry.data then return nil end
                            selected=entry.data
                            local id=entry.id
                            assert(not stages[id],'ambiguous scene segment')
                            stages[id]=sample
                        end
                    end
                end
            end
        end
        if not selected and ambient and not tied then
            -- The farm's animal clocks also run underground. BirdRun
            -- started as Max approached the food on the bunker shelves.
            if world:GetFName():ToString()=='E4_6A' then
                local pawn=controller.Pawn
                if not valid(pawn) or require('scanner.barn').area(pawn:K2_GetActorLocation())~='barn_outside' then
                    return {world=tostring(wid),stages={},allowed=false}
                end
            end
            selected,stages.intro=ambient,observation
        end
        if not next(stages)then return {world=tostring(wid),stages=stages,allowed=false}end
        local statics=api.find('/Script/Engine.Default__GameplayStatics')
        assert(valid(statics),'pause state unavailable')
        local paused=statics:IsGamePaused(controller)
        assert(type(paused)=='boolean','invalid pause state')
        return {world=tostring(wid),stages=stages,data=selected,allowed=not paused}
    end)
    if not ok then return nil,tostring(frame)end
    return frame
end
function M.new(o)
    return setmetatable({o=o,policy=Policy.new(Data),owner={},active=false,errors={}},M)
end
function M:cancel()
    self.o.stop(self.owner);self.policy:update(nil);self.active=false;self.last_spoken_key=nil
    self.freeze_ready,self.freeze_until,self.freeze_world=nil,nil,nil
    self.ambient=false
end
-- The two dog attacks cut directly to a scripted freeze. The Matinee can
-- disappear a few polls before the rewind reader sees time stop. Keep only
-- that brief handover, never an old cue to play on a later pause.
local function freeze_cue(self,frame,frozen,key,stop)
    if not self.policy.data.freeze then return key,stop end
    if not self.freeze_ready and not self.freeze_until and not self.policy.active then return key,stop end
    local now=(self.o.now or os.clock)()
    if self.policy.data.freeze_during then
        -- At the pool either boy coming within two metres of Max can
        -- stop time mid-shot. His position, not a fixed cut, sets the time.
        if self.policy.active and frozen and not self.policy.seen.freeze then
            self.policy.seen.freeze=true
            if self.active and not self.policy.suspended then
                self.freeze_until=now+2.6
                return self.policy.data.freeze,true
            end
        end
        if self.freeze_until then
            if self.active and not self.policy.suspended and frozen~=false and now<self.freeze_until then
                return nil,false
            end
            self.freeze_until=nil
            return nil,true
        end
        if self.policy.seen.freeze and frozen~=false then return nil,true end
        return key,stop
    end
    if frame and next(frame.stages) then
        self.freeze_ready,self.freeze_until=nil,nil
        local last=self.policy.previous.intro
        if self.active and not self.policy.suspended and last and last.forward
            and last.time>=self.policy.data.stages.intro.length-.35 then
            self.freeze_world,self.freeze_ready=frame.world,now+.25
        end
    elseif not frame or frame.world~=self.freeze_world or self.o.focused()~=true or self.o.allowed()~=true then
        self.freeze_ready,self.freeze_until=nil,nil
    elseif frozen and self.freeze_ready and now<=self.freeze_ready then
        self.freeze_ready,self.freeze_until=nil,now+2.6
        return self.policy.data.freeze,true
    elseif frozen~=false and self.freeze_until and now<self.freeze_until then
        -- Rereads and help poll between rewind samples. Leave this short
        -- line playing without extending it into Max's next words.
        return nil,false
    else
        self.freeze_until=nil
        if self.freeze_ready and now>self.freeze_ready then self.freeze_ready=nil end
    end
    return key,stop
end
-- The junkyard rat uses two alternating clocks. Neither clock loops by
-- itself. Keep both directions quiet after their first successful read,
-- until a break in the crossings, a rewind or a change of world.
local function crossing(self,frame)
    local data=frame.data
    local sample=frame.stages.intro
    if not data or not data.cycle_gap or not sample then return end
    local now=(self.o.now or os.clock)()
    local series=self.crossings
    if not series or series.world~=frame.world or now-series.time>data.cycle_gap
        or sample.reverse or (series.last==data and sample.time<series.position-.05) then
        series={world=frame.world,spoken={}}
        self.crossings=series
    end
    if data~=series.last then series.muted=series.spoken[data] end
    series.last,series.position,series.time=data,sample.time,now
    return series
end
function M:tick(request,frozen)
    local frame,why
    if self.o.sample then frame,why=self.o.sample()
    else frame,why=M.sample(self.o.controller())end
    if frame and frame.data and frame.data~=self.policy.data then
        self:cancel()
        self.policy=Policy.new(frame.data)
    end
    local series=frame and crossing(self,frame)
    if frame then
        local allowed=frame.allowed and self.o.focused()==true and self.o.allowed()==true
            and not (series and series.muted)
        if allowed and frame.data and frame.data.ambient and ambient_rank(frame.data,frame.stages.intro)>0 then
            -- Unlike a shot with fixed dialogue, this may start during
            -- an unrelated interaction or thought.
            allowed=(self.o.quiet or require('dialogue.playback').quiet)()==true
        end
        local held=frozen==true or (frozen==nil and self.freeze_until~=nil)
        frame={world=frame.world,stages=frame.stages,allowed=allowed,frozen=held}
    end
    local key,stop=self.policy:update(frame,request)
    self.active=self.policy.active and frame~=nil and frame.allowed==true
        and not (self.policy.data.ambient and self.policy.blocked)
    key,stop=freeze_cue(self,frame,frozen,key,stop)
    if self.freeze_until then self.active=true end
    self.ambient=self.active and self.policy.data.ambient~=nil
    if stop then
        self.o.stop(self.owner)
        if not self.policy.last then self.last_spoken_key=nil end
    end
    if key then
        self.last_spoken_key=key
        -- Never queue old visual descriptions behind a newer visual event.
        local queued=self.o.say(self.o.text(key),true,self.owner)
        if series and queued then series.spoken[series.last]=true end
        if self.o.log then self.o.log('scene_description key='..key..' queued='..tostring(queued))end
    end
    if why and not self.errors[why]then
        self.errors[why]=true;self.o.log('scene_description_error='..why)
    end
    return self.active
end
function M:reread()return self:tick(true)end
function M:help(gamepad)return self:tick(gamepad and 'scene_help_pad'or'scene_help_keys')end
function M:repeat_owned(owner)
    if owner~=self.owner then return false end
    -- Bind a literal repeat to the previous observation. If this poll is
    -- the first one after a restart or branch change, it expires there.
    if self.last_spoken_key then self.policy:request(self.last_spoken_key)end
    self:tick();return true
end
return M
