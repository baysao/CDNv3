local cdnhost = ngx.var.arg_cdnhost or nil
local pattern = ngx.var.arg_pattern or nil
local version = ngx.var.arg_version or nil
local ttl = ngx.var.arg_ttl or nil
if cdnhost and pattern and version and ttl then
	local dict = ngx.shared[cdnhost]
	local str = dict:set(pattern,version,ttl)
	ngx.say('ok')
	return ngx.exit(200)
else
	ngx.say('Missing param')
	return ngx.exit(200)
end