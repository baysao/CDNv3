local originName = string.gsub(ngx.req.get_headers()["aka_origin_host"],"%.","_")
local origin = require(ngx.req.get_headers()["customerid"]..".origin_conf."..originName)
origin.run()
