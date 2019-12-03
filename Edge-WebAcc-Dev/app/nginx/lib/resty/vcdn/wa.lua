local _M = {
    name = "vCDN Web Acceleration"
}

local isDEBUG = false

--------------Include Library-------------------
local libpng = require ("resty.pngquant.png")
local libjpeg = require('resty.libjpeg.jpeg')
local libwebp = require('resty.libwebp.webp')
local inspect = require('inspect')
--------------/Include Library------------------

--------------Define Variables------------------
local TYPE_MAP = {}
local TYPESHEET = nil
local datatest = nil
local data_img = nil
--------------/Define Variables-----------------

--------------Declare Functions-----------------
local function logdebug(msg)
    if not isDEBUG then return; end
    if msg == nil then msg = "<<<<<<<NIL MA CHA>>>>>>" end
    ngx.log(ngx.ERR,"\n\n]]]\t"..inspect(msg).."\n\n")
end
local function split(s, delimiter)
    if s == true then return "" end
    result = {};
    for match in (s..delimiter):gmatch("(.-)"..delimiter) do
        table.insert(result, match);
    end
    return result;
end
local function get_size_png (s, p)
    local a, b, c, d = s:byte(p, p + 3)
    return a * 16777216 + b * 65536 + c * 256 + d
end
local function resize( i, width, height )
    logdebug("Scale resolution function.")
    if (width == nil and height == nil) or (width == "-1" and height == "-1") then
        logdebug("Re-set resolution down to Full HD")
		-- if (data_img == nil) then
			-- TYPESHEET["getSize"](datatest)
		-- end
        -- width = data_img[TYPESHEET["width"]]
        -- height = data_img[TYPESHEET["height"]]
		height = TYPESHEET["getSize"](datatest, TYPESHEET["height"])
        width = TYPESHEET["getSize"](datatest, TYPESHEET["width"])
		logdebug("width=" .. width)
        logdebug("height=" .. height)
        local ratio = nil
        max_height = 1080
        origin_height = tonumber(height)
        if height > max_height then
            ratio = height/max_height
            height = max_height
            width = width / ratio
        else
            return i
        end
    else
        logdebug("width/height not nil.")
        origin_height = TYPESHEET["getSize"](datatest, TYPESHEET["height"])
        origin_width = TYPESHEET["getSize"](datatest, TYPESHEET["width"])
		-- if (data_img == nil) then
			-- TYPESHEET["getSize"](datatest)
		-- end
        -- origin_width = data_img[TYPESHEET["width"]]
        -- origin_height = data_img[TYPESHEET["height"]]
        if width == nil or width == "-1" then
            hratio = height/origin_height
            width = origin_width*hratio
        end
        if height == nil or height == "-1" then
            wratio = width/origin_width
            height = origin_height*wratio
        end
        if tonumber(height) > origin_height then
            height = origin_height
        end
        if tonumber(width) > origin_width then
            width = origin_width
        end
        max_height = tonumber(height)
    end

    logdebug("Scale input is pass nil check.")
    if TYPESHEET["type"] ~= "image/png" then
        logdebug("... isnot a PNG ...")
        if TYPESHEET["type"] == "image/jpeg" then
            logdebug("new height="..max_height)
            logdebug("origin height="..origin_height)
            TYPESHEET["callFunc"]("decode",{"scale_num", max_height})
            TYPESHEET["callFunc"]("decode",{"scale_denom", origin_height})
        else
            TYPESHEET["callFunc"]("decode",{"scaled_width", tonumber(width)})
            TYPESHEET["callFunc"]("decode",{"scaled_height", tonumber(height)})
        end
    else
        logdebug("... is a PNG ...")
        i.scaled_width = tonumber(width)
        i.scaled_height = tonumber(height)
        logdebug(i)
    end
    return i
end
local function convert( i, newt )
    logdebug("Convert image to '"..newt.."' function.")
    if newt == "webp" then
        return libwebp.compress(i)
    elseif newt == "png" then
        return libpng.compress(i)
    elseif newt == "jpeg" or newt == "jpg" then
        i.bmp = {}
        i.bmp.format = "rgba8"
        i.bmp.data = i.raw_rgba_pixels

        i.bmp.w = i.width
        i.bmp.h = i.height
        i.bmp.stride = i.stride or (i.width * 4)
        if i.scaled_width or i.scaled_height then
            i.decode = {}
            i.decode.scale_num = i.height
            i.decode.scale_denom = i.scaled_height
        end
        i.bmp.size = i.bmp.h * i.bmp.stride
        i.compress.outfile = nil
        logdebug("before convert to jpg:::;")
        logdebug(i)
        return libjpeg.save(i)
    else
        return nil
    end
end
--------------/Declare Functions-----------------

--------------OUTAPI-------------
local function load_image_from_blob( imgbody )
    datatest = imgbody
    logdebug(datatest)
    for pattern, datafrmt in pairs(TYPE_MAP) do
        if datatest:find(pattern) then
            TYPESHEET = datafrmt
        end
    end
    if not TYPESHEET then
        ngx.status = 501
        ngx.header["content-type"] = "plaintext"
        ngx.print("IMG type is not supported yet.")
        ngx.exit(501)
    end

    logdebug("body size"..#imgbody)
    logdebug("Tim thay dinh dang: " .. TYPESHEET["type"])
    logdebug("body size"..#imgbody)
    -- return TYPESHEET;
    ----------subfunct-----------
    local img = {}
    local flagCon = nil
    local flagQu = nil
    local flagRe = nil
    local function resize_compatible( w , h )
        if w == nil then w = "-1" end
        if h == nil then h = "-1" end
        flagRe = w..":"..h
    end
    local function quality(q )
        flagQu = q
    end
    local function convert_webp()
        flagCon = "webp"
    end
    ----------/subfunct----------
    ----------processfunc----------
    local function get_blob()
        logdebug("get_blob funct")
        logdebug(flagRe)
        logdebug(flagCon)
        logdebug(flagQu)
        if flagRe then
            local r = split(flagRe,":")
            if TYPESHEET["type"] ~= "image/png" then
                resize(img,r[1],r[2])
                img = TYPESHEET["callFunc"]("load_blob",imgbody)
            else
                img = TYPESHEET["callFunc"]("load_blob",imgbody)
                img = resize(img,r[1],r[2])
            end
            
        else
            if TYPESHEET["type"] ~= "image/png" then
                resize(img)
                img = TYPESHEET["callFunc"]("load_blob",imgbody)
            else
                img = TYPESHEET["callFunc"]("load_blob",imgbody)
                img = resize(img)
            end
        end
        if flagQu then
            img.compress.quality = tonumber(flagQu)
            img.compress.speed = 10
        end
        if flagCon then
            local imgConvert = convert(img, flagCon)
			img.free()
			return imgConvert
        else
            logdebug(img)
            -- ngx.print(img:get_blob())
            -- return TYPESHEET["callFunc"]("compress",img)
			local imgCompressed = TYPESHEET["callFunc"]("compress",img)
			img.free()
			return imgCompressed
        end
    end
    local function get_blob_compatible()
        logdebug("blob compatible function")
        if ngx.var.ua_device == "mobile" or ngx.var.ua_device == "tablet" then
            if flagRe == nil or flagRe == "-1:-1" then flagRe = "-1:720" end
        else
            if flagRe == nil or flagRe == "-1:-1" then flagRe = "-1:1080" end
        end
        if flagQu == nil then 
            flagQu = 30
            logdebug("flagQu is set to 30") 
        end
        return get_blob()
    end
    local function get_blob_webp_compatible()
        logdebug(ngx.var.http_accept_encoding)
        if ngx.var.webp_compatible == "true" then
            flagCon = "webp"
			ngx.header["content-type"] = "image/webp"
            if flagQu == nil then 
                flagQu = 30
                logdebug("flagQu is set to 10") 
            end
            logdebug("WEBP ne!!")
        end
        return get_blob_compatible()
    end
    ----------/processfunc---------
    local _F = {}
    _F.resize_compatible = resize_compatible
    _F.quality = quality
    _F.convert_webp = convert_webp
    _F.get_blob = get_blob
    _F.get_blob_compatible = get_blob_compatible
    _F.get_blob_webp_compatible = get_blob_webp_compatible
    return _F
end
--------------/OUTAPI------------

--------------Init Variable Function-------------
TYPE_MAP = {
    -- ["^GIF8[7,9]a"]          = "gif",
    ["^\255\216"]            = {
                                    type = "image/jpeg",
                                    getSize = function(s,p)
                                        if not data_img then
											data_img = {}
                                            local imgInfo = libjpeg.load_blob(s,true)
											data_img["w"] = imgInfo.w
											data_img["h"] = imgInfo.h
											imgInfo.free()
                                        end
                                        -- logdebug("jpeg lib ne:::")
                                        -- logdebug(jpg[p])
                                        return data_img[p]
                                    end,
                                    width = "w",
                                    height = "h",
                                    callFunc = function(f,v)
                                        if f == "decode" then
                                            libjpeg.decode[v[1]] = v[2]
                                        elseif f == "compress" then
                                            return libjpeg["save"](v)
                                        else
                                            return libjpeg[f](v)
                                        end
                                    end
                                },
    ["^\137PNG\13\10\26\10"] = {
                                    type = "image/png",
                                    getSize = function(s,p)
                                        return get_size_png(s,p) 
                                    end,
                                    width = 17,
                                    height = 21,
                                    callFunc = function(f,v)
                                        if f == "decode" then
                                            -- libpng.decode[v[1]] = v[2]
                                        else
                                            return libpng[f](v)
                                        end
                                    end
                                },
    ["WEBPVP8"]              = {
                                    type = "image/webp",
                                    getSize = function(s,p)
                                        if not data_img then
                                            data_img = libwebp.load_blob(s,true)
                                        end
                                        return data_img[p]
                                    end,
                                    width = "width",
                                    height = "height",
                                    callFunc = function(f,v)
                                        if f == "decode" then
                                            libwebp.decode[v[1]] = v[2]
                                        else
                                            return libwebp[f](v)
                                        end
                                    end
                                },
    -- ["^P[1-7]"]              = "pnm",   -- also XVpics
    -- ["#define%s+%S+%s+%d+"]  = "xbm",
    -- ["/%* XPM %*/"]          = "xpm",
    -- ["^MM%z%*"]              = "tiff",
    -- ["^II%*%z"]              = "tiff",
    -- ["^BM"]                  = "bmp",
    -- ["^8BPS"]                = "psd",
    -- ["^PCD_OPA"]             = "pcd",
    -- ["^[FC]WS"]              = "swf",
    -- ["^\138MNG\13\10\26\10"] = "mng",
    -- ["^gimp xcf "]           = "xcf",   -- TODO - usually gziped
}
--------------/Init Variable Function------------





_M.main = main
_M.load_image_from_blob = load_image_from_blob
_M.logdebug = logdebug
return _M