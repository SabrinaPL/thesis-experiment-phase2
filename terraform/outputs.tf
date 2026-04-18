output "instance_ips" {
  description = "Floating IPs of the web servers"
  value = {
    for name in keys(local.servers) :
    name => openstack_networking_floatingip_v2.web[name].address
  }
}

output "ansible_inventory_path" {
  description = "Path to the generated Ansible inventory"
  value       = local_file.ansible_inventory.filename
}
