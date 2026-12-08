# syntax=docker/dockerfile:1
# Google Chrome Stable for Linux is distributed for amd64.
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl socat tini \
        xvfb xauth x11vnc novnc websockify tigervnc-tools \
    && curl -fsSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o /tmp/chrome.deb \
    && apt-get install -y --no-install-recommends /tmp/chrome.deb \
    && rm -rf /tmp/chrome.deb /var/lib/apt/lists/* \
    && useradd --uid 10001 --create-home chrome \
    && install -d -o chrome -g chrome -m 0700 /home/chrome/profile

COPY --chmod=0755 start-chrome.sh /usr/local/bin/start-chrome
USER chrome
VOLUME ["/home/chrome/profile"]
# Supply VNC_PASSWORD at runtime; classic VNC authentication supports up to 8 bytes.
# Publish both ports ONLY on host loopback; use SSH forwarding for remote access.
# Open http://localhost:6080/vnc.html through the tunnel. VNC and CDP lack TLS.
EXPOSE 6080 9222
ENTRYPOINT ["/usr/bin/tini", "-g", "--"]
CMD ["/usr/local/bin/start-chrome"]
