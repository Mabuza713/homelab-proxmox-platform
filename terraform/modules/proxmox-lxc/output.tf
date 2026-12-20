output "vm_id" {
  value = proxmox_virtual_environment_container.this.vm_id
}

output "name" {
  value = var.name
}

output "ip" {
  value = split("/", var.ipv4_address)[0]
}
