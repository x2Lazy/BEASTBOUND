-- The vector paths use a 24-unit grid shared with the Figma components.
local paths={Journal={{3,4,11,6,13,6,21,4,21,18,13,20,11,20,3,18,3,4},{12,6,12,20}},
Map={{2,5,9,3,15,6,22,4,22,19,15,21,9,18,2,20,2,5},{9,3,9,18},{15,6,15,21}},
Pack={{5,8,8,5,16,5,19,8,20,21,4,21,5,8},{9,5,9,2,15,2,15,5},{8,17,8,13,16,13,16,17}},
Heart={{12,21,2,11,2,6,6,3,10,4,12,7,14,4,18,3,22,6,22,11,12,21}},
Bolt={{14,2,4,14,11,14,9,22,20,9,13,9,14,2}},
Leaf={{4,17,4,11,10,5,21,3,19,14,13,20,7,20,4,17},{2,22,15,9}},
Ice={{12,2,12,22},{3,7,21,17},{3,17,21,7},{9,4,12,7,15,4},{9,20,12,17,15,20}},
Rush={{2,7,12,7,8,3,16,3,22,12,16,21,8,21,12,17,2,17},{5,12,16,12}},
Crown={{2,6,7,11,12,3,17,11,22,6,19,18,5,18,2,6},{6,21,18,21}},
Crest={{2,2,9,7,12,5,15,7,22,2,20,15,12,22,4,15,2,2},{6,11,10,13},{18,11,14,13},{10,17,14,17,12,19,10,17}}}
local atlas
local cells={}
local A={}
local function raster()
 local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(240,96)})
 if not img then return end
 local white=Color3.new(1,1,1)
 local ix=0
 for name,lines in paths do
  local offset=Vector2.new(ix%5,math.floor(ix/5))*48
  cells[name]=offset
  ix+=1
  for _,l in lines do
  for i=1,#l-2,2 do
   local a,b=Vector2.new(l[i],l[i+1])*2,Vector2.new(l[i+2],l[i+3])*2
   for j=0,math.ceil((a-b).Magnitude) do
    img:DrawCircle(offset+a:Lerp(b,j/math.ceil((a-b).Magnitude)),2,white,0,Enum.ImageCombineType.Overwrite)
   end
  end
 end
 end
 return img
end
function A.add(p,k,pos,size)
 if not paths[k] then return end
 if atlas==nil then
  local ok,img=pcall(raster)
  atlas=ok and img or false
 end
 if not atlas then return end
 local a=Instance.new("ImageLabel")
 a.Name="Glyph_"..k
 a.ImageContent=Content.fromObject(atlas)
 a.ImageRectOffset=cells[k];a.ImageRectSize=Vector2.new(48,48)
 a.BackgroundTransparency=1
 a.ImageColor3=Color3.fromHex("FFD178")
 a.ScaleType=Enum.ScaleType.Fit
 a.Position=pos
 a.Size=size
 a.Parent=p
 return a
end
return A
