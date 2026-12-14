local W={}
function W.build(origin,parent)
 local rng=Random.new(9123)
 local function p(name,size,pos,color,material,shape) local a=Instance.new(shape or "Part");a.Name=name;a.Size=size;a.Position=origin+pos;a.Anchored=true;a.Color=color;a.Material=material or Enum.Material.Grass;a.Parent=parent;return a end
 local grass=Color3.fromRGB(91,145,65);local stone=Color3.fromRGB(113,122,125);local wood=Color3.fromRGB(91,64,43)
 p("Verdant Kingdom",Vector3.new(1600,8,1600),Vector3.new(0,-5,0),grass)
 for _,z in ipairs({-780,780}) do p("Border ridge",Vector3.new(1600,38,40),Vector3.new(0,18,z),stone,Enum.Material.Slate) end
 for _,x in ipairs({-780,780}) do p("Border ridge",Vector3.new(40,38,1600),Vector3.new(x,18,0),stone,Enum.Material.Slate) end
 for _,axis in ipairs({true,false}) do p("Kingdom road",axis and Vector3.new(1450,.2,18) or Vector3.new(18,.2,1450),Vector3.new(0,-.9,0),Color3.fromRGB(166,143,100),Enum.Material.Ground) end
 for _,x in ipairs({-32,32}) do for _,z in ipairs({-32,32}) do
 p("Village house",Vector3.new(18,12,16),Vector3.new(x,5,z),Color3.fromRGB(208,185,142),Enum.Material.WoodPlanks)
 for _,side in ipairs({-1,1}) do local roof=p("Roof",Vector3.new(12,1.2,19),Vector3.new(x+side*5,13,z),Color3.fromRGB(111,52,39),Enum.Material.WoodPlanks);roof.CFrame*=CFrame.Angles(0,0,-side*.45) end
 p("Door",Vector3.new(4,7,.3),Vector3.new(x,2.5,z-8.1),wood,Enum.Material.Wood)
 end end
 for i=1,220 do local x,z=rng:NextNumber(-720,720),rng:NextNumber(-720,720);if math.abs(x)>24 and math.abs(z)>24 and Vector2.new(x,z).Magnitude>95 then local h=rng:NextNumber(12,24);p("Tree trunk",Vector3.new(2.5,h,2.5),Vector3.new(x,h/2-1,z),wood,Enum.Material.Wood);for j=1,3 do local crown=p("Pine canopy",Vector3.new(13-j*2,8,13-j*2),Vector3.new(x,h-6+j*4,z),Color3.fromRGB(30+j*13,80+j*13,45+j*8),Enum.Material.Grass);local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=crown;crown.CanCollide=false;crown.CanQuery=false end end end
 for i=1,24 do local x=350+(i%6)*38;local z=-450+math.floor(i/6)*40;local h=rng:NextInteger(12,40);p("Stonepeak",Vector3.new(35,h,35),Vector3.new(x,h/2-1,z),stone,Enum.Material.Slate) end
 for i=1,12 do local a=i*math.pi/6;p("Ancient arena pillar",Vector3.new(6,18,6),Vector3.new(400+math.cos(a)*55,8,400+math.sin(a)*55),stone,Enum.Material.Cobblestone) end
 p("Arena floor",Vector3.new(100,.3,100),Vector3.new(400,-.8,400),Color3.fromRGB(155,145,119),Enum.Material.Cobblestone)
 local portal=p("Frostfall portal",Vector3.new(12,17,2),Vector3.new(0,8,650),Color3.fromRGB(110,180,255),Enum.Material.Neon);portal.CanCollide=false;portal.CanQuery=false;local prompt=Instance.new("ProximityPrompt");prompt.ActionText="World locked";prompt.ObjectText="Frostfall · future world";prompt.Parent=portal
 local lighting=game:GetService("Lighting");lighting.ClockTime=14;lighting.Brightness=2;lighting.Ambient=Color3.fromRGB(100,112,125);lighting.OutdoorAmbient=Color3.fromRGB(145,150,160);local atmosphere=Instance.new("Atmosphere");atmosphere.Density=.22;atmosphere.Haze=1.1;atmosphere.Color=Color3.fromRGB(210,229,245);atmosphere.Parent=lighting
end
return W
