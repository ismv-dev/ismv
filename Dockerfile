# syntax=docker/dockerfile:1

# Build stage
FROM node:22-alpine AS build

WORKDIR /app

# Install dependencies based on lockfile with BuildKit cache
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci --no-audit --no-fund

# Copy project source and build static output
COPY . .
RUN npm run build

# Production stage (non-root)
FROM nginxinc/nginx-unprivileged:alpine AS runner

# Copy custom nginx configuration
COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf

# Replace default html with Astro build output
USER root
RUN rm -rf /usr/share/nginx/html/*
COPY --from=build --chown=101:101 /app/dist /usr/share/nginx/html
USER 101

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
