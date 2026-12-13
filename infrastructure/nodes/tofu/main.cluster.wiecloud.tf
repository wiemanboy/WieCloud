locals {
  cluster                          = "wiecloud"
  talos_version                    = "v1.13.13"
  kubernetes_version               = "1.36.8"
  image                            = "factory.talos.dev/installer/${module.talos_image.id}:${module.talos_image.talos_version}"
  dell_pve_000_metal_amd64_iso     = "${proxmox_storage_iso.dell_pve_000_metal_amd64_iso.storage}:iso/${proxmox_storage_iso.dell_pve_000_metal_amd64_iso.filename}"
  gigabyte_pve_000_metal_amd64_iso = "${proxmox_storage_iso.gigabyte_pve_000_metal_amd64_iso.storage}:iso/${proxmox_storage_iso.gigabyte_pve_000_metal_amd64_iso.filename}"
  omen_pve_000_metal_amd64_iso     = "${proxmox_storage_iso.omen_pve_000_metal_amd64_iso.storage}:iso/${proxmox_storage_iso.omen_pve_000_metal_amd64_iso.filename}"
}

module "wiecloud_vlan" {
  source = "./modules/routeros/vlan"

  vlan_name     = "wiecloud"
  vlan_id       = 10
  subnet        = "10.0.0.1/24"
  ip_range      = "10.0.0.100-10.0.0.149"
  gateway_ports = ["ether2", "ether3", "ether4"]

  vpn = {
    endpoint = "wireguard.${var.hostname}"
    address  = "10.22.0.1"
    port     = 51822
    users = [
      {
        name = "jarno_wieman"
        peers = [
          { id = 0, name = "pc" },
          { id = 1, name = "laptop" },
          { id = 2, name = "s24_ultra" },
        ]
      }
    ]
  }
}

module "talos_image" {
  source        = "./modules/talos/image_factory"
  talos_version = local.talos_version
}

resource "proxmox_storage_iso" "dell_pve_000_metal_amd64_iso" {
  pve_node = "dell-pve-000"
  storage  = "local"
  filename = "metal-amd64.iso"
  url      = "https://factory.talos.dev/image/${module.talos_image.id}/${module.talos_image.talos_version}/metal-amd64.iso"
}

resource "proxmox_storage_iso" "gigabyte_pve_000_metal_amd64_iso" {
  pve_node = "gigabyte-pve-000"
  storage  = "local"
  filename = "metal-amd64.iso"
  url      = "https://factory.talos.dev/image/${module.talos_image.id}/${module.talos_image.talos_version}/metal-amd64.iso"
}

resource "proxmox_storage_iso" "omen_pve_000_metal_amd64_iso" {
  pve_node = "omen-pve-000"
  storage  = "local"
  filename = "metal-amd64.iso"
  url      = "https://factory.talos.dev/image/${module.talos_image.id}/${module.talos_image.talos_version}/metal-amd64.iso"
}

resource "talos_machine_secrets" "wiecloud_machine_secret" {
  talos_version = local.talos_version
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [talos_version]
  }
}

module "talos_controlplane_000" {
  source = "./modules/node"

  name = "talos-controlplane-000"
  host = "dell-pve-000"
  rack = "aurora-rack-000"

  cluster = local.cluster
  role    = "controlplane"

  machine_secret     = talos_machine_secrets.wiecloud_machine_secret
  talos_version      = local.talos_version
  kubernetes_version = local.kubernetes_version
  iso                = local.dell_pve_000_metal_amd64_iso
  image              = local.image
  bootstrap          = true

  healthchecker_image = var.healthchecker_image

  spec = {
    cpu_cores = 4
    memory    = 16384
    disk = {
      name = "local-lvm"
      type = "ssd"
      size = 20
    }
  }

  oidc = {
    issuer_url = var.oidc_issuer_url
  }
}

module "talos_worker_000" {
  depends_on = [module.talos_controlplane_000]
  source     = "./modules/node"

  name = "talos-worker-000"
  host = "dell-pve-000"
  rack = "aurora-rack-000"

  endpoint = module.talos_controlplane_000.ip
  cluster  = local.cluster
  role     = "worker"

  machine_secret     = talos_machine_secrets.wiecloud_machine_secret
  talos_version      = local.talos_version
  kubernetes_version = local.kubernetes_version
  iso                = local.dell_pve_000_metal_amd64_iso
  image              = local.image

  healthchecker_image = var.healthchecker_image

  spec = {
    cpu_cores = 8
    memory    = 16384
    disk = {
      name = "ssd-1tb-000"
      type = "ssd"
      size = 980
    }
  }
}

module "talos_worker_001" {
  depends_on = [module.talos_controlplane_000, module.talos_worker_000]
  source     = "./modules/node"

  name = "talos-worker-001"
  host = "gigabyte-pve-000"
  rack = "aurora-rack-000"

  endpoint = module.talos_controlplane_000.ip
  cluster  = local.cluster
  role     = "worker"

  machine_secret     = talos_machine_secrets.wiecloud_machine_secret
  talos_version      = local.talos_version
  kubernetes_version = local.kubernetes_version
  iso                = local.gigabyte_pve_000_metal_amd64_iso
  image              = local.image

  healthchecker_image = var.healthchecker_image

  spec = {
    cpu_cores = 6
    memory    = 32768
    disk = {
      name = "local-lvm"
      type = "ssd"
      size = 1840
    }
  }
}

module "talos_worker_002" {
  depends_on = [module.talos_controlplane_000, module.talos_worker_001]
  source     = "./modules/node"

  name = "talos-worker-002"
  host = "gigabyte-pve-000"
  rack = "aurora-rack-000"

  endpoint = module.talos_controlplane_000.ip
  cluster  = local.cluster
  role     = "worker"

  machine_secret     = talos_machine_secrets.wiecloud_machine_secret
  talos_version      = local.talos_version
  kubernetes_version = local.kubernetes_version
  iso                = local.gigabyte_pve_000_metal_amd64_iso
  image              = local.image

  healthchecker_image = var.healthchecker_image

  spec = {
    cpu_cores = 6
    memory    = 32768
    disk = {
      name = "disk-1tb-000"
      type = "hdd"
      size = 980
    }
  }
}

module "talos_worker_003" {
  depends_on = [module.talos_controlplane_000, module.talos_worker_002]
  source     = "./modules/node"

  name = "talos-worker-003"
  host = "omen-pve-000"
  rack = "aurora-rack-000"

  endpoint = module.talos_controlplane_000.ip
  cluster  = local.cluster
  role     = "worker"

  machine_secret     = talos_machine_secrets.wiecloud_machine_secret
  talos_version      = local.talos_version
  kubernetes_version = local.kubernetes_version
  iso                = local.omen_pve_000_metal_amd64_iso
  image              = local.image

  healthchecker_image = var.healthchecker_image

  spec = {
    cpu_cores = 16
    memory    = 16384

    disk = {
      name = "disk-2tb-000"
      type = "hdd"
      size = 1970
    }
  }
}
