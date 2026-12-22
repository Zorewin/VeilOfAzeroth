local _,V=...
local names,index={},{}
local function norm(s)
    return (s or ""):gsub("’","'"):gsub("^%s+",""):gsub("%s+$",""):lower()
end
local function public(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local function read(fn,...)
    if not fn then return nil end
    local ok,v=pcall(fn,...)
    if ok then return public(v) end
    return nil
end
V.read=read
local function localized(id)
    if id<=0 then return end
    local n=read(C_Map and C_Map.GetAreaInfo or GetAreaInfo,id)
    if n and n~="" then return n end
end
V.norm=norm
V.regionNames={}
V.regionRows={}
local function register(id,title,rows)
    V.regionNames[id]=title
    local lookup,list={},{}
    index[id]=lookup;V.regionRows[id]=list
    for _,entry in ipairs(rows or {}) do
        local key=norm(entry[2])
        local row=lookup[key] or entry
        if not lookup[key] then
            lookup[key]=row
            row.display=localized(row[1]) or row[2]
            list[#list+1]=row
        end
        local localName=localized(entry[1])
        if localName then lookup[norm(localName)]=row end
    end
end
function V.buildIndex()
    for m,z in pairs(V.zones) do
        names[norm(z[2])]=m
        names[norm(localized(z[1]) or z[2])]=m
        register(m,localized(z[1]) or z[2],V.areas[m])
    end
    for id,title in pairs(V.instanceNames) do register(-id,title,V.rooms[id]) end
    -- Alternate English labels for the same IDs in Forever map data.
    index[1416]["dalaran crater"]=index[1416].dalaran
    index[1447]["legash encampment"]=index[1447]["legashi encampment"]
    local hyjal=index[2482]
    for _,alias in ipairs({"mournings rest","morning's rest","mornings rest"}) do
        hyjal[alias]=hyjal["mourning's rest"]
    end
    names.hyjal=2482;names.stormwind=1453
end
local function decode()
    -- V.weather protects this entire read. Accept records and numeric pairs.
    -- Never infer precipitation from an area or time.
    if not C_Weather or not C_Weather.GetCurrentWeather then return "unknown",0 end
    local wx,grade=C_Weather.GetCurrentWeather()
    local k,n=public(wx),public(grade)
    if type(k)=="table" then
        if issecretvalue and (issecretvalue(k.intensity) or issecretvalue(k.type)) then return "unknown",0 end
        n=k.intensity or public(k.weatherIntensity)
        k=k.type or public(k.weatherType)
    end
    if type(k)~="number" or type(n)~="number" or not (n>=0 and n<=100) then return "unknown",0 end
    local w=Enum and Enum.WeatherType or {}
    n=math.min(1,math.max(0,n>1 and n/100 or n))
    if k==(w.Clear or 0) then return "clear",0 end
    if k==(w.Miscellaneous or 4) then return "misc",n end
    if n==0 then return "clear",0 end
    if k==(w.Rain or 1) then return "rain",n end
    if k==(w.Snow or 2) then return "snow",n end
    if k==(w.Sandstorm or w.SandStorm or 3) then return "sand",n end
    return "unknown",0
end
function V.weather()
    local ok,k,n=pcall(decode)
    if ok then return k,n end
    return "unknown",0
end
function V.world()
    local _,kind,_,_,_,_,_,id=GetInstanceInfo()
    local h,m=GetGameTime()
    local sky,power=V.weather()
    return {map=read(C_Map and C_Map.GetBestMapForUnit,"player"),instance=public(id),
        kind=public(kind),zone=read(GetRealZoneText) or "",sub=read(GetSubZoneText) or "",
        mini=read(GetMinimapZoneText) or "",indoors=read(IsIndoors),swim=read(IsSwimming),
        dive=read(IsSubmerged),taxi=read(UnitOnTaxi,"player") or read(IsFlying),mounted=read(IsMounted),
        pvp=read((C_PvP and C_PvP.GetZonePVPInfo) or GetZonePVPInfo)=="arena",
        hour=(public(h) or 12)+(public(m) or 0)/60,sky=sky,power=power}
end
local function infer(n)
    if n:find("great forge") or n:find("molten core") then return "forge" end
    if n:find("waterfall") or n:find("%f[%a]falls$") then return "falls" end
    if n:find("excavation") or n:find("quarry") or n:find("dig ?site") then return "excavation" end
    if n:find("logging camp") or n:find("lumber camp") then return "lumber" end
    if n:find("barrow den") then return "barrow" end
    if n:find("shipwreck") or n:find("%f[%a]docks?%f[%A]") then return "dock" end
    if n:find("hot springs") then return "springs" end
    if n:find("canal") then return "city" end
    if n:find("tavern") or n:find("%f[%a]inn%f[%A]") then return "shelter" end
    if n:find("%f[%a]mines?%f[%A]") then return "mine" end
    if n:find("cave") or n:find("tunnel") or n:find("grotto") or n:find("burrow") then return "cave" end
    if n:find("crypt") or n:find("catacomb") then return "crypt" end
    if n:find("shore") or n:find("beach") or n:find("harbor") or n:find("coast") then return "coast" end
    if n:find("river") or n:find("lake") or n:find("pond") then return "river" end
    if n:find("marsh") or n:find("bog") then return "marsh" end
    if n:find("orchard") or n:find("farm") then return "field" end
    if n:find("ruins") then return "ruin" end
    if n:find("grove") or n:find("forest") then return "forest" end
    if n:find("ridge") or n:find("summit") then return "ridge" end
    if n:find("shrine") or n:find("pylon") then return "magic" end
    if n:find("hive") then return "hive" end
    if n:find("village") or n:find("outpost") then return "town" end
end
local function yetiName(name)
    return (name:find("yeti",1,true) or name:find("ice thistle",1,true) or name:find("icethistle",1,true))
        and (name:find("cave",1,true) or name:find("cavern",1,true) or name:find("den",1,true))
end
local function interior(k,n)
    if V.profiles[k] and V.profiles[k].enclosed then return true end
    if k=="yeti" then return true end
    if k=="cave" or k=="fungus" or k=="lava" or k=="wet" or k=="shelter" or k=="hall" then return true end
    if k=="mine" then return not (n:find("quarry") or n:find("excavation") or n:find("dig ?site")) end
    return k=="crypt" and (n:find("crypt") or n:find("catacomb") or n:find("tomb") or n:find("barrow"))
end
-- Outdoor labels can persist through a cave mouth. Switch a mixed site
-- only under a confirmed roof. Separate interior names still win first.
local roof={excavation="mine",hatch="hive",corrupt="felcave",satyr="felcave",
    sanctuary="sanctum",magic="sanctum",skytemple="sanctum",bastion="hall",kiln="forge",
    coils="engine",ritual="sanctum",scar="ossuary",dread="felcave",felgate="felcave"}
local roofSites={
    [1416]={["crushridge hold"]="den"},
    [1417]={["drywhisker gorge"]="mine",["boulder'gor"]="cave"},
    [1423]={["the undercroft"]="ossuary"},
    [1424]={["dun garok"]="hall",["darrow hill"]="den"},
    [1426]={["ironband's compound"]="mine"},
    [1428]={["dreadmaul rock"]="cave"},
    [1432]={["mo'grosh stronghold"]="cave"},
    [1434]={["mosh'ogg ogre mound"]="cave"},
    [1438]={["ban'ethil hollow"]="barrow"},
    [1439]={["cliffspring falls"]="wet"},
    [1444]={["rage scar hold"]="den"},
    [1445]={wyrmbog="lava",["the dragonmurk"]="lava"},
    [1452]={mazthoril="icevault",["owl wing thicket"]="coldcave",["frostsaber rock"]="coldcave"}
}
function V.resolve(s,db)
    if s.pvp or s.kind=="pvp" or s.kind=="arena" or (s.map and s.map>=1459 and s.map<=1461) then
        return nil,"PvP"
    end
    local inst=s.kind and s.kind~="none"
    local map=s.map==2665 and 2521 or s.map
    if inst and s.instance~=2997 then
        local id=s.instance==2921 and 533 or s.instance or 0
        local dungeon=s.kind=="party" and id~=369
        if dungeon then
            if db.dungeons==false then return nil,"Dungeons off" end
        elseif not db.instances then return nil,"Instances off" end
        local floors=V.floors[id]
        local entries=index[-id] or {}
        local place=s.sub or ""
        if not entries[norm(place)] and (norm(place)==norm(s.zone) or norm(place)==norm(V.instanceNames[id])) then place="" end
        local entry=entries[norm(place)] or entries[norm(s.mini)]
        if entry then place=entry.display
        elseif place=="" and V.floorNames[map] then
            entry=entries[norm(V.floorNames[map])]
            if entry then place=entry.display end
        end
        if dungeon and place=="" and s.mini and norm(s.mini)~=norm(s.zone) and norm(s.mini)~=norm(V.instanceNames[id]) then
            place=s.mini
        end
        local mark=place~="" and (-id.."|"..norm(entry and entry[2] or place)) or nil
        local choice=mark and db.overrides[mark]
        if not V.profiles[choice] then choice=nil end
        local key=choice or (entry and entry[3]) or infer(norm(place)) or (floors and floors[map]) or V.instances[id] or "hall"
        return {key=s.dive and "under" or key,map=map or 0,instance=id,group=true,region=-id,
            covered=true,place=mark and place or s.zone,mark=mark,custom=choice,entry=entry,
            dungeon=dungeon,rate=dungeon and 1 or .42}
    end
    if s.instance==2997 then map=2524 end
    if not V.zones[map] then map=names[norm(s.zone)] or map or 0 end
    local z=V.zones[map]
    local sub,mini=norm(s.sub),norm(s.mini)
    local entries=index[map]
    if map==1413 then
        -- Some labels omit the article, or use Ratchet as the zone itself.
        if not entries[sub] and entries["the "..sub] then sub="the "..sub end
        if not entries[mini] and entries["the "..mini] then mini="the "..mini end
    end
    if entries and sub=="" and mini=="" and entries[norm(s.zone)] and not names[norm(s.zone)] then sub=norm(s.zone) end
    if not (entries and entries[sub]) and (names[sub] or norm(s.zone)==sub) then sub="" end
    if not (entries and entries[mini]) and (names[mini] or norm(s.zone)==mini) then mini="" end
    local entry=entries and entries[sub]
    local hills=map==1452 and ((entry and entry[1]==2247) or sub=="icethistle hills")
    local key=entry and entry[3] or infer(sub)
    local place=entry and entry.display or s.sub
    if mini~="" and mini~=sub then
        local alt=entries and entries[mini]
        local k=alt and alt[3] or infer(mini)
        -- The port is more specific than the surrounding strip of coast.
        local port=map==1413 and alt and alt[1]==392 and key=="coast"
        if sub=="" or port or (k and (not key or interior(k,mini))) then
            sub,place,entry,key=mini,alt and alt.display or s.mini,alt,k
        end
    end
    -- The minimap can keep the outdoor name through the cave mouth.
    -- Route the interior through its own catalogue row so a cave adjustment
    -- never changes the forest outside. Flying and swimming still take priority.
    if map==1452 and entries and not s.taxi and not s.swim and not s.dive then
        hills=hills or (entries[mini] and entries[mini][1]==2247) or mini=="icethistle hills"
        if yetiName(sub) or yetiName(mini) or (hills and (s.indoors or key=="cave")) then
            entry=entries["ice thistle cave"]
            sub,place,key=norm(entry[2]),entry.display,entry[3]
        end
    end
    local mark=sub~="" and (map.."|"..(entry and norm(entry[2]) or sub)) or nil
    local oldMark=mark and entry and (map.."|"..norm(entry.display))
    local custom=mark and (db.overrides[mark] or db.overrides[oldMark])
    if not V.profiles[custom] then custom=nil end
    local covered=s.indoors or interior(key,entry and norm(entry[2]) or sub) or map==1455 or map==1458
    if custom then
        key=custom
        covered=interior(key,sub) or key=="crypt" or key=="forge" or s.indoors
    elseif s.indoors and not s.taxi and roofSites[map] and entry and roofSites[map][norm(entry[2])] then
        key=roofSites[map][norm(entry[2])]
    elseif s.indoors and not ((map==1455 or map==1458) and entry) and not interior(key,entry and norm(entry[2]) or sub) and key~="forge" and key~="crypt"
        and key~="hive" and key~="mine" then
        -- Outdoor names can persist under the rock. Only reinterpret them
        -- with a confirmed roof, after local overrides and known interiors.
        if roof[key] then key=roof[key]
        elseif key=="spore" then key="fungus"
        elseif key=="cinder" or key=="ash" or key=="fel" then key="lava"
        elseif map==1449 and (sub=="" or (entry and entry[1]==541)) then key="cave"
        else key=(map==1455 and "hall") or (map==1458 and "crypt") or "shelter" end
    end
    local terrain
    if s.taxi then
        terrain=(key and not covered and key~="town" and key~="city") and key or V.nativeHabitat(map,key)
    end
    if s.dive then key="under";covered=true
    elseif s.taxi then key="flight";covered=false
    elseif s.swim then key="surface" end
    local rate=(map>=1453 and map<=1458) and .65 or 1
    if s.mounted and not s.taxi then rate=rate*.78 end
    return {map=map,region=map,entry=entry,key=key or (z and z[3]) or "neutral",waterfall=not custom and entry and entry[1]==1765,
        place=mark and place or (s.zone~="" and s.zone or (z and z[2]) or "Open world"),
        terrain=terrain,covered=not not covered,rate=rate,mark=mark,oldMark=oldMark,custom=custom}
end
function V.previewLocation(i,loc)
    local x=V.samples[i]
    if not x or x[2]==0 then return loc end
    local z=V.zones[x[2]]
    local k=x[4] or z[3]
    local row=index[x[2]] and index[x[2]][norm(x[3])]
    return {map=x[2],region=x[2],mark=row and (x[2].."|"..norm(row[2])),entry=row,key=k,place=x[3],rate=1,demo=true,terrain=z[3],
        covered=interior(k,"") or k=="hive" or k=="under" or k=="forge"}
end
