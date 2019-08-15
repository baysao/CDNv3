local cjson = require("cjson")
local utils = require("utils")
local genInit = require("api._init_")
ngx.req.read_body()
local request_body = ngx.req.get_body_data()  
local data = cjson.decode(request_body)
if (ngx.var.request_method == "POST") then
	genInit.run(data)
	ngx.status = 200
	ngx.header["content-type"] = "application/json"
	ngx.print('{"code": 200, "errMsg": "Change CDN: '..data["cdnDomain"]..' successfully."}')
	ngx.exit(200)
elseif (ngx.var.request_method == "DELETE") then
	local confPathEdge = utils.defaultVal("generatedPath").."conf.d.edge/customer/"..data["customerId"].."/"..data["cdnDomain"].."/"
	local confPathOrigin = utils.defaultVal("generatedPath").."conf.d.origingw/customer/"..data["customerId"].."/origin-"..data["cdnDomain"].."/"
	if lfs.attributes(confPathEdge) ~= nil then
		utils.rmdir(confPathEdge)
	end
	if lfs.attributes(confPathOrigin) ~= nil then
		utils.rmdir(confPathOrigin)
	end
	ngx.status = 200
	ngx.header["content-type"] = "application/json"
	ngx.print('{"code": 200, "errMsg": "Delete CDN: '..data["cdnDomain"]..' successfully."}')
	ngx.exit(200)
end

