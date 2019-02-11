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

ngx.var.aka_origin_host = swapVars("203.0.113.13")
ngx.var.aka_origin_host_header = swapVars("example.org")

-- Offload rule ####
	-- criteria: ()		
		-- caching behavior
		ngx.var.aka_cache_ttl_seconds = 7200
		-- downstreamCache behavior
		aka_downstream_headers["Cache-Control"] = {"SET", "max-age=" .. ngx.var.aka_cache_ttl_seconds}
		aka_downstream_headers["Expires"] = {"SET", expiryDateString(ngx.var.aka_cache_ttl_seconds)}
		-- let cache headers pass though
		-- cacheError behavior
		-- cacheRedirect behavior
		-- prefreshCache behavior

		-- Static Objects rule ####
		-- criteria: (fileExtension)
		if (aka_request_file_extension == swapVars("aif") or aka_request_file_extension == swapVars("aiff") or aka_request_file_extension == swapVars("au") or aka_request_file_extension == swapVars("avi") or aka_request_file_extension == swapVars("bin") or aka_request_file_extension == swapVars("bmp") or aka_request_file_extension == swapVars("cab") or aka_request_file_extension == swapVars("carb") or aka_request_file_extension == swapVars("cct") or aka_request_file_extension == swapVars("cdf") or aka_request_file_extension == swapVars("class") or aka_request_file_extension == swapVars("css") or aka_request_file_extension == swapVars("doc") or aka_request_file_extension == swapVars("dcr") or aka_request_file_extension == swapVars("dtd") or aka_request_file_extension == swapVars("exe") or aka_request_file_extension == swapVars("flv") or aka_request_file_extension == swapVars("gcf") or aka_request_file_extension == swapVars("gff") or aka_request_file_extension == swapVars("gif") or aka_request_file_extension == swapVars("grv") or aka_request_file_extension == swapVars("hdml") or aka_request_file_extension == swapVars("hqx") or aka_request_file_extension == swapVars("ico") or aka_request_file_extension == swapVars("ini") or aka_request_file_extension == swapVars("jpeg") or aka_request_file_extension == swapVars("jpg") or aka_request_file_extension == swapVars("js") or aka_request_file_extension == swapVars("mov") or aka_request_file_extension == swapVars("mp3") or aka_request_file_extension == swapVars("nc") or aka_request_file_extension == swapVars("pct") or aka_request_file_extension == swapVars("pdf") or aka_request_file_extension == swapVars("png") or aka_request_file_extension == swapVars("ppc") or aka_request_file_extension == swapVars("pws") or aka_request_file_extension == swapVars("swa") or aka_request_file_extension == swapVars("swf") or aka_request_file_extension == swapVars("txt") or aka_request_file_extension == swapVars("vbs") or aka_request_file_extension == swapVars("w32") or aka_request_file_extension == swapVars("wav") or aka_request_file_extension == swapVars("wbmp") or aka_request_file_extension == swapVars("wml") or aka_request_file_extension == swapVars("wmlc") or aka_request_file_extension == swapVars("wmls") or aka_request_file_extension == swapVars("wmlsc") or aka_request_file_extension == swapVars("xsd") or aka_request_file_extension == swapVars("zip") or aka_request_file_extension == swapVars("webp") or aka_request_file_extension == swapVars("jxr") or aka_request_file_extension == swapVars("hdp") or aka_request_file_extension == swapVars("wdp")) then			
			-- caching behavior
			ngx.var.aka_cache_ttl_seconds = 7200
			-- prefetch behavior
			-- prefetchable behavior
		end

		-- Downstream Uncacheable  rule ####
		-- criteria: (cacheability)			
			-- downstreamCache behavior
			-- let cache headers pass though from origin

		-- Uncachable request paths rule ####
		-- criteria: (path)
		if (matches(aka_request_path, swapVars("/uncached/**"))) then			
			-- caching behavior
			ngx.var.aka_cache_ttl_seconds = 0
		end
finalActions()