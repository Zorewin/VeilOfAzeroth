local _,V=...
local profile=V.profile
-- Each zone has its own persistent air, with a different night mix.
-- A second, smaller population carries local details as the ground changes.
local regional={}
V.regional=regional
local function zone(id,name,count,day,night,accents,afterDark)
    local p=profile(name,count,day,night)
    if accents then p.detail=profile(name,4,accents,afterDark) end
    regional[id]=p
end
zone(1411,"Razorwind dust",23,"red red grit husk red straw sundust","red grit husk dust wing","thorn red straw")
zone(1412,"Mesa grass",21,"seed chaff seed heath pollen straw","seed chaff heath firefly","heath samara chaff","seed firefly wing")
zone(1413,"Savanna winds",21,"chaff straw husk grit red seed","husk grit straw wing","thorn straw red","thorn chaff wing")
zone(1416,"Chillwind ridges",20,"powder needle grit floe needle","powder ice needle floe","floe crystal flint")
zone(1417,"Highland meadows",21,"heath chaff seed oak pollen","heath seed chaff firefly","samara heath straw")
zone(1418,"Ochre dust",22,"red grit sand grit husk sundust","sand red grit wing","thorn straw scud")
zone(1419,"Scorched waste",20,"red char grit ash cinderleaf","red ash grit ember","cinderleaf ash ember","ember char spark")
zone(1420,"Haunted glades",17,"wither oak dust wither twig","wither wisp dust wither","samara wither wing","wisp wing wither")
zone(1421,"Silverpine boughs",19,"needle bracken needle wither samara","needle wisp needle wither bracken","twig needle birch")
zone(1422,"Blighted farmland",19,"chaff wither spore husk straw","wither spore wing dust","twig spore wing")
zone(1423,"Plaguewood air",18,"spore spore wither mote wing","spore wisp wing wither","cinderleaf spore mistbank")
zone(1424,"Mill fields",22,"chaff seed oak straw pollen","chaff seed oak firefly","samara straw heath")
zone(1425,"Aerie thermals",20,"needle heath needle seed birch bracken","needle needle heath bracken birch firefly","feather needle samara")
zone(1426,"Coldridge powder",24,"powder powder ice powder crystal floe","powder powder crystal ice","needle floe powder")
zone(1427,"Slag and soot",24,"ash char ash ember cinderleaf","char ash ember spark","cinderleaf flint ember")
zone(1428,"Blackrock updraft",25,"ember ash ember char cinderleaf","ember spark char ash ember","spark cinderleaf ash")
zone(1429,"Orchard light",20,"oak pollen birch seed samara petal","oak birch seed firefly","petal samara pollen","firefly wing petal")
zone(1430,"Deadwind shale",17,"mote flint wither grit twig","flint dust wisp wither","twig mica wither")
zone(1431,"Twilight oaks",18,"wither oak mote samara","wither wisp oak dust","twig wing mistbank","mistbank wisp wing")
zone(1432,"Loch grass",21,"seed heath birch chaff reed","seed birch reed firefly","samara seed heath")
-- Warm leaves outnumber green ones three to two. The dry soil still shows through.
zone(1433,"Redridge oaks",21,"oak maple oak russet copper red samara","oak russet maple oak seed wing copper","twig heath red","twig red wing")
zone(1434,"Stranglethorn palms",22,"palm fern leaf palm drip pollen","palm fern leaf firefly wing","wing petal seed","wing firefly drip")
zone(1435,"Sorrowmurk",21,"reed willow spore wing seed","reed spore firefly willow wing","mistbank wing spore")
zone(1436,"Golden harvest",23,"straw chaff seed chaff husk dust","straw chaff husk wing","straw thorn chaff","wing chaff firefly")
zone(1437,"Tidal marsh",20,"reed reed willow wing pollen","reed willow firefly wing","mistbank reed seed")
zone(1438,"World tree canopy",20,"petal birch oak pollen samara","petal willow wisp birch","petal seed birch","wisp firefly petal")
zone(1439,"Moonlit surf",19,"spray foam spray salt needle","spray foam spray wisp","foam salt birch")
zone(1440,"Ashenvale boughs",21,"birch oak petal samara pollen","willow petal firefly wisp","petal samara leaf","wing wisp seed")
zone(1441,"Wind-cut rock",21,"grit salt husk grit sundust","grit salt sand wing","scud straw salt")
zone(1442,"Stonetalon gusts",19,"needle flint needle grit chaff","needle flint mote heath","feather samara flint")
zone(1443,"Kodo dust",19,"husk wither grit thorn sundust","grit wither wing dust","thorn straw flint")
zone(1444,"Emerald canopy",22,"fern leaf oak twig seed drip","fern leaf firefly wisp twig","samara wing petal")
zone(1445,"Wyrmbog reeds",21,"reed willow spore wing reed","reed spore wing firefly","mistbank seed wing")
zone(1446,"Sunlit dunes",25,"sand sand grit husk sand quartz sundust sand straw","sand grit quartz sundust husk sand wing","scud loess scud straw thorn","scud straw wing sundust")
zone(1447,"Amber woods",21,"copper maple maple husk samara","copper maple wisp seed","samara copper petal")
zone(1448,"Felwood spores",20,"spore wither needle spore wing","spore wisp wither wing","gas spore twig")
zone(1449,"Crater canopy",20,"leaf fern leaf palm leaf drip pollen","leaf fern firefly palm leaf drip firefly")
zone(1450,"Moonwell blossom",19,"petal willow pollen birch seed","petal willow wisp firefly","petal samara pollen","wisp petal firefly")
zone(1451,"Silithid sands",22,"sand grit wing sundust husk sand","sand grit wing spore","scud thorn wing")
zone(1452,"Winterspring flurries",23,"powder crystal needle ice powder floe crystal powder ice powder","powder ice crystal needle wisp powder ice powder crystal floe","floe crystal needle")
zone(1453,"Stormwind avenues",18,"oak samara mote chaff seed","oak mote ember dust","petal seed chaff")
zone(1454,"Red streets",20,"red sundust grit husk straw","red ember dust grit","straw spark grit")
zone(1455,"Ironforge vaults",17,"mote dust ore mica flint","dust ore mote mica")
zone(1456,"Bluff updraft",21,"seed chaff heath straw feather","seed chaff heath firefly","feather chaff seed")
zone(1457,"Temple gardens",23,"petal birch pollen samara oak wisp wing willow","petal wisp birch seed wisp firefly willow wing","petal wing willow wisp","wisp firefly wing willow")
zone(1458,"Undercity vapours",16,"gas dust spore mote wing","gas spore mote wisp")
zone(2482,"Ancient pine",21,"needle needle heath seed samara bracken","needle needle bracken birch heath wisp","feather needle samara","bracken needle samara")
zone(2521,"Zephras crosswinds",21,"samara seed petal pollen oak chaff","petal wisp seed samara wing","feather petal seed")
zone(2524,"Darkspear surf",21,"palm spray foam leaf salt","spray palm firefly wing","palm foam salt")
zone(2548,"Riverglades",19,"willow seed oak petal pollen birch","willow seed oak firefly birch","heath samara reed")
zone(2652,"Shen'dralas echoes",20,"petal copper birch seed shard","petal wisp copper shard","samara petal shard")

-- A district can define its own climate. Otherwise it keeps the regional
-- layer with a characteristic second layer appropriate to its habitat.
local accents={
    town=profile("Street dust",5,"mote dust straw chaff","dust ember mote"),
    city=profile("Market stalls",4,"mote seed straw","dust ember"),
    stone=profile("Stone chips",6,"flint mica mote grit"),
    ridge=profile("Updraft",6,"flint grit feather"),
    ruin=profile("Old masonry",7,"mote flint mica wither"),
    field=profile("Cut grass",7,"chaff straw seed heath","straw chaff firefly"),
    magic=profile("Arcane remnants",6,"shard mote wisp","shard wisp wisp"),
    grit=profile("Gusts",6,"grit sundust husk straw"),
    barren=profile("Dry brush",6,"thorn grit wither"),
    mine=profile("Excavation",6,"ore flint mica mote"),hive=profile("Swarm",7,"wing wing spore husk"),
    forest=profile("Woodland",7,"oak birch samara","oak birch firefly"),
    grass=profile("Grass",6,"chaff heath seed","heath seed wing"),
    crypt=profile("Graves",5,"wither mote wisp"),wither=profile("Dead leaves",6,"wither twig mote"),
    river=profile("Riverbank",8,"willow reed reed spray","reed willow firefly spray"),
    glade=profile("Blossoms",6,"petal petal seed","wisp petal firefly"),
    pine=profile("Needles",6,"needle needle samara bracken","needle needle birch bracken"),
    spore=profile("Spores",7,"spore wing spore mote"),gloam=profile("Shadows",6,"wither wisp mistbank"),
    ash=profile("Ash",8,"ash char cinderleaf ember"),cinder=profile("Heat",9,"ember char ash spark"),
    forge=profile("Smithy",6,"ember spark char"),snow=profile("Frost",7,"crystal ice powder"),
    marsh=profile("Reeds",7,"reed wing willow","reed firefly spore"),swamp=profile("Marsh",7,"reed wing spore mistbank"),
    blight=profile("Decay",6,"wither spore twig"),red=profile("Red dust",6,"red sundust thorn")
}
local sands={
    town=profile("Desert streets",6,"straw grit scud husk","straw wing dust"),
    ruin=profile("Buried ruins",8,"loess flint sundust mica scud","flint mica wing sundust"),
    grit=profile("Dry scrub",7,"thorn straw scud sundust","thorn straw wing"),
    scrub=profile("Thistles",8,"thorn thorn straw husk sundust","thorn wing straw"),
    hive=profile("Hive entrance",7,"wing wing husk grit spore"),
    stone=profile("Weathered sandstone",6,"scud flint mica"),
    magic=profile("Crystal dust",7,"shard quartz mica")
}
local moonwell={
    glade=profile("Moonlit boughs",6,"wisp wing willow petal seed","wisp firefly wing willow"),
    magic=profile("Temple pools",8,"wing wisp wisp petal wing shard","wisp wisp wing firefly firefly shard"),
    town=profile("Lanterns",4,"petal wisp seed wing","wisp firefly seed petal"),
    river=profile("Silver banks",8,"wing wing wisp reed","firefly wisp wing firefly"),
    surface=profile("Pool surface",8,"wing wing wisp willow","wing wisp firefly firefly")
}
local dunes={[1446]=true,[1451]=true,[1441]=true,[1418]=true}
local frosty={[1426]=true,[1452]=true,[1416]=true}
local charred={[1427]=true,[1428]=true,[1419]=true}
local townCold=profile("Snow tracks",5,"mote powder straw","ember powder dust")
local fieldCold=profile("Snow stubble",6,"straw needle floe","straw needle powder")
local reeds=profile("Freshwater reeds",5,"reed seed wing","reed firefly wing")
local autumn={
    forest=profile("Autumn canopy",7,"oak maple russet samara","oak copper russet wing"),
    river=profile("Lakeside leaves",7,"reed willow spray copper","reed maple wing spray"),
    red=profile("Red clay",6,"red red twig flint"),
    grit=profile("Roadside",6,"red grit straw maple"),
    ridge=profile("Canyon wind",6,"flint red feather samara")
}
-- Coastal maps have inland woods and fields. Keep surf on the shoreline.
local inland={[1439]="pine",[2524]="jungle"}
function V.nativeHabitat(map,k)
    if k and k~="coast" and k~="island" and inland[map] then return inland[map] end
    return V.zones[map] and V.zones[map][3]
end
local townAsh=profile("Soot",5,"ember ash cinderleaf flint")
local shore=profile("Sea breeze",5,"salt spray foam","salt spray foam")
local flats=profile("Windblown salt",6,"scud salt mica salt","salt mica quartz")
local delta=profile("Shore wash",5,"salt foam scud","salt spray wing")
-- The surf, water surface, open islands and salt pans take over the main
-- habitat. A small trace connects them to the adjoining land.
local pineDrift=profile("Snow-laden boughs",6,"needle powder twig needle seed needle floe")
local pineFringe=profile("Scattered pines",5,"needle twig needle crystal floe")
local wooded={[2242]=true,[2247]=true,[2250]=true}
-- Consider both the local habitat (e.g. a grove on open grassland) and the
-- canopy retained around small landmarks. Open summits and burns stay dark.
local woods={forest=true,pine=true,glade=true,jungle=true,autumn=true,gloam=true,wither=true,
    redpass=true,satyr=true,cove=true,safe=true,sanctuary=true,webvale=true,fallen=true}
local fringeWoods={river=true,falls=true,springs=true,lumber=true,haunt=true,webbed=true,
    magic=true,aerie=true,ridge=true,corrupt=true,ruin=true,bridge=true,field=true,well=true}
function V.woodland(loc,k,base,grove)
    if k=="flight" or k=="surface" or k=="under" or k=="still" then return false end
    if woods[k] or grove then return true end
    if loc.custom then return false end
    local id=loc.entry and loc.entry[1]
    if k=="snow" then return loc.map==1452 and wooded[id] end
    if k=="spore" then return loc.map==1448 or id==2277 or id==16559 end
    return (fringeWoods[k] and woods[base]) or (k=="field" and id==16663)
end
local exposed={[2241]=true,[2249]=true,[2251]=true}
local den=profile("Yeti pelts",5,"tuft draft floe tuft mica shale mistbank")
local felCinders=profile("Fel updraft",7,"char ash spark ember cinderleaf","ember char spark ash spark")
-- These pockets have both a shoreline and a canopy. Keep the area ID
-- so a change of language or a local slider adjustment uses the same patch.
local harbour=profile("Palm gusts",6,"palm palm leaf seed husk","palm seed palm wing leaf")
local fringe=profile("Scattered fronds",4,"palm seed palm husk","palm wing seed palm")
local pool=profile("Oasis canopy",7,"palm leaf palm seed reed","palm firefly seed palm wing")
local function grove(name,n,day,night,detail)
    local p=profile(name,n,day,night)
    p.detail=detail
    return p
end
local barrens={
    [392]=grove("Ratchet palms",19,"palm spray foam salt seed leaf palm husk spray",
        "palm spray salt wing leaf foam palm seed spray",harbour),
    [391]=grove("Merchant Coast breeze",18,"spray foam salt palm husk spray grit seed",
        "spray salt foam wing palm spray husk",fringe),
    [720]=grove("Fray Island palms",19,"palm spray seed foam palm leaf salt",
        "spray palm wing salt foam leaf palm",harbour),
    [386]=grove("Forgotten Pools",18,"reed palm leaf wing seed palm reed",
        "reed wing palm firefly seed reed palm",pool),
    [387]=grove("Lushwater palms",21,"palm leaf reed palm wing seed fern palm",
        "palm fern firefly reed leaf wing palm",pool),
    [388]=grove("Stagnant Oasis reeds",18,"wing reed husk palm wing seed reed",
        "wing palm reed wing firefly husk reed",fringe)
}
function V.palmGrove(loc)
    if loc.map~=1413 or loc.covered or loc.group or loc.custom or not loc.entry then return end
    local ground=loc.key=="flight" and loc.terrain or loc.key
    if ground==loc.entry[3] then return barrens[loc.entry[1]] end
end
-- Most landmarks add to their surroundings. A true change of ground replaces
-- both layers. These recipes are parsed once, like the regional profiles.
local function landmark(key,title,day,night,current,air)
    local p=profile(title,7,day,night)
    p.overlay,p.current,p.air=true,current,air
    V.profiles[key]=p
end
local function ground(key,title,day,night,small,current,air)
    local p=profile(title,19,day,night)
    p.detail=profile(title,6,small)
    p.current,p.air=current,air
    V.profiles[key]=p
end
local function interior(key,title,pool,cave)
    local p=profile(title,cave and 20 or 13,pool)
    p.enclosed,p.cave=true,cave
    V.profiles[key]=p
end

-- Preserve the local season around smaller features.
landmark("lumber","Wood shavings","splinter twig splinter dust seed","twig splinter mote wing","canopy")
landmark("excavation","Open dig","ore dust shale flint splinter mica","flint dust ore mote shale","sweep")
landmark("wreck","Broken timbers","flint splinter mote dust splinter","splinter mote dust flint","sweep")
landmark("thorns","Briar seeds","thorn thorn husk twig tuft","twig thorn wing husk","grass")
landmark("webbed","Gossamer","silk wing silk twig husk","silk mote wing silk","bank")
landmark("haunt","Restless ground","wither dust mote bone spirit","mote spirit wisp bone wither","bank")
landmark("bones","Weathered bones","bone dust bone flint grit","bone spirit dust grit","sweep","grit")
landmark("well","Well grass","reed heath seed reed wing","wing reed seed firefly","bank","seed")
landmark("bridge","Stone span","spray flint grit mote spray","mistbank spray flint mote","bank","spray")
landmark("canal","Canal banks","spray mote reed splinter","mistbank wing spray mote","bank","spray")
landmark("sanctuary","Sacred grove","petal pollen wisp seed shard","wisp firefly petal spirit","canopy","shard")
landmark("coils","Workshop","ore steam flint spark arc dust","steam ore spark mote arc","thermal")
landmark("corrupt","Fel undergrowth","wither spore twig venom mote","venom wisp spore wither spirit","bank","spore")
landmark("ritual","Ritual smoke","incense shard mote dust spirit","spirit incense shard mote","bank","shard")
landmark("hatch","Swarm tunnels","wing husk wing silk grit","wing wing mote silk husk","bank","grit")
landmark("tainted","Tainted bank","venom reed spray spore mistbank","venom wing mistbank spore spray","bank","marsh")
landmark("poisonfalls","Bloodvenom spray","spray spray mistbank venom seep spray","spray mistbank spray venom seep","bank","marsh")
landmark("aerie","High thermals","feather feather seed mote heath","feather mote seed wisp","grass","seed")
landmark("kiln","Smithy smoke","ash ember char ore spark","ember ash char spark","thermal","char")

-- Different ground below the snow line, on ruined land and on open water.
ground("foothill","Alterac foothills","heath needle chaff twig seed flint","needle seed mote heath twig","flint needle samara","grass","needle")
ground("lakebank","Lordamere shore","reed willow spray needle reed seed","spray mistbank reed wing needle","spray mistbank reed","bank","spray")
ground("violet","Violet wards","shard mote rune pollen mote seed","shard wisp rune mote","vellum shard mote","bank","shard")
ground("fen","Oil slick","reed gas wing grit mote reed gas","gas wing reed mistbank wing","gas ore steam splinter","bank","marsh")
ground("dread","Dreadmist haze","red dust red grit ash mistbank","mistbank ash red dust ember","mistbank red ember","thermal","red")
ground("blightpool","Plague cauldron","wither straw spore chaff wing","spore wither wing spirit husk","gas venom spore mistbank","bank","spore")
ground("scar","Plague scar","grit spore dust bone wither","bone dust spirit spore","gas venom mote","sweep","spore")
ground("webvale","Spider haunt","wither twig mote silk wing","mote silk wing wisp","silk husk wing","bank","wither")
ground("saltwind","Open sea","spray salt foam spray mistbank","foam spray salt mistbank","spray foam salt","surf","foam")
ground("dock","Harbour breeze","spray salt splinter foam seed spray","foam spray mote wing salt","splinter foam spray","surf","foam")
ground("palmport","Palm shore","palm spray husk palm seed foam","palm wing spray seed","palm foam salt","surf","harbour")
ground("cliff","Rocky coast","spray salt flint grit foam","mistbank spray grit salt","foam flint spray","surf","foam")
ground("bastion","Stone battlements","grit dust flint splinter mote","flint dust mote ember","shale dust splinter","sweep","dust")
ground("fallen","Fallen timber","splinter twig dust grit needle","twig mote dust splinter","splinter dust flint","sweep","needle")
ground("hauntshore","Haunted coast","spray foam mote wither salt","spray mistbank spirit wisp","mote spirit foam","bank","foam")
-- Mourning's Rest has bare trees throughout. Replace Hyjal's pine canopy
-- and the overhead pollen here, even with local details switched off.
ground("deadwood","Haunted deadwood","twig splinter grit twig bone draft","twig splinter grit draft bone spirit","splinter spirit bone grit","bank","deadwood")
ground("dryruin","Parched ruins","wither grit flint dust thorn","mote grit twig wither","splinter dust flint","sweep","grit")
ground("bonepass","Bone ravine","dust flint grit bone husk","dust bone mote spirit","bone flint spirit","sweep","grit")
ground("burnt","Burnt ground","ash char cinderleaf dust grit","char ash ember dust","cinderleaf ash ember","thermal","ash")
ground("ruinedfarm","Scorched stubble","char ash straw dust cinderleaf","ash char husk straw","splinter ash straw","sweep","ash")
ground("scarredpass","Scorched pass","ash grit flint char dust","ash grit dust ember","flint ash grit","sweep","scorch")
ground("redpass","Redridge pass","oak maple copper grit red","copper oak russet dust","flint maple red","canopy","russet")
ground("satyr","Cursed thicket","wither twig spore mote wither","wither wisp spore spirit","shard venom twig","bank","spore")
ground("safe","Sheltered grove","leaf birch pollen seed petal","wisp firefly leaf seed","petal samara wisp","canopy","petal")
ground("engine","Machinery","mote ore dust steam flint","dust steam mote ore","arc steam spark","thermal","dust")
ground("skytemple","Wind shrine","petal seed pollen mote shard","wisp petal shard mote","feather rune shard","canopy","sky")
ground("dustpit","Arena dust","dust grit husk dust flint","grit dust mote straw","grit dust splinter","sweep","grit")
ground("felgate","Portal cinders","ash grit char ember red ash","ash ember char shard","spark shard ash rune","thermal","fel")
ground("tidal","Marsh shore","spray reed willow wing foam","reed spray wing mistbank","salt foam reed","surf","foam")
ground("cove","Island forest","leaf fern spray seed twig","leaf wing mistbank spray","foam spray leaf","surf","foam")

-- Caverns respect the cave intensity slider. Roofed buildings use normal
-- indoor rates and never inherit outdoor pollen or precipitation.
interior("silkcave","Webbed hollow","dust silk mote wing silk draft shale dust husk silk",true)
interior("coldcave","Frost den","tuft draft powder shale floe mica draft tuft dust mistbank",true)
interior("icevault","Dragon ice","floe crystal draft ice mica shard mistbank powder draft shard",true)
interior("den","Animal den","tuft dust shale draft mote bone dust tuft twig",true)
interior("felcave","Fel cavern","draft ash shale mote spark dust char incense ash shard",true)
interior("slime","Seeping ooze","seep spore gas mote venom mistbank draft shale seep",true)
interior("barrow","Barrow roots","dust spirit seed mote wisp draft dust twig shard",true)
interior("shadow","Shadow chamber","incense mote shard dust wisp spirit ember draft",true)
interior("vision","Spirit pools","mistbank wisp mote spirit seep draft shard",true)
interior("sandcave","Timeworn rock","dust grit mica mote quartz shard draft sundust rune",true)
interior("tunnel","Dwarven tunnel","dust draft mote dust mica draft flint dust mote shale dust draft",true)
interior("vault","Buried relics","dust mote flint mica rune mote sundust")
interior("study","Archive dust","dust mote vellum sundust dust vellum")
interior("arsenal","Arsenal dust","mote ore dust flint splinter grit")
interior("laboratory","Apothecary fumes","gas mote venom spore steam gas dust")
interior("conduit","Filtered runoff","mistbank seep mote gas silt venom seep")
interior("sanctum","Sanctum light","incense mote wisp dust shard spirit")
interior("ossuary","Burial air","draft dust bone mote dust spirit silk",true)

function V.layers(loc,k,h,legacy)
    if k=="yeti" then return k,den end
    local p=regional[loc.map]
    if loc.map==1457 and not loc.custom and not loc.covered and not loc.group and moonwell[k] then
        return k=="surface" and k or "glade",moonwell[k]
    end
    if not p or loc.covered or loc.group or loc.custom or k=="under" or k=="surface" or k=="flight" or k=="still" then return k end
    if h.overlay then return V.nativeHabitat(loc.map,k),h end
    if h.detail and h~=p then return k,h.detail end
    -- On scorched ground the ash replaces the forest or snow below it.
    -- Other volcanic landmarks, including Fire Plume, retain their surroundings.
    if k=="fel" then return k,felCinders end
    if k=="ash" and loc.map==1442 and loc.entry and loc.entry[1]==465 then return k,accents.ash end
    local palms=V.palmGrove(loc)
    if palms then return k,palms.detail,nil,palms end
    local native=V.nativeHabitat(loc.map,k)
    if legacy then return native,h,legacy end
    if loc.map==1452 and k=="snow" then
        local id=loc.entry and loc.entry[1]
        return k,wooded[id] and pineDrift or exposed[id] and p.detail or pineFringe
    end
    if native==k then return k,k==V.zones[loc.map][3] and p.detail or nil end
    local overlay=accents[k]
    if dunes[loc.map] then overlay=sands[k] or overlay end
    if loc.map==1433 then overlay=autumn[k] or overlay end
    if frosty[loc.map] and k=="town" then overlay=townCold end
    if frosty[loc.map] and k=="field" then overlay=fieldCold end
    if charred[loc.map] and k=="town" then overlay=townAsh end
    if k=="coast" or k=="island" then return k,dunes[loc.map] and delta or shore end
    if k=="saltflat" then return k,flats end
    if loc.map==2548 and k=="river" then return k,regional[2548].detail end
    if k=="river" and (dunes[loc.map] or loc.map==1413 or loc.map==1411) then return k,reeds end
    if k=="snow" and not frosty[loc.map] then return k,regional[1452].detail end
    if k=="sand" and V.zones[loc.map][3]~="sand" then return k,sands.grit end
    if overlay then return native,overlay end
    return k,p.detail
end
-- Narrow bursts move a handful of existing local particles together.
-- Leave the independent crater vents, waterfalls and springs alone.
local currents={
    snow="flurry",froststeam=false,falls=false,springs=false,tar=false,
    forest="canopy",glade="canopy",autumn="canopy",pine="canopy",jungle="canopy",
    wither="canopy",grass="grass",field="grass",ridge="grass",city="grass",
    river="bank",coast="surf",island="surf",hive="bank",marsh="bank",
    swamp="bank",spore="bank",gloam="bank",blight="bank",magic="bank",
    ash="thermal",cinder="thermal",forge="thermal",fel="thermal",
    stone="sweep",red="sweep",grit="sweep",barren="sweep",saltflat="sweep"
}
function V.current(loc,k,base)
    if loc.map==1457 then return end
    if loc.map==1449 or loc.covered or loc.group or loc.custom or k=="town" or k=="shelter" then return end
    if V.profiles[k].current then return V.profiles[k].current end
    if base=="sand" then return "whirl" end
    if currents[k]~=nil then return currents[k] end
    return currents[base]
end
