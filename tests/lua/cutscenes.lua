package.path='src/?.lua;'..package.path
local Track=require('cutscenes.track')
local Policy=require('cutscenes.policy')
local Tracks=require('cutscenes.tracks')
local Runtime=require('cutscenes.runtime')
local count=0
local function check(ok,why)count=count+1;assert(ok,why)end
local source='1\n00:00:01,000 --> 00:00:03,000\nFirst view.\n\n2\n00:00:04,000 --> 00:00:06,000\nSecond\nview.\n'
local cues,err=Track.parse(source)
check(cues and #cues==2,err or 'parse')
check(cues[2].text=='Second view.','multiline prose')
check(#assert(Track.parse(' \n\n'))==0,'empty override disables track')
check(#assert(Track.parse('\239\187\191'..source:gsub('\n','\r\n')))==2,'BOM and CRLF')
for name,text in pairs({number=source:gsub('^1','2'),time=source:gsub('00:00:01,000','00:60:01,000'),
    order=source:gsub('00:00:04,000','00:00:02,000'),duration=source:gsub('00:00:03,000','00:00:01,000'),
    body=source:gsub('First view%.',''),markup=source:gsub('First view%.','<b>First</b>'),
    invalid_utf8=source..'\255',nul=source..'\0',huge=string.rep(' ',262145)})do
    local result,why=Track.parse(text);check(not result and type(why)=='string','reject '..name)
end
local function frame(time,changes)
    local f={key='Episode01/movie.mp4:1',time=time,active=true,playing=true,focused=true,allowed=true}
    for k,v in pairs(changes or {})do f[k]=v end
    return f
end
local p=Policy.new()
check(p:update(frame(0),cues)==nil,'before first cue')
check(p:update(frame(1),cues)=='First view.','start inclusive')
check(p:update(frame(1.01),cues)==nil,'one shot')
local text,stop=p:update(frame(3),cues);check(not text and not stop,'end does not stop begun speech')
check(p:update(frame(6),cues)==nil,'end exclusive, expired cue dropped')
p:reset();check(p:update(frame(4.5),cues)=='Second view.','initial clock skips expired first cue')
text,stop=p:update(frame(1.5),cues);check(text=='First view.' and stop,'seek backwards re-arms by real clock')
text,stop=p:update(frame(0,{key='Episode01/movie.mp4:2'}),cues);check(not text and stop,'new same-file playback generation')
check(p:update(frame(1),cues)=='First view.','replay emits first cue again')
for _,blocked in ipairs({'active','playing','focused','allowed'})do
    p=Policy.new();p:update(frame(1),cues)
    text,stop=p:update(frame(4,{[blocked]=false}),cues);check(not text and stop,'stop when '..blocked..' false')
    check(p:update(frame(4.1),cues)==nil,'no stale cue on '..blocked..' resume')
end
p=Policy.new();p:update(frame(1),cues)
text,stop=p:update(nil,cues);check(not text and stop,'missing observation stops owned speech')
check(p:update(frame(4.1),cues)==nil,'unknown interval does not replay backlog')
check(p:update(frame(0/0),cues)==nil,'NaN rejected')
check(p:update(frame(math.huge),cues)==nil,'infinity rejected')
check(p:update(frame(-1),cues)==nil,'negative time rejected')
check(Policy.new():update(frame(0),{})==nil,'empty track harmless')
local url='file:///C:/Game/LIS/Content/Movies/Episode01/BIK_E1_7A_Snowing.mp4'
local id='episode01/bik_e1_7a_snowing.mp4'
check(Tracks.movie_id(url)==id,'native file URL identity')
check(Tracks.movie_id('.\\Movies\\Episode01\\BIK_E1_7A_Snowing.mp4')==id,'relative Windows file path')
check(Tracks.movie_id('../../../LIS/Content/Movies/Episode01/BIK_E1_7A_Snowing.mp4')==id,'native relative content prefix')
check(Tracks.movie_id(url:gsub('/Game/','/Game%%20Folder/'))==id,'escaped spaces outside captured suffix')
for _,bad in ipairs({'http://site/Movies/Episode01/BIK_E1_7A_Snowing.mp4',
    './Movies/BIK_Loading.mp4','./Movies/Episode01/../../secret.mp4',
    url..'?other','./Movies/Episode01/secret%2fmovie.mp4'})do
    check(not Tracks.movie_id(bad),'reject unrelated or unsafe movie URL')
end
local files={['root/tracks/en/'..id..'.ad.srt']=source};local reads=0
local function read(path)reads=reads+1;return files[path],files[path]==nil and 'missing' or nil end
local tracks=Tracks.new('root',read)
check(#assert(tracks:load(url,'en')).cues==2,'bundled track')
tracks:load(url,'en');check(reads==2,'no repeated disk reads')
check(not tracks:load(url,'fr'),'no wrong-language timing fallback')
files['root/overrides/en/'..id..'.ad.srt']=''
check(#assert(Tracks.new('root',read):load(url,'en')).cues==0,'empty user override wins')
files['root/overrides/en/'..id..'.ad.srt']='bad data'
check(not Tracks.new('root',read):load(url,'en'),'broken override does not silently use defaults')
check(not tracks:load(url,'../en'),'language path traversal rejected')
local bundled=Tracks.new('src/cutscenes')
for _,name in ipairs({'BIK_E1_6A_DialEnd','BIK_E1_7A_Snowing'})do
    local value,why=bundled:load('./Movies/Episode01/'..name..'.mp4','en')
    check(value and #value.cues>0,why or 'actual shipped SRT parsed by runtime')
end
local recap = assert(bundled:load('./Movies/Episode02/BIK_Previously_E2.mp4', 'en'))
check(Tracks.in_dialogue(recap, 40), 'recap voices protected')
for _, cue in ipairs(recap.cues) do
    check(not Tracks.in_dialogue(recap, cue.start), 'recap description begins between voices')
end
-- Play the actual English Episode 4 files through the scheduler on a sampled
-- movie clock, including its first tick after each protected dialogue span.
for name, duration in pairs({
    BIK_E4_2C_Pola = 64.333333,
    BIK_E4_3D_Transition_DavidAway = 9.733333,
    BIK_E4_3D_Transition_DavidHere = 10.333333,
    BIK_E4_7A_Junkyard = 141.233333,
    BIK_Previously_E4 = 127.633206,
    BIK_Teaser_E4 = 36.3,
}) do
    local path = './Movies/Episode04/' .. name .. '.mp4'
    local movie = assert(bundled:load(path, 'en'))
    check(movie.dialogue and #movie.cues > 0, name .. ' has timing metadata and prose')
    check(not bundled:load(path, 'ja'), name .. ' has no Japanese fallback')
    for _, cue in ipairs(movie.cues) do
        for _, span in ipairs(movie.dialogue) do
            check(cue.finish <= span[1] or cue.start >= span[2], name .. ' cue clear of dialogue')
        end
    end
    local time, spoken = 0, 0
    local reader = Runtime.new({
        tracks = bundled,
        sample = function() return frame(time, {key = name, url = path}) end,
        language = function() return 'en' end,
        focused = function() return true end,
        allowed = function() return true end,
        stop = function() end,
        log = function() end,
        say = function(line)
            spoken = spoken + 1
            check(line == movie.cues[spoken].text, name .. ' follows the video clock')
            check(not Tracks.in_dialogue(movie, time), name .. ' starts in a dialogue gap')
            return true
        end,
    })
    for tick = 0, math.floor(duration * 20) do
        time = tick / 20
        reader:tick()
    end
    check(spoken == #movie.cues, name .. ' delivers all cues once')
end
local previously = assert(bundled:load('./Movies/Episode04/BIK_Previously_E4.mp4', 'en'))
check(Tracks.in_dialogue(previously, 35), 'Wells is audible in gameplay over the recap music')
local junkyard = assert(bundled:load('./Movies/Episode04/BIK_E4_7A_Junkyard.mp4', 'en'))
check(Tracks.in_dialogue(junkyard, 67.9), 'Chloe recognizing Rachel is protected')
local teaser = assert(bundled:load('./Movies/Episode04/BIK_Teaser_E4.mp4', 'en'))
check(Tracks.in_dialogue(teaser, 11.4) and Tracks.in_dialogue(teaser, 17.45), 'protect both whispered pleas')
print('Cutscene parser/scheduler: '..count..' checks passed')
return count
