# DevOps Intern Final Assessment

[![CI](https://github.com/Russellite/devops-intern-final/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Russellite/devops-intern-final/actions/workflows/ci.yml)

**Name:** GIFT OKEREKE

**Assessment Date:** 2026-12-17

**Submission Date:** 2026-12-24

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

The project implements an end-to-end workflow from source control to
container deployment and centralized log monitoring.

```text
Developer
   |
   v
GitHub Repository
   |
   v
GitHub Actions (CI)
   |
   v
GitHub Container Registry (GHCR)
   |
   v
Nomad ------> Consul (service registration and health checks)
   |
   v
Docker Container (NGINX)
   |
   v
Promtail
   |
   v
Loki
   |
   v
Grafana (log exploration)
```

GitHub Actions builds, validates and tests the application image before
publishing it to GHCR. Nomad deploys the selected image, while Consul
monitors application health. Promtail collects container logs and sends
them to Loki for querying and exploration through Grafana.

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

The following versions were used and verified during implementation:

| Tool | Version |
|---|---|
| Ubuntu Linux | Working environment |
| Git | 2.43.0 |
| Docker Engine | 29.10.2 |
| Docker Compose | 5.8.1 |
| HashiCorp Nomad | 2.1.1 |
| HashiCorp Consul | 2.1.1 |
| ShellCheck | 0.9.0 |
| Grafana Loki | 3.4.2 |
| Grafana Promtail | 3.4.2 |
| Grafana | 11.5.2 |

You will also need:

- A GitHub account.
- Access to GitHub Container Registry (GHCR).
- An Ubuntu environment capable of running Docker containers.
- Nomad and Consul configured for the deployment environment.

The versions above document the tested environment. They are not a
claim that every version is the minimum supported version.

## Quick Start

Follow these steps to clone the repository, build the Docker image, and
verify that the application is running.

```bash
git clone https://github.com/Russellite/devops-intern-final.git
cd devops-intern-final
docker build --build-arg BUILD_SHA="$(git rev-parse --short HEAD)" -t containercraft:local ./app
docker run -d --name containercraft-quickstart -p 8080:8080 containercraft:local
curl -i http://localhost:8080/
curl -i http://localhost:8080/healthz
```

The homepage should return HTTP 200 and display the ContainerCraft
application. The health endpoint should also return HTTP 200.

To remove the test container after verification:

```bash
docker rm -f containercraft-quickstart
```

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

## Task 5: Nomad Deployment

This task deploys the containerised NGINX application using HashiCorp Nomad
with Consul service registration and health monitoring.

### 1. Deployment Overview

The application is deployed as a Nomad service job using the Docker driver.
Nomad pulls the image from GitHub Container Registry (GHCR), allocates a
dynamic host port, and maps it to the application's container port 8080.

Consul registers the service and continuously checks the application's
HTTP health endpoint.

**Deployment architecture:**

GitHub Actions → GHCR → Nomad → Docker → NGINX

Consul provides service registration and health monitoring.

### 2. Nomad Job Configuration

The job specification is located at:

`nomad/nginx-app.nomad.hcl`

The configuration includes:

- **Job type:** service
- **Task group:** web
- **Task:** nginx
- **Driver:** Docker
- **Image repository:** `ghcr.io/russellite/devops-intern-final`
- **Image tag:** Parameterised through the `image_tag` HCL variable.
- **Container port:** 8080
- **Host port:** Dynamically allocated by Nomad.

The image tag is supplied at deployment time rather than hardcoded into
the job specification. This allows a specific CI-built image to be deployed
using its commit SHA.

### 3. Resource Allocation

The task is configured with the following resources:

| Resource | Allocation |
|---|---:|
| CPU | 100 MHz |
| Memory | 64 MiB |

These values meet the assessment requirements. No resource allocation
deviation was necessary.

### 4. Service Discovery and Health Checks

The application is registered with Consul under the service name
`nginx-app`.

Consul performs an HTTP health check against `/healthz` using the
dynamically allocated service port.

| Setting | Configuration |
|---|---|
| Check name | `nginx-http-health` |
| Check type | HTTP |
| Endpoint | `/healthz` |
| Interval | 10 seconds |
| Timeout | 2 seconds |

The health check returned HTTP 200, and Consul reported its status as
`passing`.

![Consul HTTP health check passing](docs/screenshots/consul-health-check.png)

### 5. Deployment Policies

The Nomad job defines deployment, restart, and rescheduling policies.

**Rolling update configuration:**

- `max_parallel = 1`
- `min_healthy_time = "10s"`
- `healthy_deadline = "2m"`
- `auto_revert = true`

These settings allow one allocation to be updated at a time and enable
automatic rollback if a deployment fails its health requirements.

**Restart policy:**

- Maximum attempts: 3
- Interval: 5 minutes
- Delay: 15 seconds
- Mode: fail

**Rescheduling policy:**

- Initial delay: 30 seconds
- Delay function: exponential
- Maximum delay: 5 minutes
- Unlimited retries: enabled

### 6. Job Validation

The job specification was validated using:

```bash
nomad job validate \
  -var="image_tag=a0262e3e0f994dfecbdf2c225ada5110a5b17df8" \
  nomad/nginx-app.nomad.hcl
```

Nomad reported:

`Job validation successful`

![Nomad job validation](docs/screenshots/nomad-job-validate.png)

### 7. Deployment Planning

Before deployment, a scheduler dry-run was performed:

```bash
nomad job plan \
  -var="image_tag=a0262e3e0f994dfecbdf2c225ada5110a5b17df8" \
  nomad/nginx-app.nomad.hcl
```

The scheduler reported:

`All tasks successfully allocated.`

![Nomad job plan](docs/screenshots/nomad-job-plan.png)

### 8. Deploying the Application

The job was submitted using:

```bash
nomad job run \
  -check-index 0 \
  -var="image_tag=a0262e3e0f994dfecbdf2c225ada5110a5b17df8" \
  nomad/nginx-app.nomad.hcl
```

The deployment completed successfully.

The deployment reported:

- Desired allocations: 1
- Placed allocations: 1
- Healthy allocations: 1
- Unhealthy allocations: 0
- Deployment status: successful

![Successful Nomad deployment](docs/screenshots/nomad-job-run.png)

### 9. Job and Allocation Verification

The overall job status was checked using:

```bash
nomad job status nginx-app
```

The job reported `running`, with one healthy allocation and a successful
latest deployment.

![Nomad job status](docs/screenshots/nomad-job-status.png)

The allocation was inspected using:

```bash
nomad alloc status 53c71680
```

The allocation reported:

- Client status: running
- Deployment health: healthy
- Task status: running
- Dynamic host port: 27824
- Container port: 8080
- CPU allocation: 100 MHz
- Memory allocation: 64 MiB
- Total restarts: 0

The allocated host port is dynamic and may differ when the job is deployed
again.

![Nomad allocation status](docs/screenshots/nomad-alloc-status.png)

### 10. Application Health Verification

The deployed application was tested through its dynamically allocated port.

**Health-check script:**

```bash
PORT=27824
./scripts/healthcheck.sh http://localhost:$PORT/healthz
```

Result:

`OK: http://localhost:27824/healthz returned HTTP 200`

![Nomad application health-check script](docs/screenshots/nomad-healthcheck-script.png)

**Homepage test:**

```bash
curl -i http://localhost:$PORT/
```

The homepage returned `HTTP/1.1 200 OK` and displayed the ContainerCraft
application information.

The response also included the deployed image's build identifier:

`X-Build-SHA: a0262e3e0f994dfecbdf2c225ada5110a5b17df8`

![Nomad application homepage response](docs/screenshots/nomad-homepage-response.png)

**Consul health verification:**

```bash
curl -s localhost:8500/v1/health/checks/nginx-app | head -c 600
 ```

Consul reported:

- Check name: `nginx-http-health`
- Status: `passing`
- Output: HTTP GET to the allocated health endpoint returned `200 OK`.
- Check interval: 10 seconds
- Check timeout: 2 seconds

These results confirm that the application was running and that Consul
was successfully monitoring its health.

### 11. Task 5 Result

The NGINX application was successfully deployed using HashiCorp Nomad.
The job passed validation and planning, the deployment completed
successfully, and its allocation remained healthy.

The application homepage and health endpoint returned HTTP 200, while
Consul reported the registered HTTP health check as passing.

## Task 6: Log Aggregation with Grafana Loki

Implemented centralized log aggregation for the ContainerCraft application using Grafana Loki, Promtail and Grafana.

### 1. Implementation

The monitoring stack was deployed using Docker Compose and consists of:

- **Loki:** Centralized log storage and querying.
- **Promtail:** Discovers Nomad-managed Docker containers, collects their logs and forwards them to Loki.
- **Grafana:** Provides an interface for exploring and querying application logs.

Promtail uses Docker service discovery to collect logs from containers labelled `logging=promtail`.

The following labels were configured and verified:

- `job`
- `container`
- `service`
- `nomad_alloc_id`

### 2. Log Collection and Verification

Generated successful HTTP 200 requests and unsuccessful HTTP 404 requests against the deployed NGINX application to verify log collection.

The following LogQL queries were executed in Grafana Explore.

**Query 1: Retrieve all NGINX application logs**

```logql
{job="nginx-app"}
```

This query confirmed that application logs were successfully ingested into Loki.

![Loki all application logs](docs/screenshots/loki-all-logs.png)

**Query 2: Filter HTTP 404 responses**

```logql
{job="nginx-app"} |= " 404 "
```

This query isolated unsuccessful HTTP requests and returned the generated 404 responses.

![Loki 404 filtered logs](docs/screenshots/loki-404-filter.png)

**Query 3: Parse NGINX access logs and filter non-200 responses**

```logql
{job="nginx-app"} | pattern `<ip> - <user> [<ts>] "<method> <path> <proto>" <status> <size> "<ref>" "<ua>"` | status != "200"
```

This was the assessment's required query. It parsed NGINX access-log fields and filtered out successful HTTP 200 responses.

The query returned four HTTP 404 log entries for `/does-not-exist`. The extracted fields included the request method, path, protocol, status, response size and user agent.

The required labels `job`, `container`, `service` and `nomad_alloc_id` were also verified in Grafana Explore.

![Loki parsed access logs and non-200 responses](docs/screenshots/loki-explore-404.png)

### 3. Task 6 Result

The Loki monitoring stack successfully collected and stored logs from the Nomad-managed NGINX application.

Grafana Explore successfully retrieved, filtered and parsed the access logs using LogQL. The required application and Nomad allocation labels were verified, confirming end-to-end log aggregation.

For the complete setup instructions, configuration details, queries, verification results and troubleshooting notes, see [Loki Log Aggregation Setup](monitoring/loki_setup.md).

## Troubleshooting

During implementation, I encountered and resolved the following issues.

### 1. Azure VM SSH Connection Failure

- **Symptom:** VS Code Remote SSH could no longer connect to the Azure Ubuntu VM.
- **Cause:** My Internet Service Provider (ISP) changed my public IP address. The Azure Network Security Group (NSG) still had the previous IP address configured in its inbound SSH rule.
- **Resolution:** Checked my new public IP address and updated the Azure NSG inbound SSH rule to allow SSH access from the new IP.
- **Verification:** Successfully reconnected to the Azure VM through VS Code Remote SSH.

### 2. Docker Permission Denied

- **Symptom:** Docker commands returned a permission-denied error when executed without `sudo`.
- **Cause:** My Linux user was not a member of the `docker` group and therefore could not access the Docker daemon socket.
- **Resolution:** Added my user to the Docker group and refreshed the group membership.

  ```bash
  sudo usermod -aG docker $USER
  newgrp docker
  ```

- **Verification:** Ran the following command successfully without `sudo`:

  ```bash
  docker run hello-world
  ```

### 3. Hadolint Unavailable Through APT

- **Symptom:** Attempting to install Hadolint through `apt` failed because the package was unavailable in the configured Ubuntu repositories.
- **Cause:** Hadolint was not available through the package sources configured on the Azure Ubuntu VM.
- **Resolution:** Used the Hadolint Docker image, pinned to version `v2.15.1`, instead of installing it directly on the VM.

  ```bash
  docker run --rm -i hadolint/hadolint:v2.15.1 < app/Dockerfile
  ```

- **Verification:** Successfully executed Hadolint against the project's Dockerfile and checked the reported lint results.

These troubleshooting experiences reinforced the importance of network access management, Linux user permissions, and using containerized tools to maintain consistent development environments.

## Known Limitations

This project demonstrates an end-to-end DevOps workflow, but some components are configured for assessment and development purposes rather than production use.

1. **Nomad and Consul deployment:** The deployment uses a development environment rather than a highly available production cluster. A production setup would require multiple servers, appropriate quorum configuration, and resilient service discovery.

2. **Loki storage:** Loki uses local filesystem storage with a single-instance configuration. A production environment would benefit from durable object storage, backup policies, and a scalable storage architecture.

3. **Log collection:** Promtail was used to satisfy the assessment requirements. For a future implementation, I would evaluate Grafana Alloy as the long-term log collection solution.

4. **Security hardening:** The monitoring stack and development environment do not implement a complete production security model. I would add TLS, authentication, restricted network access, and centralized secrets management.

5. **Automated deployment:** GitHub Actions builds and publishes the application image to GitHub Container Registry. However, publishing a new image does not automatically trigger a Nomad deployment. I would extend the pipeline with a controlled deployment stage, including deployment verification and rollback.

6. **High availability and disaster recovery:** The monitoring and deployment components do not include a complete high-availability or disaster-recovery strategy. I would introduce redundancy, persistent backups, and recovery testing.

With more time, I would focus on improving security, automating deployments, introducing highly available infrastructure, and making the monitoring stack more resilient.

## Implementation Status

- [x] Repository initialization
- [x] System information script
- [x] Application health-check script
- [x] Dockerized NGINX application
- [x] GitHub Actions CI/CD pipeline
- [x] Nomad deployment
- [x] Loki log monitoring
- [x] Grafana log exploration
- [x] Final documentation
