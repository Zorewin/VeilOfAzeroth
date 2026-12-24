local _,V=...
-- Optional motion effects. Classic is the middle field. Only the extra pools
-- contain foreground and distant particles. They share the visible limit.
-- The dashboard's separate renderer never receives this module.
local D={}
V.Depth=D
V.defaults.depth2=false
V.defaults.depth3=false
V.defaults.depthStrafe=false
V.defaults.depthStrength=80
V.defaults.spatialMode=false
V.defaults.spatialCentre=false
V.defaults.spatialGain=25
V.defaults.spatialSource="auto"
local abs,exp,sin,cos,sqrt=math.abs,math.exp,math.sin,math.cos,math.sqrt
local min,max,floor=math.min,math.max,math.floor
local sources={auto="Auto",stick="Right stick",character="Character"}
function D.setup(db)
    -- Depth 3 saved Strafe as true even in Classic, where it had no effect.
    -- Carry over the old active selection once. All four switches can
    -- subsequently be saved together or used alone.
    if not db.independentMotion then
        if db.spatialMode==nil then db.depth2,db.depth3=false,false end
        if not (db.depth2 or db.depth3) then db.depthStrafe=false end
        db.independentMotion=true
    end
    if not sources[db.spatialSource] then db.spatialSource="auto" end
    if type(db.spatialGain)=="number" then db.spatialGain=max(0,min(100,db.spatialGain)) end
    if type(db.depthStrength)=="number" then db.depthStrength=max(1,min(100,db.depthStrength)) end
end
local near={order=1,pool={}}
local far={order=-1,pool={}}
D.near,D.far=near.pool,far.pool
local function mode()
    if V.db.depthStrength<=0 then return end
    if V.db.depth2 then return V.db.depth3 and 23 or 2 end
    if V.db.depth3 then return 3 end
end
function D.strength()
    return mode() and V.db.depthStrength or 0
end
function D.setStrength(n)
    if n==0 then
        V.db.depth2,V.db.depth3=false,false
    else
        if not mode() then V.db.depth2,V.db.depth3=true,true end
        V.db.depthStrength=n
    end
    V.refresh(true)
end
local function restoreClassic()
    V.db.spatialMode,V.db.depthStrafe=false,false
    D.setStrength(0)
end

-- Pick from the actual enabled habitat, including the ground vegetation
-- and local details. Keep fog, light trails and large screen effects out.
local eligible={}
for k in ("bracken leaf fern oak birch willow maple russet palm copper wither husk petal seed chaff needle heath samara twig straw thorn reed floe cinderleaf snow powder crystal ice shard ash char ember sand grit red quartz salt flint ore shale mica dust mote pollen sundust silt bubble spore vellum splinter tuft bone silk"):gmatch("%S+") do
    eligible[k]=true
end
local function collect(list,result)
    for _,k in ipairs(list) do
        if eligible[k] and not V.db.disabled[V.familyOf[k]] then result[#result+1]=k end
    end
end
local function refreshPalette(s)
    local prior=D.scene
    local changed=prior and (prior.key~=s.key or prior.map~=s.map or prior.region~=s.region or
        prior.covered~=s.covered or prior.base~=s.base or prior.mark~=s.mark or prior.sky~=s.sky)
    D.scene=s
    local palette={}
    if s.normal>0 then collect(s.mix,palette) end
    if s.siteCount>0 and s.site then collect(s.site,palette) end
    D.palette=palette
    for _,pool in ipairs({D.near,D.far}) do
        for _,p in ipairs(pool) do
            if p.active and not p.retire and (changed or (p.wx and s.drops==0)
                or (not p.wx and V.db.disabled[V.familyOf[p.kind]])) then
                p.exitTime=changed and (s.key=="tunnel" and .85 or V.randomRange(1.05,2.2)) or .42
                p.retire=p.exitTime
            end
        end
    end
end

-- The original particle renderer supplies shapes, tint, tumbling, wind
-- and edge fades. Distances vary within each pool and last for one life.
function D.start(p,R,s)
    local close=p.band==near
    p.distance=p.depth
    p.depth=close and .71+.29*p.distance or .04+.32*p.distance
    p.life=p.life*(close and .80 or 1.26)
end
function D.place(p,R,s)
    local close=p.band==near
    local t=R.depthGain
    local fromTop=p.fall>0
    if p.kind=="rain" then
        p.entry=true;p.y=V.randomRange(.96,1.016)
    elseif close then
        -- Start inside the field when walking into it. Otherwise a near
        -- leaf starting at the rim would be pushed straight out again.
        local side=p.x<.5 and -1 or 1
        local push=min(1,max(0,R.advance)*2.7)
        p.x=.5+side*V.randomRange(.075,.41-.17*push)
        if p.entry and push<.2 then p.y=fromTop and 1.015 or -.015
        else
            p.entry=false
            p.y=fromTop and V.randomRange(.48,.91-.22*push) or V.randomRange(.09+.2*push,.51)
        end
        if p.kind=="bracken" then p.y=V.randomRange(.14,.46);p.entry=false end
        p.approach=0
    else
        -- Distant particles move slowly. Spread births through the view
        -- so the limited lifetime doesn't confine them to the top edge.
        p.entry=false
        p.x=V.randomRange(.025,.975)
        p.y=V.randomRange(.08,.95)
        if p.kind=="bracken" or p.kind=="sand" then p.y=p.y*.56 end
        p.launch=p.launch*(1-.65*t)
    end
    p.origin=p.x
    p.startFade=R.clock
end

-- Three faint, sub-pixel-offset samples soften the silhouette on larger
-- close passes. Allocate once per near slot and never blur the main field.
function D.hideSoft(p)
    if not p.softShown then return end
    for _,tex in ipairs(p.soft) do tex:Hide() end
    p.softShown=false
end
function D.soften(p,R,x,y,alpha)
    local radius=min(1.65,(max(p.drawW,p.drawH)-32)*.023)*R.depthGain
    if radius<=.08 or not p.spin or p.glow or not p.tex.GetVertexColor then
        D.hideSoft(p);return alpha
    end
    if not p.soft then
        p.soft={}
        for i=1,3 do
            local tex=R.frame:CreateTexture(nil,"ARTWORK",nil,1)
            if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end
            if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end
            p.soft[i]=tex
        end
    end
    if p.softBirth~=p.born then
        p.softBirth=p.born
        local r,g,b=p.tex:GetVertexColor()
        for _,tex in ipairs(p.soft) do
            tex:SetTexture(p.texture);tex:SetVertexColor(r,g,b)
        end
    end
    local weight=.155*min(1,radius/.58)
    local a=1-(1-alpha)^weight
    for i,tex in ipairs(p.soft) do
        tex:SetSize(p.drawW,p.drawH)
        tex:SetRotation(p.angle)
        tex:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x+(i-2)*.866*radius,y+(i==2 and 1 or -.5)*radius)
        tex:SetAlpha(a)
        if not p.softShown then tex:Show() end
    end
    p.softShown=true
    return 1-(1-alpha)^(1-3*weight)
end

local function empty(pool,finish)
    for _,p in ipairs(pool) do
        if p.active then finish(p) end
        p.waitUntil=nil
    end
end
function D.attach(make,birth,drift,finish,hide)
    D.make,D.birth,D.drift,D.finish,D.hide=make,birth,drift,finish,hide
end
local function runPool(layer,R,s,dt,wanted,wet)
    local pool=layer.pool
    local close=layer==near
    for i=1,max(#pool,wanted) do
        local p=pool[i]
        if not p then
            p=D.make(i,pool);p.band=layer
            p.tex:SetDrawLayer("ARTWORK",layer.order)
        end
        local weather=i<=wet
        if p.active and not p.retire and (i>wanted or p.wx~=weather) then
            p.exitTime=V.randomRange(.38,.84);p.retire=p.exitTime
        end
        if not p.active and i<=wanted and (not p.waitUntil or R.clock>=p.waitUntil) then
            p.waitUntil=nil
            local key
            if not weather then key=D.palette[1+floor(V.randomRange(0,#D.palette))] end
            D.birth(p,s,weather,false,nil,nil,key)
            if p.active then D.place(p,R,s) end
        end
        if p.active then
            if D.drift(p,s,dt) then
                if R.visible>=R.capacity then D.hide(p) else R.visible=R.visible+1 end
            end
            if not p.active then
                -- Leave clear air between passes, even on Heavy in a storm.
                -- Short-lived or windblown particles still get the full pause.
                p.waitUntil=R.clock+(close and V.randomRange(8,21)/(.48+.52*R.depthGain)
                    or V.randomRange(.03,.32))
            end
        end
    end
end
function D.draw(R,s,dt,total,wet)
    if s~=D.scene then refreshPalette(s) end
    local t=R.depthGain
    local room=R.reduced and 0 or max(0,R.capacity-R.visible)
    local n=#D.palette>0 and (total-wet+min(s.siteCount,20)) or 0
    local count=n+wet
    local share=wet/max(1,count)
    local height=min(1,s.size/.55)
    local a=room>0 and count*t>=1 and 1 or 0
    local b=min(room,floor(min(count*.68,9+R.capacity*.15)*t+.5))
    if R.depthMode~=3 then
        near.size=1+t*(1.72+.24*height)
        near.drift=1+1.04*t
        near.opacity=min(1,t*3)*(.98-.13*t)
        runPool(near,R,s,dt,a,floor(a*share+.5))
    end
    if R.depthMode~=2 then
        far.size=1-.31*t
        far.drift=1-.79*t
        far.opacity=min(1,t*3)*(1-.24*t)
        b=min(b,R.capacity-R.visible)
        runPool(far,R,s,dt,b,floor(b*share+.5))
    end
end

-- Only two map samples are needed. Keep the last point in memory, never
-- in SavedVariables. Discard invalid/restricted values before doing maths.
local function finite(n)
    if issecretvalue and issecretvalue(n) then return false end
    return type(n)=="number" and abs(n)<1000000
end
local function position(map)
    if not D.width then
        local w,h=C_Map.GetMapWorldSize(map)
        if not finite(w) or not finite(h) or w<1 or h<1 then return end
        D.width,D.height=w,h
    end
    local pos=V.read(C_Map.GetPlayerMapPosition,map,"player")
    if not pos then return end
    local x,y=pos.x,pos.y
    if not finite(x) or not finite(y) or x<0 or y<0 or x>1 or y>1 or (x==0 and y==0) then return end
    return x*D.width,y*D.height
end
local function forget()
    D.x,D.y,D.at,D.nextSample,D.lastFacing=nil,nil,nil,nil,nil
    D.forward,D.side,D.goalF,D.goalS=nil,nil,nil,nil
    D.sampling=nil
end
function D.clear(R)
    forget()
    empty(D.near,D.finish);empty(D.far,D.finish)
    D.scene,D.palette,D.nextPad,D.stick,D.pan,D.held,D.lastStick=nil,nil,nil,nil,nil,nil,nil
    D.stopping=nil
    D.map,D.width,D.height,D.state=nil,nil,nil,nil
    R.depthMode,R.signedTravel,R.driftX,R.depthGain=nil,nil,nil,nil
    R.strafing,R.lateral=nil,nil
end
local function facing()
    local f=V.read(GetPlayerFacing)
    if type(f)=="number" and abs(f)<100 then return f end
end
local function sample(R,map)
    local t=R.clock
    D.nextSample=t+.09
    -- A right-stick pan uses facing for travel only, never for camera yaw.
    local heading=R.stickMode and facing() or R.facing
    if not heading then forget();D.nextSample=t+.25;return end
    local ok,x,y=pcall(position,map)
    if not ok or not x then
        forget()
        D.nextSample=t+.5
        return
    end
    local oldX,oldY,at,f=D.x,D.y,D.at,D.lastFacing
    D.x,D.y,D.at,D.lastFacing=x,y,t,heading
    if not at then D.sampling=true;return end
    D.sampling=nil
    local east,south=x-oldX,y-oldY
    local len=sqrt(east*east+south*south)
    -- Map changes, a teleport or a sharp turn aren't a long strafe.
    local turn=(heading-f+math.pi)%(2*math.pi)-math.pi
    if t-at>.30 or len>R.measured*(t-at)*2.8+.65 or abs(turn)>.85 or len<.015 then
        D.forward,D.side,D.goalF,D.goalS=nil,nil,nil,nil
        return
    end
    -- Zero faces north. Positive facing turns west. Average over the
    -- sample interval, including across the north/2-pi seam.
    local angle=f+.5*turn
    local sn,cs=sin(angle),cos(angle)
    local forward=(-east*sn-south*cs)/len
    local side=(-east*cs+south*sn)/len
    D.goalF=abs(forward)<.07 and 0 or forward
    D.goalS=abs(side)<.09 and 0 or side
end

-- A controller can orbit without changing player facing. Use just the
-- mapped look axis for that gesture, never combine two readings of a turn.
local function rightAxis(pad)
    if not pad then return end
    local sticks=pad.sticks
    if (issecretvalue and issecretvalue(sticks)) or type(sticks)~="table" then return end
    local right=sticks[2]
    if (issecretvalue and issecretvalue(right)) or type(right)~="table" then return end
    return right.x
end
local function busy()
    if V.read(IsGamePadCursorControlEnabled) or V.read(IsGamePadFreelookEnabled or IsGamePadFreeLookEnabled)==false then return true end
    local hub=RuneGripHub
    if hub and V.read(hub.GetAttribute,hub,"enabled") then
        return V.read(hub.GetAttribute,hub,"wheel") or V.read(hub.GetAttribute,hub,"layer")=="Pair"
    end
end
-- Spatial estimates camera yaw from a right stick or character facing.
-- Leave screen effects, flight streaks, feathers and cloud crossings alone.
function D.scenery(p)
    return p.kind~="slip" and p.kind~="cloud" and p.kind~="feather"
end
local function stickTurn(R,pad,dt)
    local x=pad and V.read(rightAxis,pad)
    R.tracking=type(x)=="number" and abs(x)<=1.001
    if not R.tracking then return end
    -- Wait for the stick to settle after a menu closes. Never carry the
    -- last deflection forward when a device disappears or misses a sample.
    if abs(x)<=.10 then R.stickHeld=nil;return end
    if R.stickHeld or busy() then R.stickHeld=true;return end
    if dt<=0 or dt>.15 or V.db.spatialGain==0 then return end
    local amount=min(1,(abs(x)-.10)/.90)
    -- Approximate yaw rate in radians/second. A rightward camera pan
    -- carries the scenery left. Ease in small turns near the dead zone.
    local rate=(x>0 and -1 or 1)*2*R.padSpeed*amount*(.55+.45*amount)
    return max(-.78,min(.78,rate*dt))*V.db.spatialGain*.01
end
function D.spatialLabel(self)
    if not V.db.spatialMode then return "Classic" end
    if not self.scene then return "Inactive" end
    if self.scene.group or (V.location and V.location.group) then return "Classic in instances" end
    if self.stickMode then
        if not self.tracking then return "Right stick unavailable" end
        return self.stickHeld and "Right stick paused" or "Right stick"
    end
    return self.tracking and "Character facing" or "Facing unavailable"
end
local function sampleTurn(R,s,dt)
    -- Instances and the dashboard still use the Classic renderer.
    R.spatial=V.db.spatialMode and not s.group and not (V.location and V.location.group)
    local source=V.db.spatialSource
    local pad
    if R.spatial and source~="character" then
        pad=V.read(C_GamePad and C_GamePad.GetDeviceMappedState)
        -- Once a pad is seen, Auto stays on that input for the session.
        -- A dropped reading must never turn steering back into camera yaw.
        if type(pad)=="table" then R.padSeen=true end
    end
    local stick=R.spatial and (source=="stick" or (source=="auto" and R.padSeen)) or false
    if stick~=R.stickMode then
        if stick or R.stickMode then
            R.pan,R.yaw,R.facing,R.lastFacing,R.lensAt,R.stickHeld=0,0,nil,nil,nil,nil
        end
        R.stickMode=stick
    end
    if not R.spatial then
        R.tracking,R.lastFacing,R.lensAt=nil,nil,nil
        return
    end
    if not R.lensAt or R.clock>=R.lensAt or R.aspect~=R.w/R.h then
        -- Treat cameraFov as a horizontal angle on a 16:9 reference view.
        -- The same yaw travels the same number of pixels at equal height.
        local raw=V.read(C_CVar and C_CVar.GetCVar or GetCVar,"cameraFov")
        local degrees=(type(raw)=="string" or type(raw)=="number") and tonumber(raw)
        R.fovDefault=not (degrees and degrees>=30 and degrees<=130)
        if R.fovDefault then degrees=90 end
        R.lensAt,R.aspect=R.clock+1,R.w/R.h
        R.focal=(8/9)/R.aspect/math.tan(degrees*math.pi/360)
        if stick then
            local speed=V.read(C_CVar and C_CVar.GetCVar or GetCVar,"GamePadCameraYawSpeed")
            local value=(type(speed)=="number" or type(speed)=="string") and tonumber(speed)
            R.padSpeed=value and abs(value)<=10 and value or 1.3
        end
    end
    if stick then return stickTurn(R,pad,dt) end
    local f,previous=facing(),R.lastFacing
    R.lastFacing,R.tracking=f,f~=nil
    if not f then return end
    if not previous or dt>.15 or V.db.spatialGain==0 then return end
    local delta=(f-previous+math.pi)%(2*math.pi)-math.pi
    if abs(delta)<.000001 or abs(delta)>.78 then return end
    return delta*V.db.spatialGain*.01
end
-- Rotate the last drawn ray, then carry just its displacement back into
-- the simulation. Switching back to Classic needs no reset or catch-up.
-- Most particles only need the shared sine/cosine pair for this frame.
local function rotatePool(R,pool,delta,c,sn)
    local f=R.focal
    for _,p in ipairs(pool) do
        if p.active and p.px and D.scenery(p) then
            local x,y=p.px,p.py
            local u=(x-.5)/f
            local den=c-u*sn
            local side=u*c+sn
            local margin=.06+.105*p.depth
            local nx,ny
            if den>.05 and abs(f*side)<=(.5+margin)*den then
                nx,ny=.5+f*side/den,.5+(y-.5)/den
            else
                -- A hidden strip keeps quick reversals continuous. Recycle
                -- farther passes behind the opposite edge. Stagger the
                -- strip width so the whole view never loops as one tile.
                local limit=math.atan((.5+margin)/f)
                local angle=(math.atan(u)+delta+limit)%(2*limit)-limit
                nx=.5+f*math.tan(angle)
                ny=.5+(y-.5)/math.sqrt(1+u*u)/cos(angle)
            end
            local dx,dy=nx-x,ny-y
            p.px,p.py=nx,ny
            p.x,p.y=p.x+dx,p.y+dy
            if p.through then p.origin=p.origin+dx end
            if p.eddy then
                p.eddyX,p.eddyY=p.eddyX+.87*dx,p.eddyY+dy
            end
        end
    end
end
-- Extra turn frames only move prepared textures. Keep lifetimes, effects,
-- per-particle animation and the population limits on their regular tick.
local function redraw(R,pool,smooth)
    for _,p in ipairs(pool) do
        if p.shown and p.light and p.px and D.scenery(p) then
            local x,y=p.px,p.py
            local ex,ey=min(x,1-x),min(y,1-y)
            if ex<=0 or (ey<=0 and not p.through) or y<-.12 or y>1.24 then
                p.tex:SetAlpha(0)
                if p.softShown then D.hideSoft(p) end
            else
                local edge=smooth((ex-p.padX)*p.fadeX)
                if not p.through then edge=edge*smooth((ey-p.padY)*p.fadeY) end
                p.tex:SetPoint("CENTER",R.frame,"BOTTOMLEFT",x*R.w,y*R.h)
                -- Apply the same centre mask between physics updates so
                -- crossing the centre on a fast turn doesn't flash.
                local opening=R.openCentre and 1 or R:visibility(R.scene,x,y,p.kind and p or nil,p.spatialScale or 1)
                local alpha=min(1,p.light*edge*opening,opening)
                if p.band==near then alpha=D.soften(p,R,x*R.w,y*R.h,alpha) end
                p.tex:SetAlpha(alpha)
            end
        end
    end
end

function D.turn(R,s,dt)
    local delta=sampleTurn(R,s,dt)
    if not delta then return end
    local c,sn=cos(delta),sin(delta)
    rotatePool(R,R.pool,delta,c,sn)
    rotatePool(R,R.localPool,delta,c,sn)
    rotatePool(R,R.glints,delta,c,sn)
    -- One angle per field. Near passes sweep faster and far ones lag.
    if R.depthMode then
        if R.depthMode~=3 then
            local a=delta*(1+.48*R.depthGain)
            rotatePool(R,D.near,a,cos(a),sin(a))
        end
        if R.depthMode~=2 then
            local a=delta*(1-.56*R.depthGain)
            rotatePool(R,D.far,a,cos(a),sin(a))
        end
    end
    return true
end
function D.redraw(R,smooth)
    redraw(R,R.pool,smooth)
    redraw(R,R.localPool,smooth)
    redraw(R,R.glints,smooth)
    if R.depthMode then
        if R.depthMode~=3 then redraw(R,D.near,smooth) end
        if R.depthMode~=2 then redraw(R,D.far,smooth) end
    end
end

local function camera(R,s,dt)
    if not C_GamePad or not C_GamePad.GetDeviceMappedState or s.motion<=0 then return end
    if not D.nextPad or R.clock>=D.nextPad then
        local x=V.read(rightAxis,V.read(C_GamePad.GetDeviceMappedState))
        local valid=finite(x) and abs(x)<=1.001
        D.nextPad=R.clock+(valid and .036 or .42)
        D.stick=0
        if valid and abs(x)>.12 then
            D.lastStick=R.clock
            if D.held or busy() then D.held=true
            else
                local u=(abs(x)-.12)/.88
                D.stick=(x>0 and -1 or 1)*u*(.42+.58*u)*(.29+.29*R.depthGain)
            end
        elseif valid then D.held=nil end
    end
    D.pan=(D.pan or 0)+(D.stick-(D.pan or 0))*(1-exp(-dt*17))
    if D.lastStick and R.clock-D.lastStick<.28 then
        R.driftX=D.pan*s.motion
    end
end
function D.update(R,s,dt)
    local m=mode()
    if (not m and not V.db.depthStrafe) or s.flight or s.still or s.solo then
        if R.depthMode or R.strafing then D.clear(R) end
        return
    end
    if R.depthMode~=m then
        if not m or m==3 then empty(D.near,D.finish) end
        if not m or m==2 then empty(D.far,D.finish) end
        if not m then D.scene,D.palette=nil,nil end
    end
    R.depthMode,R.signedTravel,R.driftX,R.lateral=m,nil,nil,nil
    R.strafing=V.db.depthStrafe
    R.depthGain=m and min(1,V.db.depthStrength*.01) or .80
    -- Spatial already handled this turn at display rate. Don't read the
    -- stick a second time or apply the ordinary depth pan on top of it.
    if m and not R.spatial then camera(R,s,dt)
    else D.nextPad,D.stick,D.pan,D.held,D.lastStick=nil,nil,nil,nil,nil end
    local live=V.raw
    local map=live and live.map
    if map~=D.map then
        forget()
        D.stopping=nil
        D.map,D.width,D.height=map,nil,nil
    end
    local reason
    if not V.db.depthStrafe then reason="Strafe off"
    elseif s.speedGain==0 then reason="Speed response off"
    elseif not map or map<=0 or s.group or live.kind~="none" or live.taxi or live.swim or live.dive
        or live.pvp or not C_Map or not C_Map.GetPlayerMapPosition or not C_Map.GetMapWorldSize
        or (not R.stickMode and not R.facing) or not R.measured then reason="Classic travel"
    elseif R.measured<.1 then
        if D.goalF or D.sampling then
            -- Don't turn a decelerating sidestep into an outward push.
            D.stopping=true
        end
        if D.nextSample then forget() end
        if D.stopping then R.signedTravel,R.advance=0,R.zoomFlow*s.motion end
        D.state="Standing still"
        return
    end
    D.stopping=nil
    if reason then
        D.state=reason
        if D.at or D.nextSample then forget() end
        return
    end
    if not D.nextSample or R.clock>=D.nextSample then sample(R,map) end
    if not D.goalF then
        if D.sampling then R.signedTravel,R.advance=0,R.zoomFlow*s.motion end
        D.state=D.sampling and "Sampling" or "Classic travel"
        return
    end
    local gain=1-exp(-dt*13)
    D.forward=(D.forward or 0)*(1-gain)+D.goalF*gain
    D.side=(D.side or 0)*(1-gain)+D.goalS*gain
    -- Signed radial flow applies only to travel. Keep zoom, gusts, the
    -- existing yaw filter and spawn rates independent of movement direction.
    R.signedTravel=R.travel*D.forward*(D.forward<0 and .72 or 1)
    R.advance=R.zoomFlow*s.motion+R.signedTravel
    R.lateral=min(.245,R.travel*(.32+.43*R.depthGain))*D.side
    R.driftX=(R.driftX or R.yaw*s.motion)+R.lateral
    if abs(D.goalS)>.50 then D.state=D.goalS>0 and "Strafing left" or "Strafing right"
    else D.state=D.goalF<0 and "Backpedalling" or "Forward" end
end

local function movement()
    local s=V.render.scene
    if not s or s.still or s.solo then return "Paused" end
    if s.flight then return "Flight layers" end
    if V.db.depthStrafe then return D.state~="Strafe off" and D.state or "Ready" end
end
function D.label()
    local db=V.db
    local name=db.spatialMode and "Spatial" or ""
    if db.depth2 then name=name=="" and "Near" or name.." + Near" end
    if db.depth3 then name=name=="" and "Far" or name.." + Far" end
    if db.depthStrafe then name=name=="" and "Strafe" or name.." + Strafe" end
    return name~="" and name or "Classic"
end
function D.report()
    local db=V.db
    local info=D.label()
    if db.spatialMode then info=info.."  •  Turn "..db.spatialGain.."% ("..sources[db.spatialSource]..")" end
    if mode() then info=info.."  •  Depth "..D.strength().."%" end
    if movement() then info=info.."  •  "..movement() end
    V.say(info.."  •  /veil depth classic resets motion")
end
local function spatial(on)
    V.adjust("spatialMode",on)
end
function D.spatialCommand(arg)
    local n=tonumber(arg:match("^(%d+)%%?$") or "")
    if arg=="status" then D.report();return
    elseif sources[arg] then V.db.spatialSource=arg
    elseif n and n<=100 then V.db.spatialGain=n
    elseif arg~="" and arg~="on" and arg~="off" then
        V.say("/veil spatial on, off, auto, stick, character or 0-100");return
    end
    spatial(arg~="off" and (arg~="" or not V.db.spatialMode))
    D.report()
end
function D.command(arg)
    if arg=="classic" then restoreClassic();D.report();return
    elseif arg=="off" or arg=="1" then D.setStrength(0);D.report();return
    elseif arg=="2" then V.db.depth2,V.db.depth3=true,false
    elseif arg=="3" or arg=="on" then V.db.depth2,V.db.depth3=true,true
    elseif arg=="far" then V.db.depth2,V.db.depth3=false,true
    elseif arg=="strafe on" or arg=="strafe off" then V.db.depthStrafe=arg=="strafe on"
    elseif arg:match("^strength %d+$") then
        D.setStrength(min(100,tonumber(arg:match("%d+$"))));D.report();return
    elseif arg=="" or arg=="status" then D.report();return
    else V.say("/veil depth 2, 3, far, off, classic, strength 0-100 or strafe on/off");return end
    V.refresh(true)
    D.report()
end


-- Motion expands to a second column. Source, strength and centre choices
-- stay in place when a feature is off, and can be set before it is enabled.
local box,activeMix,inputState,travelState,layerInfo,centreInfo,classic
local switches,sourceButtons={},{}
function D.build(panel,meter)
    local S=V.style
    box=CreateFrame("Frame",nil,panel)
    box:SetSize(540,674);box:SetPoint("TOPLEFT",panel,"TOPRIGHT",-555,0)
    local function section(y,h)
        return S.plate(box,0,y,540,h)
    end
    local function title(f,x,y,w,label)
        return S.text(f,x,y,w,30,label,S.gold,"GameFontNormal")
    end
    local function note(f,y,label)
        return S.text(f,18,y,505,25,label,S.dim,"GameFontHighlightSmall")
    end
    local function option(f,x,y,w,name,action,hint)
        local b=S.button(f,x,y,w,name,action,33)
        b:SetScript("OnEnter",function()V.tip=hint;V.paint()end)
        b:SetScript("OnLeave",function()V.tip=nil;V.paint()end)
        return b
    end
    local function toggle(f,x,y,w,key,label,hint)
        local b=option(f,x,y,w,label,function()V.adjust(key,not V.db[key])end,hint)
        switches[key]={button=b,label=label}
    end
    local banner=section(12,48)
    S.text(banner,15,6,193,36,"Camera & depth",S.gold,"GameFontNormalLarge")
    activeMix=S.text(banner,211,8,281,32,"",S.cream,"GameFontHighlightSmall","RIGHT")
    local close=CreateFrame("Button",nil,banner,"UIPanelCloseButton")
    close:SetPoint("RIGHT",banner,"RIGHT",-5,0)
    close:SetScript("OnClick",function()panel:Hide()end)

    local camera=section(67,152)
    title(camera,18,9,147,"Camera motion")
    inputState=S.text(camera,174,10,174,28,"",S.pale,"GameFontHighlightSmall")
    toggle(camera,355,8,168,"spatialMode","Spatial","Follow turns on all active layers. Preserves Near, Far and Strafe.")
    S.text(camera,18,47,146,30,"Turn source",S.cream,"GameFontNormal")
    local function source(key,x,w,hint)
        sourceButtons[key]=option(camera,x,46,w,sources[key],function()
            V.adjust("spatialSource",key)
        end,hint)
    end
    source("auto",174,91,"Use the right stick when detected. Otherwise follow character facing.")
    source("stick",271,123,"Only the right stick turns the view. Steering and RuneGrip menus are ignored.")
    source("character",400,123,"Follow your character's facing. Free camera drags cannot be read.")
    meter(camera,85,"spatialGain","Spatial turn","Set how far particles sweep with Spatial. Try 25%. Zero ignores turns.")
    note(camera,118,"Auto prefers the right stick. Character follows the way you face.")

    local layers=section(226,129)
    title(layers,18,10,149,"Depth layers")
    toggle(layers,174,9,175,"depth2","2  Near","One close pass at a time with a pause between passes.")
    toggle(layers,355,9,168,"depth3","3  Far","Smaller particles drift slowly behind the main field.")
    meter(layers,51,"depthStrength","Depth strength","Zero removes both layers. Raising it from zero enables both. Spatial and Strafe stay as set.")
    layerInfo=note(layers,90,"")

    local travel=section(362,116)
    title(travel,18,9,148,"Movement")
    travelState=S.text(travel,174,7,175,35,"",S.pale,"GameFontHighlightSmall")
    toggle(travel,355,8,168,"depthStrafe","Strafe","Shift particles during sidesteps and backing up, with or without extra layers.")
    meter(travel,46,"speed","Speed response","Nearby particles pass faster as you move. Zero keeps wind, turns and zoom.")
    note(travel,81,"Strafe uses your travel direction when position and facing are available.")

    local centre=section(485,123)
    title(centre,18,10,154,"Centre protection")
    toggle(centre,174,9,175,"classicCentre","Standard centre","Protect the character when Spatial is off or unavailable.")
    toggle(centre,355,9,168,"spatialCentre","Spatial centre","Protect the character during Spatial turns. Off lets particles cross freely.")
    meter(centre,50,"centre","Clear centre","Shared with Particles. Widens the clear area for protected particles and screen effects.")
    centreInfo=note(centre,87,"")

    classic=option(box,12,619,131,"Classic",restoreClassic,"Turn off the four experiments. Keep strengths and centre preferences.")
    S.text(box,156,615,368,41,"Classic switches off Spatial, both layers and Strafe. Your slider settings are kept.",S.cream,"GameFontHighlightSmall")
    box:Hide()
end

function D.paint(show)
    if not show then box:Hide();return end
    box:Show()
    local S,db,R=V.style,V.db,V.render
    S.set(activeMix,D.label())
    S.mark(classic,not mode() and not db.spatialMode and not db.depthStrafe)
    for key,item in pairs(switches) do
        S.set(item.button,item.label..(db[key] and " on" or " off"))
        S.mark(item.button,db[key])
    end
    for key,b in pairs(sourceButtons) do S.mark(b,db.spatialSource==key) end
    S.set(inputState,db.spatialMode and D.spatialLabel(R) or "Standard turns")
    S.set(travelState,(movement() or "Standard travel").."\n"..R:speedLabel())
    local paused=R.scene and (R.scene.flight or R.scene.still or R.scene.solo)
    S.set(layerInfo,mode() and paused and "Extra layers are paused here. Your selection is saved." or
        "Near adds occasional close passes. Far adds a slower background layer.")
    local spatial=db.spatialMode and R.scene and not R.scene.group and not (V.location and V.location.group)
    local protected=spatial and db.spatialCentre or not spatial and db.classicCentre
    S.set(centreInfo,(spatial and "Spatial" or "Standard").." centre is "..(protected and "protected." or "open.")..
        " Frost and other screen effects keep their own protection.")
end
