# The OpenStack provider can read credentials from environment variables.
# This helps us avoid storing secrets in Terraform code or variable files.
provider "openstack" {
  region      = var.openstack_region
  domain_name = var.openstack_domain_name
}

# A security group is like a virtual firewall applied to instances.
# We remove default rules and define only what we need.
resource "openstack_networking_secgroup_v2" "web" {
  name                 = "web-security-group"
  description          = "Allows SSH and HTTP access to web servers"
  delete_default_rules = true
}

# Allow inbound SSH so administrators and Ansible can connect.
resource "openstack_networking_secgroup_rule_v2" "ingress_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Allow inbound HTTP so users can reach nginx on port 80.
resource "openstack_networking_secgroup_rule_v2" "ingress_http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Allow outbound IPv4 traffic.
# This is usually needed so instances can reach package repositories
# to install nginx during configuration.
resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Allow outbound IPv6 traffic where supported.
resource "openstack_networking_secgroup_rule_v2" "egress_ipv6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Create both web servers using for_each so we avoid copying almost identical
# resource blocks. This is one of the main maintainability benefits of IaC.
resource "openstack_compute_instance_v2" "webservers" {
  for_each    = var.servers
  name        = each.key
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.keypair_name

  # Some OpenStack deployments expect security group names at compute level.
  security_groups = [
    openstack_networking_secgroup_v2.web.name
  ]

  network {
    uuid = openstack_networking_network_v2.network.id
  }

  depends_on = [openstack_networking_subnet_v2.subnet]

  # Metadata helps operations teams understand what created the instance
  # and what its purpose is.
  metadata = merge(var.common_tags, {
    name = each.key
  })
}

# Generate the Ansible inventory dynamically from the Terraform-created instances.
# This prevents drift between infrastructure provisioning and configuration management.
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0640"

  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    ansible_user         = var.ansible_user
    ssh_private_key_file = var.ssh_private_key_file

    servers = {
      for name, instance in openstack_compute_instance_v2.webservers :
      name => {
        # In many OpenStack environments, network[0].fixed_ip_v4 is a private IP.
        # This works if Ansible runs from a host that can reach that network.
        ip          = try(instance.network[0].fixed_ip_v4, instance.access_ip_v4)
        web_content = var.servers[name].html_content
      }
    }
  })
}
