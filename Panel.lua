local _,V=...
local W,H,RAIL=570,674,216
local panel,look,climate,header,status,enable,compare,footer,play,location,weather
local page="Particles"
local panes,tabs={},{}
local meters,buttons,choices,limits={},{},{},{}
local gold={1,.82,0}
local cream={.96,.82,.59}
local pale={1,1,1}
local dim={.86,.73,.53}
local function cap(s)return s:sub(1,1):upper()..s:sub(2) end
-- Native Forever widgets, with the dimensions and colours of RuneGrip's
-- editor trim. No shared tables, bindings, textures or load order required.
local shell={bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
    edgeSize=25,insets={left=7,right=7,top=7,bottom=7}}
local trim={bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize=10,insets={left=2,right=2,top=2,bottom=2}}
local function rect(f,x,y,w,h,r,g,b,a,layer)
    local t=f:CreateTexture(nil,layer or "BACKGROUND")
    t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y);t:SetSize(w,h)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function plate(parent,x,y,w,h,kind)
    local f=CreateFrame(kind or "Frame",nil,parent,"BackdropTemplate")
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);f:SetSize(w,h)
    f:SetBackdrop(trim);f:SetBackdropColor(.082,.055,.036,.99)
    f:SetBackdropBorderColor(.49,.34,.17,1)
    rect(f,3,3,w-6,math.floor(h*.46),1,.73,.41,.035,"BORDER")
    return f
end
local function crest(parent,x,size,icon)
    local f=CreateFrame("Frame",nil,parent)
    f:SetSize(size,size);f:SetPoint("LEFT",parent,"LEFT",x,0);f:EnableMouse(false)
    local function disk(level,inset,r,g,b,art)
        local texture=f:CreateTexture(nil,"ARTWORK",nil,level)
        texture:SetSize(size-inset,size-inset);texture:SetPoint("CENTER",f,"CENTER",0,0)
        if art then texture:SetTexture(art==true and "Interface\\AddOns\\VeilOfAzeroth\\Art\\Veil.tga" or "Interface\\Icons\\"..art)
        else texture:SetColorTexture(r,g,b,1) end
        local m=f:CreateMaskTexture()
        m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        m:SetAllPoints(texture);texture:AddMaskTexture(m)
    end
    disk(0,0,.065,.044,.024)
    disk(1,2,.65,.47,.23)
    disk(2,5,.075,.082,.10)
    disk(3,7,nil,nil,nil,icon or true)
end
-- The launcher stays available while effects are off. Only track the
-- cursor during an active drag and store its angle independently of mixes.
local pin,iconState,applied
local function pinAngle()
    local state=V.db.minimapIcon
    local degrees=type(state)=="table" and tonumber(state.minimapPos)
    if degrees and degrees>=0 and degrees<=360 then return math.rad(degrees) end
    local angle=tonumber(V.db.minimapAngle)
    if not angle or not (angle>=-math.pi and angle<=math.pi) then angle=-.78 end
    return angle
end
local function anchorPin(b)
    local a=pinAngle()
    local x,y=math.cos(a),math.sin(a)
    if V.read(GetMinimapShape)=="SQUARE" then
        local side=math.max(math.abs(x),math.abs(y))
        x,y=x/side,y/side
    end
    b:ClearAllPoints()
    b:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+3),y*(Minimap:GetHeight()/2+3))
end
local function stopDrag(b)b:SetScript("OnUpdate",nil)end
local function onRim(b)
    if b:GetParent()~=Minimap then return false end
    local _,relative=b:GetPoint(1)
    return relative==Minimap
end
local function dragPin(b)
    if InCombatLockdown() or not onRim(b) then stopDrag(b);return end
    local cx,cy=Minimap:GetCenter()
    if not cx or not cy then return end
    local x,y=GetCursorPosition()
    local scale=Minimap:GetEffectiveScale()
    x,y=x/scale-cx,y/scale-cy
    if x*x+y*y<1 then return end
    V.db.minimapAngle=math.atan2(y,x)
    V.db.minimapIcon=nil
    anchorPin(b)
end
local function launch(_,key)
    V.command(key=="RightButton" and "dashboard" or "")
end
local function pinTip(tip)
    tip:SetText("Veil of Azeroth")
    tip:AddLine("Left-click for settings. Right-click for the dashboard.",1,1,1)
    tip:AddLine("Drag to move around the minimap.",unpack(gold))
end
-- Both libraries are optional. Register once after the login addons have
-- loaded, so collectors can take ownership in their IconCreated callback.
local function brokerPin()
    local broker=LibStub("LibDataBroker-1.1",true)
    local icons=LibStub("LibDBIcon-1.0",true)
    local name="VeilOfAzeroth"
    if not broker or not icons or not icons.GetMinimapButton or not icons.Register
        or (icons.IsRegistered and icons:IsRegistered(name)) then return end
    local obj=broker:NewDataObject(name,{type="launcher",label="Veil of Azeroth",
        icon="Interface\\AddOns\\VeilOfAzeroth\\Art\\Veil.tga",OnClick=launch,OnTooltipShow=pinTip})
    if not obj then return end
    local state={minimapPos=math.deg(pinAngle())%360,hide=false}
    icons:Register(name,obj,state)
    local b=icons:GetMinimapButton(name)
    if b then V.db.minimapIcon=state;iconState=state end
    return b
end
function V.syncMinimap()
    if not Minimap or not V.db or InCombatLockdown() then return end
    -- Only apply real visibility changes. A combat exit or loading screen
    -- must never pull a button out of a drawer or force a hidden icon open.
    local wanted=V.db.minimap
    if wanted==applied then return end
    if not wanted then
        if iconState then iconState.hide=true end
        if pin then pin:Hide() end
        applied=false
        return
    end
    if pin then
        if iconState then iconState.hide=false end
        pin:Show()
    elseif LibStub then
        pin=V.read(brokerPin)
    end
    if not pin then
        pin=CreateFrame("Button","VeilOfAzerothMinimapButton",Minimap)
        pin:SetSize(31,31);pin:SetFrameLevel(Minimap:GetFrameLevel()+8)
        crest(pin,0,31)
        pin:RegisterForClicks("LeftButtonUp","RightButtonUp")
        pin:RegisterForDrag("LeftButton")
        pin:SetScript("OnClick",launch)
        pin:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_LEFT")
            pinTip(GameTooltip)
            GameTooltip:Show()
        end)
        pin:SetScript("OnLeave",function()GameTooltip:Hide()end)
        pin:SetScript("OnDragStart",function(self)
            if not InCombatLockdown() and onRim(self) then
                GameTooltip:Hide()
                self:SetScript("OnUpdate",dragPin)
            end
        end)
        pin:SetScript("OnDragStop",stopDrag)
        pin:SetScript("OnHide",stopDrag)
        anchorPin(pin)
    end
    applied=true
end
local function text(f,x,y,w,h,s,col,font,align)
    local t=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y);t:SetSize(w,h)
    t:SetJustifyH(align or "LEFT");t:SetTextColor(unpack(col or pale));t:SetText(s)
    return t
end
local function set(t,s)
    local label=t.title or t
    if label:GetText()~=s then label:SetText(s)end
end
local function mark(b,on)
    if b.selected==on then return end
    b.selected=on
    if on then
        b:SetBackdropColor(.35,.19,.055,1);b:SetBackdropBorderColor(1,.77,.32,1)
        b.title:SetTextColor(1,.89,.45)
    else
        b:SetBackdropColor(.132,.082,.046,1);b:SetBackdropBorderColor(.56,.39,.2,1)
        b.title:SetTextColor(unpack(cream))
    end
end
local function button(f,x,y,w,s,click,h,icon)
    h=h or 29
    local b=plate(f,x,y,w,h,"Button")
    local left=icon and 48 or 4
    b.title=text(b,left,0,w-left-4,h,s,cream,"GameFontNormal",icon and "LEFT" or "CENTER")
    if icon then crest(b,7,34,icon) end
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
    b:SetScript("OnClick",click);mark(b,false)
    return b
end
local function getValue(key,regional)
    if key=="depthStrength" then return V.Depth.strength() end
    if not regional then return V.db[key] end
    local id,mark=V.zoneTarget()
    return V.trimValue(id,mark,key,V.db)
end
local function meter(f,y,key,label,hint,preview,regional)
    local adjust=regional and V.setTrim or V.adjust
    if key=="depthStrength" then adjust=function(_,n)V.Depth.setStrength(n)end end
    local function enter()V.tip=hint;V.paint()end
    local function leave()V.tip=nil;V.paint()end
    if preview then
        local b=button(f,13,y,151,label,function()V.command("test "..key)end)
        b:SetScript("OnEnter",enter);b:SetScript("OnLeave",leave)
        choices[key]=b
    else text(f,18,y,153,29,label,cream,"GameFontNormal") end
    local function step(direction)
        local d=IsShiftKeyDown() and 1 or 5
        local n=getValue(key,regional)
        local nextValue=direction>0 and math.floor(n/d)*d+d or math.ceil(n/d)*d-d
        adjust(key,math.min(100,math.max(0,nextValue)))
    end
    button(f,174,y,31,"-",function()step(-1)end)
    button(f,492,y,31,"+",function()step(1)end)
    local rail=plate(f,215,y+8,RAIL+6,14)
    rail:EnableMouse(false)
    local track=CreateFrame("Button",nil,f)
    track:SetPoint("TOPLEFT",f,"TOPLEFT",218,-y);track:SetSize(RAIL,29)
    local fill=rect(track,0,13,RAIL/2,4,.78,.48,.16,1,"ARTWORK")
    local more=rect(track,RAIL/2,13,RAIL/2,4,1,.75,.22,1,"ARTWORK")
    rect(track,RAIL/2-1,10,2,10,1,.88,.57,1,"ARTWORK")
    local knob=track:CreateTexture(nil,"OVERLAY")
    knob:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal");knob:SetSize(25,28)
    local value=text(f,444,y,45,29,"",pale,"GameFontHighlight","CENTER")
    meters[#meters+1]={key=key,regional=regional,fill=fill,more=more,value=value,knob=knob,track=track}
    local function slide(self)
        if not GetCursorPosition then return end
        local px=GetCursorPosition()/self:GetEffectiveScale()
        local tick=IsShiftKeyDown() and 1 or 5
        local n=math.floor((px-self:GetLeft())/self:GetWidth()*100/tick+.5)*tick
        n=math.min(100,math.max(0,n))
        if n~=getValue(key,regional) then adjust(key,n) end
    end
    track:SetScript("OnMouseDown",function(self,button)
        if button~="LeftButton" then return end
        slide(self)
        self:SetScript("OnUpdate",slide)
    end)
    local function release(self)self:SetScript("OnUpdate",nil)end
    track:SetScript("OnMouseUp",release)
    track:SetScript("OnHide",release)
    track:SetScript("OnEnter",enter)
    track:SetScript("OnLeave",leave)
end
local function nextIn(t,n,d)
    for i,k in ipairs(t)do if k==n then return t[(i-1+d)%#t+1] end end
    return t[1]
end
local function option(y,s,k,right)
    local x=right and 283 or 18
    text(climate,x,y,145,29,s,cream,"GameFontNormal")
    choices[k]=button(climate,x+149,y,91,"",function()
        if k=="time" then V.adjust(k,nextIn(V.times,V.db.time,1))
        else V.adjust(k,not V.db[k]) end
    end)
end
-- Two pull-downs share a bounded list. The arrow buttons and mouse
-- wheel both page through the same sorted rows.
local menu,zoneButton,areaButton,resetTrim,trimStatus,trimHint
local list,first,mode,regionAtOpen
local lines,perPage={},7
local function closeList()
    if menu then menu:Hide() end
    mode=nil
end
local function pageList(step)
    local pages=math.max(1,math.ceil(#list/perPage))
    local page=(math.floor((first-1)/perPage)+step)%pages
    first=page*perPage+1
    local id=V.zoneTarget()
    set(menu.caption,(mode=="area" and "Subzones" or mode=="inside" and "Instances" or "Zones").."   "..(page+1).." / "..pages)
    for i,b in ipairs(lines) do
        local item=list[first+i-1]
        if item then
            b:Show();set(b,item.title)
            mark(b,mode=="area" and item.row==V.selectedRow or item.id==id)
        else b:Hide() end
    end
    if mode=="area" then set(menu.change,"Whole zone")
    else set(menu.change,mode=="inside" and "World" or "Instances") end
end
local function openList(kind)
    if mode==kind then closeList();return end
    mode=kind
    regionAtOpen=V.zoneTarget()
    list={}
    if kind=="area" then list=V.placesFor(regionAtOpen)
    else
        for _,item in ipairs(V.directory) do
            if (kind=="inside")==(item.id<0) then list[#list+1]=item end
        end
    end
    first=1
    for i,item in ipairs(list) do
        if kind=="area" and item.row==V.selectedRow or item.id==regionAtOpen then first=i;break end
    end
    menu:Show();pageList(0)
end
local function buildZones(f)
    text(f,16,3,242,22,"Zone",gold,"GameFontHighlightSmall")
    text(f,273,3,246,22,"Subzone or room",gold,"GameFontHighlightSmall")
    zoneButton=button(f,13,26,251,"",function() openList(V.zoneTarget()<0 and "inside" or "outside") end,32)
    areaButton=button(f,271,26,255,"",function() openList("area") end,32)
    trimStatus=text(f,16,60,508,28,"",cream,"GameFontHighlightSmall")
    for i,item in ipairs(V.trims) do meter(f,90+(i-1)*34,item[1],item[2],item[3],false,true) end
    button(f,13,269,153,"Follow zone",function()V.pickZone(nil,nil)end,32)
    button(f,173,269,169,"Current subzone",function()
        local loc=V.location
        if loc and V.regionNames[loc.region] then
            local row=loc.entry
            if not row and loc.mark then
                for _,r in ipairs(V.regionRows[loc.region]) do if V.norm(r[2])==V.norm(loc.place) then row=r;break end end
            end
            V.pickZone(loc.region,row)
        else V.say("Choose a supported zone from the list.") end
    end,32)
    resetTrim=button(f,349,269,177,"",function()V.setTrim("reset")end,32)
    trimHint=text(f,16,308,510,36,"",dim,"GameFontHighlightSmall")
    menu=plate(f,12,59,516,288)
    menu:EnableMouse(true);menu:SetFrameLevel(40)
    menu.caption=text(menu,14,4,202,29,"",gold,"GameFontNormal")
    menu.change=button(menu,230,5,144,"",function()
        if mode=="area" then closeList();V.pickZone(regionAtOpen,nil)
        else openList(mode=="inside" and "outside" or "inside") end
    end,28)
    button(menu,382,5,120,"Close",closeList,28)
    for i=1,perPage do
        local j=i
        lines[i]=button(menu,13,36+(i-1)*30,489,"",function()
            local item=list[first+j-1]
            if item then
                closeList()
                V.pickZone(item.id or regionAtOpen,item.row)
            end
        end,29)
    end
    button(menu,13,251,240,"Previous",function()pageList(-1)end,29)
    button(menu,259,251,243,"Next",function()pageList(1)end,29)
    if menu.EnableMouseWheel then
        menu:EnableMouseWheel(true)
        menu:SetScript("OnMouseWheel",function(_,d)pageList(d>0 and -1 or 1)end)
    end
    closeList()
end
local function paintZone()
    local id,mark=V.zoneTarget()
    if mode and regionAtOpen~=id then closeList() end
    local db=V.db
    local row=V.selectedRow
    local title=V.regionNames[id] or "Choose a zone"
    local arrow="  |TInterface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up:14:14|t"
    set(zoneButton,title..arrow)
    set(areaButton,(row and row.display or "Whole zone")..arrow)
    local adjusted=mark and db.places[mark] or not mark and db.regions[id]
    local source=adjusted and "Adjusted" or mark and "Inherits zone" or "Global mix"
    local what=not V.selectedRegion and "Following your zone" or id<0 and "Instance" or "Selected location"
    set(trimStatus,id==0 and "Select a location before changing these sliders." or what.."    /    "..source.."    /    Changes save automatically")
    set(resetTrim,mark and "Inherit zone" or "Reset zone")
    local inactive=id<0 and (V.dungeonThemes[-id] and not db.dungeons or not V.dungeonThemes[-id] and not db.instances)
    set(trimHint,inactive and "Effects are off in Climate. Preview here without enabling them." or
        mark and "Only changed sliders override the zone. Inherit zone clears this subzone’s adjustments." or
        "50% keeps the global mix. Presets leave zone and subzone adjustments in place.")
    set(location,row and row.display or title)
end
local function resize()
    if V.resizeDashboard then V.resizeDashboard() end
    if not panel then return end
    local expanded=page=="Motion" and V.Depth
    local width=expanded and W+547 or W
    panel:SetWidth(width)
    local scale=math.min(1,(UIParent:GetWidth()-20)/width,(UIParent:GetHeight()-20)/H)
    panel:SetScale(math.max(.35,scale))
    if expanded then choices.close:Hide() else choices.close:Show() end
end
local function selectTab(name)
    closeList()
    page=name
    for k,f in pairs(panes) do if k==page then f:Show() else f:Hide() end end
    resize()
    V.tip=nil;V.paint()
end
local function build()
    panel=CreateFrame("Frame","VeilOfAzerothPanel",UIParent,"BackdropTemplate")
    V.panel=panel
    panel:SetSize(W,H);panel:SetPoint("LEFT",UIParent,"LEFT",20,0)
    panel:SetFrameStrata("DIALOG");panel:SetClampedToScreen(true);panel:SetMovable(true)
    panel:SetBackdrop(shell);panel:SetBackdropColor(.115,.073,.043,1)
    panel:EnableMouse(true);panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart",function(self) self:StartMoving() end)
    panel:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    panel:SetScript("OnHide",function() closeList();V.tip=nil end)
    panel:SetScript("OnEvent",resize)
    panel:RegisterEvent("DISPLAY_SIZE_CHANGED");panel:RegisterEvent("UI_SCALE_CHANGED")
    table.insert(UISpecialFrames,"VeilOfAzerothPanel")
    local head=plate(panel,15,12,540,48)
    crest(head,2,51)
    text(head,61,6,205,36,"Veil of Azeroth",gold,"GameFontNormalLarge")
    text(head,263,7,111,34,"Forever  1.12.0",dim,"GameFontHighlightSmall","RIGHT")
    enable=button(head,386,8,109,"",function()V.command(V.db.enabled and "off" or "on")end,32)
    local close=CreateFrame("Button",nil,head,"UIPanelCloseButton")
    close:SetPoint("RIGHT",head,"RIGHT",-5,0)
    choices.close=close;close:SetScript("OnClick",function()panel:Hide()end)
    local x=15
    for i,k in ipairs({"Particles","Motion","Climate","Moments","Frost","Transitions","Zones"}) do
        local name=k
        local width=({82,72,78,84,60,98,66})[i]
        tabs[name]=button(panel,x,67,width-1,name,function()selectTab(name)end,35)
        x=x+width
        panes[name]=plate(panel,15,166,540,353)
    end
    local scene=plate(panel,15,109,540,50)
    header=text(scene,15,3,382,24,"",gold,"GameFontNormal")
    status=text(scene,15,25,382,20,"",pale,"GameFontHighlightSmall")
    compare=button(scene,402,9,126,"",V.compare,32)
    look,climate=panes.Particles,panes.Climate
    local motion,moments=panes.Motion,panes.Moments
    local function preset(x,k,icon)
        buttons[k]=button(look,x,6,168,cap(k),function()V.adjust("preset",k)end,38,icon)
    end
    preset(12,"whisper","Spell_Nature_Sleep")
    preset(186,"natural","Spell_Nature_Rejuvenation")
    preset(360,"wild","Spell_Nature_Lightning")
    choices.mix=text(look,18,47,228,29,"",gold,"GameFontNormal")
    button(look,284,47,119,"Save mix",V.saveMix)
    button(look,409,47,119,"Recall",function()V.adjust("preset","saved")end)
    meter(look,79,"strength","Opacity","Brightness of airborne particles. Moments have separate controls.")
    meter(look,109,"density","Density","Set the number of airborne particles within the selected performance limit.")
    meter(look,139,"size","Particle size","Scale all airborne particles. Try small sizes at high density.")
    meter(look,169,"spread","Size variation","Mix small and large shapes at the same distance. Changes appear on new particles.")
    meter(look,199,"foliage","Leaves & seeds","Change the share of leaves, seeds and petals where they occur.")
    meter(look,229,"lights","Living lights","Change the share of fireflies, spores and wisps in their habitats.")
    meter(look,259,"fireflies","Firefly glow","Brighten fireflies and their sparks. Zero hides them while keeping wisps and spores.")
    meter(look,289,"centre","Clear centre","Set the protected width for screen effects and particles. Toggle particle protection under Motion.")
    text(look,18,320,151,28,"Particle limit",gold,"GameFontNormal")
    local function limitButton(x,key,hint)
        local b=button(look,x,320,113,cap(key),function()V.adjust("limit",key)end,28)
        b:SetScript("OnEnter",function()V.tip=hint;V.paint()end)
        b:SetScript("OnLeave",function()V.tip=nil;V.paint()end)
        limits[key]=b
    end
    limitButton(174,"light","Fewer particles to ease the load during busy scenes.")
    limitButton(292,"normal","The original particle limit. A balanced choice for most PCs.")
    limitButton(410,"heavy","More outdoor particles and much denser storms. Best for faster PCs.")
    text(motion,18,5,490,23,"Wind and drift",gold,"GameFontNormal")
    meter(motion,29,"variation","Motion variation","Vary the speed, curl, lifetime and direction of individual particles.")
    meter(motion,60,"wind","Wind strength","Control the shared wind. At zero each particle still has its own drift.")
    meter(motion,91,"fall","Fall & rise","Scale gravity and lift, from suspended to fast-falling.")
    meter(motion,122,"spin","Tumble","Set how quickly leaves turn, fold and flutter.")
    meter(motion,153,"gust","Gust frequency","How often the shared breeze gathers strength.")
    meter(motion,184,"quiet","Quiet time","More or longer lulls. Above 70% the wind can fall still.")
    rect(motion,18,219,505,1,.49,.34,.17,.7)
    text(motion,18,222,490,23,"Turns, zoom and flight",gold,"GameFontNormal")
    meter(motion,246,"motion","Turn and zoom","Controls zoom and ordinary turns. Spatial uses its own turn strength.")
    meter(motion,279,"airflow","Flight wind","Wind trails and small wisps in flight. Cloud crossings have a separate slider.")
    meter(motion,312,"flightfx","Flight scenery","Local particles and precipitation during flights. Set to zero to keep only flight wind, feathers and cloud crossings.")
    local frost=panes.Frost
    meter(frost,9,"frost","Ice opacity","Master opacity. Zero clears all screen frost and leaves airborne snow alone.")
    meter(frost,42,"crystals","Crystal density","More grains along new branches. Zero leaves just the fine lines.")
    meter(frost,75,"branches","Branch detail","Extra forks and finer tips on new growth. Zero leaves only main stems.")
    meter(frost,108,"reach","Frost reach","Higher values add more crystals beside you. Zero limits frost to the rim. Clear centre controls the gap around you.")
    meter(frost,141,"buildup","Freeze speed","Higher values grow ice faster. Previews use accelerated timing.")
    meter(frost,174,"thaw","Thaw speed","Higher values melt ice faster. A warm fire speeds this up further.")
    meter(frost,207,"frequency","Frequency","Higher values shorten the pauses between formations. Zero stops natural freezing.")
    meter(frost,240,"sparkle","Crystal sparkle","How strongly tiny facets catch the light. Zero switches off glints.")
    meter(frost,273,"icewind","Wind influence","Wind and travel steer new growth. Zero removes their directional bias.")
    button(frost,14,310,164,"New formation",function()V.command("test frost")end)
    button(frost,185,310,164,"Fire thaw",function()V.command("test melt")end)
    button(frost,356,310,166,"Frost dashboard",function()V.dashboard("Frost")end)
    button(moments,14,16,250,"Frost controls",function()selectTab("Frost")end,42)
    button(moments,274,16,250,"Frost dashboard",function()V.dashboard("Frost")end,42)
    meter(moments,76,"dew","Dew & rain","Clinging beads during rain and near marshes and waterfalls. Clear hot springs stay dry.")
    meter(moments,109,"drifts","Sand & ash","Small gusts in arid and volcanic areas.")
    meter(moments,142,"campfire","Campfire","Small flames appear near a fire. Settle in for more sparks along the sides and a soft glow.")
    meter(moments,175,"sleep","Sleeping bag","How far your eyes drift closed. Moving or entering combat wakes you.")
    text(moments,17,210,503,24,"Preview a moment",gold,"GameFontNormal")
    local function demo(i,label,key)
        local x,y=12+(i%5)*104,237+math.floor(i/5)*35
        button(moments,x,y,100,label,function()V.command("test "..key)end,31)
    end
    demo(0,"Surfacing","wash");demo(1,"Try frost","frost");demo(2,"Dew","dew")
    demo(3,"Sand","dunes");demo(4,"Campfire","campfire")
    demo(5,"Sleep","sleep");demo(6,"Fireflies","fireflies");demo(7,"Springs","springs")
    demo(8,"Tar pits","tar");demo(9,"Fire Plume","plume")
    local transitions=panes.Transitions
    text(transitions,16,8,355,29,"Click a name to preview. Set to 0% to disable.",gold,"GameFontNormal")
    choices.automatic=button(transitions,380,8,144,"",function()V.adjust("automatic",not V.db.automatic)end)
    for i,item in ipairs(V.transitionList) do
        meter(transitions,41+(i-1)*30,item[1],item[2],item[3],true)
    end
    meter(transitions,251,"dropsize","Drop size","Surfacing and Waterfall. Zero leaves only mist. Clearing speed stays the same.")
    meter(transitions,281,"linger","Clearing time","Shorten or lengthen all seven transitions. Movement still clears water and grit.")
    choices.activity=text(transitions,17,313,508,32,"",dim,"GameFontHighlightSmall")
    choices.effects=text(moments,17,309,509,34,"",dim,"GameFontHighlightSmall")
    meter(climate,7,"weather","Weather boost","Follow the game's rain, snow and sandstorms. Lower values soften gusts and precipitation. Zero turns off Veil's weather response.")
    meter(climate,38,"localfx","Local details","Add steam, spray or other landmark particles over the surrounding habitat.")
    meter(climate,69,"steam","Steam size","Width and height of steam wisps, independent of leaf size.")
    meter(climate,100,"caverns","Cave detail","Density of cave particles, including glints and drifting dust. Zero clears them.")
    meter(climate,131,"dungeonfx","Dungeon intensity","50% gives normal particle density. 100% doubles it. Applies only to dungeons.")
    option(162,"Time of day","time")
    option(162,"Mist particles","mist",true)
    option(193,"Dungeons","dungeons")
    option(193,"Raids","instances",true)
    option(224,"Soften in fights","soften")
    button(climate,283,224,240,"Browse instances",function()
        selectTab("Zones");openList("inside")
    end)
    text(climate,17,255,505,20,"Local appearance    /    Auto clears your choice",gold,"GameFontNormal")
    local function move(d)
        V.localChoice=nextIn(V.habitats,V.localChoice or "auto",d);V.paint()
    end
    button(climate,16,276,33,"<",function()move(-1)end)
    choices.here=text(climate,52,276,238,29,"",pale,"GameFontHighlight","CENTER")
    button(climate,292,276,33,">",function()move(1)end)
    button(climate,339,276,184,"Apply here",function()V.assign(V.localChoice or "auto")end)
    choices.report=text(climate,18,307,505,39,"",cream,"GameFontHighlightSmall")
    buildZones(panes.Zones)
    local preview=plate(panel,15,526,540,82)
    if V.Depth then V.Depth.build(panel,meter) end
    choices.inspect=button(preview,13,12,201,"Dashboard preview",function()V.dashboard()end,57,"Spell_Nature_FarSight")
    choices.info=text(preview,230,9,294,62,"",cream,"GameFontHighlightSmall")
    choices.zoneLabel=text(preview,227,6,118,26,"Zone preview",gold,"GameFontNormal")
    location=text(preview,227,36,190,30,"",pale,"GameFontHighlight")
    weather=button(preview,352,7,78,"",function()
        V.zoneSky=nextIn(V.weathers,V.zoneSky,1)
        if V.preview and V.preview.zone then V.tryZone() end
        V.paint()
    end,28)
    play=button(preview,433,24,94,"",function()
        if V.preview or V.transitions.active~=nil then V.stop()
        elseif page=="Zones" then V.tryZone() end
    end,34)
    footer=text(panel,29,610,242,50,"",pale,"GameFontHighlightSmall")
    choices.minimap=button(panel,278,619,145,"",function()V.adjust("minimap",not V.db.minimap)end,32)
    choices.minimap:SetScript("OnEnter",function()V.tip="Show or hide the minimap button. Type /veil to reopen settings.";V.paint()end)
    choices.minimap:SetScript("OnLeave",function()V.tip=nil;V.paint()end)
    button(panel,432,619,111,"Defaults",function()V.command("reset")end,32)
    selectTab("Particles")
end
function V.paint()
    if not panel or not panel:IsVisible() then return end
    local db=V.db
    local scene=V.render.scene
    local loc=V.location
    local shown=V.preview and (V.preview.zone or V.previewLocation(V.selected,loc)) or loc
    set(header,shown and shown.place or "World of Warcraft")
    set(status,V.status..(scene and ("   /   "..scene.profile[1].."   /   "..(scene.accent or cap(scene.sky))) or ""))
    set(enable,db.enabled and "Turn off" or "Turn on")
    set(choices.minimap,db.minimap and "Minimap on" or "Minimap off")
    mark(choices.minimap,db.minimap)
    set(compare,V.comparing and "Resume" or "Compare 6s")
    for k,b in pairs(tabs) do mark(b,k==page) end
    local current=V.presetName()
    for mode,b in pairs(buttons) do mark(b,mode==current) end
    for mode,b in pairs(limits) do mark(b,mode==db.limit) end
    set(choices.mix,cap(current).." mix")
    local effects=V.transitions
    set(choices.effects,effects.active and effects:describe() or V.effects:describe())
    set(choices.activity,effects:describe())
    set(choices.automatic,db.automatic and "Auto on" or "Auto off")
    mark(choices.automatic,db.automatic)
    for _,item in ipairs(V.transitionList) do mark(choices[item[1]],item[1]==effects.active) end
    for _,item in ipairs(meters)do
        local n=getValue(item.key,item.regional)
        if n~=item.last then
            item.last=n;set(item.value,n.."%")
            item.knob:ClearAllPoints()
            item.knob:SetPoint("CENTER",item.track,"LEFT",RAIL*n*.01,0)
            if n==0 then item.fill:Hide()
            else item.fill:SetWidth(RAIL*.01*math.min(50,n));item.fill:Show()end
            if n>50 then item.more:SetWidth(RAIL*.01*(n-50));item.more:Show()else item.more:Hide()end
        end
    end
    set(choices.time,cap(db.time))
    set(choices.mist,db.mist and "On" or "Off")
    set(choices.instances,db.instances and "On" or "Off")
    set(choices.dungeons,db.dungeons and "On" or "Off")
    set(choices.soften,db.soften and "On" or "Off")
    if loc and loc.mark~=V.previousMark then V.previousMark=loc.mark;V.localChoice=loc.custom or "auto" end
    local profile=V.profiles[V.localChoice]
    set(choices.here,profile and profile[1] or "Auto")
    local raw=V.raw
    if raw then
        set(choices.report,"Map "..tostring(raw.map or "?").."   /   "..cap(raw.sky).." "..math.floor(raw.power*100+.5).."%   /   "..V.render:speedLabel()..
            "\n"..(V.atmo and "Atmosphere is also loaded. Effects can overlap." or "Fog is a preview effect."))
    end
    local active=V.preview or V.transitions.active
    if page=="Zones" then
        choices.info:Hide();choices.zoneLabel:Show();location:Show();weather:Show();play:Show()
        paintZone()
    else
        choices.info:Show();choices.zoneLabel:Hide();location:Hide();weather:Hide()
        if active then
            play:Show();choices.info:SetWidth(192);set(choices.info,"Full-screen effect in progress.")
        else
            play:Hide();choices.info:SetWidth(294)
            set(choices.info,"Preview effects on a small screen. Tick the ones you want in the world.")
        end
    end
    if V.Depth then V.Depth.paint(page=="Motion") end
    set(weather,cap(V.zoneSky))
    set(play,(V.preview or V.transitions.active~=nil) and "Stop" or "Preview")
    mark(play,V.preview~=nil or V.transitions.active~=nil)
    mark(compare,V.comparing)
    mark(choices.mist,db.mist);mark(choices.instances,db.instances)
    mark(choices.dungeons,db.dungeons);mark(choices.soften,db.soften)
    set(footer,V.tip or (page=="Motion" and "Combine the four switches on the right. Changes save automatically." or page=="Frost" and "Try New formation after adjusting density or branches. Frost dashboard previews each style." or V.preview and "Preview continues after closing. Use /veil stop to return to the world." or
        (page=="Particles" and (V.render.reduced and "Temporarily reducing particles while the frame rate is low." or "The particle limit stays the same when you change or recall a mix.") or page=="Zones" and "Choose a zone and click Preview. Follow zone switches as you travel." or page=="Moments" and "Try a moment here. Tune automatic effects in Transitions." or page=="Transitions" and "Auto affects these seven effects only. A preview at 0% uses 50% without changing your settings." or "Drag a bar or use + and - for 5% steps. Hold Shift for 1% steps.")))
end
V.style={plate=plate,rect=rect,text=text,set=set,button=button,mark=mark,crest=crest,
    shell=shell,gold=gold,cream=cream,pale=pale,dim=dim}
function V.togglePanel(tab)
    if V.board and V.board:IsShown() then V.board:Hide() end
    if panel and panel:IsShown() then
        if tab and panes[tab] then selectTab(tab) else panel:Hide() end
        return
    end
    if InCombatLockdown() then V.say("Open the panel after combat.");return end
    if not panel then build()end
    if tab and panes[tab] then selectTab(tab) end
    resize();panel:Show();V.refresh(false)
end
