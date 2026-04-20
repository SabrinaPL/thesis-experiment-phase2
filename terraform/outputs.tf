# =============================================================
# outputs.tf — Output Values
# =============================================================
# Outputs are values that Terraform displays after 'apply' and
# makes available to other tools. We use them to:
#   1. See key information (like IP addresses) without logging
#      into the OpenStack dashboard.
#   2. Feed data into Ansible (via the generate_inventory.sh script)
#      using 'terraform output -raw <name>'.
#
# Think of outputs as the "return values" of your Terraform config.
# =============================================================

# ---------------------------------------------------------------
# Private IPs — Used by the load balancer to reach web servers
# ---------------------------------------------------------------
output "webserver1_private_ip" {
  description = "Private IP of webserver1 (internal network)"
  value       = openstack_compute_instance_v2.webserver1.access_ip_v4
}

output "webserver2_private_ip" {
  description = "Private IP of webserver2 (internal network)"
  value       = openstack_compute_instance_v2.webserver2.access_ip_v4
}

output "loadbalancer_private_ip" {
  description = "Private IP of the load balancer (internal network)"
  value       = openstack_compute_instance_v2.loadbalancer.access_ip_v4
}

# ---------------------------------------------------------------
# Floating (Public) IPs — Used for SSH and external access
# ---------------------------------------------------------------
output "webserver1_floating_ip" {
  description = "Public IP of webserver1 (for SSH management only)"
  value       = openstack_networking_floatingip_v2.webserver1_fip.address
}

output "webserver2_floating_ip" {
  description = "Public IP of webserver2 (for SSH management only)"
  value       = openstack_networking_floatingip_v2.webserver2_fip.address
}

output "loadbalancer_floating_ip" {
  description = "Public IP of the load balancer (application entry point)"
  value       = openstack_networking_floatingip_v2.lb_fip.address
}

# ---------------------------------------------------------------
# Port Information — Useful for verification scripts
# ---------------------------------------------------------------
output "webserver_port" {
  description = "Port web servers listen on"
  value       = var.webserver_port
}

output "lb_port" {
  description = "Port the load balancer listens on"
  value       = var.lb_port
}

# Convenience output: the full URL to access the application.
output "lb_url" {
  description = "URL to access the load-balanced application"
  value       = "http://${openstack_networking_floatingip_v2.lb_fip.address}:${var.lb_port}"
}

output "ssh_private_key_path" {
  description = "Path to the SSH private key used by Ansible to connect to instances"
  value       = var.ssh_private_key_path
}