resource "openstack_compute_instance_v2" "web" {
  count       = var.web_count
  name        = "${var.instance_name_prefix}-web-${count.index + 1}"
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.key_pair_name

  security_groups = [
    openstack_networking_secgroup_v2.web.name
  ]

  network {
    uuid = openstack_networking_network_v2.network.id
  }

  depends_on = [openstack_networking_router_interface_v2.router_interface]
}

resource "openstack_compute_instance_v2" "load_balancer" {
  name        = "${var.instance_name_prefix}-lb"
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.key_pair_name

  security_groups = [
    openstack_networking_secgroup_v2.load_balancer.name
  ]

  network {
    uuid = openstack_networking_network_v2.network.id
  }

  depends_on = [openstack_networking_router_interface_v2.router_interface]
}

resource "openstack_compute_instance_v2" "nfs" {
  name        = "${var.instance_name_prefix}-nfs"
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.key_pair_name

  security_groups = [
    openstack_networking_secgroup_v2.nfs.name
  ]

  network {
    uuid = openstack_networking_network_v2.network.id
  }

  depends_on = [openstack_networking_router_interface_v2.router_interface]
}

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.load_balancer.id
}