---- on_publish live packaging phase
local livegwAPIPort = "1985"

-- read body of on_publish
ngx.req.read_body()
local json = require("cjson")
local body_json = json.decode(ngx.req.get_body_data())

-- call API to get stream info
local http = require "resty.http"
local httpc = http.new()
local res, err = httpc:request_uri("http://"..body_json["ip"]..":"..livegwAPIPort.."/api/v1/streams/", {
method = "GET"
})

-- check response data is ok
if not res then
	ngx.say("failed to request: ", err)
	ngx.exit(404)
end

-- parse response data from API
local streamdata = json.decode(res.body)

-- build data template
local tempdata = 
[[{"customerid":"]]..body_json["app"]..[[",]]..
[["action":"append",
"masterplaylistname":"index.m3u8",
"streams":[
]]
local postdata=""
for k,v in pairs(streamdata["streams"])
do
	if v["publish"]["active"] and v["name"] == body_json["stream"] and v["app"] == body_json["app"] then
		postdata=[[{]]..[["name":"]]..body_json["stream"]..[[",]]..
		[["width":]]..v["video"]["width"]..[[,]]..
		[["height":]]..v["video"]["height"]..[[,]]..
		[["bitrate":]]..(v["content_bitrate"]*1024)..
		[[}]]
		break
	end
end
postdata=tempdata..postdata..
[[]}]]
print(postdata)
-- create masterplaylist by API
res, err = httpc:request_uri("http://127.0.0.1:9999/abrbuilder", {
	method = "POST",
	headers = {
          ["Content-Type"] = "application/json",
        },
	body = postdata
})
ngx.print(0)