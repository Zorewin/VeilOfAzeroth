local addon,V=...
local F=CreateFrame("Frame")
local R=V.render
V.frame=F
local db,live,movie,announced,nextTick
local last,pending,since,compareUntil=nil,nil,0,0
V.selected=1
V.skyChoice="rain"
V.zoneSky="clear"
local function say(s)print("|cff90d7ceVeil of Azeroth|r  "..s)end
V.say=say
local function number(n)return math.max(0,math.min(100,math.floor(n+.5)))end
local keys={}
for _,k in ipairs(V.controls)do keys[k]=true end
-- Match only controls present before an upgrade, including the Recall slot.
local frostKeys={crystals=true,branches=true,reach=true,thaw=true,frequency=true,sparkle=true,icewind=true}
local function migrate(mix)
    if type(mix)~="table" then return end
    local fallback=V.presets.natural
    if mix.wash==nil or mix.crystals==nil then
        for _,preset in pairs(V.presets) do
            local match=true
            for key,n in pairs(preset) do
                local newer=mix.wash==nil and (V.transitionBy[key] or key=="linger" or key=="caverns" or key=="airflow" or key=="flightfx" or key=="dungeonfx" or key=="dropsize")
                if key~="fireflies" and not frostKeys[key] and not newer and mix[key]~=n then match=false;break end
            end
            if match then fallback=preset;break end
        end
    end
    for k in pairs(keys)do mix[k]=number(tonumber(mix[k]) or fallback[k]) end
end
local function setup()
    if type(VeilOfAzerothDB)~="table" then VeilOfAzerothDB={} end
    db=VeilOfAzerothDB
    if not next(db) then
        for key,n in pairs(V.presets.wild) do db[key]=n end
    end
    if not V.particleLimits[db.limit] then db.limit=V.defaultLimit end
    if type(db.overrides)~="table" then db.overrides={} end
    if type(db.disabled)~="table" then db.disabled={} end
    if V.Depth then V.Depth.setup(db) end
    for k,v in pairs(V.defaults) do if type(db[k])~=type(v) then db[k]=v end end
    -- Split 1.1's shared slider once. Respect players who turned travel off.
    if db.speed==nil then db.speed=db.motion end
    migrate(db);migrate(db.savedMix)
    db.preset,db.colour,db.shade,db.haze,db.layers=nil,nil,nil,nil,nil
    if type(db.savedMix)~="table" then
        db.savedMix={}
        for k in pairs(keys) do db.savedMix[k]=db[k] end
    end
    if not ({auto=true,day=true,dusk=true,dawn=true,night=true})[db.time] then db.time="auto" end
    V.db=db;V.buildIndex();V.loadRegional(db)
    V.status="Loading"
    nextTick=0
end
local function clear(reason)
    R:clear()
    last,pending,V.preview,compareUntil,V.comparing=nil,nil,nil,0,false
    V.status=reason
end
local function paint()if V.paint then V.paint() end end
local function blocked(reason)
    if movie or (MovieFrame and MovieFrame:IsVisible()) then return "Cinematic" end
    if V.read(UnitIsDeadOrGhost,"player") then return "Dead or ghost" end
    if reason=="PvP" then return reason end
end
function V.canPreviewScreen()
    local _,reason=V.resolve(V.world(),db)
    if not live or InCombatLockdown() or blocked(reason) then
        say("Fullscreen preview is unavailable right now.")
        return false
    end
    return true
end
local function refresh(force)
    if not db then return end
    local now=GetTime()
    if not live then clear("Loading");paint();return end
    local s=V.world()
    local loc,reason=V.resolve(s,db)
    V.raw,V.location=s,loc
    local pause=blocked(reason)
    if V.fullscreen and pause then V.cancelScreen() end
    reason=not db.enabled and "Off" or pause or reason
    if reason then clear(reason);paint();return end
    if V.preview and now>=V.preview.untilTime then V.preview=nil;force=true end
    local show=V.preview and (V.preview.zone or V.previewLocation(V.selected,loc)) or loc
    local forced=V.preview and (V.preview.zone and V.zoneSky or V.skyChoice)
    local k=show.map.."/"..show.key.."/"..tostring(show.covered).."/"..tostring(show.instance or "")
    -- Let the area name settle before switching between neighbouring groves.
    if show.mark and show.key~="flight" and V.palmGrove(show) then k=k.."/"..show.mark end
    local stamp=k.."/"..s.sky.."/"..tostring(math.floor(s.power*100+.5)).."/"..math.floor(s.hour*60+.01).."/"..show.rate.."/"..(show.terrain or "").."/"..tostring(show.waterfall).."/"..(show.mark or "")
    if not force and last and last.place~=k then
        if pending~=k then pending,since=k,now end
        local delay=show.covered and .12 or .66
        local active=R.scene
        if active and active.key=="under" and s.dive==false then delay=0 end
        if active and not active.demo and active.map==show.map and show.key==active.base
            and not show.covered and (active.key=="springs" or active.key=="froststeam" or active.key=="falls") then
            -- A location name can drop out briefly near the edge of a hot spring.
            delay=4.5
        end
        if now-since<delay then V.effects:sense(active,s);V.status="Crossing boundary";paint();return end
    end
    pending=nil
    if V.preview and V.preview.zone and not V.selectedRegion and show.region~=loc.region then
        V.preview=nil;refresh(true);return
    end
    if force or not last or last.stamp~=stamp then
        local scene=V.design(show,s,db,forced,V.preview and V.preview.power)
        scene.demo=V.preview~=nil
        R:set(scene)
        last={stamp=stamp,place=k}
    end
    if not V.preview then V.discover(loc) end
    V.effects:sense(R.scene,s)
    V.comparing=now<compareUntil
    V.transitions:observe(R,R.scene,s)
    if V.fullscreen then
        R.frame:Hide();V.status="Fullscreen preview"
    elseif V.comparing then
        R.frame:Hide();V.status="Original view"
    else
        if not R.frame:IsShown() then R.frame:Show() end
        if V.preview then V.status="Preview "..math.ceil(V.preview.untilTime-now).."s"
        elseif show.key=="still" or (db.strength==0 and not V.effects.mode) then V.status="No effects"
        else V.status="Active" end
    end
    paint()
end
V.refresh=refresh
function V.saveMix()
    for k in pairs(keys) do db.savedMix[k]=db[k] end
    say("Slider mix saved. Use Recall to bring it back.")
end
function V.adjust(k,value)
    if k=="minimap" then
        db.minimap=value
        V.syncMinimap();paint();return
    end
    if k=="preset" then
        local mix=value=="saved" and db.savedMix or V.presets[value]
        if not mix then return end
        for key in pairs(keys) do db[key]=number(tonumber(mix[key]) or db[key]) end
    else
        db[k]=value
    end
    compareUntil=0
    refresh(true)
end
function V.stop()
    V.transitions:reset()
    V.preview=nil;compareUntil=0
    refresh(true)
end
function V.previewRegion(loc)
    V.transitions:reset()
    V.preview={untilTime=GetTime()+45,zone=loc}
    compareUntil=0
    refresh(true)
end
function V.sample(power)
    if InCombatLockdown() then say("Start a preview out of combat.");return end
    if not db.enabled then say("Enable with /veil on before previewing.");return end
    -- A weather-only test from shelter needs an outdoor location. An
    -- explicitly chosen indoor scene, on the other hand, should stay dry.
    if V.selected==1 and V.location and V.location.covered then
        local outdoor=({rain="river",snow="dun",sand="tanaris",fog="swamp"})[V.skyChoice]
        if outdoor then V.selected=V.sampleBy[outdoor] end
    end
    V.transitions:reset()
    local effect=V.samples[V.selected][5]
    if effect=="frost" then V.effects:clearIce() end
    V.preview={untilTime=GetTime()+45,effect=effect,power=power}
    compareUntil=0
    refresh(true)
    if not V.preview then say(V.status) end
end
function V.compare()
    if not R.scene then say("Enable Veil in a supported location first.");return end
    compareUntil=compareUntil>GetTime() and 0 or GetTime()+6
    refresh(false)
end
function V.assign(key)
    refresh(false)
    local mark=V.location and V.location.mark
    if not mark then say("Stand in a named subzone to assign a local look.");return end
    if key=="auto" then
        db.overrides[mark]=nil
        if V.location.oldMark then db.overrides[V.location.oldMark]=nil end
    elseif V.profiles[key] then db.overrides[mark]=key
    else say("Try /veil here mine, wet, cave, fungus, lava, river, coast, shelter, still or auto.");return end
    V.localChoice=key;V.stop()
    say("Local look set to "..key..".")
end
local function report()
    refresh(false)
    local s=V.raw
    if not s then return end
    say(V.status.."  •  "..(V.location and V.location.place or s.zone).."  •  Map "..tostring(s.map or "?"))
    local scene=R.scene
    say("Client weather  "..s.sky.." "..math.floor(s.power*100+.5).."%  •  "..(s.indoors and "Indoors" or "Outside"))
    if V.location and V.location.tunnel and not V.preview then say(V.location.tunnel.."  •  Sheltered") end
    if scene then
        local sky=scene.sky
        if sky=="ash" then
            sky="Windblown ash"
        elseif scene.storm>0 then
            local n=0
            for _,p in ipairs(R.pool) do if p.shown and p.wx then n=n+1 end end
            if R.depthMode then
                for _,pool in ipairs({V.Depth.near,V.Depth.far}) do
                    for _,p in ipairs(pool) do if p.shown and p.wx then n=n+1 end end
                end
            end
            sky=sky.." "..math.floor(scene.intensity*100+.5).."%  ("..n.." weather particles)"
        end
        say(scene.profile[1].."  •  "..sky..(scene.mist and " + local mist" or "")..
            "  •  "..R.visible.." visible particles  •  "..V.presetName().."  •  Opacity "..db.strength.."%")
        say("Particle limit  "..db.limit:gsub("^%l",string.upper)..(R.reduced and "  •  Reduced for low frame rate" or ""))
        if scene.cavern then say("Cave detail  "..db.caverns.."%") end
        if scene.grove then say(scene.grove.detail[1].."  /  Leaves & seeds "..db.foliage.."%  /  Local details "..db.localfx.."%")
        elseif scene.accent then say("Room  "..scene.accent.."  /  Dungeon intensity "..db.dungeonfx.."%  /  Local details "..db.localfx.."%")
        elseif scene.site then say("Underneath  "..(V.regional[scene.map] and V.zones[scene.map][3]==scene.base and V.regional[scene.map][1] or V.profiles[scene.base][1]).."  /  Local details "..db.localfx.."%") end
        say(V.effects:describe());say(V.transitions:describe())
        say(R:speedLabel().."  •  Speed response "..db.speed.."%  •  Turn and zoom "..db.motion.."%")
        say("Centre protection  •  Standard "..(db.classicCentre and "on" or "off")..
            "  •  Spatial "..(db.spatialCentre and "on" or "off"))
        if R.visible>0 then say("In view  "..R:describe()) end
    end
    if V.atmo then say("Atmosphere is loaded. Its effects can overlap Veil.") end
end
local alias={particles="density",opacity="strength",randomness="variation",random="variation",center="centre"}
function V.command(input)
    if not db then return end
    local cmd,arg=(input or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    cmd=alias[cmd] or cmd
    if V.fullscreen and cmd~="status" then V.cancelScreen() end
    if cmd=="" then V.togglePanel();return end
    if cmd=="motion" and arg=="" then V.togglePanel("Motion");return end
    if cmd=="on" or cmd=="off" or cmd=="panic" then V.adjust("enabled",cmd=="on");return end
    if cmd=="status" then
        if V.Depth and (db.depth2 or db.depth3 or db.spatialMode or db.depthStrafe) then V.Depth.report() end
        report();return
    end
    if cmd=="depth" and V.Depth then V.Depth.command(arg);return end
    if cmd=="spatial" and V.Depth then V.Depth.spatialCommand(arg);return end
    if cmd=="classiccentre" or cmd=="classiccenter" or cmd=="spatialcentre" or cmd=="spatialcenter" then
        local spatial=cmd:sub(1,7)=="spatial"
        local key=spatial and "spatialCentre" or "classicCentre"
        if arg=="" then V.adjust(key,not db[key])
        elseif arg=="on" or arg=="off" then V.adjust(key,arg=="on")
        else say("Try /veil "..cmd.." on or /veil "..cmd.." off.");return end
        say((spatial and "Spatial" or "Standard").." centre protection "..(db[key] and "on." or "off."))
        return
    end
    if cmd=="minimap" then
        if arg=="" then V.adjust("minimap",not db.minimap)
        elseif arg=="on" or arg=="off" then V.adjust("minimap",arg=="on")
        else say("Try /veil minimap on or /veil minimap off.") end
        return
    end
    if cmd=="dashboard" then V.dashboard(arg=="frost" and "Frost" or nil);return end
    if cmd=="stop" then if V.board then V.board:Hide() end;V.stop();return end
    if cmd=="compare" then V.compare();return end
    if cmd=="here" then V.assign(arg);return end
    if cmd=="test" or cmd=="preview" then
        if arg=="" then arg="rain" end
        local sample,percent=arg:match("^(.-)%s+(%d+)%%?$")
        if sample then arg=sample end
        local name,sky=arg:match("^(%S+)%s*(%S*)$")
        if name=="fire" then name="campfire" end
        if name=="sandstorm" then name="sand" end
        for _,id in ipairs(V.weathers) do
            if name==id then name,sky="here",id;break end
        end
        if percent then
            percent=tonumber(percent)
            if not (sky=="rain" or sky=="snow" or sky=="sand") or percent<1 or percent>100 then
                say("Choose 1 to 100 for rain, snow or sand. Try /veil test snow 25.")
                return
            end
        end
        if name=="surfacing" then name="wash" end
        if V.transitionBy[name] then
            if InCombatLockdown() then say("Start a preview out of combat.");return end
            V.stop()
            if not R.scene or R.scene.key=="still" then say("Enable Veil in a supported location first.");return end
            if not V.transitions:start(R,name,1,true) then say("This effect needs UI line drawing.");return end
            paint();return
        end
        local i=V.sampleBy[name]
        if sky=="" then sky="clear" end
        if not i or not ({clear=true,rain=true,snow=true,sand=true,fog=true,auto=true})[sky] then
            say("Try /veil test flight, river, port, tanaris sand, ungoro, springs, wet or fog.");return
        end
        if InCombatLockdown() then say("Start a preview out of combat.");return end
        V.selected,V.skyChoice=i,sky
        V.sample(percent and percent*.01);return
    end
    if cmd=="save" then V.saveMix();return end
    if cmd=="recall" then V.adjust("preset","saved");return end
    if cmd=="limit" then
        if not V.particleLimits[arg] then say("Try /veil limit light, normal or heavy.");return end
        V.adjust("limit",arg);return
    end
    if cmd=="reset" then
        db.disabled={}
        for k,v in pairs(V.defaults)do if k~="enabled" then db[k]=v end end
        for k,n in pairs(V.presets.wild) do db[k]=n end
        V.syncMinimap();V.stop();say("Defaults restored. Local choices kept.");return
    end
    if cmd=="auto" then cmd="automatic" end
    if cmd=="instances" and (arg=="on" or arg=="off") then
        db.dungeons=arg=="on";V.adjust("instances",db.dungeons);return
    end
    if cmd=="raids" then cmd="instances" end
    if (cmd=="automatic" or cmd=="instances" or cmd=="dungeons" or cmd=="soften" or cmd=="mist") and (arg=="on" or arg=="off") then
        V.adjust(cmd,arg=="on");return
    end
    if cmd=="time" then for _,value in ipairs(V.times)do if arg==value then V.adjust(cmd,arg);return end end end
    if cmd=="preset" and V.presets[arg] then V.adjust("preset",arg);return end
    if V.presets[cmd] and arg=="" then V.adjust("preset",cmd);return end
    if keys[cmd] then
        local value=tonumber(arg) or (arg=="off" and 0) or (arg=="on" and 50)
        if value then V.adjust(cmd,number(value));return end
    end
    say("/veil opens settings. Try status, test, stop, compare, on, off, here, reset or /veil test dun snow.")
end
SLASH_VEILOFAZEROTH1="/veil"
SLASH_VEILOFAZEROTH2="/voa"
SlashCmdList.VEILOFAZEROTH=V.command
F:SetScript("OnEvent",function(_,event,name)
    if event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_LEAVING_WORLD" or event=="PLAYER_LOGOUT"
        or event=="CINEMATIC_START" or event=="PLAYER_DEAD" then
        V.cancelScreen()
        if V.board then V.board:Hide() end
    end
    if event=="UNIT_AURA" then
        if name~="player" then return end
        -- Coalesce rapid aura bursts into a single extra poll per 80 ms.
        nextTick=math.min(nextTick,(V.lastAuraCheck or 0)+.08)
        return
    end
    if event=="PLAYER_STARTED_MOVING" then V.effects:stand();V.effects:wake() end
    if event=="ADDON_LOADED" then if name==addon then setup() end;return end
    if event=="PLAYER_ENTERING_WORLD" then
        if not db then setup() end
        live=true;movie=false
        V.syncMinimap()
        V.atmo=V.read((C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded,"ATMOSPHERE")
        if not announced and db.enabled then
            say("1.12.0  •  /veil opens settings."..(V.atmo and " Atmosphere is also loaded." or ""))
            announced=true
        end
    elseif event=="PLAYER_REGEN_ENABLED" then V.syncMinimap()
    elseif event=="PLAYER_LEAVING_WORLD" or event=="PLAYER_LOGOUT" then
        live=false;clear("Loading");return
    elseif event=="CINEMATIC_START" then movie=true;clear("Cinematic")
    elseif event=="CINEMATIC_STOP" then movie=false
    elseif event=="PLAYER_DEAD" then clear("Dead or ghost")
    elseif event=="PLAYER_REGEN_DISABLED" then
        if V.panel then V.panel:Hide() end
        V.transitions:reset()
        V.effects:wake()
        if V.preview and V.preview.effect=="sleep" then V.stop() end
        return
    elseif event=="ZONE_CHANGED_NEW_AREA" then
        V.cancelScreen()
        V.transitions:zoneChange(R)
        if V.preview then V.preview=nil;last=nil end
    end
    nextTick=0
end)
for _,event in ipairs({"ADDON_LOADED","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT",
    "ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_DEAD",
    "CINEMATIC_START","CINEMATIC_STOP","WEATHER_CHANGED","UNIT_AURA","PLAYER_STARTED_MOVING"}) do F:RegisterEvent(event) end
F:SetScript("OnUpdate",function(_,dt)
    if not live or (not db.enabled and not V.fullscreen and not (V.panel and V.panel:IsShown())) then return end
    if GetTime()>=nextTick then
        refresh(false)
        V.lastAuraCheck=GetTime()
        nextTick=V.lastAuraCheck+.32
    end
    R:tick(dt)
end)
-- Emotes are hints only. A real heat aura is still required.
local function posture(action)
    if (issecretvalue and issecretvalue(action)) or type(action)~="string" then return end
    if action:upper()=="STAND" then V.effects:stand();V.effects.seatHint=false
    elseif action:upper()=="SIT" then V.effects.seatHint=true
    else return end
    nextTick=0
end
if hooksecurefunc then
    if type(DoEmote)=="function" then hooksecurefunc("DoEmote",posture) end
    if C_ChatInfo and type(C_ChatInfo.PerformEmote)=="function" then hooksecurefunc(C_ChatInfo,"PerformEmote",posture) end
end
