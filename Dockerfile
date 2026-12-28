FROM nginx:stable-alpine
COPY nginx.conf /etc/nginx/nginx.conf
COPY sites/ /srv/sites/
COPY SHA256SUMS /srv/
WORKDIR /srv
USER nginx
RUN sha256sum -c SHA256SUMS && nginx -t -e stderr
RUN set -eu; nginx -e stderr; \
    trap 'nginx -s quit -e stderr' EXIT; \
    for s in rfid control sensor; do \
        wget -qO /tmp/check.html --header="Host: $s.red2blue.xyz" http://127.0.0.1:8080/; \
        cmp /tmp/check.html "sites/$s/index.html"; \
    done; \
    wget -qO /tmp/check.html --header="Host: red2blue.xyz" http://127.0.0.1:8080/; cmp /tmp/check.html sites/main/index.html; \
    rm /tmp/check.html
EXPOSE 8080/tcp
HEALTHCHECK --interval=30s --timeout=4s --start-period=5s --retries=3 CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
ENTRYPOINT ["nginx","-e","stderr","-g","daemon off;"]
