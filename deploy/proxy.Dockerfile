# Proxy image (task Z8): the built frontend served by Caddy, which also forwards /api to the api service.
# The frontend lives in its own repository and comes in as the build context `web`:
#   docker build -f deploy/proxy.Dockerfile --build-context web=../fall-2026-ip-hybrid-ai-tutor-frontend \
#     -t scholarmind-proxy .
# Only the files the build needs are copied, so a local node_modules never enters the image.
FROM node:22-slim AS build
WORKDIR /web
COPY --from=web package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY --from=web index.html tsconfig.json vite.config.ts components.json ./
COPY --from=web public public
COPY --from=web src src
RUN npm run build

# Caddy 2.11 on a current Alpine (Q12: the 2.8 image had fixable HIGH and CRITICAL findings)
FROM caddy:2.11-alpine
COPY deploy/Caddyfile /etc/caddy/Caddyfile
COPY --from=build /web/dist /srv
EXPOSE 80 443
