
-- ### Property Rules : generated from local: /app/sites/solacdn/sites/solacdn/cdn/nginx/origin/customer/abcxyz/origin_conf/originid2.json

-- default rule ####
-- criteria: none	
	-- originUpstream behavior
	-- lua config for upstream multiple origin originid2
	local _M = {}
	function _M.run()
	ngx.var.aka_origin_scheme = 'http'
	ngx.var.aka_origin_host = 'originid2'
	ngx.var.aka_origin_host_header = 'mp4.solabit.com'
	end
	return _M

