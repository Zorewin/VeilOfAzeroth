local _,addon=...
-- The dashboard runs a private copy of this engine in its clipped viewport.
function addon.newMoments(V)
local min,max,sin,cos=math.min,math.max,math.sin,math.cos
local range=V.randomRange
local E={growth=0,sleep=0,warm=0,branches={},lines={},bits={}}
V.effects=E
local function ease(t)t=min(1,max(0,t));return t*t*(3-2*t)end
local function approach(x,target,step)
    if x<target then return min(target,x+step) end
    return max(target,x-step)
end

-- Forever's local warmth and occupied sleeping bag auras. Neither IsResting
-- nor the longer-lived reward buff indicates that the player is still there.
local function scan()
    local modern=C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    local fire,bag,benefit=false,false,nil
    local function seen(id,expiry,name)
        if issecretvalue and issecretvalue(id) then return end
        if id==1229739 or id==1289723 then fire=true
        elseif id==1331671 then bag=true
        elseif id==1229741 then
            benefit=(not issecretvalue or not issecretvalue(expiry)) and expiry or 0
        elseif not fire and (not issecretvalue or not issecretvalue(name)) and
            (name=="Campfire Nearby" or name=="Nearby Campfire") then
            -- An exact, readable proximity label can survive a spell ID change.
            -- Never infer heat from a generic campfire or lingering buff name.
            fire=true
        end
    end
    -- A direct query can catch a newly applied aura before the indexed list
    -- settles. Never inspect a secret field or assume a reward means proximity.
    local query=C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if query then
        for _,id in ipairs({1229739,1289723,1331671,1229741}) do
            local a=V.read(query,id)
            if type(a)=="table" then seen(a.spellId,a.expirationTime) end
        end
    end
    for i=1,80 do
        if modern then
            local a=V.read(modern,"player",i,"HELPFUL")
            if not a then break end
            seen(a.spellId,a.expirationTime,a.name)
        elseif UnitBuff then
            local name,_,_,_,_,expires,legacy,_,_,a,b=UnitBuff("player",i)
            if (issecretvalue and issecretvalue(name)) or not name then break end
            if not issecretvalue or not issecretvalue(a) then
                if type(a)=="number" then seen(a,expires,name) else seen(b,legacy,name) end
            end
        else break end
    end
    return fire,bag,benefit
end
function E:stand()
    self.arrived,self.seated,self.seatHint=nil,false,nil
end
function E:camp(fire,benefit,interrupted)
    local now=GetTime()
    if interrupted or not fire then self:stand() end
    if fire then
        local wasWarm=self.lastHeat and now-self.lastHeat<.7
        self.lastHeat=now
        if not interrupted then
            self.arrived=self.arrived or now
            -- Some clients do not expose a sit event when using the fire.
            -- A fresh reward or lingering still in its warmth supplies a fallback.
            if self.seatHint==true or (self.seatHint~=false and
                ((benefit and benefit~=self.benefit and wasWarm) or now-self.arrived>=1.8)) then
                self.seated=true
            end
        end
    end
    self.benefit=benefit
    return fire or (self.lastHeat and now-self.lastHeat<.6)
end
local dry={sand=true,grit=true,red=true,barren=true}
-- Bare rock in a wet forest does not produce a drifting sand bank.
local dusty={[1411]=true,[1413]=true,[1418]=true,[1419]=true,
    [1436]=true,[1441]=true,[1443]=true,[1446]=true,[1451]=true,[1454]=true}
local hot={ash=true,cinder=true,forge=true,fel=true,felgate=true}
local damp={falls=true,swamp=true,marsh=true}
function E:wake()
    self.blockBag=true
    self.asleep=false
    self.sleep=0;self.doze=nil
    if self.dusk then self.dusk:Hide() end
    if self.lids then for _,t in ipairs(self.lids) do t:Hide() end end
end
function E:sense(s,raw)
    local fire,bag,benefit=false,false,nil
    local db=V.db
    if not s.demo and (db.campfire>0 or db.sleep>0 or self.growth>0 or db.frost>0) then
        local ok,warm,rest,reward=pcall(scan)
        if ok then
            fire,bag,benefit=warm,rest,reward
            if not bag then self.blockBag=false end
        end
    end
    local speed=V.read(GetUnitSpeed,"player")
    local moving=type(speed)=="number" and speed>0
    self.pace=moving and speed<150 and min(1,speed/15) or 0
    local interrupted=moving or raw.mounted or raw.taxi or raw.swim or raw.dive or InCombatLockdown()
    if bag and interrupted then self.blockBag=true end
    local k=s.key
    if not s.demo then fire=self:camp(fire,benefit,interrupted) end
    self.asleep=not db.disabled.sleep and db.sleep>0 and k~="still" and not InCombatLockdown() and
        (s.effect=="sleep" or (bag and not interrupted and not self.blockBag))
    self.fire=k~="still" and (s.effect=="campfire" or s.effect=="seated" or (fire and not raw.dive and not raw.taxi))
    self.intensity=self.fire and ((s.demo and s.effect=="seated" or not s.demo and self.seated) and 2 or 1) or 0
    local mode
    if self.asleep then mode="sleep"
    elseif self.fire and not db.disabled.campfire and db.campfire>0 then mode="campfire"
    elseif k=="still" or k=="under" then mode=nil
    elseif s.flight then
        if s.sky=="snow" or s.trace=="crystal" or s.trace=="powder" then mode="frost" end
    elseif (k=="yeti" or k=="icevault" or k=="coldcave") and s.covered then mode="frost"
    elseif not s.covered and (s.sky=="snow" or k=="snow" or k=="froststeam"
        or (s.map==1452 and not s.fel) or s.map==1426) then mode="frost"
    elseif s.sky=="sand" then mode="sand"
    elseif s.sky=="rain" or damp[k] or k=="surface" or s.effect=="dew" then mode="dew"
    elseif (s.dungeon and s.roomHeat) or (not s.dungeon and hot[k]) then mode="ash"
    elseif not s.covered and dry[k] and (k=="sand" or s.custom or dusty[s.map]) then mode="sand" end
    if mode and db.disabled[mode=="ash" and "ashdrift" or mode=="sand" and "sanddrift" or mode] then mode=nil end
    self.mode=s.effect=="frost" and "frost" or mode
    local p=self.patch
    if p and not p.preview then
        for _,edge in ipairs(p.edges) do
            if db.disabled[edge.style] then p.retire=true end
        end
    end
    self.sparse=s.sky=="clear" and (k=="jungle" or k=="marsh" or k=="swamp") and s.effect~="dew"
end
function E:describe()
    return "Moments  "..(self.asleep and "sleep" or self.mode or "quiet")..
        "  /  Frost "..math.floor(self.growth*100+.5).."%  /  Warmth "..math.floor(self.warm*100+.5).."%"..(self.intensity==2 and "  (settled)" or self.fire and "  (nearby)" or "")
end

local root="Interface\\AddOns\\VeilOfAzeroth\\Art\\"
-- All frost is made from line segments and individual, sub-flake grains.
-- The local axes are along the rim and into the view, both in units of
-- screen height. A resize reprojects the same crystals without stretching.
local abs,floor=math.abs,math.floor
local styles=addon.frostStyles
local corners={{1,3},{1,4},{2,3},{2,4}}
local palette={
    -- weight, spread, crystal size, stems, branches, grains, opacity
    icefern   ={30,.031,.118,2,1.02,1.25,1.00},
    icedust   ={18,.118,.074,4,.27,1.18,.86},
    icegust   ={13,.076,.085,5,.44,1.03,.86},
    icebeads  ={13,.088,.022,5,.48,.89,.98},
    icepowder ={20,.103,.057,4,.26,1.36,.78},
    icedeep   ={ 6,.049,.153,3,1.28,1.36,1.02}
}
local grains,textures={},{}
E.grains,E.grainPool=grains,textures
local function chooseStyle(db,profile,wind,avoid)
    local total,choice=0,nil
    for _,key in ipairs(styles) do
        if not db.disabled[key] then
            local weight=palette[key][1]
            if profile=="air" then weight=key=="icedust" and 58 or key=="icegust" and 25 or key=="icepowder" and 8 or 0
            elseif profile=="den" then weight=key=="icedust" and 32 or key=="icebeads" and 14 or 0
            elseif key=="icegust" then weight=weight+wind*57 end
            if key==avoid then weight=weight*.16 end
            total=total+weight
            if weight>0 and range(0,total)<weight then choice=key end
        end
    end
    return choice
end

local function thaw()
    for i=1,#E.branches do
        if E.lines[i] then E.lines[i]:Hide() end
        E.branches[i]=nil
    end
    for i=1,#grains do
        if textures[i] then textures[i]:Hide() end
        grains[i]=nil
    end
    E.patch,E.simIce=nil,nil
    E.growth=0
end
function E:clearIce()
    thaw()
    self.gap,self.zone=nil,nil
end
-- Slots 1-8 hug the frame. Slots 9 and 10 grow from a point in the
-- left or right field. Vary that point on both axes between freezes.
local function chooseSlot(bias,wind,reach,zone)
    local slot
    local chance=min(.68,reach*.0108)
    if zone=="air" then chance=chance*.66 end
    if E.run and E.run>=2 and reach>=30 then chance=E.lastSlot>8 and 0 or 1 end
    if range(0,1)<chance then
        local left=range(0,1)<.5+(wind>0 and .36 or -.36)*bias
        slot=left and 9 or 10
        if slot==E.lastSlot then slot=19-slot end
    elseif range(0,1)<bias then
        local left=wind>0
        local roll=range(0,1)
        slot=roll<.4 and (left and 3 or 4) or roll<.7 and (left and 5 or 6) or (left and 7 or 8)
    end
    if not slot or slot==E.lastSlot then
        local skip=E.lastSlot and E.lastSlot<=8 and E.lastSlot
        slot=floor(range(1,skip and 8 or 9))
        if skip and slot>=skip then slot=slot+1 end
    end
    E.run=E.lastSlot and (slot>8)==(E.lastSlot>8) and E.run+1 or 1
    E.lastSlot=slot
    return slot
end

-- Growth moves from a root to its tips. Nearby grains share a thaw time
-- with their host branch, with a little jitter to create holes and islands.
local function stem(edge,x,y,a,len,start,span,width,heat,light)
    local dx,dy=sin(a)*len,cos(a)*len
    local b={edge=edge,x=x,y=y,dx=dx,dy=dy,length=len,start=start,duration=span,
        width=width,heat=heat,alpha=light,fade=range(.12,.29)}
    local list=E.branches
    list[#list+1]=b
    return b
end
local function grain(edge,host,style,scale,first)
    local f=range(0,1)
    local radius=style=="icedust" and .03 or style=="icepowder" and .02 or .0068
    local near=radius*range(.06,1)^1.55*scale
    local x=host.x+host.dx*f+range(-near,near)
    local y=host.y+host.dy*f+range(-near,near)
    local bead=style=="icebeads" and first
    local powder=range(0,1)<(style=="icepowder" and .61 or .19)
    local sparkle=not bead and not powder and range(0,1)<(style=="icedust" and .53 or .14)
    local art,size,opacity
    if bead then
        x,y=host.x,host.y
        art=root.."Bead"..floor(range(0,5))..".tga"
        size,opacity=range(.005,.010),range(.48,.86)
    elseif powder then
        art=V.choosePath("powder")
        size,opacity=range(.006,.019),range(.19,.42)
    else
        art=V.choosePath(range(0,1)<.58 and "floe" or "mica")
        size,opacity=range(.0016,.0051),range(.46,1)
    end
    local slip=bead or (not powder and range(0,1)<.072)
    local heat=bead and range(.54,.71) or min(.79,max(.014,host.heat+range(-.17,.13)))
    local start=bead and max(0,host.start-.11) or host.start+host.duration*f+range(-.021,.061)
    grains[#grains+1]={edge=edge,x=x,y=edge.field and y or max(.0006,y),size=size,alpha=opacity,
        art=art,angle=bead and 0 or range(-3.14,3.14),heat=heat,
        start=min(.91,max(0,start)),span=range(.046,.16),fade=min(1-heat,slip and .24 or range(.11,.29)),
        bead=bead,fall=slip and range(.024,.081),spin=range(-.23,.23),spark=sparkle and range(0,6.28),
        phase=range(.72,2.1),tone=range(.68,.95),landing=style=="icegust" and range(.007,.028)}
end

local function sprout(edge,style,p,length,lean,stemCount,lineLimit,grainLimit)
    local cfg=palette[style]
    local first=#E.branches+1
    local count=max(1,floor(stemCount))
    local deep=style=="icedeep"
    local wind=style=="icegust"
    local bead=style=="icebeads"
    local feather=style=="icefern" or deep
    local sets={}
    local axis=wind and (lean<0 and -1 or 1)*range(.78,1.12) or lean
    local bend=range(-.24,.24)
    for i=1,count do
        local q=(i-.5)/count-.5
        local shift=cfg[2]*p.scale
        local x=(q*1.6+range(-.13,.13))*shift
        local y=(bead and range(.009,.083) or range(.0002,.004))*p.scale
        local a=axis+q*(wind and .19 or range(.42,1.3))+range(-.115,.115)
        if edge.field then
            -- A free crystal has no flat base. Let stems radiate from a
            -- few nearby seeds and keep wind-driven needles in a fan.
            if feather then x=x*.12 end
            y=y+range(-.45,.45)*shift
            a=a+edge.angle+q*(wind and .34 or range(2.4,4.9))
            x,y=x+edge.ox,y+edge.oy
        end
        local extent=length*range(.45,1.02)
        if i==1 and feather then extent=length end
        local start=edge.delay+(i==1 and 0 or range(.025,.31))+(bead and .105 or 0)
        local duration=min(.97-start,range(.43,.92)-start*.58)
        local heat=min(.77,edge.thaw+range(.08,.25))
        local begin=#E.branches+1
        local joints=feather and floor(range(3,6)) or wind and 2 or 1
        local width=feather and range(.89,1.35) or range(.62,1.16)
        local light=(feather and .68 or wind and .46 or bead and .61 or .045)*range(.73,1.04)
        local angle=range(.67,1.03)
        local twist=bend+range(-.35,.35)
        local maxLines=first-1+floor(lineLimit*i/count)
        if bead and p.detail>0 then
            local spokes=min(maxLines-#E.branches-1,floor(range(2,4)+p.detail))
            for k=1,spokes do
                local tilt=a+k*1.047+range(-.085,.085)
                stem(edge,x,y,tilt,extent*range(.31,.86),start+range(0,.1),
                    duration*range(.49,.88),width*.77,heat*.56,light*.79)
            end
        end
        for j=1,joints do
            local u=(j-1)/joints
            a=a+twist/joints+range(-.074,.074)
            local main=stem(edge,x,y,a,extent/joints,start+duration*u,duration/joints,
                width*(1-.46*u),heat-.16*u,light*(1-.24*u))
            local forks=cfg[5]*p.detail*(1.26-.36*u)
            local quota=begin-1+floor((maxLines-begin+1)*j/joints)
            if p.detail>0 and not bead then
                for d=-1,1,2 do
                    local endAt=d==1 and quota or floor((quota+#E.branches+range(0,2))*.5)
                    local n=floor(forks*range(.62,1.18)+range(0,1))
                    if feather and p.detail>1 then n=max(1,n) end
                    n=min(n,max(0,endAt-#E.branches))
                    for k=1,n do
                        if #E.branches>=endAt then break end
                        local f=(k-range(.19,.89))/n
                        local along=u+f/joints
                        local tilt=a+d*(angle+range(-.135,.135))
                        local len=extent*range(.079,deep and .34 or .267)*(1-.71*along)
                        local bud=main.start+main.duration*f
                        local twig=stem(edge,x+main.dx*f,y+main.dy*f,tilt,len,bud,
                            range(.065,.195),width*.67,max(.015,heat-range(.13,.35)),light*.84)
                        if feather and range(0,1)<p.detail*.55 and #E.branches<endAt-(n-k) then
                            local point=range(.29,.76)
                            stem(edge,twig.x+twig.dx*point,twig.y+twig.dy*point,a+range(-.09,.09),
                                len*range(.24,.62),bud+twig.duration*point,range(.04,.09),
                                width*.44,max(.004,twig.heat-.14),light*.68)
                        end
                    end
                end
            end
            x,y=x+main.dx,y+main.dy
        end
        sets[i]={begin,#E.branches}
    end
    for n=1,grainLimit do
        local group=sets[1+(n-1)%count]
        local host=n<=count and group[1] or floor(range(group[1],group[2]+1))
        grain(edge,E.branches[host],style,p.scale,n<=count)
    end
end

-- Fit the entire formation as one object. Include every branch endpoint,
-- then reserve space for loose grains and runoff. No clipping at the guard.
local function envelope(field)
    local left,right,bottom,top=0,0,0,0
    local function include(x,y)
        left,right=min(left,x),max(right,x)
        bottom,top=min(bottom,y),max(top,y)
    end
    for _,b in ipairs(E.branches) do
        include(b.x,b.y);include(b.x+b.dx,b.y+b.dy)
    end
    for _,g in ipairs(grains) do include(g.x,g.y) end
    field.left,field.bottom=left,bottom
    field.width,field.height=right-left,top-bottom
end
local function fit(R,field,unit,guard)
    local w,h=R.w,R.h
    local margin=max(.095*w,(.192+.138*guard)*h)
    local safe=min(.30*w,margin)+.036*h
    local free=max(1,.46*w-safe)
    local scale=min(unit,free/max(.001,field.width),.69*h/max(.001,field.height))
    local distance=safe+(free-field.width*scale)*field.near
    field.x=(field.leftSide and .5*w-distance-field.width*scale or .5*w+distance)-field.left*scale
    field.y=.15*h+(.74*h-field.height*scale)*field.heightAt-field.bottom*scale
    field.scale=scale
end
local function freeze(R,s,preview,zone)
    local db=V.db
    local small=V.viewport and preview=="frost"
    local wind=R.wind
    local force=min(1,(abs(wind)*.42+(zone=="air" and .85 or E.pace or 0))*.02*db.icewind)
    local style=s.iceStyle or chooseStyle(db,zone,force,E.previous)
    if not style then
        if not preview then return false end
        style="icefern"
    end
    E.previous=style
    local bias=force*.83
    if style=="icegust" then bias=max(bias,min(.91,db.icewind*.017)) end
    local slot=chooseSlot(bias,wind,db.reach,zone)
    local inside=slot>8
    local corner=corners[slot-4]
    local first=inside and (slot==9 and 3 or 4) or corner and corner[1] or slot
    local centre=range(.16,.84)
    local tiny=zone~="ground" or (not preview and not E.fresh and range(0,1)<.18)
    local deep=style=="icedeep"
    local p={slot=slot,age=0,zone=zone,preview=preview,style=style,tip=0,loss=0,edges={},
        peak=range(.76,.966),scale=tiny and range(.35,.65) or range(.8,1.08),
        detail=db.branches*.029,
        rise=small and 8 or preview and 15 or tiny and range(13,27) or deep and range(57,78) or range(39,57),
        hold=small and 1 or preview and 3 or range(2,9),
        retreat=small and 6 or preview and 12 or tiny and range(8,16) or range(15,30)}
    E.patch=p
    if inside then
        p.field={leftSide=slot==9,near=range(0,1)^1.55*.84,
            heightAt=range(0,1)<.6 and range(.28,.70) or range(.04,.96)}
        p.scale=p.scale*range(.69,.94)
        if not preview and not E.fresh and not deep then
            p.rise=p.rise*range(.52,.87)
            p.retreat=p.retreat*range(.62,.95)
        end
    end
    local count=tiny and 1 or range(0,1)<.23 and 3 or (corner or range(0,1)<.60) and 2 or 1
    local limit=R.capacity<=56 and 126 or 220
    p.opacity=(tiny and .74 or 1)*(inside and .89 or 1)
    -- Rare deep ice leaves a few embedded grains after the main thaw.
    if deep and not tiny and not preview then p.retreat=p.retreat+range(10,32) end
    for i=1,count do
        local side=i==2 and corner and corner[2] or first
        local flat=side<=2
        local high=corner and (flat and corner[2]==4 or not flat and corner[1]==2)
        local sign=high and -1 or 1
        local at=corner and ((high and 1 or 0)+sign*range(.026,.078)) or centre
        if i>1 and side==first then
            local step=(i==3 and -1 or 1)*range(.023,.084)
            at=at+(corner and sign*abs(step) or step)
        end
        local sub=style
        if not s.iceStyle and i>1 and range(0,1)<.67 then sub=chooseStyle(db,zone,force,style) or style end
        local cfg=palette[sub]
        local edge={side=side,at=at,flat=flat,style=sub,delay=(i-1)*range(.069,.184),
            thaw=i==1 and range(.28,.50) or range(.06,.43)}
        if inside then
            edge.field=p.field
            edge.angle=sub=="icegust" and (wind>0 and 1 or -1)*range(1,2.1) or range(-3.14,3.14)
            edge.ox=i==1 and 0 or range(-.048,.048)*p.scale
            edge.oy=i==1 and 0 or range(-.067,.067)*p.scale
        end
        p.edges[i]=edge
        edge.light=cfg[7]
        -- Some of the outer groups start thawing while new tips are forming.
        if i==2 and not preview then edge.early=range(.16,.38) end
        local lean=range(-.34,.34)+(corner and sign*.26 or 0)
        if flat then lean=lean+wind*force*.47
        elseif force>0 then lean=lean-force*.27 end
        local length=p.scale*cfg[3]*(i==1 and 1 or range(.47,.91))
        local shoots=cfg[4]+floor(range(-.93,1.66))
        if sub=="icedeep" or sub=="icefern" then shoots=min(shoots,math.ceil(4/count)) end
        if tiny then shoots=2 end
        local maxLines=floor((R.capacity<=56 and 91 or 146)/count)
        local total=min(floor(limit/count),floor((.38+db.crystals*.018)*94*cfg[6]*(tiny and .43 or 1)/count))
        if db.crystals==0 then total=0 end
        sprout(edge,sub,p,length,lean,shoots,maxLines,total)
    end
    if inside then envelope(p.field) end
    return true
end
local function projection(R,edge,x,y,unit)
    local field=edge.field
    if field then return field.x+x*field.scale,field.y+y*field.scale end
    local side=edge.side
    local d=unit*max(0,y)
    local cap=.195*(edge.flat and R.h or R.w)
    if d>cap*.72 then d=cap*(1-.28*math.exp((.72-d/cap)/.28)) end
    if edge.flat then
        return min(R.w,max(0,edge.at*R.w+x*unit)),side==1 and d or R.h-d
    end
    return side==3 and d or R.w-d,min(R.h,max(0,edge.at*R.h+x*unit))
end
-- The fire transition's runoff uses top-origin coordinates.
function E:iceOrigin(R,i)
    local n=#self.branches
    if n==0 then return .5,.025 end
    local b=self.branches[1+((i-1)*13)%n]
    local x,y=projection(R,b.edge,b.x,b.y,self.unit or R.h)
    return x/R.w,1-y/R.h
end
local function drawLine(R,b,i,front,loss,alpha,resize)
    local l=E.lines[i]
    if front<=b.start or loss>=b.heat+b.fade then
        if b.last then l:Hide();b.last=nil end
        return
    end
    local u=min(1,(front-b.start)/b.duration)
    local opacity=alpha*b.edge.light*b.alpha*min(1,u*2.35)
    if loss>b.heat then opacity=opacity*(1-ease((loss-b.heat)/b.fade)) end
    if not l then
        l=R.frame:CreateLine(nil,"ARTWORK",nil,2)
        l:SetColorTexture(.71,.91,1,1)
        E.lines[i]=l
    end
    if resize or u~=b.last then
        local x,y=projection(R,b.edge,b.x,b.y,E.unit)
        local ex,ey=projection(R,b.edge,b.x+b.dx*u,b.y+b.dy*u,E.unit)
        if resize or not b.last then l:SetThickness(max(.55,b.width*min(1.7,R.h/905))) end
        if abs(ex-x)+abs(ey-y)>.025 then
            l:SetStartPoint("BOTTOMLEFT",R.frame,x,y)
            l:SetEndPoint("BOTTOMLEFT",R.frame,ex,ey)
            l:Show()
        else l:Hide() end
        b.last=u
    end
    if b.opacity~=opacity then l:SetAlpha(opacity);b.opacity=opacity end
end

-- Light only a few facets. Settled grains keep their positions and sizes
-- until the view changes, the wind deposits a new grain or a tip breaks off.
local function drawGrain(R,g,i,front,loss,alpha,resize,spark)
    if front<=g.start or loss>=g.heat+g.fade then
        if g.shown then textures[i]:Hide();g.shown=false end
        return
    end
    local u=min(1,(front-g.start)/g.span)
    local melt=max(0,(loss-g.heat)/g.fade)
    local slide=g.fall and melt*melt or 0
    local t=textures[i]
    if not t then
        t=R.frame:CreateTexture(nil,"ARTWORK",nil,3)
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
        if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
        textures[i]=t
    end
    if not g.ready then
        t:SetTexture(g.art)
        t:SetBlendMode(g.spark and "ADD" or "BLEND")
        t:SetVertexColor(g.bead and 1 or g.tone,.88+.12*g.tone,1)
        t:SetRotation(g.angle)
        g.ready=true
    end
    local glint=0
    if g.spark and spark>0 then
        local wave=sin(R.clock*g.phase+g.spark)
        glint=spark*max(0,(wave-.88)/.12)^3
    end
    local a=alpha*g.edge.light*g.alpha*ease(u)*(1-ease(melt))*(1+glint)
    local shifting=slide>0 or g.landing and g.last~=u or g.bead and g.last~=u
    if resize or not g.shown or shifting then
        local x,y=projection(R,g.edge,g.x,g.y,E.unit)
        if g.landing then y=y+R.h*g.landing*(1-u)^2 end
        if slide>0 then
            y=y-R.h*g.fall*slide
            x=x+(g.bead and .002 or .017)*sin(g.spin*13+slide*2)*R.h*slide
            if not g.bead then t:SetRotation(g.angle+slide*g.spin*9) end
        end
        if y<=0 or y>=R.h or x<=0 or x>=R.w then t:Hide();g.shown=false;return end
        local size=max(1.05,g.size*R.h)*(g.bead and (.56+.44*u) or 1)
        t:SetSize(size,size*(1+(g.bead and .65*slide or 0)))
        t:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x,y)
        if not g.shown then t:Show();g.shown=true end
        g.last=u
    end
    if g.opacity~=a then t:SetAlpha(min(1,a));g.opacity=a end
end

local function gap(zone)
    if zone=="den" then return range(24,62) end
    if zone=="air" then return range(18,50) end
    local roll=range(0,1)
    return roll<.19 and range(4,10) or roll<.84 and range(11,25) or range(28,44)
end
function E:iceTick(R,s,dt)
    local db,T=V.db,V.transitions
    local demo=T.preview and T.active=="melt"
    local preview=demo and "melt" or ((s.effect=="frost" or s.iceStyle) and "frost" or nil)
    local zone=preview and "ground" or s.flight and "air" or s.key=="yeti" and "den" or "ground"
    -- Adjust the clock in place if snow starts or eases mid-formation.
    -- Size, protected space, hold and thaw remain independent of weather.
    local snow=not preview and s.sky=="snow" and R.force*(s.flight and .5 or 1) or 0
    local cold=preview=="frost" or (self.mode=="frost" and not self.fire and db.frost>0
        and s.key~="still" and db.frequency>0)
    if not R.frame.CreateLine then return end
    if self.preview~=preview then self:clearIce();self.preview=preview end
    if not self.patch then
        if not cold and not demo then self.gap,self.zone=nil,nil;return end
        self.fresh=self.zone~=zone
        if self.fresh then
            self.zone=zone
            self.gap=zone=="den" and range(23,56) or zone=="air" and range(5,14) or nil
        end
        if self.gap then
            self.gap=self.gap-dt*(preview and 1 or 2^((db.frequency-50)/(db.frequency<50 and 19 or 36)))/(1-.42*snow)
            if self.gap>0 then return end
            self.gap=nil
        end
        if not freeze(R,s,preview,zone) then self.gap=.5;return end
    end
    local p=self.patch
    local front,loss,visible
    if demo then
        front=min(1,(11-T.frostLead)/10.5)
        loss=ease(T.progress*1.22)
        self.simIce=front*ease((1-T.progress)*1.32)
        visible=self.simIce
    elseif not cold or p.leaving or p.zone~=zone or p.retire then
        if not p.leaving then
            p.leaving=true;p.from=p.loss;p.initial=self.growth;p.exit=0
        end
        local seconds=self.fire and (T.active=="melt" and T.duration*.87 or 3.3) or 8
        if self.seated and self.fire then seconds=seconds*.58 end
        if db.frost==0 or db.disabled.frost or s.key=="still" then seconds=.36 end
        p.exit=min(1,p.exit+dt/seconds)
        front,loss=p.tip,p.from+(1-p.from)*p.exit
        self.growth=p.initial*(1-ease(p.exit))
        visible=self.growth
    else
        local speed=1
        if not preview then
            if p.age<p.rise then speed=2^((db.buildup-50)/48)*(1+.22*snow)
            elseif p.age>p.rise+p.hold then speed=2^((db.thaw-50)/43) end
        end
        p.age=p.age+dt*speed
        front=min(1,p.age/p.rise)
        loss=min(1,max(0,(p.age-p.rise-p.hold)/p.retreat))
        p.tip,p.loss=front,loss
        self.growth=p.peak*ease(front)*(1-ease(loss))
        visible=self.growth
    end
    if not demo and (loss>=1 or p.leaving and visible==0) then
        thaw()
        self.gap=preview and 22 or gap(zone)
        return
    end
    local unit=min(R.h,R.w)*(.51+db.reach*.0098)*(1-.18*s.guard)
    local resize=self.w~=R.w or self.h~=R.h or unit~=self.unit or self.guard~=s.guard
    self.unit,self.w,self.h,self.guard=unit,R.w,R.h,s.guard
    if p.field and (resize or not p.field.scale) then fit(R,p.field,unit,s.guard) end
    local alpha=(preview and db.frost==0 and .5 or db.frost*.01)*p.opacity
    local spark=db.sparkle*.017
    local changed=resize or p.last~=front or p.lastLoss~=loss or p.alpha~=alpha or p.spark~=spark
    p.last,p.lastLoss,p.alpha,p.spark=front,loss,alpha,spark
    if changed then
        for _,edge in ipairs(p.edges) do
            edge.melt=loss+(1-loss)*(edge.early or 0)*ease((front-.55)/.45)
        end
        for i,b in ipairs(self.branches) do
            drawLine(R,b,i,front,b.edge.melt,alpha,resize)
        end
    end
    -- Slow glints and grain releases are independent of the 144 Hz tips.
    self.dustTime=(self.dustTime or 0)+dt
    if resize or self.dustTime>=1/60 or p.dustAlpha~=alpha or p.dustSpark~=spark then
        self.dustTime=0;p.dustAlpha,p.dustSpark=alpha,spark
        for i,g in ipairs(grains) do
            drawGrain(R,g,i,front,g.edge.melt,alpha,resize,spark)
        end
    end
end

local function lids(R,dt)
    if not E.asleep and E.sleep==0 then return end
    if E.asleep then
        if not E.doze then
            E.doze=0;E.pause=range(1.35,2.1);E.breath=range(.54,.91);E.phase=range(0,6.28)
        end
        E.doze=E.doze+dt
        local t=E.doze
        -- A hesitant blink, a partial reopening, then a long, uneven settling.
        local close=.38*ease(t/E.pause)-.19*ease((t-E.pause)/.86)
            +.48*ease((t-E.pause-.72)/2.54)-.084*ease((t-E.pause-3.23)/.99)
            +.414*ease((t-E.pause-4.04)/3.7)
        E.sleep=close
    else
        E.doze=nil;E.sleep=approach(E.sleep,0,dt/.63)
    end
    if not E.lids then
        E.lids={}
        for i=1,2 do
            local t=R.frame:CreateTexture(nil,"OVERLAY",nil,6)
            t:SetTexture("Interface\\AddOns\\VeilOfAzeroth\\Art\\Drowse.tga")
            t:SetVertexColor(.028,.021,.047)
            local anchor=i==1 and "TOP" or "BOTTOM"
            t:SetPoint(anchor,R.frame,anchor,0,0)
            if i==2 then t:SetTexCoord(1,0,1,0) end
            E.lids[i]=t
        end
        E.dusk=R.frame:CreateTexture(nil,"OVERLAY",nil,5)
        E.dusk:SetAllPoints(R.frame);E.dusk:SetColorTexture(.093,.066,.136,1)
    end
    local depth=V.db.sleep*.01
    local breath=.012*sin((E.doze or 0)*E.breath+E.phase)+.005*sin(R.clock*1.29)
    local close=E.sleep
    if close>0 then E.dusk:SetAlpha((.1+.19*depth)*close);E.dusk:Show() else E.dusk:Hide() end
    for i,t in ipairs(E.lids) do
        if close<=0 then t:Hide()
        else
            local h=(.19+.81*close)*(.43+.23*depth)*(i==1 and 1.14+breath or .86+breath*.57)
            t:SetSize(R.w,max(1,h*R.h))
            t:SetAlpha((.43+.55*depth)*ease(close*2.15))
            t:Show()
        end
    end
end
-- The aura gives proximity, not a bearing. Keep the centre open and share
-- a slow uneven draught between the low light, the flame tips and the sparks.
local coals={root.."Glow.tga",root.."Halo.tga",root.."Pin.tga",root.."Speck.tga",root.."Lantern.tga"}
local function fireLight(R,layer)
    local t=R.frame:CreateTexture(nil,layer)
    t:SetTexture(root.."Halo.tga")
    t:SetBlendMode("ADD")
    if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
    if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
    t:Hide()
    return t
end
local function snuff(p)
    for _,t in ipairs(p) do t:Hide() end
    p.age=nil
end
local function kindle(p,i)
    p.age=0
    p.life=range(.63,1.58)
    p.phase=range(0,6.28)
    p.side=i%2==1 and E.firstSide or -E.firstSide
    local high=i>2 and range(0,1)<.34
    p.x=high and range(.023,.081) or range(.043,.235)
    p.y=high and range(.054,.19) or range(-.008,.027)
    p.length=range(.029,.073)*(high and .68 or 1)
    p.lift=range(.028,.102)
    p.bend=range(-.28,.28)
    p.power=range(.60,1)
end
local function flames(R,dt,strength,lightLevel)
    -- Overlapping points move along a bending, tapering spine. A
    -- hot base fades first, leaving the tip to curl away on its own.
    local n=E.mode=="campfire" and math.ceil((2+3*strength)*E.intensity) or 0
    local pool=E.flames
    for i=1,max(n,#pool) do
        local p=pool[i]
        if not p then
            p={wait=i==1 and 0 or range(.06,.68)}
            for j=1,8 do
                local t=fireLight(R,"ARTWORK")
                t:SetVertexColor(1,.68-.06*j,.15-.018*j)
                p[j]=t
            end
            pool[i]=p
        end
        if not p.age and i<=n then
            p.wait=p.wait-dt
            if p.wait<=0 then kindle(p,i) end
        end
        if p.age then
            p.age=p.age+dt
            local u=p.age/p.life
            if u>=1 or lightLevel==0 then
                snuff(p);p.wait=range(.065,.48)
            else
                local a=p.phase+u*7
                local len=p.length*R.h*(.56+.48*sin(3.14*u)+.09*sin(2.7*a))
                local x=(p.side<0 and p.x or 1-p.x)*R.w
                local y=(p.y+p.lift*u*u)*R.h
                local lean=p.bend+E.draught+.18*sin(a)
                local light=lightLevel*p.power*(.92+.08*cos(a*3.1))*ease(u*6)
                for j,t in ipairs(p) do
                    local v=(j-1)/7
                    local dx=(u+v)*lean+.082*v*sin(1.47*a-4*v)
                    t:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x+dx*len,y+v*len)
                    t:SetSize(len*(.54-.32*v),len*(.91-.28*v))
                    t:SetAlpha(light*(.33-.18*v)*ease((1-u)*3.1-.64*(1-v)))
                    t:Show()
                end
            end
        end
    end
end
local function hearth(R,dt)
    local strength=V.db.campfire*.01
    local heat=E.warm*strength
    if heat<=0 and not E.lit then return end
    if not E.lit then
        E.firstSide=range(0,1)<.5 and -1 or 1
        if E.flames and E.flames[1] then E.flames[1].wait=0 end
    end
    E.lit=heat>0
    if not E.glows then
        E.glows,E.flames={},{}
        for i=1,2 do
            local t=fireLight(R,"BACKGROUND")
            t:SetVertexColor(1,.355,.076)
            E.glows[i]=t
        end
    end
    local clock=R.clock
    E.draught=.12*sin(clock*1.73)+.08*cos(clock*.57)+.04*sin(clock*4.29)
    local glow=(min(1,E.warm)+.32*max(0,E.warm-1))*strength
    for i,t in ipairs(E.glows) do
        if heat<=0 then t:Hide()
        else
            local a=clock*(1.9+i*.26)+i*4.3
            local pulse=.74+.13*cos(a)+.08*sin(a*2.87)+.05*sin(a*6.53)
            local x=.14+.032*sin(a*.33)
            t:SetPoint("CENTER",R.frame,"BOTTOMLEFT",R.w*(i==1 and x or 1-x),(.025+.019*pulse)*R.h)
            t:SetSize(min(.44*R.w,.69*R.h),R.h*(.26+.16*pulse))
            t:SetAlpha(.09*glow*pulse);t:Show()
        end
    end
    flames(R,dt,strength,(.38+.62*strength)*min(1,E.warm)*min(1,4*strength))
end

-- A small shared pool for dew, windblown grit, volcanic ash and sparks.
-- Each bead has its own cling time, slip distance and evaporation time.
local function spawn(R,p,mode)
    local t=p.tex
    p.mode,p.age,p.side,p.phase=mode,0,range(0,1)<.5 and -1 or 1,range(0,6.28)
    p.start=range(.008,.137)
    p.delay=range(.28,.69)
    p.size=range(.62,1.6)
    local shape
    if mode=="dew" then
        p.life,p.y=range(2.4,7.8),range(.39,.983)
        p.start=range(.016,.414)
        p.track=range(0,1)<.23
        p.distance=p.track and range(.14,.41) or range(.005,.134)
        p.radius=p.track and range(.011,.019) or range(.0038,.0095)
        p.flip=p.side<0 and 1 or 0
        p.tint=range(.53,.87)
        t:SetTexture(root..(p.track and "Runoff" or "Bead")..math.floor(range(0,5))..".tga")
        t:SetVertexColor(1,1,1)
    elseif mode=="campfire" then
        local side=range(0,1)<.7
        p.start=side and range(.035,.18) or range(.18,.345)
        p.y=side and range(.012,.19) or range(.004,.045)
        p.distance=side and range(.21,.56) or range(.13,.33)
        p.life=range(1.45,3.8)
        p.tint=range(.53,.82)
        p.loft=range(-.04,.065)
        shape="ember"
        t:SetVertexColor(1,p.tint,.13)
    elseif mode=="ash" then
        p.start=.5-.482*range(0,1)^.74
        p.y=range(.003,.128)
        p.distance=range(.38,.969)
        p.life=range(2.12,5.43)
        if range(0,1)<.5 then shape="ash";t:SetVertexColor(.72,.65,.59)
        else
            shape="ember"
            if R.scene.fel then t:SetVertexColor(range(.22,.51),1,range(.05,.19))
            else t:SetVertexColor(1,range(.34,.76),range(.05,.21)) end
        end
    else
        p.life=range(1.2,3.8)
        p.distance=range(.078,.27)
        local lane=range(0,1)
        if lane<.57 then
            p.side=R.wind>0 and -1 or 1
            p.start=range(-.014,.86)
            p.y=.003+.089*range(0,1)^2
            p.loft=range(.001,.065)
        elseif lane<.9 then
            p.y=range(.105,.75)
            p.distance=range(.037,.135)
            p.loft=range(.018,.19)
        else
            p.start=range(.014,.83)
            p.y=range(.844,.982)
            p.loft=range(-.12,-.018)
        end
        shape="sand";t:SetVertexColor(1,.73,.4)
    end
    t:SetBlendMode(shape=="ember" and "ADD" or "BLEND")
    t:SetTexCoord(0,1,0,1)
    if shape then t:SetTexture(V.choosePath(shape,mode=="campfire" and coals or nil)) end
    p.bright=shape=="ember"
end
local function accents(R,s,dt)
    local db=V.db
    local mode=E.mode
    if mode=="dew" and V.wash.active then mode=nil end
    local level=mode=="campfire" and db.campfire or mode=="dew" and db.dew
        or (mode=="sand" or mode=="ash") and db.drifts or 0
    local debris=mode=="ash" or mode=="sand"
    if debris then level=level*s.gain.amount*s.gain.detail*s.gain.alpha end
    if s.dungeon and (debris or mode=="dew") then
        level=s.still and 0 or level*db.dungeonfx*.02
    end
    local slots=0
    if level>0 then
        local count=mode=="dew" and (E.sparse and 3 or 10) or mode=="campfire" and 19*E.warm or 7+R.energy*12
        if mode=="dew" and s.sky=="rain" then count=4+8*R.force end
        if mode=="sand" and s.sky~="sand" then count=count*R.energy end
        slots=min(mode=="campfire" and 64 or 26,math.ceil(count*level*.02))
    end
    for i=1,max(slots,#E.bits) do
        local p=E.bits[i]
        if not p then
            p={tex=R.frame:CreateTexture(nil,"ARTWORK"),wait=range(0,mode=="campfire" and .48 or 1.7)}
            if p.tex.SetSnapToPixelGrid then p.tex:SetSnapToPixelGrid(false) end
            if p.tex.SetTexelSnappingBias then p.tex:SetTexelSnappingBias(0) end
            p.tex:Hide();E.bits[i]=p
        end
        if p.mode and (mode~=p.mode or level==0 or i>slots) then p.retire=true end
        if not p.mode and i<=slots then
            if mode=="campfire" then p.wait=min(p.wait,.42) end
            p.wait=p.wait-dt
            if p.wait<=0 then spawn(R,p,mode) end
        end
        if p.mode then
            p.age=p.age+dt
            local u=p.age/p.life
            if p.retire then p.fade=(p.fade or 1)-dt*2.7 end
            if u>=1 or (p.fade and p.fade<=0) then
                p.tex:Hide()
                p.wait=range(.12,p.mode=="dew" and (E.sparse and 12 or 4) or 1.75)
                p.mode,p.retire,p.fade=nil,nil,nil
            else
                local x,y,w,h,alpha=p.start,p.y,11,11,.62
                if p.mode=="dew" then
                    -- A bead sits almost still until the surface can no
                    -- longer hold it. Only larger drops leave a short trail.
                    local slip=max(0,(u-p.delay)/(1-p.delay))^2
                    local fall=p.distance*slip
                    y=y-fall
                    x=x+.0022*slip*sin(p.phase+9*slip)
                    w=p.radius*(.74+.26*ease(u*3))*(1-.18*slip)
                    h=w*(1+.29*slip)
                    if p.track then
                        h=w*3.22
                        local crop=.74*(1-ease(fall/h))+.14*ease((u-.73)*4)
                        p.tex:SetTexCoord(p.flip,1-p.flip,crop,1)
                        y=y+(.84-.5-.5*crop)*h
                        h=h*(1-crop)
                    end
                    alpha=p.tint*(E.sparse and .74 or 1)*(.93+.07*sin(p.phase+7*slip))
                elseif p.mode=="campfire" then
                    local swirl=p.phase+u*8
                    x=x+p.loft*u+.016*sin(swirl)+.009*sin(2.6*swirl)+p.side*(E.draught or 0)*.032*u
                    y=y+p.distance*u*(1.43-.43*u)
                    w,h=12-4*u,22-13*u
                    alpha=.79+.16*sin(p.phase+18*u)
                    p.tex:SetVertexColor(1,p.tint*(1-.69*u),.155-.14*u)
                elseif p.mode=="sand" then
                    x=x+p.distance*u
                    y=y+p.loft*sin(3.14*u)+.006*sin(p.phase+9*u)
                    w,h=18,7
                else
                    x=x+.023*sin(p.phase+6*u)+R.wind*.08*u
                    y=y+p.distance*u
                    w,h=10,17
                    alpha=p.bright and .87+.12*sin(p.phase+21*u) or .54
                end
                x=p.side<0 and x or 1-x
                if x<=0 or x>=1 or y<=0 or y>=1 then
                    p.tex:Hide()
                else
                    local opening=R:visibility(s,x,y)
                    local scale=p.size*min(1.75,R.h/850)*(debris and s.gain.scale or 1)
                    if p.mode=="dew" then scale=V.viewport and max(465,R.h) or R.h end
                    p.tex:SetSize(max(1,w*scale),max(1,h*scale))
                    p.tex:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x*R.w,y*R.h)
                    local a=alpha*ease(u*5)*ease((1-u)*3.4)*ease(min(x,1-x)*45)*opening*(p.fade or 1)
                    if s.dungeon and p.mode~="campfire" then a=a*R.combatAlpha end
                    p.tex:SetAlpha(min(opening,a*(p.retire and 1 or level*.02)))
                    p.tex:Show()
                end
            end
        end
    end
end

function E:tick(R,s,dt)
    V.transitions:tick(R,s,dt)
    if s.key=="still" then
        if not self.cleared then self:clear() end
        return
    end
    self.cleared=false
    local target=self.mode=="campfire" and self.intensity or 0
    self.warm=approach(self.warm,target,dt*(target>self.warm and 2.45 or 1.68))
    hearth(R,dt)
    lids(R,dt)
    accents(R,s,dt)
end
function E:clear()
    V.transitions:reset()
    self:wake()
    self:stand();self.lastHeat,self.benefit,self.intensity=nil,nil,0
    if self.glows then for _,t in ipairs(self.glows) do t:Hide() end end
    if self.flames then
        for i,p in ipairs(self.flames) do
            snuff(p);p.wait=i==1 and 0 or range(.06,.68)
        end
    end
    self.lit=false
    self.mode,self.fire,self.blockBag=nil,false,false
    self.warm,self.preview=0,nil
    self:clearIce()
    for _,p in ipairs(self.bits) do
        p.tex:Hide()
        p.mode,p.fade,p.retire,p.wait=nil,nil,nil,range(0,1)
    end
    self.cleared=true
end
end
addon.newMoments(addon)
