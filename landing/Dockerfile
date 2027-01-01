# syntax=docker/dockerfile:1
FROM node:22-alpine AS builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
ARG VITE_SITE_URL=https://darb.app
ARG VITE_WEB_APP_URL=https://app.darb.app
ARG VITE_PLAY_STORE_URL=
ARG VITE_APP_STORE_URL=
ARG VITE_ANDROID_DOWNLOAD_URL=
ARG VITE_IOS_DOWNLOAD_URL=
ENV VITE_SITE_URL=$VITE_SITE_URL \
    VITE_WEB_APP_URL=$VITE_WEB_APP_URL \
    VITE_PLAY_STORE_URL=$VITE_PLAY_STORE_URL \
    VITE_APP_STORE_URL=$VITE_APP_STORE_URL \
    VITE_ANDROID_DOWNLOAD_URL=$VITE_ANDROID_DOWNLOAD_URL \
    VITE_IOS_DOWNLOAD_URL=$VITE_IOS_DOWNLOAD_URL
RUN npm run build && npm run audit:prod && node scripts/apply-site-url.mjs

# Pin major.minor of nginx alpine for more reproducible bases; bump intentionally.
FROM nginx:1.27-alpine
ARG VITE_WEB_APP_URL=https://app.darb.app
COPY nginx.conf /tmp/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html
RUN sed "s|__WEB_APP_URL__|${VITE_WEB_APP_URL:-https://app.darb.app}|g" /tmp/default.conf > /etc/nginx/conf.d/default.conf \
    && rm /tmp/default.conf
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/ >/dev/null || exit 1
