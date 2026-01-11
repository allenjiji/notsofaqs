# Local Development Guide (Docker Recommended)

This is the **only** guide you need to run the full stack locally. We use Docker to ensure your local environment matches production perfectly.

## Prerequisites
- **Docker Desktop**: Install and ensure it is running.

## Quick Start in 3 Steps

### 1. Setup Local Domains (One-time)
We use subdomains (like `demo.localhost.localdomain`) to separate tenants, just like in production. Run this script to configure your computer to recognize them.

```bash
sudo ./scripts/setup-hosts.sh
```
*Enter your password when prompted. This adds entries to your `/etc/hosts` file.*

### 2. Start the App
Run this command to build and start all services (Rails, AI API, Database, Qdrant, Frontends).

```bash
docker-compose up --build
```
*First run may take a few minutes to download images.*

### 3. Access the Apps
Once the logs settle, your apps are live:

| Application | URL |
| :--- | :--- |
| **Landing Page** | [http://localhost:3000](http://localhost:3000) |
| **Hosted Chat (Demo)** | [http://demo.localhost.localdomain:3000/ask](http://demo.localhost.localdomain:3000/ask) |
| **Tenant Dashboard** | [http://demo.localhost.localdomain:3000/manage](http://demo.localhost.localdomain:3000/manage) |
| **Admin Dashboard** | [http://admin.localhost.localdomain:3000](http://admin.localhost.localdomain:3000) |

---

## Common Commands

**Stop everything:**
```bash
docker-compose down
```

**View logs:**
```bash
docker-compose logs -f
```

**Restart a specific service (e.g., rails):**
```bash
docker-compose restart rails
```

**Open Rails Console:**
```bash
docker-compose exec rails bin/rails console
```
