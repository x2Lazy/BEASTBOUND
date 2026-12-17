-- Sample the sculpted surface, excluding scenery, avatars and water.
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={workspace.Terrain}
filter.IgnoreWater=true
return function(x,z,fallback)
 local hit=workspace:Raycast(Vector3.new(x,350,z),Vector3.new(0,-400,0),filter)
 return hit and hit.Position.Y or fallback
end
