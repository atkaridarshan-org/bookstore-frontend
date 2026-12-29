# ────────────── Stage 1: build the static site ──────────────
# Static files are the same on every CPU architecture, so build them once on the build machine's
# own platform instead of under emulation for each target platform.
FROM --platform=$BUILDPLATFORM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
# Release version, passed by the platform CI (see ci-workflows: APP_VERSION contract)
ARG APP_VERSION=dev
RUN VITE_APP_VERSION=$APP_VERSION npm run build

# ────────────── Stage 2: serve with nginx, without root ──────────────
FROM nginx:stable-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
# nginx writes its pid file and temporary files here. nginx.conf listens on 8080, so no privileged port is needed.
RUN chown nginx:nginx /run /var/cache/nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html

# The image's nginx user. Numeric, because Kubernetes cannot verify that a named user is not root.
USER 101

EXPOSE 8080
