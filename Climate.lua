local _,V=...
local min,max=math.min,math.max
-- Repeating an entry weights its chance. Parse at load, never per particle.
local function mix(s)
    local result={}
    for k in s:gmatch("%S+") do result[#result+1]=k end
    return result
end
local function profile(label,count,sun,moon)
    local base=mix(sun)
    return {label,count=count,day=base,night=moon and mix(moon) or base}
end
V.profile=profile
V.profiles={
 scrub=profile("Desert scrub",21,"thorn straw husk grit sand","thorn grit wing sand"),
 saltflat=profile("Salt flats",23,"salt quartz scud salt sundust","salt quartz wing sundust"),
 neutral=profile("Open air",7,"dust"),
 forest=profile("Orchard light",20,"oak pollen birch seed pollen petal","oak birch seed firefly"),
 grass=profile("Open meadow",21,"seed pollen chaff seed petal","seed seed chaff firefly"),
 field=profile("Harvest fields",21,"chaff husk seed chaff dust"),
 pine=profile("High forest",18,"needle needle seed heath bracken","needle needle birch bracken samara"),
 glade=profile("Moonlit grove",19,"petal birch pollen petal seed","petal willow wisp wisp"),
 autumn=profile("Autumn woods",17,"copper maple maple husk seed"),
 jungle=profile("Rainforest",19,"leaf fern palm leaf pollen drip","leaf fern palm firefly drip"),
 gloam=profile("Night woods",14,"wither oak dust","wither dust wisp"),
 wither=profile("Withered woodland",16,"wither husk dust wither"),
 blight=profile("Dead harvest",17,"chaff wither spore husk"),
 spore=profile("Fungal air",18,"spore spore wither dust wing"),
 ridge=profile("High ridge",18,"grit needle chaff grit"),
 snow=profile("Loose powder",24,"powder powder ice powder crystal"),
 sand=profile("Sunlit dunes",25,"sand sand grit husk sand quartz sand"),
 red=profile("Red earth",24,"red red grit husk red"),
 grit=profile("Dry highlands",21,"grit chaff husk grit dust"),
 barren=profile("Dry waste",17,"dust wither grit husk"),
 stone=profile("Stone pass",14,"dust grit flint dust"),
 swamp=profile("Deep marsh",21,"reed willow spore wing seed","reed spore firefly firefly willow"),
 marsh=profile("Marsh reeds",18,"reed reed willow wing pollen","reed reed willow firefly"),
 river=profile("Riverbank",18,"willow reed willow seed spray","willow reed reed firefly"),
 coast=profile("Salt spray",19,"spray spray foam spray foam"),
 island=profile("Island breeze",20,"palm spray foam seed palm"),
 ash=profile("Drifting soot",24,"ash char ash ember"),
 fel=profile("Fel ash",23,"ash char ash cinderleaf ash ember char ash spark",
     "ash char cinderleaf ash ember ash spark char spark ash"),
 cinder=profile("Hot cinders",26,"ember ember ash ember char"),
 forge=profile("Forge sparks",16,"spark ember spark char"),
 magic=profile("Arcane remnants",15,"shard wisp dust shard"),
 ruin=profile("Weathered ruins",13,"dust wither dust flint"),
 city=profile("City streets",12,"dust seed dust birch","dust dust ember"),
 town=profile("Settlement",12,"dust chaff seed","dust chaff dust"),
 hall=profile("Stone halls",9,"dust dust dust flint"),
 mine=profile("Mineral dust",12,"dust flint dust ore"),
 yeti=profile("Ice Thistle den",18,"mote draft powder mica tuft floe ice mote dust shale draft mica powder tuft"),
 cave=profile("Cavern air",19,"dust mote mica mote dust draft mote dust shale mica draft mote"),
 wet=profile("Wet cavern",19,"mote mistbank seep dust mica mote mistbank dust mote mica draft"),
 fungus=profile("Fungal depths",21,"spore mote dust draft spore mote mica mistbank dust mote"),
 lava=profile("Volcanic cave",21,"ash mote ember char draft shale ash ash char mica ember"),
 crypt=profile("Silent stone",7,"dust dust dust dust wisp"),
 shelter=profile("Shelter",7,"dust mote dust"),
 under=profile("Underwater",24,"silt silt bubble silt bubble silt silt"),
 surface=profile("Water surface",13,"spray foam spray"),
 flight=profile("Above the land",17,"slip cloud"),
 tar=profile("Tar pools",15,"tar tar gas char tar"),
 springs=profile("Hot springs",16,"steam"),
 froststeam=profile("Frozen springs",18,"steam powder ice steam"),
 falls=profile("Waterfall mist",20,"spray foam steam spray willow"),
 hive=profile("Hive tunnels",14,"wing grit dust wing husk"),
 still=profile("Local effects off",0,"")
}
local variants={
 [1439]={pine=profile("Coastal pines",19,"needle birch needle wither seed bracken","needle needle wisp wither birch bracken")},
 [2524]={jungle=profile("Palm grove",21,"palm fern leaf palm seed","palm firefly wing leaf")},
 [2548]={
    forest=profile("Woodland breeze",18,"oak birch willow chaff oak","oak willow firefly birch"),
    river=profile("Willow banks",19,"willow reed seed willow petal spray","willow reed firefly willow firefly"),
    field=profile("Orchard rows",19,"chaff seed oak petal chaff","chaff seed firefly oak")
 },
 [1446]={
    town=profile("Desert streets",15,"sand grit husk dust sand"),
    ruin=profile("Buried ruins",17,"sand quartz grit sand flint"),
    coast=profile("Dune shore",18,"spray foam spray sand salt"),
    grit=profile("Dry scrub",20,"grit sand sand husk")
 },
 [1449]={
    spore=profile("Fungal Rock",17,"spore spore fern drip wing"),
    cinder=profile("Fire Plume",26,"ember char spark ash char ember"),
    swamp=profile("Flooded jungle",19,"reed fern leaf wing drip","reed fern firefly spore drip")
 },
}
-- Flight keeps airborne traces of the terrain on the route.
local trace={sand="sand",grit="quartz",red="red",barren="grit",snow="crystal",froststeam="crystal",
    falls="spray",saltflat="quartz",scrub="sand",wither="wither",
    cinder="char",ash="ash",forge="char",jungle="spray",swamp="spray",marsh="spray",
    coast="foam",island="foam",river="spray",autumn="copper",pine="needle",grass="seed",
    forest="oak",glade="petal",magic="shard",field="chaff",spore="spore",blight="blight",gloam="wither"}
-- A high ridge takes its material from the local climate. Only cold
-- ranges throw snow into the air. Explicit snow/springs still win.
local ridges={[1416]="powder",[1426]="powder",[1452]="powder",[1442]="needle",
    [1454]="red",[2521]="seed",[1444]="seed"}
local function flightTrace(loc)
    local map,k=loc.map,loc.terrain
    if k=="fel" then return k end
    local site=V.profiles[k]
    if site and site.air then return site.air end
    if site and site.overlay then k=V.nativeHabitat(map,k) end
    if loc.key=="flight" and V.palmGrove(loc) then return k=="river" and "oasis" or "harbour" end
    -- Roads, gates and villages below the gryphon still share the mountain air.
    if map==1426 or map==1452 then return k=="ridge" and "powder" or "crystal" end
    if map==1416 and (k=="ruin" or k=="stone") then return "powder" end
    if map==2521 and k~="river" then return "sky" end
    if map==1444 and (k=="jungle" or k=="forest" or k=="glade") then return "wood" end
    if map==1451 and (k=="barren" or k=="hive" or k=="ridge") then return "sand" end
    if map==1454 and k=="city" then return "red" end
    if map==1453 and k=="city" then return "oak" end
    if map==1419 and k=="barren" then return "scorch" end
    if map==1413 and (k=="field" or k=="ridge") then return "savanna" end
    if map==1441 and k=="saltflat" then return "salt" end
    if k=="marsh" or k=="swamp" then return "marsh" end
    if (map==1450 or map==1457 or map==2652) and (k=="glade" or k=="forest") then return "shard" end
    if map==2524 and k=="jungle" then return "palm" end
    if map==1433 and (k=="autumn" or k=="forest" or k=="ridge" or k=="field") then return "russet" end
    if k=="ridge" then
        local zone=V.zones[map]
        return ridges[map] or (zone and trace[zone[3]]) or "dust"
    end
    local region=V.zones[map]
    return trace[k] or (region and trace[V.nativeHabitat(map,k)]) or "dust"
end
local airMix={
    sky=mix("samara petal seed pollen shard seed"),wood=mix("fern pollen leaf seed twig"),
    marsh=mix("reed seed spray mistbank wing"),blight=mix("wither spore husk dust"),
    savanna=mix("chaff grit straw seed husk"),salt=mix("salt salt dust quartz grit"),
    scorch=mix("ash red grit char dust"),
    deadwood=mix("grit splinter draft grit"),
    harbour=mix("palm seed spray husk palm foam"),oasis=mix("palm seed reed leaf seed"),
    russet=mix("russet maple copper oak seed samara"),
    sand=mix("quartz sand dust sand grit"),quartz=mix("quartz dust grit"),
    red=mix("red dust grit"),grit=mix("dust grit husk"),
    crystal=mix("crystal powder ice crystal powder"),powder=mix("ice powder crystal powder"),
    ash=mix("ash ash char ash ember"),char=mix("ash char ash ember"),
    fel=mix("ash ash char cinderleaf ash spark char"),
    spray=mix("spray spray seed"),foam=mix("spray foam spray mistbank"),palm=mix("palm leaf seed"),
    jungle=mix("spray seed seed reed fern mistbank pollen seed spray fern"),
    oak=mix("pollen seed pollen chaff seed pollen seed oak pollen seed chaff pollen birch seed"),
    shard=mix("shard wisp petal shard pollen"),
    copper=mix("copper maple seed husk"),needle=mix("seed needle pollen"),
    seed=mix("seed seed pollen chaff"),petal=mix("petal seed pollen"),
    chaff=mix("chaff seed dust"),spore=mix("spore dust ash"),
    wither=mix("wither dust husk"),dust=mix("dust")
}
-- Scenery has its own budget. A lull in the slipstream shouldn't shut off a snowfall.
local airDensity={crystal=13,powder=12,sand=10,quartz=8,grit=7,red=8,
    ash=10,char=11,fel=11,foam=7,jungle=8,russet=6,oak=5,shard=5}
local underground={
    yeti=V.profiles.yeti,
    cave=V.profiles.cave,wet=V.profiles.wet,fungus=V.profiles.fungus,lava=V.profiles.lava,
    mine=profile("Mine shafts",20,"dust ore mote mica draft ore dust mote shale dust ore draft"),
    hive=profile("Hive depths",19,"wing mote dust draft spore mote wing dust husk mote")
}
local function landscape(loc,k)
    if loc.covered and underground[k] then return underground[k] end
    if not loc.group and V.regional[loc.map] and V.zones[loc.map][3]==k then return V.regional[loc.map] end
    local v=not loc.group and variants[loc.map]
    return v and v[k] or V.profiles[k]
end
local allowed={rain=true,sand=true,snow=true,fog=true}
local wet={river=true,swamp=true,marsh=true,coast=true,jungle=true}
local times={dawn=6.3,day=12,dusk=18.6,night=0}
local function day(hour)
    local night=min(1,max(0,(math.abs(hour-12)-5.35)*.38))
    local sunset=max(0,1-min(math.abs(hour-6.3),math.abs(hour-18.6))*.52)
    return night,sunset
end
-- Outdoor landmarks add an independent population. Keep the surrounding
-- habitat and its day/night choices alive on both sides of the boundary.
local landmarks={springs=6,froststeam=8,falls=8,tar=8}
local crater={cinder=12,spore=8,magic=6,swamp=7,marsh=7}
local foliage={bracken=true,russet=true,straw=true,heath=true,twig=true,thorn=true,samara=true,leaf=true,palm=true,fern=true,birch=true,oak=true,willow=true,copper=true,
    maple=true,wither=true,petal=true,needle=true,reed=true,seed=true,husk=true,chaff=true}
local lights={firefly=true,wisp=true,spore=true}
local roofIce=mix("floe shale powder floe mica")
local deadwoodTints={twig={.48,.41,.38},splinter={.56,.48,.43},grit={.46,.43,.48},
    bone={.73,.69,.64},draft={.48,.53,.62},spirit={.39,.69,.78}}
local denTints={tuft={.84,.85,.82},shale={.56,.68,.78},draft={.75,.88,1},mistbank={.68,.78,.96}}
local felTints={ember={.29,1,.085},spark={.53,1,.19},ash={.69,.67,.63},char={.32,.29,.26}}
-- Integer weights keep selection cheap and let players turn off a whole category.
local function blend(base,db,mist,fog,thermal,pineNight)
    local list={}
    for _,key in ipairs(base) do
        local n=foliage[key] and db.foliage or lights[key] and db.lights or 50
        if key=="firefly" and db.fireflies==0 then n=0 end
        -- The additive wisps looked like a constant stream of white dust.
        -- Keep a few among the needles, including on the local landmark layer.
        if pineNight and (key=="wisp" or key=="mote" or key=="dust") then n=n*.28 end
        if n>0 and not db.disabled[V.familyOf[key]] and not (thermal and (key=="drip" or key=="spray" or key=="foam")) then
            local weight=math.max(1,math.floor(n*.12+.5))
            for j=1,weight do list[#list+1]=key end
        end
    end
    if (mist or fog) and not db.disabled.steamFX then
        local n=math.max(2,math.floor(#list*(fog and .85 or .16)))
        for j=1,n do list[#list+1]="steam" end
    end
    return list
end
-- Use a small share of the existing population. A grove with fireflies in
-- either layer already has its own balance. Never edit a shared profile.
local function nightLights(mix,site,db,night,pineNight)
    if db.lights==0 or db.fireflies==0 or db.disabled.glow then return end
    for _,key in ipairs(mix) do if key=="firefly" then return end end
    if site then
        for _,key in ipairs(site) do if key=="firefly" then return end end
    end
    local weight=math.max(1,math.floor(db.lights*(.019+.031*night)*(pineNight and 1.7 or 1)+.5))
    for i=1,weight do mix[#mix+1]="firefly" end
end
function V.design(loc,s,db,forced,previewPower)
    local k=loc.key
    local h=landscape(loc,k)
    local extra=landmarks[k] or (loc.map==1449 and crater[k])
    local base,layer,quota,grove=V.layers(loc,k,h,extra)
    if grove then h=grove end
    local gain=V.zoneScale(loc,db)
    local habitat=grove or landscape(loc,base)
    local dungeon,room,tints=V.dungeonLayout(loc)
    if dungeon then
        base=V.instances[loc.instance]
        habitat,layer,quota,h=dungeon,room,room.count,dungeon
    end
    local demo=loc.effect or (not loc.dashboard and V.preview and V.preview.effect)
    local night,warm=day(demo=="fireflies" and 20 or times[db.time] or s.hour)
    local sky,power=s.sky,s.power
    if forced and forced~="auto" then sky=forced;power=sky=="clear" and 0 or previewPower or .86 end
    local enclosed=k=="flight" and (loc.map==1455 or loc.map==1458)
    if not allowed[sky] or db.disabled[V.skySwitch[sky]] or loc.covered or enclosed or db.weather==0 then sky,power="clear",0 end
    local fel=k=="fel" or k=="felgate" or k=="felcave" or (k=="flight" and (loc.terrain=="fel" or loc.terrain=="felgate")) or
        ((k=="surface" or k=="lava") and not loc.custom and loc.entry and loc.entry[3]=="fel")
    if fel then
        tints=felTints
        -- The client can report the parent zone's snow inside a scorched pocket.
        -- Use its strength for the ash wind. Explicit weather previews still win.
        if sky=="snow" and forced~="snow" then sky="ash" end
    end
    if k=="dread" then tints={mistbank={.88,.27,.12},ash={.75,.41,.25}} end
    if k=="deadwood" or (k=="flight" and loc.terrain=="deadwood") then tints=deadwoodTints end
    if k=="poisonfalls" or k=="tainted" then tints={mistbank={.49,.78,.28},spray={.59,.89,.31},seep={.58,.85,.27}} end
    local mist=db.mist and not loc.covered and (wet[k] or wet[base]) and sky=="clear" and (night>.46 or warm>.65)
    if loc.covered then night,warm=0,0 end
    local weather=power*db.weather*.02
    local cavern=not dungeon and not not (loc.covered and (underground[k] or h.cave))
    local particles=db.density*.02*loc.rate*gain.amount
    if loc.dungeon then particles=particles*db.dungeonfx*.02 end
    if cavern then particles=particles*db.caverns*.02 end
    local dusk=night>.42 or warm>.72
    local thermal=k=="springs" or k=="froststeam"
    local pineNight=dusk and (base=="pine" or k=="pine") and not loc.group and not loc.covered
    local mix=blend(dusk and habitat.night or habitat.day,db,mist and not thermal,sky=="fog",thermal,pineNight)
    local site=layer and blend(dusk and layer.night or layer.day,db,nil,nil,nil,pineNight)
    if dusk and not loc.covered and not loc.group and not fel and V.woodland(loc,k,base,grove) then
        nightLights(mix,db.localfx>0 and gain.detail>0 and site,db,night,pineNight)
    end
    local burst=room and not db.disabled.roomBursts and blend(room.event,db)
    if k=="yeti" then
        tints=denTints
        if not db.disabled.gusts then burst=blend(roofIce,db) end
    end
    if burst and #burst==0 then burst=nil end
    local count=site and #site>0 and (quota or layer.count)*particles*db.localfx*.02*gain.detail or 0
    local native=sky=="rain" or sky=="snow" or sky=="sand"
    local normal=#mix>0 and habitat.count*particles or 0
    local pines=loc.map==1452 and base=="snow" and not loc.group and not loc.custom and not loc.covered
    -- Only confirmed, enabled precipitation drives the shared wind and frost.
    -- Low boost softens the response too. Extra density never amplifies the
    -- reported grade beyond a full storm.
    local drops,storm=0,0
    local flightGain=db.flightfx*.02
    if sky=="ash" then
        storm=min(power,weather)
        if k=="fel" then normal=normal*(1+.7*storm);count=count*(1+.25*storm) end
    elseif native then
        storm=min(power,weather)
        local near=sky=="rain" and 47 or sky=="snow" and 43 or 38
        -- A little lift for drizzle, then a steady rise through the last 25%.
        drops=particles*near*math.sqrt(weather)*(.38+.62*math.sqrt(power))
        normal=normal*(1-.92*storm)
        -- Keep a few windblown fronds and needles during precipitation.
        local thinning=grove and .34 or pines and k=="snow" and sky=="snow" and .20 or .65
        count=count*(1-thinning*storm)
        if k=="flight" then drops=drops*.78*flightGain;normal=h.count*particles*.56 end
    end
    local radius=.15+.0015*db.centre
    local guard=db.centre*.01
    local terrain=flightTrace(loc)
    local blendKey=terrain=="spray" and loc.terrain=="jungle" and "jungle" or terrain
    local air,airCount=airMix[blendKey],0
    if k=="flight" then
        air=blend(air,db)
        if not enclosed and not db.disabled.airland and #air>0 then
            local response=sky=="ash" and 1+.55*storm or 1-.78*storm
            airCount=particles*flightGain*(airDensity[blendKey] or 6)*response
        end
    end
    return {map=loc.map,key=k,custom=loc.custom,profile=h,sky=sky,intensity=power,covered=loc.covered,group=loc.group,
        darnassus=loc.map==1457 and not loc.covered and not loc.group and not loc.custom and k~="flight" and k~="under",
        waterfall=k=="falls" or loc.waterfall,thermal=thermal,guard=guard,base=base,site=site,siteCount=count,steam=.35+db.steam*.013,
        limit=V.particleLimits[db.limit] or V.particleLimits.normal,
        normal=normal,drops=drops,mix=mix,cavern=cavern,region=loc.region,mark=loc.mark,gain=gain,
        dungeon=loc.dungeon,accent=room and room[1],roomHeat=room and room.hot,burst=burst,tints=tints,
        grove=grove,pines=pines,fel=fel,current=burst and (room and room.style or "fall") or (not room and not db.disabled.gusts and layer and not native and (grove and "canopy" or V.current(loc,k,base))),
        desert=base=="sand" and not loc.covered and not loc.group and not native and not loc.custom,
        flight=k=="flight",demo=loc.demo,trace=terrain,airMix=air,airCount=airCount,airflow=db.airflow*.02,
        motion=db.motion*.02,speedGain=db.speed*.02,
        slipLimit=math.ceil(7*particles),cloudLimit=math.ceil(4*particles),liveRain=db.weather>0 and s.sky=="clear",
        mist=mist,weather=weather,storm=storm,night=night,effect=demo,
        pineNight=pineNight,flyGlow=(db.fireflies or 50)*.02,
        wind=db.wind*.02*gain.breeze,fall=db.fall*.02,spin=db.spin*.02,spread=db.spread*.01,
        size=gain.scale*(db.size<=50 and .35+.013*db.size or 1+.028*(db.size-50)),
        variation=db.variation*.01,quiet=db.quiet*.01,frequency=db.gust*.01,
        calm=db.quiet>=70,amp=db.strength*.0174*gain.alpha,centre=radius,
        still=k=="still" or db.strength==0 or particles==0 or gain.alpha==0}
end
