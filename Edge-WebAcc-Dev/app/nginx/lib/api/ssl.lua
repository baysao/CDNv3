local cjson = require("cjson")
local b64 = require("ngx.base64")
local utils = require("utils")

ngx.req.read_body()
local request_body = ngx.req.get_body_data()  
-- ngx.say(request_body)
local t = cjson.decode(request_body)
local pathssl = utils.defaultVal("ngx_path") .. "conf.d.edge/customer/" .. t.customerid .. "/ssl/" .. t.id .. "/"

if t.action ~= nil and t.action == "rm" then
	if lfs.attributes(pathssl) ~= nil then
		utils.rmdir(pathssl)
		ngx.status = 200
		ngx.header["content-type"] = "application/json"
		ngx.print('{"code": 200, "errMsg": "SSL Id: '..t.id..' removed successfully."}')
		ngx.exit(200)
	else
		ngx.status = 404
		ngx.header["content-type"] = "application/json"
		ngx.print('{"code": 404, "errMsg": "SSL Id: '..t.id..' removed failed. File not found."}')
		ngx.exit(404)
	end
elseif t.cert ~= nil then
	local res, err
	for k,v in pairs(t.cert) do
		res, err = b64.decode_base64url(v)
		if not res then
		    ngx.log(ngx.ERR, k, ' has error: ', err)
		else
			t.cert[k] = res
			-- ngx.log(ngx.ERR, t.cert[k])
		end
	end
	----------create folder customerid-----------
	local mkdstt, mkderr = utils.mkdir(pathssl)
	if mkderr == "File exists" then
		mkdstt = true
	end

	if mkdstt == true then
		-- ngx.log(ngx.ERR, t.cert.key)
		utils.writeFile(pathssl .. "priv.key", t.cert.key)
		utils.writeFile(pathssl .. "cert.pem", t.cert.cert .. "\n" .. t.cert.cachain)

		local f1=io.open(pathssl .. "priv.key","r")
		local f2=io.open(pathssl .. "cert.pem","r")
		if f1==nil or f2==nil then
			ngx.status = 400
	    	ngx.header["content-type"] = "application/json"
			ngx.print('{"code": 400, "errMsg": "SSL Id: '..t.id..' updated failed."}')
			ngx.exit(400)
		else
			f1.close()
			f1.close()
			ngx.status = 200
	    	ngx.header["content-type"] = "application/json"
			ngx.print('{"code": 200, "errMsg": "SSL Id: '..t.id..' updated successfully."}')
			ngx.exit(200)
		end
	else
		ngx.status = 401
		ngx.header["content-type"] = "application/json"
		ngx.print('{"code": 401, "errMsg": "SSL Id: '..t.id..' updated failed."}')
		ngx.exit(401)
	end
else
	ngx.status = 403
	ngx.header["content-type"] = "application/json"
	ngx.print('{"code": 403, "errMsg": "Request invalid."}')
	ngx.exit(403)
end