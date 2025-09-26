# Azure AKS Compute Module - Simplified version

# Get resource group
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# AKS Cluster
resource "azurerm_kubernetes_cluster" "main" {
  name                = "${var.project_name}-${var.environment}"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  dns_prefix          = "${var.project_name}-${var.environment}"

  default_node_pool {
    name       = "default"
    node_count = var.min_instances
    vm_size    = "Standard_D2_v2"

    enable_auto_scaling = true
    min_count          = var.min_instances
    max_count          = var.max_instances
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
  }

  tags = var.tags
}

# Container Registry (optional - if you want to store images in ACR)
resource "azurerm_container_registry" "main" {
  count               = var.environment == "prod" ? 1 : 0
  name                = "${var.project_name}${var.environment}acr"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = true

  tags = var.tags
}

# Output kubeconfig for local access
resource "local_file" "kubeconfig" {
  content  = azurerm_kubernetes_cluster.main.kube_config_raw
  filename = "${path.module}/kubeconfig-${var.environment}"
}

# Kubernetes provider configuration
provider "kubernetes" {
  host                   = azurerm_kubernetes_cluster.main.kube_config.0.host
  client_certificate     = base64decode(azurerm_kubernetes_cluster.main.kube_config.0.client_certificate)
  client_key             = base64decode(azurerm_kubernetes_cluster.main.kube_config.0.client_key)
  cluster_ca_certificate = base64decode(azurerm_kubernetes_cluster.main.kube_config.0.cluster_ca_certificate)
}

# Similar Kubernetes resources as GCP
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
        }
      }
    }
  }
}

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