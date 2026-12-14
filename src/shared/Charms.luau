return function(parent,id,scale,origin,parts)
 if not id or id=="None" then return end
 local function gem(x,y,z,w,h,d,c,a)
  local p=Instance.new("Part")
  p.Name="Charm";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
  p.Size=Vector3.new(w,h,d)*scale;p.Color=Color3.fromHex(c);p.Material=Enum.Material.SmoothPlastic
  p.CFrame=origin*CFrame.new(x*scale,y*scale,z*scale)*CFrame.Angles(0,0,a or 0)
  if parts then parts[p]={cf=p.CFrame,group="body"} end
  p.Parent=parent
 end
 if id=="Bell" then
  gem(0,1.26,0,.54,.74,.48,"FF704F",.7)
  for j=1,5 do gem(0,1-j*.39,0,1.05+j*.28,.47,1.15+j*.14,j==4 and "D67A27" or "FFD652") end
  gem(0,-1.3,0,.7,.55,.75,"A3511D");gem(-.54,.14,-.84,.32,.75,.19,"FFF9BF")
 elseif id=="Sun" then
  for j=1,8 do local a=j*math.pi/4;gem(math.sin(a)*1.3,math.cos(a)*1.3,0,.58,.82,.56,"FFE154",-a) end
  gem(0,0,0,1.99,1.99,.84,"FF8F32",.785);gem(0,0,.5,1.41,1.41,.3,"FFEE62",.785)
 else
  for j=-2,2 do gem(j*.56,0,0,.75,2.04-.52*math.abs(j),.6,j%2==0 and "85FCFF" or "AC7CFF",.785) end
  gem(0,0,.35,1.41,1.41,.45,"5860EB",.785);gem(0,0,.68,.83,.83,.18,"FBFDFF",.785)
 end
end
