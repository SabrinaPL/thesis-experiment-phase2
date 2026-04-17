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
  default     = "Ubuntu 22.04"
}

variable "flavor_name" {
  description = "Instance flavor / size"
  type        = string
  default     = "m1.small"
}

variable "network_name" {
  description = "Name of the OpenStack network to attach to"
  type        = string
}

variable "floating_ip_pool" {
  description = "Pool from which to allocate a floating (public) IP"
  type        = string
  default     = "external"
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
