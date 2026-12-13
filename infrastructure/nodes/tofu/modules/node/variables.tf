variable "name" {
  description = "Name of the vm created"
  type        = string
}

variable "host" {
  description = "Name of the host to create the vm on"
  type        = string
}

variable "rack" {
  description = "Name of the rack the host is located in"
  type        = string
}

variable "endpoint" {
  description = "Ip of the controlplane"
  type        = string
  nullable    = true
  default     = null
}

variable "cluster" {
  description = "Name of the cluster"
  type        = string
}

variable "role" {
  description = "Role of the node, can be `controlplane` or `worker`"
  type        = string
  validation {
    condition     = contains(["worker", "controlplane"], var.role)
    error_message = "Role must be either 'worker' or 'controlplane'."
  }
}

variable "machine_secret" {
  description = "Talos machine secrets"
}

variable "talos_version" {
  description = "Talos version to use"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version to use"
  type        = string
}

variable "iso" {
  description = "ISO to create the vm with, format: <storage>:iso/<filename>"
  type        = string
}

variable "image" {
  description = "Talos image to use"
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
      name = "local-lvm"
      type = "ssd"
      size = 100
    }
  }
}

variable "bootstrap" {
  description = "If the machine should be bootstrapped, only needed on one controlplane"
  type        = bool
  default     = false
}

variable "oidc" {
  description = "OIDC configuration"
  type = object({
    issuer_url = string
  })
  nullable = true
  default  = null
}

variable "drain_on_upgrade" {
  description = "If the machine should be drained on upgrade"
  type        = bool
  default     = true
}

variable "workload_health_check" {
  description = "If the workload health check job should be created"
  type        = bool
  default     = true
}

variable "healthchecker_image" {
  description = "Image to use for the healthchecker"
  type        = string
  default     = ""
}
