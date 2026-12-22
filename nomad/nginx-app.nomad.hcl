variable "image_repo" {
  type    = string
  default = "ghcr.io/russellite/devops-intern-final"
}

variable "image_tag" {
  type        = string
  description = "Image tag to deploy, normally the full commit SHA"
}

job "nginx-app" {
  datacenters = ["dc1"]
  type        = "service"

  group "web" {
    count = 1

    update {
      max_parallel     = 1
      min_healthy_time = "10s"
      healthy_deadline = "2m"
      auto_revert      = true
    }

    network {
      port "http" {
        to = 8080
      }
    }

    restart {
      attempts = 3
      interval = "5m"
      delay    = "15s"
      mode     = "fail"
    }

    reschedule {
      delay          = "30s"
      delay_function = "exponential"
      max_delay      = "5m"
      unlimited      = true
    }

    service {
      name     = "nginx-app"
      port     = "http"
      provider = "consul"

      check {
        name     = "nginx-http-health"
        type     = "http"
        path     = "/healthz"
        interval = "10s"
        timeout  = "2s"
      }
    }

    task "nginx" {
      driver = "docker"

      config {
        image = "${var.image_repo}:${var.image_tag}"
        ports = ["http"]

        labels = {
          logging        = "promtail"
          job            = "nginx-app"
          service        = "nginx-app"
          nomad_alloc_id = "${NOMAD_ALLOC_ID}"
        }
      }

      resources {
        cpu    = 100
        memory = 64
      }
    }
  }
}