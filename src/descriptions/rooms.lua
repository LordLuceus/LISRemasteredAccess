-- Shared setting catalogue for room-entry announcements and scanner rereads.
-- Object descriptions keep their separate registration/Look-action handling.
local rooms={}
for _,name in ipairs({
    'descriptions.episode1_rooms', 'descriptions.episode2_rooms',
    'descriptions.episode3_rooms', 'descriptions.episode4_rooms',
}) do
    for room,text in pairs(require(name)) do
        if type(text)=='string' then rooms[room]=text end
    end
end
return rooms
