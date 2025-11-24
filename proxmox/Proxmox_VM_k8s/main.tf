data "local_file" "ssh_public_key" {
  filename = "/home/dat/.ssh/ansible_key.pub"
}

#load local yaml file using templatefile()
locals{
  rendered_cloud_config = templatefile(
    "${path.module}/user-data.yaml",
    {
      SSH_KEY = trimspace(data.local_file.ssh_public_key.content)
    }
  )
}

resource "proxmox_virtual_environment_file" "cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "sff"

  source_raw {
    data = <<-EOF
    #cloud-config
    ssh_pwauth: true

    chpasswd:
      list: |
        ubuntu:123
      expire: false

    users:
      - default
      - name: ansible
        groups: [sudo]
        shell: /bin/bash
        ssh_authorized_keys:
          - ${trimspace(data.local_file.ssh_public_key.content)}
        sudo: ALL=(ALL) NOPASSWD:ALL

    packages:
      - qemu-guest-agent
      - net-tools
      - nfs-common

    runcmd:
      - systemctl enable qemu-guest-agent
      - systemctl start qemu-guest-agent
      - echo "cloud-init complete" > /tmp/cloud-init.done
    EOF

    file_name = "cloud-config.yaml"
  }
}


#download ubuntu cloud image
resource "proxmox_virtual_environment_download_file" "latest_ubuntu_img" {
  content_type        = "iso"
  datastore_id        = "local"
  file_name           = "ubuntu-cloudimg-noble.img"
  node_name           = "sff"
  url                 = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  #overwrite           = true
  #overwrite_unmanaged = true
  #checksum_algorithm  = "sha512"
  #checksum            = "f7ac3fb9d45cdee99b25ce41c3a0322c0555d4f82d967b57b3167fce878bde09590515052c5193a1c6d69978c9fe1683338b4d93e070b5b3d04e99be00018f25"
}

# create VMs
resource "proxmox_virtual_environment_vm" "k8s-controlplane" {
  for_each = var.k9s_control_planes

  name        = "k8s-${each.key}"
  description = "Kubernetes Control Plane ${each.key}"
  tags        = ["terraform", "ubuntu", "k8s"]
  node_name   = "sff"
  vm_id       = each.value.vm_id

  agent {
    enabled = true
  }

  cpu {
    cores   = each.value.cpu
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = proxmox_virtual_environment_download_file.latest_ubuntu_img.id
    interface    = "virtio0"
    size         = each.value.disk
  }

  network_device {
    bridge  = "vmbr0"
    #vlan_id = each.value.vlan_id
    model   = "virtio"
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = "192.168.101.254"   # <<< CHANGE THIS TO YOUR ROUTER
      }
    }

    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
  }
}