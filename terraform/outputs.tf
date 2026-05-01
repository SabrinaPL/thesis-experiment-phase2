output "lb_public_ip" {
  description = "Public IP address of the load balancer"
  value       = openstack_networking_floatingip_v2.lb_fip.address
}

output "nfs_public_ip" {
  description = "Public IP address of the NFS server"
  value       = openstack_networking_floatingip_v2.nfs_fip.address
}

output "web_public_ips" {
  description = "Public IP addresses of web servers"
  value       = openstack_networking_floatingip_v2.web_fips[*].address
}

output "web_private_ips" {
  description = "Private IP addresses of web servers"
  value       = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
}

output "lb_private_ip" {
  description = "Private IP of the load balancer"
  value       = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
}

output "nfs_private_ip" {
  description = "Private IP of the NFS server"
  value       = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
}