# Complete Docker Testing & Deployment Guide

## 📋 Table of Contents

1. [End-to-End Testing (13 Steps)](#end-to-end-testing-13-steps)
2. [All Testing Commands](#all-testing-commands)
3. [Documentation Map](#documentation-map)
4. [Quick Commands](#quick-commands)

---

## End-to-End Testing (13 Steps)

Complete test workflow from the `DOCKER_GUIDE.md`:

### Step 1: Pre-Test Cleanup

```bash
# Stop any running instances
docker compose down

# Verify no containers are running
docker ps

# Clean up dangling images (optional)
docker image prune -f
```

**Expected:** No containers or images from tourly

---

### Step 2: Build & Start

```bash
# Build and start the entire stack
docker compose up --build -d

# Wait for health check to initialize
sleep 5

# Verify container is running
docker compose ps
```

**Expected Output:**
```
NAME         IMAGE           COMMAND                  SERVICE   STATUS                    PORTS
tourly-web   tourly:latest   "/docker-entrypoint…"   web       Up 5 seconds (healthy)   0.0.0.0:8080->80/tcp
```

---

### Step 3: Verify Health Status

```bash
# Check health status
docker compose ps

# View detailed health info
docker inspect tourly-web --format='{{json .State.Health}}' | python3 -m json.tool

# Expected: Status should be "healthy"
```

---

### Step 4: Test HTTP Connectivity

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

**Expected:** HTTP 200 OK with cache headers

---

### Step 5: Verify Security Headers

```bash
# Check all security headers
curl -I http://localhost:8080 | grep -E "X-|Cache|Referrer"

# Verify Gzip compression
curl -I -H "Accept-Encoding: gzip" http://localhost:8080 | grep -i "content-encoding"
```

**Expected Headers:**
```
X-Frame-Options: SAMEORIGIN
X-Content-Type-Options: nosniff
X-XSS-Protection: 1; mode=block
Referrer-Policy: no-referrer-when-downgrade
Cache-Control: max-age=3600
```

---

### Step 6: Monitor Logs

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

---

### Step 7: Test Resource Usage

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

**Expected (idle):**
```
Memory: ~3-5 MB (out of 256 MB limit)
CPU: <0.1%
PIDs: 3-4
```

---

### Step 8: Inspect Container Details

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

---

### Step 9: Test Development Bind Mount

```bash
# Verify bind mount is active
docker inspect tourly-web --format='{{range .Mounts}}{{printf "%v\n" .}}{{end}}'

# Check file sync (modify a file locally)
echo "<!-- Test -->" >> index.html
curl http://localhost:8080 | grep "Test"

# Revert the change
git checkout index.html
```

---

### Step 10: Load Testing (Optional)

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

---

### Step 11: Verify Image Metadata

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

---

### Step 12: Test Restart Policy

```bash
# Kill the container (should auto-restart due to restart: unless-stopped)
docker compose exec web kill 1

# Check status after restart
sleep 3
docker compose ps

# Should show "Up X seconds (healthy)"
```

---

### Step 13: Complete Health Check Sequence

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

## All Testing Commands

### Quick Reference

```bash
# STATUS & DIAGNOSTICS
docker compose ps                                # View container status
docker compose logs web --tail=50                # View recent logs
docker compose logs -f web                       # Follow logs live
docker compose stats --no-stream                 # Resource usage
docker compose config                            # View merged config

# HTTP TESTING
curl -I http://localhost:8080                    # Headers only
curl http://localhost:8080                       # Full response
curl -v http://localhost:8080                    # Verbose
curl -s http://localhost:8080 | head -50        # Get first 50 lines

# SECURITY VERIFICATION
curl -I http://localhost:8080 | grep "X-"       # Security headers
curl -I -H "Accept-Encoding: gzip" \
  http://localhost:8080 | grep -i encoding       # Gzip check

# CONTAINER INSPECTION
docker inspect tourly-web                        # Full details
docker inspect tourly-web --format='...'         # Formatted output
docker ps --filter "name=tourly"                 # Find container
lsof -i :8080                                    # Check port

# RESOURCE MONITORING
docker stats --no-stream                         # All containers
docker compose stats --no-stream                 # Compose containers
docker top tourly-web                            # Process list
docker diff tourly-web                           # File changes

# LOG MANAGEMENT
docker compose logs web                          # All logs
docker compose logs --tail 100 web               # Last 100 lines
docker compose logs --since 10m web              # Since 10 minutes
docker compose logs web | grep error             # Filter by text

# BUILD & START
docker compose build                             # Build only
docker compose build --no-cache                  # Force rebuild
docker compose up --build -d                     # Build & start
docker compose up -d                             # Start only

# STOP & CLEANUP
docker compose stop                              # Stop containers
docker compose down                              # Stop & remove
docker compose down -v                           # Remove volumes too
docker compose restart web                       # Restart service

# ADVANCED
docker compose exec web sh                       # Shell access
docker compose cp <file> web:/path              # Copy into container
docker compose top web                           # Process info
docker system df                                 # Disk usage
docker system prune -a                           # Deep cleanup
```

---

## Documentation Map

### For Quick Help (2-5 minutes)
- **DOCKER_QUICK_REFERENCE.md** — Commands at a glance
- **README.md** (Docker section) — Getting started

### For Overview (15-20 minutes)
- **DOCKER_SUMMARY.md** — Feature matrix and architecture
- **IMPLEMENTATION_CHECKLIST.md** — Verification checklist

### For Complete Guide (45-60 minutes)
- **DOCKER_GUIDE.md** — 694-line comprehensive guide
  - Quick Start
  - Prerequisites
  - Configuration
  - Build & Deployment
  - End-to-End Testing (13 steps)
  - Troubleshooting
  - Advanced Scenarios
  - Security Best Practices

### For Specific Tasks

| Task | File | Section |
|------|------|---------|
| Start application | README.md | Quick Start |
| Configure environment | DOCKER_GUIDE.md | Configuration |
| Run full tests | DOCKER_GUIDE.md | Section 5 |
| Troubleshoot issues | DOCKER_GUIDE.md | Section 6 |
| Advanced setup | DOCKER_GUIDE.md | Section 8 |
| Learn concepts | DOCKER_SUMMARY.md | Features |
| Quick commands | DOCKER_QUICK_REFERENCE.md | Full |

---

## Quick Commands

### Start & Stop

```bash
# Start with build
docker compose up --build -d

# Stop
docker compose down

# Restart
docker compose restart web
```

### Test & Verify

```bash
# Check status
docker compose ps

# HTTP test
curl -I http://localhost:8080

# View logs
docker compose logs web --tail=10
```

### Monitor & Debug

```bash
# Real-time monitoring
docker compose stats

# Follow logs
docker compose logs -f web

# Container shell
docker compose exec web sh
```

### Common Issues

```bash
# Port in use
WEB_PORT=9000 docker compose up -d

# Container won't start
docker compose logs web

# Clear everything
docker compose down -v
docker image prune -f
```

---

## Testing Checklist

Run through this before production deployment:

- [ ] **Build Phase**
  - [ ] `docker compose build` succeeds
  - [ ] No errors in build output
  - [ ] Image size reasonable (~30-40 MB)

- [ ] **Runtime Phase**
  - [ ] `docker compose up -d` succeeds
  - [ ] `docker compose ps` shows "healthy"
  - [ ] No restart loops

- [ ] **HTTP Tests**
  - [ ] `curl http://localhost:8080` returns 200
  - [ ] HTML content is complete
  - [ ] All assets load

- [ ] **Security**
  - [ ] Security headers present
  - [ ] All "X-" headers visible
  - [ ] Non-root user running

- [ ] **Performance**
  - [ ] Memory usage <50 MB
  - [ ] CPU usage <1% idle
  - [ ] Response time <100ms

- [ ] **Logging**
  - [ ] Logs accessible
  - [ ] No errors visible
  - [ ] Rotation working

---

## Next Steps

1. **Read** → README.md Docker section
2. **Run** → `docker compose up --build -d`
3. **Test** → Execute all 13 testing steps above
4. **Deploy** → Follow production deployment in DOCKER_GUIDE.md
5. **Monitor** → Use docker compose logs and stats

---

**Complete documentation available in DOCKER_GUIDE.md (694 lines)**

For questions, see DOCKER_GUIDE.md Troubleshooting section.
