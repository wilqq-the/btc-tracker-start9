# BTC Tracker - Start9 wrapper
# Extends the upstream Docker Hub image with Start9-specific scripts

FROM thewilqq/btc-tracker:stable

# Add Start9-specific entrypoint (overrides CMD from upstream image)
COPY docker_entrypoint.sh /docker_entrypoint.sh
RUN chmod +x /docker_entrypoint.sh

# Add health check script (injected into running container by start-sdk)
COPY check-web.sh /usr/local/bin/check-web.sh
RUN chmod +x /usr/local/bin/check-web.sh
