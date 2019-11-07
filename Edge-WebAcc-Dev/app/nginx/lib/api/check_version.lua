local cdnhost = ngx.var.arg_cdnhost or nil
local showtype = ngx.var.arg_type or "default"
local response = [[[]]
require "resty.core"
if cdnhost then
	local dict = ngx.shared[cdnhost .. "_version"]
	response = response .. [[{"cdnhost":"]]..cdnhost..[[","patterns":[]]
	local str = dict:get_keys(0)
	if str == nil then
		ngx.say('{"code": 404, "msg": "Key not found."}')
		return ngx.exit(200)
	end
	local cancomma = false
	for k,pattern in pairs(str) do
			if cancomma then
				response = response..","
			end
			response = response .. [[{"pattern":"]]..pattern..[[","cache_version":]]..dict:get(pattern)..[[,"ttl":]]..dict:ttl(pattern)..[[}]]
			cancomma = true
	end
	response = response .. "]}]"
	ngx.say(response)
	return ngx.exit(200)
else
	local dicts = ngx.shared
	local flag = false
	for cdn,dict in pairs(dicts) do
		if ngx.re.match(cdn,"_version$") then
			if (flag) then
				response = response .. ","
			end
			response = response .. [[{"cdnhost":"]]..cdn..[[","patterns":[]]
			local str = dict:get_keys(0)
			local cancomma = false
			for k,pattern in pairs(str) do
				if cancomma then
					response = response..","
				end
				response = response .. [[{"pattern":"]]..pattern..[[","cache_version":]]..dict:get(pattern)..[[,"ttl":]]..dict:ttl(pattern)..[[}]]
				cancomma = true
			end
			response = response .. "]}"
			flag = true
		end
	end
	response = response .. "]"
	ngx.say(response)
	return ngx.exit(200)
end