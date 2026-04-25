# ──────────────────────────────────────────────────────────────────────────────
# Stage 1 – Builder: install production deps
# ──────────────────────────────────────────────────────────────────────────────
FROM node:20-alpine AS builder

LABEL stage="builder"

WORKDIR /build

# Copy manifests first for layer-cache efficiency
COPY package*.json ./

# Install ONLY production dependencies (no devDeps, no npm cache left behind)
RUN npm ci --omit=dev && npm cache clean --force

# Copy application source
COPY src/ ./src/

# ──────────────────────────────────────────────────────────────────────────────
# Stage 2 – Runtime: minimal image, no build tools, non-root user
# ──────────────────────────────────────────────────────────────────────────────
FROM node:20-alpine AS runtime

LABEL maintainer="ramisali007"
LABEL org.opencontainers.image.source="https://github.com/ramisali007"
LABEL org.opencontainers.image.description="DevOps Assignment 4 – sample Node.js application"

# Create non-root user and group
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy only what we need from the builder stage
COPY --from=builder /build/node_modules ./node_modules
COPY --from=builder /build/src         ./src
COPY --from=builder /build/package.json ./package.json

# Ensure correct ownership
RUN chown -R appuser:appgroup /app

# Drop to non-root
USER appuser

EXPOSE 3000

ENV NODE_ENV=production \
    PORT=3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "src/index.js"]
