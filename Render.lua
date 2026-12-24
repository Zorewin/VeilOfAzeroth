local _,addon=...
-- The dashboard runs a private copy of this engine in its clipped viewport.
function addon.newRenderer(V)
local R={pool={},localPool={},glints={},visible=0,spawned=0,wind=.19,energy=.25,turn=0,
    timer=0,elapsed=0,clock=0,capacity=128,pressure=0,clouds=0,slips=0,force=0,showers=0}
V.render=R
local min,max,abs,exp,sin,cos,floor=math.min,math.max,math.abs,math.exp,math.sin,math.cos,math.floor
local root="Interface\\AddOns\\VeilOfAzeroth\\Art\\"
local function smooth(x)x=min(1,max(0,x));return x*x*(3-2*x)end
-- Private random stream. No modification of the random seed other addons use.
local seed=(floor(GetTime()*10007)+(GetServerTime and GetServerTime() or 8231))%2147483646+1
local function rand()
    seed=seed*16807%2147483647
    return seed/2147483647
end
local function between(a,b)return a+(b-a)*rand() end
local function material(art,w,h,opacity,life,fall,drift,drag,curl,rgb,shine)
    return {path=root..art..".tga",width=w,height=h,opacity=opacity,life=life,fall=fall,
        drift=drift,drag=drag,curl=curl,glow=shine,
        r=floor(rgb/65536)/255,g=floor(rgb/256)%256/255,b=rgb%256/255}
end
-- Speeds are in viewport heights per second, independent of aspect and frame rate.
local types={
 straw=material("Straw0",25,15,.78,5,.048,.29,.71,.015,0xF5C374),
 thorn=material("Thorn0",25,19,.78,4.7,.074,.21,.65,.012,0xBE8547),
 twig=material("Thorn0",22,18,.72,6,.067,.14,.53,.012,0xA39072),
 heath=material("Heath0",15,25,.77,7,.035,.15,.69,.012,0xD6B581),
 samara=material("Samara0",18,24,.79,6,.068,.19,.57,.019,0xBDCA72),
 floe=material("Floe0",13,18,.69,5,.09,.16,.51,.008,0xBCE6FF),
 cinderleaf=material("Cinderleaf0",16,19,.72,6,.022,.18,.77,.021,0x84716B),
 scud=material("Spindrift0",56,17,.66,3.8,.019,.48,.54,.007,0xF8C57E),
 loess=material("Vapour",154,39,.154,4,-.014,.41,.81,.009,0xF2CB8F),
 sundust=material("Puff",15,14,.62,7,-.02,.16,.97,.014,0xFFE0A2),
 -- A settled layer, lateral drafts and small releases from the rock.
 mote=material("Puff",15,14,.62,8,.019,.19,1.34,.009,0xECD8B9),
 mica=material("Quartz",13,12,.87,6,.043,.11,.73,.006,0xBCE8FF,true),
 shale=material("Flint",12,11,.83,2.9,.24,.036,.45,.002,0xA89786),
 draft=material("Wisp",132,42,.153,6.5,-.009,.35,1.4,.009,0xDED2BD),
 mistbank=material("Vapour",172,51,.18,7.3,-.022,.24,1.44,.012,0xB1DEDB),
 seep=material("Drizzle",7,20,.47,1.65,.42,0,.19,0,0xB7D7EF),
 dust=material("Dust",10,9,.51,9,-.009,.055,1,.005,0xF5DBB2),
 pollen=material("Dust",10,10,.60,9,.024,.10,.9,.011,0xFFE9A1),
 seed=material("Tuft",16,19,.74,8,.029,.16,.9,.018,0xFFEBB9),
 chaff=material("Chaff",18,22,.80,7,.044,.21,.65,.017,0xE2B779),
 husk=material("Husk",16,21,.78,5,.051,.23,.58,.013,0xE0AD52),
 needle=material("Needles",16,21,.76,7,.067,.11,.5,.014,0x98B16A),
 bracken=material("Fern",26,29,.81,5.8,.031,.13,.69,.018,0x80AF4C),
 leaf=material("Canopy",26,29,.77,7,.066,.14,.95,.029,0x82BC49),
 fern=material("Fern",26,31,.81,7,.055,.15,.86,.021,0xA6D44F),
 oak=material("Oak",23,26,.76,8,.058,.17,.72,.027,0xA6BC51),
 birch=material("Birch",20,25,.75,7,.051,.16,.9,.025,0x87B756),
 palm=material("Palm",21,30,.78,7,.069,.124,.74,.02,0x6EA34A),
 willow=material("Willow",22,28,.76,8,.053,.17,.83,.021,0xA7C75D),
 russet=material("Oak",24,28,.84,7,.058,.16,.78,.024,0xC04A28),
 maple=material("Oak",25,27,.82,8,.063,.17,.79,.023,0xDD6B26),
 copper=material("Birch",21,24,.81,7,.046,.16,.88,.022,0xF9B241),
 petal=material("Petal",15,19,.7,7,.036,.16,.8,.019,0xFFBBCE),
 wither=material("Birch",20,24,.7,7,.054,.15,.8,.019,0xB39A72),
 reed=material("Chaff",17,21,.72,8,.014,.15,1,.016,0xE8D697),
 wing=material("Wing",14,13,.83,4,-.01,.024,.7,.024,0xCAB876),
 firefly=material("Lantern",23,23,.95,6,-.009,.04,.86,.023,0xE3FF6B,true),
 wisp=material("Glow",20,22,.87,8,-.028,.05,.8,.011,0xC4B5FF,true),
 spore=material("Glow",20,20,.8,8,-.034,.063,.95,.013,0xC4EA73,true),
 shard=material("Salt",13,19,.75,7,-.032,.04,.84,.009,0xA398FF,true),
 ice=material("Star",16,18,.64,5,.052,.11,.42,.009,0xBFE1FF,true),
 crystal=material("Crystal",16,16,.72,5,.072,.16,.59,.009,0xE0F5FF),
 powder=material("Dust",12,12,.76,5,.021,.24,.35,.01,0xEDF7FF),
 snow=material("Dust",14,14,.86,6,.138,.25,.5,.014,0xF2F9FF),
 rain=material("Rain",23,54,.59,.78,1.08,.32,.13,0,0xCFE5FF),
 drip=material("Rain",12,31,.54,1.8,.47,0,.1,0,0xA7D7EF),
 spray=material("Drop",13,15,.68,2.4,.066,.15,.28,.005,0xA9E0F5),
 foam=material("Foam",17,15,.66,2,.075,.17,.38,.008,0xCBEDEC),
 bubble=material("Bubble",13,13,.64,6,-.124,.016,.9,.009,0xBFF7FF),
 silt=material("Dust",11,11,.58,9,-.02,.024,1.6,.005,0x9DEBFC),
 grit=material("Grit",17,11,.68,4,.02,.32,1.18,.007,0xC09970),
 red=material("Flint",16,13,.77,4,.016,.32,1.14,.01,0xF69555),
 sand=material("Quartz",16,11,.72,3.8,.013,.39,.61,.009,0xFFCB7A),
 quartz=material("Salt",12,10,.72,4,.017,.32,.75,.007,0xF6CE85),
 salt=material("Salt",13,11,.71,4,.026,.29,.58,.006,0xF5EDDA),
 flint=material("Flint",14,13,.66,5,.065,.09,.75,.005,0xBEAFA3),
 ore=material("Salt",12,13,.67,5,.043,.05,.84,.008,0xF5B968),
 ash=material("Flake",12,14,.74,7,.049,.15,1,.015,0xB9AFA2),
 char=material("Clinker",11,9,.78,5,-.047,.138,.67,.018,0x514042),
 ember=material("Glow",17,25,.96,5,-.102,.115,.61,.014,0xFF852D,true),
 spark=material("Slip",16,7,.94,2,-.25,.17,.49,.01,0xFFBA43,true),
 tar=material("Bubble",17,16,.66,2,-.045,.014,1,.004,0x544235),
 gas=material("Steam",63,49,.16,4,-.059,.063,1.4,.01,0xACBB65),
 steam=material("Steam",112,78,.235,4,-.076,.05,1.25,.018,0xD5F2ED),
 cloud=material("Vapour",167,48,.119,3,.011,.078,1.3,.011,0xDDF1FF),
 slip=material("Slip",77,9,.26,1.25,.012,.09,.46,.003,0xDAEFFF),
 feather=material("Plume",24,36,.81,3.6,.044,.14,.83,.024,0xF7D5A1),
 vellum=material("Vellum0",21,24,.75,7.8,.081,.17,1.3,.018,0xE2B785),
 splinter=material("Splinter0",15,19,.78,5,.11,.08,.54,.008,0xAE764A),
 tuft=material("Tuft0",22,26,.7,8,.032,.17,.8,.019,0xB9AA9A),
 bone=material("Bonechip0",12,14,.77,4.6,.11,.05,.45,.006,0xD5C9AE),
 spirit=material("Spirit0",26,38,.51,6.8,-.049,.12,1.15,.019,0x71CCEA,true),
 venom=material("Toxin0",15,17,.64,6,-.032,.10,.95,.012,0x93DB61,true),
 arc=material("Discharge0",27,19,.74,1.12,-.036,.09,.38,.003,0x78DBFF,true),
 incense=material("Incense0",39,68,.24,7,-.058,.061,1.3,.009,0xFFD59C),
 rune=material("Relic0",19,21,.63,7.5,-.025,.082,1.2,.009,0xF2BB64,true),
 silk=material("Silk0",17,33,.52,8.2,.036,.13,.96,.014,0xD3DFDF)
}
local function paths(...)
    local list={...}
    for i,name in ipairs(list)do list[i]=root..name..".tga" end
    return list
end
-- Related materials share a small history, including different species of leaf.
-- Exclude recent silhouettes, then randomly choose among the remaining ones.
local variants={}
local function group(keys,...)
    local list=paths(...)
    for k in keys:gmatch("%S+") do variants[k]=list end
end
local function setOfFour(keys,art)
    group(keys,art.."0",art.."1",art.."2",art.."3")
end
setOfFour("thorn twig","Thorn")
setOfFour("straw","Straw")
setOfFour("heath","Heath")
setOfFour("samara","Samara")
setOfFour("scud","Spindrift")
setOfFour("floe","Floe")
setOfFour("cinderleaf","Cinderleaf")
group("leaf palm fern","Shield","Canopy","Vine","Palm","Fern","Fan")
group("oak birch maple russet copper wither","Oak","Alder","Birch","Canopy","Shield")
group("willow","Willow","Birch","Palm","Vine")
group("petal","Petal","Alder","Shield","Birch")
group("seed reed chaff husk","Tuft","Chaff","Husk","Barley","Catkin","Sprig")
group("needle","Needles","Pine","Sprig","Barley")
group("bracken","Fern","Vine","Sprig","Alder","Willow","Birch")
group("dust sundust mote silt powder pollen","Dust","Speck","Puff","Pin","Halo")
group("wing","Wing","Moth","Gnat","Skipper")
group("firefly","Lantern","Amber","Glimmer","Beacon")
group("wisp spore ember","Glow","Halo","Pin","Speck","Lantern","Spangle")
group("ice crystal shard snow","Star","Crystal","Rime","Stellar","Shard","Puff")
group("rain drip seep","Rain","Shower","Drizzle","Trail")
group("spray foam","Drop","Foam","Pearl","Twin","Speck")
group("bubble tar","Bubble","Orb","Twin","Pearl")
group("grit red sand quartz salt flint ore","Grit","Quartz","Flint","Salt","Clinker")
group("mica","Quartz","Salt","Flint","Pin","Speck")
group("shale","Clinker","Flint","Grit","Flake")
group("ash char","Flake","Clinker","Flint","Salt")
group("steam gas draft mistbank loess","Wisp","Vapour","Steam","Cirrus","Curl","Ribbon")
group("slip spark","Slip","Filament","Thread","Stream")
setOfFour("cloud","Billow")
setOfFour("feather","QuillFlight")
for k,art in pairs({vellum="Vellum",splinter="Splinter",tuft="Tuft",bone="Bonechip",spirit="Spirit",
        venom="Toxin",arc="Discharge",incense="Incense",rune="Relic",silk="Silk"}) do
    group(k,art.."0",art.."1",art.."2",art.."3",art.."4")
end
local moonlight=paths("Moonlight0","Moonlight1","Moonlight2","Moonlight3")
local fronds=paths("Palm","Fan","Fern","Vine")
R.shapes=variants
for key in pairs(types) do assert(variants[key],"Missing shapes for "..key) end
local function choosePath(key,list)
    list=list or variants[key]
    local n=#list
    local pick=1+floor(rand()*(n-(list.last and 1 or 0)-(list.previous and 1 or 0)-(list.third and 1 or 0)))
    for i=1,n do
        if i~=list.last and i~=list.previous and i~=list.third then
            pick=pick-1
            if pick==0 then
                list.third=n>=5 and list.previous or nil
                list.previous,list.last=list.last,i
                return list[i]
            end
        end
    end
end
V.randomRange=between
V.choosePath=choosePath
local function family(names)
    local result={}
    for k in names:gmatch("%S+") do result[k]=true end
    return result
end
local folds=family("bracken leaf fern oak birch willow maple russet palm copper wither husk petal vellum tuft")
local spins=family("straw thorn twig heath samara floe cinderleaf seed chaff ash char reed needle crystal shard flint ore shale mica splinter bone silk rune arc")
local grains=family("grit red sand quartz salt")
local mist=family("steam gas cloud draft mistbank loess incense spirit")
local labels={thorn="thorns",straw="curled grass",twig="twigs",heath="heather",samara="winged seeds",
    floe="ice chips",scud="blown sand",sundust="suspended dust",loess="rolling dust",cinderleaf="charred flakes",mote="settling dust",mica="mica glints",shale="falling grit",draft="dust wisps",
    mistbank="low mist",seep="seepage",seed="seed fluff",reed="reed seeds",oak="woodland leaves",willow="willow leaves",
    leaf="canopy leaves",birch="birch leaves",fern="fern fronds",maple="orange leaves",russet="russet leaves",copper="golden leaves",palm="palm leaves",
    needle="pine needles",bracken="low fronds",husk="dry husks",wither="dry leaves",petal="petals",wing="midges",
    firefly="fireflies",spore="spores",shard="arcane shards",wisp="wisps",ice="ice glints",
    crystal="snow crystals",powder="snow powder",spray="spray droplets",foam="foam beads",
    drip="drips",bubble="bubbles",tar="tar bubbles",flint="stone chips",ore="mineral flecks",
    red="red grit",char="charcoal flakes",ember="embers",spark="sparks",gas="marsh gas",
    slip="wind filaments",cloud="cloud wisps",feather="loose feathers"}
function R:describe()
    local names,seen={},{}
    local layers={self.pool,self.localPool}
    if self.depthMode then layers[3],layers[4]=V.Depth.near,V.Depth.far end
    for _,pool in ipairs(layers) do
        for _,p in ipairs(pool) do
            if p.shown and not seen[p.kind] then
                names[#names+1]=labels[p.kind] or p.kind
                seen[p.kind]=true
            end
        end
    end
    return table.concat(names,", ")
end
function R:speedLabel()
    if not self.scene then return "Inactive" end
    if self.simulated then return self.scene.demo and "Flight preview" or "Flight cruise" end
    if not self.measured then return "Speed unavailable" end
    return string.format("%.1f yd/s",self.measured)
end
local function setup()
    if V.viewport then R.frame=V.viewport;return end
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetAllPoints(UIParent);f:EnableMouse(false);f:SetFrameStrata("BACKGROUND");f:SetFrameLevel(0)
    R.frame=f
end
local function resize(w,h)
    R.w,R.h=w,h
    R.scale=min(1.7,max(.65,h/850))*R.scene.size
end
-- An evolving pressure curve, not a periodic oscillator. Small individual
-- eddies are evaluated within each life, with drag on the shared wind.
local function air(s,dt)
    -- Keep one wind for the whole scene. The client sets the strength,
    -- the existing irregular pressure changes supply the gusts and lulls.
    -- Accumulate gradually on arrival. Stop spawning immediately under cover.
    local rise=1-exp(-dt*1.12)
    R.force=s.storm>0 and R.force+(s.storm-R.force)*rise or 0
    -- Let the extra headroom fill over time. Give the largest increase
    -- to strong client weather, leaving a clear sky completely dry.
    local amount=s.limit.weather+s.limit.peak*R.force
    if R.reduced then amount=min(1,amount) end
    R.showers=s.drops>0 and R.showers+(s.drops*amount-R.showers)*rise or 0
    local force=R.force
    R.timer=R.timer-dt*(1+force*(R.rest and 1.45 or .49))
    if R.timer<=0 then
        local v=s.variation
        if not R.dir or rand()<.15+.15*v then R.dir=rand()<.5 and 1 or -1 end
        local resting=R.primed and not R.rest and rand()<s.quiet*(s.calm and .98 or .61)
        R.rest=resting
        local gust=not resting and rand()<s.frequency*(.91+.14*force)
        R.timer=resting and between(4,12+22*s.quiet) or between(2.5,10)/(1+.9*s.frequency)
        R.goal=resting and .025 or (gust and between(.68,1) or between(.16,.47))
        R.heading=R.dir*between(.7,1.12)
        R.response=gust and between(.85,1.5) or between(.25,.68)
    end
    R.energy=R.energy+(R.goal-R.energy)*min(1,dt*R.response)
    local energy=R.energy
    if force>0 then
        local push=s.sky=="rain" and .48 or s.sky=="sand" and .53 or .36
        energy=energy+force*(push+.32*energy)
    end
    local outdoor=s.cavern and .32 or s.covered and .1 or 1
    R.wind=R.wind+(R.heading*energy*outdoor*s.wind-R.wind)*min(1,dt*(.7+.55*force))
    -- The camera is never driven. Only read public, finite samples.
    R.sampleTime=(R.sampleTime or 0)+dt
    if R.sampleTime>=.047 then
        local elapsed=R.sampleTime
        R.sampleTime=0
        local speed=V.viewport and 0 or V.read(GetUnitSpeed,"player")
        if type(speed)~="number" or not (speed>=0 and speed<150) then speed=nil end
        R.measured=speed
        R.simulated=s.flight and (s.demo or not speed or speed<.1)
        R.targetSpeed=R.simulated and 27 or min(speed or 0,48)
        -- Do not leak a left-stick facing change into the older drift,
        -- flight streaks or transitions while the right stick owns yaw.
        local f
        if not R.stickMode then f=V.viewport and 0 or R.lastFacing or V.read(GetPlayerFacing) end
        if type(f)~="number" or not (abs(f)<100) then f=nil end
        local z=V.viewport and 0 or V.read(GetCameraZoom)
        if type(z)~="number" or not (z>=0 and z<200) then z=nil end
        local turn=f and R.facing and ((f-R.facing+math.pi)%(2*math.pi)-math.pi) or 0
        local zoom=z and R.zoom and R.zoom-z or 0
        -- Ignore teleports, camera cuts and jitter near the 0/360 seam.
        R.pan=abs(turn)>.006 and abs(turn)<.86 and max(-.59,min(.59,.22*turn/elapsed)) or 0
        R.push=abs(zoom)>.005 and abs(zoom)<9 and max(-.67,min(.67,.034*zoom/elapsed)) or 0
        R.facing,R.zoom=f,z
    end
    local fast=1-exp(-12*dt)
    R.speed=(R.speed or 0)+((R.targetSpeed or 0)-(R.speed or 0))*(1-exp(-dt*(s.flight and 1.65 or 4.7)))
    R.yaw=(R.yaw or 0)+((R.pan or 0)-(R.yaw or 0))*fast
    R.zoomFlow=(R.zoomFlow or 0)+((R.push or 0)-(R.zoomFlow or 0))*fast
    R.turn=min(1,abs(R.yaw)*1.5)*min(1,s.motion)
    -- Project travel away from the centre. Leave gravity, gusts and particle
    -- clocks independent so that riding can't speed up a firefly's pulse.
    R.cruise=min(1,R.speed/32)*min(1,s.speedGain)
    R.travel=(s.flight and min(.25,R.speed*.012) or min(.625,R.speed*.03))*s.speedGain
    R.advance=R.zoomFlow*s.motion+R.travel
    R.passing=s.flight and 0 or min(1,R.travel*1.65)
    if s.flight then
        -- Separate patches of fast air. Alternate sides only by chance.
        if R.clock>=R.nextPatch then
            local length=between(.65,3.8)
            R.patchEnd=R.clock+length
            R.nextPatch=R.patchEnd+between(1.7,8.5)
            R.bank=between(.17,.83)
            R.targetPitch=between(-.12,.12)
        end
        R.pitch=R.pitch+(R.targetPitch-R.pitch)*min(1,dt*1.6)
        R.rush=R.rush+((R.clock<R.patchEnd and 1 or 0)-R.rush)*(1-exp(-dt*2.7))
        -- Flurries and pockets of airborne debris outlast a single gust.
        if s.frequency>0 and R.clock>=R.nextSurge then
            R.surgeEnd=R.clock+between(3,9)
            R.surgePeak=between(.45,1)
            R.nextSurge=R.surgeEnd+between(4,14)*(.65+s.quiet)/(.35+s.frequency)
        end
        local target=s.frequency>0 and R.clock<R.surgeEnd and R.surgePeak or 0
        R.surge=R.surge+(target-R.surge)*(1-exp(-dt*.95))
    end
end
local function make(i,pool)
    local tex=R.frame:CreateTexture(nil,"ARTWORK")
    tex:Hide()
    if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end
    if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end
    local item={tex=tex}
    pool[i]=item
    return item
end
-- Advance within a padded 8x8 flipbook once per life. Flip, trim and ease
-- each traversal independently. Never sample outside a tile or wrap to zero.
function V.animateCell(p,u)
    local f=p.phase/6.283
    local v=u+.088*sin(p.phase)*sin(3.14159*u)
    local n=min(63,max(0,floor(7*f+v*(63-7*f))))
    if f<.5 then n=63-n end
    if n==p.cell then return end
    p.cell=n
    local l,t=(n%8+.009)/8,(floor(n/8)+.009)/8
    local r=l+.982/8
    if sin(2*p.phase)<0 then l,r=r,l end
    p.tex:SetTexCoord(l,r,t,t+.982/8)
end
-- Seven tapered segments trail each fast wisp. Smooth the direction over
-- time so that a turn bends the tail before the old course dissipates.
local spare={}
local function releaseTrail(p)
    local trail=p.trail
    if not trail then return end
    for _,line in ipairs(trail) do line:Hide() end
    spare[#spare+1]=trail
    p.trail=nil
end
local function stream(p,x,y,dx,dy,scale,opacity,dt,u)
    local vx,vy=dx*R.w,dy*R.h
    local speed=max(1,(vx*vx+vy*vy)^.5)
    vx,vy=vx/speed,vy/speed
    if not p.trail then
        local trail=table.remove(spare)
        if not trail then
            trail={}
            for j=1,7 do
                local line=R.frame:CreateLine(nil,"ARTWORK",nil,1)
                line:SetColorTexture(.81,.928,1,1)
                trail[j]=line
            end
        end
        p.trail=trail;p.tx,p.ty=vx,vy
    end
    local gain=1-exp(-dt*5.5)
    p.tx=p.tx+(vx-p.tx)*gain;p.ty=p.ty+(vy-p.ty)*gain
    local len=p.width*scale*(.48+.65*sin(3.14159*u))*min(1.43,.57+speed/R.h)
    local width=max(.62,min(2.4,p.height*scale*.113))
    local bx,by=x*R.w,y*R.h
    local x0,y0=bx,by
    for j,line in ipairs(p.trail) do
        local q=j/7
        local curl=.048*sin(p.phase+5*q-6*p.age)*q
        local x1=bx-len*q*(vx+.68*q*(p.tx-vx)+vy*curl)
        local y1=by-len*q*(vy+.68*q*(p.ty-vy)-vx*curl)
        local taper=sin(3.14159*(j-.5)/7)
        line:SetStartPoint("BOTTOMLEFT",R.frame,x0,y0)
        line:SetEndPoint("BOTTOMLEFT",R.frame,x1,y1)
        line:SetThickness(width*(.52+.48*taper))
        line:SetAlpha(min(.59,opacity*taper*1.14))
        line:Show()
        x0,y0=x1,y1
    end
end
local function hide(p)
    if p.softShown then V.Depth.hideSoft(p) end
    if p.trail then releaseTrail(p) end
    if p.shown then p.tex:Hide();p.shown=false end
end
local function finish(p)
    if p.active then
        if p.kind=="cloud" then R.clouds=R.clouds-1
        elseif p.kind=="slip" then R.slips=R.slips-1 end
    end
    if R.crossing==p then R.crossing=nil end
    hide(p);p.active=false;p.depart=nil;p.enter=nil
end
-- Leave a few grains where the insect actually flashed. They share its
-- parallax, then drift down independently, even after the insect goes dark.
local function shed(p,x,y,width,opacity)
    p.nextGlint=R.clock+between(.12,.22)
    local pool=R.glints
    for i=1,min(R.reduced and 4 or 12,#pool+1) do
        local g=pool[i] or make(i,pool)
        if not g.active then
            if not g.life then
                g.tex:SetTexture(root.."Speck.tga");g.tex:SetBlendMode("ADD")
            end
            g.active,g.x,g.y,g.age,g.life=true,x,y,0,between(.64,1.13)
            g.depth=.16+.84*p.depth
            g.vx,g.fall=between(-.017,.017),between(.016,.043)
            g.shine=opacity*between(.61,.91)
            local size=width*between(.29,.46)
            g.tex:SetSize(size,size)
            g.tex:SetVertexColor(p.lime,between(.85,1),between(.10,.24))
            return
        end
    end
end
local function glints(s,dt)
    for _,g in ipairs(R.glints) do
        if g.active then
            g.age=g.age+dt
            local u=g.age/g.life
            if u>=1 or s.still or s.flyGlow==0 or R.visible>=R.capacity then
                g.active=false;hide(g)
            else
                local push=R.advance*g.depth
                local yaw=R.tracking and (R.lateral or 0) or R.driftX or R.yaw*s.motion
                g.x=g.x+dt*((g.vx+yaw*g.depth)*R.h/R.w+(g.x-.5)*push)
                g.y=g.y+dt*((g.y-.5)*push-g.fall*(.35+1.3*u)*s.fall)
                if R.spatial then g.px,g.py=g.x,g.y else g.px=nil end
                local edge=min(g.x,1-g.x,g.y,1-g.y)
                g.light=g.shine*smooth(u*6)*smooth((1-u)*1.25)
                g.padX,g.padY,g.fadeX,g.fadeY=0,0,26,26
                local a=g.light*smooth(edge*26)*(R.openCentre and 1 or R:visibility(s,g.x,g.y))
                if edge<=0 then
                    if not R.tracking then g.active=false end
                    hide(g)
                elseif a<.007 then hide(g)
                else
                    g.tex:SetPoint("CENTER",R.frame,"BOTTOMLEFT",g.x*R.w,g.y*R.h)
                    g.tex:SetAlpha(a)
                    if not g.shown then g.tex:Show();g.shown=true end
                    R.visible=R.visible+1
                end
            end
        end
    end
end
local recentX,recentY,head={},{},1
local function choose(s,weather,land)
    if weather then
        local roll=rand()
        if s.sky=="snow" then
            if roll<.15 then return "powder" elseif roll<.32 then return "crystal" end
        elseif s.sky=="sand" then
            if roll<.3 then return "grit" elseif roll<.37 then return "husk" end
        end
        return s.sky
    end
    if s.flight then
        if s.solo=="feathers" then return "feather" end
        if land then return s.airMix[1+floor(rand()*#s.airMix)] end
        if s.solo=="airflow" then return rand()<.64 and "slip" or "cloud" end
        if not V.db.disabled.feathers and R.clock>R.nextFeather and s.sky=="clear" and rand()<.06 then
            R.nextFeather=R.clock+between(21,67)
            return "feather"
        end
        if V.db.disabled.airflow or s.airflow==0 then return end
        return rand()<.26+.48*R.rush and "slip" or "cloud"
    end
    if not V.db.disabled.afterRain and R.afterRain and R.clock<R.afterRain and rand()<.28*(R.afterRain-R.clock)/22 then
        return "drip"
    end
    return s.mix[1+floor(rand()*#s.mix)]
end
-- Occasionally two or three births use one source. These stay within the
-- existing pool and expire quickly, even when the air becomes quiet.
local function source(s,key,prime)
    if not s.cavern or prime then return key end
    local q=R.pocket
    if q and (R.clock>q.untilTime or (q.kind=="spore" and V.db.lights==0)) then
        R.pocket=nil;q=nil
    end
    if q and q.left>0 and R.clock>=q.nextAt then
        q.joined=true;q.left=q.left-1;q.nextAt=R.clock+between(.065,.31)
        return q.kind,q
    end
    if key=="shale" or key=="seep" or key=="spore" then
        if key~="spore" and q then return V.viewport and key or "mote" end
        if not q and (key~="spore" or rand()<.52) then
            q={kind=key,left=key=="seep" and 1 or 1+floor(2*rand()),
                nextAt=R.clock+between(.08,.27),untilTime=R.clock+between(1.3,2.6),
                x=.5+(rand()<.5 and -1 or 1)*between(.16,.42),
                y=key=="spore" and between(.06,.35) or between(.88,.993)}
            R.pocket=q
            return key,q
        end
    end
    return key
end
-- A desert eddy shares a moving axis. A few new grains join at different
-- heights and phases, expanding as they rise. No extra textures or timers.
local function gusts(s)
    if not s.current or s.still or s.siteCount<=0 or (s.wind<=0 and not s.burst) or s.frequency<=0 then
        R.whirl=nil;R.nextWhirl=nil;return
    end
    if R.whirl and R.clock>=R.whirl.ends then R.whirl=nil end
    if not R.nextWhirl then R.nextWhirl=R.clock+between(7,19) end
    if R.clock>=R.nextWhirl and (s.burst or (not R.rest and R.energy>.25)) then
        local side=rand()<.5 and -1 or 1
        local span=between(4.5,7.4)
        local direction=R.wind<0 and -1 or 1
        R.whirl={kind=s.current,start=R.clock,ends=R.clock+span,side=side,x=.5+side*between(.24,.38),
            y=between(.045,.17),dx=direction*between(.016,.039)*min(1.4,s.wind),
            turn=side*between(3.6,6.1),height=between(.23,.48),width=between(.025,.051)}
        local w=R.whirl
        w.burst=s.burst
        if w.kind~="whirl" then
            w.band=between(.18,.79)
            w.bias=direction*between(.052,.13)*min(1.45,s.wind)
            w.loft=between(.055,.175)
        end
        R.nextWhirl=R.clock+span+between(11,39)/(.5+s.frequency)
        if w.burst then
            -- One loose source on either side, with a different elevation
            -- and shape each time. Reuse local slots and their normal fades.
            w.band=between(.26,.64)
            w.radius=between(.045,.13)
            w.loft=between(.015,.083)
            R.nextWhirl=R.clock+span+between(12,34)*(.72+s.quiet)/(.5+s.frequency)
        end
    end
end
-- Fine drizzle falls almost vertically. Large drops lean with the wind,
-- while powder is light enough to travel sideways in a blizzard.
local function windScale(p,force)
    if p.kind=="rain" then return (.14+.94*force)*(.8+.36*p.depth) end
    if p.kind=="snow" or p.kind=="powder" or p.kind=="crystal" then
        return (.25+.84*force)*(.72+.58*p.depth)
    end
    return 1
end
local function birth(p,s,weather,prime,site,land,extra)
    local v=s.variation
    local key=extra or site and site[1+floor(rand()*#site)] or choose(s,weather,land)
    if not key then p.waitUntil=R.clock+between(.42,1.28);return end
    p.eddy,p.gust=nil,nil
    p.eddyX,p.eddyY=0,0
    if site and R.whirl and R.whirl.ends-R.clock>1.3 and rand()<.54 then
        if R.whirl.kind=="whirl" then
            p.eddy=R.whirl
            key=rand()<.34 and "scud" or "sand"
        else
            p.gust=R.whirl
            local list=p.gust.burst
            if list then key=list[1+floor(rand()*#list)] end
        end
    end
    local pocket
    if s.cavern and not site and not p.band then key,pocket=source(s,key,prime) end
    if not weather and V.db.disabled[V.familyOf[key]] then p.waitUntil=R.clock+.42;return end
    p.enter=site and R.localArrival or not site and R.arrival
    -- Skip a crowded birth instead of substituting a shower of terrain particles.
    if key=="slip" then
        if R.slips>=s.slipLimit then p.waitUntil=R.clock+between(.22,.72);return end
        R.slips=R.slips+1
    elseif key=="cloud" then
        if R.clouds>=s.cloudLimit then p.waitUntil=R.clock+between(.38,1.3);return end
        R.clouds=R.clouds+1
    end
    local a=types[key]
    p.kind=key;p.a=a;p.wx=weather;p.active=true;p.retire=nil
    p.born=R.clock;R.spawned=R.spawned+1
    p.life=a.life*(1+between(-.31,.48)*(.52+v))
    p.age=prime and between(.08,.81)*p.life or 0
    if p.eddy then p.life=min(p.eddy.ends-R.clock,between(1.9,3.6));p.age=0 end
    p.depth=rand()^1.36
    if p.band then V.Depth.start(p,R,s) end
    p.flyBy=s.flight and (weather or land)
    p.precip=p.flyBy and (key=="rain" or key=="snow" or key=="powder" or key=="ice" or key=="crystal")
    if p.flyBy then
        -- Many distant specks, some mid-range shapes, a few close passes.
        local layer=rand()
        p.depth=layer<.5 and between(.07,.27) or layer<.89 and between(.36,.67) or between(.84,1)
    end
    p.speed=1+between(-.37,.52)*v
    local scale=(.68+.72*p.depth)*(1+between(-.46,.75)*s.spread)
    if s.pines and key=="needle" then
        scale=scale*(.86+.44/s.size)
    elseif key=="bracken" then
        scale=scale*(.80+.20/s.size)
    elseif s.grove and key=="palm" then
        -- Keep the divided silhouette legible at Wild's small particle size.
        scale=scale*(.94+.23/s.size)
    end
    if p.flyBy and not mist[key] then
        scale=scale*(.90+.28*p.depth+.40*p.depth^4)*(.70+.30/s.size)
    end
    p.size=scale;p.shine=between(.67,1)*(.68+.32*p.depth)
    p.approach=0;p.considered=false
    p.phase=rand()*6.283;p.twist=between(-2.2,2.2)*(.32+v)
    p.wobble=between(1.1,3.9)*(.54+v)
    p.slide=between(-.058,.058)*v
    p.fold=folds[key];p.spin=p.fold or spins[key]
    p.airborne=s.flight and not weather
    p.wake=not s.flight and not weather and R.wake and R.clock<R.wake
    p.fan=1
    if p.airborne then
        p.fan=between(.74,1.22)
        if key=="slip" then p.depth=between(.38,1)
        elseif key=="cloud" then p.depth=p.depth*.62
        elseif key~="feather" then p.life=min(3.2,p.life) end
        p.age=prime and between(.08,.57)*p.life or 0
    end
    if key=="feather" or key=="reed" or key=="seed" or key=="silk" or key=="rune" then p.twist=p.twist*.35 end
    p.fall=a.fall*p.speed*(.78+.48*p.depth)
    if p.flyBy then
        if p.precip then
            p.fall=(key=="rain" and (.96+.58*p.depth) or (.15+.255*p.depth))*(1+between(-.22,.27)*v)
            p.life=key=="rain" and 1.12/max(.7,p.fall*s.fall) or between(4.2,6.1)-1.5*p.depth
        elseif grains[key] or key=="ash" then
            p.fall=-between(.024,.085)*(.7+p.depth+R.surge)
        end
        p.age=prime and between(.04,.54)*p.life or 0
    end
    local slope=a.drift*R.wind
    if weather then
        slope=slope*windScale(p,R.force)
        if key=="rain" then
            -- Let slow showers reach the lower half as well. Keep the
            -- individual length variations in the four rain textures.
            p.life=min(1.65,1.12/max(.5,p.fall*s.fall*(.78+.44*R.force)))
            p.age=prime and between(.04,.77)*p.life or 0
            p.shine=p.shine*(.77+.28*R.force)
        end
    end
    p.vx=slope
    local side=rand()<(p.airborne and R.bank or .5) and -1 or 1
    -- The whole screen is available. The outer thirds carry more traffic.
    -- Give falling leaves and rising embers true starts at the frame edges.
    local vertical=p.fall*s.fall
    p.entry=not s.flight and not p.wake and key~="bracken" and not mist[key] and abs(vertical)>.028
        and not grains[key] and key~="spray" and key~="foam" and key~="tar" and rand()<.36
    if p.precip then p.entry=vertical>0 and rand()<(key=="rain" and .91 or .74) end
    local x,y
    for attempt=1,5 do
        -- Allow room for a passing particle to appear before it leaves the view.
        x=.5+side*(.493-.107*R.passing)*rand()^.76
        y=rand()
        if p.flyBy then
            x=.5+side*(.42-.16*p.depth)*rand()^.75
            if p.precip then y=p.entry and between(.98,1.025) or between(.32,.96)
            elseif grains[key] or key=="ash" or key=="char" or key=="ember" then y=between(.07,.61)
            else y=between(.12,.91) end
        elseif p.airborne then
            x=.5+side*.392*rand()^.78
            y=between(.1,.92)
        elseif p.wake then y=between(.07,.34)
        elseif p.entry then y=vertical>0 and between(.981,1.016) or between(-.013,.019)
        elseif key=="firefly" then y=between(.12,.72)
        elseif key=="bracken" then y=between(.085,.44)
        elseif key=="rain" or key=="drip" then y=between(.74,1.12)
        elseif key=="spray" or key=="foam" or key=="powder" then y=between(.08,.59)
        elseif key=="tar" or key=="gas" or key=="steam" then y=between(.025,.35)
        elseif key=="ember" or key=="bubble" or key=="spark" or key=="char" then y=between(.015,.6)
        elseif grains[key] or key=="husk" then y=weather and rand() or rand()^1.52
        elseif p.fall>.045 then y=between(.38,1.09) end
        local close=false
        for i=1,#recentX do
            if abs(x-recentX[i])+abs(y-recentY[i])<.115 then close=true;break end
        end
        if not close then break end
        side=-side
    end
    -- Replenish the upwind side as snow starts crossing the viewport.
    -- Keep these arrivals mixed with flakes from above at all intensities.
    local across=weather and s.sky=="snow" and not s.flight and not prime
        and rand()<min(.49,abs(slope)*1.32)
    if across then
        x=between(.008,.113);if slope<0 then x=1-x end
        y=between(.15,.98);p.entry=false
    elseif p.eddy then x=p.eddy.x;y=p.eddy.y;p.entry=false
    elseif key=="scud" or key=="loess" then
        y=between(.036,.235);p.vx=p.vx*1.35
        p.fan=between(.76,1.66);p.slide=p.slide*.52
    elseif pocket then
        x=pocket.x+between(-.023,.023)*R.h/R.w
        y=pocket.y+between(-.014,.014)
        p.entry=key~="spore"
    elseif key=="shale" or key=="seep" then
        y=between(.86,.99);p.entry=true
    elseif key=="draft" or key=="mistbank" then
        y=key=="draft" and between(.14,.81) or between(.025,.24)
        p.vx=p.vx+side*between(.026,.078)*s.wind
        p.slide=p.slide+side*between(.065,.164)*s.wind
    end
    recentX[head],recentY[head]=x,y
    head=head%5+1
    if key=="steam" then
        -- A vent releases several irregular curls from roughly the same
        -- point, then moves or subsides. Individual curls expand and shear.
        if not R.ventEnd or R.clock>=R.ventEnd then
            R.ventEnd=R.clock+between(.42,2.14)
            R.ventX=.5+side*between(.075,.433)
            R.ventY=between(.045,.31)
            R.lift=between(.54,1.34)
        end
        x=R.ventX+between(-.032,.032)
        y=R.ventY+between(-.034,.044)
        p.fall=p.fall*R.lift
        p.life=p.life*between(.69,1.45)
        p.age=prime and between(.04,.52)*p.life or 0
        p.tilt=between(-.39,.39)+(rand()<.5 and 0 or math.pi)
        p.shear=between(-.46,.46)
        p.fan=between(.5,1.72)
        p.shine=p.shine*between(.7,1.11)
    end
    local gust=p.gust
    if gust then
        local style=gust.kind
        p.entry=false
        p.life=min(gust.ends-R.clock,between(2.4,4.7),gust.burst and p.life or 10)
        p.age=0
        local radius=gust.radius or .125
        x=gust.x+between(-radius,radius)
        y=gust.band+between(-.09,.09)
        if key=="bracken" then
            y=between(.11,.38)
        elseif style=="fall" then
            y=between(.82,.99);p.fall=abs(p.fall)+.094
        elseif style=="vent" or style=="coil" then
            y=between(.055,.20);p.fall=-abs(p.fall)-(style=="vent" and .095 or .04)
            p.twist=p.twist*.42
        elseif style=="swarm" or style=="pulse" then
            p.wobble=p.wobble*(style=="swarm" and 2.6 or .66)
            p.fall=between(-.065,.024)
        elseif style=="canopy" then
            y=between(.74,.988);p.fall=abs(p.fall)+.066
            p.twist=p.twist*1.52
        elseif style=="flurry" then
            y=between(.49,.94);p.fall=abs(p.fall)+.105
        elseif style=="thermal" then
            y=between(.035,.18);p.fall=-abs(p.fall)-.067
        elseif style=="bank" then
            y=between(.11,.38);p.fall=-abs(p.fall)*.55
        elseif style=="surf" or style=="sweep" or style=="grass" then
            y=between(.055,.29);p.fall=abs(p.fall)*.4
        end
        slope=gust.bias
        p.vx=slope
    end
    p.moon=s.darnassus and key=="wisp"
    p.midge=s.darnassus and key=="wing"
    -- Darnassus rose leaves cross the viewport. Keep these in the existing
    -- blossom mix so local density, switches and the particle budget apply.
    p.through=not p.band and s.darnassus and key=="petal" and s.fall>0 and not p.wake
    local scarlet=p.through and p.depth>.65
    if p.moon then
        x=.5+side*between(.113,.447)
        y=between(.12,.67)
        p.fall=between(-.026,-.009)
        p.entry=false
    elseif p.midge then
        -- Brief hatches hover in twos and threes, then move to another bank.
        if not R.hatchEnd or R.clock>=R.hatchEnd or R.hatchLeft==0 then
            R.hatchX=.5+side*between(.15,.428)
            R.hatchY=between(.107,.365)
            R.hatchEnd=R.clock+between(1.7,3.8)
            R.hatchLeft=rand()<.43 and 2 or 3
        end
        R.hatchLeft=R.hatchLeft-1
        x=R.hatchX+between(-.034,.034);y=R.hatchY+between(-.041,.041)
        p.speed=between(.7,1.58);p.fall=between(-.022,.007)
        p.entry=false
    end
    p.origin,p.lane=x,y
    p.x=across and x or x+(p.age-.36*p.life)*slope*R.h/R.w
    p.y=y-p.age*p.fall*s.fall
    p.launch=0
    if p.wake then p.launch=between(.11,.24)
    elseif not s.flight and (key=="spray" or key=="foam") then p.launch=between(.045,.17)
    elseif not s.flight and (grains[key] or key=="husk") then p.launch=R.energy*between(.026,.12) end
    if key=="bracken" then
        -- Loose fronds catch the breeze under the canopy, crest and settle.
        p.launch=between(.07,.18)*min(1.45,s.wind)*(.52+R.energy)
    elseif gust then
        local power=gust.kind=="surf" and 1.4 or gust.kind=="sweep" and .35 or .83
        p.launch=gust.loft*power*between(.64,1.27)*min(1.5,s.fall)
    end
    local tex=p.tex
    if p.cell then tex:SetTexCoord(0,1,0,1);p.cell=nil end
    local path=choosePath(scarlet and "russet" or key,p.moon and moonlight or s.grove and key=="palm" and fronds or nil)
    if p.texture~=path or p.glow~=a.glow then
        tex:SetTexture(path);tex:SetBlendMode(a.glow and "ADD" or "BLEND");p.texture=path;p.glow=a.glow
    end
    local tone=between(.86,1)
    local tint=s.tints and s.tints[key]
    if tint then tex:SetVertexColor(tint[1]*tone,tint[2],tint[3]*tone)
    elseif s.grove and key=="palm" then
        if rand()<.24 then tex:SetVertexColor(.88*tone,.64*tone,.26)
        else tex:SetVertexColor(between(.34,.58),between(.57,.76),between(.17,.33)) end
    elseif s.pines and key=="needle" then
        if rand()<.21 then tex:SetVertexColor(.66,.46,.18)
        else tex:SetVertexColor(.19+.15*rand(),.37+.18*rand(),.21+.11*rand()) end
    elseif key=="bracken" then
        local gold=rand()
        tex:SetVertexColor(.28+.40*gold,.49+.18*tone,.17+.14*gold)
    elseif s.pineNight and key=="wisp" then
        tex:SetVertexColor(.49,.59,.93)
        p.shine=p.shine*.55
    elseif p.moon then tex:SetVertexColor(between(.44,.77),between(.68,.92),1)
    elseif p.midge then tex:SetVertexColor(.65,.56,.47)
    elseif scarlet then tex:SetVertexColor(between(.82,1),between(.19,.34),between(.16,.29))
    elseif key=="ember" then tex:SetVertexColor(1,between(.29,.77),between(.06,.23))
    elseif s.desert and s.night>.42 and (key=="sand" or key=="scud" or key=="loess" or key=="sundust" or key=="quartz") then
        tex:SetVertexColor(.71*tone,.72*tone,.83)
    elseif key=="spore" and s.cavern then
        tex:SetVertexColor(between(.44,.8),between(.82,1),between(.39,.8))
    elseif key=="firefly" then
        p.pulse=between(2.15,3.8)
        p.double=rand()<.37
        p.nextGlint=R.clock+between(.1,.45)
        p.lime=between(.74,1)
        tex:SetVertexColor(p.lime,1.18-.25*p.lime,between(.11,.24))
    elseif p.fold then tex:SetVertexColor(min(1,a.r*between(.78,1.19)),a.g*between(.76,1),a.b*between(.66,1))
    elseif key=="slip" or key=="cloud" then
        tex:SetVertexColor(.83,.93,1)
        p.shine=p.shine*(1-.29*s.night)
    else tex:SetVertexColor(a.r,a.g*tone,a.b*tone) end
    if p.through then
        -- Bring back occasional large foreground leaves even on Wild. Taper
        -- the bonus at high settings while keeping the size slider monotone.
        scale=scale+smooth((p.depth-.52)/.38)*s.spread*2.1/(.3+s.size)
        p.fall=between(.083,.121)*(.94+.26*p.depth)
        p.x=.5+side*between(.24,.36)
        p.y=prime and between(.13,.88) or 1.02+.5*a.height*scale*R.scale/R.h
        p.origin,p.lane=p.x,p.y
        p.entry=true
    end
    p.width=a.width*scale;p.height=a.height*scale
    if key=="rain" then p.height=p.height*(.66+.48*R.force+.14*p.depth)
    elseif p.moon then p.width=43*scale;p.height=p.width
    elseif p.midge then p.width=p.width*.69;p.height=p.height*.68
    elseif key=="slip" then p.width=p.width*between(.42,1.52)*(.67+.52*R.cruise);p.height=p.height*between(.7,1.8)
    elseif mist[key] then p.width=p.width*between(.62,1.43);p.height=p.height*between(.7,1.36) end
    p.lastScale=nil
    if tex.SetRotation then tex:SetRotation(p.spin and p.phase or 0) end
end
-- Screen-height units keep the character-sized oval stable on ultrawide
-- displays. Fade continuously at its boundary. Admit one soft pass at a
-- time, with an irregular break before another particle can cross.
function R:visibility(s,x,y,p,scale)
    local pad=p and mist[p.kind] and min(.17,p.width*scale*.44/self.h) or 0
    local a=(x-.5)*self.w/self.h/(.187+.138*s.guard+pad)
    local b=(y-.46)/(.207+.092*s.guard+pad*.65)
    local d=a*a+b*b
    if d>=2.25 then
        if p and self.crossing==p then self.crossing=nil end
        return 1
    end
    local soft=smooth((d-1)/1.25)
    if not p or pad>0 or s.guard>=1 then return soft end
    if not p.considered and d<1.86 then
        p.considered=true
        if not self.crossing and not p.retire and self.clock>=(self.nextPass or 0)
            and max(p.width,p.height)*scale<self.h*.037 then
            self.crossing=p
            self.nextPass=self.clock+between(8,16)*(1+s.guard*1.65)
        end
    end
    if self.crossing==p then
        return soft+(1-soft)*.18*(1-s.guard)*smooth((2.25-d)/.63)
    end
    return soft
end
local function drift(p,s,dt)
    local band=p.band
    local a=p.a
    p.age=p.age+dt
    local u=p.age/p.life
    if (u>=1 and not p.through) or (p.retire and p.retire<=0) then finish(p);return false end
    local eddy=sin(p.phase+p.age*p.wobble)
    local old=p.depart
    local target=a.drift*((old and old.wind or R.wind)+p.slide)*p.speed
    if p.wx then
        target=target*windScale(p,old and old.force or R.force)
    elseif p.gust then
        local gust=p.gust
        local sway=sin((R.clock-gust.start)*2.1+p.depth*.9)
        local gain=gust.kind=="flurry" and 1.4 or gust.kind=="bank" and .42 or 1
        target=target*.57+gust.bias*gain*(1+.35*sway)*min(1,s.wind*2)
    end
    p.vx=p.vx+(target-p.vx)*min(1,dt/a.drag)
    local depth=.16+.84*p.depth
    local close=band and band.order==1
    local pass
    if band then
        if close then
            pass=sin(3.14159*u)
            depth=1+R.depthGain*(.92+1.44*p.distance+.5*pass)
        else depth=.05+.115*p.distance+.32*(1-R.depthGain)^2 end
        p.parallax=depth
    end
    local advance=R.advance*depth
    if close then advance=max(-.9,min(1.14,advance)) end
    if p.flyBy then
        advance=advance+(.025+R.cruise*(.16+.54*p.depth^2)*max(1,s.speedGain))*depth*p.fan
    elseif p.airborne then
        advance=advance+(.075+.32*R.cruise*max(1,s.speedGain))*depth*p.fan
        if p.kind=="cloud" then advance=advance*.48 end
    elseif not s.flight and not p.wx and R.travel>.001 then
        -- Only signed motion can undo growth. Never shrink below birth size.
        local growth=p.approach+dt*(R.signedTravel or R.travel)*depth*.51
        p.approach=growth<0 and 0 or min(.32,growth)
    end
    local spatial=R.tracking and V.Depth.scenery(p)
    local yaw=spatial and (R.lateral or 0) or R.driftX or R.yaw*s.motion
    local vx=band and p.vx*band.drift or p.vx
    local dx=(vx+yaw*depth)*R.h/R.w+(p.x-.5)*advance
    local outward=(p.y-.5-(p.airborne and R.pitch or 0))*advance
    -- A fast rider can push edge arrivals right out of view. Let them
    -- enter first, then blend back into the regular travel response.
    if p.entry then outward=outward*smooth(min(p.y,1-p.y)*5) end
    local gravity=p.fall*(old and old.fall or s.fall)
    if band then gravity=gravity*band.drift end
    if p.kind=="rain" then gravity=gravity*(.78+.44*(old and old.force or R.force)) end
    if p.precip and gravity>0 then outward=min(outward,gravity*.40) end
    if p.kind=="shale" or p.kind=="seep" then gravity=gravity*(.56+1.23*u) end
    local dy=-gravity+outward
    if p.through then
        -- A gust can bend the path, but riding should never blow a leaf
        -- back up into the canopy or strand it above the character.
        dx=.28*dx+1.4*(p.origin-p.x)
        dy=-gravity+max(-.65*gravity,min(.36*gravity,outward))
    end
    p.x=p.x+dx*dt
    p.y=p.y+dy*dt
    local spill=spatial and .24 or .09
    if not p.through and (p.x< -spill or p.x>1+spill or p.y<(spatial and -.36 or -.12) or p.y>(spatial and 1.42 or 1.24)) then finish(p);return false end
    local bend=a.curl*(.28+s.variation)
    if band then bend=bend*band.drift end
    local x=p.x+eddy*bend*R.h/R.w
    local y=p.y+.53*bend*cos(p.phase+p.age*.93)+p.launch*4*u*(1-u)
    local scale=(old and old.scale or R.scale)*(1+p.approach)
    if band then
        scale=scale*band.size
        if close then
            scale=scale*(1+(.25*pass-.14)*R.depthGain)
            local cap=p.kind=="rain" and .073 or p.spin and .088 or .054
            scale=min(scale,R.h*cap/max(p.width,p.height))
        end
    end
    -- Thin wind trails shrink twice over in area on small-particle presets.
    -- Lift the width and contrast in gusts without adding more trails.
    local trail=p.kind=="slip" or p.kind=="cloud"
    if trail then
        scale=scale*(1+.07*min(1,s.airflow)+.11*max(0,1-s.size)+.04*R.rush*depth)
    end
    if s.desert and (grains[p.kind] or p.kind=="sundust" or p.kind=="scud" or p.kind=="loess") then
        scale=scale*(1.12+.32*R.passing)
    end
    if p.moon then
        x=x+.034*sin(1.71*p.age+p.phase)*R.h/R.w
        y=y+.018*sin(p.phase+p.age*1.14)+.008*eddy
        scale=scale*(.67+.33/s.size)
    elseif p.midge then
        local beat=p.age*p.speed
        x=x+.013*sin(9*beat+p.phase)*R.h/R.w
        y=y+.008*sin(12*beat)+.007*cos(6.6*beat+p.phase)
    end
    if p.eddy then
        local e=p.eddy
        local age=R.clock-e.start
        local angle=p.phase+age*e.turn
        local rise=u*e.height*p.speed*min(1.5,s.fall)
        local axis=e.x+(age*e.dx+.024*sin(age+rise*7))*R.h/R.w
        x=axis+cos(angle)*e.width*(.27+u)*R.h/R.w+(p.x-e.x)*.13+p.eddyX
        y=e.y+rise+.009*sin(angle)+p.eddyY
        scale=scale*(.78+.22*sin(angle))
    elseif p.kind=="scud" or p.kind=="loess" then
        y=y+.038*R.energy*sin(3.14*u)
        scale=scale*(.84+.16/s.size)*p.fan
    end
    if s.cavern then scale=scale*(.69+.31/s.size) end
    if p.kind=="spirit" or p.kind=="incense" then
        x=x+.014*sin(p.phase+p.age*1.27)*R.h/R.w
        scale=scale*(.86+.14/s.size)
    elseif p.kind=="firefly" then
        local beat=p.age*p.speed
        x=x+.011*sin(beat*1.61+p.phase)*R.h/R.w
        y=y+.014*sin(beat*1.84+p.phase)+.005*cos(beat*3.47)
        scale=scale*(.73+.27/s.size)
    elseif p.kind=="steam" then
        scale=scale*s.steam*(.57+.43/s.size)
        x=x+(.009*sin(p.phase+u*5)+p.shear*.058*u*u)*R.h/R.w
    end
    if p.through then
        local radius=.5*max(p.width,p.height)*scale
        if y*R.h < -radius then finish(p);return false end
        -- Keep the drift in a soft corridor on either side of the player.
        local sway=x-p.origin
        x=p.origin+sway/(1+abs(sway)/.055)
    end
    if R.spatial then p.px,p.py,p.spatialScale=x,y,scale else p.px=nil end
    local opening=R.openCentre and 1 or R:visibility(s,x,y,p,scale)
    local edgeX,edgeY=min(x,1-x),min(y,1-y)
    local edge
    if R.spatial then p.padX,p.padY,p.fadeX,p.fadeY=0,0,22,14 end
    if p.through then
        edge=spatial and (y>1.24 and 0 or smooth(edgeX*22)) or 1
    elseif p.fold then
        -- Every leaf silhouette fits inside the texture's inscribed circle.
        -- Reserve its full unfolded radius so tumbling never pulses the fade.
        local radius=.5*max(p.width,p.height)*scale
        -- Allow fast passes a little more time to clear the frame.
        if R.spatial then
            p.padX,p.padY=radius/R.w,radius/R.h
            p.fadeX,p.fadeY=1/max(1/22,.24*abs(dx)),1/max(1/14,.24*abs(dy))
        end
        edge=smooth((edgeY-radius/R.h)/max(1/14,.24*abs(dy)))*
             smooth((edgeX-radius/R.w)/max(1/22,.24*abs(dx)))
    else
        edge=smooth(edgeY*14)*smooth(edgeX*22)
    end
    local fast=p.flyBy or p.kind=="rain" or p.kind=="drip" or p.kind=="seep" or p.kind=="slip"
    local visibility=p.through and 1 or smooth(u*(fast and 11 or 4.7+12*R.passing*depth))*smooth((1-u)*(fast and 8 or 3.8))
    if close then
        -- Short close passes need a quick entrance. Let the last quarter fade.
        visibility=smooth(u*(fast and 11 or 7))*smooth((1-u)*4.5)
        local centre=((x-.5)*R.w/R.h)^2+(y-.46)^2
        visibility=visibility*(.22+.78*smooth(centre/.036))
    end
    if p.enter then
        local u=(R.clock-p.enter.start)/p.enter.span
        if u<1 then visibility=visibility*smooth(u) else p.enter=nil end
    end
    if p.retire then
        visibility=visibility*smooth(p.retire/p.exitTime)
        p.retire=p.retire-dt
    end
    local flicker=a.glow and (.8+.2*sin(p.phase+p.age*p.wobble*.89)) or 1
    if p.kind=="scud" or p.kind=="loess" then
        flicker=.54+.5*R.energy
    end
    if p.kind=="arc" then
        flicker=.22+.78*abs(sin(p.phase+u*5.7))^3
    elseif p.kind=="spirit" or p.kind=="silk" or p.kind=="rune" then
        flicker=.46+.53*abs(sin(p.phase+p.age*1.26))
    elseif p.moon then
        flicker=.8+.14*sin(2.07*p.age+p.phase)+.06*eddy
    elseif p.kind=="mica" then
        flicker=.14+.86*abs(cos(p.phase+u*3.14))^6
    elseif p.kind=="spore" and s.cavern then
        flicker=.54+.46*sin(p.phase+p.age*p.wobble*.51)^2
    elseif p.kind=="firefly" then
        -- No shared beat. Some flashes have a fainter, shorter reply.
        local t=(p.phase+(p.age+.13*sin(p.age*1.79+p.phase))/p.pulse)%1
        flicker=smooth(1-abs(t-.30)/.30)
        if p.double then flicker=flicker+.74*smooth(1-abs(t-.76)/.16) end
        scale=scale*(.82+.57*flicker)*(.79+.21*s.flyGlow)
        flicker=(.012+.988*flicker)*1.24*s.flyGlow
    end
    local opacity
    if R.spatial then
        opacity=visibility*p.shine*a.opacity*(old and old.amp or s.amp)*flicker*(spatial and 1 or 1-.39*R.turn*p.depth)
    else
        opacity=visibility*opening*edge*p.shine*a.opacity*(old and old.amp or s.amp)*flicker*(1-.39*R.turn*p.depth)
    end
    if band then opacity=opacity*band.opacity end
    if trail then opacity=opacity*s.airflow*(1.10+.12*R.rush) end
    if p.kind=="cloud" then opacity=opacity*(.97+.39*sin(p.phase+u*3.1)) end
    if s.dungeon then opacity=opacity*R.combatAlpha end
    if R.spatial then
        p.light=opacity
        opacity=min(1,opacity*opening*edge,opening)
    else
        p.light=nil
        opacity=min(1,opacity,opening)
    end
    if opacity<.007 then hide(p);return false end
    local tex=p.tex
    if p.kind=="slip" and R.frame.CreateLine then
        stream(p,x,y,dx,dy,scale,opacity,dt,u)
        p.shown=true
        return true
    elseif p.kind=="cloud" or p.kind=="feather" or p.moon then
        V.animateCell(p,u)
    end
    if p.lastScale~=scale or p.fold or mist[p.kind] or p.kind=="tar" or p.kind=="wing" then
        local w,h=p.width*scale,p.height*scale
        if p.moon then
            -- Taper large Darnassus halos after travel and size variation.
            -- Keep the original motion, centre checks and small glints.
            local limit=22*min(1.7,max(.65,R.h/850))
            w=limit*(1-exp(-.94*w/limit))
            h=w
        elseif p.kind=="firefly" then
            local limit=36*min(1.7,max(.65,R.h/850))
            w=limit*(1-exp(-1.32*w/limit));h=w
            if opacity>.22 and flicker>.53 and not p.retire and not s.group and R.clock>=p.nextGlint then
                shed(p,x,y,w,opacity)
            end
        elseif p.fold then
            w=w*(.33+.67*abs(cos(p.phase+s.spin*(p.age*(.56+.52*p.wobble)+.38*eddy))))
        elseif p.kind=="steam" then
            w=w*(.52+p.fan*u+.087*eddy)
            h=h*(.55+(1.84-p.fan*.51)*u-.074*eddy)
        elseif mist[p.kind] then
            w=w*(.66+.76*u);h=h*(.8+.41*u)
        elseif p.kind=="wing" then w=w*(.65+.35*sin(p.phase+p.age*24))
        elseif p.kind=="tar" then w=w*(.46+.76*u);h=h*(.6+.5*u) end
        tex:SetSize(w,h)
        if close then p.drawW,p.drawH=w,h end
        p.lastScale=scale
    end
    if tex.SetRotation and p.kind~="cloud" and p.kind~="feather" then
        if p.spin then
            local angle=p.phase+s.spin*(p.age*p.twist+.29*eddy)
            if close then p.angle=angle end
            tex:SetRotation(angle)
        elseif p.kind=="rain" or p.kind=="drip" or p.kind=="seep" then
            tex:SetRotation(math.atan(dx*R.w/R.h/max(.05,-dy)))
        elseif p.kind=="slip" or p.kind=="spark" then
            local direction=math.atan(dy*R.h/(max(.001,abs(dx))*R.w))*(dx<0 and -1 or 1)
            tex:SetRotation(direction)
        elseif p.kind=="steam" then
            tex:SetRotation(p.tilt+p.shear*u+.13*eddy)
        elseif mist[p.kind] then
            tex:SetRotation(.16*eddy+p.slide)
        elseif p.kind=="scud" then tex:SetRotation(.08*eddy+p.slide)
        elseif grains[p.kind] then
            tex:SetRotation(.12*eddy+p.slide)
        end
    end
    tex:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x*R.w,y*R.h)
    if close then opacity=V.Depth.soften(p,R,x*R.w,y*R.h,opacity) end
    tex:SetAlpha(opacity)
    if not p.shown then tex:Show();p.shown=true end
    return true
end
-- Let existing leaves finish through a lull. Explicit settings and scene
-- changes still retire them, including when fall speed is turned off.
local function continuing(p,s,budget)
    return p.through and s.darnassus and s.fall>0 and budget>0 and not s.still
end
-- Reserve local slots separately so a changing plume never recycles a live leaf.
local function localDetails(s,dt,amount)
    local target=0
    if not s.still and s.siteCount>0 then
        if not R.nextWave or R.clock>=R.nextWave then
            R.nextWave=R.clock+between(1.7,6.8)
            R.wave=between(.43,1.36)
        end
        R.flow=(R.flow or 1)+(R.wave-(R.flow or 1))*min(1,dt*.91)
        local lift=R.whirl and 1.65 or 1
        if s.pines and s.sky=="snow" and s.wind>0 and not V.db.disabled.gusts then
            lift=lift+.44*R.force*max(0,2*R.energy-1)*min(1,s.frequency*2)
        end
        target=min(R.reduced and 16 or s.limit.localCap,math.ceil(s.siteCount*R.flow*lift*amount))
    end
    local count=0
    for i=1,max(target,#R.localPool) do
        local p=R.localPool[i] or make(i,R.localPool)
        if p.active and i>target and not p.retire and not continuing(p,s,s.siteCount) then
            p.exitTime=between(.46,1.36);p.retire=p.exitTime
        end
        if not p.active and i<=target and (not p.waitUntil or R.clock>=p.waitUntil) then
            birth(p,s,false,not R.primed,s.site)
        end
        if p.active then
            if drift(p,s,dt) then count=count+1 end
            if not p.active then p.waitUntil=R.clock+between(.06,1.3) end
        end
    end
    return count
end
if V.Depth then V.Depth.attach(make,birth,drift,finish,hide) end
local function particles(s,dt)
    local flow=.75+.63*R.energy
    if R.rest and R.energy<.13 then flow=s.calm and 0 or .24 end
    if s.flight then
        flow=flow*(.57+.67*R.rush)*(.65+.45*R.cruise)
    elseif R.wake and R.clock<R.wake then
        flow=max(flow,1.27)
    end
    -- Heavy enriches outdoor scenery. Preserve the existing indoor,
    -- dungeon and flight trail mixes, including their separate controls.
    local amount=s.limit.ambient
    if s.covered or s.group or R.reduced then amount=min(1,amount) end
    local normal=s.normal*flow*(s.flight and min(1,amount) or amount)
    local storm=R.showers*(1+(.22+.39*R.force)*(R.energy-.55))
    local land=0
    if s.flight and (not s.solo or s.solo=="airland") then
        normal=normal*(.38+.40*R.rush)
        land=floor(s.airCount*amount*(.65+.15*R.energy+.92*R.surge)+.5)
        storm=storm*(.90+.42*R.surge)
    end
    gusts(s)
    local localCount=localDetails(s,dt,amount)
    local available=R.capacity-localCount
    if (s.flight or R.reduced or s.limit.peak>0) and normal+land+storm>available then
        -- Keep some habitat even in a heavy storm or during a slowdown.
        local ratio=available/(normal+land+storm)
        normal,storm,land=normal*ratio,storm*ratio,floor(land*ratio+.5)
    end
    local total=s.still and 0 or min(available,floor(normal+storm+.5)+land)
    local wet=min(total,floor(storm+.5))
    -- Reserve scenery before wind so short gusts never evict falling snow.
    local landEnd=wet+land
    local count=0
    for i=1,max(total,#R.pool) do
        local p=R.pool[i] or make(i,R.pool)
        local weather=i<=wet
        if p.active and (p.wx~=weather or (i>total and not continuing(p,s,s.normal))) and not p.retire then
            p.exitTime=between(.32,.68);p.retire=p.exitTime
        end
        if not p.active and i<=total then
            if not p.waitUntil or R.clock>=p.waitUntil then
                p.waitUntil=nil
                birth(p,s,weather,not R.primed,nil,i>wet and i<=landEnd)
            end
        end
        if p.active then
            if drift(p,s,dt) then
                if count+localCount>=R.capacity then hide(p) else count=count+1 end
            end
            if not p.active then
                p.waitUntil=R.clock+((p.wx or p.retire) and between(0,.1) or rand()^2*(.22+2*s.quiet)*(1-.68*R.passing))
            end
        end
    end
    R.visible=count+localCount
    glints(s,dt)
    if R.depthMode then V.Depth.draw(R,s,dt,total,wet) end
    R.primed=true
end
-- On a landscape change, free the first few slots for the arriving scene.
-- Both populations share the existing hard limit. Carry over the old wind
-- and scale so a leaf can finish drifting as the first cave dust appears.
local function outgoing()
    return {scale=R.scale,wind=R.wind,force=R.force,amp=R.scene.amp,fall=R.scene.fall}
end
local function handover(pool,limit,seconds)
    local n,previous=0,outgoing()
    for _,p in ipairs(pool) do
        if p.active and not p.retire then
            n=n+1
            p.exitTime=seconds*between(.56,1.26);p.retire=p.exitTime
            p.depart=previous
        elseif p.active and seconds<1 and p.retire>1.2 then
            -- A pass name often changes immediately before the portal.
            -- Shorten that earlier fade without jumping back to full alpha.
            p.exitTime=p.exitTime*1.2/p.retire;p.retire=1.2
        end
        p.waitUntil=nil
    end
    local j=math.min(limit,math.max(#pool,n+math.ceil(n*.4)))
    for i=1,math.min(#pool,math.ceil(n*.4)) do
        while j>i and pool[j] and pool[j].active do j=j-1 end
        if j<=i then break end
        if pool[i].active then
            while #pool<j do make(#pool+1,pool) end
            pool[i],pool[j]=pool[j],pool[i]
            j=j-1
        end
    end
end
function R:set(s)
    if not self.frame then setup() end
    local old=self.scene
    if old and old.darnassus and (s.fall==0 or V.db.foliage==0) then
        for _,list in ipairs({self.pool,self.localPool}) do
            for _,p in ipairs(list) do
                if p.active and p.through and not p.retire then p.exitTime=1;p.retire=1 end
            end
        end
    end
    if s.flight and (not old or not old.flight) then
        self.rush=0;self.pitch=0;self.nextPatch=self.clock;self.nextFeather=self.clock+between(7,28)
        self.wake=nil
    end
    if s.flight and (not old or not old.flight or old.trace~=s.trace) then
        self.surge,self.surgeEnd,self.nextSurge=0,0,self.clock+between(2,6)
    end
    if s.flight and old and old.flight and (old.trace~=s.trace or s.airCount==0 or s.airflow==0) then
        for _,p in ipairs(self.pool) do
            local clearLand=p.flyBy and not p.wx and (s.airCount==0 or old.trace~=s.trace)
            local clearWind=s.airflow==0 and (p.kind=="slip" or p.kind=="cloud")
            if p.active and not p.retire and (clearLand or clearWind) then
                p.exitTime=between(.72,1.65);p.retire=p.exitTime
            end
        end
    end
    local roomChanged=old and s.dungeon and (s.mark~=old.mark or s.accent~=old.accent)
    if not old or old.key~=s.key or old.map~=s.map or old.current~=s.current or roomChanged then
        self.whirl,self.nextWhirl=nil,nil
        self.afterRain=nil
        if old and old.base~=s.base then
            self.wake=nil
            if self.rest then self.rest=false;self.timer=0;self.primed=false end
            if not V.db.disabled.wake and not old.demo and not s.demo and not s.covered and
                ((old.flight and not s.flight) or (old.key=="under" and s.key=="surface")) then
                self.wake=self.clock+between(1.35,2.4)
            end
        end
    elseif old.sky=="rain" and s.liveRain and not old.demo and not s.demo and
        (s.key=="forest" or s.key=="jungle" or s.key=="glade" or s.key=="pine") then
        self.afterRain=self.clock+22
    end
    if not s.liveRain or s.thermal or V.db.disabled.afterRain then self.afterRain=nil end
    if s.thermal and old and not old.thermal then
        for _,p in ipairs(self.pool) do
            if p.active and (p.kind=="drip" or p.kind=="spray" or p.kind=="foam") then
                p.exitTime=.32;p.retire=.32
            end
        end
    end
    if V.db.disabled.wake then self.wake=nil end
    if next(V.db.disabled) then
        for _,list in ipairs({self.pool,self.localPool}) do
            for _,p in ipairs(list) do
                local k=p.kind
                local group=(k=="slip" or k=="cloud") and "airflow" or
                    (k=="feather" and p.airborne) and "feathers" or p.airborne and "airland" or V.familyOf[k]
                if p.active and not p.retire and not p.wx and
                    (V.db.disabled[group] or V.db.disabled[V.familyOf[k]]) then
                    p.retire=.56;p.exitTime=.56
                end
            end
        end
    end
    -- Ratchet, the Merchant Coast and open water all use the coast key.
    local groveChanged=old and old.grove~=s.grove
    local sameTunnel=old and s.key=="tunnel" and old.key=="tunnel"
    local changed=old and not sameTunnel and (groveChanged or roomChanged or s.key~=old.key or s.map~=old.map or s.covered~=old.covered or s.region~=old.region)
    local cross=changed and not (s.demo or old.demo or s.still or old.still or s.flight or old.flight
        or s.key=="under" or old.key=="under" or s.key=="surface" or old.key=="surface")
    local duration=cross and (s.key=="tunnel" and .95 or s.covered~=old.covered and 3.65 or 2.85)
    if changed then
        self.nextWave,self.flow,self.ventEnd=nil,nil,nil
        self.whirl,self.nextWhirl=nil,nil
        self.localArrival=duration and {start=self.clock,span=duration*.79} or nil
        if duration then handover(self.localPool,s.limit.localCap,duration)
        else
            for _,p in ipairs(self.localPool) do
                if p.active and not p.retire then
                    p.exitTime=(s.covered or s.still) and .34 or between(1.15,2.85)
                    p.retire=p.exitTime
                end
                p.waitUntil=nil
            end
        end
    end
    local sameDungeon=old and s.dungeon and old.dungeon and s.region==old.region
    local landscape=old and not sameTunnel and (groveChanged or s.base~=old.base or s.covered~=old.covered or (s.map~=old.map and not s.flight and not sameDungeon)
        or (s.dungeon or old.dungeon) and (not sameDungeon or s.profile~=old.profile or (s.accent==nil)~=(old.accent==nil)))
    if duration and landscape then
        self.arrival={start=self.clock,span=duration*.79}
        handover(self.pool,self.capacity,duration)
    elseif old and (landscape or s.sky~=old.sky) then
        self.arrival=nil
        local previous=outgoing()
        for _,p in ipairs(self.pool) do
            if p.active and (landscape or p.wx) then
                -- Drops already in view finish at their old angle and speed.
                if p.wx and not p.depart then p.depart=previous end
                p.exitTime=s.still and .34 or between(.45,1.4)
                p.retire=p.exitTime
            end
            p.waitUntil=nil
        end
    end
    if not s.cavern or s.normal==0 or not old or old.key~=s.key or old.map~=s.map then self.pocket=nil end
    if not old or old.sky~=s.sky then self.force,self.showers=0,0 end
    self.scene=s
    resize(max(1,self.frame:GetWidth()),max(1,self.frame:GetHeight()))
    self.frame:Show()
end
function R:clear()
    if V.Depth then V.Depth.clear(self) end
    if not self.scene then return end
    self.frame:Hide()
    for _,p in ipairs(self.pool) do finish(p);p.waitUntil=nil end
    for _,p in ipairs(self.localPool) do finish(p);p.waitUntil=nil end
    for _,g in ipairs(self.glints) do g.active=false;hide(g) end
    self.nextWave,self.flow,self.ventEnd=nil,nil,nil
    V.effects:clear()
    self.crossing,self.nextPass,self.openCentre=nil,nil,nil
    self.whirl,self.nextWhirl=nil,nil
    self.pocket=nil;self.hatchEnd=nil
    self.arrival,self.localArrival=nil,nil
    self.primed=false;self.visible=0;self.scene=nil;self.facing=nil
    self.lastFacing,self.tracking,self.lensAt,self.spatial=nil,nil,nil,nil
    self.stickMode,self.stickHeld=nil,nil
    self.speed,self.targetSpeed,self.pan,self.yaw,self.push,self.zoomFlow,self.sampleTime=0,0,0,0,0,0,0
    self.zoom,self.wake,self.afterRain=nil,nil,nil
    self.force,self.showers=0,0
    self.measured,self.simulated,self.travel,self.passing=nil,false,0,0
end
function R:tick(dt)
    local s=self.scene
    if not s then return end
    -- Slow sustained frames reduce the population limit, with hysteresis.
    self.pressure=min(4,max(0,self.pressure+(dt>.029 and min(dt,.12) or -dt*.54)))
    if self.pressure>2.7 then self.reduced=true elseif self.pressure<.7 then self.reduced=false end
    self.capacity=self.reduced and s.limit.low or s.limit.cap
    -- Frost follows the display each frame, even between particle updates.
    local w,h=self.frame:GetWidth(),self.frame:GetHeight()
    if w<1 or h<1 then return end
    if w~=self.w or h~=self.h then resize(w,h) end
    local turned=V.Depth and not V.viewport and (V.db.spatialMode or self.spatial)
        and V.Depth.turn(self,s,dt)
    V.effects:iceTick(self,s,min(dt,.12))
    self.elapsed=self.elapsed+dt
    if self.elapsed<1/45 then
        if turned then V.Depth.redraw(self,smooth) end
        return
    end
    dt=min(.12,self.elapsed);self.elapsed=0;self.clock=self.clock+dt
    if self.arrival and self.clock>self.arrival.start+self.arrival.span then self.arrival=nil end
    if s.dungeon then
        local target=V.db.soften and not s.demo and InCombatLockdown() and .55 or 1
        local current=self.combatAlpha or 1
        self.combatAlpha=current+(target-current)*(1-exp(-dt*1.6))
    else self.combatAlpha=1 end
    if self.localArrival and self.clock>self.localArrival.start+self.localArrival.span then self.localArrival=nil end
    air(s,dt)
    if V.Depth then V.Depth.update(self,s,dt) end
    -- Frost and other screen effects always use their own centre mask.
    if self.spatial then self.openCentre=not V.db.spatialCentre
    else self.openCentre=V.db.classicCentre==false end
    if self.openCentre then self.crossing=nil end
    particles(s,dt)
    V.effects:tick(self,s,dt)
end
end
addon.newRenderer(addon)
