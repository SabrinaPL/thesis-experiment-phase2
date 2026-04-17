# ============================================================
# outputs.tf — Values Displayed After 'terraform apply'
# ============================================================
# WHAT ARE OUTPUTS?
# Outputs are like return values from a function. After Terraform
# finishes creating resources, it displays these values. They're
# also accessible programmatically via 'terraform output' which
# is useful in scripts and CI/CD pipelines.
#
# You can also reference outputs from OTHER Terraform modules,
# enabling you to chain infrastructure components together.
# ============================================================

output "instance_name" {
  description = "Name of the provisioned instance"
  value       = openstack_compute_instance_v2.web_server.name
}

output "instance_id" {
  description = "OpenStack ID of the instance"
  value       = openstack_compute_instance_v2.web_server.id
}

output "floating_ip" {
  description = "Public floating IP address of the web server"
  value       = openstack_networking_floatingip_v2.web_fip.address
}

output "security_group_id" {
  description = "ID of the security group"
  value       = openstack_networking_secgroup_v2.web_sg.id
}

output "web_url" {
  description = "URL to access the web server via HTTP"
  value       = "http://${openstack_networking_floatingip_v2.web_fip.address}"
}

# SECURITY: We mark the SSH command as sensitive because it includes
# the private key path and IP address. Setting sensitive = true
# prevents Terraform from printing this value in the console during
# 'terraform apply'. You can still retrieve it with:
#   terraform output -raw ssh_command
output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ${var.private_key_path} ${var.ssh_user}@${openstack_networking_floatingip_v2.web_fip.address}"
  sensitive   = true
}

output "environment" {
  description = "The deployment environment"
  value       = var.environment
}
