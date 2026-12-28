# Unmodified Coturn that reads its configuration from /etc/coturn/turnserver.conf.
ARG BASE=coturn/coturn:latest
FROM ${BASE}
CMD ["-c", "/etc/coturn/turnserver.conf"]
