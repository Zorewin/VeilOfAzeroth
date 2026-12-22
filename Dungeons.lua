local _,V=...
-- Each dungeon carries one continuous population. The room population and
-- occasional short event are resolved separately, even on the same floor.
local accents,themes={},{}
V.dungeonThemes=themes
local function detail(id,title,n,pool,style,event)
    local p=V.profile(title,n,pool)
    p.style=style
    p.event=V.profile("",0,event).day
    accents[id]=p
end
detail("rubble","Shifting rock",6,"shale dust mica mote flint","fall","shale shale dust flint")
detail("timber","Broken timbers",6,"splinter dust straw mote ore","fall","splinter dust splinter shale")
detail("foundry","Foundry showers",8,"ember spark ash char ore ember","vent","spark ember spark steam")
detail("lava","Lava vents",9,"ember char ash spark steam ember","vent","steam spark ember ember")
detail("soot","Soot gusts",7,"ash ash char cinderleaf ember","sweep","char ash ember cinderleaf")
detail("hearth","Hearth smoke",5,"incense mote dust ember sundust","coil","incense ember sundust")
detail("pipes","Leaking pipes",6,"steam mote arc ore dust","vent","steam steam arc spark")
detail("coils","Unstable coils",7,"arc arc mote spark ore","pulse","arc arc spark")
detail("toxic","Alchemical vapour",7,"venom spore gas mote venom","vent","gas venom spore")
detail("clean","Filtered air",4,"mote mica mote dust","sweep","mote dust")
detail("surf","Cove spray",8,"spray foam mistbank splinter spray","bank","foam spray spray mistbank")
detail("pool","Pool mist",6,"seep mistbank silt mote spray","bank","mistbank spray silt")
detail("falls","Falling spray",8,"spray spray mistbank seep foam","bank","spray foam mistbank spray")
detail("insects","Disturbed insects",6,"wing reed seed wing mistbank","swarm","wing wing wing seed")
detail("bloom","Spore bloom",7,"spore spore fern wing venom","coil","spore spore wing")
detail("dream","Dream lights",7,"firefly wisp petal pollen spirit","pulse","wisp firefly spirit")
detail("vines","Tangled canopy",7,"fern leaf seed twig wing","canopy","fern seed leaf wing")
detail("garden","Garden breeze",6,"petal willow pollen birch seed","canopy","petal willow seed")
detail("needles","Needle fall",6,"needle twig seed pollen","canopy","needle seed needle")
detail("web","Hanging silk",5,"silk silk dust wing husk","fall","silk wing silk")
detail("fur","Den draught",6,"tuft tuft dust bone straw","sweep","tuft dust tuft")
detail("chill","Cold draught",5,"tuft mistbank spirit draft dust","bank","mistbank draft spirit")
detail("bones","Bone fragments",6,"bone bone dust shard ash","fall","bone dust bone")
detail("souls","Restless echoes",6,"spirit mote spirit wisp dust","coil","spirit spirit mote")
detail("library","Loose pages",6,"vellum dust mote vellum sundust","sweep","vellum vellum dust")
detail("chapel","Candle smoke",6,"incense sundust spark mote incense","coil","incense sundust spark")
detail("vault","Buried mechanisms",6,"rune mica flint ore dust","pulse","rune mica rune")
detail("arcane","Arcane residue",7,"shard rune wisp mote shard","pulse","shard rune shard")
detail("hex","Ritual smoke",6,"venom spirit incense shard","coil","venom spirit spirit")
detail("sand","Sand eddies",7,"sand grit quartz husk dust","sweep","sand sand grit husk")
detail("thorns","Briar seeds",6,"thorn twig seed tuft husk","sweep","husk thorn seed")
detail("drill","Marching dust",6,"straw grit dust splinter","sweep","grit dust straw")
detail("rime","Frost drift",7,"powder ice crystal powder","fall","ice powder crystal")
detail("cinders","Burning scraps",8,"ash cinderleaf ember vellum char","vent","ash ember cinderleaf")
detail("cells","Prison dust",5,"straw dust mote flint","fall","shale dust straw")
detail("bats","Cavern wings",6,"wing wing mote silk ash","swarm","wing wing silk")
detail("relics","Relic dust",5,"mote dust rune mica shard","pulse","rune shard mica")
detail("cryptweb","Tomb silk",6,"silk dust bone spirit mote","fall","dust silk bone")
detail("brook","Root mist",6,"mistbank leaf seep seed twig","bank","mistbank leaf seep")
detail("sacrifice","Offering smoke",6,"incense ember bone spirit","coil","incense spirit ember")
detail("scarabs","Scarab wings",6,"wing wing husk grit dust","swarm","wing wing husk sand")
detail("prison","Binding field",6,"shard rune arc spirit dust","pulse","rune arc shard")
detail("nest","Nest down",6,"tuft ash char dust bone","fall","tuft ash ash")
local function theme(id,title,n,base,default,byKind)
    assert(V.instanceNames[id] and accents[default])
    themes[id]={base=V.profile(title,n,base),default=default,byKind=byKind or {},rooms={}}
end
-- Stable instance IDs. The live instance type always takes precedence over
-- this catalogue, as some Forever maps also have raid or scenario versions.
theme(389,"Chasm embers",15,"ash char ember dust ash flint","lava")
theme(36,"Pit props",14,"dust splinter ore mote dust mica","timber",{forge="foundry",coast="surf",hall="timber"})
theme(43,"Emerald vapour",15,"mote spore pollen mistbank firefly dust","pool",{glade="dream",cave="bats",fungus="bloom"})
theme(33,"Haunted keep",13,"mote tuft dust spirit ash dust","chill",{hall="hearth",magic="arcane",gloam="chill",stone="chill"})
theme(48,"Drowned moon",14,"silt mistbank mote shard dust wisp","pool",{magic="dream",ruin="vault"})
theme(34,"Stockade draught",13,"dust straw splinter mote dust flint","cells")
theme(47,"Thorn burrows",15,"twig husk dust tuft mote thorn","thorns")
theme(90,"Irradiated air",15,"mote ore dust venom spark gas","coils",{hall="clean",forge="pipes"})
theme(189,"Scarlet candlelight",13,"dust mote sundust incense dust ash","chapel",{crypt="souls",hall="library",forge="foundry",magic="chapel",forest="garden",glade="garden",grit="drill"})
theme(129,"Briar grave",14,"bone dust tuft mote spirit husk","bones",{wither="thorns",magic="hex",cave="fur"})
theme(70,"Titan sediment",15,"dust mica flint sundust ore dust","rubble",{mine="timber",forge="foundry",magic="vault",hall="vault"})
theme(209,"Troll sand",16,"sand grit husk wing dust quartz sand spirit","sand",{magic="hex",crypt="souls",ruin="hex"})
theme(349,"Crystal pollen",15,"pollen spore mica mote shard mistbank","pool",{fungus="bloom",spore="toxic",glade="dream",falls="falls"})
theme(109,"Sunken incense",14,"mistbank wing spore spirit dust reed","insects",{crypt="souls",magic="hex",glade="dream",wet="pool",fungus="toxic",cinder="foundry"})
theme(230,"Black iron",15,"ash flint dust char mote ore","foundry",{ash="soot",hall="cells",magic="arcane",cave="rubble",grit="drill",crypt="souls",cinder="lava",lava="lava",shelter="hearth"})
theme(229,"Dragon smoke",16,"ash ember char flint dust cinderleaf","soot",{cave="fur",hall="drill",lava="lava",forge="foundry",cinder="lava",hive="web",magic="hex"})
theme(429,"Highborne motes",14,"pollen mote shard dust petal wisp","arcane",{jungle="vines",glade="garden",grit="drill",hall="fur",spore="toxic"})
theme(289,"Necromantic dust",14,"dust spirit mote bone dust vellum","souls",{hall="library",magic="hex",spore="toxic"})
theme(329,"Burning streets",16,"ash char cinderleaf dust ember spirit","cinders",{wither="souls",crypt="bones",magic="chapel",forge="foundry",hall="library"})
theme(3065,"Thane gold",14,"ore sundust flint dust mica mote","vault",{forge="foundry",crypt="souls"})
theme(2999,"Lost capital",14,"ash mote dust spirit vellum wither","souls",{town="timber",river="pool",ruin="rubble"})
theme(2998,"Marsh excavation",15,"dust flint reed pollen wing ore","timber",{magic="vault",forest="garden",marsh="insects"})
theme(2959,"Violet city",14,"mote shard pollen vellum rune dust","arcane",{wet="pipes",hall="library",shelter="hearth",spore="toxic",town="library",glade="garden"})
theme(2970,"Sunken masonry",15,"silt mote mistbank seep shard flint","pool",{hall="library",magic="hex",ruin="souls"})
theme(2994,"Island prison",13,"dust mote straw splinter silt ash","cells")
theme(2974,"Blackmaw roots",15,"dust tuft mote seed spore twig","fur",{fungus="bloom",forest="needles",wet="pool",spore="toxic",magic="hex"})
theme(3001,"Shaper light",14,"mica rune pollen shard mote sundust","vault",{jungle="vines",magic="arcane",grass="garden",ridge="rubble",springs="falls"})
theme(3052,"Buried whispers",14,"mote spirit dust spore silk shard","souls",{magic="hex",wet="pool",fungus="bloom",hive="web",hall="cells",cave="rubble"})
theme(2981,"Dream boughs",15,"needle pollen seed mote firefly petal","needles",{glade="dream",forest="vines",magic="arcane",wet="pool",snow="rime",crypt="souls",cave="rubble"})
theme(3109,"Manor gloom",13,"mote dust silk spirit tuft vellum","hearth")
theme(2784,"Fel canopy",15,"spore ash venom seed fern mote","toxic",{fungus="bloom"})
theme(2875,"Buried magic",14,"spirit dust bone rune silk mote","souls")
theme(2817,"Barrow light",13,"mote wisp pollen silk dust mica","dream")
theme(2791,"Cliff winds",15,"dust mica grit tuft flint powder","rime")
theme(2804,"Faceted light",14,"mica shard flint rune dust quartz","vault")
theme(2807,"Scorched streets",15,"ash splinter vellum char dust ember","cinders")
theme(2902,"Scarab shells",14,"sand wing mica husk dust bone","scarabs")
theme(2789,"Scorched earth",15,"ash char venom dust ember flint","lava")
theme(3039,"Ogre workings",15,"dust flint mote splinter shale ore","timber")

-- A room can differ from another with the same general habitat.
local function rooms(id,accent,names)
    assert(accents[accent])
    for name in names:gmatch("[^|]+") do themes[id].rooms[V.norm(name)]=accent end
end
rooms(36,"surf","Ironclad Cove")
rooms(33,"fur","The Vacant Den")
rooms(33,"souls","Upper Observatory|Lord Godfrey's Chamber")
rooms(43,"insects","Winding Chasm")
rooms(48,"hex","Aku'mai's Lair")
rooms(90,"coils","Engineering Labs|Tinkers' Court|The Hall of Gears")
rooms(90,"toxic","Launch Bay")
rooms(90,"hearth","The Dormitory")
rooms(189,"library","Library|Athenaeum")
rooms(189,"chapel","Cathedral|Crusader's Chapel|The Grand Vestibule")
rooms(189,"drill","Hall of Champions|Footman's Armory")
rooms(189,"bones","Honor's Tomb")
rooms(189,"arcane","Gallery of Treasures")
rooms(70,"rubble","Dig Two|The Stone Vault")
rooms(70,"arcane","Temple Hall")
rooms(349,"toxic","Poison Falls|The Noxious Hollow")
rooms(230,"pipes","The Manufactory")
rooms(230,"vault","The Black Vault")
rooms(230,"drill","East Garrison|West Garrison")
rooms(230,"chapel","The Imperial Seat")
rooms(230,"hearth","The Grim Guzzler")
rooms(230,"cinders","The Lyceum")
rooms(229,"web","Skitterweb Tunnels")
rooms(229,"drill","Blackrock Stadium")
rooms(429,"dream","The Shrine of Eldretharr")
rooms(289,"bones","The Great Ossuary|Vault of the Ravenian")
rooms(289,"arcane","The Reliquary")
rooms(289,"souls","The Viewing Room")
rooms(329,"souls","The Gauntlet|Slaughter Square")
rooms(329,"chapel","The Hall of Lights|Alonsus Chapel")
rooms(2959,"library","The Scribes' Sacellum|The Linguist's Lounge")
rooms(2970,"souls","Sunken Hollow")
rooms(2974,"fur","Bonesnout's Thicket")
rooms(3001,"dream","Walk of Communion")
rooms(3052,"vault","Shimmering Cavern")
rooms(3052,"bats","Blackmaw Den")
rooms(2981,"vault","The Sunken Monolith")
rooms(48,"relics","Moonshrine Ruins")
rooms(109,"sacrifice","The Pit of Sacrifice")
rooms(189,"drill","Crusader's Armory|Armory")
rooms(229,"nest","The Rookery")
rooms(229,"fur","Halycon's Lair")
rooms(229,"drill","Hall of Blackhand")
rooms(230,"hearth","The Domicile")
rooms(329,"drill","The Scarlet Bastion")
rooms(329,"relics","The Hoard")
rooms(429,"prison","Prison of Immol'Thar")
rooms(2959,"prison","The Violet Hold")
rooms(2959,"bloom","Fel Grove")
rooms(2970,"hex","Altar of the Serpent")
rooms(2981,"brook","The Undergrove")
rooms(3052,"cryptweb","Vor'danaar Prison")
for _,name in ipairs({"lava","foundry","soot","cinders"}) do accents[name].hot=true end

-- Most doors change the detail layer only. Replace the continuous layer
-- too where the old material would be out of place on the other side.
local function air(id,names,title,kinds)
    local t=themes[id]
    local p=V.profile(title,t.base.count,kinds)
    t.air=t.air or {}
    for name in names:gmatch("[^|]+") do t.air[V.norm(name)]=p end
end
air(90,"The Clean Zone","Filtered chamber","mote dust mica mote flint")
air(90,"The Dormitory","Abandoned bunks","dust mote splinter straw ore")
air(36,"Ironclad Cove","Ship timbers","mote splinter salt mistbank spray dust")
air(109,"The Pit of Sacrifice|Sanctum of the Fallen God","Ritual embers","incense dust spirit mote ember")
air(189,"Chapel Gardens|Huntsman's Cloister","Cloister gardens","leaf seed pollen mote petal")
air(229,"Halycon's Lair|Tazz'Alaor|Tazz'Alor","Smoky dens","ash tuft dust bone flint")
air(229,"Skitterweb Tunnels","Spun silk","silk dust ash mote shale")
air(289,"The Great Ossuary|Vault of the Ravenian","Burial vaults","dust bone mote spirit draft")
air(329,"Alonsus Chapel|The Hall of Lights","Chapel dust","mote ash dust incense spirit")
air(329,"The Hoard|The Scarlet Bastion","Bastion halls","dust flint ash splinter mote")
air(429,"The Maul|Gordok Commons","Ogre dust","dust grit splinter straw mote")
air(429,"Prison of Immol'Thar","Binding runes","shard rune spirit mote draft")
air(2959,"Sewer|The Underbelly","Drain mist","mistbank seep gas draft mote")
air(2959,"The Violet Hold","Violet wards","shard mote dust rune arc")
air(2959,"Fel Grove|The Agronomical Apothecary","Volatile spores","spore leaf venom mote gas")
air(2970,"Deep Archives","Damp archives","vellum dust shard mote mistbank")
air(2981,"Burial Chamber|Hyjal Caverns","Deep stone","flint dust draft spirit mica")
air(2981,"Southern Peaks","Summit wind","powder ice needle floe crystal")
air(2981,"The Sunken Monolith","Ancient monolith","shard rune mistbank flint mote")
air(2998,"Site of the Guardian","Ancient dig","rune mote dust mica flint")
air(3001,"Ruby Spring","Spring mist","mistbank mica seep spray shard")
air(3052,"Silken Hollow","Silk shrouds","silk dust draft wing mote")
air(3052,"Shimmering Cavern","Crystal glints","draft mica shard flint mote")

-- Additional named spots reported by clients, including newly discovered rooms.
-- Tints only touch a newly born particle. Older particles retain their colour
-- across doorways and continue to fade normally.
local palettes={
    [33]={spirit={.60,.79,1},mistbank={.70,.83,.97}},
    [43]={spirit={.43,1,.69},wisp={.52,1,.71},spore={.64,.98,.44}},
    [48]={wisp={.56,.80,1},shard={.73,.91,1}},
    [90]={venom={.62,1,.16},mote={.64,.86,.51}},
    [109]={spirit={.29,.94,.65},shard={.52,.88,.48}},
    [209]={spirit={.91,.54,1},venom={.75,.31,.89}},
    [349]={shard={.94,.57,1},spore={.99,.64,.34},wisp={.67,.88,1}},
    [429]={wisp={.61,.71,1},shard={.71,.56,1}},
    [289]={spirit={.38,.99,.79},rune={.5,.87,1}},
    [329]={incense={1,.66,.42},spirit={.54,.81,.76}},
    [2959]={rune={.85,.56,1},wisp={.78,.65,1}},
    [3052]={mote={.61,.63,.94},wisp={.38,.8,.95}},
    [2970]={shard={.29,.85,1},rune={.46,.92,.79}}
}
local clues={
    {"foundry","foundry"},{"forge","foundry"},{"laboratory","toxic"},{"library","library"},
    {"armory","drill"},{"chapel","chapel"},{"web","web"},{"altar","hex"},{"temple","hex"},
    {"grave","souls"},{"crypt","souls"},{"tomb","bones"},{"hive","insects"},{"pool","pool"},
    {"waterfall","falls"},{"fountain","pool"},{"cage","cells"},{"den of","fur"},{"vault","vault"},
    {"garden","garden"},{"grotto","pool"},{"cavern","rubble"},{"lava","lava"},{"sewer","pipes"}
}
function V.dungeonLayout(loc)
    if not loc.dungeon or loc.custom or loc.key=="under" then return end
    local theme=themes[loc.instance]
    if not theme then return end
    local name=V.norm(loc.entry and loc.entry[2] or loc.place)
    local accent=theme.rooms[name]
    if not accent and loc.mark and not loc.entry then
        for _,clue in ipairs(clues) do
            if name:find(clue[1],1,true) then accent=clue[2];break end
        end
    end
    return theme.air and theme.air[name] or theme.base,accents[accent or theme.byKind[loc.key] or theme.default],palettes[loc.instance]
end
