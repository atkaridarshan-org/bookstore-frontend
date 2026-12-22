# ────────────── Stage 1: build the static site ──────────────
FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
# Release version, passed by the platform CI (see ci-workflows: APP_VERSION contract)
ARG APP_VERSION=dev
RUN VITE_APP_VERSION=$APP_VERSION npm run build

# ────────────── Stage 2: serve with unprivileged nginx ──────────────
# nginx-unprivileged runs as uid 101 and listens on 8080, so no root and no privileged port.
FROM nginxinc/nginx-unprivileged:stable-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 8080
