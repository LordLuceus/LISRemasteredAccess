-- Synthetic geometry, not a reconstruction of any native level.
package.path="src/?.lua;src/?/init.lua;"..package.path
local G=require("nav.grid")
local failures,count=0,0
local function test(name,f)
    count=count+1
    local ok,err=pcall(f)
    print((ok and "PASS " or "FAIL ")..name..(ok and "" or ": "..tostring(err)))
    if not ok then failures=failures+1 end
end
local function p(x,y)return {X=x,Y=y or 0,Z=0} end
local function run(g)
    for _=1,10000 do if g:step(20)~="running" then return g.state end end
    error("search did not terminate")
end
local function box(x,y)if math.abs(x)<=200 and math.abs(y)<=200 then return 0 end end

test("occupied endpoints do not certify a cardinal edge",function()
    local g=G.new(p(0),p(100),{sample=function(x,y)if y==0 and x>=0 and x<=100 then return 0 end end,
        reach=0,edge=function(a,b)return not (math.min(a.X,b.X)<25 and math.max(a.X,b.X)>25) end})
    assert(run(g)=="failed","crossed a thin wall between open cells")
end)
test("open side cells do not certify a diagonal edge",function()
    local g=G.new(p(0),p(50,50),{sample=box,reach=0,edge=function(a,b)
        return not (b.X==50 and b.Y==50)
    end})
    assert(run(g)=="failed","entered goal despite all incoming edges being blocked")
end)
test("unknown edge results fail closed",function()
    for _,value in ipairs({"unknown",1}) do
        local g=G.new(p(0),p(100),{sample=box,reach=0,edge=function()return value end})
        assert(run(g)=="failed")
    end
    local g=G.new(p(0),p(100),{sample=box,reach=0,edge=function()return nil end})
    assert(run(g)=="failed")
end)
test("two-point shortening checks its only edge",function()
    assert(G.shorten({p(0),p(50)},function()return false end)==nil)
end)
test("shortening does not emit an unchecked fallback edge",function()
    assert(G.shorten({p(0),p(50),p(100)},function(a,b)return a.X==50 and b.X==100 end)==nil)
end)
test("truthy unknown shortening result is not clear",function()
    assert(G.shorten({p(0),p(50),p(100)},function()return "unknown" end)==nil)
end)
test("cached expansions still yield to the frame budget",function()
    local g=G.new(p(0),p(1000),{sample=box,reach=0})
    for i=-5,5 do for j=-5,5 do g.z[i..","..j]=(math.abs(i)<=4 and math.abs(j)<=4) and 0 or false end end
    assert(g:step(1)=="running","drained the entire cached search in one step")
    local n=0;for _ in pairs(g.closed) do n=n+1 end
    assert(n<=1,"expanded more than one node")
end)
test("ordinary open ground remains successful",function()
    for _,edge in ipairs({false,function()return true end}) do
        local g=G.new(p(0),p(150),{sample=box,reach=0,edge=edge or nil})
        assert(run(g)=="found")
        local w=g:waypoints(function()return true end)
        assert(#w==1 and w[1].X==150)
    end
end)
test("edge checks allow a certified detour around a thin wall",function()
    local function clear(a,b)
        if math.min(a.X,b.X)<25 and math.max(a.X,b.X)>25 then
            local t=(25-a.X)/(b.X-a.X)
            return math.abs(a.Y+t*(b.Y-a.Y))>=75
        end
        return true
    end
    local g=G.new(p(0),p(150),{sample=box,reach=0,edge=clear})
    assert(run(g)=="found")
    local w=g:waypoints() -- Uses edge when there is no separate shortening sweep.
    assert(w and #w>1)
    local prev=p(0)
    for _,v in ipairs(w) do assert(clear(prev,v));prev=v end
end)
test("explicit edge refusal overrides a permissive corner callback",function()
    local g=G.new(p(0),p(50,50),{reach=0,
        sample=function(x,y)if x==y and x>=0 and x<=50 then return 0 end end,
        corner=function()return true end,edge=function()return false end})
    assert(run(g)=="failed")
end)
test("narrow aperture sensitivity is addressed by finer sampling not more budget",function()
    local function gap(x,y)
        if math.abs(x)>200 or math.abs(y)>200 then return nil end
        if x>=40 and x<=110 and math.abs(y-35)>8 then return nil end
        return 0
    end
    local coarse=G.new(p(0),p(175),{sample=gap,reach=20,cell=50})
    local fine=G.new(p(0),p(175),{sample=gap,reach=20,cell=35})
    assert(run(coarse)=="failed")
    assert(run(fine)=="found")
end)
assert(failures==0,tostring(failures).." routing grid regressions failed")
return count
