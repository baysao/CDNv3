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
-- ### Property Rules : generated from local: sample.papi.demo.json

-- default rule ####
-- criteria: none	
	-- origin behavior
	ngx.var.aka_origin_host = swapVars("127.0.0.1:8817")
	ngx.var.aka_origin_host_header = swapVars("example.org")
	aka_upstream_headers["True-Client-IP"] = ngx.req.get_headers()["True-Client-IP"]
	-- cpCode behavior
	aka_downstream_headers["X-AKA-cpCode"] = {"SET", "999999_CP_Akamai.com"}
	-- allowPost behavior
	aka_request_method_status["POST"] = "DENY"
	-- realUserMonitoring behavior
	-- report behavior
	-- healthDetection behavior
	-- dnsPrefresh behavior
	-- modifyOutgoingRequestHeader behavior
	-- MODIFY request header to origin
	aka_upstream_headers["x-custom-header"] = swapVars("custom-header-value")

	-- Performance rule ####
	-- criteria: ()		
		-- prefetch behavior
		-- dnsAsyncRefresh behavior
		-- dnsPrefresh behavior

		-- Compressible Objects rule ####
		-- criteria: (contentType)
		if (matches(ngx.header["Content-Type"], swapVars("text/html*")) or matches(ngx.header["Content-Type"], swapVars("text/css*")) or matches(ngx.header["Content-Type"], swapVars("application/x-javascript*")) or matches(ngx.header["Content-Type"], swapVars("text/javascript*"))) then			
			-- gzipResponse behavior
			-- conditional gzip of response is not easily doable..
			ngx.header["X-AKA-gzipResponse"] = "true"
			aka_gzip = "on"
		end

	-- Request modification rule ####
	-- criteria: ()
		-- URL upstream rule ####
		-- criteria: (path) or (queryStringParameter)
		if (matches(aka_request_path, swapVars("/test/path/one*")) or matches(aka_request_path, swapVars("/*/path/two/**"))) or (ngx.req.get_uri_args()["myquery"] == swapVars("abc") or ngx.req.get_uri_args()["myquery"] == swapVars("def")) then			
			-- rewriteUrl behavior
			-- REPLACE path part
			aka_origin_url = string.gsub(aka_request_path, "/uncached/", "/")
			if true == true then
				aka_origin_url = aka_origin_url .. aka_request_qs
			end
			-- removeQueryParameter behavior
		end

		-- Header upstream rule ####
		-- criteria: (requestHeader) or (requestCookie)
		if (ngx.req.get_headers()["x-testing"] == swapVars("testvalue") or ngx.req.get_headers()["x-testing"] == swapVars("testing2")) or (ngx.var["cookie_mycookie"] == swapVars("cookieval")) then			
			-- modifyOutgoingRequestHeader behavior
			-- MODIFY request header to origin
			aka_upstream_headers["x-testing"] = swapVars("replaced-header")
			-- modifyOutgoingRequestHeader behavior
			-- ADD request header to origin
			aka_upstream_headers["x-another-conditional"] = swapVars("cond-header")
			-- modifyIncomingRequestHeader behavior
			-- MODIFY request header to origin
			aka_upstream_headers["x-somethingelse"] = swapVars("something-else-too")
		end

	-- Response modification rule ####
	-- criteria: ()
		-- Header downstream rule ####
		-- criteria: (path) and (requestMethod)
		if (matches(aka_request_path, swapVars("/headerdownstream*"))) and (ngx.req.get_method() == swapVars("GET")) then			
			-- modifyIncomingResponseHeader behavior
			-- MODIFY CAPTURE response header to client
			aka_downstream_headers["x-origin-response"] = { "MODIFY", swapVars("xyz"), swapVars("undefined"), swapVars("undefined") }
			-- modifyOutgoingResponseHeader behavior
			-- MODIFY CAPTURE response header to client
			aka_downstream_headers["standardModifyHeaderName"] = { "MODIFY", swapVars("*"), swapVars("undefined"), swapVars("undefined") }
		end

		-- Redirects rule ####
		-- criteria: ()
			-- Redirect By Path rule ####
			-- criteria: (path)
			if (matches(aka_request_path, swapVars("/redirect-test*"))) then				
				-- redirect behavior
				ngx.var.aka_redirect_location = ngx.var.scheme .. "://" .. swapVars("some-host-akamai.com") .. swapVars("/redirect-destination") .. aka_request_qs
				ngx.var.aka_redirect_code = swapVars("302")
			end

			-- Redirect By Cookie rule ####
			-- criteria: (requestCookie)
			if (ngx.var["cookie_usertype"] == swapVars("redirectedUser")) then				
				-- redirect behavior
				ngx.var.aka_redirect_location = ngx.var.scheme .. "://" .. aka_request_host .. swapVars("/redirected-by-cookie") .. aka_request_qs
				ngx.var.aka_redirect_code = swapVars("302")
			end

	-- Offload rule ####
	-- criteria: ()		
		-- caching behavior
		ngx.var.aka_cache_ttl_seconds = 10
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
			ngx.var.aka_cache_ttl_seconds = 10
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