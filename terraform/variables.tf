variable "auth_url" {
  description = "OpenStack identity endpoint"
  type        = string
  sensitive   = true
}

variable "tenant_name" {
  description = "OpenStack project/tenant name"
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
}

variable "external_network_name" {
  description = "External network used to allocate floating IPs"
  type        = string
}

variable "private_network_name" {
  description = "Private network where instances are attached"
  type        = string
}

variable "image_name" {
  description = "Image name for the instances"
  type        = string
}

variable "flavor_name" {
  description = "Flavor name for the instances"
  type        = string
}

variable "keypair_name" {
  description = "Existing OpenStack keypair name"
  type        = string
}

variable "ssh_private_key_file" {
  description = "Path to the SSH private key used by Ansible"
  type        = string
}

variable "ssh_user" {
  description = "SSH username for the image"
  type        = string
  default     = "ubuntu"
}

variable "server_names" {
  description = "Names of web servers to create"
  type        = list(string)
  default     = ["webserver1", "webserver2"]
}

variable "availability_zone" {
  description = "Availability zone for the instances"
  type        = string
}

variable "network_name" {
  description = "Name of the private network to create"
  type        = string
}

variable "subnetwork_cidr" {
  description = "CIDR for the private subnet"
  type        = string
}

variable "subnetwork_name" {
  description = "Name of the private subnet"
  type        = string
}

variable "external_network_used" {
  description = "External network used to allocate floating IPs (name and id)"
  type        = object({
    name = string
    id   = string
  })
}

variable "web_listening_port" {
  description = "Port number for the web server to listen on"
  type        = number
  default     = 80
}

variable "web_sec_group" {
  description = "Security group for web servers"
  type        = object({
    sec_group_name        = string
    sec_group_description = string
  })
}

variable "router" {
  description = "Router configuration (name)"
  type        = object({
    name = string
  })
}

variable "ssh" {
  description = "SSH security group configuration (name and description)"
  type        = object({
    name        = string
    description = string
  })
}
