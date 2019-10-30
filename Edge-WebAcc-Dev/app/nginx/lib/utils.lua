local utils = {}
--- function create dir with recussive
local lfs = require("lfs")
local path = require("path")
local io = require("io")
local os = require("os")
local function mkdir(path)
    if (lfs.attributes(path) == nil) then
        mkdir(string.gsub(path,"/[^/]+/?$",""))
        return lfs.mkdir(path)
    end
    return true
end
local function rm( filePath )
    return path.remove(filePath)
end
local function isExisted(path)
    return lfs.attributes(path)
end
--- function remove dir
local function rmdir(p)
    path.each(path.join(p,"*"), function(P)
        path.remove(P)
    end,{
        param = "f";   -- request full path
        delay = true;   -- use snapshot of directory
        recurse = true; -- include subdirs
        reverse = true; -- subdirs at first
    })
    path.remove(p)
end

--- function write data to file
local function writeFile(path,data)
    local file = io.open(path, "w")
    file:write(data)
    file:close()
end
local function updateFile(path,data)
    local file = io.open(path, "a")
    file:write(data)
    file:close()
end

local function readFile(path)
    local file = io.open(path,"rb")
    local data = file:read("*all")
    file:close()
    return data
end

--- Convert a lua table into a lua syntactically correct string
local function table_to_string(tbl)
    local result = "{"
    for k, v in pairs(tbl) do
        -- Check the key type (ignore any numerical keys - assume its an array)
        if type(k) == "string" then
            result = result.."[\""..k.."\"]".."="
        end

        -- Check the value type
        if type(v) == "table" then
            result = result..table_to_string(v)
        elseif type(v) == "boolean" then
            result = result..tostring(v)
        else
            result = result.."\""..v.."\""
        end
        result = result..","
    end
    -- Remove leading commas from the result
    if result ~= "" then
        result = result:sub(1, result:len()-1)
    end
    return result.."}"
end

--- Get Default Global Values
local function defaultVal(val)
    local valArray = {
--        ["generatedPath"] = "/app/sites/solacdn/sites/solacdn/cdn/nginx/",
        ["generatedPath"] = "/app/nginx/",
--        ["akamaiNgxPath"] = "/app/sites/solacdn/sites/solacdn/confGenerator/akamaiNginx",
        ["akamaiNgxPath"] = "/app/nginx/akamaiNginx",
		["ngx_path"] = "/app/nginx/",
        ["nodePath"] = "/app/asdf/installs/nodejs/10.15.2/bin/node"
    }
    return valArray[val]
end

local function splitString(str,delimiter)
    local result = { }
    local from  = 1
    local delim_from, delim_to = string.find( str, delimiter, from  )
    while delim_from do
        table.insert( result, string.sub( str, from , delim_from-1 ) )
        from  = delim_to + 1
        delim_from, delim_to = string.find( str, delimiter, from  )
    end
    table.insert( result, string.sub( str, from  ) )
    return result
end

local function makeLua(generatedPath,outputName, srcName, type)
   os.execute(defaultVal("akamaiNgxPath").." luapath="..generatedPath..outputName..".lua src="..generatedPath..srcName..".json type="..type)
   -- os.execute("/build/openresty/luajit/bin/luajit -b "..generatedPath..outputName..".lua.s "..generatedPath..outputName..".lua")
   -- path.remove(generatedPath..outputName..".lua.s")
end

utils.mkdir = mkdir
utils.rm = rm
utils.rmdir = rmdir
utils.isExisted = isExisted
utils.writeFile = writeFile
utils.updateFile = updateFile
utils.readFile = readFile
utils.table_to_string = table_to_string
utils.defaultVal = defaultVal
utils.splitString = splitString
utils.makeLua = makeLua

return utils
