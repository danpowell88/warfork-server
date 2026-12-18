# warfork-server

[Warfork](https://warfork.com/) dedicated server image. The image only contains SteamCMD: on start it
installs or updates the free Warfork dedicated server (Steam app **1136510**, anonymous login) into
`/data/server`, then runs `wf_server.x86_64`. No game content is stored in the image.

Image: `ghcr.io/danpowell88/warfork-server:latest` (rebuilt on push and weekly for Debian updates).

```sh
docker run -d --name warfork -p 44400:44400/udp -p 44444:44444/tcp \
  -v /path/to/warfork:/data ghcr.io/danpowell88/warfork-server:latest
```

Runs as a non-root user and works with `--read-only --cap-drop=ALL` (`/data` must be writable by the UID
you run as; it needs ~1 GB).

| Variable | Default | Meaning |
|---|---|---|
| `PORT` | 44400 | game port (UDP) |
| `HTTP_PORT` | 44444 | built-in HTTP server for map/content downloads (TCP) |
| `UPDATE` | 1 | run `app_update` on every start (0 = only install if missing) |
| `VALIDATE` | 0 | 1 = add `validate` (re-checks all files; **reverts your edits** to shipped configs like `basewf/configs/server/gametypes/*.cfg`) |
| `CFG` | server.cfg | config executed at start, relative to `basewf/` |
| `EXTRA_ARGS` | | more `+set` / `+exec` arguments |

Put your settings (hostname, gametype, map list, bots, passwords) in `/data/server/basewf/server.cfg`.
