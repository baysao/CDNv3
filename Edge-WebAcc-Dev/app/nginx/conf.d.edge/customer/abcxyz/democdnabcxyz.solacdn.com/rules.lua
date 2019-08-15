local vcdn = require("vcdn")
local akalib = require("akalib")
akalib.init()
-- ################ vars for reference in criteria and behaviours
local aka_request_scheme = ngx.ctx.aka_request_scheme
local aka_request_host = ngx.ctx.aka_request_host
local aka_request_path = ngx.ctx.aka_request_path
local aka_request_method = ngx.ctx.aka_request_method
local aka_request_file_extension_all = ngx.ctx.aka_request_file_extension_all
local aka_request_file_extension = ngx.ctx.aka_request_file_extension
local aka_request_uri_parts = ngx.ctx.aka_request_uri_parts
local aka_request_file_name = ngx.ctx.aka_request_file_name
local aka_request_qs = ngx.ctx.aka_request_qs
local aka_origin_url = ngx.ctx.aka_origin_url
local aka_cache_ttl_seconds = ngx.ctx.aka_cache_ttl_seconds
local aka_gzip = ngx.ctx.aka_gzip
local aka_upstream_headers = ngx.ctx.aka_upstream_headers
local aka_downstream_headers = ngx.ctx.aka_downstream_headers
local aka_request_method_status = ngx.ctx.aka_request_method_status

-- ### Property Rules : generated from local: /app/nginx/conf.d.edge/customer/abcxyz/democdnabcxyz.solacdn.com/rules.json

-- default rule ####
-- criteria: ()	
	-- origin behavior
	ngx.var.aka_origin_host = akalib.swapVars("upstreams_democdnabcxyz.solacdn.com")
	ngx.var.aka_origin_host_header = akalib.mapValue(aka_request_host)
	aka_upstream_headers["True-Client-IP"] = ngx.req.get_headers()["True-Client-IP"]
	-- modifyOutgoingResponseHeader behavior
	-- MODIFY CAPTURE response header to client
	aka_downstream_headers["Strict-Transport-Security"] = { "MODIFY", akalib.swapVars("max-age=31536000; includeSubDomains; preload"), akalib.swapVars("undefined"), akalib.swapVars("undefined") }
	-- modifyOutgoingResponseHeader behavior
	-- MODIFY CAPTURE response header to client
	aka_downstream_headers["X-Content-Type-Options"] = { "MODIFY", akalib.swapVars("nosniff"), akalib.swapVars("undefined"), akalib.swapVars("undefined") }
	-- modifyOutgoingResponseHeader behavior
	-- MODIFY CAPTURE response header to client
	aka_downstream_headers["Cache-Control"] = { "MODIFY", akalib.swapVars("max-age=31536000"), akalib.swapVars("undefined"), akalib.swapVars("undefined") }
	-- brotliResponse behavior
	if (aka_upstream_headers["accept-encoding"] ~= nil) and (ngx.re.match(ngx.var.uri, "^((?!jpeg|jpg|png|webp).)*$")) then
	local acceptEncode, _ = ngx.re.match(aka_upstream_headers["accept-encoding"],".*(br|gzip).*")
	if (acceptEncode) then
	if (acceptEncode[1] == "br") then
	ngx.var.compress_tag = "br"
	else
	ngx.var.compress_tag = "gzip"
	end
	end
	end
	-- imgOptimize behavior
	if (ngx.re.match(ngx.var.uri,".*(jpg|jpeg|png|webp)$")) then
	if (aka_upstream_headers["accept"]) then
	local acceptM, _ = ngx.re.match(aka_upstream_headers["accept"],".*image/webp.*")
	if (acceptM) then
	ngx.var.img_pro_tag = ngx.var.device_type.."true"
	aka_upstream_headers["is-chrome"] = "true"
	else
	ngx.var.img_pro_tag = ngx.var.device_type.."false"
	aka_upstream_headers["is-chrome"] = "false"
	end
	end
	end
	aka_upstream_headers["device-type"] = ngx.var.device_type
	aka_upstream_headers["imgOptimizeEnabled"] = "true"
	-- minimumTls behavior
	-- originWebAcc behavior
	-- caching behavior
	ngx.var.aka_cache_ttl_seconds = 7200
	-- minify behavior
	aka_upstream_headers["vcdn-js-min"] = "true"

akalib.finalActions()