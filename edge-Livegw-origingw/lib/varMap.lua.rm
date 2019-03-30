-- ### Generated valueMap from valueMap.local.json and passed in valueMap..
local valueMap = { }
valueMap["HTTP"] = "http"
valueMap["HTTPS"] = "https"
valueMap["staging-old.akamai.com"] = "origin"
valueMap["origin.akamai-customer.com"] = "origin"
ngx.ctx.valueMap = valueMap

-- ### Generated varMap from akamai-vars.json and property vars..
local varMap = { }
-- Either true if the requested object is cacheable, or false if not.
varMap["AK_PM_CACHEABLE_OBJECT"] = function() return (ngx.var.ngx.ctx.aka_cache_ttl_seconds > 0) end

-- The incoming request’s URL path, without filename and extension.
varMap["AK_BASE_URL"] = function() return basePath(ngx.ctx.aka_request_path) end

-- Client IP address as seen by the Akamai server, possibly overridden by X-Forwarded-For or Akamai-Client-IP request headers.
varMap["AK_CLIENT_IP"] = function() return trueClientIp() end

-- The client IP address as seen by the Akamai server, ignoring any request headers.
varMap["AK_CLIENT_REAL_IP"] = function() return ngx.var.remote_addr end

-- Milliseconds elapsed for the TCP round-trip (RTT) between client and edge server.
varMap["AK_CLIENT_RTT"] = function() return nil end

-- Milliseconds elapsed to transfer content from edge to client. This value is only available after the client response completes. Applies only to custom log fields.
varMap["AK_CLIENT_TRANSFER_TIME"] = function() return nil end

-- Milliseconds elapsed for the combined initial request (AK_CLIENT_RTT) plus the response’s transfer time (AK_CLIENT_TRANSFER_TIME). This value is only available after the client response completes. Applies only to custom log fields.
varMap["AK_CLIENT_TURNAROUND_TIME"] = function() return nil end

-- The IP on the TCP socket, either client or a redirecting ghost.
varMap["AK_CONNECTED_CLIENT_IP"] = function() return ngx.var.remote_addr end

-- The CP code associated with the request.
varMap["AK_CPCODE"] = function() return ngx.ctx.aka_downstream_headers["X-AKA-cpCode"][2] end

-- The epoch time when edge metadata is applied to the request. If necessary, use the setVariable behavior to convert epoch time values to other time formats.
varMap["AK_CURRENT_TIME"] = function() return ngx.time() end

-- The hostname without the initial subdomain, such as example.com when requesting www.example.com.
varMap["AK_DOMAIN"] = function() return hostDomain(ngx.ctx.aka_request_host) end

-- The filename extension of the incoming request.
varMap["AK_EXTENSION"] = function() return ngx.ctx.aka_request_file_extension end

-- The complete filename of the incoming request.
varMap["AK_FILENAME"] = function() return ngx.ctx.aka_request_file_name end

-- With webApplicationFirewall enabled, a colon-separated list of IDs for firewall rules that triggered an alert for the current request.
varMap["AK_FIREWALL_ALERTED_RULES"] = function() return nil end

-- With webApplicationFirewall enabled, the ID for a firewall rule set to deny the request when the rule triggers.
varMap["AK_FIREWALL_DENY_RULEID"] = function() return nil end

-- With webApplicationFirewall enabled, a colon-separated list of IDs for all firewall rules that apply to the request.
varMap["AK_FIREWALL_DETECTED_RULES"] = function() return nil end

-- The IP address on which end client requests are received, and ultimately resolve for the end user.
varMap["AK_GHOST_IP"] = function() return ngx.var.remote_addr end

-- The edge server IP address used to forward a request, also commonly known as the machine IP. This is the IP address the origin server sees as the client IP when it receives a request from the edge.
varMap["AK_GHOST_SERVICE_IP"] = function() return ngx.var.server_addr end

-- A space-delimited list of the CNAME chain provided by DNS lookup on the incoming Host header.
varMap["AK_HOST_CNAME_CHAIN"] = function() return nil end

-- The incoming request’s hostname.
varMap["AK_HOST"] = function() return ngx.ctx.aka_request_host end

-- The request method, such as GET, PUT, POST, or HEAD.
varMap["AK_METHOD"] = function() return ngx.ctx.aka_request_method end

-- The original URL before any processing by Akamai Edge servers.
varMap["AK_ORIGINAL_URL"] = function() return ngx.ctx.aka_request_scheme .. "://" .. ngx.ctx.aka_request_host .. ngx.ctx.aka_request_path .. ngx.ctx.aka_request_qs end

-- The original URL path as seen by the Akamai Edge server.
varMap["AK_PATH"] = function() return ngx.ctx.aka_request_file_extension end

-- The protocol negotiated with the client when NPN or ALPN is in use. Under HTTP, possible values are http/1.1 or http/1.0. For HTTP2, values are h2-14 or h2. For SPDY, values are spdy/3.1, spdy/3 or spdy/2.
varMap["AK_PROTOCOL_NEGOTIATION"] = function() return ngx.var.server_protocol end

-- The URL’s entire query string.
varMap["AK_QUERY"] = function() return ngx.ctx.aka_request_qs end

-- Unique identifier for each request on the edge server, the same as reported in logs.
varMap["AK_REQUEST_ID"] = function() return ngx.var.request_id end

-- The request scheme, either http or https.
varMap["AK_SCHEME"] = function() return ngx.ctx.aka_request_scheme end

-- The incoming request’s slot number.
varMap["AK_SLOT"] = function() return nil end

-- For HTTPS and SPDY requests, specifies the name of the cipher used for the SSL connection, otherwise NO-CIPHER for HTTP requests.
varMap["AK_TLS_CIPHER_NAME"] = function() return ngx.var.ssl_cipher end

-- Bits of encryption used for the request.
varMap["AK_TLS_ENCRYPTION_BITS"] = function() return nil end

-- The value of the request’s security:essl.slot-assignment.preferred-ciphers tag.
varMap["AK_TLS_PREFERRED_CIPHERS"] = function() return nil end

-- The SNI name submitted by the client.
varMap["AK_TLS_SNI_NAME"] = function() return ngx.var.ssl_server_name end

-- The TLS version used for the connection.
varMap["AK_TLS_VERSION"] = function() return nil end

-- The incoming request’s entire URL.
varMap["AK_URL"] = function() return ngx.ctx.aka_request_scheme .. "://" .. ngx.ctx.aka_request_host .. ngx.ctx.aka_request_path .. ngx.ctx.aka_request_qs end

ngx.ctx.varMap = varMap
