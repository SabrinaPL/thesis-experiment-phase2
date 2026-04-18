provider "openstack" {
  auth_url    = var.auth_url
  tenant_name = var.tenant_name
  user_name   = var.user_name
  password    = var.password
  region      = var.region
}

data "openstack_images_image_v2" "image" {
  name = var.image_name
}

data "openstack_compute_flavor_v2" "flavor" {
  name = var.flavor_name
}

data "openstack_networking_network_v2" "private" {
  name = var.private_network_name
}

data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

locals {
  servers = {
    for name in var.server_names :
    name => {
      html = <<-EOT
        <!DOCTYPE html>
        <html>
        <head>
          <title>${name}</title>
        </head>
        <body>
          <h1>${name}</h1>
          <p>This server identifies itself as ${name}</p>
        </body>
        </html>
      EOT
    }
  }
}

resource "openstack_networking_secgroup_v2" "web" {
  name        = "web-secgroup"
  description = "Allow SSH and HTTP inbound"
}

resource "openstack_networking_secgroup_rule_v2" "ingress_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

resource "openstack_networking_secgroup_rule_v2" "ingress_http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

resource "openstack_networking_secgroup_rule_v2" "egress_all" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

resource "openstack_networking_port_v2" "web" {
  for_each   = local.servers
  name       = "${each.key}-port"
  network_id = data.openstack_networking_network_v2.private.id

  security_group_ids = [
    openstack_networking_secgroup_v2.web.id
  ]
}

resource "openstack_compute_instance_v2" "web" {
  for_each    = local.servers
  name        = each.key
  image_id    = data.openstack_images_image_v2.image.id
  flavor_id   = data.openstack_compute_flavor_v2.flavor.id
  key_pair    = var.keypair_name

  network {
    port = openstack_networking_port_v2.web[each.key].id
  }
}

resource "openstack_networking_floatingip_v2" "web" {
  for_each = local.servers
  pool     = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "web" {
  for_each    = local.servers
  floating_ip = openstack_networking_floatingip_v2.web[each.key].address
  port_id     = openstack_networking_port_v2.web[each.key].id
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = templatefile("${path.module}/inventory.ini.tftpl", {
    ssh_user             = var.ssh_user
    ssh_private_key_file = var.ssh_private_key_file
    servers = {
      for name in keys(local.servers) :
      name => openstack_networking_floatingip_v2.web[name].address
    }
  })
}
