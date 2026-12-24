# CAT Reloaded — Cloud & DevOps Task (Advanced Level)

## Architecture
- **web**: Custom static site built with `nginx:alpine`, serving `app/index.html` and `app/style22.css` internally on port `80`.
- **proxy**: `nginx:alpine` reverse proxy listening on host port `${APP_PORT}` (default `8080`) and forwarding requests to `web`.
- **CI**: GitHub Actions pipeline triggered on every push/PR to `main`, validating required files and `docker-compose.yml`, and building the Docker image.

## Build & Run (Docker)
\`\`\`bash
docker build -t cat-reloaded-web:1.0 .
docker run -d --name cat-reloaded-web -p 8080:80 cat-reloaded-web:1.0
\`\`\`

## Run with Docker Compose
\`\`\`bash
cp .env.example .env
docker compose up -d --build
\`\`\`

Access the app at `http://localhost:8080` (or `http://<server-ip>:8080`).
