-- lua config for upstream multiple origin abc.com.vn
local _M = {}
function _M.run()
	ngx.var.aka_origin_scheme = 'http'
	ngx.var.aka_origin_host = 'abc.com.vn'
	ngx.var.aka_origin_host_header = 'abc.com.vn'
end
return _M
