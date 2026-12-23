# Loki Log Aggregation Setup

## 1. Overview

This document describes the deployment and configuration of Grafana Loki, Promtail and Grafana for centralized log aggregation in the ContainerCraft application.

The monitoring stack collects NGINX container logs from the Nomad deployment, forwards them to Loki through Promtail, and makes them available for querying and visualization in Grafana Explore.

### Components

| Component | Image version | Purpose |
|---|---|---|
| Loki | `grafana/loki:3.4.2` | Log storage and querying |
| Promtail | `grafana/promtail:3.4.2` | Log collection and forwarding |
| Grafana | `grafana/grafana:11.5.2` | Log visualization and exploration |

## 2. Starting the monitoring stack

The monitoring stack is defined in `monitoring/docker-compose.yaml`.

Start all three services from the repository root:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

Verify that the services are running:

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

The expected services are:

- Loki: port `3100`
- Grafana: port `3000`
- Promtail: port `9080` (internal; not published to the host)

Check Loki readiness:

```bash
curl -s http://localhost:3100/ready
```

Expected response:

```text
ready
```

### Promtail configuration

Promtail uses Docker service discovery to identify containers with the Docker label:

```text
logging=promtail
```

It reads Docker container logs through the mounted Docker socket and container log directory.

The Promtail configuration:

- Discovers eligible Docker containers.
- Extracts the container name.
- Reads the Docker labels `job`, `service` and `nomad_alloc_id`.
- Reads Docker JSON log files from `/var/lib/docker/containers/`.
- Uses the Docker pipeline stage to process Docker log entries.
- Sends collected logs to Loki at `http://loki:3100/loki/api/v1/push`.

## 3. Grafana data source configuration

Grafana is accessible at:

```text
http://localhost:3000
```

The Loki data source was configured through Grafana:

1. Open **Connections → Data sources**.
2. Select **Add data source**.
3. Choose **Loki**.
4. Set the connection URL to:

   ```text
   http://loki:3100
   ```

5. Save and test the data source.

The hostname `loki` is used because Grafana and Loki communicate through the Docker Compose network.

## 4. Label set

Promtail attaches meaningful labels to the collected NGINX logs. These labels make it possible to filter logs by application, container, service and Nomad allocation.

| Label | Source |
|---|---|
| `job` | Nomad `labels` block → Docker label → Promtail relabel |
| `container` | Docker container name |
| `service` | Nomad `labels` block → Docker label → Promtail relabel |
| `nomad_alloc_id` | `${NOMAD_ALLOC_ID}` in the Nomad labels block → Docker label → Promtail relabel |

The labels were verified in Grafana Explore. The observed stream also included `service_name`, which was available as an additional label.

## 5. Generating test traffic

To generate successful and unsuccessful HTTP requests, the NGINX application was accessed through its dynamically assigned Nomad port.

```bash
PORT=<nginx dynamic port>

for i in 1 2 3 4 5; do
  curl -s -o /dev/null localhost:$PORT/
done

for i in 1 2 3; do
  curl -s -o /dev/null localhost:$PORT/does-not-exist
done
```

The requests generated:

- Five requests to `/`, expected to return HTTP `200`.
- Three requests to `/does-not-exist`, expected to return HTTP `404`.

This provided successful and unsuccessful access logs for testing the Loki queries.

## 6. LogQL queries and results

The following queries were executed in **Grafana Explore** using the Loki data source. The time range was set to **Last 15 minutes** during the query runs.

### Query 1: Retrieve all NGINX application logs

```logql
{job="nginx-app"}
```

**Purpose:** Retrieves all log entries associated with the `nginx-app` job.

**Result:** Confirmed that NGINX container logs were successfully collected by Promtail and ingested into Loki.

**Screenshot:**

![Loki all application logs](docs/screenshots/loki-all-logs.png)

### Query 2: Filter HTTP 404 responses

```logql
{job="nginx-app"} |= " 404 "
```

**Purpose:** Filters the NGINX application logs to display entries containing HTTP status `404`.

**Result:** Returned the unsuccessful requests to `/does-not-exist`, confirming that the generated HTTP 404 responses were present in Loki.

**Screenshot:**

![Loki 404 filtered logs](docs/screenshots/loki-404-filter.png)

### Query 3: Parse NGINX access logs and filter non-200 responses

```logql
{job="nginx-app"} | pattern `<ip> - <user> [<ts>] "<method> <path> <proto>" <status> <size> "<ref>" "<ua>"` | status != "200"
```

**Purpose:** This is the assessment's required query. It uses the pattern parser to extract fields from NGINX access logs and filters out successful HTTP 200 responses.

**Result:** The query returned four displayed HTTP 404 log entries for `/does-not-exist`.

The extracted fields included:

- `ip`
- `user`
- `ts`
- `method`
- `path`
- `proto`
- `status`
- `size`
- `ref`
- `ua`

The expanded log results also confirmed the required labels:

| Label | Observed value |
|---|---|
| `job` | `nginx-app` |
| `container` | `nginx-53c71680-4a86-fd91-1099-66f6a1894df3` |
| `service` | `nginx-app` |
| `nomad_alloc_id` | `53c71680-4a86-fd91-1099-66f6a1894df3` |

An example returned access-log entry:

```text
172.17.0.1 - - [23/Dec/2026:13:37:17 +0000] "GET /does-not-exist HTTP/1.1" 404 146 "-" "curl/8.5.0"
```

**Screenshot:**

![Loki parsed access logs and non-200 responses](docs/screenshots/loki-explore-404.png)

## 7. Problems and fixes

### Problem 1: Docker Compose could not locate the configuration file

**Symptom:** Running `docker compose ps` from the repository root returned:

```text
no configuration file provided
```

**Cause:** The Compose file is located in the `monitoring` directory rather than the repository root.

**Fix:** Specify the Compose file explicitly:

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

### Problem 2: Promtail metrics and targets endpoints returned empty responses from the host

**Symptom:** Requests to `http://localhost:9080/targets` and `http://localhost:9080/metrics` returned empty responses.

**Cause:** Promtail's port `9080` was not published to the host in the Docker Compose configuration.

**Fix:** Verified Promtail's operation using its container logs and confirmed successful ingestion through Loki's readiness endpoint, labels API and LogQL queries.

### Problem 3: Verifying that Promtail discovered the Nomad application container

**Symptom:** It was necessary to confirm that Promtail had discovered the correct NGINX container.

**Fix:** Inspected the Promtail container logs:

```bash
docker compose -f monitoring/docker-compose.yaml logs promtail
```

The logs confirmed that Promtail added the Docker target with the expected Nomad container ID.

## 8. Conclusion

The Grafana Loki monitoring stack was successfully deployed using Docker Compose.

Promtail discovered the Nomad-managed NGINX container, collected its Docker logs and forwarded them to Loki. Grafana Explore was used to execute LogQL queries, filter HTTP 404 responses, parse NGINX access logs and verify the required labels.

The results confirmed successful end-to-end log collection, ingestion, filtering and querying for the ContainerCraft application.