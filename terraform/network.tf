resource "openstack_networking_network_v2" "network" {
  name           = var.network_name
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  cidr       = var.subnet_cidr
  ip_version = 4
}

resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  admin_state_up      = true
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.subnet.id
}

resource "openstack_networking_floatingip_v2" "webservers" {
  for_each = var.servers
  pool     = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "webservers" {
  for_each    = var.servers
  floating_ip = openstack_networking_floatingip_v2.webservers[each.key].address
  instance_id = openstack_compute_instance_v2.webservers[each.key].id
}
