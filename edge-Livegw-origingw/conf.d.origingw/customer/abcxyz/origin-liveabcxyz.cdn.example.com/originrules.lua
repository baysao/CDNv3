local originName = string.gsub(ngx.req.get_headers()["aka_origin_host"],'\\.','_')
local origin = require("abcxyz.origin_conf."..originName)
origin.run()