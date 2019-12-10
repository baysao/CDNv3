local _M = {}
local libwebp = require('resty.libwebp.webp')
local width = 0
local height = 0
local function getImgSize(imgBody)
	if (width == 0 or height == 0) then
		local imgInfo = libwebp.load_blob(imgBody,true)
		width = imgInfo.width
		height = imgInfo.height
	end	
end

local function setDecodeConfig(setting, value)
	libwebp.decode[setting] = value
end

local function setResize(scaleWidth,scaleHeight)
	local max_height = 0
	if (scaleWidth == nil and scaleHeight == nil) or (scaleWidth == -1 and scaleHeight == -1) then
        max_height = 1080
        if height > max_height then
            local ratio = height/max_height
            scaleHeight = max_height
            scaleWidth = width / ratio
        end
    else
		local ratio = 0
        if scaleHeight == nil or scaleHeight == -1 then
            ratio = scaleWidth/width
            scaleHeight = height*ratio
        elseif scaleWidth == nil or scaleWidth == -1 then
            ratio = scaleHeight/height
            scaleWidth = width*ratio
		end
        if scaleHeight > height then
            scaleHeight = height
        end
		if scaleWidth > width then
            scaleWidth = width
        end
    end
	setDecodeConfig("scaled_width",scaleWidth)
    setDecodeConfig("scaled_height",scaleHeight) 
end

local function load_blob(imgBody,scaleWidth,scaleHeight)
	getImgSize(imgBody)
	setResize(scaleWidth,scaleHeight)
	return libwebp.load_blob(imgBody)
end

local function compress(img)
	return libwebp.compress(img)
end

_M.compress = compress
_M.load_blob = load_blob
return _M