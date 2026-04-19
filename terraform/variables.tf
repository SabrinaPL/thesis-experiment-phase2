variable "openstack_auth_url" {
  description = "OpenStack identity endpoint"
  type        = string
  sensitive   = true
}

variable "openstack_region" {
  description = "OpenStack region"
  type        = string
}

variable "openstack_tenant_name" {
  description = "OpenStack project/tenant name"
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

variable "keypair_name" {
  description = "Existing OpenStack keypair name"
  type        = string
}

variable "private_key_path" {
  description = "Path to SSH private key matching keypair_name"
  type        = string
}

variable "image_name" {
  description = "OpenStack image name"
  type        = string
}

variable "flavor_name" {
  description = "OpenStack flavor name"
  type        = string
}

variable "network_name" {
  description = "OpenStack network name"
  type        = string
}

variable "subnetwork_name" {
  description = "OpenStack subnet name"
  type        = string
}

variable "router_name" {
  description = "OpenStack router name"
  type        = string
}

variable "external_network_id" {
  description = "OpenStack external network ID for router gateway"
  type        = string
}

variable "ssh" {
  type = map(string)
  default = {
    name = "ssh-gpt-rag"
    description = "SSH sec group for GPT RAG"
  }
}

variable "subnet_cidr" {
  description = "Internal subnet CIDR used by instances, for allowing web access only from internal network"
  type        = string
}

variable "external_network_name" {
  description = "External floating IP network/pool"
  type        = string
}

variable "ssh_user" {
  description = "Default SSH user for the image"
  type        = string
  default     = "ubuntu"
}

variable "web_port" {
  description = "Internal web server port"
  type        = number
  default     = 80
}

variable "lb_port" {
  description = "External load balancer listen port"
  type        = number
  default     = 8082
}
