output "loadbalancer_floating_ip" {
  value = openstack_networking_floatingip_v2.lb_fip.address
}

output "loadbalancer_private_ip" {
  value = openstack_compute_instance_v2.loadbalancer.network[0].fixed_ip_v4
}

output "webserver1_private_ip" {
  value = openstack_compute_instance_v2.webserver1.network[0].fixed_ip_v4
}

output "webserver2_private_ip" {
  value = openstack_compute_instance_v2.webserver2.network[0].fixed_ip_v4
}
