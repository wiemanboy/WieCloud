resource "proxmox_vm_qemu" "vm" {
  name        = var.name
  target_node = var.node
  scsihw      = "virtio-scsi-pci"

  cpu {
    cores = var.spec.cpu_cores
  }

  memory = var.spec.memory

  disks {
    ide {
      ide2 {
        cdrom {
          iso = var.iso
        }
      }
    }
    scsi {
      scsi0 {
        disk {
          size     = var.spec.disk.size
          storage  = var.spec.disk.name
          discard  = true
          iothread = true
        }
      }
    }
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"
  }

  agent = 1

  automatic_reboot = false

  startup_shutdown {
    shutdown_timeout = 1200
  }

  lifecycle {
    ignore_changes = [network, ]
  }
}

output "macaddr" {
  value = proxmox_vm_qemu.vm.network[0].macaddr
}
