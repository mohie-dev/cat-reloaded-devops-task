# CAT Reloaded — Cloud & DevOps Task (Advanced Level)

![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04.5_LTS-E95420?logo=ubuntu&logoColor=white)
![AWS EC2](https://img.shields.io/badge/AWS-EC2-FF9900?logo=amazonaws&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-29.10.2-2496ED?logo=docker&logoColor=white)
![Docker Compose](https://img.shields.io/badge/Docker_Compose-v5.8.1-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Alpine-009639?logo=nginx&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/CI-GitHub_Actions-2088FF?logo=githubactions&logoColor=white)

A complete Cloud & DevOps hands-on project built on an **AWS EC2 Ubuntu server**, covering Linux administration, networking, local DNS mapping, containerization with **Docker**, multi-service orchestration with **Docker Compose** (Nginx reverse proxy), and automated validation/builds using **GitHub Actions**.

---

## End-to-End Workflow (From EC2 to GitHub)

```mermaid
flowchart TD
    A["1. AWS EC2 Provisioning<br/>Ubuntu 24.04.5 LTS"] --> B["2. SSH Remote Access<br/>Key-pair login via PowerShell"]
    B --> C["3. Linux Filesystem & CLI<br/>Create structure, copy, rename,<br/>sed, grep, nano, commands.txt"]
    C --> D["4. Soft Link & Local DNS<br/>ln -s ../app/index.html<br/>/etc/hosts: 8.8.8.8 mohie.com"]
    D --> E["5. Docker Containerization<br/>Dockerfile + .dockerignore<br/>Build & run cat-reloaded-web:1.0"]
    E --> F["6. Docker Compose Stack<br/>web + proxy (Nginx)<br/>.env & .env.example"]
    F --> G["7. Git & GitHub Publishing<br/>Branch main, public repo<br/>PAT (repo + workflow scopes)"]
    G --> H["8. GitHub Actions CI<br/>Validate files & Compose syntax<br/>Build Docker image on push/PR"]
```

---

## Architecture Overview

```mermaid
flowchart LR
    Client(["Browser / curl"]) -->|"HTTP :8080"| Proxy

    subgraph Host["AWS EC2 Server (Ubuntu 24.04.5 LTS)"]
        subgraph Network["Docker Network: devops-task_default"]
            Conf["nginx/default.conf<br/>(read-only bind mount)"]
            Proxy["proxy container<br/>nginx:alpine<br/>Ports: 8080 -> 80"]
            Web["web container<br/>cat-reloaded-web:1.0<br/>Expose: 80"]
            Conf -.-> Proxy
            Proxy -->|"Reverse Proxy"| Web
        end
    end

    subgraph GitHub["GitHub Automation"]
        Repo["cat-reloaded-devops-task<br/>(branch: main)"]
        CI["GitHub Actions<br/>.github/workflows/ci.yml"]
        Repo -->|"push / pull_request"| CI
        CI -->|"Validate & Build"| Status(["Success / Failed"])
    end
```

- **`web` (`devops-task-web-1`)**: Built from the local `Dockerfile` based on `nginx:alpine` (Nginx `1.31.11`), serving `app/index.html` and `app/style22.css` internally on port `80` (not exposed directly to the host in Compose).
- **`proxy` (`devops-task-proxy-1`)**: Runs `nginx:alpine` as a reverse proxy on host port `8080`, mounting `./nginx/default.conf` as read-only to `/etc/nginx/conf.d/default.conf` and forwarding traffic to `web`.
- **CI Pipeline**: Runs automatically on every `push` and `pull_request` targeting `main`, verifying required files, checking `docker-compose.yml` validity, and building the Docker image.

---

## Server Environment

Verified directly on the AWS EC2 instance during setup:

| Component | Details |
|---|---|
| **OS** | Ubuntu 24.04.5 LTS (`noble`) |
| **Kernel** | `7.0.0-1021-aws x86_64` |
| **Memory** | `909 MiB` RAM (no swap) |
| **Root Disk** | `6.8 GiB` total (`2.7 GiB` used / `4.1 GiB` available initially) |
| **Docker** | `29.10.2` (build `57d3ebd`) |
| **Docker Compose** | `v5.8.1` |

---

## Project Structure

```text
cat-reloaded-devops-task/
├── .github/
│   └── workflows/
│       └── ci.yml              # GitHub Actions CI pipeline
├── app/
│   ├── index.html              # Static "Hello World!" page (259 bytes)
│   └── style22.css             # Renamed from style.css (143 bytes)
├── logs/
│   ├── index-backup.html       # Copy of index.html before CSS rename (257 bytes)
│   └── index-link.html         # Soft link -> ../app/index.html (git mode 120000)
├── nginx/
│   └── default.conf            # Reverse proxy config (mounted read-only)
├── scripts/                    # Reserved scripts directory
├── .dockerignore               # Excludes unnecessary files from build context
├── .env.example                # Environment variables template (.env is gitignored)
├── .gitignore                  # Ignores .env so local config is not committed
├── commands.txt                # 14 documented Linux commands with explanations
├── docker-compose.yml          # Multi-container setup (web + proxy)
├── Dockerfile                  # Builds cat-reloaded-web:1.0 from nginx:alpine
└── README.md                   # Project documentation
```

---

## Step-by-Step Implementation

### 1. AWS EC2 Setup & SSH Connection
- Launched an AWS EC2 instance running **Ubuntu 24.04.5 LTS**.
- Connected via SSH from Windows PowerShell using the EC2 `.pem` key pair.
- Checked system health and tooling: `whoami`, `uname -a`, `lsb_release -a`, `free -h`, `df -h`, `docker --version`, `docker compose version`, and `sudo systemctl status docker`.

### 2. Linux Structure & File Operations
- Created the directory layout with `mkdir -p ~/devops-task/{app,logs,scripts}`.
- Authored `app/index.html` (`Hello World!` page) and `app/style.css` using `nano`.
- Listed contents with `ls -la` and `ls -R`.
- Backed up `app/index.html` to `logs/index-backup.html` (`cp`).
- Renamed `app/style.css` to `app/style22.css` (`mv`) and updated the `<link>` tag inside `app/index.html` using `sed -i 's/style.css/style22.css/' app/index.html`.
- Created a symbolic link inside `logs/` (`ln -s ../app/index.html logs/index-link.html`), inspected it with `ls -l` and `readlink`, and read its contents via `cat logs/index-link.html`.
- Searched inside `app/index.html` using `grep "Hello"`, `grep -n "Hello"`, and `grep -in "hello"` (matched line `9`).
- Documented **14 Linux commands** with short descriptions in `commands.txt`.

### 3. Networking & Local DNS Mapping
- Verified outbound connectivity:
  - `ping -c 4 google.com` → resolved `142.251.20.102`, 4/4 received, `0%` loss, avg **`1.615 ms`**.
  - `ping -c 4 8.8.8.8` → 4/4 received, `0%` loss, avg **`1.146 ms`**.
- Mapped a custom domain (`mohie.com`) locally to `8.8.8.8` via `/etc/hosts`:
  ```bash
  echo "8.8.8.8 mohie.com" | sudo tee -a /etc/hosts
  ping -c 4 mohie.com
  ```
  - Result: `PING mohie.com (8.8.8.8)`, 4/4 received, `0%` loss, avg **`1.108 ms`**.

### 4. Docker (Single Container)
- Created `Dockerfile` based on `nginx:alpine` copying `app/` into `/usr/share/nginx/html/`, plus a `.dockerignore` file.
- Built image `cat-reloaded-web:1.0` (`102 MB` disk usage, `28.8 MB` content size).
- Ran the container with port mapping (`-p 8080:80`), checked `docker ps` and `docker logs`, and verified `curl http://localhost:8080` returned the `Hello World!` HTML page.
- Stopped and removed the standalone container before transitioning to Docker Compose.

### 5. Docker Compose (Multi-Service Stack)
- Added a second service (`proxy` using `nginx:alpine`) with `./nginx/default.conf` mounted read-only.
- Configured `.env.example` (committed) and `.env` (excluded via `.gitignore`).
- Validated configuration using `docker compose config`.
- Launched the stack with `docker compose up -d --build`.
- Confirmed both `devops-task-web-1` (`80/tcp` internal) and `devops-task-proxy-1` (`0.0.0.0:8080->80/tcp`) were up and serving `Hello World!` via `curl http://localhost:8080`.

### 6. GitHub Actions CI Pipeline
Created `.github/workflows/ci.yml` triggered on `push` and `pull_request` to `main`:
1. **Checkout repository** (`actions/checkout@v4`).
2. **Validate required files exist** (`app/index.html`, `app/style22.css`, `Dockerfile`, `docker-compose.yml`, `commands.txt`).
3. **Validate `docker-compose.yml` syntax** (`cp .env.example .env && docker compose config -q`).
4. **Build Docker image** (`docker build -t cat-reloaded-web:ci .`).

### 7. Publishing to GitHub
- Initialized Git inside `~/devops-task`, renamed the default branch to `main`, committed all 13 tracked files (excluding `.env`), and pushed to the public repository `mohie-dev/cat-reloaded-devops-task` (initial commit `777e222`).

---

## Documented Commands (`commands.txt`)

| # | Command | Purpose |
|---|---|---|
| 1 | `pwd` | Print current working directory |
| 2 | `mkdir -p devops-task/{app,logs,scripts}` | Create nested project directories |
| 3 | `touch app/index.html` | Create an empty HTML file |
| 4 | `ls -la` | List all files including hidden files with details |
| 5 | `ls -R` | Recursively list directories and contents |
| 6 | `cp app/index.html logs/index-backup.html` | Copy `index.html` into `logs/` |
| 7 | `mv app/style.css app/style22.css` | Rename stylesheet |
| 8 | `ln -s ../app/index.html logs/index-link.html` | Create a symbolic link |
| 9 | `cat logs/index-link.html` | Read target file content through the symlink |
| 10 | `grep -n "Hello" app/index.html` | Search for `"Hello"` with line number |
| 11 | `ping -c 4 8.8.8.8` | Test connectivity to Google Public DNS |
| 12 | `cd ~/devops-task` | Move into the project directory |
| 13 | `echo "8.8.8.8 mohie.com" \| sudo tee -a /etc/hosts` | Add local DNS override |
| 14 | `ping -c 4 mohie.com` | Ping `8.8.8.8` via custom domain |

---

## What I Learned (New Concepts!)

```mermaid
flowchart LR
    subgraph Symlink["Linux Soft Link"]
        L["logs/index-link.html<br/>(lrwxrwxrwx)"] -.->|"points to ../app/index.html"| O["app/index.html"]
    end

    subgraph DNS["Local DNS (/etc/hosts)"]
        P["ping -c 4 mohie.com"] --> H["/etc/hosts lookup"]
        H -->|"8.8.8.8 mohie.com"| G["8.8.8.8<br/>(4/4 received, ~1.11 ms)"]
    end
```

1. **Linux Soft Links (Symbolic Links):**
   Before this task, I hadn't worked with soft links in Linux. I learned how `ln -s <target> <link-name>` creates a pointer file (permissions `lrwxrwxrwx`, Git mode `120000`) instead of duplicating data, why relative paths (`../app/index.html`) matter relative to the link's own directory (`logs/`), and how `readlink` shows the target while `cat` reads the linked file's content seamlessly.
2. **Pinging `8.8.8.8` Using a Custom Domain (`/etc/hosts`):**
   I didn't know before that you can map a custom domain name to any IP address locally without buying a domain or touching external DNS. By appending `8.8.8.8 mohie.com` to `/etc/hosts` (with `sudo tee -a /etc/hosts`), Linux checks that local hosts file before querying an external DNS server, so `ping -c 4 mohie.com` resolves directly to `8.8.8.8` on this machine.

---

## Challenges & How I Fixed Them

| Challenge | Root Cause | Fix |
|---|---|---|
| `Could not resolve hostname your_public_ip` | Ran SSH example command with placeholder text instead of real IP | Replaced with the EC2 instance's public IP |
| `ping` to EC2 public IP showed `100% packet loss` | AWS EC2 Security Group blocks inbound ICMP by default | Verified internet connectivity via outbound pings (`8.8.8.8`, `google.com`) |
| `proxy` failed: `not a directory` bind-mount error | Saved Nginx config as `nginx/default.confy` by mistake, so Docker created an empty `nginx/default.conf/` folder | Removed the directory (`rmdir nginx/default.conf`), created `nginx/default.conf`, deleted `default.confy`, and re-ran `docker compose up -d --build` |
| `git init -b main` warned & stayed on `master` | Ran plain `git init` first | Renamed the branch using `git branch -m main` |
| `Password authentication is not supported` on push | GitHub deprecated account password auth for Git operations | Created a classic Personal Access Token (PAT) |
| `[remote rejected]` for `.github/workflows/ci.yml` | PAT only had `repo` scope, missing `workflow` scope | Edited token settings to enable `workflow` alongside `repo`, then pushed again |

---

## How to Build & Run

### Option 1: Docker CLI
```bash
docker build -t cat-reloaded-web:1.0 .
docker run -d --name cat-reloaded-web -p 8080:80 cat-reloaded-web:1.0
curl http://localhost:8080
```

### Option 2: Docker Compose (Recommended)
```bash
cp .env.example .env
docker compose config
docker compose up -d --build
docker compose ps
curl http://localhost:8080
```

Stop the Compose stack when finished:
```bash
docker compose down
```

---

## Screenshots

> Add your screenshots inside a `screenshots/` folder at the repository root using the filenames below (or adjust the paths to match your files).

### 1. AWS EC2 Setup & SSH Connection
![EC2 SSH Connection](screenshots/01-ec2-ssh.png)

### 2. Linux Structure, `grep`, and Soft Link
![Linux Structure and Soft Link](screenshots/02-linux-softlink.png)

### 3. Local DNS (`/etc/hosts`) & `ping mohie.com`
![Ping mohie.com](screenshots/03-ping-mohie-com.png)

### 4. Docker & Docker Compose Running
![Docker Compose Status](screenshots/04-docker-compose.png)

### 5. Website Output (`Hello World!`)
![Hello World Output](screenshots/05-website-output.png)

### 6. GitHub Actions CI Pipeline
![GitHub Actions CI](screenshots/06-github-actions-ci.png)

---

## Author

**Abdelrahman Mohamed Mohie** (`@mohie-dev`)