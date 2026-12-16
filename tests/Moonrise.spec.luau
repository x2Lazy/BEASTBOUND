return function(sample,moves,bestiary)
 local model=Instance.new("Model")
 local samples,dives=0,0
 local r={scale=1,cf=CFrame.Angles(0,1.05,0)}
 local aim=Vector3.new(18,0,-7)
 local function check(p)
  if not p then return end
  samples+=1
  for _,v in {p.neck,p.jaw,p.wing,p.tuck,p.sway,p.bank,p.slide,p.root:GetComponents()} do
   assert(math.abs(v)<100,"invalid pose")
  end
 end
 for _,d in bestiary.list do
  model.Name=d.name
  local k=moves[d.name]
  for frame=0,108 do
   local t=frame/60
   check(sample(r,model,t,k.wind,k.kind,0,nil,3,aim))
   check(sample(r,model,0,0,nil,t,"Dodge",3))
   check(sample(r,model,0,0,nil,0,nil,t))
  end
  assert(not sample(r,model,2,k.wind,k.kind,1,"Dodge",3,aim))
  if k.kind=="Dive" then
   local p=sample(r,model,k.wind,k.wind,k.kind,0,nil,3,aim)
   local v=r.cf:VectorToWorldSpace(p.root.Position-Vector3.new(0,0,-p.slide))
   assert((v*Vector3.new(1,0,1)).Unit:Dot(aim.Unit)>.999)
   dives+=1
  end
 end
 model:Destroy()
 return {species=#bestiary.list,samples=samples,dives=dives}
end
