local _,addon=...
-- The dashboard runs a private copy of this engine in its clipped viewport.
function addon.newTransitions(V)
local min,max,sin,cos,abs=math.min,math.max,math.sin,math.cos,math.abs
local range=V.randomRange
local function ease(t)t=min(1,max(0,t));return t*t*(3-2*t)end
local T={active=nil,preview=false,sprites={},cool={},elapsed=0,progress=0,shed=0}
V.transitions=T
-- Surfacing and Waterfall share droplet geometry, with different placement.
local wash={active=false,runs={},lenses={}}
V.wash=wash
local streams,steps=12,7
local function stroke(frame,layer,r,g,b)
    local l=frame:CreateLine(nil,"OVERLAY",nil,layer)
    l:SetColorTexture(r,g,b,1)
    l:Hide()
    return l
end
local function rim(frame)
    return {shade=stroke(frame,0,.033,.145,.195),shine=stroke(frame,1,.75,.93,1)}
end
local function hideRim(r)
    r.shade:Hide();r.shine:Hide()
end
local function trace(l,f,x1,y1,x2,y2,width,alpha)
    l:SetStartPoint("TOPLEFT",f,x1,-y1)
    l:SetEndPoint("TOPLEFT",f,x2,-y2)
    l:SetThickness(width);l:SetAlpha(alpha);l:Show()
end
-- Independent rivulets and suspended lenses. There is deliberately no shared
-- waterline. The centre opens first while small drops cling near the edges.
local function clearLenses()
    for _,p in ipairs(wash.lenses) do p.tex:Hide() end
end
local function wetGlass(R)
    local power=min(1,T.power)
    local channels=math.ceil(6+10*power)
    local total=channels+math.ceil(22+55*power)
    local falls=T.active=="waterfall"
    if falls then channels=math.ceil(channels*.57);total=math.ceil(total*.67) end
    for i=1,total do
        local p=wash.lenses[i]
        if not p then
            local t=R.frame:CreateTexture(nil,"OVERLAY",nil,3)
            if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
            if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
            p={tex=t};wash.lenses[i]=p
        end
        local flow=i<=channels
        p.flow=flow
        p.tex:SetTexture("Interface\\AddOns\\VeilOfAzeroth\\Art\\"..(flow and "Runoff" or "Bead")..math.floor(range(0,5))..".tga")
        p.tex:SetTexCoord(i%2,1-i%2,0,1)
        p.tex:Hide()
        if flow then
            -- A little room between streams, with larger gaps in random places.
            p.x=(i-.5+range(-.46,.46))/channels
            p.y=range(.005,.65)
        else
            local x,y=range(.015,.985),range(.028,.89)
            -- Some tiny droplets break away close to a wet track.
            if i%3==0 then
                local near=wash.lenses[1+math.floor(x*channels)]
                x=near.x+(.003+.016*y)*(i%2==0 and 1 or -1)
                y=near.y+.12*y
            end
            p.x,p.y=x,y
        end
        if falls then
            -- A side splash breaks into fine beads with a few short runs.
            -- Place them independently so no curtain sweeps the horizon.
            p.x=.5+T.side*(.084+.403*range(0,1)^.66)
            p.y=range(.036,.83)
        end
        local outer=ease(abs(p.x-.5)*2.65)
        p.lag=range(0,flow and .059 or .15)
        p.hold=flow and range(.02,.16) or range(.11,.54)
        p.span=(flow and range(.34,.79) or range(.39,.99))*(.51+.49*outer)
        -- The head of the stream is part of the texture. Couple the full
        -- length to its width to prevent stretching that head into a spike.
        p.radius=flow and range(.015,.033) or (.004+.009*range(0,1)^2)
        p.distance=flow and range(.66,1.34) or range(.04,.63)
        p.aspect=flow and range(2.7,3.8) or range(.83,1.15)
        p.slope,p.seed=range(-.026,.026),range(0,6.28)
        p.visibility=range(.62,.95)
        if falls then
            p.radius=p.radius*.83
            p.lag=range(0,.29);p.span=min(.96-p.lag,p.span*.83)
            p.slope=-T.side*range(.028,.116)
            p.hold=p.hold*.67
        end
        p.flip=i%2
    end
    wash.wet=total
end
local function drain(R,s)
    -- Avoid subpixel drops in the small dashboard, but use true viewport
    -- proportions on the main display. Intensity never inflates a bead.
    local unit=(V.viewport and max(465,R.h) or R.h)*V.db.dropsize*.02
    for i=1,wash.wet do
        local p=wash.lenses[i]
        local t=p.tex
        local u=(T.progress-p.lag)/p.span
        if unit>0 and u>0 and u<1 then
            local v=max(0,(u-p.hold)/(1-p.hold))
            local fall=v*v*(.75+.25*v)
            local x=p.x+(p.slope+T.shift)*fall+.0017*sin(13*v+p.seed)*v
            local y=p.y+p.distance*fall
            local w=p.radius*unit*(1-.28*v)
            local h=w*p.aspect
            if p.flow then
                -- Reveal the channel behind a moving head. The tail catches
                -- up as the rivulet breaks, while the head keeps its shape.
                local travel=p.distance*fall*R.h
                local tail=ease((travel+.07*h)/h)*(1-ease((u-.56)/.42))
                local crop=.74*(1-tail)
                t:SetTexCoord(p.flip,1-p.flip,crop,1)
                y=y+(.5+.5*crop-.84)*h/R.h
                h=h*(1-crop)
            else
                h=h*(1+.58*v)
            end
            local pass=R:visibility(s,x,1-y)
            local a=ease(u*14)*ease((1-u)*3.1)*p.visibility*T.power
                *(pass+(1-pass)*.52*ease(1-T.progress*4))*ease((1.06-y)*6)
            a=a*(.94+.06*sin(p.seed+7*v))
            if a>.01 and x>0 and x<1 and y<1.06 then
                t:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x*R.w,(1-y)*R.h)
                t:SetSize(max(1,w),max(1,h))
                t:SetAlpha(min(1,a));t:Show()
            else t:Hide() end
        else t:Hide() end
    end
end
function wash:stop()
    if not self.active then return end
    self.active=false
    clearLenses();self.wet=nil
    for _,run in ipairs(self.runs) do for _,r in ipairs(run) do hideRim(r) end end
end
local function createRuns(frame)
    for i=1,streams do
        local run={}
        for j=1,steps do run[j]=rim(frame) end
        wash.runs[i]=run
    end
end
function wash:start(R)
    self:stop()
    local kind=T.active
    if kind=="wash" or kind=="waterfall" then self.active=true;wetGlass(R);return true end
    if not R.frame.CreateLine then return false end
    if #self.runs==0 then createRuns(R.frame) end
    self.count=min(streams,math.ceil((kind=="melt" and 8 or streams)*min(1,T.power)))
    self.active=true
    for i,run in ipairs(self.runs) do
        local side=i%2==0 and 1 or -1
        run.x=.5+side*range(.19,.486)
        run.y=range(.025,.43)
        run.delay=range(.54,.91)+.42*run.y
        run.duration=range(.72,1.49)
        run.span=range(.075,.32)
        run.angle=side*range(-.02,.04)
        run.phase=range(0,6.28)
        run.width=range(.8,2.4)
        if kind=="melt" then
            run.x,run.y=V.effects:iceOrigin(R,i)
            run.x=min(.99,max(.01,run.x+range(-.006,.006)))
            run.y=min(.994,max(.004,run.y))
            run.delay=range(.38,1.14)
            run.duration=range(.79,1.43)
            run.span=range(.05,.17)
        elseif kind=="shelter" then
            run.x=.5+side*range(.28,.48)
            run.delay=range(.01,.81)
            run.duration=range(1.0,1.81)
            run.width=range(.64,1.35)
        end
    end
    return true
end
local function runoffX(run,y)
    return min(.999,max(.001,run.x+run.angle*y+T.shift*y+.0034*sin(run.phase+15*y)+.0016*sin(32*y-run.phase)))
end
function wash:tick(R,s)
    if self.wet then drain(R,s);return end
    local t=T.progress*2.65
    local w,h,frame=R.w,R.h,R.frame
    local unit=min(1.7,max(.7,h/850))
    for i=1,self.count do
        local run=self.runs[i]
        local u=(t-run.delay)/run.duration
        if u>0 and u<1 then
            local head=run.y+(.19*u+.92*u*u)*(1-run.y)*(T.active=="melt" and .29 or 1)
            local length=run.span*ease(u*4)*ease((1-u)*3)
            local a=ease(u*7)*ease((1-u)*3.2)*T.power
            local y0=head
            local x0=runoffX(run,head)
            for j,r in ipairs(run) do
                local y=head-length*j/steps
                local x=runoffX(run,y)
                if y0<1 and y>0 and y0-y>.0001 then
                    local alpha=a*(1-(j-1)/steps)^1.42*R:visibility(s,x,1-y)
                    local d=unit*run.width*(1.16-.74*j/steps)
                    trace(r.shade,frame,x0*w,y0*h,x*w,y*h,d*2.35,.27*alpha)
                    trace(r.shine,frame,x0*w-unit,y0*h,x*w-unit,y*h,max(.72,d*.69),.49*alpha)
                else hideRim(r) end
                x0,y0=x,y
            end
        elseif run.visible then
            for _,r in ipairs(run) do hideRim(r) end
        end
        run.visible=u>0 and u<1
    end
end

-- One bounded pool for spray, cloud wisps, hot flecks and windblown grit.
-- Ash has a main fleck and two fragments, all sharing a point of impact.
local function add(R,art,style,x,y,side,delay,span,scale)
    local i=T.used+1
    local p=T.sprites[i]
    if not p then
        local tex=R.frame:CreateTexture(nil,"OVERLAY",nil,2)
        tex:Hide()
        if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end
        if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end
        p={tex=tex};T.sprites[i]=p
    end
    T.used=i
    if p.cell then p.tex:SetTexCoord(0,1,0,1);p.cell=nil end
    p.tex:SetTexture(V.choosePath(art))
    p.tex:SetBlendMode(style=="heat" and "ADD" or "BLEND")
    p.style,p.x,p.y,p.side,p.start,p.span,p.scale=style,x,y,side,delay,span,scale
    p.phase,p.drift,p.tilt=range(0,6.283),range(.68,1.37),range(-.55,.55)
    return p
end
local function scatter(R,kind)
    local weight=min(1,T.power)
    local n=math.ceil(6*weight)
    if kind=="wash" then
        for i=1,7+n do
            local side=i%2==0 and 1 or -1
            local p=add(R,"steam","film",.5+side*range(.03,.46),range(.23,.94),side,0,range(.16,.44),range(.64,1.27))
            -- Keep overlapping wisps translucent. Reuse the random phase so
            -- the drop and runoff patterns keep their own timing.
            p.opacity=.08+.12*(p.phase/6.283)^1.4
        end
    elseif kind=="ash" then
        local floorCount=math.ceil((n+2)*.57)
        for i=1,n+2 do
            local side=i%2==0 and 1 or -1
            local x,y
            if i<=floorCount then
                x=.024+.952*(i-range(.12,.88))/floorCount
                y=range(.027,.179)
            else
                x=.5+side*range(.329,.476)
                y=range(.19,.81)
            end
            local t,life,size=range(0,.29),range(.32,.54),range(.65,1.42)
            add(R,"ember","heat",x,y,side,t,life,size)
            add(R,"char","soot",x,y,side,t,life,size)
            for d=-1,1,2 do
                add(R,"ash","chip",x,y,d,t+life*.84,range(.12,.21),size*range(.37,.63))
            end
        end
    elseif kind=="grit" then
        for i=1,7+6*n do
            local side=range(0,1)<.67 and T.side or -T.side
            local x,y
            if i%4==0 or i%4==1 then
                x,y=range(.025,.975),i%4==0 and range(.795,.97) or range(.034,.224)
            else
                x,y=.5+side*range(.126,.478),range(.055,.939)
            end
            add(R,"sand","grain",x,y,side,range(0,.36),range(.37,.63),range(.63,1.48))
        end
    elseif kind=="clouds" then
        for i=1,5+2*n do
            local side=i%2==0 and 1 or -1
            local y=range(.26,.86)
            if i<=2 then y=range(.76,.87) end
            local p=add(R,"cloud","bank",range(.081,.24),y,side,i<=2 and 0 or range(.02,.48),
                range(.39,.65),range(.65,1.4))
            p.opacity=range(.056,.241)
        end
    elseif kind=="waterfall" then
        for i=1,3+n do
            local p=add(R,"cloud","spray",.5+T.side*range(.23,.48),range(.12,.78),T.side,
                range(.01,.32),range(.19,.46),range(.72,1.23))
            p.opacity=range(.046,.124)
        end
    elseif kind=="melt" then
        for i=1,n+2 do
            local x,y=V.effects:iceOrigin(R,i)
            local side=x<.5 and -1 or 1
            add(R,"cloud","vapour",x,1-y,side,
                range(.1,.48),range(.29,.55),range(.6,1.24))
        end
    end
end
local function draw(R,s,p,t)
    local u=(t-p.start)/p.span
    local tex=p.tex
    if u<=0 or u>=1 then
        if p.shown then tex:Hide();p.shown=false end
        return
    end
    local x,y,style,side=p.x,p.y,p.style,p.side
    local w,h,a,turn=12,9,1,p.tilt
    local fade=ease(u*5)*ease((1-u)*4)
    local wave=sin(p.phase+u*5)
    if style=="film" then
        x=x+side*.053*u+T.shift*u
        y=y-.27*u*u
        turn=.1*wave+p.tilt
        w,h,a=538+73*u,351+124*u,p.opacity*(1-u)
        fade=ease(u*12)*ease((1-u)*2)
        tex:SetVertexColor(.66,.86,.96)
    elseif style=="heat" or style=="soot" then
        local land=1-ease(u*4.6)
        x=x+side*.026*land;y=y-.09*land
        local cool=ease((u-.14)*1.8)
        if style=="heat" then
            if s.fel then tex:SetVertexColor(.49-.36*cool,1-.34*cool,.14-.09*cool)
            else tex:SetVertexColor(1,.68-.49*cool,.16-.12*cool) end
            w,h,a=22,26,(1-cool)*(.83+.12*wave)
        else
            if s.fel then tex:SetVertexColor(.23,.48-.23*cool,.12+.07*cool)
            else tex:SetVertexColor(.56-.27*cool,.29-.075*cool,.15+.04*cool) end
            w,h,a=13,11,.83*ease(u*3.4)
        end
    elseif style=="chip" then
        x=x+side*.028*u*p.drift+(R.wind*.051+T.shift)*u
        y=y+.054*u-.143*u*u*p.drift
        turn=turn+side*u*4
        if s.fel then tex:SetVertexColor(.39,.46,.34) else tex:SetVertexColor(.55,.45,.37) end
        a=.85
    elseif style=="grain" then
        local stick=1-ease(u*4)
        local slip=ease((u-.57)*2.34)
        x=x+side*.096*stick+(.13*R.wind+T.shift-side*.053)*slip
        y=y+.055*stick+.026*sin(slip*3.14)-.13*slip*slip
        turn=turn+slip*side*3.4
        tex:SetVertexColor(1,.73,.4)
        w,h,a=16,11,.72
    elseif style=="bank" then
        local rush=(.74+.34*R.cruise)*p.drift
        x=.5+side*(p.x+(.10*u+.32*u*u)*rush)
        y=y+(y-.5)*.24*u+.017*wave
        w,h,a=(211+260*u)*rush,83+91*u,p.opacity*(.84+.16*wave)
        tex:SetVertexColor(.85,.935,1)
    elseif style=="spray" then
        x=x-side*.146*u+.012*wave
        y=y+.165*u-.235*u*u*p.drift
        w,h,a=113+176*u,48+72*u,p.opacity
        tex:SetVertexColor(.63,.91,1)
    else
        x=x-side*.035*u+.019*wave
        y=y+.216*u*p.drift
        w,h,a=100+118*u,42+75*u,.155
        tex:SetVertexColor(.92,.97,1)
    end
    local scale=min(1.7,max(style=="film" and .3 or .65,R.h/850))*p.scale
    local opening=R:visibility(s,x,y)*ease(min(x,1-x,y,1-y)*24)
    if opening<.005 then tex:Hide();p.shown=false;return end
    tex:SetSize(w*scale,h*scale)
    if style=="bank" or style=="spray" or style=="vapour" then
        if not p.cell and tex.SetRotation then tex:SetRotation(0) end
        V.animateCell(p,u)
    elseif tex.SetRotation then tex:SetRotation(turn) end
    tex:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x*R.w,y*R.h)
    tex:SetAlpha(min(1,a*fade*T.power*opening))
    tex:Show();p.shown=true
end
local water={wash=true,melt=true,waterfall=true,shelter=true}
local function strength(name,preview)
    local level=V.db[name]
    if preview and level==0 then level=50 end
    return level<=50 and level*.02 or 1+(level-50)*.011
end
function T:finish()
    wash:stop()
    for i=1,self.used or 0 do
        local p=self.sprites[i]
        p.tex:Hide();p.shown=false
    end
    self.active,self.preview,self.used=nil,false,0
end
function T:reset()
    self:finish()
    self.history=nil
end
function T:zoneChange(R)
    -- Flight routes cross several maps. Keep the next cloud deadline.
    if R.scene and R.scene.flight and not self.preview then
        if self.active~="clouds" then self:finish() end
    else self:reset() end
end
function T:describe()
    local item=V.transitionBy[self.active]
    if item then return (self.preview and "Preview" or "Active").."  •  "..item[2] end
    return V.db.automatic and "Automatic  •  Waiting for a change in your surroundings." or "Manual previews only."
end
function T:start(R,key,exposure,preview)
    if not R.scene or InCombatLockdown() or R.scene.key=="still" then return false end
    if not preview and (self.active or not V.db.automatic or V.db[key]==0 or V.db.disabled[key]) then return false end
    if (key=="melt" or key=="shelter") and not R.frame.CreateLine then return false end
    self:finish()
    self.active,self.preview=key,not not preview
    self.progress,self.shed,self.shift=0,0,0
    self.frostLead=nil
    self.last=GetTime()
    self.side=range(0,1)<.5 and -1 or 1
    if key=="grit" and abs(R.wind)>.05 then self.side=R.wind>0 and -1 or 1 end
    self.exposure=exposure
    self.power=strength(key,preview)*exposure
    self.duration=V.transitionBy[key][4]*(.5+.01*V.db.linger)
    if key=="wash" then self.duration=self.duration*(.83+.17*exposure)
    elseif key=="melt" then
        self.ice=preview and 1 or max(.03,V.effects.growth)
        self.duration=self.duration*(.51+.49*self.ice)
        if preview then
            self.frostLead=11
            V.effects:clearIce()
            V.effects:iceTick(R,R.scene,0)
        end
    end
    if water[key] then wash:start(R) end
    scatter(R,key)
    return true
end
function T:tick(R,s,dt)
    local key=self.active
    if not key then return end
    if InCombatLockdown() or s.key=="still" or (not self.preview and
        (V.db[key]==0 or V.db.disabled[key] or not V.db.automatic or s.demo or s.key=="under"
        or (s.flight~=(key=="clouds")))) then self:finish();return end
    local now=GetTime()
    local elapsed=max(0,now-self.last)
    self.last=now
    if self.frostLead and self.frostLead>0 then
        self.frostLead=max(0,self.frostLead-elapsed)
        return
    end
    local turn=R.yaw or 0
    self.shift=max(-.085,min(.085,self.shift+turn*dt*.36))
    local move=min(1,(R.speed or 0)/14)
    local force=1
    if key=="wash" or key=="waterfall" or key=="shelter" then
        force=key=="wash" and (1+.38*move+.49*abs(turn)) or 1+.64*move+.62*abs(turn)
    elseif key=="grit" or key=="ash" then
        local pull=abs(turn)*2.8+move*.3+max(0,abs(R.wind)-.41)*.37
        self.shed=min(1,self.shed+pull*dt)
        force=1+self.shed*1.76
    elseif key=="clouds" then
        force=.87+.23*R.cruise
    end
    self.progress=self.progress+elapsed*force/self.duration
    if self.progress>=1 then self:finish();return end
    self.power=strength(key,self.preview)*self.exposure
    if wash.active then wash:tick(R,s) end
    for i=1,self.used do draw(R,s,self.sprites[i],self.progress) end
end

-- Observe confirmed scenes only. Entering a preview, a loading screen or
-- combat breaks the exposure chain. One active transition, no queued replays.
function T:observe(R,s,raw)
    if self.preview then return end
    if s.demo or V.comparing or not V.db.automatic or s.key=="still" or
        V.effects.asleep or InCombatLockdown() then
        if self.active or self.history then self:reset() end
        return
    end
    local now=GetTime()
    local m=self.history
    if not m or (m.map~=s.map and not (m.flight and s.flight)) then
        self:reset()
        m={};self.history=m
    end
    m.map=s.map
    local function play(key,power,cooldown)
        if now>=(self.cool[key] or 0) and self:start(R,key,power,false) then
            self.cool[key]=now+cooldown
        end
    end
    if s.flight then
        if not m.flight then
            m={map=s.map,flight=true,cloudAt=now+range(22,39)}
            self.history=m
        end
        if now>=m.cloudAt then
            if s.sky~="sand" then play("clouds",s.sky=="clear" and .85 or 1,30) end
            m.cloudAt=now+range(43,99)*(s.sky=="clear" and 1 or .79)
        end
        return
    end
    if m.flight then m={map=s.map};self.history=m end
    if s.key=="under" and raw.dive then
        m.dive=m.dive or now
        m.rain,m.falls,m.ash,m.grit=nil,nil,nil,nil
        return
    end
    if m.dive then
        local seconds=now-m.dive
        m.dive=nil
        if raw.dive==false and seconds>=1.35 then play("wash",min(1,.58+seconds*.055),4.5) end
    end
    if s.covered and m.rain and now-m.lastRain<1.6 and now-m.rain>=1.8 then
        play("shelter",min(1,.45+m.rainPower*.4+(now-m.rain)*.015),12)
    end
    if not s.covered and s.sky=="rain" and s.intensity>0 then
        m.rain=m.rain or now
        m.lastRain,m.rainPower=now,s.intensity
    elseif s.covered or (m.lastRain and now-m.lastRain>1.5) then m.rain=nil end
    local e=V.effects
    if e.fire and not m.fire and e.growth>.03 and V.db.frost>0 then
        play("melt",min(1,.47+.7*e.growth),7)
    end
    m.fire=e.fire
    -- Named waterfalls are an approximation. Require actual movement
    -- and avoid retriggering on every brief area-name change.
    if s.waterfall and not s.covered and R.measured and R.measured>1 then
        m.falls=m.falls or now+range(1.3,3.8)
        if now>=m.falls then
            play("waterfall",min(1,.58+R.measured*.044),32)
            m.falls=now+range(43,88)
        end
    else m.falls=nil end
    if (s.key=="ash" or s.key=="cinder" or s.key=="fel" or s.key=="felgate") and not s.covered and e.mode=="ash" then
        m.ash=m.ash or now+range(4,9)
        if now>=m.ash then
            play("ash",range(.62,1),9)
            m.ash=now+range(16,39)
        end
    else m.ash=nil end
    if s.sky=="sand" and s.intensity>0 and not s.covered then
        m.grit=m.grit or now+range(1.3,3.7)
        if now>=m.grit then
            play("grit",min(1,.26+.69*s.intensity+.18*R.energy),9)
            m.grit=now+range(12,25)
        end
    else m.grit=nil end
end
end
addon.newTransitions(addon)
