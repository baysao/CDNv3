local _web = {}
local utils = require("utils")
local generatedPath = utils.defaultVal("generatedPath")

--- tlsVersion template list
local tlsVer = {
    ["TLS 1.0"] = "ssl_protocols TLSv1 TLSv1.1 TLSv1.2 TLSv1.3;\n",
    ["TLS 1.1"] = "ssl_protocols TLSv1.1 TLSv1.2 TLSv1.3;\n",
    ["TLS 1.2"] = "ssl_protocols TLSv1.2 TLSv1.3;\n",
    ["TLS 1.3"] = "ssl_protocols TLSv1.3;\n",
}

--- private function template build nginx Json file
local function buildNgxJson(data)
    local certPath = ""
    local brotliEnable = ""
    local tlsVersion = ""
    if (data["sslId"] == "default") then
        certPath = "conf.d/ssl/cdncert"
    else
        certPath = 'conf.d.edge/customer/'..data["customerId"]..'/ssl/'..data["sslId"]
    end
    --- check brotli config
    for _,behavior in ipairs(data["rules"]["behaviors"]) do
        if (behavior["name"] == "brotli") then
            if (behavior["options"]["enabled"] == true) then
                brotliEnable = "include conf.d/include/seg3-brotli.conf;\n"
            end
            break
        end
    end

    --- check tlsVersion
    for _,behavior in ipairs(data["rules"]["behaviors"]) do
        if (behavior["name"] == "minimumTls") then
            tlsVersion = tlsVer[behavior["options"]["tlsVersion"]]
            break
        end
    end

    local ngxJson = 'lua_shared_dict '..data["cdnDomain"]..' 1m;\n'..
            'server {\n'..
            'include conf.d/include/seg1-http.conf;\n'..
            'server_name '..data["cdnDomain"]..';\n'..
            'ssl_certificate conf.d/ssl/cdncert.crt;\n'..
            'ssl_certificate_key conf.d/ssl/cdncert.key;\n'..
            tlsVersion..
            'location / {\n'..
            "set $cdnId '"..data["cdnDomain"].."';\n"..
            "set $customerId '"..data["customerId"].."';\n"..
            "include conf.d/include/seg2-web.conf;\n"..
            brotliEnable..
            '}\n'..
            '}\n'..
            'server {\n'..
            'include conf.d/include/seg1-http.conf;\n'..
            'server_name '..table.concat(data["cName"]," ")..';\n'..
            'ssl_certificate '..certPath..'.crt;\n'..
            'ssl_certificate_key '..certPath..'.key;\n'..
            tlsVersion..
            'location / {\n'..
            "set $cdnId '"..data["cdnDomain"].."';\n"..
            "set $customerId '"..data["customerId"].."';\n"..
            "include conf.d/include/seg2-web.conf;\n"..
            brotliEnable..
            '}\n'..
            '}'
    return ngxJson
end


--- private function template build nginx Config and write to file
local function buildNgxConf(data)
    local NgxConf = buildNgxJson(data)
    utils.writeFile(generatedPath..data["cdnDomain"]..".conf",NgxConf)
end

--- private function template build Lua Config and write to file
local function buildLuaConf(data)
    --- build Lua Json
--    local luaJson = buildLuaJson(data)
    local cjson = require("cjson")
    cjson.encode_empty_table_as_object("off")
    local luaJson = cjson.encode(data)
    --- write json data to file
    utils.writeFile(generatedPath.."rules.json",luaJson)
    --- run Akamai Nginx to build Lua Config
    utils.makeLua(generatedPath,"rules","rules","edge")
end

--- public function
function _web.generate(data)
    generatedPath = generatedPath.."conf.d.edge/customer/"..data["customerId"].."/"..data["cdnDomain"].."/"
    utils.mkdir(generatedPath)
    buildNgxConf(data)
    buildLuaConf(data)
end

return _web
