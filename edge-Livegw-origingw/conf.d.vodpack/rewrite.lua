local segduration = 10000
if ngx.req.get_headers()['segment_duration'] then
	segduration = ngx.req.get_headers()['segment_duration']
end

local m, err = ngx.re.match(ngx.var.uri,"^(/.+)?(/.+\\.smil)(/.+)")
if m then
	if m[1] ~= false then
		ngx.req.set_uri("/"..segduration..m[1]..ngx.re.gsub(m[3],'cdnkey-',""),true)
	else
		ngx.req.set_uri("/"..segduration..ngx.re.gsub(m[3],'cdnkey-',""),true)
	end
else
	ngx.req.set_uri("/"..segduration..ngx.var.uri,true)
end
