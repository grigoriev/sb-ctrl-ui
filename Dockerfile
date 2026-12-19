# sb-ctrl-ui: build the Vite SPA, then ship the files only. The image holds no
# web server. On start it copies the app and a config.js into /out and exits.
# The proxy of sb-stack serves /out from a shared volume.
FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts
COPY . .
RUN npm run build

# BusyBox gives the entrypoint sh, awk, cp and find, and nothing else.
FROM busybox:musl@sha256:d08c8fa1bd2ff48a2e28bab531d5076edf66eed42730a526557206210ebe529c
COPY --from=build /app/dist /srv
# Writes /out/config.js from SB_API_BASE and SB_API_TOKEN, copies /srv to /out.
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
# A new named volume takes the owner of /out, so the copy needs no root.
RUN mkdir /out && chown 65534:65534 /out
USER 65534:65534
VOLUME /out
ENTRYPOINT ["docker-entrypoint.sh"]
