-- log request headers
-- local reqh = ngx.req.get_headers()
-- for k, v in pairs(reqh) do
--    ngx.log(ngx.ERR, "request header "..k.."="..v..";")
-- end

--ngx.header["X-Accel-Expires"] = ngx.var.aka_cache_ttl_seconds
-- manipulate response headers from origin
local resh = ngx.ctx["aka_downstream_headers"]
if (resh ~= nil) then
	for k, v in pairs(resh) do
		if (v[1] ~= "REGEX" or ngx.header[k] == nil) then
			ngx.header[k] = v[2]
		else
			ngx.header[k] = string.gsub(ngx.header[k], v[3], v[4])
		end
	end
end

-- replace the location header hostname with mapped value if other than current host
-- this is to map redirects from origin to related env hosts
-- local mapValue = ngx.ctx["mapValue"]
-- local cs = ngx.ctx["cs"]
-- if ngx.header["Location"] ~= nil then
	-- local _, _, scheme, hostname, path = ngx.header["Location"]:find("^(.*)://([^/]*)(.*)")
	-- if ngx.var.host ~= hostname then
		-- ngx.header["Location"] = scheme .. "://" .. mapValue(hostname) .. cs(path)
	-- end
-- end

-- X-Cache expose
local cache_status = ngx.var.upstream_cache_status
if cache_status ~= "HIT" then
	if ngx.header['X-Cache-HPC'] ~= nil then
		cache_status = ngx.header['X-Cache-HPC']
	end
end
ngx.header['X-Cache'] = cache_status
ngx.header["X-Cache-Version"] = ngx.var.http_cache_version
ngx.header['Server'] = nil
ngx.header['X-Cache-HPC'] = nil
