local cdnhost = ngx.var.arg_cdnhost or nil
local response = [[[]]
require "resty.core"
if cdnhost then
	response = response .. [[{"cdnhost":"]]..cdnhost..[[","patterns":[]]
	local dict = ngx.shared[cdnhost]
	local str = dict:get_keys(0)
	for k,pattern in pairs(str) do
		response = response .. [["{"pattern":""]]..pattern..[["","cache_version":"]]..dict:get(pattern)..[[","ttl":"]]..dict:ttl(pattern)..[[},]]
	end
	response = response .. "]}]"
	ngx.say(response)
	return ngx.exit(200)
else
	local dicts = ngx.shared
	for k in pairs(dicts) do
		response = response .. [[{"cdnhost":"]]..k..[[","patterns":[]]
		local dict = ngx.shared[k]
		local str = dict:get_keys(0)
		for k,pattern in pairs(str) do
			response = response .. [["{"pattern":""]]..pattern..[["","cache_version":"]]..dict:get(pattern)..[[","ttl":"]]..dict:ttl(pattern)..[[},]]
		end
		response = response .. "]},"
	end
	response = response .. "]"
	ngx.say(response)
	return ngx.exit(200)
end