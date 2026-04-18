# These variables describe the infrastructure we want to create.
# Notice that OpenStack credentials are intentionally NOT required here.
# The provider can read credentials from standard environment variables such as:
# OS_AUTH_URL, OS_USERNAME, OS_PASSWORD, OS_PROJECT_NAME, OS_REGION_NAME, etc.
# This is safer than putting secrets in code or tfvars files.

variable "openstack_region" {
  description = "OpenStack region. Can also be provided via OS_REGION_NAME."
  type        = string
  default     = null
}

variable "openstack_domain_name" {
  description = "OpenStack domain name. Can also be provided via environment variables."
  type        = string
  default     = "Default"
}

variable "image_name" {
  description = "Image name used to boot the instances."
  type        = string
}

variable "flavor_name" {
  description = "Flavor name (CPU/RAM sizing) for the instances."
  type        = string
}

variable "network_name" {
  description = "OpenStack network name to attach instances to."
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet to create."
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the subnet (e.g. 192.168.1.0/24)."
  type        = string
}

variable "router_name" {
  description = "Name of the router to create."
  type        = string
}

variable "external_network_id" {
  description = "UUID of the external/public network for the router gateway."
  type        = string
}

variable "external_network_name" {
  description = "Name of the external/public network for floating IP allocation."
  type        = string
}

variable "keypair_name" {
  description = "Name of an existing OpenStack key pair for SSH access."
  type        = string
}

variable "ssh_private_key_file" {
  description = "Absolute path to the SSH private key used by Ansible."
  type        = string
}

variable "ansible_user" {
  description = "SSH username Ansible should use on the server."
  type        = string
  default     = "ubuntu"
}

variable "servers" {
  description = "Map of web servers to create and the HTML content each one should serve."
  type = map(object({
    html_content = string
  }))

  default = {
    webserver1 = {
      html_content = "<html><body><h1>webserver1</h1></body></html>"
    }
    webserver2 = {
      html_content = "<html><body><h1>webserver2</h1></body></html>"
    }
  }
}

variable "common_tags" {
  description = "Common metadata applied to all created instances for governance and auditability."
  type        = map(string)
  default = {
    managed_by = "terraform"
    role       = "webserver"
    project    = "iac-demo"
  }
}
