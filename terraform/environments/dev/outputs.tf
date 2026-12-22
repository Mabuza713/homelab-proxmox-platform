locals {
  vms_by_group = {
    for k, v in var.vms : coalesce(v.group, k) => "${module.vm[k].ip} ansible_user=admin"...
  }
}

output "hosts_file" {
  description = "Hostnames in /etc/hosts format"
  value = join("\n", [
    for k, m in merge(module.vm, module.lxc) : "${m.ip} ${k}.${var.dns_domain} ${k}"
  ])
}



output "ssh_commands" {
  description = "how to get into the vms (only from the proxmox host)"
  value       = { for k, m in module.vm : k => "ssh admin@${m.ip}" }
}

output "ansible_inventory" {
  description = "goes into ansible/inventory/inventory.ini"
  value = join("\n\n", [
    for group, hosts in local.vms_by_group : "[${group}]\n${join("\n", hosts)}"
  ])
}
