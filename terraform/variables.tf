# =============================================================
# variables.tf — Input Variables
# =============================================================
# Variables make your Terraform code reusable and configurable.
# Instead of hardcoding values (like "m1.small" or "Ubuntu-22.04"),
# you define them here and supply values at runtime.
#
# HOW variables get their values (in order of precedence):
#   1. Command line: -var="image_name=Ubuntu-22.04"
#   2. Variable files: terraform.tfvars or *.auto.tfvars
#   3. Environment variables: TF_VAR_image_name=Ubuntu-22.04
#   4. Default value specified below
#   5. Interactive prompt (if no default and no value supplied)
# =============================================================

# ---------------------------------------------------------------
# OpenStack Authentication
# ---------------------------------------------------------------
# SECURITY NOTE: We do NOT define OpenStack credentials as Terraform
# variables anymore. Instead, we use environment variables or the
# OpenStack clouds.yaml file. This avoids the temptation to put
# passwords in .tfvars files (which could be accidentally committed).
#
# Set these environment variables before running Terraform:
#   export OS_AUTH_URL="https://your-openstack:5000/v3"
#   export OS_REGION_NAME="RegionOne"
#   export OS_PROJECT_NAME="your-project"
#   export OS_USERNAME="your-username"
#   export OS_PASSWORD="your-password"
#   export OS_USER_DOMAIN_NAME="Default"
#   export OS_PROJECT_DOMAIN_NAME="Default"
#
# Or, even better, use 'source openrc.sh' provided by your OpenStack
# dashboard, or configure ~/.config/openstack/clouds.yaml.
# ---------------------------------------------------------------

# ---------------------------------------------------------------
# Network Configuration
# ---------------------------------------------------------------

variable "external_network_name" {
  description = "Name of the external/public network in OpenStack"
  type        = string
  default     = "external"
}

variable "internal_network_cidr" {
  # CIDR = Classless Inter-Domain Routing. It's a way to define a
  # range of IP addresses. "10.0.1.0/24" means:
  #   - Network: 10.0.1.0
  #   - Subnet mask: 255.255.255.0 (the "/24")
  #   - Usable IPs: 10.0.1.1 through 10.0.1.254 (254 hosts)
  description = "CIDR block for the internal network"
  type        = string
  default     = "10.0.1.0/24"
}

variable "dns_nameservers" {
  description = "DNS nameservers for the subnet"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

# ---------------------------------------------------------------
# Compute Configuration
# ---------------------------------------------------------------

variable "image_name" {
  description = "Name of the OS image to use for instances"
  type        = string
  default     = "Ubuntu-22.04"
}

variable "flavor_name" {
  # A "flavor" in OpenStack is like an instance type in AWS (t2.micro,
  # etc.). It defines how much CPU, RAM, and disk an instance gets.
  description = "Name of the compute flavor (instance size)"
  type        = string
  default     = "m1.small"
}

variable "keypair_name" {
  # SSH keypairs let you log into instances securely without passwords.
  # You must create this keypair in OpenStack BEFORE running Terraform.
  # Command: openstack keypair create --public-key ~/.ssh/id_rsa.pub my-keypair
  description = "Name of the pre-existing SSH keypair in OpenStack"
  type        = string
}

# ---------------------------------------------------------------
# Port Configuration — SINGLE SOURCE OF TRUTH
# ---------------------------------------------------------------
# These port variables are used in both Terraform (security groups)
# and Ansible (nginx configs). Defining them once here prevents
# the classic bug where you change a port in one place but forget
# to change it in another.

variable "webserver_port" {
  description = "Port on which web servers listen for HTTP traffic"
  type        = number
  default     = 80
}

variable "lb_port" {
  description = "Port on which the load balancer listens for incoming requests"
  type        = number
  default     = 8082
}

# ---------------------------------------------------------------
# Tagging (Best Practice: Consistent Resource Tagging)
# ---------------------------------------------------------------
# Tags help you organize, track costs, and manage resources.
# In a real organization, you'd tag everything with at least:
#   - environment (dev/staging/prod)
#   - owner (team or person responsible)
#   - project (which application this belongs to)

variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name for resource identification and tagging"
  type        = string
  default     = "lb-webapp"
}

# ---------------------------------------------------------------
# SSH Access Restriction
# ---------------------------------------------------------------

variable "allowed_ssh_cidr" {
  # SECURITY: Restricting SSH access to known IP ranges is much safer
  # than allowing 0.0.0.0/0 (the entire internet). In production,
  # set this to your office IP or VPN CIDR.
  description = "CIDR block allowed to SSH into instances (restrict in production!)"
  type        = string
  default     = "0.0.0.0/0" # WARNING: Open to all — tighten for production
}

variable "ssh_private_key_path" {
  description = "Path to the SSH private key file matching the keypair registered in OpenStack"
  type        = string
}