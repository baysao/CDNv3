local _M = {}
local libjpeg = require('resty.libjpeg.jpeg')
local width = 0
local height = 0
local function getImgSize(imgBody)
	if (width == 0 or height == 0) then
		local imgInfo = libjpeg.load_blob(imgBody,true)
		width = imgInfo.w
		height = imgInfo.h
		imgInfo:free()
	end	
end

local function setDecodeConfig(setting, value)
	libjpeg.decode[setting] = value
end

local function setResize(scaleWidth,scaleHeight)
	local max_height = 0
	if (scaleWidth == nil and scaleHeight == nil) or (scaleWidth == -1 and scaleHeight == -1) then
        max_height = 1080
    else
        if scaleHeight == nil or scaleHeight == -1 then
            wratio = scaleWidth/width
            scaleHeight = height*wratio
        end
        if scaleHeight > height then
            scaleHeight = height
        end
        max_height = scaleHeight
    end
	setDecodeConfig("scale_num",max_height)
    setDecodeConfig("scale_denom",height) 
end

local function load_blob(imgBody,scaleWidth,scaleHeight)
	getImgSize(imgBody)
	setResize(scaleWidth,scaleHeight)
	return libjpeg.load_blob(imgBody)
end

local function compress(img)
	img.bmp = {}
	img.bmp.format = "rgba8"
	img.bmp.data = img.raw_rgba_pixels

	img.bmp.w = img.width
	img.bmp.h = img.height
	img.bmp.stride = img.stride or (img.width * 4)
	if img.scaled_width or img.scaled_height then
		img.decode = {}
		img.decode.scale_num = img.height
		img.decode.scale_denom = img.scaled_height
	end
	img.bmp.size = img.bmp.h * img.bmp.stride
	return libjpeg.save(img)
end

_M.compress = compress
_M.load_blob = load_blob
return _M