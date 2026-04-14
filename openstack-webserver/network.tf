resource "openstack_networking_network_v2" "network" {
  name           = var.network_name
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnetwork_name
  network_id = "${openstack_networking_network_v2.network.id}
  cidr       = "10.0.0.0/24"
  ip_version = 4
}

resource "openstack_networking_router_v2" "router" {
    name = var.router_name
    admin_state_up = true
    external_network_id = var.external_network_used.id
        depends_on = [openstack_networking_network_v2.network]
}
