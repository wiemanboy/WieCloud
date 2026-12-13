variable "name" {
  description = "Name of the vm created"
  type        = string
}

variable "node" {
  description = "Name of the node to create the vm on"
  type        = string
}

variable "iso" {
  description = "ISO to create the vm with, format: <storage>:iso/<filename>"
  type        = string
}

variable "spec" {
  description = "Resources assigned to the vm"
  type = object({
    cpu_cores = number
    memory    = number
    disk = object({
      name = string
      type = string
      size = number
    })
  })
  default = {
    cpu_cores = 4
    memory    = 4096
    disk = {
      name = "disk-100"
      type = "nvme"
      size = 100
    }
  }
}
