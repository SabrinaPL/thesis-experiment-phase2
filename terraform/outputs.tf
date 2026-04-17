# ---------------------------------------------------------------------------
# outputs.tf – Values needed by Ansible and for manual verification
# ---------------------------------------------------------------------------

output "instance_name" {
  description = "Name of the provisioned instance"
  value       = openstack_compute_instance_v2.web.name
}

output "floating_ip" {
  description = "Public IP address of the web server"
  value       = openstack_networking_floatingip_v2.web_fip.address
}

output "ssh_command" {
  description = "Quick SSH command to connect to the server"
  value       = "ssh -i ${var.private_key_path} ${var.ssh_user}@${openstack_networking_floatingip_v2.web_fip.address}"
}

output "http_url" {
  description = "URL to verify nginx is serving traffic"
  value       = "http://${openstack_networking_floatingip_v2.web_fip.address}"
}
