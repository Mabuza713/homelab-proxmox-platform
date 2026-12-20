node_name            = "mabuza-proxmox"
ssh_private_key_path = "/root/.ssh/id_ed25519_pve_provisioner"
ssh_authorized_key   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINvuOd3ylrolutYjMw6OiPP89cifpZ5bolQeMb/oBJ2e ansible@homelab-proxmox-platform"

templates = {
  ubuntu = {
    vm_id = 9000
    url   = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  }

  debian = {
    vm_id = 9001
    url   = "https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-genericcloud-amd64.qcow2"
  }

  windows = {
    vm_id = 9003
  }
}

lxc_templates = {
  debian = {
    url = "https://download.proxmox.com/images/system/debian-13-standard_13.6-1_amd64.tar.zst"
  }
}

vlans = {
  infra = {
    vlan_id  = 101
    cidr     = "10.10.103.0/24"
    isolated = false
  }

  minecraft = {
    vlan_id = 200
    cidr    = "10.10.101.0/24"
  }

  k3s = {
    vlan_id  = 210
    cidr     = "10.10.102.0/24"
    isolated = false
  }
}

vms = {
  minecraft = {
    vlan       = "minecraft"
    vm_id      = 120
    host_index = 50
    cores      = 6
    memory     = 16384
    disk_size  = 60
    packages   = ["openjdk-21-jre-headless"]
    started    = false
  }

  k3s-cp-1 = {
    vlan       = "k3s"
    vm_id      = 210
    host_index = 10
    os         = "debian"
    group      = "k3s_server"
    cores      = 2
    memory     = 4096
    disk_size  = 30
    packages   = ["curl", "open-iscsi", "nfs-common"]
    started    = true
  }

  k3s-worker-1 = {
    vlan       = "k3s"
    vm_id      = 211
    host_index = 21
    os         = "debian"
    group      = "k3s_agents"
    cores      = 4
    memory     = 8192
    disk_size  = 50
    packages   = ["curl", "open-iscsi", "nfs-common"]
    started    = true
  }

  k3s-worker-2 = {
    vlan       = "k3s"
    vm_id      = 212
    host_index = 22
    os         = "debian"
    group      = "k3s_agents"
    cores      = 4
    memory     = 8192
    disk_size  = 50
    packages   = ["curl", "open-iscsi", "nfs-common"]
    started    = true
  }

  win-1 = {
    vlan       = "k3s"
    vm_id      = 213
    host_index = 30
    os         = "windows"
    cores      = 4
    memory     = 8192
    started    = true
  }
}

containers = {
  dns = {
    vlan       = "infra"
    vm_id      = 156
    host_index = 156
    os         = "debian"
    cores      = 1
    memory     = 256
    disk_size  = 4
    started    = true
  }
}
