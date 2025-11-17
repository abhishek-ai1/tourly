# Docker Quick Reference Card

Print this for quick access to common commands.

---

## 🚀 GET STARTED (3 Commands)

```bash
git clone https://github.com/abhishek-ai1/tourly.git
cd tourly
docker compose up --build -d
```

Access at: **http://localhost:8080**

---

## 📋 BASIC COMMANDS

| Task | Command |
|------|---------|
| **Start** | `docker compose up -d` |
| **Build** | `docker compose build` |
| **Rebuild** | `docker compose up --build -d` |
| **Stop** | `docker compose stop` |
| **Remove** | `docker compose down` |
| **Remove all** | `docker compose down -v` |
| **Logs** | `docker compose logs -f web` |
| **Status** | `docker compose ps` |
| **Resources** | `docker compose stats` |

---

## 🧪 TESTING

```bash
# Health check
docker compose ps

# HTTP test
curl -I http://localhost:8080

# Full test sequence
curl http://localhost:8080 | head -50
docker compose logs web --tail=20
docker compose stats --no-stream
```

---

## ⚙️ CONFIGURATION

```bash
# Copy template
cp .env.example .env

# Edit environment variables
nano .env

# Common overrides
WEB_PORT=9000 docker compose up -d
TZ=Asia/Kolkata docker compose up -d
```

---

## 🔍 DEBUGGING

```bash
# View logs
docker compose logs web

# Follow logs real-time
docker compose logs -f web

# Get last 50 lines
docker compose logs web --tail=50

# Container details
docker inspect tourly-web

# Access shell
docker compose exec web sh
```

---

## 📊 MONITORING

```bash
# Resource usage
docker compose stats

# Single snapshot
docker compose stats --no-stream

# Container processes
docker ps

# Network info
docker network ls
```

---

## 🛠️ MAINTENANCE

```bash
# Force restart
docker compose restart web

# Rebuild from scratch
docker compose down -v
docker compose up --build -d

# Clean up unused images
docker image prune -f

# Clean up all
docker system prune -a
```

---

## 🚨 TROUBLESHOOTING

| Problem | Solution |
|---------|----------|
| **Port in use** | `WEB_PORT=9000 docker compose up -d` |
| **Won't start** | `docker compose logs web` |
| **Slow startup** | `sleep 5 && docker compose ps` |
| **Changes not showing** | `docker compose restart web` |
| **High memory** | Check: `docker compose stats` |

---

## 📚 DOCUMENTATION

- **Complete Guide:** `DOCKER_GUIDE.md` (694 lines)
- **Summary:** `DOCKER_SUMMARY.md` (comprehensive overview)
- **Main README:** `README.md` (Docker sections)

---

## 🎯 END-TO-END TEST

```bash
# Run complete test (from DOCKER_GUIDE.md section 13)
echo "=== Starting Tourly Stack ==="
docker compose down -v
docker compose up --build -d
sleep 5

echo "=== Status ==="
docker compose ps

echo "=== HTTP Test ==="
curl -I http://localhost:8080

echo "=== Security Headers ==="
curl -s -I http://localhost:8080 | grep -E "X-|Cache"

echo "=== Logs ==="
docker compose logs web --tail=5

echo "=== Resources ==="
docker compose stats --no-stream

echo "=== Test Complete ==="
```

---

## 📦 IMAGE INFO

```bash
# Image size
docker image ls tourly:latest

# Image labels
docker inspect tourly:latest --format='{{json .Config.Labels}}'

# Image layers
docker image history tourly:latest
```

---

## 🔐 SECURITY FEATURES

✅ Non-root user (nginx uid 101)  
✅ Security headers configured  
✅ Read-only mounts (dev)  
✅ Resource limits enabled  
✅ Alpine Linux base  

---

## 📝 FILES CREATED

```
Dockerfile                    1.8K  (Multi-stage build)
docker-compose.yml            988B  (Production config)
docker-compose.override.yml   711B  (Dev overrides)
nginx.conf                    2.3K  (Web server config)
.dockerignore                 241B  (Build exclusions)
.env.example                  710B  (Config template)
DOCKER_GUIDE.md               15K   (Comprehensive guide)
DOCKER_SUMMARY.md             9.2K  (Implementation summary)
```

---

## 📞 QUICK HELP

- **First time?** Read `README.md` Docker section
- **Need details?** Check `DOCKER_GUIDE.md`
- **Overview wanted?** See `DOCKER_SUMMARY.md`
- **Quick answers?** Use this card

---

## ✅ VERIFICATION CHECKLIST

- [ ] Docker installed: `docker --version`
- [ ] Compose installed: `docker compose version`
- [ ] Clone repo: `git clone ...`
- [ ] Build: `docker compose build`
- [ ] Start: `docker compose up -d`
- [ ] Test: `curl http://localhost:8080`
- [ ] Logs: `docker compose logs web`
- [ ] Status: `docker compose ps` → should show "healthy"

---

**Status:** Production Ready ✅  
**Last Updated:** Nov 17, 2025  
**Tested:** Docker 20.10+, Compose 2.0+
