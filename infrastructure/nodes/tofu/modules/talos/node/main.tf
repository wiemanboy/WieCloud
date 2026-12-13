locals {
  config = concat(
    [
      templatefile("${path.module}/patches/node.yaml.tftpl", {
        image     = var.image
        name      = var.name
        region    = var.region
        zone      = var.zone
        disk_type = var.disk_type
      })
    ],
    var.role == "controlplane" ? [
      templatefile("${path.module}/patches/controlplane.yaml.tftpl", {
        oidc_issuer_url = var.oidc.issuer_url
      })
    ] : []
  )
}

data "talos_machine_configuration" "machine_config" {
  cluster_name       = var.cluster
  machine_type       = var.role
  cluster_endpoint   = "https://${var.endpoint}:6443"
  machine_secrets    = var.machine_secret.machine_secrets
  talos_version      = var.talos_version
  kubernetes_version = var.kubernetes_version
  config_patches     = local.config
}

data "talos_client_configuration" "client_config" {
  cluster_name         = var.cluster
  client_configuration = var.machine_secret.client_configuration
  nodes                = [var.node]
}

ephemeral "talos_cluster_kubeconfig" "kubeconfig" {
  count           = var.drain_on_upgrade ? 1 : 0
  machine_secrets = var.machine_secret.machine_secrets
  cluster_name    = var.cluster
  endpoint        = "https://${var.endpoint}:6443"
}

resource "talos_machine" "machine" {
  node                            = var.node
  client_configuration            = var.machine_secret.client_configuration
  machine_configuration           = data.talos_machine_configuration.machine_config.machine_configuration
  image                           = var.image
  drain_on_upgrade                = var.drain_on_upgrade
  kubeconfig_wo                   = var.drain_on_upgrade ? ephemeral.talos_cluster_kubeconfig.kubeconfig[0].kubeconfig_raw : ""
  ignore_kubernetes_upgrade_drift = true

  lifecycle {
    ignore_changes = [node]
  }
}

resource "talos_cluster" "cluster" {
  count                = var.bootstrap ? 1 : 0
  depends_on           = [talos_machine.machine]
  node                 = var.node
  client_configuration = var.machine_secret.client_configuration
  kubernetes_version   = var.kubernetes_version
}

resource "talos_cluster_kubeconfig" "kubeconfig" {
  depends_on           = [talos_cluster.cluster]
  count                = var.bootstrap ? 1 : 0
  client_configuration = var.machine_secret.client_configuration
  node                 = var.node
}
