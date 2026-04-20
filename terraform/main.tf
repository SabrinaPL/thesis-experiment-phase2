# =============================================================
# main.tf — Core Infrastructure Resources
# =============================================================
# This is the "heart" of our Terraform configuration. It defines
# all the cloud resources we want to create:
#   1. Network infrastructure (virtual network, subnet, router)
#   2. Security groups (firewall rules)
#   3. Compute instances (virtual machines)
#   4. Floating IPs (public IP addresses)
#
# HOW TERRAFORM WORKS (for beginners):
#   - You write the DESIRED STATE of your infrastructure here.
#   - Terraform compares it to the CURRENT STATE (in the state file).
#   - It calculates a plan: what to create, update, or destroy.
#   - When you run 'terraform apply', it makes API calls to OpenStack
#     to make the real infrastructure match your desired state.
# =============================================================

# ---------------------------------------------------------------
# Provider Configuration
# ---------------------------------------------------------------
# The provider block tells Terraform HOW to communicate with
# OpenStack. Since we're using environment variables for auth
# (OS_AUTH_URL, OS_USERNAME, etc.), we don't need any config here.
# Terraform's OpenStack provider automatically reads OS_* env vars.

provider "openstack" {
  # Authentication is handled via environment variables.
  # See variables.tf for the list of required env vars.
  #
  # WHY environment variables instead of putting creds in this file?
  #   1. This file is committed to Git — secrets in Git are a major
  #      security incident (they persist in Git history forever).
  #   2. Env vars are per-session and never written to disk.
  #   3. Different team members can use their own credentials without
  #      modifying shared code.
}

# ---------------------------------------------------------------
# Data Sources
# ---------------------------------------------------------------
# "Data sources" fetch information about EXISTING resources that
# were NOT created by this Terraform config. Think of them as
# read-only lookups.

# Look up the external network (provided by your OpenStack admin).
# This network connects your project to the internet.
data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

# Look up the OS image (e.g., Ubuntu 22.04) in the OpenStack image
# catalog. 'most_recent = true' picks the latest if multiple exist.
data "openstack_images_image_v2" "os_image" {
  name        = var.image_name
  most_recent = true
}

# Look up the compute flavor to determine VM sizing (CPU/RAM/disk).
data "openstack_compute_flavor_v2" "instance_flavor" {
  name = var.flavor_name
}

# ---------------------------------------------------------------
# Network Resources
# ---------------------------------------------------------------
# In cloud computing, you create "virtual networks" to isolate
# your VMs from other tenants. This is like having your own
# private network cable connecting only your machines.

# Create the virtual network (Layer 2 — think: the "cable")
resource "openstack_networking_network_v2" "internal" {
  name           = "${var.project_name}-internal-net"
  admin_state_up = true

  # BEST PRACTICE: Use variable-based naming so all resources
  # in this project share a consistent prefix.
}

# Create a subnet within the network (Layer 3 — think: "IP addresses")
# The subnet defines which IP addresses VMs on this network can use.
resource "openstack_networking_subnet_v2" "internal" {
  name            = "${var.project_name}-internal-subnet"
  network_id      = openstack_networking_network_v2.internal.id
  cidr            = var.internal_network_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers

  # dns_nameservers: Without these, VMs on this subnet can't resolve
  # domain names (e.g., apt can't find archive.ubuntu.com to install
  # packages). 8.8.8.8 is Google's public DNS.
}

# Create a router to connect our private network to the internet.
# Without a router, VMs can talk to each other but NOT to the outside.
resource "openstack_networking_router_v2" "router" {
  name                = "${var.project_name}-router"
  admin_state_up      = true
  external_network_id = data.openstack_networking_network_v2.external.id

  # external_network_id: Tells the router which network leads
  # to the internet, like setting a "default gateway."
}

# Attach our subnet to the router — this is the "cable" connecting
# our private network to the router.
resource "openstack_networking_router_interface_v2" "router_iface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.internal.id
}

# ---------------------------------------------------------------
# Security Groups
# ---------------------------------------------------------------
# Security groups act as virtual firewalls. They define WHICH
# network traffic is allowed to reach your VMs and which is blocked.
#
# KEY CONCEPTS:
#   - "ingress" = incoming traffic (someone connecting TO your VM)
#   - "egress"  = outgoing traffic (your VM connecting TO somewhere)
#   - By default, all ingress is DENIED and all egress is ALLOWED.
#   - You add rules to explicitly ALLOW specific traffic.
#   - We set delete_default_rules = true to have full control over
#     what's allowed (no hidden default rules).

# ==================== Web Server Security Group ====================

resource "openstack_networking_secgroup_v2" "webserver_sg" {
  name        = "${var.project_name}-webserver-sg"
  description = "Firewall rules for web servers — allows SSH and internal HTTP only"

  # delete_default_rules removes OpenStack's auto-created egress rules.
  # We'll add our own explicitly so every rule is visible in code.
  # This follows the "principle of least privilege" — only allow
  # what you explicitly define.
  delete_default_rules = true
}

# Rule: Allow SSH (port 22) for remote management.
# NOTE: In production, replace var.allowed_ssh_cidr with your
# office/VPN IP range (e.g., "203.0.113.0/24") instead of 0.0.0.0/0.
resource "openstack_networking_secgroup_rule_v2" "ws_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.allowed_ssh_cidr
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# Rule: Allow HTTP (port 80) ONLY from the internal network.
# This is a critical security control: web servers should only
# receive HTTP traffic from the load balancer (which is on the
# same internal network), NOT directly from the internet.
resource "openstack_networking_secgroup_rule_v2" "ws_http_ingress_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.webserver_port
  port_range_max    = var.webserver_port
  remote_ip_prefix  = var.internal_network_cidr  # <-- INTERNAL ONLY
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# Rule: Allow all outbound IPv4 traffic.
# VMs need outbound access to download packages (apt), fetch
# updates, and respond to incoming connections.
resource "openstack_networking_secgroup_rule_v2" "ws_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# Rule: Allow all outbound IPv6 traffic.
resource "openstack_networking_secgroup_rule_v2" "ws_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# ==================== Load Balancer Security Group ====================

resource "openstack_networking_secgroup_v2" "lb_sg" {
  name        = "${var.project_name}-lb-sg"
  description = "Firewall rules for load balancer — allows SSH and HTTP on port 8082"

  delete_default_rules = true
}

# Rule: Allow SSH access to the load balancer for management.
resource "openstack_networking_secgroup_rule_v2" "lb_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.allowed_ssh_cidr
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# Rule: Allow HTTP on port 8082 from ANYWHERE (external access).
# This is the ONLY way users reach our web application.
# Traffic flow: User -> LB:8082 -> (internal) -> WebServer:80
#
# IMPORTANT: There is intentionally NO rule for port 80 here.
# The load balancer must NOT expose port 80 (per requirements).
resource "openstack_networking_secgroup_rule_v2" "lb_http_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.lb_port    # Uses variable — single source of truth
  port_range_max    = var.lb_port
  remote_ip_prefix  = "0.0.0.0/0"   # Open to internet (this is the entry point)
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# ---------------------------------------------------------------
# Compute Instances
# ---------------------------------------------------------------
# These are the virtual machines (VMs) that will run our application.
# We create 3 VMs: 2 web servers and 1 load balancer.

# ==================== Web Server 1 ====================
resource "openstack_compute_instance_v2" "webserver1" {
  name      = "${var.project_name}-webserver1"
  image_id  = data.openstack_images_image_v2.os_image.id
  flavor_id = data.openstack_compute_flavor_v2.instance_flavor.id
  key_pair  = var.keypair_name

  # Security groups act as the firewall for this VM.
  # We reference the security group by its ID (not name) because
  # names can be ambiguous if multiple projects have the same name.
  security_groups = [openstack_networking_secgroup_v2.webserver_sg.id]

  # Connect this VM to our private network.
  network {
    uuid = openstack_networking_network_v2.internal.id
  }

  # metadata allows attaching key-value pairs to the instance.
  # This is OpenStack's equivalent of "tags" in AWS/Azure.
  # Used for organizing, searching, and cost tracking.
  metadata = {
    environment = var.environment
    project     = var.project_name
    role        = "webserver"
  }

  # depends_on ensures the router interface is created BEFORE the VM.
  # Without this, the VM might boot before the network is fully
  # connected, causing package installation to fail (no internet).
  depends_on = [openstack_networking_router_interface_v2.router_iface]
}

# ==================== Web Server 2 ====================
resource "openstack_compute_instance_v2" "webserver2" {
  name            = "${var.project_name}-webserver2"
  image_id        = data.openstack_images_image_v2.os_image.id
  flavor_id       = data.openstack_compute_flavor_v2.instance_flavor.id
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.webserver_sg.id]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }

  metadata = {
    environment = var.environment
    project     = var.project_name
    role        = "webserver"
  }

  depends_on = [openstack_networking_router_interface_v2.router_iface]
}

# ==================== Load Balancer ====================
resource "openstack_compute_instance_v2" "loadbalancer" {
  name            = "${var.project_name}-loadbalancer"
  image_id        = data.openstack_images_image_v2.os_image.id
  flavor_id       = data.openstack_compute_flavor_v2.instance_flavor.id
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.lb_sg.id]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }

  metadata = {
    environment = var.environment
    project     = var.project_name
    role        = "loadbalancer"
  }

  depends_on = [openstack_networking_router_interface_v2.router_iface]
}

# ---------------------------------------------------------------
# Floating IPs (Public IP Addresses)
# ---------------------------------------------------------------
# In OpenStack, VMs get private IPs by default. To reach them from
# the internet (e.g., for SSH or to serve web traffic), you need
# a "floating IP" — a public IP that gets mapped (NAT'd) to the
# VM's private IP.
#
# ARCHITECTURE NOTE:
#   - Web servers get floating IPs ONLY for SSH management.
#     Their security groups block external HTTP (port 80), so
#     even with a floating IP, web content isn't directly accessible.
#   - The load balancer's floating IP is the application's entry point.

resource "openstack_networking_floatingip_v2" "webserver1_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_v2" "webserver2_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

# Associate floating IPs with instances.
# This is like plugging a public IP cable into each VM.
resource "openstack_compute_floatingip_associate_v2" "webserver1_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.webserver1_fip.address
  instance_id = openstack_compute_instance_v2.webserver1.id
}

resource "openstack_compute_floatingip_associate_v2" "webserver2_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.webserver2_fip.address
  instance_id = openstack_compute_instance_v2.webserver2.id
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.loadbalancer.id
}