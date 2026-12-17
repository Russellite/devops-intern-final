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


## Implementation Status

- [x] Repository initialization
- [ ] System information script
- [ ] Application health-check script
- [ ] Dockerized NGINX application
- [ ] GitHub Actions CI/CD pipeline
- [ ] Nomad deployment
- [ ] Loki log monitoring
- [ ] Grafana visualization
- [ ] Final documentation