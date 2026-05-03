variable "region" {
  description = "OpenStack region name"
  type        = string
}

variable "external_network_name" {
  description = "Name of the public/external network used for floating IP allocation"
  type        = string
}

variable "internal_network_name" {
  description = "Name of the existing internal network where application instances will live"
  type        = string
}

variable "internal_subnet_cidr" {
  description = "CIDR block of the internal network, used for security rules and NFS export restrictions"
  type        = string
}

variable "network_name" {
  description = "Name of the new OpenStack network to create for the application"
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet to create within the new network"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the subnet"
  type        = string
}

variable "router_name" {
  description = "Name of the router to create and connect the new network to the external network"
  type        = string
}

variable "image_name" {
  description = "Image name to use for all instances"
  type        = string
}

variable "flavor_web" {
  description = "OpenStack flavor for web servers"
  type        = string
}

variable "flavor_lb" {
  description = "OpenStack flavor for load balancer"
  type        = string
}

variable "flavor_nfs" {
  description = "OpenStack flavor for NFS server"
  type        = string
}

variable "keypair_name" {
  description = "Existing OpenStack keypair name for SSH access"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH to instances"
  type        = string
}

variable "external_http_cidr" {
  description = "CIDR allowed to reach the load balancer on port 8082"
  type        = string
  default     = "0.0.0.0/0"
}

variable "web_instance_count" {
  description = "Number of web servers to provision"
  type        = number
  default     = 2

  validation {
    condition     = var.web_instance_count == 2
    error_message = "This solution is designed for exactly 2 web servers as required by the task."
  }
}

variable "volume_size" {
  description = "Size of the NFS data volume in GB"
  type        = number
  default     = 20
}

variable "instance_name_prefix" {
  description = "Prefix used when naming infrastructure resources"
  type        = string
  default     = "app"
}

variable "ansible_user" {
  description = "SSH user used by Ansible"
  type        = string
  default     = "ubuntu"
}

variable "private_key_path" {
  description = "Path to SSH private key used by Ansible from the machine running playbooks"
  type        = string
}

variable "nfs_export_path" {
  description = "Directory exported by the NFS server"
  type        = string
  default     = "/srv/nfs/shared"
}

variable "nfs_mount_device" {
  description = "Expected block device path of the attached volume on the NFS server"
  type        = string
  default     = "/dev/vdb"
}

variable "web_mount_path" {
  description = "Path on web servers where the NFS export will be mounted and served by nginx"
  type        = string
  default     = "/usr/share/nginx/html"
}