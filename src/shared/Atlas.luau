-- World coordinates in studs. The atlas, regional audio and terrain share this data.
local A={width=3200,depth=4000}
local Kingdom=require(script.Parent:WaitForChild("Kingdom"))
A.archives=Kingdom.sites
-- Music by APM, ambient field recordings by Pro Sound Effects (Roblox Creator Store).
A.zones={
 {name="Oakheart Village",short="Oakheart",x=0,z=0,level="Sanctuary",music=1839906422,amb=9112835056,color=0xA89556},
 {name="Timberwood Forest",short="Timberwood",x=-362,z=12,level="1 – 10",music=1840201434,amb=9116971178,color=0x396F52},
 {name="Whispering Grove",short="Whispering",x=-325,z=-324,level="10 – 20",music=1837211641,amb=9119647207,color=0x32847F},
 {name="Stonepeak Mountains",short="Stonepeak",x=406,z=-314,level="15 – 30",music=1839900676,amb=9112832288,color=0x889AA6},
 {name="Ancient Ruins",short="Ruins",x=-284,z=347,level="20 – 35",music=1840493444,amb=9112781689,color=0x917158},
 {name="The Wildlands",short="Wildlands",x=490,z=28,level="30 – 45",music=1845205138,amb=9112777914,color=0x97763C},
 {name="Battleground",short="Arena",x=400,z=400,level="Arena",music=1837301451,amb=9119562843,color=0x985857},
}
A.landmarks={"Oakheart Mill","Briar Lookout","Moon Gate","Frost Needles","Sun Court","Ochre Arch","Ember Gate"}
A.offsets={{44,86},{-34,-41},{-16,52},{62,22},{-53,10},{35,-47},{-80,9}}
A.camps={
 {name="Lantern Green",x=-39,z=88,tint="E3A154",family="Hare",hunter="Wolf"},
 {name="Briar Rest",x=-312,z=74,tint="9FC65A",family="Stag",hunter="Lynx"},
 {name="Mothlight",x=-395,z=-254,tint="68E2C5",family="Fawn",hunter="Glimmerdrake"},
 {name="Cloudbreak",x=360,z=-248,tint="92CCFA",family="Ibex",hunter="Puma"},
 {name="Ochre Well",x=-223,z=294,tint="F59F62",family="Gecko",hunter="Caiman"},
 {name="Ambergrass",x=438,z=94,tint="F5CB57",family="Gazelle",hunter="Hyena"},
 {name="Cinder Watch",x=500,z=405,tint="DD738A",family="RedPanda",hunter="Direhound"},
}
A.bridges={-300,0,400}
A.caves={{-494,-202},{532,-440},{-433,438}}
local W=require(script.Parent.Watershed)
A.roads=W.roads
A.routes=table.clone(A.zones)
for i,name in ipairs({"Rimeglass","Tidefall","Wisteria","Honeywash","Ashmere","Duskfen","Floecrest","Opaline","Rainwell","Sunshoal","Emberrift","Starfall"}) do
 local side=i<=6 and -1 or 1
 local level=8+math.abs((i-1)%6-2)*5+(side==1 and 10 or 0)
 local x,z=table.unpack(W.lakes[i])
 A.routes[i+7]={name=name.." Lake",short=name,x=x-230*side,z=z,lakeX=x,min=level,level=level.." – "..(level+9)}
end
function A.region(x,z)
 if x*x+z*z<110^2 then return 1 end
 if x>180 then return z< -135 and 4 or z>220 and 7 or 6 end
 if z< -146 then return 3 end
 if z>180 then return 5 end
 return 2
end
function A.river(z) return 226+38*math.sin(z*.011)+18*math.sin(z*.023) end
local function distance(x,z,a,b) return math.sqrt((x-a)^2+(z-b)^2) end
function A.brook(x)
 return -365+40*math.sin((x+137)*.013)+18*math.sin((x+137)*.025)
end
-- A center-distance gap over one cell diagonal cannot reverse anywhere
-- inside that cell. Preserve catalog order for equidistant basins.
local nearby={}
for i=-13,12 do
 local column={}
 nearby[i]=column
 for j=-16,15 do
  local x,z=i*128+64,j*128+64
  local closest=math.huge
  for _,v in W.lakes do closest=math.min(closest,distance(x,z,v[1],v[2])) end
  local items={}
  for _,v in W.lakes do
   if distance(x,z,v[1],v[2])<=closest+182 then table.insert(items,v) end
  end
  column[j]=items
 end
end
function A.sample(x,z)
 local r=math.sqrt(x*x+z*z)
 if r<155 then return 0,100,math.min(math.abs(x),math.abs(z))<9 end
 local river=math.abs(x-A.river(z))-17
 local lake=distance(x,z,-137,-375)-89
 local pool=distance(x,z,254,209)-79
 local stream=x> -778 and x< -135 and math.abs(z-A.brook(x))-10 or math.huge
 local dx,dz,best=0,0,math.huge
 local column=nearby[math.floor(x/128)]
 local lakes=column and column[math.floor(z/128)] or W.lakes
 for _,v in lakes do
  local d=(x-v[1])^2+(z-v[2])^2
  if d<best then best=d;dx=math.abs(x)-math.abs(v[1]);dz=z-v[2] end
 end
 local t=math.clamp((dx+96)/180,0,1)
 local basin=math.sqrt(dx*dx+dz*dz)-132-t*t*(3-2*t)*(38+29*math.sin(z/65+x/94)+25*math.cos(x/58-z/41)+11*math.sin(x/19+z/31))
 local water=math.min(river,lake,pool,stream,basin)
 local path=math.min(math.abs(x)<1090 and math.abs(z) or math.huge,math.abs(z)<840 and math.abs(x) or math.huge)
 for _,cross in A.bridges do
  if x>0 and x<520 then path=math.min(path,math.abs(z-cross)) end
 end
 if z<0 and z> -840 then path=math.min(path,math.abs(x+600)) end
 local road=W.roads[x>0 and 1 or -1]
 local u=math.clamp(z/8+251,1,500.999)
 local j=math.floor(u)
 path=math.min(path,math.abs(math.abs(x)-road[j]-(u-j)*(road[j+1]-road[j])))
 if dx> -250 and dx< -120 then path=math.min(path,math.abs(dz)) end
 return Kingdom.height(x,z),water,path<7
end
return A
