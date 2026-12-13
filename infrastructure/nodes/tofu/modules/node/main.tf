resource "kubernetes_job_v1" "workload_health_check" {
  count = var.workload_health_check ? 1 : 0
  metadata {
    name      = "workload-health-check"
    namespace = "nodes"
  }
  spec {
    backoff_limit              = 0
    ttl_seconds_after_finished = 0
    template {
      metadata {
        labels = {
          job = "workload-health-check"
        }
      }
      spec {
        service_account_name = "healthchecker"
        container {
          name    = "longhorn-health-check"
          image   = var.healthchecker_image
          command = ["sh", "-c", file("${path.module}/scripts/longhorn-health-check.sh")]
        }
        restart_policy = "Never"
      }
    }
  }
  wait_for_completion = true
  timeouts {
    create = "2h"
  }
}

module "proxmox_vm" {
  source     = "../proxmox/vm"
  depends_on = [kubernetes_job_v1.workload_health_check]

  name = var.name
  node = var.host
  iso  = var.iso
  spec = var.spec
}

resource "time_sleep" "wait_for_vm_boot" {
  depends_on      = [module.proxmox_vm]
  create_duration = "30s"
}

module "dhcp_lease" {
  source     = "../routeros/find_dhcp_lease"
  depends_on = [time_sleep.wait_for_vm_boot, kubernetes_job_v1.workload_health_check]

  mac_address = module.proxmox_vm.macaddr
}

module "talos_node" {
  source     = "../talos/node"
  depends_on = [module.dhcp_lease]

  name               = var.name
  zone               = var.host
  region             = var.rack
  endpoint           = var.endpoint != null ? var.endpoint : module.dhcp_lease.data.address
  node               = module.dhcp_lease.data.address
  role               = var.role
  cluster            = var.cluster
  image              = var.image
  machine_secret     = var.machine_secret
  bootstrap          = var.bootstrap
  talos_version      = var.talos_version
  kubernetes_version = var.kubernetes_version
  oidc               = var.oidc
  disk_type          = var.spec.disk.type
  drain_on_upgrade   = var.drain_on_upgrade
}
