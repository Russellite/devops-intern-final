# DevOps Intern Final Assessment

Name: GIFT OKEREKE
Date: 2026-12-17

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


├── .github/workflows/
├── app/
├── docs/
│   └── screenshots/
├── monitoring/
├── nomad/
├── scripts/
├── .gitignore
└── README.md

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


## Implementation Status

- [x] Repository initialization
- [x] System information script
- [x] Application health-check script
- [ ] Dockerized NGINX application
- [ ] GitHub Actions CI/CD pipeline
- [ ] Nomad deployment
- [ ] Loki log monitoring
- [ ] Grafana visualization
- [ ] Final documentation