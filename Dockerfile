FROM node:24-alpine

RUN npm install --global @mockoon/cli@9.10.0 \
    && npm cache clean --force \
    && addgroup -S -g 10001 mockoon \
    && adduser -S -D -H -u 10001 -G mockoon mockoon

WORKDIR /app
COPY --chown=mockoon:mockoon data/ ./data/
# Mockoon resolves response file paths relative to the environment file.  Keep
# the environment at /app so its checked-in ./data/* references resolve to
# /app/data/* rather than /app/data/data/*.
COPY --chown=mockoon:mockoon data/FINT.json ./FINT.json
USER mockoon

EXPOSE 3000

ENTRYPOINT ["mockoon-cli", "start", "--data", "./FINT.json", "--disable-admin-api", "--disable-log-to-file", "--max-request-body-size", "10MB"]
