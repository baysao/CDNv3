local xmlua = require("xmlua")
local playlistTag = "playlist"
local masterplaylist= [[
#EXTM3U
#EXT-X-VERSION:3
]]
local document = xmlua.XML.parse(ngx.arg[1])
local all_subs = document:search("/smil/body/switch/video")
local templateAUDIO = '#//pEXTTAG//:TYPE=AUDIO,GROUP-ID="//pGROUP//",NAME="//pNAME//",LANGUAGE="//pLANG//",AUTOSELECT=//pAUTOSELECT//,DEFAULT=//pDEFAULT//,CHANNELS="2",URI="//pURI//"'
local templateVIDEO = '#EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=//pBW//,RESOLUTION=//pW//x//pH//,CODECS="//pCODEC//",AUDIO="//pGROUP//"'.."\n"..'//pURI//'
for _,v in pairs(all_subs) do
	local p = v:search("param")
	local oneLine = ""
	local isSet = false
	local audioindex = 1
	local playmp4 = ngx.re.sub(v["src"],"^mp4:","")
	local m, _ = ngx.re.match(playmp4, "(.*)\\?audioindex=(.*)")
	if m ~= nil then
		audioindex = m[2]+1
		playmp4 = m[1]
	end
	playmp4 = "cdnkey-"..playmp4
	if v["audio-bitrate"] then
		oneLine = templateAUDIO
	elseif v["video-bitrate"] then
		oneLine = templateVIDEO
	elseif v["system-bitrate"] then
		oneLine = '#EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH='..v["system-bitrate"]..',RESOLUTION='..v["width"]..'x'..v["height"].."\n"..playmp4..'/'..playlistTag..'.m3u8'
	end

	for _,b in pairs(p) do
		local attName = b:get_attribute("name")
		local attVal = b:get_attribute("value")
		if attName == "audioOnly" and attVal == "TRUE" and oneLine == "" then
			oneLine = templateAUDIO
		elseif attName == "videoOnly" and attVal == "TRUE" and oneLine == "" then
			oneLine = templateVIDEO
		end
		if isSet == false and (v["audio-bitrate"] or (attName == "audioOnly" and attVal == "TRUE")) then
			oneLine = ngx.re.sub(oneLine,"//pNAME//", v["title"])
			oneLine = ngx.re.sub(oneLine,"//pLANG//", v["system-language"])
			oneLine = ngx.re.sub(oneLine,"//pURI//", playmp4.."/"..playlistTag.."-a"..(audioindex)..".m3u8")
			isSet = true
		elseif isSet == false and (v["video-bitrate"] or (attName == "videoOnly" and attVal == "TRUE")) then
			oneLine = ngx.re.sub(oneLine,"//pBW//", v["video-bitrate"])
			oneLine = ngx.re.sub(oneLine,"//pW//", v["width"])
			oneLine = ngx.re.sub(oneLine,"//pH//", v["height"])
			oneLine = ngx.re.sub(oneLine,"//pURI//", playmp4.."/"..playlistTag.."-v1.m3u8")
			isSet = true
		end
		if oneLine ~= "" then
			if attName == "cupertinoTag" then
				oneLine = ngx.re.sub(oneLine,"//pEXTTAG//", attVal)
			elseif attName == "cupertinoTag.AUDIO" or attName == "cupertinoTag.GROUP-ID" then
				oneLine = ngx.re.sub(oneLine,"//pGROUP//", attVal)
			elseif attName == "cupertinoTag.DEFAULT" then
				oneLine = ngx.re.sub(oneLine,"//pDEFAULT//", attVal)
			elseif attName == "cupertinoTag.AUTOSELECT" then
				oneLine = ngx.re.sub(oneLine,"//pAUTOSELECT//", attVal)
			elseif attName == "videoCodecId" then
				oneLine = ngx.re.sub(oneLine,"//pCODEC//", attVal)
			end
		end
	end
	oneLine = ngx.re.sub(oneLine,"//pAUTOSELECT//", "TRUE") --for smil not define AUTOSELECT
	masterplaylist = masterplaylist..oneLine.."\n"
end
ngx.arg[1]=masterplaylist
ngx.arg[2]=true
