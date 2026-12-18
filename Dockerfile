# Warfork dedicated server. The image only contains SteamCMD; the free server (Steam app 1136510)
# is installed/updated into /data at container start, so no game content is redistributed.
FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Warfork dedicated server (SteamCMD)" \
      org.opencontainers.image.source="https://github.com/danpowell88/warfork-server"
RUN dpkg --add-architecture i386 && apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl lib32gcc-s1 lib32stdc++6 libc6-i386 \
        libcurl4t64 zlib1g libstdc++6 && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /opt/steamcmd && curl -fsSL https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz -C /opt/steamcmd && \
    useradd -r -u 10001 -m -d /data -s /usr/sbin/nologin warfork
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=44400 \
    HTTP_PORT=44444 \
    UPDATE=1 \
    VALIDATE=0 \
    CFG=server.cfg \
    EXTRA_ARGS="" \
    HOME=/data/home
# /data: steamcmd state, the installed server (/data/server) and the user config/logs (persisted).
VOLUME ["/data"]
USER warfork
WORKDIR /data
EXPOSE 44400/udp 44444/tcp
ENTRYPOINT ["/opt/entrypoint.sh"]
