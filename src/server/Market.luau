-- Archive contracts and trade share the player's session-locked save.
local shared=game.ReplicatedStorage.BeastboundShared
local K=require(shared.Kingdom)
local A=require(shared.Atlas)
local Market={}
local stalls={}
local function eligible(p,s,part)
 local char=p.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local h=char and char:FindFirstChildOfClass("Humanoid")
 return s and s.ready and not s.bond and not s.duel and root and h and h.Health>0
  and part:IsDescendantOf(workspace) and (root.Position-part.Position).Magnitude<=13
end
local function prompt(part,title,action,callback)
 local gui=Instance.new("ProximityPrompt")
 gui.ObjectText=title;gui.ActionText=action;gui.KeyboardKeyCode=Enum.KeyCode.R
 gui.RequiresLineOfSight=false;gui.MaxActivationDistance=11;gui.HoldDuration=.28
 gui.Triggered:Connect(callback);gui.Parent=part
end
function Market.mount(parent,states,remote,sync)
 for _,stall in ipairs(parent:GetDescendants()) do
  if stall.Name~="Produce stall" or not stall:IsA("BasePart") then continue end
  table.insert(stalls,stall)
  prompt(stall,"Oakheart Exchange","Browse goods",function(p)
   local s=states[p]
   if eligible(p,s,stall) then sync(p,s);remote:FireClient(p,"Market","Trade crowns for companion supplies.") end
  end)
 end
 local details=Instance.new("Folder")
 details.Name="Oakheart and waystones"
 for _,v in ipairs(K.details[2]) do
  local p=Instance.new("Part")
  p.Name=v[1];p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
  p.Size=Vector3.new(v[6],v[7],v[8])
  p.CFrame=CFrame.new(v[3],v[4],v[5])*CFrame.Angles(math.rad(v[9]),math.rad(v[10]),math.rad(v[11]))
  p.Material=v[2]==7 and Enum.Material.Neon or v[2]==3 and Enum.Material.Metal or v[2]>=8 and Enum.Material.Slate or Enum.Material.Wood
  p.Color=Color3.fromHex(K.details[1][v[2]+1])
  p.CastShadow=p.Size.Magnitude>5;p.Parent=details
 end
 details.Parent=parent
 for id,site in ipairs(K.sites) do
  local gate=Instance.new("Model")
  gate.Name=A.camps[id].name.." Archive"
  local target
  for _,v in ipairs(site[4]) do
   local part=Instance.new("Part")
   part.Anchored=true;part.Name=v[1]
   part.Color=Color3.fromHex(site[3][v[2]+1])
   part.Size=Vector3.new(v[6],v[7],v[8])
   part.CFrame=CFrame.new(site[1]+v[3],v[4],site[2]+v[5])*CFrame.Angles(math.rad(v[9]),math.rad(v[10]),math.rad(v[11]))
   part.Material=v[2]==7 and Enum.Material.Neon or v[2]>=8 and Enum.Material.Slate or v[2]==3 and Enum.Material.Metal or Enum.Material.Wood
   part.CanCollide=v[1]=="Post" or v[1]=="Plinth"
   part.CanTouch=false;part.CanQuery=part.CanCollide;part.CastShadow=part.Size.Magnitude>4
   if v[1]=="Threshold" then target=part end
   part.Parent=gate
  end
  gate.Parent=parent
  prompt(target,A.camps[id].name.."  /  Ranger contract","Stamp passport",function(p)
   local s=states[p]
   if not eligible(p,s,target) then return end
   local d=s.data;d.seals=d.seals or {}
   local key=tostring(id)
   if d.seals[key] then sync(p,s,"Passport already stamped here");return end
   d.seals[key]=true
   local count=0
   for _ in pairs(d.seals) do count+=1 end
   local reward=count==#K.sites and 100 or 25
   d.crowns=(d.crowns or 0)+reward
   sync(p,s,("Ranger contract   •   %d / 7 seals   •   +%d crowns"):format(count,reward))
  end)
 end
end
function Market.buy(p,s,item,maxhp,sync,remote)
 if item~="Manual" and item~="Feast" then return end
 local function reply(msg) remote:FireClient(p,"Market",msg) end
 local near=false
 for _,stall in ipairs(stalls) do if eligible(p,s,stall) then near=true;break end end
 if not near then reply("Return to an Oakheart stall to trade.");return end
 local d=s.data;local g=d.creatures[d.active]
 if not g then reply("Bond a companion first.");return end
 if (s.tradeAt or 0)>os.clock() then return end
 s.tradeAt=os.clock()+.75
 local cost=item=="Manual" and 60 or 12
 if (d.crowns or 0)<cost then reply("Earn more crowns from gates, battles or quests.");return end
 if item=="Feast" then
  local r=s.r
  if not r or r.hp<=0 or (r.combatUntil or 0)>workspace:GetServerTimeNow() then reply("Summon your companion outside combat.");return end
  if r.hp>=maxhp(g) and r.energy>=100 then reply("Already rested. No crowns spent.");return end
  r.hp=maxhp(g);r.energy=100
 else
  g.points+=1
 end
 d.crowns-=cost
 sync(p,s)
 reply(item=="Manual" and g.species.." gained one skill point." or g.species.." is fully rested.")
end
return Market
