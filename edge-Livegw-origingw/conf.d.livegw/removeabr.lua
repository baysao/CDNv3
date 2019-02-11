---- on_unpublish live packaging phase
-- read body of on_publish
ngx.req.read_body()
local json = require("cjson")
local body_json = json.decode(ngx.req.get_body_data())

-- build data template
local postdata = 
[[{"customerid":"]]..body_json["app"]..[[",]]..
[["action":"delete",
"masterplaylistname":"index.m3u8",
"streams":[
]] .. [[{]]..[["name":"]]..body_json["stream"]..[["}]}]]

-- remove masterplaylist by API
local http = require "resty.http"
local httpc = http.new()
res, err = httpc:request_uri("http://127.0.0.1:9999/abrbuilder", {
	method = "POST",
	headers = {
          ["Content-Type"] = "application/json",
        },
	body = postdata
})
ngx.print(0)