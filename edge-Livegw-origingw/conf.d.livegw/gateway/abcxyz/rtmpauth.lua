local _M = {}
function _M.rtmpAuth()
	local sys_username = "abc"
	local sys_password = os.getenv("CDN_SYS_PASSWORD") or ""

	local trustip = {
	["127.0.0.1"]=true,
	["1.1.1.1"]=true,
	["2.2.2.2"]=true
	}

	local streamlist = {
	["a"]=true,
	["c"]=true,
	["d"]=true
	}

	local vcdn = require("vcdn")
	vcdn.rtmpAuth(sys_username,sys_password,trustip,streamlist)
end
return _M
