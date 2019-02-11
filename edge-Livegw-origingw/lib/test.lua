function test_print()
	ngx.ctx.test="agfs"
	ngx.say(ngx.ctx.test.."---abc")
end