terraform {
  required_version = ">= 1.9.0"

  backend "local" {
    path = "../../state/dev/terraform.tfstate"
  }

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.112"
    }
  }
}

provider "proxmox" {
  ssh {
    agent       = false
    username    = "root"
    private_key = file(var.ssh_private_key_path)
  }
}

resource "proxmox_virtual_environment_cluster_firewall" "this" {
  enabled       = true
  input_policy  = "ACCEPT"
  output_policy = "ACCEPT"
}

resource "proxmox_sdn_zone_simple" "this" {
  id    = var.sdn_zone
  nodes = [var.node_name]
}

resource "proxmox_download_file" "template" {
  for_each = { for k, v in var.templates : k => v if v.url != null }

  content_type = "iso"
  datastore_id = "local"
  node_name    = var.node_name
  url          = each.value.url
  file_name    = "${each.key}-cloudimg-amd64.img"
}

resource "proxmox_download_file" "lxc_template" {
  for_each = var.lxc_templates

  content_type = "vztmpl"
  datastore_id = "local"
  node_name    = var.node_name
  url          = each.value.url
}

resource "proxmox_virtual_environment_vm" "template" {
  for_each = { for k, v in var.templates : k => v if v.url != null }

  name          = "${each.key}-cloudimg-base"
  node_name     = var.node_name
  vm_id         = each.value.vm_id
  description   = "Base template for ${each.key}."
  template      = true
  started       = false
  on_boot       = false
  scsi_hardware = "virtio-scsi-single"

  cpu {
    cores   = 2
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = 2048
  }

  agent {
    enabled = true
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = proxmox_download_file.template[each.key].id
    interface    = "scsi0"
    size         = 20
    discard      = "on"
    iothread     = true
    ssd          = true
  }

  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = false
  }

  serial_device {}
}

module "vlan" {
  source   = "../../modules/vlan"
  for_each = var.vlans

  zone     = proxmox_sdn_zone_simple.this.id
  vlan_id  = each.value.vlan_id
  cidr     = each.value.cidr
  isolated = each.value.isolated
  snat     = each.value.snat
  comment  = "${each.value.isolated ? "isolated" : "open"} vlan for ${each.key}"

  depends_on = [proxmox_virtual_environment_cluster_firewall.this]
}

module "vm" {
  source   = "../../modules/proxmox-vm"
  for_each = var.vms

  name        = each.key
  node_name   = var.node_name
  vm_id       = each.value.vm_id
  description = "${each.key} vm provisioned by terraform"
  tags        = distinct(compact(["terraform", each.key, each.value.group]))

  os          = each.value.os
  template_id = var.templates[each.value.os].vm_id
  cores       = each.value.cores
  memory      = each.value.memory
  disk_size   = each.value.disk_size
  started     = each.value.started

  bridge       = module.vlan[each.value.vlan].bridge
  ipv4_address = "${cidrhost(module.vlan[each.value.vlan].cidr, each.value.host_index)}/${module.vlan[each.value.vlan].prefix}"
  ipv4_gateway = module.vlan[each.value.vlan].gateway

  firewall_security_group = module.vlan[each.value.vlan].security_group

  ssh_authorized_key = var.ssh_authorized_key
  extra_packages     = each.value.packages

  depends_on = [proxmox_virtual_environment_vm.template]
}

module "lxc" {
  source   = "../../modules/proxmox-lxc"
  for_each = var.containers

  name        = each.key
  node_name   = var.node_name
  vm_id       = each.value.vm_id
  description = "${each.key} lxc provisioned by terraform"
  tags        = distinct(compact(["terraform", "lxc", each.key, each.value.group]))

  os               = each.value.os
  template_file_id = proxmox_download_file.lxc_template[each.value.os].id
  unprivileged     = each.value.unprivileged
  nesting          = each.value.nesting
  cores            = each.value.cores
  memory           = each.value.memory
  swap             = each.value.swap
  disk_size        = each.value.disk_size
  started          = each.value.started

  bridge       = module.vlan[each.value.vlan].bridge
  ipv4_address = "${cidrhost(module.vlan[each.value.vlan].cidr, each.value.host_index)}/${module.vlan[each.value.vlan].prefix}"
  ipv4_gateway = module.vlan[each.value.vlan].gateway
  dns_domain   = var.dns_domain

  firewall_security_group = module.vlan[each.value.vlan].security_group

  ssh_authorized_key = var.ssh_authorized_key
}
