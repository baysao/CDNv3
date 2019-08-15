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

-- ### Property Rules : generated from local: generated/edge/customer/abcxyz/web1abcxyz.solacdn.com/rules.json

-- default rule ####
-- criteria: ()	
	-- origin behavior
	ngx.var.aka_origin_host = akalib.swapVars("upstreams_web1abcxyz.solacdn.com")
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
	-- brotli behavior
	-- minimumTls behavior
	-- originWebAcc behavior
	-- caching behavior
	ngx.var.aka_cache_ttl_seconds = 7200
	-- imgOptimize behavior
	local fileTypeM, _ = ngx.re.match(ngx.var.uri,".*(jpg|jpeg|png|webp)$")
	if (fileTypeM) then
	local acceptM, _ = ngx.re.match(ngx.req.get_headers()["Accept"],".*image/webp.*")
	if (acceptM) then
	ngx.var.img_pro_tag = ngx.var.device_type.."true"
	aka_upstream_headers["is-chrome"] = "true"
	else
	ngx.var.img_pro_tag = ngx.var.device_type.."false"
	aka_upstream_headers["is-chrome"] = "false"
	end
	end
	aka_upstream_headers["device-type"] = ngx.var.device_type
	aka_upstream_headers["imgOptimizeEnabled"] = "true"
	-- minify behavior
	aka_upstream_headers["vcdn-js-min"] = "true"
	aka_upstream_headers["vcdn-css-min"] = "false"
	aka_upstream_headers["vcdn-html-opt"] = "false"

	-- Test Rules rule ####
	-- criteria: ()		
		-- removeQueryParameter behavior
		local temp_param = "?"
		for param,val in pairs(ngx.req.get_uri_args()) do
			if (param ~= akalib.swapVars("a")) then
				temp_param=temp_param..param.."="..val..","
			end
		end
		aka_request_qs = temp_param:sub(0,temp_param:len()-1)
		ngx.ctx.aka_request_qs = aka_request_qs

akalib.finalActions()