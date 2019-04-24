	local _M = {}
	function _M.run()
	ngx.var.aka_origin_scheme = 'https'
	ngx.var.aka_origin_host = 's3-han-1.s3.example.org'
	ngx.var.aka_origin_host_header = 's3-han-1.s3.example.org'
	local creds = {
		["access_key"] = "REDACTED_ACCESS_KEY",
		["secret_key"] = "REDACTED_SECRET_KEY"
	}
	local bucket = "video"
	local region = ""
	local s3version = "v2"
	local uri = ngx.var.uri
	if bucket ~= "" then
		uri = "/"..bucket..uri
		ngx.req.set_uri(uri)
	end
	local aws = require 'resty.awss3'
	aws.s3_set_headers(ngx.var.aka_origin_host, uri, region, s3version, creds)
	end
	return _M