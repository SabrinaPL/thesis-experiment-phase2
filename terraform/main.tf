provider "openstack" {
  auth_url    = var.openstack_auth_url
  region      = var.openstack_region
  tenant_name = var.openstack_tenant_name
  user_name   = var.openstack_user_name
  password    = var.openstack_password
}

data "openstack_networking_network_v2" "network" {
  name = var.network_name
}

resource "openstack_compute_secgroup_v2" "web_sg" {
  name        = "web-security-group"
  description = "Security group for internal web servers"

  rule {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }

  rule {
    from_port   = var.web_port
    to_port     = var.web_port
    ip_protocol = "tcp"
    cidr        = var.subnet_cidr
  }
}

resource "openstack_compute_secgroup_v2" "lb_sg" {
  name        = "lb-security-group"
  description = "Security group for nginx load balancer"

  rule {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }

  rule {
    from_port   = var.lb_port
    to_port     = var.lb_port
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }
}

resource "openstack_compute_instance_v2" "webserver1" {
  name            = "webserver1"
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_compute_secgroup_v2.web_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.network.id
  }
}

resource "openstack_compute_instance_v2" "webserver2" {
  name            = "webserver2"
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_compute_secgroup_v2.web_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.network.id
  }
}

resource "openstack_compute_instance_v2" "loadbalancer" {
  name            = "loadbalancer"
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_compute_secgroup_v2.lb_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.network.id
  }
}

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.loadbalancer.id
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/../ansible/inventory.tpl", {
    ssh_user        = var.ssh_user
    private_key     = var.private_key_path
    web1_name       = openstack_compute_instance_v2.webserver1.name
    web1_ip         = openstack_compute_instance_v2.webserver1.network[0].fixed_ip_v4
    web2_name       = openstack_compute_instance_v2.webserver2.name
    web2_ip         = openstack_compute_instance_v2.webserver2.network[0].fixed_ip_v4
    lb_name         = openstack_compute_instance_v2.loadbalancer.name
    lb_ip           = openstack_networking_floatingip_v2.lb_fip.address
    lb_private_ip   = openstack_compute_instance_v2.loadbalancer.network[0].fixed_ip_v4
    web_port        = var.web_port
    lb_port         = var.lb_port
  })
}
