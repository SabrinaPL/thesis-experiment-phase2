# These outputs make it easier to inspect what Terraform created.
# Outputs are especially useful for downstream tools, scripts, and humans.

output "server_ips" {
  description = "Map of server names to IP addresses."
  value = {
    for name, instance in openstack_compute_instance_v2.webservers :
    name => try(instance.network[0].fixed_ip_v4, instance.access_ip_v4)
  }
}

output "inventory_file" {
  description = "Path to the generated Ansible inventory file."
  value       = local_file.ansible_inventory.filename
}
