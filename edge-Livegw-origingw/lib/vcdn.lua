local vcdn = {}

-- hex string to binary data
local function fromhex(str)
    return (str:gsub('..', function (cc)
        return string.char(tonumber(cc, 16))
    end))
end
-- queryString to table
local function parseQueryString(str,sep,eq)
	if not sep then sep = '&' end
	if not eq then eq = '=' end
    local vars = { }
    for pair in string.gmatch(tostring(str), '[^' .. sep .. ']+') do
		if not string.find(pair, eq) then
		  vars[pair] = ''
		else
			local m, err = ngx.re.match(pair, '([^' .. eq .. ']*)' .. eq .. '(.*)')
			if m then
				vars[m[1]] = m[2]
			end
		end
	end
    return vars
end

-- split string to table
local function splitString(str,sep)
    local vars = { }
	for pair in string.gmatch(tostring(str), '[^' .. sep .. ']+') do
		table.insert(vars,pair)
	end
    return vars
end

-- table to string
local function table_to_string(tbl)
    local result = "{"
    for k, v in pairs(tbl) do
        -- Check the key type (ignore any numerical keys - assume its an array)
        if type(k) == "string" then
            result = result.."[\""..k.."\"]".."="
        end

        -- Check the value type
        if type(v) == "table" then
            result = result..table_to_string(v)
        elseif type(v) == "boolean" then
            result = result..tostring(v)
        else
            result = result.."\""..v.."\""
        end
        result = result..","
    end
    -- Remove leading commas from the result
    if result ~= "" then
        result = result:sub(1, result:len()-1)
    end
    return result.."}"
end

-- RTMP Authen Rule check 
function vcdn.rtmpAuth(sys_username,sys_password,trustip,streamlist)
	-- Static code
	local trustdomain = "ingest.solacdn.com"

	local checkdomain = string.match(ngx.ctx.tcurl,".*"..trustdomain..".*")
	if checkdomain == nil then
		ngx.exit(403)
	end

	if ngx.ctx.username ~= sys_username or ngx.ctx.password ~= sys_password then
		ngx.exit(403)
	end
	if (#trustip > 0) and (trustip[ngx.ctx.clientip] == nil) then
		ngx.exit(403)
	end

	if (#streamlist > 0)and (streamlist[ngx.ctx.streamname] == nil) then
		ngx.exit(403)
	end
	ngx.print(0)

end

-- akamai Token check
function vcdn.akamaitoken(key,tokenName)
	local tokenVal = ngx.req.get_uri_args()[tokenName]
	if tokenVal then
		local valParser = parseQueryString(tokenVal,"~","=")
		if (ngx.shared.token_cache:get(ngx.var.remote_addr..valParser["hmac"]) == nil) then
			if valParser["hmac"] and valParser["exp"] and (valParser["url"] or valParser["acl"]) then
				-- check exp time (end_time)
				if valParser["exp"] + 0 < ngx.time() then
					-- ngx.say("ttl fail: "..valParser["exp"].." + "..ngx.time())
					vcdn.return_error(403,"Time expired")
				end
				-- check start time 
				if valParser["st"] ~= nil and valParser["st"] + 0 > ngx.time() then
					-- ngx.say("start time fail: "..valParser["st"].." + "..ngx.time())
					vcdn.return_error(403,"Start time not reached")
				end
				-- check IP client matching?
				if valParser["ip"] ~= nil and valParser["ip"] ~= ngx.var.remote_addr then
					-- ngx.say("client ip fail: "..valParser["ip"].." + "..ngx.var.remote_addr)
					vcdn.return_error(403,"Client not match"..valParser["ip"]..ngx.var.remote_addr)
				end
				-- check URL matching call?
				if valParser["url"] ~= nil and valParser["url"] ~= ngx.var.uri then
					-- ngx.say("url fail: "..valParser["url"].. " + " .. ngx.var.uri)
					vcdn.return_error(403,"URL not match")
				end
				-- check ACLs matching?
				if valParser["acl"] ~= nil then
					local checkAcl = false
					for _,v in ipairs(splitString(valParser["acl"],"!")) do
						local valMatch, _ = ngx.re.match(v,"(^\\*?)(.*)(\\*?$)")
						local standardAcl = valMatch[2]
						if valMatch[1] == "" then
							standardAcl="^"..standardAcl
						end
						if valMatch[3] == "" then
							standardAcl=standardAcl.."$"
						end
						standardAcl = ngx.re.gsub(standardAcl,"\\*",'.*')
						-- local m, _ = ngx.re.match(ngx.var.uri,standardAcl)
						-- if m ~= nil then
						if ngx.re.find(ngx.var.uri,standardAcl) then
							-- ngx.say(ngx.var.uri.." + "..table_to_string(m))
							checkAcl = true
							break			
						-- else
							-- ngx.say("acl fail: "..v.." + "..ngx.var.uri)
						end
					end
					if checkAcl == false then
						-- ngx.say("check acl fail: "..valParser["acl"].." + "..ngx.var.uri)
						vcdn.return_error(403,"ACLs not match")
					end
				end
				-- check hmac token
				local hmac = require "resty.hmac"
				local hmac_sha256 = hmac:new(fromhex(key), hmac.ALGOS.SHA256)
				local m, _ = ngx.re.match(ngx.var.args,tokenName.."=(.+)~hmac.*")
				local hmac_exec = hmac_sha256:final(m[1], true)
				if valParser["hmac"] ~= hmac_exec then
					-- ngx.say("hmac fail: ",valParser["hmac"]," ", hmac_exec)
					vcdn.return_error(403,"Token not match")
				end
			else
				-- ngx.say("fail")
				vcdn.return_error(403,"Token not match")
			end
		else
			-- ngx.log(ngx.ERR,"token cached")
			return true
		end
		-- ngx.log(ngx.ERR,"token missed")
		ngx.shared.token_cache:set(ngx.var.remote_addr..valParser["hmac"],1,1800)
		return true
	else
		-- ngx.say("not found")
		vcdn.return_error(403,"Token not match")
	end
end
-- SBD Token rule check 
function vcdn.sbdtoken(include_client_ip,customer_key)
	local cdn_uri = ngx.var.uri
	local remote_addr = ''
	if include_client_ip == 1 then
		remote_addr = ngx.var.remote_addr
	end
	if cdn_uri ~= "/crossdomain.xml" then
		local m, err = ngx.re.match(ngx.var.uri,"^(/)([a-zA-Z0-9]{32})([0-9]{10,})(/.+)")
		if m then
			if (ngx.shared.token_cache:get(ngx.var.remote_addr..m[2]) == nil) then
				if not customer_key or customer_key == "" then
					vcdn.return_error(403,'Invalid token1')
				else
					if m[4] and m[3] and m[2] then
						if ngx.re.find(m[4],"(m3u8|ts|vtt|mpd|m4s|f4m|abst|Seg[0-9]+-Frag[0-9]+|bootstrap)$") then
							local m1, err1 = ngx.re.match(m[4],"^(/.+)(/.+(m3u8|ts|vtt|mpd|m4s|f4m|abst|Seg[0-9]+-Frag[0-9]+)|bootstrap)$")
							if m1 then
								local cuturi = nil
								local m2, err2 = ngx.re.match(m1[1],"^(/.+)(/(Stream\\([0-9]{2}\\)|Stream\\([0-9]{2}\\)/Segment\\([0-9]{17}\\)|Stream\\(manifest_[0-9]{3,5}\\)|thvl[0-9]hd_[0-9]{4,7}|sbd-.*|mapper-.*|cdnkey-.*|.*-thvli-.*|.*-omai-.*))")
								if m2 then
									cuturi = m2[1]
								else
									cuturi = m1[1]
								end	
								if ngx.md5(remote_addr..":"..customer_key..":"..m[3]..":"..cuturi) ~= m[2] then
									vcdn.return_error(403,'Invalid token2')
								elseif m[3]+0 < ngx.time() then
									vcdn.return_error(403,'Invalid ttl1')
								end
							else
								if err1 then
									return ngx.exit(500)
								end
								vcdn.return_error(403,'Invalid token3')
							end
						else
							if ngx.md5(remote_addr..":"..customer_key..":"..m[3]..":"..m[4]) ~= m[2] then
								vcdn.return_error(403,'Invalid token4')
							elseif m[3]+0 < ngx.time() then
								vcdn.return_error(403,'Invalid ttl2')
							end
						end
					end
				end
			else
				return true
			end
		else 
			if err then
				return ngx.exit(500)
			end
			vcdn.return_error(403,'Invalid token5')
		end
		ngx.ctx.aka_request_path=m[4]
		ngx.shared.token_cache:set(ngx.var.remote_addr..m[2],1,1800)		
	end
	return true
end

-- return http code with messages
function vcdn.return_error(http_code,msg)
    ngx.header['X-Msg'] = msg
    return ngx.exit(http_code)
end

-- check Channels existed in list?
function vcdn.checkChannel(customerId,cdnId,uri)
	local channelList = require(customerId..".channelList."..string.gsub(cdnId,"%.","_").."_channelList")
	local channelName = ngx.re.match(uri,"^/([^/]+)")[1]
	if (channelList[channelName]) then
		return true
	else
		vcdn.return_error(403,'channel not permit:'..channelName)
	end
end

return vcdn