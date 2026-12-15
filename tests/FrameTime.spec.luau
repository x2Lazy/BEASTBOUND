-- In Studio Edit mode, pass the required baseline and candidate Atlas modules.
return function(before,after)
 local n=0
 for x=-1598,1598,4 do
  for z=-1998,1998,4 do
   local h,w,p=before.sample(x,z)
   local k,v,t=after.sample(x,z)
   assert(h==k and w==v and t==p,("Mismatch at %d, %d"):format(x,z))
   n+=1
  end
  if n%40000==0 then task.wait() end
 end
 assert(n==800000)
 return n
end
