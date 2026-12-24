local _,V=...
local S=V.style
local button,text,plate,set,mark=S.button,S.text,S.plate,S.set,S.mark
local W,H=948,618
local D={group=1,index=2,rows={},tabs={}}
local function selected()return V.effectGroups[D.group][D.index] end
local function level(row)
    local key=row[4] or row[1]
    if type(V.db[key])=="number" then return key end
end
local function enabled(row)
    if row[1]=="mist" then return V.db.mist end
    return not V.db.disabled[row[1]] and V.db[level(row)]~=0
end
local function sync()
    local group=V.effectGroups[D.group]
    local row=selected()
    for i,b in ipairs(D.tabs) do mark(b,i==D.group) end
    local n=0
    for i,b in ipairs(D.rows) do
        local item=group[i+1]
        if item then
            b.name:Show();b.box:Show();set(b.name,item[2]);mark(b.name,item==row)
            local on=enabled(item)
            b.box:SetChecked(on)
            if on then n=n+1 end
        else b.name:Hide();b.box:Hide() end
    end
    set(D.counter,n.." / "..(#group-1).." enabled")
    set(D.name,row[2])
    set(D.help,row[3])
    if row[1]=="wash" then
        D.replay:Hide();D.waterControls:Show()
        set(D.dropLabel,"Drops  "..V.db.dropsize.."%")
    else
        D.waterControls:Hide();D.replay:Show()
    end
    local on=enabled(row)
    local state=not on and "Off" or not V.db.enabled and "Veil is off" or
        (V.frostStyle[row[1]] and (V.db.disabled.frost or V.db.frost==0)) and "Frost is off" or
        ((row[1]=="frost" or V.frostStyle[row[1]]) and V.db.frequency==0) and "Frequency 0%" or
        (V.transitionBy[row[1]] and not V.db.automatic) and "Auto is off" or "On"
    local key=level(row)
    set(D.state,state..(key and state~="Frequency 0%" and ("    "..V.db[key].."%") or ""))
    D.state:SetTextColor(unpack(state=="On" and {.56,.87,.61} or S.dim))
    set(D.action,on and "Turn off" or "Turn on")
    mark(D.action,on)
    if V.frostStyle[row[1]] or row[1]=="frost" then D.tune:Show() else D.tune:Hide() end
end
local modes={sleep="sleep",campfire="campfire",frost="frost",dew="dew",ashdrift="ash",sanddrift="sand"}
local function replay()
    local U=D.engine
    local R,E,T=U.render,U.effects,U.transitions
    R:clear()
    -- No mutation of world exposure, presets, saved trims or the live RNG.
    local db={disabled={},regions={},places={},time="day",mist=false,limit=V.db.limit,classicCentre=V.db.classicCentre}
    for _,k in ipairs(V.controls) do
        db[k]=V.db[k]
        if db[k]==0 and (k==level(selected()) or k=="strength" or k=="density" or k=="localfx"
            or (k=="fireflies" and selected()[1]=="glow")) then db[k]=50 end
    end
    U.db=db
    local row=selected()
    local key=row[1]
    local flight=key=="airflow" or key=="feathers" or key=="airland"
    local sample=key=="airland" and "dunflight" or flight and "redflight" or key=="gusts" and "tanaris" or "redridge"
    local loc=V.previewLocation(V.sampleBy[sample])
    loc.dashboard=true;loc.effect=key
    local raw={hour=12,sky=row[5] or "clear",power=row[5] and .63 or 0}
    local s=V.design(loc,raw,db)
    s.demo=true
    s.site,s.siteCount,s.normal,s.current=nil,0,0,nil
    R.rest=false;R.timer=0;R.energy=.56;R.wind=.24;R.wave=1
    if row.materials then
        s.mix=row.materials;s.normal=math.max(10,math.min(40,db.density*.36))
        s.cavern=key=="depths" or key=="mineral"
        s.desert=key=="dune"
    elseif flight then
        -- Use the actual scenery budget for this sample, without the wind.
        s.normal=key=="airland" and 0 or key=="feathers" and 3 or math.max(12,db.density*.28)
        s.solo=key
    elseif key=="roomBursts" then
        s.current="vent";s.site={"ember","char","spark"};s.siteCount=10
        s.burst={"spark","steam","ember","spark"};s.frequency=1
    elseif key=="mist" then
        s.mix={"steam"};s.normal=10
    elseif key=="gusts" then
        s.current="whirl";s.site={"sand","scud","quartz","straw"};s.siteCount=14;s.desert=true
        R.nextWhirl=R.clock
    elseif key=="afterRain" then
        s.mix={"drip"};s.normal=14
    elseif key=="wake" then
        s.mix={"chaff","oak","seed","maple"};s.normal=28
        R.wake=R.clock+2.35
    end
    local ice=key=="frost" or V.frostStyle[key]
    if (key=="melt" or ice) and db.frost==0 then db.frost=50 end
    if ice then
        s.iceStyle=V.frostStyle[key] and key or nil
        if not s.iceStyle then
            for _,style in ipairs(V.frostStyles) do db.disabled[style]=V.db.disabled[style] end
        end
    end
    R:set(s)
    if key=="roomBursts" then R.nextWhirl=R.clock end
    E:sense(s,raw);E.mode=ice and "frost" or modes[key]
    if V.transitionBy[key] then T:start(R,key,1,true) end
    D.elapsed=0;D.fullSecond=nil
    D.length=T.active and T.duration+.85+(T.frostLead or 0) or ice and 19 or key=="sleep" and 13 or key=="campfire" and 9 or key=="wake" and 4 or 8
    set(D.caption,key=="campfire" and "Approaching" or "Preview")
    D.progress:SetWidth(1)
    sync()
end
local function pick(group,i)
    D.group=group;D.index=i
    replay()
end
local function toggle(i)
    local row=V.effectGroups[D.group][i]
    local on=not enabled(row)
    if row[1]=="mist" then V.db.mist=on
    else
        V.db.disabled[row[1]]=not on or nil
        local k=level(row)
        if on and k and V.db[k]==0 then V.db[k]=50 end
    end
    -- Close an automatic transition immediately. Other particles retire naturally.
    if not on and V.transitions.active==row[1] and not V.transitions.preview then V.transitions:finish() end
    V.refresh(true);sync()
end
local function update(f,dt)
    if InCombatLockdown() then
        if V.fullscreen then V.cancelScreen() else f:Hide() end
        return
    end
    D.elapsed=D.elapsed+dt
    if D.elapsed>=D.length then
        if V.fullscreen then f:Hide();return end
        replay()
    end
    if V.fullscreen then
        local remaining=math.ceil(D.length-D.elapsed)
        if remaining~=D.fullSecond then
            D.fullSecond=remaining
            set(D.fullLabel,selected()[2].."    "..remaining.."s")
        end
    end
    local U=D.engine
    local key=selected()[1]
    if key=="campfire" and D.elapsed>3.1 then
        U.effects.intensity=2;set(D.caption,"Settled")
    elseif key=="frost" or V.frostStyle[key] then
        local label=D.elapsed<8 and "Growing" or D.elapsed<9 and "Settled" or D.elapsed<15 and "Thawing" or "Clear"
        set(D.caption,label)
    elseif key=="sleep" and D.elapsed>11.7 then
        U.effects.asleep=false;set(D.caption,"Waking")
    end
    U.render:tick(dt)
    D.progress:SetWidth(math.max(1,624*D.elapsed/D.length))
end
-- Only the transparent particle frame travels. The lake and clipping
-- rectangle stay on the dashboard. One preview pool serves both sizes.
local function place(target)
    local view=D.engine.viewport
    view:ClearAllPoints()
    view:SetParent(target)
    view:SetAllPoints(target)
end
local function closeScreen(resume)
    if not V.fullscreen then return end
    -- Clean up directly even if the UI is hidden when combat begins.
    V.fullscreen=nil
    if D.full:IsShown() then D.full:Hide() end
    D.engine.render:clear()
    place(D.clip)
    if V.render.scene and not V.comparing then V.render.frame:Show() end
    if resume and not InCombatLockdown() then
        V.resizeDashboard()
        V.board:Show()
        replay()
    end
end
function V.cancelScreen()closeScreen(false) end
local function buildScreen()
    local f=CreateFrame("Frame","VeilOfAzerothFullscreen",UIParent)
    D.full=f
    f:SetAllPoints(UIParent);f:EnableMouse(false)
    f:SetFrameStrata("BACKGROUND");f:SetFrameLevel(1)
    f:Hide()
    table.insert(UISpecialFrames,"VeilOfAzerothFullscreen")
    local bar=plate(f,0,0,405,38)
    bar:ClearAllPoints();bar:SetPoint("TOP",f,"TOP",0,-14)
    bar:SetFrameStrata("DIALOG")
    D.fullLabel=text(bar,12,3,200,32,"",S.gold,"GameFontNormal")
    button(bar,216,5,90,"Replay",replay,28)
    button(bar,311,5,88,"Back",function()f:Hide()end,28)
    f:SetScript("OnUpdate",update)
    f:SetScript("OnHide",function(self)
        -- Hiding the entire UI pauses the sample without closing it.
        if not self:IsShown() then closeScreen(true) end
    end)
end
local function playFull()
    if not V.canPreviewScreen() then return end
    if not D.full then buildScreen() end
    V.board:Hide()
    place(D.full)
    V.fullscreen=D.full
    if V.render.frame then V.render.frame:Hide() end
    D.full:Show()
    replay()
end
local function build()
    local f=CreateFrame("Frame","VeilOfAzerothDashboard",UIParent,"BackdropTemplate")
    V.board=f;f.data=D
    f:SetSize(W,H);f:SetPoint("CENTER",UIParent,"CENTER",0,0)
    f:SetBackdrop(S.shell);f:SetBackdropColor(.115,.073,.043,1)
    f:SetFrameStrata("DIALOG");f:SetMovable(true);f:SetClampedToScreen(true)
    f:EnableMouse(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    table.insert(UISpecialFrames,"VeilOfAzerothDashboard")
    local head=plate(f,15,12,918,50)
    S.crest(head,2,49)
    text(head,61,6,365,37,"Veil of Azeroth    /    Dashboard",S.gold,"GameFontNormalLarge")
    text(head,448,6,244,37,"Forever    1.12.0",S.dim,"GameFontHighlightSmall","RIGHT")
    button(head,708,9,154,"Back to settings",function()f:Hide();V.togglePanel()end,32)
    local close=CreateFrame("Button",nil,head,"UIPanelCloseButton")
    close:SetPoint("RIGHT",head,"RIGHT",-5,0);close:SetScript("OnClick",function()f:Hide()end)
    local size=0
    for i,group in ipairs(V.effectGroups) do
        local g=i
        local cell=math.floor((W-28)/#V.effectGroups)
        D.tabs[i]=button(f,15+(i-1)*cell,69,cell-3,group[1],function()pick(g,2)end,35)
        size=math.max(size,#group-1)
    end
    local list=plate(f,15,112,258,452)
    text(list,15,6,85,27,"Effects",S.gold,"GameFontNormal")
    D.counter=text(list,106,6,138,27,"",S.dim,"GameFontHighlightSmall","RIGHT")
    for i=1,size do
        local index=i+1
        local y=37+(i-1)*37
        local box=CreateFrame("CheckButton",nil,list,"UICheckButtonTemplate")
        box:SetSize(30,30);box:SetPoint("TOPLEFT",list,"TOPLEFT",10,-y-1)
        box:SetScript("OnClick",function()toggle(index)end)
        local b=button(list,44,y,202,"",function()pick(D.group,index)end,33)
        D.rows[i]={box=box,name=b}
    end
    local right=plate(f,281,112,652,452)
    D.name=text(right,15,4,270,32,"",S.gold,"GameFontNormalLarge")
    D.caption=text(right,287,4,152,32,"",S.cream,"GameFontHighlight","CENTER")
    D.state=text(right,444,4,192,32,"",S.dim,"GameFontNormal","RIGHT")
    local clip=CreateFrame("Frame",nil,right)
    D.clip=clip
    clip:SetSize(624,312);clip:SetPoint("TOPLEFT",right,"TOPLEFT",14,-39)
    clip:SetClipsChildren(true)
    local lake=clip:CreateTexture(nil,"BACKGROUND")
    lake:SetAllPoints(clip);lake:SetTexture("Interface\\AddOns\\VeilOfAzeroth\\Art\\Stillwater.tga")
    local viewport=CreateFrame("Frame",nil,clip)
    viewport:SetAllPoints(clip);viewport:EnableMouse(false)
    local U={viewport=viewport,read=V.read,transitionBy=V.transitionBy,familyOf=V.familyOf}
    V.newRenderer(U);V.newMoments(U);V.newTransitions(U)
    D.engine=U
    S.rect(right,14,352,624,3,.32,.21,.08)
    D.progress=S.rect(right,14,352,1,3,1,.76,.29,1,"ARTWORK")
    D.help=text(right,16,361,620,42,"",S.pale,"GameFontHighlight")
    D.replay=button(right,14,405,304,"Replay",replay,34)
    local strip=CreateFrame("Frame",nil,right)
    strip:SetSize(304,34);strip:SetPoint("TOPLEFT",right,"TOPLEFT",14,-405)
    D.waterControls=strip
    local function resizeDrops(d)
        V.adjust("dropsize",math.max(0,math.min(100,V.db.dropsize+d*(IsShiftKeyDown() and 1 or 5))))
        replay()
    end
    button(strip,0,0,103,"Replay",replay,34)
    button(strip,110,0,35,"-",function()resizeDrops(-1)end,34)
    D.dropLabel=text(strip,148,0,118,34,"",S.cream,"GameFontNormal","CENTER")
    button(strip,269,0,35,"+",function()resizeDrops(1)end,34)
    D.screen=button(right,325,405,153,"Fullscreen",playFull,34)
    D.action=button(right,485,405,153,"",function()toggle(D.index)end,34)
    text(f,28,567,723,32,"Select an effect, then click Fullscreen to see it in the world. Previewing leaves your checkboxes unchanged.",S.cream,"GameFontHighlightSmall")
    D.tune=button(f,758,570,162,"Frost controls",function()f:Hide();V.togglePanel("Frost")end,29)
    f:SetScript("OnHide",function(self)if not self:IsShown() then U.render:clear() end end)
    f:SetScript("OnUpdate",update)
end
function V.resizeDashboard()
    if V.board then V.board:SetScale(math.min(1,(UIParent:GetWidth()-20)/W,(UIParent:GetHeight()-20)/H)) end
end
function V.dashboard(tab)
    if InCombatLockdown() then V.say("Open the dashboard after combat.");return end
    V.cancelScreen()
    if V.panel then V.panel:Hide() end
    if V.preview or V.transitions.preview then V.stop() end
    if not V.board then build() end
    if tab=="Frost" then D.group,D.index=#V.effectGroups,2 end
    V.resizeDashboard();V.board:Show();replay()
end
