output "webserver_ips" {
  description = "Map of webserver name to its floating IP"
  value = {
    for key, ws in var.webservers : ws.name => openstack_networking_floatingip_v2.fip[key].address
  }
}

output "security_group_id" {
  description = "ID of the created security group"
  value       = openstack_networking_secgroup_v2.web_sg.id
}

output "inventory_file" {
  description = "Path to the generated Ansible inventory"
  value       = local_file.ansible_inventory.filename
}
