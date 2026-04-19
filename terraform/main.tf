terraform {
  required_version = ">= 1.3.0"
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.53.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# ---------------------------------------------------------------------------
# Provider
# ---------------------------------------------------------------------------
provider "openstack" {
  user_name   = var.openstack_user_name
  tenant_name = var.openstack_tenant_name
  password    = var.openstack_password
  auth_url    = var.openstack_auth_url
  region      = var.openstack_region
}

# ---------------------------------------------------------------------------
# Security Group & Rules (single group shared by both servers)
# ---------------------------------------------------------------------------
resource "openstack_networking_secgroup_v2" "web_sg" {
  name                 = "web-security-group"
  description          = "Allow inbound SSH and HTTP traffic"
  delete_default_rules = true
}

# Default egress – IPv4
resource "openstack_networking_secgroup_rule_v2" "egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# Default egress – IPv6
resource "openstack_networking_secgroup_rule_v2" "egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# Ingress rules defined as a local map to avoid duplication
locals {
  ingress_rules = {
    ssh = {
      protocol       = "tcp"
      port_range_min = 22
      port_range_max = 22
      description    = "Allow SSH"
    }
    http = {
      protocol       = "tcp"
      port_range_min = 80
      port_range_max = 80
      description    = "Allow HTTP"
    }
  }
}

resource "openstack_networking_secgroup_rule_v2" "ingress" {
  for_each = local.ingress_rules

  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = each.value.protocol
  port_range_min    = each.value.port_range_min
  port_range_max    = each.value.port_range_max
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
  description       = each.value.description
}

# ---------------------------------------------------------------------------
# Floating IPs (one per server)
# ---------------------------------------------------------------------------
resource "openstack_networking_floatingip_v2" "fip" {
  for_each = var.webservers
  pool     = var.floating_ip_pool
}

# ---------------------------------------------------------------------------
# Compute Instances
# ---------------------------------------------------------------------------
resource "openstack_compute_instance_v2" "webserver" {
  for_each = var.webservers

  name            = each.value.name
  image_id        = var.image_id
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.web_sg.name]

  network {
    uuid = openstack_networking_network_v2.network.id
  }

  metadata = {
    role = "webserver"
  }
}

# ---------------------------------------------------------------------------
# Associate Floating IPs
# ---------------------------------------------------------------------------
resource "openstack_compute_floatingip_associate_v2" "fip_assoc" {
  for_each    = var.webservers
  floating_ip = openstack_networking_floatingip_v2.fip[each.key].address
  instance_id = openstack_compute_instance_v2.webserver[each.key].id
}

# ---------------------------------------------------------------------------
# Generate Ansible Inventory
# ---------------------------------------------------------------------------
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0644"
  content = templatefile("${path.module}/templates/inventory.tpl", {
    webservers = {
      for key, ws in var.webservers : key => {
        ansible_host = openstack_networking_floatingip_v2.fip[key].address
        hostname     = ws.name
      }
    }
    ssh_user = var.ssh_user
  })
}
