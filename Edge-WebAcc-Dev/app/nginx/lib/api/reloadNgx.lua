local cmd = require("os").execute
local utils = require("utils")
local resty_signal = require("resty.signal")
local gitPass = "REDACTED_GIT_PASSWORD"

local function pullGit()
	return cmd("sshpass -p '"..gitPass.."' git --git-dir "..utils.defaultVal("ngx_path")..".git --work-tree ".. utils.defaultVal("ngx_path").." pull")
end

local res, type, code = pullGit()
ngx.log(ngx.ERR, res, type,code)
if (code == 0) then
	local ngxPid = utils.readFile(utils.defaultVal("ngx_path").."logs/nginx.pid")
	local ok, err = resty_signal.kill(tonumber(ngxPid), "HUP")
	if not ok then
		ngx.log(ngx.ERR, "failed to kill process of pid ", ngxPid, ": ", err)
		return
	end
end