# These outputs make it easier to inspect what Terraform created.
# Outputs are especially useful for downstream tools, scripts, and humans.

output "server_ips" {
  description = "Map of server names to floating IP addresses."
  value = {
    for name, fip in openstack_networking_floatingip_v2.webservers :
    name => fip.address
  }
}

output "inventory_file" {
  description = "Path to the generated Ansible inventory file."
  value       = local_file.ansible_inventory.filename
}
