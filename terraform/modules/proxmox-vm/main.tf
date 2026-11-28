locals {
  cloud_init_template = coalesce(var.cloud_init_template, "${path.module}/cloud-init/${var.os}.yaml.tftpl")

  os_profiles = {
    ubuntu = {
      bios          = "seabios"
      machine       = null
      ostype        = null
      scsi_hardware = "virtio-scsi-single"
      efi_disk      = null
      min_disk      = 20
    }
    debian = {
      bios          = "seabios"
      machine       = null
      ostype        = null
      scsi_hardware = "virtio-scsi-single"
      efi_disk      = null
      min_disk      = 20
    }
    windows = {
      bios          = "ovmf"
      machine       = "q35"
      ostype        = "win11"
      scsi_hardware = "virtio-scsi-single"
      efi_disk = {
        type              = "4m"
        pre_enrolled_keys = true
      }
      min_disk = 60
    }
  }

  profile = local.os_profiles[var.os]
}

resource "proxmox_virtual_environment_file" "cloud_init" {
  content_type = "snippets"
  datastore_id = var.snippets_datastore
  node_name    = var.node_name

  source_raw {
    file_name = "${var.name}.yaml"
    data = templatefile(local.cloud_init_template, {
      hostname           = var.name
      ipv4               = split("/", var.ipv4_address)[0]
      admin_user         = var.admin_user
      ssh_authorized_key = var.ssh_authorized_key
      apt_mirror         = var.apt_mirror
      packages           = jsonencode(concat(["qemu-guest-agent"], var.extra_packages))
    })
  }
}

resource "proxmox_virtual_environment_vm" "this" {
  name        = var.name
  node_name   = var.node_name
  vm_id       = var.vm_id
  description = var.description
  tags        = var.tags

  bios          = local.profile.bios
  machine       = local.profile.machine
  scsi_hardware = local.profile.scsi_hardware

  clone {
    vm_id = var.template_id
    full  = true
  }

  started = var.started
  on_boot = true

  cpu {
    cores   = var.cores
    sockets = var.sockets
    type    = var.cpu_type
  }

  memory {
    dedicated = var.memory
  }

  agent {
    enabled = true
  }

  dynamic "efi_disk" {
    for_each = local.profile.efi_disk != null ? [local.profile.efi_disk] : []
    content {
      datastore_id      = var.disk_datastore
      type              = efi_disk.value.type
      pre_enrolled_keys = efi_disk.value.pre_enrolled_keys
    }
  }

  disk {
    datastore_id = var.disk_datastore
    interface    = "scsi0"
    size         = max(var.disk_size, local.profile.min_disk)
    discard      = "on"
    iothread     = true
    ssd          = true
  }

  initialization {
    datastore_id = var.disk_datastore

    ip_config {
      ipv4 {
        address = var.ipv4_address
        gateway = var.ipv4_gateway
      }
    }

    dns {
      servers = var.dns_servers
    }

    user_data_file_id = proxmox_virtual_environment_file.cloud_init.id
  }

  network_device {
    bridge   = var.bridge
    model    = "virtio"
    vlan_id  = var.vlan_id
    firewall = var.firewall
  }

  serial_device {}

  lifecycle {
    ignore_changes = [clone]
  }

  dynamic "operating_system" {
    for_each = local.profile.ostype != null ? [local.profile.ostype] : []
    content {
      type = operating_system.value
    }
  }
}

resource "proxmox_virtual_environment_firewall_rules" "this" {
  count = var.firewall_security_group == null ? 0 : 1

  node_name = var.node_name
  vm_id     = proxmox_virtual_environment_vm.this.vm_id

  rule {
    security_group = var.firewall_security_group
  }
}

resource "proxmox_virtual_environment_firewall_options" "this" {
  count = var.firewall_security_group == null ? 0 : 1

  node_name     = var.node_name
  vm_id         = proxmox_virtual_environment_vm.this.vm_id
  enabled       = true
  input_policy  = "DROP"
  output_policy = "DROP"

  depends_on = [proxmox_virtual_environment_firewall_rules.this]
}
