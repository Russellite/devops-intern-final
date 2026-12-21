# DevOps Intern Final Assessment

[![CI](https://github.com/Russellite/devops-intern-final/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Russellite/devops-intern-final/actions/workflows/ci.yml)

**Name:** GIFT OKEREKE

**Assessment Date:** 2026-12-17

A practical DevOps project demonstrating Linux shell scripting, Docker,
CI/CD automation, workload scheduling with Nomad, and log monitoring
with Loki and Grafana.

## Project Objectives

- Automate system information and application health checks.
- Build and run a lightweight, secure NGINX container.
- Implement CI/CD with GitHub Actions.
- Deploy the application using HashiCorp Nomad.
- Collect and explore application logs using Loki and Grafana.
- Document implementation steps, verification results, and troubleshooting.

## Architecture

The planned workflow is:

GitHub → GitHub Actions → Container Registry → Nomad → NGINX

Loki and Grafana will provide log collection and visualization.

## Project Structure
```text
├── .github/workflows/
├── app/
├── docs/
│   └── screenshots/
├── monitoring/
├── nomad/
├── scripts/
├── .gitignore
└── README.md
```

## Prerequisites

- Ubuntu Linux
- Git
- Docker Engine
- Docker Compose
- ShellCheck
- GitHub account

Additional tools such as HashiCorp Nomad, Consul, Loki and Grafana
will be introduced in the relevant setup instructions.

## Shell Scripts

This project includes Bash scripts for Linux system information
and application health monitoring.

### 1. System Information Script

**File:** `scripts/sysinfo.sh`

Collects essential information about the Linux host, including:

- Current username and effective user ID.
- Hostname and Linux kernel version.
- Current date and time in ISO 8601 format.
- Disk usage.
- Memory usage.
- Docker daemon status.

**Usage:**

```bash
chmod +x scripts/sysinfo.sh
./scripts/sysinfo.sh
```

### 2. Application Health Check

**File:** `scripts/healthcheck.sh`

Checks whether an application is responding successfully over HTTP.

**Usage:**

```bash
./scripts/healthcheck.sh
```

The default endpoint is:

`http://localhost:8080`

You can also provide a custom URL:

```bash
./scripts/healthcheck.sh http://127.0.0.1:8080
```

**Health Check Behaviour:**

| Condition | Result | Exit Code |
|---|---|---|
| HTTP 200 | Healthy | 0 |
| Unexpected HTTP status | Unhealthy | 1 |
| Connection failure | Unreachable | 2 |

The script uses connection and request timeouts to avoid waiting indefinitely.

### 3. Script Validation

Both scripts use Bash strict error handling:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

Run ShellCheck against both scripts:

```bash
shellcheck scripts/sysinfo.sh scripts/healthcheck.sh
```

Validate Bash syntax:

```bash
bash -n scripts/sysinfo.sh
bash -n scripts/healthcheck.sh
```

Both scripts are tracked as executable files in Git.

### 4. Testing Results

The application health-check script was tested against:

- A successful HTTP 200 response.
- An HTTP 404 response.
- An unreachable endpoint.

#### Health Check Test Evidence

The screenshot below demonstrates the health-check script
handling successful HTTP responses, HTTP errors, and
connection failures.

![Health check test results](docs/screenshots/healthcheck-tests.png)

The script correctly distinguished successful and unsuccessful health checks.

## Task 3 — Containerisation

### 1. Overview

For this task, I containerised a static NGINX application using a custom Docker image based on the pinned `nginx:1.28-alpine-slim` image.

The implementation includes:
- Custom NGINX configuration serving the static application on port `8080`.
- A `/healthz` endpoint returning HTTP 200.
- Non-root NGINX execution.
- Docker HEALTHCHECK instruction.
- Build identifier injection using the `BUILD_SHA` build argument.
- A lightweight image below the required 60 MB limit.

### 2. Reference Application

The starting point for the application was the public GitHub repository:

[anilmaz/anil-tam-app](https://github.com/anilmaz/anil-tam-app)

I cloned the repository and adapted its static application for this assessment. I simplified the HTML and removed unnecessary frontend functionality, then implemented a custom Dockerfile and NGINX configuration to satisfy the assessment requirements.

### 3. Application Structure

```text
app/
├── Dockerfile
├── index.html
└── nginx.conf
```

### 4. Dockerfile and NGINX Configuration

The Dockerfile uses `nginx:1.28-alpine-slim` instead of the mutable `latest` tag.

Key implementation details:
- `ARG BUILD_SHA=unknown` accepts a build identifier.
- `LABEL` records the source revision as image metadata.
- `COPY` adds the custom NGINX configuration and application page.
- `sed` replaces the build identifier placeholder in the HTML and NGINX configuration.
- `USER nginx` runs NGINX as a non-root user.
- `EXPOSE 8080` documents the application port.
- `HEALTHCHECK` checks the `/healthz` endpoint.

The custom NGINX configuration listens on port 8080 and provides a `/healthz` endpoint that returns HTTP 200.

### 5. Building the Docker Image

From the repository root, I built the image using:

```bash
sudo docker build \
  --build-arg BUILD_SHA="$(git rev-parse --short HEAD)" \
  -t containercraft:local \
  ./app
```

The build completed successfully.

The build identifier injected during this test was `50323f0`.

### 6. Running the Container

I started the container using:

```bash
sudo docker run -d \
  --name containercraft-test \
  -p 8080:8080 \
  containercraft:local
```

The container started successfully and Docker reported its health status as `healthy`.

**Screenshot evidence:** ![Running Docker container](docs/screenshots/container-running.png) — shows the running container and its Docker health status.

### 7. Docker Image Size

I inspected the resulting image using:

```bash
sudo docker images containercraft:local
```

Observed output:

```text
IMAGE                  ID             DISK USAGE   CONTENT SIZE
containercraft:local   caf8d8cca5c8   20.5MB       5.72MB
```

The image has a reported disk usage of **20.5 MB**, comfortably below the assessment's 60 MB limit. Its reported content size is 5.72 MB.

**Screenshot evidence:** ![Docker image size](docs/screenshots/docker-image-size.png) — shows the image name, disk usage, and content size.

### 8. Application Verification

#### Homepage test

I tested the application using:

```bash
curl -i http://localhost:8080/
```

The application returned HTTP 200 OK.

Relevant response headers:

```text
HTTP/1.1 200 OK
Content-Type: text/html
X-Build-SHA: 50323f0
```

The returned HTML displayed the assessment information:

```html
<h1>ContainerCraft</h1>
<p>Simple NGINX application deployed with Docker.</p>

<h2>Assessment Information</h2>
<p>Name: Gift Okereke</p>
<p>Assessment Date: 17 December 2026</p>
<p>Build Identifier: 50323f0</p>
```

This confirmed that the static page was served successfully and the build identifier was injected correctly.

**Screenshot evidence:** ![Homepage response](docs/screenshots/homepage-response.png) — shows the successful homepage response and assessment information.

#### Health endpoint test

I tested the health endpoint using:

```bash
curl -i http://localhost:8080/healthz
```

Observed response:

```text
HTTP/1.1 200 OK
Server: nginx
Content-Type: text/plain
Content-Length: 2
X-Build-SHA: 50323f0

ok
```

The endpoint returned HTTP 200 with the expected `ok` response.

**Screenshot evidence:** ![Health endpoint response](docs/screenshots/healthz-response.png) — shows the successful health endpoint response.

### 9. Additional Validation

The following checks were also performed:

- Hadolint was used to lint the Dockerfile. The final check reported only the DL3066 informational message concerning the named non-root user.
- The container started successfully.
- Docker reported the container health status as `healthy`.
- NGINX served the application through port 8080.
- Both the homepage and health endpoint returned HTTP 200.
- The build identifier was visible in the HTML and the HTTP response header.
- The image remained below the required 60 MB limit.

### 10. Result

The NGINX application was successfully containerised and tested. The implementation satisfies the Task 3 requirements, including a pinned base image, custom NGINX configuration, non-root execution, health checking, build identifier injection, and the image-size limit.

## Task 4: GitHub Actions CI/CD Pipeline

This task implements an automated CI/CD pipeline using GitHub Actions.

The workflow validates the application, builds the Docker image, runs
container health checks, and verifies that the application is accessible.

### CI Pipeline

The GitHub Actions workflow performs the following steps:

1. Checks out the repository.
2. Sets up Docker.
3. Builds the NGINX application image.
4. Runs Hadolint to validate the Dockerfile.
5. Starts the application container.
6. Tests the application health endpoint.
7. Tests the application homepage.
8. Cleans up the test container.

### CI Failure Test

The pipeline was tested by introducing a deliberate failure to verify
that GitHub Actions correctly blocks an unsuccessful build.

![CI pipeline failure test](docs/screenshots/ci-gate-fails.png)

### Pipeline Result

After correcting the failure, the GitHub Actions workflow completed
successfully, with all pipeline jobs passing.

![Successful CI pipeline execution](docs/screenshots/ci-pipeline-success.png)

## Implementation Status

- [x] Repository initialization
- [x] System information script
- [x] Application health-check script
- [x] Dockerized NGINX application
- [x] GitHub Actions CI/CD pipeline
- [ ] Nomad deployment
- [ ] Loki log monitoring
- [ ] Grafana visualization
- [ ] Final documentation