variable "openstack_auth_url" {
  description = "OpenStack Keystone authentication URL"
  type        = string
  sensitive   = true
}

variable "openstack_user_name" {
  description = "OpenStack username"
  type        = string
  sensitive   = true
}

variable "openstack_password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

variable "openstack_tenant_name" {
  description = "OpenStack tenant/project name"
  type        = string
}

variable "openstack_region" {
  description = "OpenStack region"
  type        = string
  default     = "RegionOne"
}

variable "image_id" {
  description = "ID of the image to use for instances (e.g., Ubuntu 22.04)"
  type        = string
}

variable "flavor_name" {
  description = "Flavor (instance size) for the web servers"
  type        = string
  default     = "m1.small"
}

variable "network_id" {
  description = "ID of the network to attach instances to"
  type        = string
}

variable "keypair_name" {
  description = "Name of the SSH keypair already registered in OpenStack"
  type        = string
}

variable "floating_ip_pool" {
  description = "Name of the floating IP pool for external access"
  type        = string
  default     = "public"
}

variable "ssh_user" {
  description = "SSH user for the provisioned instances"
  type        = string
  default     = "ubuntu"
}

variable "ssh" {
  type = map(string)
  default = {
    name = "ssh-security-group"
    description = "SSH security group"
  }  
}

variable "webservers" {
  description = "Map of web server names to their configuration"
  type = map(object({
    name = string
  }))
  default = {
    webserver1 = { name = "webserver1" }
    webserver2 = { name = "webserver2" }
  }
}

variable "network_name" {
  description = "Name of the OpenStack network to create"
  type        = string
}

variable "subnetwork_name" {
  description = "Name of the OpenStack subnet to create"
  type        = string
}

variable "router_name" {
  description = "Name of the OpenStack router to create"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the OpenStack subnet"
  type        = string
}

variable "external_network_id" {
  description = "ID of the external network for router gateway"
  type        = string
}
