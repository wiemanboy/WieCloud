variable "name" {
  description = "Name of the talos node"
  type        = string
}

variable "zone" {
  description = "Name of the zone the node is located in"
  type        = string
}

variable "region" {
  description = "Name of the region the node is located in"
  type        = string
}

variable "endpoint" {
  description = "Endpoint of the controlplane"
  type        = string
}

variable "cluster" {
  description = "Name of the cluster"
  type        = string
}

variable "node" {
  description = "Ip of the node"
  type        = string
}

variable "image" {
  description = "Image to use for the Talos machine"
  type        = string
}

variable "talos_version" {
  description = "Talos version to use"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version to use"
  type        = string
}

variable "machine_secret" {
  description = "Talos machine secrets"
}

variable "role" {
  description = "Role of the node, can be `controlplane` or `worker`"
  type        = string
  validation {
    condition     = contains(["worker", "controlplane"], var.role)
    error_message = "Role must be either 'worker' or 'controlplane'."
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

variable "disk_type" {
  description = "Type of the disk"
  type        = string
  validation {
    condition     = contains(["ssd", "hdd"], var.disk_type)
    error_message = "Disk type must be either 'ssd' or 'hdd'."
  }
}

variable "drain_on_upgrade" {
  description = "If the machine should be drained on upgrade"
  type        = bool
  default     = true
}
