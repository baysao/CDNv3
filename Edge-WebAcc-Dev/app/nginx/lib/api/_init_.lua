local _init_ = {
    ["type"] = "cdn"
}
--- local function create OriginGW config for Web Accelerator only
local function originGWWebAcc(data)
    local utils = require("utils")
    --- Origin Folder
    local generatedPath = utils.defaultVal("generatedPath").."conf.d.origingw/customer/"..data["customerId"].."/origin-"..data["cdnDomain"].."/"
    utils.mkdir(generatedPath)
    --- OriginGW Nginx Conf
    --- generate init upstream, proxy_next_upstream config
    local proxy_next_upstream = "proxy_next_upstream error timeout invalid_header"
    local upstreamsHttp = "upstream upstreams_"..data["cdnDomain"].."http{\n"
    local upstreamsHttps = "upstream upstreams_"..data["cdnDomain"].."https{\n"
    local httpPort = 80
    local httpsPort = 443
    local svrRowhttp = ''
    local svrRowhttps = ''

    --- search http/https Origin port configure
    for _,behavior in ipairs(data["rules"]["behaviors"]) do
        if (behavior["name"] == "origin") then
            if (behavior["httpPort"] ~= nil) then
                httpPort = behavior["httpPort"]
            end
            if (behavior["httpsPort"] ~= nil) then
                httpsPort = behavior["httpsPort"]
            end
            break
        end
    end

    --- search behavior originWebAcc in rules
    for _,behavior in ipairs(data["rules"]["behaviors"]) do
        if (behavior["name"] == "originWebAcc") then
            for _, v in ipairs(behavior["options"]["failoverErrorCode"]) do
                proxy_next_upstream = proxy_next_upstream .. " http_"..v
            end

            for oriIP, oriData in pairs (behavior["options"]["upstreams"]) do
                if (tonumber(oriData["priority"]) == 0) then
                    svrRowhttp = "server "..oriIP..":"..httpPort.." fail_timeout=15s max_fails=3"
                    svrRowhttps = "server "..oriIP..":"..httpsPort.." fail_timeout=15s max_fails=3"
                else
                    svrRowhttp = "server "..oriIP..":"..httpPort.." fail_timeout=15s max_fails=3 weight="..oriData["priority"]
                    svrRowhttps = "server "..oriIP..":"..httpsPort.." fail_timeout=15s max_fails=3 weight="..oriData["priority"]
                end
                if (oriData["status"] == "inactive") then
                    svrRowhttp = svrRowhttp .. " down;\n"
                    svrRowhttps = svrRowhttps .. " down;\n"
                else
                    if (tonumber(oriData["priority"]) == 0) then
                        svrRowhttp = svrRowhttp .. " backup;\n"
                        svrRowhttps = svrRowhttps .. " backup;\n"
                    else
                        svrRowhttp = svrRowhttp .. ";\n"
                        svrRowhttps = svrRowhttps .. ";\n"
                    end
                end
                upstreamsHttp = upstreamsHttp..svrRowhttp
                upstreamsHttps = upstreamsHttps..svrRowhttps
            end
            if (behavior["options"]["lbType"] == "lc") then
                upstreamsHttp = upstreamsHttp .. "least_conn;\n"
                upstreamsHttps = upstreamsHttps .. "least_conn;\n"
            elseif (behavior["options"]["lbType"] == "iph") then
                upstreamsHttp = upstreamsHttp .. "ip_hash;\n"
                upstreamsHttps = upstreamsHttps .. "ip_hash;\n"
            end
            break
        end
    end

    --- complete string config
    proxy_next_upstream = proxy_next_upstream .. ";"
    upstreamsHttp = upstreamsHttp .. "}\n"
    upstreamsHttps = upstreamsHttps .. "}\n"

    --- compine config
    local originConf = upstreamsHttp..upstreamsHttps..'server{'..proxy_next_upstream.."\n"..
            'server_name origin-'..data["cdnDomain"]..";"..
            'include conf.d/include/seg1-origin-web.conf;}'
    utils.writeFile(generatedPath.."origin-"..data["cdnDomain"]..".conf",originConf)
end

function _init_.run(resourceInfo)
    originGWWebAcc(resourceInfo)
    local generate = require("api.".._init_["type"].."."..resourceInfo["cdnType"])
    generate.generate(resourceInfo)
end
return _init_
