<div align="center">
  
  ![GitHub repo size](https://img.shields.io/github/repo-size/codewithsadee/tourly)
  ![GitHub stars](https://img.shields.io/github/stars/codewithsadee/tourly?style=social)
  ![GitHub forks](https://img.shields.io/github/forks/codewithsadee/tourly?style=social)
[![Twitter Follow](https://img.shields.io/twitter/follow/codewithsadee_?style=social)](https://twitter.com/intent/follow?screen_name=codewithsadee_)
  [![YouTube Video Views](https://img.shields.io/youtube/views/FYFmQEpZywc?style=social)](https://youtu.be/FYFmQEpZywc)

  <br />
  <br />
  
  <img src="./readme-images/project-logo.png" />

  <h2 align="center">Tourly - Travel website</h2>

  Tourly is fully responsive travel website, <br />Responsive for all devices, built using HTML, CSS, and JavaScript.

  <a href="https://codewithsadee.github.io/tourly/"><strong>➥ Live Demo</strong></a>

</div>

<br />

### Demo Screeshots

![Tourly Desktop Demo](./readme-images/desktop.png "Desktop Demo")

### Prerequisites

Before you begin, ensure you have met the following requirements:

* [Git](https://git-scm.com/downloads "Download Git") must be installed on your operating system.

### Run Locally

To run **Tourly** locally, run this command on your git bash:

Linux and macOS:

```bash
sudo git clone https://github.com/codewithsadee/tourly.git
```

Windows:

```bash
git clone https://github.com/codewithsadee/tourly.git
```

### Contact

If you want to contact with me you can reach me at [Twitter](https://www.twitter.com/codewithsadee).

### License

This project is **free to use** and does not contains any license.

## Run with Docker

You can build and run this project in a container using Docker. From the repository root run:

```bash
# Build the image (tagged `tourly:latest`)
docker build -t tourly:latest .

# Run the container and map port 8080 on your host to port 80 in the container
docker run -d --rm -p 8080:80 --name tourly tourly:latest

# Visit http://localhost:8080 in your browser
```

To stop the running container:

```bash
docker stop tourly
```

## Run with Docker Compose (recommended)

This repository includes production-ready `docker-compose.yml` with a development override (`docker-compose.override.yml`) that bind-mounts the project for live editing.

### Quick Start

```bash
# Build and start in background (detached)
docker compose up --build -d

# View logs
docker compose logs -f web

# Stop and remove
docker compose down
```

### Configuration

Copy `.env.example` to `.env` and customize:

```bash
cp .env.example .env
# Edit .env with your preferences
```

Key variables:
- `WEB_PORT`: Host port to access the site (default: 8080)
- `TZ`: Timezone for the container (default: UTC)
- Resource limits (CPU/memory) for production vs. development

### Features

**Production (`docker-compose.yml`):**
- Multi-stage Docker build for security and optimization
- Non-root nginx user (enhanced security)
- Health checks with automatic restart
- Resource limits (CPU: 1 core, Memory: 256MB)
- Structured JSON logging with rotation (10MB max, 3 files)
- Container metadata labels for orchestration
- Explicit network configuration

**Development Override (`docker-compose.override.yml`):**
- Bind-mounts local files for live editing (read-only)
- Higher resource limits for development convenience
- More verbose logging (20MB, 5 files)
- Automatic reload on file changes

### Advanced Usage

**Check container health:**
```bash
docker compose ps                    # View health status
docker compose logs --tail=50 web    # View recent logs
```

**Scale or run multiple instances:**
```bash
docker compose up -d --scale web=2   # Run 2 instances (requires load balancer)
```

**Use custom environment variables:**
```bash
WEB_PORT=9000 docker compose up      # Override port via environment
```

**Production deployment (without override):**
```bash
docker compose -f docker-compose.yml up -d   # Uses only production settings
```

### Troubleshooting

**Port already in use:**
```bash
# Find and stop the conflicting container
docker ps | grep 8080
docker stop <container_id>

# Or use a different port
WEB_PORT=9000 docker compose up -d
```

**Container crashes or won't stay running:**
```bash
# Check logs for errors
docker compose logs web

# Verify health check
docker compose ps   # Look for "health" status
```

**Changes not appearing in development:**
- The override mount is read-only for safety. To make it writable, edit `docker-compose.override.yml` and change `./:/usr/share/nginx/html:ro` to `./:/usr/share/nginx/html`.
- Verify mount is active: `docker inspect tourly-web | grep Mounts`

**Slow performance:**
- Check resource limits in `docker-compose.yml` (may be too low).
- Monitor logs: `docker compose logs --tail=100 web | tail -50`

### Performance & Security

- **Security:** Nginx runs as non-root user (uid 101) inside the container.
- **Image size:** Multi-stage build uses Alpine Linux (~20MB base).
- **Healthcheck:** Verifies nginx is responding every 30 seconds.
- **Logging:** JSON-format logs are rotated automatically to prevent disk bloat.
- **Resource management:** Production limits prevent runaway processes; dev limits are generous for comfort.

### Docker Hub & Registry

To push the image to Docker Hub or a private registry:

```bash
# Build the image
docker build -t yourusername/tourly:latest .

# Login to Docker Hub
docker login

# Push
docker push yourusername/tourly:latest

# Pull on another machine
docker pull yourusername/tourly:latest
docker run -d -p 8080:80 yourusername/tourly:latest
```
