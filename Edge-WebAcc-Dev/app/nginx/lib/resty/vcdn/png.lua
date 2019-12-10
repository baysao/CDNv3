local _M = {}
local libpng = require ("resty.pngquant.png")
local width = 0
local height = 0
local function getImgSize(imgBody)
	-- width = 17, byte position
	-- height = 21, byte position
	local a, b, c, d = imgBody:byte(17, 17 + 3)
    width = a * 16777216 + b * 65536 + c * 256 + d
	local a, b, c, d = imgBody:byte(21, 21 + 3)
    height = a * 16777216 + b * 65536 + c * 256 + d
end

local function setDecodeConfig(setting, value)
	libpng.decode[setting] = value
end

local function setResize(img,scaleWidth,scaleHeight)
	local max_height = 0
	if (scaleWidth == nil and scaleHeight == nil) or (scaleWidth == -1 and scaleHeight == -1) then
        max_height = 1080
        if height > max_height then
            local ratio = height/max_height
            scaleHeight = max_height
            scaleWidth = width / ratio
        else
            return img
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
	img.scaled_width = scaleWidth
	img.scaled_height = scaleHeight
	return img
end

local function load_blob(imgBody,scaleWidth,scaleHeight)
	getImgSize(imgBody)
	local img = libpng.load_blob(imgBody)
	return setResize(img,scaleWidth,scaleHeight)
end

local function compress(img)
	return libpng.compress(img)
end

_M.compress = compress
_M.load_blob = load_blob
return _M