local vcdn = {}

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

function vcdn.sbdtoken(include_client_ip,customer_key)
	local cdn_uri = ngx.var.uri
	local remote_addr = ''
	if include_client_ip == 1 then
		remote_addr = ngx.var.remote_addr
	end
	if cdn_uri ~= "/crossdomain.xml" then
		local m, err = ngx.re.match(ngx.var.uri,"^(/)([a-zA-Z0-9]{32})([0-9]{10,})(/.+)")
		if m then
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
			if err then
				return ngx.exit(500)
			end
			vcdn.return_error(403,'Invalid token5')
		end
		ngx.ctx.aka_request_path=m[4]
		return true
	end
end

function vcdn.return_error(http_code,msg)
    ngx.header['X-Msg'] = msg
    return ngx.exit(http_code)
end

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