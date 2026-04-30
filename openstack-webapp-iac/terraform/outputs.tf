output "web_private_ips" {
  description = "Private IP addresses of web servers"
  value = [
    for instance in openstack_compute_instance_v2.web :
    instance.access_ip_v4
  ]
}

output "nfs_private_ip" {
  description = "Private IP address of NFS server"
  value       = openstack_compute_instance_v2.nfs.access_ip_v4
}

output "load_balancer_private_ip" {
  description = "Private IP address of load balancer"
  value       = openstack_compute_instance_v2.load_balancer.access_ip_v4
}

output "load_balancer_floating_ip" {
  description = "Public floating IP of load balancer"
  value       = openstack_networking_floatingip_v2.lb_fip.address
}

output "nfs_volume_id" {
  description = "Attached NFS data volume ID (empty when create_nfs_volume is false)"
  value       = var.create_nfs_volume ? openstack_blockstorage_volume_v3.nfs_data[0].id : null
}