# Docker Deployment & Testing Guide

This guide provides comprehensive instructions for building, deploying, and testing the Tourly application using Docker and Docker Compose.

## Table of Contents

1. [Quick Start](#quick-start)
2. [Prerequisites](#prerequisites)
3. [Project Structure](#project-structure)
4. [Configuration](#configuration)
5. [Build & Deployment](#build--deployment)
6. [End-to-End Testing](#end-to-end-testing)
7. [Troubleshooting](#troubleshooting)
8. [Advanced Scenarios](#advanced-scenarios)
9. [Security & Best Practices](#security--best-practices)

---

## Quick Start

Get up and running in 3 commands:

```bash
# 1. Clone the repository
git clone https://github.com/abhishek-ai1/tourly.git
cd tourly

# 2. Build and start the application
docker compose up --build -d

# 3. Access the site
# Open browser: http://localhost:8080
```

Stop when done:
```bash
docker compose down
```

---

## Prerequisites

- **Docker:** v20.10+ ([Install](https://docs.docker.com/get-docker/))
- **Docker Compose:** v2.0+ (included with Docker Desktop)
- **Git:** For cloning the repository

Verify installation:
```bash
docker --version
docker compose version
git --version
```

---

## Project Structure

```
tourly/
├── Dockerfile                    # Multi-stage build for production
├── docker-compose.yml            # Production configuration
├── docker-compose.override.yml   # Development overrides
├── nginx.conf                    # Custom Nginx configuration
├── .dockerignore                 # Files to exclude from build context
├── .env.example                  # Environment variable template
├── index.html                    # Main HTML file
├── assets/
│   ├── css/style.css
│   ├── js/script.js
│   └── images/
├── readme-images/
└── README.md
```

---

## Configuration

### Environment Variables

Copy `.env.example` to `.env` and customize:

```bash
cp .env.example .env
```

**Key variables:**

| Variable | Default | Description |
|----------|---------|-------------|
| `WEB_PORT` | 8080 | Host port for access |
| `TZ` | UTC | Container timezone |
| `ENVIRONMENT` | development | Deployment environment |
| `LOG_MAX_SIZE` | 10m | Max log file size |
| `LOG_MAX_FILE` | 3 | Number of rotated logs |
| `CPU_LIMIT` | 1 | CPU cores limit |
| `MEMORY_LIMIT` | 256M | Memory limit |
| `CPU_RESERVATION` | 0.5 | Reserved CPU cores |
| `MEMORY_RESERVATION` | 128M | Reserved memory |

### Override Port

Change the port without editing files:

```bash
# Access on port 9000 instead of 8080
WEB_PORT=9000 docker compose up -d
```

### Timezone Configuration

```bash
# Set container timezone to Asia/Kolkata
TZ=Asia/Kolkata docker compose up -d
```

---

## Build & Deployment

### Build the Image Only

```bash
# Build without starting
docker compose build

# View build logs
docker compose build --verbose
```

### Start the Application

```bash
# Build and start in background (detached)
docker compose up --build -d

# Build and start with logs visible (attached)
docker compose up --build

# Start existing container (without rebuild)
docker compose up -d
```

### Stop and Remove

```bash
# Stop containers (keep volumes and networks)
docker compose stop

# Stop and remove containers and networks
docker compose down

# Stop and remove everything (including volumes)
docker compose down -v

# Remove everything including images
docker compose down -v --remove-orphans --rmi all
```

### Rebuild After Changes

```bash
# If you modify source files or Dockerfile
docker compose up --build -d --force-recreate

# Full clean rebuild
docker compose down -v
docker compose up --build -d
```

---

## End-to-End Testing

Complete test workflow to verify all functionality:

### 1. Pre-Test Cleanup

```bash
# Stop any running instances
docker compose down

# Verify no containers are running
docker ps

# Clean up dangling images (optional)
docker image prune -f
```

### 2. Build & Start

```bash
# Build and start the entire stack
docker compose up --build -d

# Wait for health check to initialize
sleep 5

# Verify container is running
docker compose ps
```

**Expected output:**
```
NAME         IMAGE           COMMAND                  SERVICE   STATUS                    PORTS
tourly-web   tourly:latest   "/docker-entrypoint…"   web       Up 5 seconds (healthy)   0.0.0.0:8080->80/tcp
```

### 3. Verify Health Status

```bash
# Check health status
docker compose ps

# View detailed health info
docker inspect tourly-web --format='{{json .State.Health}}' | python3 -m json.tool

# Expected: Status should be "healthy"
```

### 4. Test HTTP Connectivity

```bash
# Test homepage (with headers)
curl -I http://localhost:8080

# Test with verbose output
curl -v http://localhost:8080

# Download and check response body
curl http://localhost:8080 | head -50

# Test specific asset
curl -I http://localhost:8080/assets/css/style.css
```

**Expected HTTP 200 responses with cache headers:**
```
HTTP/1.1 200 OK
Server: nginx/1.28.0
Cache-Control: max-age=3600
X-Frame-Options: SAMEORIGIN
X-Content-Type-Options: nosniff
X-XSS-Protection: 1; mode=block
Referrer-Policy: no-referrer-when-downgrade
```

### 5. Verify Security Headers

```bash
# Check all security headers
curl -I http://localhost:8080 | grep -E "X-|Cache|Referrer"

# Verify Gzip compression
curl -I -H "Accept-Encoding: gzip" http://localhost:8080 | grep -i "content-encoding"
```

### 6. Monitor Logs

```bash
# View recent logs
docker compose logs web --tail=50

# Follow logs in real-time
docker compose logs -f web

# View logs from last 5 minutes
docker compose logs --since 5m web

# Filter logs for errors
docker compose logs web | grep -i error

# Export logs to file
docker compose logs web > tourly-logs.txt
```

### 7. Test Resource Usage

```bash
# View container resource usage (real-time)
docker compose stats

# View container resource usage (single snapshot)
docker compose stats --no-stream

# Check memory usage
docker stats tourly-web --no-stream --format "table {{.Container}}\t{{.MemUsage}}\t{{.MemPerc}}"

# Check CPU usage
docker stats tourly-web --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.PIDs}}"
```

**Expected for idle container:**
```
Memory: ~3-5 MB (out of 256 MB limit)
CPU: <0.1%
PIDs: 3-4
```

### 8. Inspect Container Details

```bash
# View all container information
docker inspect tourly-web

# View specific details
docker inspect tourly-web --format='{{json .Config}}' | python3 -m json.tool

# Check mounts (volumes)
docker inspect tourly-web --format='{{json .Mounts}}' | python3 -m json.tool

# Check network settings
docker inspect tourly-web --format='{{json .NetworkSettings}}' | python3 -m json.tool

# View image labels
docker inspect tourly:latest --format='{{json .Config.Labels}}' | python3 -m json.tool
```

### 9. Test Development Bind Mount

```bash
# Verify bind mount is active
docker inspect tourly-web --format='{{range .Mounts}}{{printf "%v\n" .}}{{end}}'

# Check file sync (modify a file locally)
echo "<!-- Test -->" >> index.html
curl http://localhost:8080 | grep "Test"

# Revert the change
git checkout index.html
```

### 10. Load Testing (Optional)

```bash
# Simple load test with curl
for i in {1..10}; do
  curl -s http://localhost:8080 > /dev/null && echo "Request $i: OK"
done

# Monitor during load test
docker compose stats --no-stream

# Using Apache Bench (if installed)
ab -n 100 -c 10 http://localhost:8080/
```

### 11. Verify Image Metadata

```bash
# Check image labels
docker image inspect tourly:latest --format='{{json .Config.Labels}}' | python3 -m json.tool

# Check image size
docker image ls tourly:latest

# Expected labels:
# - org.opencontainers.image.title: "Tourly"
# - org.opencontainers.image.description: "Responsive travel website served via Nginx"
# - maintainer: "abhishek-ai1"
```

### 12. Test Restart Policy

```bash
# Kill the container (should auto-restart due to restart: unless-stopped)
docker compose exec web kill 1

# Check status after restart
sleep 3
docker compose ps

# Should show "Up X seconds (healthy)"
```

### 13. Complete Health Check Sequence

```bash
# Run comprehensive health test
echo "=== Starting Tourly Stack ==="
docker compose down -v 2>/dev/null
docker compose up --build -d
echo "=== Waiting for health check ==="
sleep 8

echo "=== Container Status ==="
docker compose ps

echo "=== HTTP Test ==="
curl -I http://localhost:8080 2>/dev/null | head -5

echo "=== Security Headers ==="
curl -s -I http://localhost:8080 | grep -E "X-|Cache"

echo "=== Resource Usage ==="
docker compose stats --no-stream

echo "=== Recent Logs ==="
docker compose logs web --tail=5

echo "=== Test Complete ==="
```

---

## Troubleshooting

### Issue: Port Already in Use

**Symptom:** `Bind for 0.0.0.0:8080 failed: port is already allocated`

**Solutions:**

```bash
# Find process using port 8080
lsof -i :8080

# Or use netstat
netstat -tlnp | grep 8080

# Kill the process
kill -9 <PID>

# Or use a different port
WEB_PORT=9000 docker compose up -d

# Or stop the existing container
docker compose down
docker stop $(docker ps -q --filter "expose=8080")
```

### Issue: Container Exits Immediately

**Symptom:** Container status shows `Exited` or `Restarting`

**Solution:**

```bash
# Check logs for errors
docker compose logs web --tail=50

# Look for specific error patterns
docker compose logs web | grep -i "error\|failed"

# If it's a permission error, rebuild
docker compose down -v
docker compose build --no-cache
docker compose up -d
```

### Issue: Changes Not Appearing in Browser

**Symptom:** Local file changes don't reflect in running container

**Solutions:**

```bash
# Verify bind mount is active
docker inspect tourly-web --format='{{range .Mounts}}{{.Source}} -> {{.Destination}} ({{.Mode}}){{end}}'

# Hard refresh browser
Ctrl+Shift+R (Chrome/Firefox)
Cmd+Shift+R (Mac Safari)

# Clear browser cache
docker compose restart web

# If still not working, check read-only flag
# Edit docker-compose.override.yml and remove `:ro` from volume
# Then restart: docker compose restart web
```

### Issue: Out of Disk Space

**Symptom:** `no space left on device`

**Solutions:**

```bash
# Check disk usage
df -h

# Clean up Docker
docker system prune -a --volumes

# Remove logs
docker compose logs web --tail=0 > /dev/null

# Limit log size in docker-compose.yml (already configured)
```

### Issue: Slow Performance

**Symptom:** Page loads slowly or CPU usage high

**Solutions:**

```bash
# Check resource limits
docker inspect tourly-web --format='{{json .HostConfig}}' | python3 -m json.tool

# Monitor in real-time
docker compose stats --no-stream

# Check for errors
docker compose logs web | grep -i "error\|warn"

# Increase resource limits in docker-compose.override.yml
# Rebuild and restart
docker compose up -d --force-recreate
```

---

## Advanced Scenarios

### Scale Application (Multiple Instances)

```bash
# Start 3 instances (requires load balancer for routing)
docker compose up -d --scale web=3

# View all instances
docker compose ps

# Stop scaling
docker compose up -d --scale web=1
```

### Run with Custom Environment File

```bash
# Create custom .env
cp .env.example .custom.env
nano .custom.env

# Use custom env file
docker compose --env-file .custom.env up -d
```

### Export Image for Distribution

```bash
# Save image to tar file
docker save tourly:latest -o tourly-latest.tar

# Compress
gzip tourly-latest.tar

# Load on another machine
docker load -i tourly-latest.tar.gz
```

### Push to Docker Registry

```bash
# Tag image for registry
docker tag tourly:latest myregistry.azurecr.io/tourly:latest

# Login to registry
docker login myregistry.azurecr.io

# Push
docker push myregistry.azurecr.io/tourly:latest

# Pull from registry
docker pull myregistry.azurecr.io/tourly:latest
```

### Run Production-Only (No Dev Override)

```bash
# Use only production compose file (ignores override)
docker compose -f docker-compose.yml up -d

# This gives:
# - Read-only nginx user
# - Standard resource limits
# - Production logging settings
```

### Access Container Shell

```bash
# Execute command in running container
docker compose exec web sh

# Once inside, you can:
# ls /usr/share/nginx/html
# cat /etc/nginx/nginx.conf
# nginx -t  (test nginx config)
exit
```

---

## Security & Best Practices

### Image Security

- ✅ Multi-stage build reduces final image size
- ✅ Runs as non-root user (nginx uid 101)
- ✅ Alpine Linux base minimizes attack surface
- ✅ No unnecessary packages included

### Runtime Security

- ✅ Security headers configured in nginx.conf
- ✅ Read-only mounts in development (`:ro`)
- ✅ Resource limits prevent DoS
- ✅ Health checks enable auto-restart

### Best Practices

1. **Use `.env` files:** Never commit secrets to git
2. **Review logs:** Monitor for suspicious activity
3. **Update base images:** Rebuild periodically
4. **Tag releases:** Use semantic versioning (`v1.0.0`)
5. **Test changes:** Use development override
6. **Rotate logs:** Configured with max-size/max-file

### Nginx Configuration Highlights

```nginx
# Gzip compression
gzip on;
gzip_comp_level 6;

# Cache strategy
expires 30d;  # Static assets
expires 1h;   # HTML files

# Security headers
X-Frame-Options: SAMEORIGIN
X-Content-Type-Options: nosniff
X-XSS-Protection: 1; mode=block
```

---

## Quick Command Reference

```bash
# Build & Start
docker compose up --build -d              # Build and start
docker compose up -d                      # Start without rebuild
docker compose build                      # Build only

# Monitor
docker compose ps                         # View status
docker compose logs -f web                # Follow logs
docker compose stats                      # Resource usage

# Testing
curl -I http://localhost:8080             # HTTP test
curl http://localhost:8080 | head -50    # Get content

# Stop & Clean
docker compose stop                       # Stop containers
docker compose down                       # Remove containers/networks
docker compose down -v                    # Remove volumes too

# Advanced
docker compose exec web sh                # Access shell
WEB_PORT=9000 docker compose up -d       # Custom port
docker compose restart web                # Restart service
docker compose rebuild web --no-cache     # Force rebuild
```

---

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [Docker Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)

---

## Support

For issues or questions:
1. Check logs: `docker compose logs web`
2. Review troubleshooting section above
3. Check GitHub issues: [Tourly Repository](https://github.com/abhishek-ai1/tourly)
4. Contact maintainer: [@abhishek-ai1](https://twitter.com/codewithsadee_)

---

**Last Updated:** November 17, 2025  
**Tested On:** Docker 20.10+, Docker Compose 2.0+  
**Status:** ✅ All tests passing
