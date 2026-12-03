-- Synthetic producer fixture: availability is supplied by the already-filtered
-- scanner list. This does not claim that a native path works in the live game.
package.path='src/?.lua;'..package.path
local saved={}
for _,name in ipairs({'scanner.sources','nav.route','nav.doors'}) do saved[name]=package.loaded[name] end
local oldFind,oldStatic=FindAllOf,StaticFindObject
local function p(x,y,z)return {X=x,Y=y or 0,Z=z or 0}end
local A,B='Test_A_LD','Test_B_LD'
local queries=0
package.loaded['nav.route']={project=function(_,q)return true,q end}
package.loaded['nav.doors']={survey=function()return {}end,
    plan=function(_,_,a,b)queries=queries+1;return nil,{a,b}end}
StaticFindObject=function()return {LineTraceSingle=function(_,_,_,b,_,_,_,_,hit)
    local room=(b.X>0 and B or A):gsub('_LD$','_GRC')
    hit.Actor={Get=function()return {GetFullName=function()return 'StaticMeshActor /Game/Maps/Test/'..room..'.'..room..':PersistentLevel.Floor' end}end}
    return true
end}end
FindAllOf=function(name)
    if name~='LiSInteractionActor' then return {} end
    return {{GetFullName=function()return 'LiSInteractionActor /Game/Maps/Test/'..B..'.'..B..':PersistentLevel.RoomContents' end,
        K2_GetActorLocation=function()return p(400)end}}
end
package.loaded['scanner.sources']=nil
local S=require('scanner.sources');S.report=function()end;S.text=function(k)return k end;S.way_clock=function()return 0 end
local controller={Pawn={},GetWorld=function()return {GetFName=function()return {ToString=function()return 'proxy-room-test' end}end}end}
local count=0
local function check(v,label)count=count+1;assert(v,label)end
local function entry(id,x,stand)
    return {id=id,label=id,actor={},kind='interaction',sublevel=B,pos=p(x),stand=stand,zone=700}
end
local own=entry('own',-400);own.sublevel=A
local target=entry('target',400,p(350,20))
local function way(entries)
    for _,e in ipairs(S.by_room(controller,entries,p(-400))) do if e.id=='way:'..B then return e end end
end
local w=way({own,target})
check(w and w.way_target==target,'room way delegates to the actual available object entry')
check(w.pos==target.pos and w.stand==target.stand,'scanner bearings and distance use the actual target')
check(w.actor==nil and w.kind=='goal','way cannot become an action or auto-activate its object')
check(w.way_room==B and w.way_from==A,'way retains intended-room arrival identity')
check(target.id=='target' and target.zone==700 and target.way_via==nil,'producer leaves normal object metadata unchanged')
local earlier=queries
local fresh=entry('target',400,p(360,30))
w=way({own,fresh})
check(w.way_target==fresh and w.way_target~=target and w.stand==fresh.stand,'cached room discovery never retains an old actor or approach point')
check(queries==earlier,'proxy selection does not repeat route queries when discovery is cached')
local door=entry('door',30);door.is_door=true
local window=entry('window',40);window.door_like=true
local other=entry('wrong-room',-300);other.sublevel=A
local goal=entry('not-an-interactable',100);goal.kind='goal'
local noActor=entry('unavailable',200);noActor.actor=nil
check(S.way_target({door,window,other,goal,noActor,fresh},B,p(-400))==fresh,'doors, other rooms, goals and missing actors cannot displace room contents')
local far=entry('far-stand',20,p(1000))
check(S.way_target({far,fresh},B,p(-400))==fresh,'ranking uses the authored approach point, not just actor distance')
local tie=entry('aaa',400,p(360,30))
check(S.way_target({fresh,tie},B,p(-400))==tie and S.way_target({tie,fresh},B,p(-400))==tie,'equal-distance target selection is stable across collection order')
w=way({own})
check(w and not w.way_target and w.way_via and #w.way_via>0,'unavailable room contents retain the existing custom route fallback')
S.ROOM_FILTER=false
local entries={own,fresh};local all=S.by_room(controller,entries,p(-400))
check(all==entries and all[2]==fresh,'F4 still exposes the same ordinary object entry')
FindAllOf,StaticFindObject=oldFind,oldStatic
for name,value in pairs(saved) do package.loaded[name]=value end
for _,name in ipairs({'scanner.sources','nav.route','nav.doors'}) do if saved[name]==nil then package.loaded[name]=nil end end
print('Room way targets: '..count..' checks passed')
return count
