variable "node_name" {
  description = "Proxmox node."
  type        = string
}

variable "sdn_zone" {
  description = "Id of the sdn simple zone (max 8 chars)."
  type        = string
  default     = "labnat"
}

variable "ssh_private_key_path" {
  description = "Key the provider uses to ssh to the node."
  type        = string
}

variable "ssh_authorized_key" {
  description = "Public key for the admin user on every vm."
  type        = string
}

variable "templates" {
  description = "Cloud-init templates, key = os name used by vms. Templates without url are pre-built on Proxmox."
  type = map(object({
    vm_id = number
    url   = optional(string)
  }))
  default = {}
}

variable "lxc_templates" {
  description = "LXC templates downloaded to local:vztmpl."
  type = map(object({
    url = string
  }))
  default = {}
}

variable "dns_domain" {
  description = "Domain used in dns"
  type        = string
  default     = "mabuza.internal"
}

variable "vlans" {
  description = "Vlans, key = name used by vms. isolated = internet only, false = vms can talk to each other."
  type = map(object({
    vlan_id  = number
    cidr     = string
    isolated = optional(bool, true)
    snat     = optional(bool, true)
  }))
  default = {}
}

variable "vms" {
  description = "VMs to create, key = vm name. group overrides the ansible group name."
  type = map(object({
    vlan       = string
    vm_id      = number
    host_index = number
    group      = optional(string)
    os         = optional(string, "ubuntu")
    cores      = optional(number, 2)
    memory     = optional(number, 2048)
    disk_size  = optional(number, 20)
    packages   = optional(list(string), [])
    started    = optional(bool, true)
  }))
  default = {}
}

variable "containers" {
  description = "LXC containers to create, key = container name. group overrides the ansible group name."
  type = map(object({
    vlan         = string
    vm_id        = number
    host_index   = number
    group        = optional(string)
    os           = optional(string, "debian")
    cores        = optional(number, 1)
    memory       = optional(number, 512)
    swap         = optional(number, 0)
    disk_size    = optional(number, 8)
    unprivileged = optional(bool, true)
    nesting      = optional(bool, true)
    started      = optional(bool, true)
  }))
  default = {}
}
