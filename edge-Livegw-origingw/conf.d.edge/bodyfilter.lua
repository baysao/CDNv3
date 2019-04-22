local data = ngx.arg[1]
data = ngx.re.gsub(data,"\\.(m3u8|ts)\\\n?",".$1?"..ngx.var.args.."\n")
ngx.arg[1]=data
ngx.arg[2]=true
