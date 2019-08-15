local vcdn = {}

function vcdn.return_error(http_code,msg)
    ngx.header['X-Msg'] = msg
    return ngx.exit(http_code)
end

return vcdn