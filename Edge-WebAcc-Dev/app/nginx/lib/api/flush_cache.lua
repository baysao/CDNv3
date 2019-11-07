local cjson = require("cjson")
local utils = require("utils")

local pathdb = utils.defaultVal("ngx_path").."dbcacheversion/"

-- if force_ttl = nil, use t.ttl
local force_ttl = 345600

local function responseMsg( errcode,msg )
	ngx.status = errcode
	ngx.header["content-type"] = "application/json"
	ngx.print('{"code": '..errcode..', "errorMsg": "'..msg..'"}')
	ngx.exit(errcode)
end

ngx.req.read_body()
local request_body = ngx.req.get_body_data()  
local t = cjson.decode(request_body)
local cache_version = ngx.shared[t.cdnDomain .. "_version"]
local function backupdict(key,val,ttl,type)
	if (not utils.isExisted(pathdb)) then
		utils.mkdir(pathdb)
	end
	-- type 2: newfile, clear old file
	-- type 1: update file
	local exp = tonumber(ttl) + os.time()
	key = tonumber(key) ~= nil and key or '"'..key..'"'
	val = tonumber(val) ~= nil and val or '"'..val..'"'
	local str = '{"key": '..key..', "val": '..val..', "exp": '..exp..'},'
	if type == 2 then
		utils.writeFile(pathdb..t.cdnDomain, str)
	else
		utils.updateFile(pathdb..t.cdnDomain, str)
	end
	return true
end
if t.cdnDomain and t.patterns and t.version and t.ttl then
	local dict = ngx.shared[t.cdnDomain .. "_pattern"]
	if not dict then
		responseMsg(404,"Flush cache failed. cdnDomain not existed in system.")
	end
	local index = dict:get("size") or 0
	t.ttl = force_ttl and force_ttl or tonumber(t.ttl)
	if t.type == "ALL" then
		t.type = "BEGIN"
		t.patterns = {"/"}
	end
	if ngx.re.match(t.type,"(BEGIN|CONTAIN|END)") then
		for _,p in pairs(t.patterns) do
			index = index + 1
			if ngx.re.match(t.type,"(BEGIN|CONTAIN)") and p == "/" then
				dict:flush_all()
				index = 1
			end
			if t.type == "BEGIN" then
				p = '^'..p
			elseif t.type == "END" then
				p = p..'$'
			end
			local pat_ins = dict:set(p,t.version,t.ttl) and backupdict(p,t.version,t.ttl,index == 1 and 2 or 1)
			local ind_ins = dict:set(index,p,t.ttl) and backupdict(index,p,t.ttl,1)
			local size_update = dict:set("size",index,0) and backupdict("size",index,0,1)
			if not pat_ins or not ind_ins or not size_update then
				local atpos = (pat_ins and "" or "[version]") .. (ind_ins and "" or "[index]") .. (size_update and "" or "[size]")
				responseMsg(403,'Flush cache failed with pattern=['..p..']. '..atpos)
			end
		end
		if cache_version then
			cache_version:flush_all()
		end
	elseif t.type == "URI" then
		for _,p in pairs(t.patterns) do
			local fixurl_ins = dict:set(p,t.version,t.ttl) and backupdict(p,t.version,t.ttl,1)
			if not fixurl_ins then
				responseMsg(403,'Flush cache failed with URI=['..p..'].')
			end
			if cache_version then
				local cupdate, cuperr = cache_version:set(p,t.version,t.ttl)
			end
		end
	else
		responseMsg(400,"Flush cache failed. Bad method type.")
	end
	responseMsg(200,"Flush cache successfully.")
else
	responseMsg(400, "Missing param.")
end