variable "name" {
  description = "Container hostname."
  type        = string
}

variable "node_name" {
  description = "Proxmox node the container runs on."
  type        = string
}

variable "vm_id" {
  description = "Proxmox container ID."
  type        = number
}

variable "description" {
  description = "Container description."
  type        = string
  default     = "managed by terraform"
}

variable "tags" {
  description = "Proxmox tags."
  type        = list(string)
  default     = ["terraform", "lxc"]
}

variable "template_file_id" {
  description = "File ID of the LXC template, e.g. local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst."
  type        = string
}

variable "os" {
  description = "LXC operating system type (debian, ubuntu, alpine, unmanaged, etc.)."
  type        = string
  default     = "debian"
}

variable "unprivileged" {
  description = "Run as an unprivileged container (recommended)."
  type        = bool
  default     = true
}

variable "nesting" {
  description = "Allow nesting (required for systemd in modern Linux distros and Docker inside LXC)."
  type        = bool
  default     = true
}

variable "started" {
  description = "Whether the container should be running."
  type        = bool
  default     = true
}

variable "on_boot" {
  description = "Start container automatically when Proxmox boots."
  type        = bool
  default     = true
}

variable "cores" {
  description = "Number of CPU cores."
  type        = number
  default     = 1
}

variable "memory" {
  description = "Dedicated RAM in MiB."
  type        = number
  default     = 512
}

variable "swap" {
  description = "Swap memory in MiB."
  type        = number
  default     = 0
}

variable "disk_size" {
  description = "Rootfs disk size in GiB."
  type        = number
  default     = 8
}

variable "disk_datastore" {
  description = "Datastore for the container rootfs."
  type        = string
  default     = "local-lvm"
}

variable "bridge" {
  description = "Network bridge or SDN vnet."
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  description = "VLAN tag on the interface, null for untagged."
  type        = number
  default     = null
}

variable "firewall" {
  description = "Enable Proxmox firewall on the network interface."
  type        = bool
  default     = true
}

variable "ipv4_address" {
  description = "Static address in CIDR form, e.g. 10.10.102.5/24."
  type        = string
}

variable "ipv4_gateway" {
  description = "IPv4 gateway address."
  type        = string
}

variable "dns_servers" {
  description = "List of DNS server IP addresses."
  type        = list(string)
  default     = ["1.1.1.1", "9.9.9.9"]
}

variable "dns_domain" {
  description = "DNS search domain."
  type        = string
  default     = null
}

variable "ssh_authorized_key" {
  description = "Public SSH key injected into the root user of the container."
  type        = string
}

variable "firewall_security_group" {
  description = "Cluster firewall group to attach. Setting it turns the container firewall on with DROP in/out policies."
  type        = string
  default     = null
}
