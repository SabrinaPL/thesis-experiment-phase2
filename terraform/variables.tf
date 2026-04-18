# ============================================================
# variables.tf — Input Variables for the Web Server Infrastructure
# ============================================================
# WHAT ARE VARIABLES?
# Variables are the "knobs and dials" of your Terraform config.
# They let you reuse the same code across different environments
# (dev, staging, prod) by changing values WITHOUT editing code.
#
# HOW TO SET THEM:
# 1. terraform.tfvars file       — terraform apply (auto-loaded)
# 2. Command line                — terraform apply -var="ssh_key_name=mykey"
# 3. Environment variables       — export TF_VAR_ssh_key_name="mykey"
# ============================================================

# ------------------------------------------------------------
# REQUIRED VARIABLES (no default → user MUST provide a value)
# ------------------------------------------------------------

variable "ssh_key_name" {
  description = "Name of the SSH keypair already registered in OpenStack"
  type        = string

  # VALIDATION BLOCK: Terraform checks this BEFORE making any API calls,
  # saving you from a failed deployment minutes into the process.
  validation {
    condition     = length(var.ssh_key_name) > 0
    error_message = "ssh_key_name must not be empty. Provide the name of an existing OpenStack keypair."
  }
}

variable "private_key_path" {
  description = "Local filesystem path to the SSH private key (identity file) for Ansible to use"
  type        = string

  # We mark this as sensitive so Terraform won't display the path
  # in logs or plan output. While a *path* isn't itself a secret,
  # it reveals information about your local filesystem structure.
  sensitive = true

  validation {
    condition     = length(var.private_key_path) > 0
    error_message = "private_key_path must not be empty."
  }
}

# ------------------------------------------------------------
# OPTIONAL VARIABLES (have sensible defaults)
# ------------------------------------------------------------
# TIP FOR BEGINNERS: Defaults mean you can omit these in your
# terraform.tfvars and Terraform will use the default value.
# Override only when your environment differs.
# ------------------------------------------------------------

variable "image_name" {
  description = "Name of the OS image to use for the instance (must exist in your OpenStack project)"
  type        = string
  default     = "Ubuntu 22.04"
}

variable "flavor_name" {
  description = "Name of the compute flavor (i.e., the VM size — CPU, RAM, disk)"
  type        = string
  default     = "m1.small"
}

variable "network_name" {
  description = "Name of the OpenStack network to attach the instance to"
  type        = string
  default     = "private"
}

variable "floating_ip_pool" {
  description = "Name of the floating IP pool for external/public access"
  type        = string
  default     = "public"
}

variable "instance_name" {
  description = "Display name for the virtual machine instance in OpenStack"
  type        = string
  default     = "web-server"
}

variable "security_group_name" {
  description = "Name for the security group that will be created"
  type        = string
  default     = "web-server-sg"
}

variable "ssh_user" {
  description = "SSH username for the instance (depends on the cloud image — e.g., 'ubuntu' for Ubuntu images, 'centos' for CentOS)"
  type        = string
  default     = "ubuntu"
}

variable "region" {
  description = "OpenStack region to deploy into"
  type        = string
  default     = "RegionOne"
}

variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
  default     = "Education"
}

# SECURITY IMPROVEMENT: Instead of allowing SSH from the entire internet,
# we restrict it to a specific CIDR block. Default is still 0.0.0.0/0
# for backwards compatibility, but operators SHOULD override this.
variable "allowed_ssh_cidr" {
  description = <<-EOT
    CIDR block allowed to SSH into the instance.
    IMPORTANT: For production, restrict this to your IP or VPN range
    (e.g., "203.0.113.50/32" for a single IP). The default "0.0.0.0/0"
    allows SSH from ANYWHERE, which is a significant security risk.
  EOT
  type        = string
  default     = "0.0.0.0/0"

  validation {
    # Basic check that the value looks like a CIDR block
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "allowed_ssh_cidr must be a valid CIDR block (e.g., '10.0.0.0/8' or '203.0.113.50/32')."
  }
}

# BEST PRACTICE: Resource tagging for governance, cost tracking, and auditing.
# Tags help you answer: "Who owns this? What project is it for? Which
# environment is it in? Who pays for it?"
variable "tags" {
  description = "Map of tags to apply to resources for governance and cost tracking"
  type        = map(string)
  default = {
    managed_by = "terraform"
    app        = "web-server"
  }
}

variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

# NETWORK CONFIGURATION VARIABLES
variable "subnetwork_name" {
  description = "Name of the OpenStack subnet"
  type        = string
  default     = "private-network-claude-rag-eval-subnet"
}

variable "subnetwork_cidr" {
  description = "CIDR block for the OpenStack subnet"
  type        = string
  default     = "192.168.3.0/24"
}

variable "router_name" {
  description = "Name of the OpenStack router"
  type        = string
  default     = "router-claude-rag-eval"
}

variable "external_network_used" {
  description = "External network name and ID for the router gateway"
  type        = map(string)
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
    sec_group_description = "Allow HTTP access"
  }
}

variable "webserver1" {
  description = "Map of configuration values for web server 1"
  type        = map(string)
  default = {
    web1_port_name = "web1-port"
  }
}

variable "web_listening_port" {
  description = "Port the web server listens on (used in security group rules)"
  type        = number
  default     = 80
}
