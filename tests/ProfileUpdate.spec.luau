return function(update)
 local tries=0
 local function waitStub() end
 local ok,value=update(function() tries+=1;if tries<3 then error("transient") end;return 45 end,waitStub)
 assert(ok and tries==3 and value==45)
 tries=0
 ok,value=update(function() tries+=1;return nil end,waitStub)
 assert(ok and value==nil and tries==1)
 tries=0
 ok=update(function() tries+=1;error("unavailable") end,waitStub)
 assert(not ok and tries==3)
 return "profile checks passed"
end
