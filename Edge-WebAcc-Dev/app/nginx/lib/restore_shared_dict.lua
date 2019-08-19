
local runtime = ngx.shared["runtime"]
if not runtime:get("started") then
	local cjson = require("cjson")
	local utils = require("utils")
	local lfs = require("lfs")

	local pathdb = utils.defaultVal("ngx_path").."dbcacheversion/"
	utils.mkdir(pathdb)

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
			     		elseif a["key"] ~= "size" and ttl > 0 then
				     		finalDb = finalDb .. cjson.encode(a)..","
				     		dict:set(a["key"],a["val"],ttl)
			     		end
			     	end
		     	end
		     	finalDb = finalDb .. cjson.encode(sizeArr)..","
		     	dict:set("size",sizeArr.val,0)
		     	utils.writeFile(pathdb..cdn,finalDb)
		     elseif not dict then
		     	utils.rm(pathdb..cdn)
		     end
		 end
	end
	runtime:set("started",1,0)
end