-- RegisteredDNECues includes thoughts and other characters' voices, even
-- when a line has no visible subtitle. Registration can precede playback.
local M={}
-- Walking past the boys' rooms can leave an interrupted, offscreen
-- conversation registered indefinitely, even inside 111. Only these
-- background voices without a live component may yield. Keep the subtitle
-- check below and protect every foreground cue, including all of Max's.
local background={
    Cue_E4_5A_Corridor_DanaTrevor_IGE_Dana=true,
    Cue_E4_5A_Corridor_DanaTrevor_IGE_Trevor=true,
    Cue_E4_5A_Corridor_Logan_IGE_Logan=true,
    Cue_E4_5A_Corridor_WarrenToilet_IGE_Warren=true,
}
local function inactive_background(cue)
    if cue.bPlayFinished~=false or not cue.GetFName then return false end
    local name=cue:GetFName():ToString():match("^(Cue_E4_.+_IGE_%w+)_%d+_C_%d+$")
    if not background[name] then return false end
    local component=cue.AudioComponent
    return component and component:IsValid()==false
end
function M.quiet(_,world)
    local ok,silent=pcall(function()
        local environments=FindAllOf("AudioEnvironment")
        if not environments or #environments==0 then return nil end
        for _,environment in ipairs(environments) do
            if not environment:IsValid() then return nil end
            local quiet=true
            local unfinished
            environment.RegisteredDNECues:ForEach(function(_,item)
                if not quiet then return end
                local cue=item:get()
                if not cue or not cue:IsValid() then quiet=false
                elseif cue.bPlayFinished~=true then
                    if world~="E4_5A" then quiet=false;return end
                    unfinished=unfinished or {}
                    unfinished[#unfinished+1]=cue
                end
            end)
            if not quiet then return false end
            -- Do not call GetFName or inspect other engine objects while
            -- iterating a live array. Recheck validity before each lookup.
            if unfinished then
                for _,cue in ipairs(unfinished) do
                    if not cue:IsValid() or not inactive_background(cue) then return false end
                end
            end
        end
        -- A subtitle can remain active beyond the audio cue's final callback.
        for _,widget in ipairs(FindAllOf("BP_LiSSubtitlesWidget_View_C") or {}) do
            if widget:IsValid() and widget.bIsShowSubtitle~=false then return false end
        end
        return true
    end)
    if ok then return silent end
end
return M
