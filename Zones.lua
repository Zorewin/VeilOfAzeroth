local _,V=...
-- Regional trim is a second pass over the global sliders, so a change of
-- preset never overwrites the places the player has tuned. Sparse values
-- inherit from their parent, then fall back to a neutral midpoint.
V.trims={
    {"amount","Density","Number of airborne particles. 50% uses the global mix, 100% doubles it."},
    {"scale","Particle size","Scale in this location. From half size at 0% to double size at 100%."},
    {"alpha","Opacity","Visibility of airborne particles. Zero hides them in this location."},
    {"breeze","Wind","Strength of the wind. Turning and travel keep their own controls."},
    {"detail","Local details","Adjust the second layer, such as sand gusts, salt spray and vent steam."}
}
local trimKeys={}
for _,row in ipairs(V.trims) do trimKeys[row[1]]=true end
local function sorted(a,b)return a.title:lower()<b.title:lower()end
local function clean(t)
    if type(t)~="table" then return {} end
    for id,row in pairs(t) do
        if type(row)~="table" then t[id]=nil
        else
            for key,n in pairs(row) do
                if not trimKeys[key] or type(n)~="number" or n~=n or n<0 or n>100 then row[key]=nil end
            end
        end
    end
    return t
end
local function remember(id,name)
    local rows=V.regionRows[id]
    if not rows or #rows>=200 then return end
    for _,row in ipairs(rows) do if V.norm(row[2])==V.norm(name) then return end end
    rows[#rows+1]={0,name,display=name,discovered=true}
end
function V.loadRegional(db)
    db.regions=clean(db.regions);db.places=clean(db.places)
    -- Only restore names that were explicitly tuned. No travel log.
    db.localNames=type(db.localNames)=="table" and db.localNames or {}
    for mark,name in pairs(db.localNames) do
        local id=type(mark)=="string" and tonumber(mark:match("^(%-?%d+)|"))
        if id and db.places[mark] and type(name)=="string" and #name<=160
            and not name:find("|",1,true) and mark==id.."|"..V.norm(name) then
            remember(id,name)
        else db.localNames[mark]=nil end
    end
    V.directory={}
    for id,title in pairs(V.regionNames) do
        V.directory[#V.directory+1]={id=id,title=title}
    end
    table.sort(V.directory,function(a,b)
        if (a.id<0)~=(b.id<0) then return a.id>0 end
        return sorted(a,b)
    end)
    V.selectedRegion,V.selectedRow=nil,nil
end
function V.discover(loc)
    if not loc or not loc.mark or loc.entry or not V.regionRows[loc.region] then return end
    remember(loc.region,loc.place)
end
function V.zonePreview(id,row)
    local group=id<0
    local raw={map=group and 0 or id,instance=group and -id or 0,kind=group and (V.dungeonThemes[-id] and "party" or "raid") or "none",
        zone=V.regionNames[id],sub=row and row[2] or "",mini=""}
    local loc=V.resolve(raw,{instances=true,overrides=V.db.overrides})
    loc.demo=true;loc.place=row and row.display or raw.zone
    return loc
end
function V.trimValue(id,mark,key,db)
    local area=mark and db.places[mark]
    local zone=db.regions[id]
    return (area and area[key]) or (zone and zone[key]) or 50
end
function V.zoneScale(loc,db)
    local gain={}
    for key in pairs(trimKeys) do
        local n=V.trimValue(loc.region or loc.map,loc.mark,key,db)
        gain[key]=key=="scale" and 2^((n-50)/50) or n*.02
    end
    return gain
end
function V.zoneTarget()
    local id=V.selectedRegion
    local row=V.selectedRow
    if not id then
        id=V.location and V.location.region
        if not V.regionNames[id] then id=0 end
    end
    return id,row and (id.."|"..V.norm(row[2])) or nil
end
function V.setTrim(key,value)
    local id,mark=V.zoneTarget()
    if id==0 then return end
    local bank=mark and V.db.places or V.db.regions
    local index=mark or id
    if key=="reset" then bank[index]=nil
    elseif trimKeys[key] then
        local t=bank[index] or {}
        local inherited=mark and V.trimValue(id,nil,key,V.db) or 50
        if value==inherited then t[key]=nil else t[key]=value end
        if next(t) then bank[index]=t else bank[index]=nil end
    end
    if mark and V.selectedRow.discovered then
        V.db.localNames[mark]=bank[index] and V.selectedRow[2] or nil
    end
    V.refresh(true)
end
function V.tryZone()
    if InCombatLockdown() or not V.db.enabled or not V.render.scene then
        V.say("Start a location preview out of combat with Veil active.");return
    end
    local id=V.zoneTarget()
    if id==0 then V.say("Choose a zone first.");return end
    V.previewRegion(V.zonePreview(id,V.selectedRow))
end
function V.pickZone(id,row)
    V.selectedRegion,V.selectedRow=id,row
    if V.preview and V.preview.zone then V.tryZone() else V.paint() end
end
function V.placesFor(id)
    local list={}
    for _,row in ipairs(V.regionRows[id] or {}) do
        list[#list+1]={row=row,title=row.display}
    end
    table.sort(list,sorted)
    table.insert(list,1,{title="Whole zone"})
    return list
end
