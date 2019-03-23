
-- local function mkdir with recursive
local function mkdir(path)
    local lfs = require("lfs")
    if (lfs.attributes(path) == nil) then
        mkdir(string.gsub(path,"/[^/]+/?$",""))
    end
    lfs.mkdir(path)
end

-- init variable
local masterplaylist = ""

-- read Post Data from API
ngx.req.read_body()
local postdata = ngx.req.get_body_data()

-- parser data
local json = require("cjson")
local body_json = json.decode(postdata)

-- check masterplaylist existed
if body_json["masterplaylistname"] == nil then
	body_json["masterplaylistname"] = "index.m3u8"
end

-- build masterplaylist path
local masterplaylist_path = "/dev/shm/"..body_json["customerid"].."/"..string.gsub(body_json["streams"][1]["name"],"@.*","").."/"..body_json["masterplaylistname"]

--open file masterplaylist
local file = io.open(masterplaylist_path,"r")

-- process Master Playlist base on Action
if body_json["action"] ~= "delete" then
	-- action = append && master playlist existed
	if body_json["action"] == "append" and file ~= nil then
		-- check stream existed in master playlist?
		if string.match(file:read("*all"),".*"..body_json["streams"][1]["name"]..".*") then
			file:close()
			ngx.exit(200)
		end
		masterplaylist= ""
		file = io.open(masterplaylist_path, "a")
	-- action = overwrite or masterplaylist not existed
	else
		masterplaylist= 
[[
#EXTM3U
#EXT-X-VERSION:3
]]
		file = io.open(masterplaylist_path, "w")
		if file == nil then
		-- file folder store hls of stream not existed. create it
			mkdir("/dev/shm/"..body_json["customerid"].."/"..string.gsub(body_json["streams"][1]["name"],"@.*",""))
			file = io.open(masterplaylist_path, "w")
		end
	end

	for k, v in pairs(body_json["streams"]) do
		masterplaylist=masterplaylist.."#EXT-X-STREAM-INF:PROGRAM-ID=1,".."BANDWIDTH="..v["bitrate"]..",RESOLUTION="..v["width"].."x"..v["height"].."\n"
		masterplaylist=masterplaylist..v["name"]..".m3u8\n"
	end
else
-- action = delete
	if file ~= nil then
		local tempstring = ""
		repeat
		  readline = file:read ("*l") -- read one line
			if readline then  -- if not end of file (EOF)
				if string.match(readline,".*STREAM.*") then
					tempstring = readline
				elseif string.match(readline,".*m3u8") then
					for k, v in pairs(body_json["streams"]) do
						if v["name"]..".m3u8" == readline then
							tempstring = nil
							break
						end
					end
					if tempstring then
						masterplaylist = masterplaylist..tempstring.."\n"..readline.."\n"
					end
				else				
					masterplaylist = masterplaylist .. readline.."\n"
				end
			end
		until not readline
		file = io.open(masterplaylist_path, "w")
	else
		ngx.exit(404)
	end
end
-- write masterplaylist
file:write(masterplaylist)
file:close()
ngx.exit(200)
