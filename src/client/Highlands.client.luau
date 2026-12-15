-- One live landmark mesh. Change profile and palette in place on zone transitions.
local P=game.Players.LocalPlayer
local A=require(game.ReplicatedStorage.BeastboundShared.Atlas)
local data=require(script.Parent.Observatories)
local Lighting=game:GetService("Lighting")
local Asset=game:GetService("AssetService")
local V=Vector3.new
local centers={{-68,-68},{-391,-16},{-297,-294},{433,-287},{-256,375},{517,55},{452,452}}
local climates={
 {"FFF7ED",.05,.10},{"E2FFE3",.08,.08},{"D4FBFF",.10,.19},{"E6F1FF",-.05,.14},
 {"FFE6CA",.06,.13},{"FFF0C8",.08,.11},{"FFDCD8",.035,.16},
}
local grade=Instance.new("ColorCorrectionEffect",Lighting)
grade.Name="FieldTint"
local glow=Instance.new("BloomEffect",Lighting)
glow.Name="Dayglow";glow.Size=21;glow.Threshold=1.3;glow.Intensity=0
local mesh,part
local vertices,colors={},{}
local function build()
 mesh=Asset:CreateEditableMesh()
 if not mesh then return end
 for i,q in data[1] do
  vertices[i]=mesh:AddVertex(V(q[1],data[3][1][3][math.ceil(i/20)],q[2]))
 end
 for i=1,2 do colors[i]=mesh:AddColor(Color3.fromHex(data[3][1][i]),1) end
 for _,f in data[2] do
  local id=mesh:AddTriangle(vertices[f[1]],vertices[f[2]],vertices[f[3]])
  local c=colors[f[4]]
  mesh:SetFaceColors(id,{c,c,c})
 end
 part=Asset:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 part.Name="Orrery";part.Anchored=true;part.CanQuery=false;part.CanCollide=false;part.CanTouch=false
 part.Color=Color3.new(1,1,1)
end
local ok,err=pcall(build)
if not ok then warn("Landmark mesh unavailable",err) end
local previous
while task.wait(.35) do
 local root=P.Character and P.Character:FindFirstChild("HumanoidRootPart")
 if not root then continue end
 local pos=root.Position
 local zone=A.region(pos.X,pos.Z)
 local c=climates[zone]
 glow.Intensity=P:GetAttribute("ReducedFX") and 0 or c[3]
 local x,z=table.unpack(centers[zone])
 local base=V(x,A.sample(x,z)-.7,z)
 if zone~=previous then
  previous=zone
  game:GetService("TweenService"):Create(grade,TweenInfo.new(1.6),{TintColor=Color3.fromHex(c[1]),Saturation=c[2]}):Play()
  if part then
   local profile=data[3][zone]
   for i=1,2 do mesh:SetColor(colors[i],Color3.fromHex(profile[i])) end
   for i,q in data[1] do mesh:SetPosition(vertices[i],V(q[1],profile[3][math.ceil(i/20)],q[2])) end
   part.Size=mesh:GetSize()
   part.CFrame=CFrame.new(base+mesh:GetCenter())
   part:SetAttribute("Region",zone)
  end
 end
 if part then
  part.Parent=(pos-base).Magnitude<270 and workspace or nil
  part.LocalTransparencyModifier=math.clamp((16-(pos-base).Magnitude)*.16,0,1)
 end
end
