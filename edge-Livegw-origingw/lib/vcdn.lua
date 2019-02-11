local vcdn = {}

function vcdn.rtmpAuth(sys_username,sys_password,trustip,streamlist)
	-- Static code
	local trustdomain = "ingest.cdn.example.com"

	local checkdomain = string.match(ngx.ctx.tcurl,".*"..trustdomain..".*")
	if checkdomain == nil then
		ngx.exit(403)
	end

	if ngx.ctx.username ~= sys_username or ngx.ctx.password ~= sys_password then
		ngx.exit(403)
	end
	if trustip[ngx.ctx.clientip] == nil then
		ngx.exit(403)
	end

	if streamlist[ngx.ctx.streamname] == nil then
		ngx.exit(403)
	end
	ngx.print(0)

end

return vcdn