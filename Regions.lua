local _,V=...
-- Each map has an outdoor material and an English fallback.
-- Numeric area IDs let the client supply localized names.
V.zones={
 [1411]={14,"Durotar","red"},
 [1412]={215,"Mulgore","grass"},
 [1413]={17,"The Barrens","field"},
 [1416]={36,"Alterac Mountains","ridge"},
 [1417]={45,"Arathi Highlands","grass"},
 [1418]={3,"Badlands","grit"},
 [1419]={4,"Blasted Lands","barren"},
 [1420]={85,"Tirisfal Glades","wither"},
 [1421]={130,"Silverpine Forest","pine"},
 [1422]={28,"Western Plaguelands","blight"},
 [1423]={139,"Eastern Plaguelands","spore"},
 [1424]={267,"Hillsbrad Foothills","field"},
 [1425]={47,"The Hinterlands","pine"},
 [1426]={1,"Dun Morogh","snow"},
 [1427]={51,"Searing Gorge","ash"},
 [1428]={46,"Burning Steppes","cinder"},
 [1429]={12,"Elwynn Forest","forest"},
 [1430]={41,"Deadwind Pass","stone"},
 [1431]={10,"Duskwood","gloam"},
 [1432]={38,"Loch Modan","grass"},
 [1433]={44,"Redridge Mountains","autumn"},
 [1434]={33,"Stranglethorn Vale","jungle"},
 [1435]={8,"Swamp of Sorrows","swamp"},
 [1436]={40,"Westfall","field"},
 [1437]={11,"Wetlands","marsh"},
 [1438]={141,"Teldrassil","glade"},
 [1439]={148,"Darkshore","coast"},
 [1440]={331,"Ashenvale","glade"},
 [1441]={400,"Thousand Needles","grit"},
 [1442]={406,"Stonetalon Mountains","ridge"},
 [1443]={405,"Desolace","barren"},
 [1444]={357,"Feralas","jungle"},
 [1445]={15,"Dustwallow Marsh","swamp"},
 [1446]={440,"Tanaris","sand"},
 [1447]={16,"Azshara","autumn"},
 [1448]={361,"Felwood","spore"},
 [1449]={490,"Un'Goro Crater","jungle"},
 [1450]={493,"Moonglade","glade"},
 [1451]={1377,"Silithus","barren"},
 [1452]={618,"Winterspring","snow"},
 [1453]={1519,"Stormwind City","city"},
 [1454]={1637,"Orgrimmar","city"},
 [1455]={1537,"Ironforge","hall"},
 [1456]={1638,"Thunder Bluff","grass"},
 [1457]={1657,"Darnassus","glade"},
 [1458]={1497,"Undercity","crypt"},
 [2482]={616,"Mount Hyjal","pine"},
 [2521]={16593,"Zephras Isle","grass"},
 [2524]={16606,"Darkspear Islands","island"},
 [2548]={16591,"Riverglades","grass"},
 [2652]={16651,"Shen'dralas","glade"},
}
-- Instance IDs. Wings share a family unless their floor can be distinguished.
V.instances={
 [389]="cinder",[3065]="hall",[2999]="crypt",[36]="mine",[43]="wet",
 [33]="crypt",[2998]="mine",[48]="wet",[34]="hall",[2959]="magic",
 [47]="cave",[90]="forge",[189]="hall",[2970]="wet",[129]="crypt",
 [3039]="mine",[70]="cave",[209]="grit",[2994]="hall",[349]="wet",
 [109]="swamp",[230]="forge",[429]="magic",[229]="ash",[2974]="cave",
 [289]="crypt",[329]="ash",[3001]="magic",[3052]="cave",[2981]="pine",
 [249]="cinder",[409]="cinder",[469]="forge",[309]="jungle",[509]="sand",
 [531]="hive",[533]="ossuary",[2921]="ossuary",[369]="engine",
 [3109]="gloam",[2791]="ridge",[2804]="magic",[2807]="ash",[2817]="cave",
 [2902]="barren",[2784]="spore",[2875]="crypt",[2856]="blight",[2789]="cinder",
}
V.floors={[189]={[302]="crypt",[303]="hall",[304]="forge",[305]="hall"},
 [429]={[239]="jungle",[240]="jungle",[235]="hall"},[229]={[250]="cave",[251]="cave"}}
V.samples={
 {"here",0,"Current location"},
 {"frost",1452,"Frost growth","snow","frost"},
 {"winterspring",1452,"Ice Thistle Hills","snow"},
 {"darkwhisper",1452,"Darkwhisper Gorge","fel"},
 {"yeti",1452,"Ice Thistle Cave","yeti"},
 {"ratchet",1413,"Ratchet","coast"},
 {"oasis",1413,"Lushwater Oasis","river"},
 {"campfire",1429,"Campfire","forest","campfire"},
 {"seated",1429,"Settled at the fire","forest","seated"},
 {"sleep",1429,"Sleeping bag","shelter","sleep"},
 {"dew",1449,"Canopy dew","jungle","dew"},
 {"dunes",1446,"Blowing sand","sand","sand"},
 {"fireflies",1449,"Evening lights","jungle","fireflies"},
 {"river",2548,"Meadowsbrook","river"},{"dun",1426,"Dun Morogh"},
 {"tanaris",1446,"Tanaris"},{"elwynn",1429,"Elwynn Forest"},
 {"burning",1428,"Burning Steppes"},{"duskwood",1431,"Duskwood"},
 {"hyjal",2482,"Mount Hyjal"},{"zephras",2521,"Zephras Isle"},
 {"hyjalnight",2482,"Mount Hyjal at night","pine","fireflies"},{"felblood",2482,"Felblood Scar","fel"},
 {"mourning",2482,"Mourning's Rest","deadwood"},
 {"shen",2652,"Shen'dralas ruins","magic"},{"jungle",1449,"Un'Goro Crater"},
 {"swamp",1435,"Swamp of Sorrows"},{"glade",1450,"Moonglade"},
 {"coast",1439,"Darkshore"},{"mine",1429,"Fargodeep Mine","mine"},
 {"cave",1411,"The Den","cave"},{"fungus",1449,"Fungal depths","fungus"},
 {"lava",1449,"Volcanic cave","lava"},
 {"wet",2521,"Wet cavern","wet"},{"forge",1455,"The Great Forge","forge"},
 {"water",1432,"Underwater","under"},{"flight",1412,"Flight path","flight"},
 {"port",2548,"Powderfuse Port","dock"},{"meadow",2548,"Riverglades"},
 {"ungoro",1449,"Un'Goro Crater"},{"tar",1449,"Lakkari Tar Pits","tar"},
 {"springs",1449,"Golakka Springs","springs"},{"plume",1449,"Fire Plume Ridge","cinder"},
 {"fungal",1449,"Fungal Rock","spore"},{"hive",1446,"Noxious Lair","hive"},
 {"falls",1429,"Thunder Falls","falls"},{"autumn",1447,"Azshara"},
 {"darnassus",1457,"Darnassus"},{"gardens",1457,"The Temple Gardens","magic"},
 {"redridge",1433,"Redridge Mountains"},{"redflight",1433,"Redridge flight","flight"},
 {"desertflight",1446,"Desert flight","flight"},{"frostflight",1452,"Winter flight","flight"},
 {"dunflight",1426,"Dun Morogh flight","flight"},{"forestflight",1429,"Elwynn flight","flight"},
 {"coastflight",1439,"Coastal flight","flight"},{"magicflight",1450,"Moonglade flight","flight"},
 {"jungleflight",1449,"Jungle flight","flight"},{"ashflight",1427,"Ash flight","flight"},
 {"tunnel",1432,"North Gate Pass","tunnel"},
}
V.sampleBy={}
for i,x in ipairs(V.samples)do V.sampleBy[x[1]]=i end
V.weathers={"auto","clear","rain","snow","sand","fog"}
V.times={"auto","dawn","day","dusk","night"}
-- Each column is a complete mix. All simulation values come from the sliders.
local ranges={
 -- key             Whisper  Natural  Wild
 {"density",           28,      50,   100},
 {"size",              23,      50,    15},
 {"spread",            36,      50,    82},
 {"strength",          35,      50,    68},
 {"foliage",           42,      50,    65},
 {"lights",            32,      50,    78},
 {"fireflies",         50,      50,    50},
 {"centre",            67,      50,     5},
 {"variation",         38,      50,    85},
 {"wind",              27,      50,    68},
 {"fall",              40,      50,    62},
 {"spin",              26,      50,    75},
 {"gust",              25,      50,    78},
 {"quiet",             74,      50,    18},
 {"motion",            28,      50,    58},
 {"speed",             32,      50,    71},
 {"airflow",           50,      50,    50},
 {"flightfx",          50,      50,    50},
 {"dungeonfx",         50,      50,    50},
 {"localfx",           33,      50,    73},
 {"steam",             42,      50,    63},
 {"caverns",           35,      50,    68},
 {"weather",           30,      50,    75},
 {"frost",             28,      50,    71},
 {"buildup",           33,      50,    60},
 {"crystals",          29,      50,    76},
 {"branches",          38,      50,    78},
 {"reach",             28,      50,    66},
 {"thaw",              64,      50,    46},
 {"frequency",         29,      50,    61},
 {"sparkle",           23,      50,    64},
 {"icewind",           28,      50,    72},
 {"dew",               25,      50,    65},
 {"drifts",            28,      50,    72},
 {"campfire",          38,      50,    70},
 {"sleep",             36,      50,    60}
}
-- The button caption, help, duration and intensity of each transition.
V.transitionList={
    {"wash","Surfacing","Long dives leave more water. Speed and turning shed the last rivulets.",3.45,32,50,62},
    {"melt","Fire & frost","Standing near a campfire turns accumulated frost into runoff and steam.",3.8,38,50,70},
    {"waterfall","Waterfall","Fine drops and light spray on one side while moving near known falls.",2.45,25,50,61},
    {"ash","Cooling ash","Hot flecks catch on the edges, cool and crumble in volcanic areas.",6.4,28,50,68},
    {"grit","Storm grit","Grit blows across the view, leaving the centre clearer. Turning shakes it loose.",6.8,32,50,68},
    {"clouds","Cloud crossing","Rare patches of vapour split around you on longer flights.",3.75,28,50,65},
    {"shelter","Rain to shelter","After sustained rain, fine trails drain away as you enter shelter.",3.5,35,50,65}
}
V.transitionBy={}
for _,item in ipairs(V.transitionList) do
    V.transitionBy[item[1]]=item
    ranges[#ranges+1]={item[1],item[5],item[6],item[7]}
end
ranges[#ranges+1]={"dropsize",50,50,50}
ranges[#ranges+1]={"linger",35,50,54}
V.controls={}
V.presets={whisper={},natural={},wild={}}
for i,r in ipairs(ranges) do
    V.controls[i]=r[1]
    V.presets.whisper[r[1]],V.presets.natural[r[1]],V.presets.wild[r[1]]=r[2],r[3],r[4]
end
function V.presetName(values)
    values=values or V.db
    for name,preset in pairs(V.presets) do
        local same=true
        for k,n in pairs(preset) do if values[k]~=n then same=false;break end end
        if same then return name end
    end
    return "custom"
end
-- Performance is independent of every visual preset and of Save/Recall.
-- package.py selects Normal in the portable distribution.
V.defaultLimit="normal"
V.particleLimits={
    light ={cap=72, localCap=16,ambient=.72,weather=.65,peak=0,  low=40},
    normal={cap=128,localCap=24,ambient=1,  weather=1,  peak=0,  low=56},
    heavy ={cap=320,localCap=36,ambient=1.3,weather=1.4,peak=1.15,low=56}
}
V.defaults={automatic=true,enabled=true,time="auto",mist=false,instances=false,dungeons=true,soften=false,limit=V.defaultLimit,minimap=true,classicCentre=true}
V.habitats={"auto","forest","pine","grass","field","river","marsh","swamp","coast","sand","scrub","saltflat","grit","red","ash","cinder","fel","spore","snow","cave","yeti","mine","wet","fungus","lava","crypt","forge","hall","shelter","magic","jungle","autumn","glade","falls","springs","tar","hive","still"}
-- Entries name real switches. The film and the live world use separate state.
V.frostStyles={"icefern","icedust","icegust","icebeads","icepowder","icedeep"}
V.frostStyle={}
for _,name in ipairs(V.frostStyles) do V.frostStyle[name]=true end
V.effectGroups={
    {"Transitions",
        {"wash","Surfacing","A dive leaves water on the glass. Turn or move to clear it faster."},
        {"waterfall","Waterfall","Moving through a named waterfall sends spray over one side."},
        {"shelter","Rain to shelter","Fine trickles remain when you step out of steady rain."},
        {"melt","Fire & frost","Watch the frost grow, then thaw near a fire into thin streams and vapour."},
        {"ash","Cooling ash","Hot fragments land, cool and crumble in volcanic areas."},
        {"grit","Storm grit","Sand scatters around the view and shakes loose as you move."},
        {"clouds","Cloud crossing","Occasional banks of mist sweep past on longer flights."}},
    {"Moments",
        {"campfire","Campfire","Flames curl up as you approach. Settle in for more sparks along the sides."},
        {"sleep","Sleeping bag","Your eyes start to close, flutter open, then settle. Movement wakes you."},
        {"frost","Frost crystals","Ice grows at the edges or beside your character. Replay for a new formation. Tune Frost reach to adjust placement."},
        {"dew","Dew & rain","Clinging moisture appears near waterfalls and in damp air."},
        {"sanddrift","Low sand","Low sand sweeps across the ground with an occasional high gust.","drifts"},
        {"ashdrift","Rising embers","Warm sparks in volcanic air.","drifts"},
        {"afterRain","After rain","The canopy sheds the last few drops after rainfall."},
        {"wake","Landing gust","A short burst of low particles on landing or reaching the surface."}},
    {"Weather & travel",
        {"skyRain","Rain","Fine rain leans into the wind as the shower intensifies.","weather","rain"},
        {"skySnow","Snowfall","Stronger snow brings denser flurries and windblown powder.","weather","snow"},
        {"skySand","Sandstorm","Heavier sandstorms send more grit sweeping across the view.","weather","sand"},
        {"mist","Morning mist","Optional wisps around water at dawn, dusk and night."},
        {"airflow","Flight wind","Curved wind trails and shifting wisps along flight paths."},
        {"feathers","Loose feathers","A feather occasionally catches the wind. Shown more often here."},
        {"airland","Terrain in flight","Local flurries, foliage, grit or spray. Preview over Dun Morogh.","flightfx"},
        {"gusts","Local gusts","Short swirls of local particles, shown here on a sand dune.","gust"}},
    {"Nature",
        {"broad","Woodland leaves","Oak, birch, willow and the autumn colours of Redridge.","foliage",nil,"oak birch willow russet maple copper wither"},
        {"canopy","Jungle leaves","Tropical leaves and fern fronds from the canopy.","foliage",nil,"leaf palm fern"},
        {"pine","Pine & bracken","Pine needles fall from above as low fronds lift on a breeze.","foliage",nil,"needle bracken"},
        {"blossom","Petals & pollen","Windblown petals and pollen.","foliage",nil,"petal pollen"},
        {"meadow","Seeds & grasses","Meadow fluff, reeds, straw, barley and winged seeds.","foliage",nil,"seed chaff straw samara reed husk heath"},
        {"brush","Twigs & thorns","Dry brush and small woody fragments.","foliage",nil,"twig thorn"},
        {"insects","Flying insects","Small wings, from gnats to moths.",nil,nil,"wing"},
        {"glow","Fireflies & wisps","Use Firefly glow under Particles to adjust the flashing lights independently.","lights",nil,"firefly wisp"},
        {"spores","Spores","Fungal particles in caves and blighted forests.","lights",nil,"spore"},
        {"canopyDrops","Canopy drops","Falling water in humid jungle air.",nil,nil,"drip"}},
    {"Land & water",
        {"dust","Dust & motes","Fine suspended particles in the air.",nil,nil,"dust mote"},
        {"mineral","Stone & ore","Small chips of rock, metallic glints and flakes.",nil,nil,"shale mica ore flint"},
        {"depths","Cave air","Seeps, ground mist and curling underground drafts.","caverns",nil,"seep draft mistbank"},
        {"dune","Desert grains","Shifting layers of dust and dry soil.",nil,nil,"grit red sand quartz salt sundust loess scud"},
        {"embers","Ash & cinders","Charred leaves, drifting ash and hot sparks.",nil,nil,"ash char cinderleaf ember spark"},
        {"ice","Loose ice","Powder and glinting ice on cold ground.",nil,nil,"ice crystal powder floe"},
        {"spray","Spray & foam","Surface spray and foam near water.",nil,nil,"spray foam"},
        {"dive","Underwater","Rising bubbles and drifting silt.",nil,nil,"bubble silt"},
        {"steamFX","Steam","Uneven plumes of vapour over the springs.",nil,nil,"steam"},
        {"tarFX","Tar & gas","Dark bubbles and gas from the tar pits.",nil,nil,"tar gas"},
        {"arcane","Arcane shards","Fragments caught in magical air.",nil,nil,"shard"}},
    {"Dungeons",
        {"paperFX","Torn parchment","Loose scraps tumble through studies and ruined streets.",nil,nil,"vellum"},
        {"woodFX","Wood splinters","Narrow slivers shed by old mine supports and broken timbers.",nil,nil,"splinter"},
        {"furFX","Loose fur","Fine tufts drift through dens and abandoned keeps.",nil,nil,"tuft"},
        {"boneFX","Bone chips","Small pale fragments settle in tombs and ossuaries.",nil,nil,"bone"},
        {"spiritFX","Spirit trails","Cool wisps curl upwards and dissolve in haunted halls.",nil,nil,"spirit"},
        {"venomFX","Toxic motes","Green spores swell and disperse around vats and pools.",nil,nil,"venom"},
        {"arcFX","Electric arcs","Short blue discharges flicker near unstable machinery.",nil,nil,"arc"},
        {"smokeFX","Incense","Thin, warm threads rise over candles and hearths.",nil,nil,"incense"},
        {"runeFX","Titan fragments","Small facets glint in the light of ancient mechanisms.",nil,nil,"rune"},
        {"silkFX","Spider silk","Loose filaments catch light as they fall in dark tunnels.",nil,nil,"silk"},
        {"roomBursts","Room events","An occasional local shower, plume or swarm. Preview shows a foundry vent."}},
    {"Frost",
        {"icefern","Feather frost","Delicate fronds branch from a few seeds. Watch the smallest tips melt first."},
        {"icedust","Diamond dust","Scattered pinpoints catch the light, then break loose. Common on cold flights."},
        {"icegust","Wind frost","Slanted needles favour the windward side. Riding makes this more likely."},
        {"icebeads","Frozen droplets","Tiny beads turn cloudy and sprout needles. A few slide away as the ice melts."},
        {"icepowder","Powder frost","Pockets of soft powder settle in the gaps. A gust can carry loose grains away."},
        {"icedeep","Deep freeze","A rare, larger fan of ice. Separate sections can still grow as their neighbours thaw."}}
}
-- The feather preview uses a flight simulation. The same switch also
-- covers loose feathers in ground-level updrafts.
V.familyOf,V.skySwitch={feather="feathers"},{}
for _,group in ipairs(V.effectGroups) do
    for i=2,#group do
        local row=group[i]
        if row[6] then
            row.materials={}
            for key in row[6]:gmatch("%S+") do
                V.familyOf[key]=row[1]
                row.materials[#row.materials+1]=key
            end
        elseif row[5] then V.skySwitch[row[5]]=row[1] end
    end
end
