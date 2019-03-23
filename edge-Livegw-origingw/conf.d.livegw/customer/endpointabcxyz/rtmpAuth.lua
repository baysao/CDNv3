
-- ### Property Rules : generated from local: /app/sites/solacdn/sites/solacdn/cdn/nginx/live/customer/endpointabcxyz/rtmpAuth.json

-- default rule ####
-- criteria: none	
	-- liveGWAuthen behavior
	local _M = {}
	function _M.rtmpAuth()
	local sys_username = "demo"
	local sys_password = os.getenv("CDN_SYS_PASSWORD") or ""
	local trustip = {
	}
	local streamlist = {
	}
	local vcdn = require("vcdn")
	vcdn.rtmpAuth(sys_username,sys_password,trustip,streamlist)
	end
	return _M

