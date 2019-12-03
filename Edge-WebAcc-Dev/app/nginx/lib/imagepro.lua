local wa = require ("resty.vcdn.wa")
local http = require "resty.http"
local httpc = http.new()
httpc:connect("127.0.0.1", ngx.var.server_port)
local uri = ngx.var.request_uri
local res, err = httpc:request({
          path = "/proxy"..uri,
		  headers = ngx.req.get_headers()
      })
-- wa.logdebug(uri)
-- wa.logdebug(res.status)
if res.status ~= 200 then
	ngx.status = 404
    ngx.header["content-type"] = "plaintext"
    ngx.print("Origin is not response the image: "..res.status)
    ngx.exit(404)
end
local main = wa.load_image_from_blob(res:read_body())
http:close()
ngx.print(main.get_blob_webp_compatible())
ngx.exit(200)

