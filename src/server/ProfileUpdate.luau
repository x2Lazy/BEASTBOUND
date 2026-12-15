-- Never retry a successful nil result. It means another session owns this key.
return function(transform,delay)
 for attempt=1,3 do
  local ok,value=pcall(transform)
  if ok or attempt==3 then return ok,value end
  (delay or task.wait)(.4*2^(attempt-1)+math.random()*.15)
 end
end
