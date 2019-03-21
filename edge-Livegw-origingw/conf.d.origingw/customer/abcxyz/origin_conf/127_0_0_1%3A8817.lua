-- lua config for upstream multiple origin abc.com.vn
local _M = {}
function _M.run()
	ngx.var.aka_origin_scheme = 'http'
	ngx.var.aka_origin_host = '127.0.0.1:8817'
	ngx.var.aka_origin_host_header = 'example.org'
end
return _M
