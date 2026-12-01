-- Conversation description history is separate from the current answer list.
-- Views can disappear between replies: neither that nor choosing an answer is
-- evidence that the conversation ended. Use the existing control/world sample.
local M={}
M.__index=M
function M.new()return setmetatable({},M)end
function M:observe(world,free)
    if world and world~=self.world then self.world=world;self.last=nil end
    if free then self.last=nil end
end
function M:changed(world,text)
    self:observe(world,false)
    return type(text)=="string" and text~="" and text~=self.last
end
function M:remember(text)self.last=text end
return M
