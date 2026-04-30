resource "openstack_networking_secgroup_v2" "web" {
  name        = "${var.instance_name_prefix}-web-sg"
  description = "Security group for web servers"
}

resource "openstack_networking_secgroup_rule_v2" "web_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web.id
}

resource "openstack_networking_secgroup_rule_v2" "web_ssh_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.internal_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.web.id
}

resource "openstack_networking_secgroup_rule_v2" "web_http_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = var.internal_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.web.id
}

resource "openstack_networking_secgroup_v2" "load_balancer" {
  name        = "${var.instance_name_prefix}-lb-sg"
  description = "Security group for nginx load balancer"
}

resource "openstack_networking_secgroup_rule_v2" "lb_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.load_balancer.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_http_8082_external" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 8082
  port_range_max    = 8082
  remote_ip_prefix  = var.lb_http_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.load_balancer.id
}

resource "openstack_networking_secgroup_v2" "nfs" {
  name        = "${var.instance_name_prefix}-nfs-sg"
  description = "Security group for NFS server"
}

resource "openstack_networking_secgroup_rule_v2" "nfs_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.nfs.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_ssh_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.internal_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.nfs.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_tcp_2049" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 2049
  port_range_max    = 2049
  remote_ip_prefix  = var.internal_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.nfs.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_udp_2049" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "udp"
  port_range_min    = 2049
  port_range_max    = 2049
  remote_ip_prefix  = var.internal_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.nfs.id
}