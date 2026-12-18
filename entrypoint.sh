#!/bin/sh
# Install/update the Warfork dedicated server with SteamCMD (anonymous), then run it.
set -eu
mkdir -p /data/home /data/server /data/steamcmd
# steamcmd updates itself in place, so run it from the writable volume.
[ -x /data/steamcmd/steamcmd.sh ] || cp -a /opt/steamcmd/. /data/steamcmd/
# VALIDATE=1 re-checks every file (and reverts edits to shipped configs such as basewf/configs/server/gametypes/*.cfg).
V=""; [ "$VALIDATE" = "1" ] && V=validate
if [ "$UPDATE" = "1" ] || [ ! -x /data/server/wf_server.x86_64 ]; then
  /data/steamcmd/steamcmd.sh +force_install_dir /data/server +login anonymous +app_update 1136510 $V +quit || \
    { [ -x /data/server/wf_server.x86_64 ] && echo "steamcmd update failed; starting the installed version"; } || exit 1
fi
# The server's Steam API looks for steamclient.so in ~/.steam/sdk64 - use SteamCMD's copy.
mkdir -p /data/home/.steam/sdk64
ln -sf /data/steamcmd/linux64/steamclient.so /data/home/.steam/sdk64/steamclient.so
cd /data/server
# Server settings live in /data/server/basewf/$CFG (yours; steamcmd validate does not touch files it did not ship).
# shellcheck disable=SC2086  # EXTRA_ARGS is word-split on purpose
exec stdbuf -oL -eL ./wf_server.x86_64 +set fs_usehomedir 0 +set sv_port "$PORT" +set sv_http_port "$HTTP_PORT" +exec "$CFG" $EXTRA_ARGS
