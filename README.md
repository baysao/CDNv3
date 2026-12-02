# CDNv3

Configuration and Lua code for a CDN node built on OpenResty (nginx + LuaJIT) and SRS.
It covers three roles: web acceleration at the edge, live-stream ingest (RTMP to HLS with
automatic ABR), and origin gateways that sit between the edge and customer origins.

I designed and built this node software and wrote all of the commits here. History is
imported, as of 2026-12-02, from the original 2019 to 2021 repository. Before publishing,
credentials, server IP addresses, customer hostnames and certificates were removed from
the whole history: IPs are now documentation addresses (`203.0.113.x`) and hostnames use
`example.com` / `example.net` / `example.org`.

## Technology stack

| Layer | Technology |
|-------|------------|
| HTTP edge, origin gateway, VOD packaging | OpenResty (nginx + LuaJIT), `lua-resty-http`, `lua-resty-hmac` |
| nginx modules | `ngx_http_geoip2_module`, `ngx_pagespeed`, Brotli filter/static, `ngx_http_replace_filter_module`, `nginx-vod-module` |
| Image optimisation | LuaJIT FFI bindings to libjpeg, libwebp, libimagequant/lodepng |
| HTML/XML processing | `xmlua` (libxml2 via FFI), `luacs` CSS selectors |
| Live ingest | SRS (Simple Realtime Server), patched (`LiveGW-SRS/srs-patch-code`) |
| Log shipping | Python 3 cron jobs to Elasticsearch |
| OS | CentOS 7 with tuned `sysctl`, BBR, XFS/ext4 cache disks |

## Architecture

```
               client
                 |
        +--------v---------+
        |   Edge (nginx)   |  conf.d.edge   per-customer vhosts, rules.lua,
        |  cache + rules   |                header filter, image optimiser
        +---+---------+----+
            |         |
   web/obj  |         |  live / vod
            v         v
  +-------------+  +------------------+
  | Origin GW   |  | Live GW          |  conf.d.livegw: RTMP auth, ABR builder
  | conf.d.     |  | (nginx + SRS)    |  SRS receives RTMP, nginx serves HLS
  | origingw    |  +------------------+
  +------+------+  | VOD packaging    |  conf.d.vodpack: nginx-vod-module, .smil -> HLS
         |         +------------------+
         v
   customer origin (HTTP / S3)
```

- **Edge** terminates HTTP/HTTPS, applies per-customer rules (`customer/<id>/<domain>/rules.lua`),
  caches content and, for images, re-encodes to WebP/JPEG/PNG by device and browser
  (`lib/imagepro.lua`).
- **Origin gateway** maps each CDN domain to its upstream origins (`origin_conf/*.lua|json`),
  including signed S3 origins (`lib/resty/awss3.lua`).
- **Live gateway** authenticates RTMP publishers (trusted IPs, channel list, username and
  password), groups renditions that share a stream name into one ABR HLS playlist, and drops a
  rendition from the playlist as soon as its signal stops.

## Repository layout

```
Edge-WebAcc-Dev/app/          Web acceleration edge (latest generation)
  nginx/nginx.conf            Entry point; loads modules and conf.d/*.conf
  nginx/conf.d/               Shared vhosts, includes, SSL, upstreams, pagespeed, imgpro
  nginx/conf.d.edge/          Per-customer edge vhosts and rules
  nginx/conf.d.origingw/      Per-customer origin-gateway vhosts
  nginx/lib/                  Lua: vcdn.lua, imagepro.lua, api/*, resty/* (image FFI)
  cronapp/                    Python log shipping to Elasticsearch
edge-Livegw-origingw/         Combined edge + live gateway + origin gateway + VOD packaging
  conf.d.livegw/              RTMP auth, createabr / removeabr / abrbuilder APIs
  conf.d.vodpack/             VOD packaging (nginx-vod-module)
  lib/                        Lua libraries (xmlua, luacs, libcidr-ffi, resty/*)
LiveGW-SRS/
  srs/conf/                   SRS configs (srs-gw.conf, srs-pk*.conf, upstream defaults)
  srs-patch-code/             Patched SRS sources (v1, v1.1) and changelog
  using scenarios.txt         Live ingest scenarios and URL format
sysctl.conf                   Kernel network tuning
server tuning note.txt        NIC, BBR, TCP Fast Open, IRQ and CPU affinity notes
ext4 optimize.txt             Cache disk layout (LVM stripe + XFS) and VM tuning
```

## Getting started

### Prerequisites

- CentOS 7 (other Linux distributions work with adjusted paths)
- OpenResty built with the modules listed above, installed under `/build/openresty`
- `libcidr-dev`, `libffi-dev`, libjpeg, libwebp, libimagequant, libxml2
- SRS built from upstream with the patches in `LiveGW-SRS/srs-patch-code` applied
- Python 3 with `requests`, `elasticsearch`, `persist-queue` for the cron jobs

### Install

```bash
git clone git@github.com:baysao/CDNv3.git
cd CDNv3

# Edge / web acceleration
nginx -p "$PWD/Edge-WebAcc-Dev/app/nginx" -c nginx.conf -t
nginx -p "$PWD/Edge-WebAcc-Dev/app/nginx" -c nginx.conf

# Combined edge + live gateway: create the expected symlinks first
cd edge-Livegw-origingw/conf.d
ln -s ../conf.d.edge    cdn
ln -s ../conf.d.livegw  live
ln -s ../conf.d.origingw origin
```

Set `lua_package_path` so that it includes `conf.d/conf.d.edge/customer`, and make sure
`nginx.conf` includes `api.conf` on live gateway nodes.

### TLS keys

Certificates and private keys are **not** in this repository. Place your certificate and key
at these paths before starting nginx:

- `Edge-WebAcc-Dev/app/nginx/conf.d/ssl/cdncert/priv.key`
- `Edge-WebAcc-Dev/app/nginx/conf.d.edge/customer/<id>/ssl/<cert-id>/priv.key`
- `edge-Livegw-origingw/conf.d/ssl/cdncert.key`

## Key features

- Per-customer vhosts and Lua rule sets, generated per domain
- Edge cache with management APIs: `/check-cache`, `/flush-cache`, `/flush-key`,
  `/check-version`, `/reloadngx`
- On-the-fly image optimisation (WebP for compatible browsers, JPEG/PNG quantisation,
  device-aware resizing)
- GeoIP2 country lookup, user-agent device mapping, Brotli, PageSpeed
- S3-compatible origins with request signing
- Live ingest: `rtmp://<site>.ingest.<domain>/<customerId>/<stream>@<note>?u=<user>&p=<pass>`,
  played back as `http://livegw1.<site>.<domain>/<customerId>/<stream>/index.m3u8`
- Automatic ABR: renditions of the same stream join one master playlist with resolution
  and bitrate read from the stream; APIs `/createabr`, `/removeabr`, `/abrbuilder`
- Realtime stream stats from patched SRS: signal state, realtime and 30s/60s average
  bitrate, codecs, resolution
- VOD packaging from `.smil` to HLS

## Development workflow

- Single `master` branch; one commit per change, described in the message.
- Test every nginx change with `nginx -t` before reload. Reload through `/reloadngx` or
  `nginx -s reload`.
- Keep customer-specific files under `customer/<id>/`; shared logic belongs in `lib/`.

## Coding standards

- Lua modules live in `lib/` and are loaded with `require`; per-request code lives in
  `*_by_lua_file` handlers.
- Use cosocket APIs (`resty.http`) instead of blocking I/O inside request handlers.
- Do not commit secrets: private keys and credentials stay outside version control
  (see `.gitignore`).

## Testing

There is no automated test suite. Validate changes with `nginx -t`, then exercise the
affected vhost with `curl` against a staging node (cache status headers, image output,
HLS playlists).

## Contributing

1. Branch from `master`.
2. Follow the layout above: shared code in `lib/`, customer config in `customer/<id>/`.
3. Run `nginx -t` on every config you touch.
4. Open a pull request with a description of the change and how you tested it.

## License

No license file is included. All rights reserved unless the owner states otherwise.
