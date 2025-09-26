# GCP GKE Compute Module - Simplified version
# For production, consider using the existing Helm charts in /workspace/backend/charts

resource "google_container_cluster" "main" {
  name     = "${var.project_name}-${var.environment}"
  location = var.region
  project  = var.project_id

  # We can't use a specific network without specifying subnetwork
  network    = var.network_id
  subnetwork = var.private_subnet_ids[0]

  initial_node_count       = 1
  remove_default_node_pool = true

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  ip_allocation_policy {
    cluster_ipv4_cidr_block  = "/16"
    services_ipv4_cidr_block = "/22"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "10.13.0.0/28"
  }
}

resource "google_container_node_pool" "main" {
  name       = "${var.project_name}-${var.environment}-pool"
  location   = var.region
  cluster    = google_container_cluster.main.name
  project    = var.project_id
  node_count = var.min_instances

  autoscaling {
    min_node_count = var.min_instances
    max_node_count = var.max_instances
  }

  node_config {
    preemptible  = var.environment != "prod"
    machine_type = "e2-medium"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = var.labels
  }
}

# Kubernetes provider configuration
provider "kubernetes" {
  host                   = "https://${google_container_cluster.main.endpoint}"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(google_container_cluster.main.master_auth.0.cluster_ca_certificate)
}

data "google_client_config" "default" {}

# Kubernetes deployment
resource "kubernetes_deployment" "main" {
  metadata {
    name = "${var.project_name}-${var.environment}"
    labels = {
      app = var.project_name
      env = var.environment
    }
  }

  spec {
    replicas = var.min_instances

    selector {
      match_labels = {
        app = var.project_name
        env = var.environment
      }
    }

    template {
      metadata {
        labels = {
          app = var.project_name
          env = var.environment
        }
      }

      spec {
        container {
          image = var.container_image
          name  = var.project_name

          port {
            container_port = var.container_port
          }

          dynamic "env" {
            for_each = var.environment_variables
            content {
              name  = env.key
              value = env.value
            }
          }

          resources {
            limits = {
              cpu    = "${var.container_cpu}m"
              memory = "${var.container_memory}Mi"
            }
            requests = {
              cpu    = "${var.container_cpu / 2}m"
              memory = "${var.container_memory / 2}Mi"
            }
          }

          liveness_probe {
            http_get {
              path = var.health_check_path
              port = var.container_port
            }
            initial_delay_seconds = 30
            period_seconds        = 10
          }
        }
      }
    }
  }
}

# Kubernetes service
resource "kubernetes_service" "main" {
  metadata {
    name = "${var.project_name}-${var.environment}"
  }

  spec {
    selector = {
      app = var.project_name
      env = var.environment
    }

    port {
      port        = 80
      target_port = var.container_port
    }

    type = "LoadBalancer"
  }
}

# HPA
resource "kubernetes_horizontal_pod_autoscaler" "main" {
  metadata {
    name = "${var.project_name}-${var.environment}"
  }

  spec {
    min_replicas = var.min_instances
    max_replicas = var.max_instances

    scale_target_ref {
      api_version = "apps/v1"
      kind        = "Deployment"
      name        = kubernetes_deployment.main.metadata[0].name
    }

    target_cpu_utilization_percentage = 70
  }
}