-- One reusable mesh per silhouette. All geometry here is local scenery.
local service=game:GetService("AssetService")
local V,H=Vector3.new,Color3.fromHex
local F={}
local function build(name,draw)
 local m=service:CreateEditableMesh()
 if not m then return end
 local rng=Random.new(411)
 local ids={}
 local function face(a,b,c,h)
  local f=m:AddTriangle(a,b,c)
  local col=ids[h]
  if not col then col=m:AddColor(H(h),1);ids[h]=col end
  m:SetFaceColors(f,{col,col,col})
  local normal=m:AddNormal()
  m:SetFaceNormals(f,{normal,normal,normal})
 end
 local function shape(p,s,n,profile,palette,rough,tilt,striped)
  local prev
  for j,k in ipairs(profile) do
   local ring={}
   for i=1,n do
    local angle=2*math.pi*(i/n+(k[3] or 0))
    local r=k[2]*(1+rough*rng:NextNumber(-1,1))
    local q=V(math.cos(angle)*r+(k[4] or 0),k[1],math.sin(angle)*r)*s
    ring[i]=m:AddVertex(p+(tilt and tilt:VectorToWorldSpace(q) or q))
   end
   if prev then
    for i=1,n do
     local ii=i%n+1
     local function color()
      return striped and palette[(i-1)%#palette+1] or palette[rng:NextInteger(1,#palette)]
     end
     face(prev[i],ring[i],prev[ii],color())
     face(prev[ii],ring[i],ring[ii],color())
    end
   end
   prev=ring
  end
 end
 local function rock(p,s,palette,tilt)
  shape(p,s,7,{{-.98,.01},{-.48,.86,.04},{.26,1,0},{.78,.64,.06},{1,.01}},palette,.18,tilt)
 end
 local function log(a,b,width,colors)
  local v=b-a
  shape(a,V(width,v.Magnitude,width),6,{{0,1},{1,.68},{1.01,.01}},colors,.06,CFrame.lookAt(Vector3.zero,v)*CFrame.Angles(-math.pi/2,0,0))
 end
 draw(shape,rock,log)
 local size=m:GetSize()
 local origin=m:GetCenter()
 local part=service:CreateMeshPartAsync(Content.fromObject(m),{CollisionFidelity=Enum.CollisionFidelity.Box})
 part.Name=name;part.Color=Color3.new(1,1,1);part.Material=Enum.Material.SmoothPlastic
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
 return {source=part,mesh=m,size=size,origin=origin}
end
function F.make(name,draw)
 local ok,t=pcall(build,name,draw)
 if not ok then warn("Scenery fallback",name,t);return end
 return t
end
function F.place(t,folder,pos,scale,yaw)
 if not t then return end
 local p=t.source:Clone()
 p.Size=t.size*scale
 p.CFrame=CFrame.new(pos)*CFrame.Angles(0,yaw or 0,0)*CFrame.new(t.origin*scale)
 p.Parent=folder;return p
end
local bark={"542F2B","734332","855139"}
local leaves={"18573E","298248","51A440","73BA45"}
local sun={"B5BF44","729D37","97B13E","5B8537"}
function F.oak(dry)
 return F.make(dry and "Acacia" or "Canopy",function(shape,rock,log)
  local palette=dry and sun or leaves
  log(V(0,0,0),V(.4,6,0),.93,bark)
  for i=1,5 do
   local a=i*2.4
   local v=V(math.cos(a),0,math.sin(a))
   local tip=v*(dry and 3 or 3.7)+V(0,5+i*1.23,0)
   log(V(0,2+i*.44,0),tip,.54,bark)
   rock(tip,dry and V(1.9,3.2,1.8) or V(4.8,3.7,4.6),palette)
   if not dry then rock(tip+v*2.9+V(0,-.9,0),V(2.7,2.45,3),leaves) end
  end
  rock(V(0,12,0),dry and V(2.4,3.8,2.3) or V(5.4,4.5,5.4),palette)
 end)
end
function F.garden(dry)
 return F.make(dry and "Yucca" or "Toadstools",function(shape,rock,log)
  local stones=dry and {"AB6635","C78845","92542F"} or {"536071","405665","69727D"}
  rock(V(-1,.55,-1),V(1.75,1.32,1.6),stones)
  rock(V(1,.26,-1),V(1.26,.86,.97),stones)
  for j=1,3 do
   local center=V(math.cos(j*1.7)*2,0,math.sin(j*1.7)*2)
   for i=1,5 do
    local a=i*2.4+j
    shape(center,V(.36,1.2+(i%3)*.44,.16),4,{{0,.1},{.48,1},{1,.015}},dry and sun or leaves,.04,CFrame.Angles(0,a,0)*CFrame.Angles(.64+i%4*.22,0,0))
   end
  end
  if dry then return end
  for j=1,3 do
   local o=V(j*.9-1.6,.12,j%2+.4)
   local h=({2.1,1.36,.81})[j]
   log(o,o+V(0,h,0),.21*h,{"FFE3AE","FFF2D0"})
   local top=o+V(0,h,0)
   shape(top,V(h,h,h),10,{{-.12,.01},{0,.68},{.27,.56},{.46,.31},{.51,.01}},{"F44936","CC2034","E42B28"},.035)
   for k=1,7 do
    local a=k*2*math.pi/7
    shape(top+V(math.sin(a)*.51,.3,math.cos(a)*.51)*h,Vector3.one*.092*h,4,{{-.82,.02},{0,1},{.82,.02}},{"FFFBDD"},0)
   end
   shape(top+V(0,.51,0)*h,V(.14,.04,.14)*h,4,{{-.82,.02},{0,1},{.82,.02}},{"FFFBDD"},0)
  end
 end)
end
function F.balloon(color)
 return F.make("Sky ferry",function(shape,rock,log)
  shape(V(0,7,0),V(9,1,9),20,{{0,.001},{0,.27},{4,.59},{10,.96},{14,1},{18,.84},{21,.49},{22,.001}},{"FFF5CA",color},0,nil,true)
  for j=0,3 do
   local a=j*math.pi*.5+.785
   local off=V(math.cos(a),0,math.sin(a))
   log(off*2,off*2.45+V(0,7.4,0),.1,bark)
  end
  shape(Vector3.zero,V(2.5,1,2.5),8,{{0,.01},{0,.76},{2,1},{2.4,.99},{2.4,.01}},{"BA703B","8E492F"},.015)
  log(V(0,5,0),V(0,7.2,0),.91,{"FFA428","FFDD62"})
 end)
end
function F.ridge(dry)
 return F.make(dry and "Amber spires" or "Highlands",function(shape,rock)
  local colors=dry and {"BC7036","D4823C","E89F50","C57F3D","EEAA57"} or {"465B6D","4E6671","617084","647D83"}
  for i=1,5 do
   local h=({.4,.7,1,.6,.33})[i]
   local at=V((i-3)*.44,-.12,i%2*.17)
   shape(at,V(.62,h+.12,.58),9,{{0,1.32},{.24,.91,.03},{.57,.65,0,.08},{.85,.34,.04,.14},{1,.01,0,.18}},colors,.24)
   if not dry then rock(at+V(.07,.74*h,.28),V(.35,.11,.23),leaves) end
  end
 end)
end
return F
