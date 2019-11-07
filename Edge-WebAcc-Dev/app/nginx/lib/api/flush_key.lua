local cdnhost = ngx.var.arg_cdnhost or nil
if cdnhost then
	local dicti = ngx.shared[cdnhost .. "_pattern"]
	ngx.say(dicti:flush_all())
	local dictv = ngx.shared[cdnhost .. "_version"]
	ngx.say(dictv:flush_all())
	ngx.print('{"code": 200, "errorMsg": "Flush all done."}')
	return ngx.exit(200)
else
	ngx.status = 400
	ngx.say('{"code": 400, "errorMsg": "Missing param."}')
	return ngx.exit(400)
end