----- on_publish RTMP GW Phase
-- parse url param to table
function parseurl(s)
	local ans = {}
	for k,v in string.gmatch(s,'([^&=?]-)=([^&=?]+)' ) do
	ans[ k ] = v
	end
	return ans
end

-- read body data in POST Method
ngx.req.read_body()
local tempdata = ngx.req.get_body_data()
local json = require("cjson")
local body_json = json.decode(tempdata)

-- full rtmp URL request
ngx.ctx.tcurl = body_json["tcUrl"]

-- Client IP push RTMP
ngx.ctx.clientip = body_json["ip"]

-- stream name without @<string>
ngx.ctx.streamname = string.gsub(body_json["stream"],"@.*","")

-- rtmp param parser
local t= parseurl(body_json["param"])

-- username, password
ngx.ctx.username = t["u"]
ngx.ctx.password = t["p"]

-- call Lua module of customerID (is RTMP app)
local checkAuth = require(body_json["app"]..".rtmpAuth")
checkAuth.rtmpAuth()