
-- ### Property Rules : generated from local: /app/sites/solacdn/sites/solacdn/cdn/nginx/origin/customer/abcxyz/origin_conf/livegwid1.json

-- default rule ####
-- criteria: none	
	-- originUpstream behavior
	-- lua config for upstream multiple origin livegwid1
	local _M = {}
	function _M.run()
	ngx.var.aka_origin_scheme = 'http'
	ngx.var.aka_origin_host = 'livegwid1'
	ngx.var.aka_origin_host_header = 'livegw.solacdn.com'
	end
	return _M

