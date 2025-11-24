variable "k9s_control_planes" {
  type = map(object({
    vm_id   = number
    ip      = string
    cpu     = number
    memory  = number
    disk    = number
    #vlan_id = number
  }))

  default = {
    master ={
      vm_id   = 400
      ip      = "192.168.101.51/24"
      cpu     = 2
      memory  = 4096
      disk    = 100
      #vlan_id = 100
    },
    worker1 = {
      vm_id   = 200
      ip      = "192.168.101.52/24"
      cpu     = 2
      memory  = 4096
      disk    = 100
      #vlan_id = 100
    },
    worker2 = {
      vm_id   = 300
      ip      = "192.168.101.53/24"
      cpu     = 2
      memory  = 4096
      disk    = 100
      #vlan_id = 100
    }
  }
}

variable "pm_api_token_id" { type = string } ## e.g. "root@pam!terraform"
variable "pm_api_token_secret" { 
    type = string 
    sensitive = true 
    }

