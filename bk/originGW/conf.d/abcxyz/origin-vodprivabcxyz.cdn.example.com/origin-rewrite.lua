local private_zone = {
["VNPT-NTL"]=true,
["VT-HL"]=true
}
local hostname = require 'hostname'
-- ngx.say(string.match(hostname(),"([^-]+-[^-]+)-.*"))
if private_zone[string.match(hostname(),"([^-]+-[^-]+)-.*")] then
	ngx.req.set_uri("/privatenetwork"..ngx.var.request_uri, true)
end