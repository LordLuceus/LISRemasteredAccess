-- Descriptions in picture mode, native text in the game's Read mode.
-- Engine objects are accessed ONLY in the picture view's own Tick. Requests and
-- expiry contain scalars, never retained widgets/brushes/textures. Asset identity
-- is read when fulfilling the request, not cached from opening the picture.
local M={clock=os.clock,say=function(_)end,log=function(_)end,
    text=function(key,_)return key end,language=function()return 'en' end,
    clean=function(s)return s end,on_close=function(_)end,on_described=function(_,_)end,
    read_mode=function(_)return nil end,native_text=function(text)return text end}
local catalog=require('descriptions.catalog')
local data=nil
M.lookup=function(asset,language)
    if not data then data=catalog.new(require('descriptions.data')) end
    return data.lookup(asset,language)
end
M.VIEW='/Game/Packages/Widgets/BP_LiSPictureWidget_View.BP_LiSPictureWidget_View_C'
M.MAX_AGE=0.5
local active,pending=nil,nil
local auto_owner={}
local speaking_auto=false
local voice_until=0
M.stop=function(_)end
local function stop_auto()
    if speaking_auto then M.stop(auto_owner);speaking_auto=false end
end
local generation=0
local ticks,destructs,ready,errors={},{},{},{}
local function valid(o)return o~=nil and o:IsValid() end
local function unwrap(o)local ok,v=pcall(function()return o:get()end);return ok and v or o end
local function position(text,intent)
    if intent and intent.count and intent.count>1 then
        return text..' '..M.text('viewer_page',{index=intent.index,count=intent.count})
    end
    return text
end
local function fail(detail,intent)
    if detail and not errors[tostring(detail)] then
        errors[tostring(detail)]=true;M.log('picture_description error='..tostring(detail))
    end
    M.say(position(M.text(intent and intent.automatic and 'viewer_no_description'
        or 'picture_description_unavailable'),intent))
end
local function clear()
    stop_auto()
    voice_until=0
    local old_id=active and active.id
    active=nil;generation=generation+1
    if pending then
        local intent=pending;pending=nil
        if not intent.automatic then fail() end
    end
    if old_id then M.on_close(old_id) end
end
function M.active()
    return active~=nil and M.clock()-active.at<=M.MAX_AGE
end
local function queue(page,automatic)
    local id
    if page then id=page.id elseif M.active() then id=active.id end
    if not id then
        if not automatic then M.say(M.text('picture_description_not_ready')) end
        return false
    end
    if active and active.id~=id then clear() end
    if automatic and pending and not pending.automatic then return true end
    stop_auto()
    pending={id=id,generation=generation,expires=M.clock()+M.MAX_AGE,
        automatic=automatic,index=page and page.index,count=page and page.count,
        reading=page and page.reading}
    return true
end
function M.request(page)return queue(page,false) end
function M.automatic(page)return queue(page,true) end
function M.cancel_auto()
    if pending and pending.automatic then pending=nil end
    voice_until=0;stop_auto()
end
function M.cancel()pending=nil;stop_auto() end
-- Called from the existing game-thread loop; no object reads here.
function M.poll()
    if pending and M.clock()>pending.expires then
        local delayed=pending.ready_at
        pending=nil
        if not delayed then fail() end
    end
    if active and not M.active() then clear() end
end
local function current_asset(v)
    local image=v.Image_ShowPicture
    assert(valid(image),'picture image unavailable')
    local library=StaticFindObject('/Script/UMG.Default__WidgetBlueprintLibrary')
    assert(valid(library),'widget library unavailable')
    local texture=library:GetBrushResourceAsTexture2D(image.Brush)
    assert(valid(texture),'picture texture unavailable')
    return catalog.canonical(texture:GetFullName())
end
local function capture(v)
    if not valid(v) or not v:IsInViewport() or not v:IsVisible() then return end
    local now=M.clock()
    local id=v:GetAddress()
    if active and active.id~=id then clear() end
    active={id=id,at=now}
    if not pending then return end
    if pending.ready_at and now<pending.ready_at then return end
    local intent=pending;pending=nil -- consume before callbacks can reenter
    if intent.id~=id or intent.generation~=generation or now>intent.expires then
        if not intent.automatic then fail() end
        return
    end
    local index,count=(v.CurrentPicture or 0)+1,v.NumPages or 1
    local reading=M.read_mode(v)
    if intent.automatic then
        if intent.index~=index then return end -- the next observed page queues its own request
        if intent.reading~=reading then return end -- don't speak an old mode after a switch
    end
    local tb=v.TextBlock_PictureText
    assert(valid(tb),'picture text status unavailable')
    local text=tb:GetText():ToString()
    local body=M.clean(text)
    local has_text=body~=nil and body:find('%S')~=nil
    if reading==true or (reading==nil and has_text) then
        M.on_described(id,index,reading,has_text)
        M.say(M.native_text(text,index,count))
        return
    end
    local asset=current_asset(v)
    local description,_,delay=M.lookup(asset,M.language())
    if intent.automatic and not intent.ready_at then
        -- Max comments on these pictures as the page opens. Keep the intent
        -- only while its original view, page, mode and texture still match.
        if delay then voice_until=math.max(voice_until,now+delay) end
        if now<voice_until then
            intent.asset=asset;intent.ready_at=voice_until;intent.expires=voice_until+M.MAX_AGE
            pending=intent
            return
        end
    end
    if intent.asset and intent.asset~=asset then return end
    intent.index=index;intent.count=count
    if not description then
        description=M.text(has_text and 'picture_description_unavailable' or 'viewer_no_description')
    end
    if has_text then description=description..' '..M.text('picture_has_text') end
    speaking_auto=intent.automatic==true
    local owner=speaking_auto and auto_owner or nil
    M.on_described(id,index,reading,has_text,owner)
    M.say(position(description,intent),owner)
end
local function on_tick(self)
    local intent=pending
    local ok,err=pcall(capture,unwrap(self))
    if not ok then
        active=nil;generation=generation+1;pending=nil
        if intent then
            -- A failed native text read is not evidence that no text exists.
            fail(err)
        elseif not errors[tostring(err)] then errors[tostring(err)]=true;M.log('picture_description error='..tostring(err)) end
    end
end
function M.install()
    if not RegisterHook then return false end
    local ok,address=pcall(function()
        local f=StaticFindObject(M.VIEW..':Tick')
        if valid(f) then return f:GetAddress() end
    end)
    if not ok or not address then return false end
    local good,err=pcall(function()
        if not ticks[address] then
            RegisterHook(M.VIEW..':Tick',function(self)if ready[address] then on_tick(self) end end)
            ticks[address]=true
        end
        if not destructs[address] then
            RegisterHook(M.VIEW..':Destruct',function(self)
                -- Object identity only, while its own Destruct is running.
                local worked,id=pcall(function()return unwrap(self):GetAddress()end)
                if not worked or (active and active.id==id) or (pending and pending.id==id) then clear() end
                if worked then M.on_close(id) end
            end)
            destructs[address]=true
        end
        ready[address]=true
    end)
    if not good and not errors[tostring(err)] then errors[tostring(err)]=true;M.log('picture_description hooks='..tostring(err)) end
    return good
end
return M
