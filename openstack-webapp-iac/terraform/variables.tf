variable "openstack_auth_url" {
  description = "OpenStack identity endpoint"
  type        = string
}

variable "openstack_region" {
  description = "OpenStack region"
  type        = string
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

variable "openstack_project_name" {
  description = "OpenStack project or tenant name"
  type        = string
}

variable "openstack_domain_name" {
  description = "OpenStack user domain name"
  type        = string
  default     = "Default"
}

variable "external_network_id" {
  description = "External OpenStack network ID (used for router gateway)"
  type        = string
}

variable "external_network_name" {
  description = "External OpenStack network name (used for floating IP pool)"
  type        = string
}

variable "network_name" {
  description = "Name of the internal network"
  type        = string
}

variable "subnet_name" {
  description = "Name of the internal subnet"
  type        = string
}

variable "router_name" {
  description = "Name of the router connecting internal and external networks"
  type        = string
}

variable "internal_subnet_cidr" {
  description = "Internal subnet CIDR (e.g. 10.0.0.0/24)"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.internal_subnet_cidr))
    error_message = "internal_subnet_cidr must be a valid CIDR block (e.g. 10.0.0.0/24)."
  }
}

variable "image_name" {
  description = "Image name for all instances"
  type        = string
}

variable "flavor_name" {
  description = "Flavor name for all instances"
  type        = string
}

variable "key_pair_name" {
  description = "OpenStack SSH key pair name"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH into instances"
  type        = string
}

variable "lb_http_allowed_cidr" {
  description = "CIDR allowed to access the load balancer on port 8082"
  type        = string
}

variable "web_count" {
  description = "Number of web servers"
  type        = number
  default     = 2
}

variable "nfs_volume_size_gb" {
  description = "Size of the NFS persistent volume in GB"
  type        = number
  default     = 20
}

variable "create_nfs_volume" {
  description = "Whether to create and attach a persistent block volume for the NFS server (requires volume quota > 0)"
  type        = bool
  default     = false
}

variable "instance_name_prefix" {
  description = "Prefix used for instance names"
  type        = string
  default     = "webapp"
}