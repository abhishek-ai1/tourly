# Multi-stage build: Builder stage to verify files exist
FROM alpine:latest AS builder

WORKDIR /build
COPY index.html index.txt style-guide.md README.md ./
COPY assets/ ./assets/
COPY readme-images/ ./readme-images/

# Verify critical files exist
RUN test -f index.html && test -d assets && echo "Build validation passed"

# Production stage: Lightweight nginx Alpine
FROM nginx:stable-alpine

# Set metadata labels
LABEL org.opencontainers.image.title="Tourly" \
      org.opencontainers.image.description="Responsive travel website served via Nginx" \
      org.opencontainers.image.version="1.0" \
      org.opencontainers.image.authors="Tourly Team" \
      maintainer="abhishek-ai1"

# Create non-root user for security
RUN addgroup -g 101 -S nginx 2>/dev/null || true && \
    adduser -S -D -H -u 101 -h /var/cache/nginx -s /sbin/nologin -G nginx -g nginx nginx 2>/dev/null || true

# Remove default nginx content and create proper directory structure
RUN rm -rf /usr/share/nginx/html/* && \
    mkdir -p /usr/share/nginx/html

# Copy validated site files from builder stage
COPY --from=builder /build /usr/share/nginx/html/

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Create nginx cache, log and run directories with proper permissions
RUN mkdir -p /var/cache/nginx /var/log/nginx /var/run && \
    chown -R nginx:nginx /usr/share/nginx/html /var/cache/nginx /var/log/nginx /var/run && \
    chmod -R 755 /usr/share/nginx/html && \
    chmod 755 /var/run

# Expose HTTP port (port 80)
EXPOSE 80

# Health check: Verify nginx is responding
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

# Run nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
