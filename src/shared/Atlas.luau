-- World coordinates in studs. The atlas, regional audio and terrain share this data.
local A={}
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
function A.region(x,z)
 if x*x+z*z<110^2 then return 1 end
 if x>180 then return z< -135 and 4 or z>220 and 7 or 6 end
 if z< -146 then return 3 end
 if z>180 then return 5 end
 return 2
end
function A.river(z) return 226+38*math.sin(z*.011)+18*math.sin(z*.023) end
local function smooth(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function distance(x,z,a,b) return math.sqrt((x-a)^2+(z-b)^2) end
function A.brook(x)
 return -365+40*math.sin((x+137)*.013)+18*math.sin((x+137)*.025)
end
function A.sample(x,z)
 local r=math.sqrt(x*x+z*z)
 if r<155 then return 0,100,math.min(math.abs(x),math.abs(z))<9 end
 local river=math.abs(x-A.river(z))-17
 local lake=distance(x,z,-137,-375)-89
 local pool=distance(x,z,254,209)-79
 local stream=x< -135 and math.abs(z-A.brook(x))-10 or math.huge
 local water=math.min(river,lake,pool,stream)
 local path=math.min(math.abs(z),math.abs(x))
 for _,cross in A.bridges do
  if x>0 and x<520 then path=math.min(path,math.abs(z-cross)) end
 end
 if z<0 then path=math.min(path,math.abs(x+600)) end
 local h=13+math.noise(x/144,z/144,.65)*32+math.noise(x/55,z/55,.8)*7
 local peak=smooth((x-220)/270)*smooth((-z-130)/235)
 h+=peak*(70+math.noise(x/96,z/96,.28)*82+math.noise(x/32,z/32,.6)*11)
 h+=smooth((math.max(math.abs(x),math.abs(z))-664)/110)*78
 h=math.max(1,h)*smooth((r-155)/95)*smooth((path-9)/65)
 for i,zone in ipairs(A.zones) do
  if i~=1 then
   local radius=i==7 and 69 or 27
   local d=distance(x,z,zone.x,zone.z)
   h*=smooth((d-radius)/50)
  end
 end
 for _,camp in ipairs(A.camps) do
  h*=smooth((distance(x,z,camp.x,camp.z)-38)/38)
 end
 for _,c in ipairs(A.caves) do
  local d=distance(x,z,c[1],c[2])
  h=h*smooth((d-48)/45)+39*(1-smooth((d-20)/26))
 end
 if water<32 then h=h*smooth(water/32)-15*smooth((6-water)/17) end
 return h,water,path<7
end
return A
