local wa = require ("resty.vcdn.wa")

--local uri = ngx.re.sub(ngx.var.originurl, "http(s)?:/", "http$1://", "o")
local uri = ngx.var.request_uri
local res = ngx.location.capture("/proxy/"..uri)
wa.logdebug(uri)
wa.logdebug(res.status)
if res.status ~= 200 then
	ngx.status = 404
    ngx.header["content-type"] = "plaintext"
    -- ngx.print("Origin is not response the image.")
    ngx.print(res.status)
    ngx.exit(404)
end
local main = wa.load_image_from_blob(res.body)
--main:quality(10)
--main:resize_compatible()
wa.logdebug(ngx.var.http_accept)
--main:convert_webp()
ngx.print(main:get_blob_webp_compatible())
ngx.exit(200)
