# ---------------------------------------------------------------------------
# variables.tf – All configurable values for the OpenStack web server
# ---------------------------------------------------------------------------

# ── OpenStack provider credentials ──────────────────────────────────────────
variable "auth_url" {
  description = "OpenStack Identity (Keystone) endpoint URL"
  type        = string
}

variable "tenant_name" {
  description = "OpenStack project / tenant name"
  type        = string
}

variable "user_name" {
  description = "OpenStack username"
  type        = string
  sensitive   = true
}

variable "password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OpenStack region"
  type        = string
  default     = "RegionOne"
}

# ── Instance settings ───────────────────────────────────────────────────────
variable "instance_name" {
  description = "Display name for the virtual machine"
  type        = string
  default     = "web-server"
}

variable "image_name" {
  description = "Name of the OS image (e.g. Ubuntu 22.04)"
  type        = string
  default     = "Ubuntu server 24.04.3 autoupgrade"
}

variable "flavor_name" {
  description = "Instance flavor / size"
  type        = string
  default     = "c1-r1-d10"
}

variable "network_name" {
  description = "Name of the OpenStack network to attach to"
  type        = string
  default     = "private-network-claude-raw"
}

variable "subnetwork_name" {
  description = "Name of the OpenStack subnet to create"
  type        = string
  default     = "private-network-claude-raw-subnet"
}

variable "subnetwork_cidr" {
  description = "CIDR block for the OpenStack subnet"
  type        = string
  default = "192.168.3.0/24"
}

variable "router_name" {
  description = "Name of the OpenStack router to create"
  type        = string
  default     = "router-claude-raw"
}

variable "floating_ip_pool" {
  description = "Pool from which to allocate a floating (public) IP"
  type        = string
  default     = "campus"
}

variable "external_network_used" {
  description = "External network to use for floating IPs (name and ID)"
  type = object({
    name = string
    id   = string
  })
}

variable "ssh" {
  description = "SSH security group name and description"
  type        = map(string)
  default = {
    name        = "ssh-sg"
    description = "Allow SSH access"
  }
}

variable "web_sec_group" {
  description = "Web security group name and description"
  type        = map(string)
  default = {
    sec_group_name        = "web-sg"
    sec_group_description = "Allow HTTP/HTTPS access"
  }
}

variable "web_listening_port" {
  description = "Port the web server listens on (used in security group rules)"
  type        = number
  default     = 80
}

variable "webserver1" {
  description = "Map of configuration values for web server 1"
  type        = map(string)
  default = {
    web1_port_name = "web1-port"
  }
}

# ── SSH settings ────────────────────────────────────────────────────────────
variable "ssh_key_name" {
  description = "Name of the SSH keypair registered in OpenStack"
  type        = string
}

variable "private_key_path" {
  description = "Local path to the SSH private key file (identity file)"
  type        = string
}

variable "ssh_user" {
  description = "Default SSH user for the chosen image"
  type        = string
  default     = "ubuntu"
}
