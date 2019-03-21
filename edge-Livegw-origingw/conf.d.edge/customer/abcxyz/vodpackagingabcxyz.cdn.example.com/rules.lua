local vcdn = require("vcdn")
require("utils")
require("varMap")
require("akamaiFunctions")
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
-- ### Property Rules : generated from local: sample.edge.json

-- default rule ####
-- criteria: (sbdtoken1)	
	-- origin behavior
	ngx.var.aka_origin_host = swapVars("127.0.0.1:8817")
	ngx.var.aka_origin_host_header = swapVars("example.org")
	aka_upstream_headers["True-Client-IP"] = ngx.req.get_headers()["True-Client-IP"]

	-- Test Rules rule ####
	-- criteria: (userLocation)
	if (ngx.var.geoip2_data_country_code == swapVars("VN") or ngx.var.geoip2_data_country_code == swapVars("US")) then		
		-- echo behavior
		local temp_param = "?"
		for param,val in pairs(ngx.req.get_uri_args()) do
			if not matches(param,swapVars("a")) then
				temp_param=temp_param..param.."="..val..","
			end
		end
		ngx.var.aka_url_param = temp_param:sub(0,temp_param:len()-1)
	end
		-- addCors behavior
		local req_origin = ngx.req.get_headers()["origin"]
		if (req_origin == swapVars("a")) or (req_origin == swapVars("b")) or (req_origin == swapVars("c")) or (req_origin == swapVars("http://d.com")) then
		aka_downstream_headers["ACCESS-CONTROL-ALLOW-ORIGIN"] = {"MODIFY",req_origin,nil,nil}
		else
		aka_downstream_headers["ACCESS-CONTROL-ALLOW-ORIGIN"] = {"MODIFY","default",nil,nil}
		end
		aka_downstream_headers["ACCESS-CONTROL-ALLOW-HEADERS"] = {"MODIFY","a",nil,nil}
		aka_downstream_headers["ACCESS-CONTROL-ALLOW-METHODS"] = {"MODIFY","b",nil,nil}
		aka_downstream_headers["ACCESS-CONTROL-EXPOSE-HEADERS"] = {"MODIFY","c",nil,nil}
		ngx.ctx.aka_downstream_headers = aka_downstream_headers
finalActions()