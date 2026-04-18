resource "openstack_networking_network_v2" "network" { 
  name           = var.network_name 
  admin_state_up = "true" 
} 

resource "openstack_networking_subnet_v2" "subnet" { 
  name       = var.subnetwork_name 
  network_id = "${openstack_networking_network_v2.network.id}" 
  cidr       = var.subnetwork_cidr 
  ip_version = 4 
} 

resource "openstack_networking_router_v2" "router" { 
  name                = var.router_name 
  admin_state_up      = true 

  external_network_id = var.external_network_used.id 
    depends_on = [openstack_networking_network_v2.network] 
} 

resource "openstack_networking_router_interface_v2" "router_interface" { 
  router_id = openstack_networking_router_v2.router.id 
  subnet_id =openstack_networking_subnet_v2.subnet.id 
} 

resource "openstack_networking_port_v2" "web1_port" { 
  name           = var.webserver1["web1_port_name"] 
  network_id     = openstack_networking_network_v2.network.id 
  admin_state_up = "true" 

  fixed_ip { 
    subnet_id = openstack_networking_subnet_v2.subnet.id 
  } 

  security_group_ids = [openstack_networking_secgroup_v2.ssh.id, openstack_networking_secgroup_v2.web.id] 
  depends_on = [ openstack_networking_subnet_v2.subnet ] 
} 

resource "openstack_networking_port_v2" "web2_port" { 
  name           = var.webserver2["web2_port_name"] 
  network_id     = openstack_networking_network_v2.network.id 
  admin_state_up = "true" 

  fixed_ip { 
    subnet_id = openstack_networking_subnet_v2.subnet.id 
  } 

  security_group_ids = [openstack_networking_secgroup_v2.ssh.id, openstack_networking_secgroup_v2.web.id] 
  depends_on = [ openstack_networking_subnet_v2.subnet ] 
}

resource "openstack_networking_secgroup_v2" "ssh" { 
  name        = var.ssh["name"] 
  description = var.ssh["description"] 
}

resource "openstack_networking_secgroup_rule_v2" "ssh_rules" { 
  direction         = "ingress" 
  ethertype         = "IPv4" 
  protocol          = "tcp" 
  port_range_min    = 22 
  port_range_max    = 22 
  remote_ip_prefix  = "0.0.0.0/0" 
  security_group_id = "${openstack_networking_secgroup_v2.ssh.id}" 
} 

resource "openstack_networking_secgroup_v2" "web" { 
  name        = var.web_sec_group["sec_group_name"] 
  description = var.web_sec_group["sec_group_description"] 
} 

resource "openstack_networking_secgroup_rule_v2" "web_rules" { 
  direction         = "ingress" 
  ethertype         = "IPv4" 
  protocol          = "tcp" 
  port_range_min    = var.web_listening_port 
  port_range_max    = var.web_listening_port 
  remote_ip_prefix  = "0.0.0.0/0" 
  security_group_id = "${openstack_networking_secgroup_v2.web.id}" 
} 
