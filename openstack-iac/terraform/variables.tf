##############################################################################
# variables.tf — All tuneable knobs live here. Ports are defined ONCE and
# reused across security-group rules, Ansible group_vars, and nginx configs.
##############################################################################

# ── Networking ──────────────────────────────────────────────────────────────

variable "external_network_name" {
  description = "Name or ID of the external / provider network"
  type        = string
  default     = "external-net"
}

variable "internal_cidr" {
  description = "CIDR for the private subnet"
  type        = string
  default     = "192.168.100.0/24"
}

variable "dns_nameservers" {
  description = "DNS servers for the subnet"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

# ── Compute ─────────────────────────────────────────────────────────────────

variable "image_name" {
  description = "Glance image to boot instances from"
  type        = string
  default     = "Ubuntu-22.04"
}

variable "flavor_name" {
  description = "Nova flavor for all instances"
  type        = string
  default     = "m1.small"
}

variable "key_pair_name" {
  description = "Name of an existing Nova key pair for SSH access"
  type        = string
}

# ── Ports (defined ONCE, reused everywhere) ─────────────────────────────────

variable "web_server_port" {
  description = "Port nginx listens on inside the web servers"
  type        = number
  default     = 80
}

variable "lb_listen_port" {
  description = "Port the load-balancer exposes to the outside world"
  type        = number
  default     = 8082
}
