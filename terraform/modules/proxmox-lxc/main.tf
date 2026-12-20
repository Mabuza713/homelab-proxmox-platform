resource "proxmox_virtual_environment_container" "this" {
  node_name     = var.node_name
  vm_id         = var.vm_id
  description   = var.description
  tags          = var.tags
  unprivileged  = var.unprivileged
  started       = var.started
  start_on_boot = var.on_boot

  cpu {
    cores = var.cores
  }

  memory {
    dedicated = var.memory
    swap      = var.swap
  }

  disk {
    datastore_id = var.disk_datastore
    size         = var.disk_size
  }

  features {
    nesting = var.nesting
  }

  operating_system {
    template_file_id = var.template_file_id
    type             = var.os
  }

  initialization {
    hostname = var.name

    dns {
      domain  = var.dns_domain
      servers = var.dns_servers
    }

    ip_config {
      ipv4 {
        address = var.ipv4_address
        gateway = var.ipv4_gateway
      }
    }

    user_account {
      keys = [var.ssh_authorized_key]
    }
  }

  network_interface {
    name     = "eth0"
    bridge   = var.bridge
    vlan_id  = var.vlan_id
    firewall = var.firewall
  }
}

resource "proxmox_virtual_environment_firewall_rules" "this" {
  count = var.firewall_security_group == null ? 0 : 1

  node_name    = var.node_name
  container_id = proxmox_virtual_environment_container.this.vm_id

  rule {
    security_group = var.firewall_security_group
  }
}

resource "proxmox_virtual_environment_firewall_options" "this" {
  count = var.firewall_security_group == null ? 0 : 1

  node_name     = var.node_name
  container_id  = proxmox_virtual_environment_container.this.vm_id
  enabled       = true
  input_policy  = "DROP"
  output_policy = "DROP"

  depends_on = [proxmox_virtual_environment_firewall_rules.this]
}
