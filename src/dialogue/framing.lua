-- Conversation description history is separate from the current answer list.
-- Views can disappear between replies: neither that nor choosing an answer is
-- evidence that the conversation ended. Use the existing control/world sample.
local M={}
M.__index=M
function M.new()return setmetatable({},M)end
function M:observe(world,free,visit)
    if free or (world and world~=self.world) or (visit and self.visit and visit~=self.visit) then
        self.last,self.key,self.topics,self.visit=nil,nil,nil,nil
    end
    if world then self.world=world end
    if visit then self.visit=visit end
end
function M:changed(world,text)
    self:observe(world,false)
    return type(text)=="string" and text~="" and text~=self.last
end
function M:remember(text,key,topics)self.last,self.key,self.topics=text,key,topics end
return M
