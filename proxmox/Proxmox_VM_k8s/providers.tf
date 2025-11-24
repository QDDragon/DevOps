terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.57.1"
    }
  }
}

provider "proxmox" {
  endpoint = "https://192.168.101.23:8006/"
  api_token = "${var.pm_api_token_id}=${var.pm_api_token_secret}"
  insecure = true
  ssh {
    agent = true

    # node {
    #   name = "root"
    #   address = "192.168.101.23"
    # }
  }
}

# export PROXMOX_VE_SSH_USERNAME="root"
# export PROXMOX_VE_SSH_PASSWORD="<your-ssh-pass-here>"