local http = require "resty.http"
local httpc = http.new()
httpc:connect("127.0.0.1", ngx.var.server_port)
local uri = ngx.var.request_uri
local res, err = httpc:request({
          path = "/proxy"..uri,
		  headers = ngx.req.get_headers()
      })
local defaultQuality = 30
local defaultSpeed = 10

if res.status ~= 200 then
	ngx.status = 404
    ngx.header["content-type"] = "plaintext"
    ngx.print("Origin is not response the image: "..res.status)
	http:close()
    ngx.exit(404)
end

local resData = res:read_body()
http:close()

local function getImgType(sixteenFirstByte)
	local imgTypes = {
		["jpeg"] = "^\255\216",
		["png"] = "^\137PNG\13\10\26\10",
		["webp"] = "WEBPVP8",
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
		-- ["^GIF8[7,9]a"]          = "gif",
		}
	for type,magicByte in pairs(imgTypes) do
		if (string.find(sixteenFirstByte,magicByte)) then
			return type
		end
	end
	return nil
end

local function imgProcess(srcImgType,destImgType,imgBody)
	local scaleWidth = -1
	local scaleHeight = -1
	if ngx.var.ua_device == "mobile" or ngx.var.ua_device == "tablet" then
		scaleWidth = -1
		scaleHeight = 720
	else
		scaleWidth = -1
		scaleHeight = 1080
    end
	local imgCompressed = ""
	local imgSrcObj = require("resty.vcdn."..srcImgType)
	local img = imgSrcObj.load_blob(imgBody,scaleWidth,scaleHeight)
	img.compress.quality = defaultQuality
	img.compress.speed = defaultSpeed
	if (srcImgType == destImgType) then
		imgCompressed = img:get_blob()
	else
		local imgDestObj = require("resty.vcdn."..destImgType)
		imgCompressed = imgDestObj.compress(img)
		ngx.header["content-type"] = "image/"..destImgType
	end
	img:free()
	return imgCompressed
end

local imgType = getImgType(string.sub(resData,1,16))
if (imgType) then
	if ngx.var.webp_compatible == "true" then
		ngx.print(imgProcess(imgType,"webp",resData))
	else
		ngx.print(imgProcess(imgType,imgType,resData))
	end
	resData = nil
	ngx.exit(200)
end
ngx.exit(404)
