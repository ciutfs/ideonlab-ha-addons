ARG BUILD_FROM=ghcr.io/home-assistant/amd64-base:3.21
FROM ${BUILD_FROM}
ARG BUILD_ARCH
ARG AGENT_DOWNLOAD_BASE=https://github.com/ciutfs/ideonlab-ha-addons/releases/download
COPY checksums/ /tmp/agent-checksums/
RUN wget -q -O /usr/bin/ideonlab-agent "${AGENT_DOWNLOAD_BASE}/v0.2.0/ideonlab-agent-${BUILD_ARCH}" \
    && sha256sum -c "/tmp/agent-checksums/${BUILD_ARCH}.sha256" \
    && chmod 755 /usr/bin/ideonlab-agent \
    && rm -rf /tmp/agent-checksums
COPY run.sh /run.sh
RUN chmod 755 /run.sh
ENTRYPOINT []
CMD ["/run.sh"]
