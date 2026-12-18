package.path='src/?.lua;src/?/init.lua;'..package.path
local C=require('descriptions.catalog')
local count=0
local function check(value,label)count=count+1;assert(value,label)end
local path='/Game/Packages/ShowPicture/Episode01/TX_Test.TX_Test'
check(C.canonical('Texture2D '..path)==path:lower(),'full UE object name')
check(C.canonical(path:upper())==path:lower(),'FName case normalization')
for _,bad in ipairs({'TX_Test','Slate, A','/Game/Texture','/Engine/White.White',
    '/Game/../Texture.Texture','/Game//Texture.Texture','/Game/X.X:Child','C:/private/photo.png','/Game/X.X.extra'}) do
    check(C.canonical(bad)==nil,'reject ambiguous identity '..bad)
end
check(C.canonical(nil)==nil,'nil identity')
local hash=string.rep('a',64)
local a={asset=path,language='en',text='A reviewed picture.',status='reviewed',image_sha256=hash}
local b={asset=path,language='fr',text='Draft translation.',status='draft',image_sha256=hash}
local c=C.new({a,b});a.text='Changed after construction.'
check(c.lookup(path,'en')=='A reviewed picture.','catalog owns its text')
check(c.lookup(path,'fr')=='A reviewed picture.','unreviewed translation falls back')
check(c.lookup(path,'de')=='A reviewed picture.','missing locale falls back')
check(c.lookup('/Game/Elsewhere/TX_Test.TX_Test','en')==nil,'same basename is not same image')
local draft=C.new({b});check(draft.lookup(path,'fr')==nil,'drafts never speak')
check(not pcall(C.new,{b,b}),'duplicate key rejected')
check(not pcall(C.new,{{asset=path,language='en',text='',status='reviewed',image_sha256=hash}}),'empty text rejected')
check(not pcall(C.new,{{asset=path,language='en',text='Unproven.',status='reviewed'}}),'image provenance required')
local other='/Game/Shared/Collection.DifferentExport'
check(C.canonical(other)==other:lower(),'object export need not equal package basename')
local portuguese={asset=path,language='pt_BR',text='Portuguese caption.',status='reviewed',image_sha256=hash}
local translated=C.new({portuguese})
check(translated.lookup(path,'pt-br')=='Portuguese caption.','locale separators and case normalized')
local alias={asset=path,language='pt-br',text='Duplicate.',status='reviewed',image_sha256=hash}
check(not pcall(C.new,{portuguese,alias}),'locale aliases cannot duplicate a record')
check(translated.lookup(path,'pt-')==nil,'invalid incomplete locale does not match translation')
-- Check the actual compiled catalogue too: a valid authoring file is not enough
-- if runtime identity normalization or reviewed-only filtering drops entries.
local shipped=require('descriptions.data')
local live=C.new(shipped)
check(#shipped>0,'compiled catalogue is nonempty')
for _,record in ipairs(shipped) do
    check(live.lookup(record.asset,record.language)==record.text,'compiled caption reachable: '..record.asset)
end
-- Native spellings and alternate stages matter. For example, the same photo
-- can have different voice lines in David's locker and on the board.
local function episode4(section,object,language)
    local path='/Game/Packages/ShowPicture/Episode04/TX_E4_'..section..'/'..object..'.'..object
    local text,why,delay=live.lookup('Texture2D '..path,language or 'en')
    check(text and not why,'Episode 4 picture missing: '..object)
    return text,delay
end
local butterfly=episode4('3A','TX_E4_3A_ChloeRomm_ButterflyPicture_SP01')
check(butterfly:find('blue butterfly',1,true),'native ChloeRomm spelling')
local locker,first_delay=episode4('3B','E4_3B_Garage_BigLockers_SP01')
local board,second_delay=episode4('3C','TX_E4_3C_ChloeRoom_David_Clue01Step1_SP01')
check(locker==board and first_delay==7.7 and second_delay==4.2,'shared Kate photo keeps both voice gates')
local fallback,delay=episode4('3B','E4_3B_Garage_BigLockers_SP01','fr')
check(fallback==locker and delay==nil,'English timing does not delay a different voice language')
local death=episode4('6A','TX_E4_6A_DarkRoom_NewspapersPile_SP03')
local rescue=episode4('6A','TX_E4_6A_DarkRoom_NewspapersPile_SP04')
check(death:find('Dies In Rooftop',1,true) and rescue:find('Saved From Rooftop',1,true),
    'Kate headlines follow the visible outcome')
local stack=episode4('3B','E4_3B_Garage_BigLockers_SP03')
local evidence=episode4('3C','TX_E4_3C_ChloeRoom_David_Clue04Step1_SP01')
check(stack==evidence and stack:find('tape across',1,true),'rear light at the edge of both photo stacks')
local trucks=episode4('3C','TX_E4_3C_ChloeRoom_David_Clue02Step1_SP01')
check(trucks:find('4x4',1,true) and trucks:find('intact',1,true) and trucks:find('X F T N D R',1,true)
    and not trucks:find('S X F T N D R',1,true),'comparison shows only the exposed plate letters')
for i,count_rott in ipairs({1,0,0,2,0,3}) do
    local page=episode4('3C','TX_E4_3C_ChloeRoom_Frank_Clue0'..(i+1)..'Step2_SP01')
    local _,shown=page:gsub('Rott','')
    check(shown==count_rott,'dog names on ledger page '..i..' without ruling out any page')
end
local nathan='TX_E4_3C_ChloeRoom_Nathan'
local pin,pin_delay=episode4('3C',nathan..'_Clue04Step2_SP01')
local puk,puk_delay=episode4('3C',nathan..'_Clue04Step2_SP02')
check(pin:find('Enter PIN',1,true) and puk:find('Enter PUK',1,true) and not pin_delay and not puk_delay,
    'PIN and PUK screens do not inherit unlocked text message delays')
check(not pin:find('%d') and not puk:find('%d'),'phone prompts keep the codes on their own clues')
local first_sms,unlock_delay=episode4('3C',nathan..'PickLock_SP03')
check(first_sms:find('September 30',1,true) and unlock_delay==5.9,
    'automatic first page leaves time for the phone unlock announcement')
local codes=episode4('3C',nathan..'_Clue02Step1_SP01')
local card=episode4('3C',nathan..'_Clue03Step2_SP01')
check(codes:find('0 0 5 8',1,true) and codes:find('5 4 2',1,true)
    and card:find('8 7 8 9 7 8 0 8',1,true),'code clues preserve each digit')
local threat=episode4('3C',nathan..'PickLock_SP07')
local insult=episode4('3C',nathan..'PickLock_SP09')
check(threat~=insult and threat:find('Watch out!!!',1,true) and insult:find('looser',1,true),
    'same-time outgoing messages remain separate suspension branches')
local flyer,flyer_delay=episode4('3C',nathan..'_Clue04Step1_SP01')
local report,report_delay=episode4('3C',nathan..'_Clue08Step1_SP01')
check(flyer:find('VORTEX CLUB PARTY',1,true) and flyer_delay==7.1 and report:find('Tobanga',1,true) and not report_delay,
    'the final flyer shares a picture with its earlier Look, not the unused eighth clue')
print('Description catalogue: '..count..' checks passed')
return count
