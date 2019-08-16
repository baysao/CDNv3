
local runtime = ngx.shared["runtime"]
if not runtime:get("started") then
	local cjson = require("cjson")
	local utils = require("utils")
	local lfs = require("lfs")

	local pathdb = utils.defaultVal("ngx_path").."dbcacheversion/"

	for cdn in lfs.dir(pathdb) do
		if cdn ~= "." and cdn ~= ".." then
			 local dict = ngx.shared[cdn .. "_pattern"]
			 if dict and not dict:get("size") then
				local sizeArr = {}
		     	local cusDb = cjson.decode("["..utils.readFile(pathdb..cdn).."{}]")
		     	local finalDb = ""
		     	for _,a in pairs(cusDb) do
		     		if a["exp"] ~= nil then
			     		local ttl = a["exp"] - os.time()
			     		if a["key"] == "size" and (not sizeArr.val or tonumber(a["val"]) > sizeArr.val) then
			     			sizeArr = a
			     			ngx.log(ngx.ERR,"\n\n\tSIZE\t\t"..a["key"].."-"..a["val"].."-"..ttl.."\n")
			     		elseif a["key"] ~= "size" and ttl > 0 then
				     		ngx.log(ngx.ERR,"\n\n\tADD\t\t"..a["key"].."-"..a["val"].."-"..ttl.."\n")
				     		-- table.insert(finalDb,a)
				     		finalDb = finalDb .. cjson.encode(a)..","
				     		dict:set(a["key"],a["val"],ttl)
				     		-- ngx.log(ngx.ERR,"\n\n\t\tkey: "..a["key"].."\n\t\tval: "..a["val"].."\n\t\texp: "..a["exp"].."\n")
				     	else
				     		ngx.log(ngx.ERR,"\n\n\tREMOVE\t\t"..a["key"].."-"..a["val"].."-"..ttl.."\n")
				     		-- table.remove(tmpCusDb,k)
				     		-- ngx.log(ngx.ERR,"\n\n\tRMDB:\t\t"..inspect(cusDb).."\n")
			     		end
			     	end
		     	end
		     	finalDb = finalDb .. cjson.encode(sizeArr)..","
		     	dict:set("size",sizeArr.val,0)
		     	ngx.log(ngx.ERR,"\n\n\tFINAL JSON\t\t"..finalDb.."\n")
		     	utils.writeFile(pathdb..cdn,finalDb)
		     elseif not dict then
		     	ngx.log(ngx.ERR,"\n\n\tREMOVE DICT FILE\t\t"..cdn.."\n")
		     	utils.rm(pathdb..cdn)
		     else
		     	ngx.log(ngx.ERR,"\n\n\tSKIPPED\t\t"..cdn.."\n")
		     end
		 end
	end
	runtime:set("started",1,0)
else
	ngx.log(ngx.ERR,"\n\n\tCO TON TAI started\t\t\n")
end