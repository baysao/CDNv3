local xmlua = require("xmlua")
local masterplaylist= [[
#EXTM3U
#EXT-X-VERSION:3
]]
local document = xmlua.XML.parse(ngx.arg[1])
local all_subs = document:search("/smil/body/switch/video")
for k,v in pairs(all_subs) do
	masterplaylist=masterplaylist.."#EXT-X-STREAM-INF:PROGRAM-ID=1,".."BANDWIDTH="..v["system-bitrate"]..",RESOLUTION="..v["width"].."x"..v["height"].."\n"
	masterplaylist=masterplaylist.."cdnkey-"..ngx.re.gsub(v["src"],"^mp4:","").."/playlist.m3u8\n"
end
ngx.arg[1]=masterplaylist
ngx.arg[2]=true
