local resty_signal = require "resty.signal"
local utils = require("utils")
local ngxPid = utils.readFile(utils.defaultVal("ngx_path").."logs/nginx.pid")
local ok, err = resty_signal.kill(tonumber(ngxPid), "HUP")
if not ok then
    ngx.log(ngx.ERR, "failed to kill process of pid ", ngxPid, ": ", err)
    return
end