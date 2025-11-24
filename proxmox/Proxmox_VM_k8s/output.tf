# output "k8s_master_ip" {
#   value = proxmox_virtual_environment_vm.k8s-controlplane["master"].ipv4_addresses[1][0]
# }
# output "k8s_worker1_ip" {
#   value = proxmox_virtual_environment_vm.k8s-controlplane["worker1"].ipv4_addresses[1][0]
# }
# output "k8s_worker2_ip" { 
#   value = proxmox_virtual_environment_vm.k8s-controlplane["worker2"].ipv4_addresses[1][0]
# } 

output "all_ips" {
	value = {
		for name, vm in proxmox_virtual_environment_vm.k8s-controlplane :
		name => vm.ipv4_addresses[1][0]
	}
}

output "ssh_config" {
  value = join("\n", [
    for name, vm in proxmox_virtual_environment_vm.k8s-controlplane :
    <<-EOF
    Host ${name}
      HostName ${vm.ipv4_addresses[1][0]}
      User ubuntu
      IdentityFile ~/.ssh/homelab
    EOF
  ])
}