local akalib = {}

local force_ttl = 345600

-- character table string
local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

-- encoding
function akalib.base64encode(data)
    return ((data:gsub('.', function(x)
        local r,b='',x:byte()
        for i=8,1,-1 do r=r..(b%2^i-b%2^(i-1)>0 and '1' or '0') end
        return r;
    end)..'0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
        if (#x < 6) then return '' end
        local c=0
        for i=1,6 do c=c+(x:sub(i,i)=='1' and 2^(6-i) or 0) end
        return b:sub(c+1,c+1)
    end)..({ '', '==', '=' })[#data%3+1])
end

-- decoding
function akalib.base64decode(data)
    data = string.gsub(data, '[^'..b..'=]', '')
    return (data:gsub('.', function(x)
        if (x == '=') then return '' end
        local r,f='',(b:find(x)-1)
        for i=6,1,-1 do r=r..(f%2^i-f%2^(i-1)>0 and '1' or '0') end
        return r;
    end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
        if (#x ~= 8) then return '' end
        local c=0
        for i=1,8 do c=c+(x:sub(i,i)=='1' and 2^(7-i) or 0) end
        return string.char(c)
    end))
end

-- split a string
function string:split(delimiter)
    local result = { }
    local from  = 1
    local delim_from, delim_to = string.find( self, delimiter, from  )
    while delim_from do
        table.insert( result, string.sub( self, from , delim_from-1 ) )
        from  = delim_to + 1
        delim_from, delim_to = string.find( self, delimiter, from  )
    end
    table.insert( result, string.sub( self, from  ) )
    return result
end

function akalib.urlencode(str)
    if (str) then
        str = string.gsub (str, "\n", "\r\n")
        str = string.gsub (str, "([^%w ])",
            function (c) return string.format ("%%%02X", string.byte(c)) end)
        str = string.gsub (str, " ", "+")
    end
    return str
end

local hex_to_char = function(x)
    return string.char(tonumber(x, 16))
end

-- https://gist.github.com/yi/01e3ab762838d567e65d
function string.fromhex(str)
    return (str:gsub('..', function (cc)
        return string.char(tonumber(cc, 16))
    end))
end
function string.tohex(str)
    return (str:gsub('.', function (c)
        return string.format('%02X', string.byte(c))
    end))
end

local urldecode = function(url)
    return url:gsub("%%(%x%x)", hex_to_char)
end

function akalib.hexToDecimal(h)
    return tonumber(h, 16)
end

function akalib.decimalToHex(IN)
    local B,K,OUT,I,D=16,"0123456789ABCDEF","",0
    while IN>0 do
        I=I+1
        IN,D=math.floor(IN/B),math.mod(IN,B)+1
        OUT=string.sub(K,D,D)..OUT
    end
    return OUT
end

-- get table size
local function tablelength(T)
    local count = 0
    for _ in pairs(T) do count = count + 1 end
    return count
end

-- checked string for concatenation
function akalib.cs(s)
    if s == nil then
        s = ""
    end
    return s
end

function akalib.matches(value, glob)
    local pattern = akalib.globtopattern(glob)
    return (akalib.cs(value)):match(pattern)
end

-- 1 January, 1970 00:00:01 GMT
function akalib.expiryDateString(secs)
    local dt = os.date("!*t");
    if secs ~= nil and secs ~= "" then
        dt.sec = dt.sec + secs
    end
    return os.date("%d %B %Y %H:%M:%S GMT", os.time(dt))
end

function akalib.globtopattern(g)
    -- Some useful references:
    -- - apr_fnmatch in Apache APR.  For example,
    --   http://apr.apache.org/docs/apr/1.3/group__apr__fnmatch.html
    --   which cites POSIX 1003.2-1992, section B.6.

    local p = "^"  -- pattern being built
    local i = 0    -- index in g
    local c        -- char at index i in g.

    -- unescape glob char
    local function unescape()
        if c == '\\' then
            i = i + 1; c = g:sub(i,i)
            if c == '' then
                p = '[^]'
                return false
            end
        end
        return true
    end

    -- escape pattern char
    local function escape(c)
        return c:match("^%w$") and c or '%' .. c
    end

    -- Convert tokens at end of charset.
    local function charset_end()
        while 1 do
            if c == '' then
                p = '[^]'
                return false
            elseif c == ']' then
                p = p .. ']'
                break
            else
                if not unescape() then break end
                local c1 = c
                i = i + 1; c = g:sub(i,i)
                if c == '' then
                    p = '[^]'
                    return false
                elseif c == '-' then
                    i = i + 1; c = g:sub(i,i)
                    if c == '' then
                        p = '[^]'
                        return false
                    elseif c == ']' then
                        p = p .. escape(c1) .. '%-]'
                        break
                    else
                        if not unescape() then break end
                        p = p .. escape(c1) .. '-' .. escape(c)
                    end
                elseif c == ']' then
                    p = p .. escape(c1) .. ']'
                    break
                else
                    p = p .. escape(c1)
                    i = i - 1 -- put back
                end
            end
            i = i + 1; c = g:sub(i,i)
        end
        return true
    end

    -- Convert tokens in charset.
    local function charset()
        i = i + 1; c = g:sub(i,i)
        if c == '' or c == ']' then
            p = '[^]'
            return false
        elseif c == '^' or c == '!' then
            i = i + 1; c = g:sub(i,i)
            if c == ']' then
                -- ignored
            else
                p = p .. '[^'
                if not charset_end() then return false end
            end
        else
            p = p .. '['
            if not charset_end() then return false end
        end
        return true
    end

    -- Convert tokens.
    while 1 do
        i = i + 1; c = g:sub(i,i)
        if c == '' then
            p = p .. '$'
            break
        elseif c == '?' then
            p = p .. '.'
        elseif c == '*' then
            p = p .. '.*'
        elseif c == '[' then
            if not charset() then break end
        elseif c == '\\' then
            i = i + 1; c = g:sub(i,i)
            if c == '' then
                p = p .. '\\$'
                break
            end
            p = p .. escape(c)
        else
            p = p .. escape(c)
        end
    end
    return p
end

-- check clientIP in pre-defined range or not
function akalib.ipInRange(clientIP,range)
    -- declare cidr
    local cidr = require("libcidr-ffi")
    return cidr.contains(cidr.from_str(range), cidr.from_str(clientIP))
end

function akalib.init()
    -- ################ vars for reference in criteria and behaviours
    ngx.ctx.aka_request_scheme = ngx.var.scheme
    ngx.ctx.aka_request_host = ngx.var.host
    ngx.ctx.aka_request_path = ngx.var.uri
    ngx.ctx.aka_request_method = ngx.var.request_method
    ngx.ctx.aka_request_file_extension_all = akalib.cs(ngx.ctx.aka_request_path:match("^.+(%..+)$"))
    ngx.ctx.aka_request_file_extension = ngx.ctx.aka_request_file_extension_all:gsub("%.", "")
    ngx.ctx.aka_request_uri_parts = ngx.ctx.aka_request_path:split("/")
    ngx.ctx.aka_request_file_name = ngx.ctx.aka_request_uri_parts[tablelength(ngx.ctx.aka_request_uri_parts)]
    ngx.ctx.aka_request_qs = ngx.var.query_string
    ngx.ctx.aka_origin_url = nil
    ngx.ctx.aka_url_param = nil
    ngx.ctx.aka_cache_ttl_seconds = nil
    ngx.ctx.aka_gzip = nil

    if ngx.ctx.aka_request_qs == nil then
        ngx.ctx.aka_request_qs = ""
    else
        ngx.ctx.aka_request_qs = "?" .. ngx.ctx.aka_request_qs
    end

    -- ngx.log(ngx.ERR,
    -- "### incoming request details >> \n" ..
    -- "--------------------------------------------------\n" ..
    -- "aka_request_scheme: " .. akalib.cs(ngx.ctx.aka_request_scheme) .. "\n" ..
    -- "aka_request_method: " ..akalib.cs(ngx.ctx.aka_request_method) .. "\n" ..
    -- "aka_request_host: " .. akalib.cs(ngx.ctx.aka_request_host) .. "\n" ..
    -- "aka_request_path: " .. akalib.cs(ngx.ctx.aka_request_path) .. "\n" ..
    -- "aka_request_file_extension: " .. akalib.cs(ngx.ctx.aka_request_file_extension) .. "\n" ..
    -- "aka_request_file_name: " .. akalib.cs(ngx.ctx.aka_request_file_name) .. "\n" ..
    -- "aka_request_qs: " .. akalib.cs(ngx.ctx.aka_request_qs) .. "\n" ..
    -- "--------------------------------------------------\n"
    -- )

    -- table to contain manage headers sent to origin
    ngx.ctx.aka_upstream_headers = ngx.req.get_headers()
    ngx.ctx.aka_downstream_headers = { }

    ngx.ctx.aka_request_method_status = { }
    ngx.ctx.aka_request_method_status["GET"] = "ALLOW"
    ngx.ctx.aka_request_method_status["HEAD"] = "ALLOW"

    -- #### END utils.lua
    -- ### Generated valueMap from valueMap.local.json and passed in valueMap..
    local valueMap = { }
    valueMap["HTTP"] = "http"
    valueMap["HTTPS"] = "https"
    valueMap["staging-old.akamai.com"] = "origin"
    valueMap["origin.akamai-customer.com"] = "origin"
    ngx.ctx.valueMap = valueMap
    
    local varMap = { }
    -- Either true if the requested object is cacheable, or false if not.
    varMap["AK_PM_CACHEABLE_OBJECT"] = function() return (ngx.var.ngx.ctx.aka_cache_ttl_seconds > 0) end

    -- The incoming request’s URL path, without filename and extension.
    varMap["AK_BASE_URL"] = function() return akalib.basePath(ngx.ctx.aka_request_path) end

    -- Client IP address as seen by the Akamai server, possibly overridden by X-Forwarded-For or Akamai-Client-IP request headers.
    varMap["AK_CLIENT_IP"] = function() return akalib.trueClientIp() end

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
    varMap["AK_DOMAIN"] = function() return akalib.hostDomain(ngx.ctx.aka_request_host) end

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
    -- #### START akamaiFunctions.lua
end
-- executed after all criteria and behavior are evaluated to apply final actions
function akalib.finalActions()

    -- ngx.var.aka_gzip = ngx.ctx.aka_gzip

    -- deal with an calculated access controls
    if ngx.var.aka_deny_reason ~= nil and ngx.var.aka_deny_reason ~= "" then
        ngx.var.aka_origin_host = ""
        ngx.header.content_type = "text/plain";
        ngx.status = ngx.HTTP_UNAUTHORIZED
        ngx.log(ngx.ERR, "access denied: " .. ngx.var.aka_deny_reason)
        ngx.say("access denied: " .. ngx.var.aka_deny_reason)
        ngx.exit(ngx.HTTP_UNAUTHORIZED)
    end

    -- deal with request method restrictions
    if  ngx.ctx.aka_request_method_status[ ngx.ctx.aka_request_method] == nil or  ngx.ctx.aka_request_method_status[ ngx.ctx.aka_request_method] ~= "ALLOW" then
        ngx.log(ngx.ERR,  ngx.ctx.aka_request_method_status[ ngx.ctx.aka_request_method])
        ngx.var.aka_origin_host = ""
        ngx.header.content_type = "text/plain";
        ngx.status = ngx.HTTP_NOT_ALLOWED
        ngx.log(ngx.ERR, "method not allowed: " ..  ngx.ctx.aka_request_method)
        ngx.say("method not allowed: " ..  ngx.ctx.aka_request_method)
        ngx.exit(ngx.HTTP_NOT_ALLOWED)
    end

    -- if redirect calculated, do it
    if ngx.var.aka_redirect_location ~= nil and ngx.var.aka_redirect_location ~= "" then
        ngx.log(ngx.ERR, "redirecting to: " .. ngx.var.aka_redirect_location .. " as " .. ngx.var.aka_redirect_code)
        ngx.redirect(ngx.var.aka_redirect_location, ngx.var.aka_redirect_code)
    end

    -- set upstream headers modified by behaviors
    for key,value in pairs( ngx.ctx.aka_upstream_headers) do
        ngx.req.set_header(key, value)
    end

    -- if we have not manipulated the path or qs, pass through to origin as is.
    if  ngx.ctx.aka_origin_url == nil or  ngx.ctx.aka_origin_url == "" then
        ngx.ctx.aka_origin_url =  ngx.ctx.aka_request_path ..  ngx.ctx.aka_request_qs
    end

    if ngx.ctx.aka_url_param == nil or ngx.ctx.aka_url_param == "" then
        ngx.var.aka_url_param = ngx.ctx.aka_request_qs
    elseif ngx.ctx.aka_url_param == "IGNORE_ALL" then
		ngx.var.aka_url_param = ""
	else
        ngx.var.aka_url_param = ngx.ctx.aka_url_param
    end

    ngx.ctx["aka_downstream_headers"] =  ngx.ctx.aka_downstream_headers

    ngx.var.aka_origin_url =  ngx.ctx.aka_origin_url
    ngx.var.aka_request_path = ngx.ctx.aka_request_path
    ngx.var.aka_origin_scheme =  ngx.ctx.aka_request_scheme
    -- ngx.log(ngx.ERR, "origin request: " .. ngx.var.aka_origin_scheme .. "://" .. ngx.var.aka_origin_host .. ngx.var.aka_origin_url)

    -- check flush cache pattern of request url to get cache_version
    local m, err = ngx.re.match(ngx.ctx.aka_request_path,"^(/.+)(/.+(m3u8|ts|vtt|mpd|m4s))$")
    if m then
        ngx.req.set_header("hashupstream",m[1])
    else
        ngx.req.set_header("hashupstream",ngx.ctx.aka_request_path)
    end
    -- phase begin
    local cache_version = ngx.shared[ngx.var.cdnid .. "_version"]

    local cversion_key = ngx.ctx.aka_request_path..ngx.var.aka_url_param
    -- ngx.log(ngx.ERR,"KEY = "..cversion_key)
    local cversion = cache_version and cache_version:get(cversion_key)
    if cversion ~= nil then
        ngx.req.set_header('cache-version',cversion)
        -- do some stuff
    else
        -- phase end
        local dict = ngx.shared[ngx.var.cdnid .. "_pattern"]
        if (dict ~= nil) then
        	local sizes = dict:get("size")
        	if sizes then
            	for i=sizes, 0, -1 do
            		local pattern = dict:get(i)
            		if pattern == nil then
                        local resuri_version = dict:get(cversion_key) or 0
                        local resuri_ttl = force_ttl
                        if resuri_version > 0 then
                            resuri_ttl = dict:ttl(cversion_key)
                        end
                        ngx.req.set_header('cache-version',resuri_version)
                        local update_cversion = cache_version and cache_version:set(cversion_key,resuri_version,resuri_ttl)
            			break
            		elseif ngx.re.match(cversion_key,pattern) then
                        local resource_version = dict:get(pattern)
                        local resource_ttl = dict:ttl(pattern)
                        local resuri_version = dict:get(cversion_key) or 0
                        if resuri_version > resource_version then
                            resource_version = resuri_version
                            resource_ttl = dict:ttl(cversion_key)
						else
							dict:delete(cversion_key)
                        end
            			ngx.req.set_header('cache-version',resource_version)
                        local update_cversion = cache_version and cache_version:set(cversion_key,resource_version,resource_ttl)
            			break
            		end
            	end
            else
                ngx.req.set_header('cache-version',0)
                local update_cversion = cache_version and cache_version:set(cversion_key,0,force_ttl)
            end
        end
    end
end

function akalib.mapValue(val)
    if val == nil then
        return ""
    end

    if ngx.ctx.valueMap[val] == nil then
        return val
    else
        return ngx.ctx.valueMap[val]
    end
end

ngx.ctx["cs"] = cs
ngx.ctx["mapValue"] = mapValue

function akalib.getVar(var)
    local fn = ngx.ctx.varMap[var]
    if fn ~= nil then
        return fn()
    end
end

function akalib.getVarNumber(var)
    local result
    local varString = akalib.getVar(var)
    if not tonumber(varString) then
        result = -1
    else
        result = tonumber(varString)
    end
    return result
end

function akalib.swapVars(value)
    local result = value
    for token in string.gmatch( value, "(%{%{[^%.]*%.[^%}]*%}%})" ) do
        -- ngx.log(ngx.ERR, token)
        local var = string.match( token, "%.([^%}]*)%}" )

        local replacement = akalib.getVar(var)

        if replacement ~= nil then
            ngx.log(ngx.ERR, "replacing var: " .. token .. " with [" .. replacement .. "]")
            result = result:gsub( "%{%{[^%.]*%." .. var .. "%}%}", replacement)
        else
            ngx.log(ngx.ERR, "removing unresolved var: " .. token)
            result = result:gsub( "%{%{[^%.]*%." .. var .. "%}%}", "")
        end
    end
    -- recurse if a var contained a var..
    if result:match("(%{%{[^%.]*%.[^%}]*%}%})" ) then
        result = akalib.swapVars(result)
    end
    return result;
end

function akalib.hostDomain(hostname)
    local parts = hostname:split(".")

    if #parts > 2 then
        local domain = ""
        for i = 2, #parts-1 do
            domain = domain .. parts[i] .. "."
        end
        domain = domain .. parts[#parts]
        return domain
    else
        return hostname
    end

end

function akalib.basePath(requestpath)
    local parts = requestpath:split("/")

    local result = ""
    for i = 2, #parts-1 do
        result = "/" .. parts[i]
    end
    return result

end

function akalib.trueClientIp()
    if ngx.header["X-Forwarded-For"] ~= nil then
        return ngx.header["X-Forwarded-For"]
    end
    if ngx.header["Akamai-Client-IP"] ~= nil then
        return ngx.header["Akamai-Client-IP"]
    end
    return ngx.var.remote_addr
end

function akalib.transformVariable(oldValue, options)

    local newValue
    local transformers = { }

    -- arithmetic
    transformers['NONE'] = function(val, opts) return val end
    transformers['ADD'] = function(val, opts) return tonumber(val) + tonumber(akalib.swapVars(opts.operandOne)) end
    transformers['SUBTRACT'] = function(val, opts) return tonumber(val) - tonumber(akalib.swapVars(opts.operandOne)) end
    transformers['MINUS'] = function(val, opts) return tonumber(val) * -1 end
    transformers['MULTIPLY'] = function(val, opts) return tonumber(val) * tonumber(akalib.swapVars(opts.operandOne)) end
    transformers['DIVIDE'] = function(val, opts) return tonumber(val) / tonumber(akalib.swapVars(opts.operandOne)) end
    transformers['MODULO'] = function(val, opts) return tonumber(val) % tonumber(akalib.swapVars(opts.operandOne)) end
    -- TODO: EXTRACT_PARAM + use "akalib.swapVars(paramName)", "separator"

    -- string
    transformers['LOWER'] = function(val, opts) return string.lower(val) end
    transformers['UPPER'] = function(val, opts) return string.upper(val) end
    transformers['STRING_LENGTH'] = function(val, opts) return string.len(val) end
    transformers['REMOVE_WHITESPACE'] = function(val, opts) return string.gsub(val, "%s+", "") end
    transformers['TRIM'] = function(val, opts) return string.gsub(val, "^%s*(.-)%s*$", "%1") end
    transformers['SUBSTITUTE'] = function(val, opts) return string.gsub(val, opts.regex, akalib.swapVars(opts.replacement)) end
    -- TODO+ use "regex", "replacement", "caseSensitive", "globalSubstitution"
    -- "replacement" supports group capture replacement via $1, $2 … $n

    transformers['SUBSTRING'] =
    function(val, opts)
        return string.sub(val, tonumber(akalib.swapVars(opts.startIndex)), tonumber(akalib.swapVars(opts.endIndex)))
    end

    transformers['STRING_INDEX'] =
    function(val, opts)
        local result = string.find(val, urldecode(akalib.swapVars(opts.subString)))
        if result == nil then
            result = -1
        end
        return result-1 -- to be zero based per akamai
    end

    -- encoding and decoding
    transformers['URL_ENCODE'] = function(val, opts) return akalib.urlencode(val) end -- TODO: exceptChars, forceChars
    transformers['URL_DECODE'] = function(val, opts) return urldecode(val) end
    transformers['HEX_ENCODE'] = function(val, opts) return string.tohex(val) end
    transformers['HEX_DECODE'] = function(val, opts) return string.fromhex(val) end
    -- TODO: XML_ENCODE, XML_DECODE, URL_DECODE_UNI, NORMALIZE_PATH_WIN

    -- bitwise operations
    -- TODO: BITWISE_AND, BITWISE_OR, BITWISE_XOR + use "operandOne" BITWISE_NOT

    -- numeric conversion
    transformers['DECIMAL_TO_HEX'] = function(val, opts) return akalib.decimalToHex(val) end
    transformers['HEX_TO_DECIMAL'] = function(val, opts) return akalib.hexToDecimal(val) end

    -- encoding/decoding
    -- TODO: DECRYPT, ENCRYPT
    transformers['BASE_64_ENCODE'] = function(val, opts) return akalib.base64encode(val) end
    transformers['BASE_64_DECODE'] = function(val, opts) return akalib.base64decode(val) end

    -- hash
    -- TODO: SHA_1, SHA_256, MD5, HMAC, HASH

    -- time formats
    transformers['UTC_SECONDS'] = function(val, opts) return os.time() end
    transformers['EPOCH_TO_STRING'] = function(val, opts) return os.date(opts.formatString, os.time(val)) end
    -- TODO: STRING_TO_EPOCH
    -- %m/%d/%y as specified by strftime

    -- networking
    -- TODO: NETMASK + use "ipVersion" (IPV4 or IPV6), "ipv6Prefix", "ipv4Prefix"


    local func = transformers[options["transform"]]
    if (func) then
        newValue = func(oldValue, options)
    else
        newValue = oldValue
    end

    return newValue
end

return akalib
-- #### END akamaiFunctions.lua
