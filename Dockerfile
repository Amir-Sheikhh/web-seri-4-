# syntax=docker/dockerfile:1.7
FROM node:20-alpine AS build

WORKDIR /app
COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run ci

FROM nginx:1.27-alpine AS runtime

LABEL org.opencontainers.image.title="portfolyo" \
      org.opencontainers.image.description="Amir Sheikh production-ready portfolio" \
      org.opencontainers.image.source="https://github.com/Amir-Sheikhh/portfolyo"

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 8080
STOPSIGNAL SIGQUIT
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/health | grep -q '"status":"ok"' || exit 1

