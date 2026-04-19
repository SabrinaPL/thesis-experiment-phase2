##############################################################################
# main.tf — Network, security groups, and compute instances
##############################################################################

# ═══════════════════════════════════════════════════════════════════════════
# 1. NETWORKING
# ═══════════════════════════════════════════════════════════════════════════

data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

resource "openstack_networking_network_v2" "internal" {
  name           = "webapp-internal-net"
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "internal" {
  name            = "webapp-internal-subnet"
  network_id      = openstack_networking_network_v2.internal.id
  cidr            = var.internal_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers
}

resource "openstack_networking_router_v2" "router" {
  name                = "webapp-router"
  admin_state_up      = true
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "router_iface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.internal.id
}

# ═══════════════════════════════════════════════════════════════════════════
# 2. SECURITY GROUPS
# ═══════════════════════════════════════════════════════════════════════════

# ── Web-server security group ──────────────────────────────────────────────
resource "openstack_networking_secgroup_v2" "webserver" {
  name        = "webserver-sg"
  description = "Allow SSH from anywhere; HTTP only from internal subnet"
}

resource "openstack_networking_secgroup_rule_v2" "ws_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.webserver.id
}

resource "openstack_networking_secgroup_rule_v2" "ws_http_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.web_server_port
  port_range_max    = var.web_server_port
  remote_ip_prefix  = var.internal_cidr          # internal only
  security_group_id = openstack_networking_secgroup_v2.webserver.id
}

# ── Load-balancer security group ───────────────────────────────────────────
resource "openstack_networking_secgroup_v2" "loadbalancer" {
  name        = "loadbalancer-sg"
  description = "Allow SSH from anywhere; HTTP on lb_listen_port from anywhere"
}

resource "openstack_networking_secgroup_rule_v2" "lb_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.loadbalancer.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_http_external" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.lb_listen_port
  port_range_max    = var.lb_listen_port
  remote_ip_prefix  = "0.0.0.0/0"                # external access
  security_group_id = openstack_networking_secgroup_v2.loadbalancer.id
}
# NOTE: port 80 is intentionally NOT opened on the load balancer.

# ═══════════════════════════════════════════════════════════════════════════
# 3. COMPUTE INSTANCES
# ═══════════════════════════════════════════════════════════════════════════

resource "openstack_compute_instance_v2" "webserver" {
  for_each = toset(["webserver1", "webserver2"])

  name            = each.key
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.key_pair_name
  security_groups = [openstack_networking_secgroup_v2.webserver.name]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }
}

resource "openstack_compute_instance_v2" "loadbalancer" {
  name            = "loadbalancer"
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.key_pair_name
  security_groups = [openstack_networking_secgroup_v2.loadbalancer.name]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }
}

# ── Floating IP for the load balancer (public access) ──────────────────────
resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.loadbalancer.id
}

# ── Floating IPs for web servers (SSH management only; HTTP is blocked) ────
resource "openstack_networking_floatingip_v2" "ws_fip" {
  for_each = openstack_compute_instance_v2.webserver
  pool     = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "ws_fip_assoc" {
  for_each    = openstack_compute_instance_v2.webserver
  floating_ip = openstack_networking_floatingip_v2.ws_fip[each.key].address
  instance_id = each.value.id
}
