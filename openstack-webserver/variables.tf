variable "auth_url" {
  description = "OpenStack identity endpoint"
  type        = string
}

variable "tenant_name" {
  description = "OpenStack project/tenant name"
  type        = string
}

variable "user_name" {
  description = "OpenStack username"
  type        = string
}

variable "password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "OpenStack domain name"
  type        = string
  default     = "Default"
}

variable "region" {
  description = "OpenStack region"
  type        = string
}

variable "instance_name" {
  description = "Name of the web server instance"
  type        = string
  default     = "web-01"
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
  description = "OpenStack network name for the instance"
  type        = string
}

variable "subnetwork_name" {
  description = "OpenStack subnet name for the instance"
  type = string
}

variable "subnetwork_cidr" {
  description = "CIDR block for the OpenStack subnet"
  type        = string
}

variable "router_name" {
  description = "Name of the OpenStack router"
  type        = string
}

variable "ssh_key_name" {
  description = "Existing OpenStack keypair name to inject into the instance"
  type        = string
}

variable "private_key_path" {
  description = "Path to the SSH private key used by Ansible"
  type        = string
}

variable "ssh_user" {
  description = "SSH username for the instance image"
  type        = string
}

variable "public_key_path" {
  description = "Optional path to public key if you want to manage keypair creation separately"
  type        = string
  default     = null
}

variable "floating_network_name" {
  description = "External network name used to allocate a floating IP"
  type        = string
}

variable "external_network_used" {
  description = "External network object with an id attribute used for the router gateway"
  type        = map(string)
}

variable "webserver1" {
  description = "Map of configuration values for web server 1"
  type        = map(string)
}

variable "instance_fixed_ip_v4" {
  description = "Optional fixed IPv4 address on the attached network"
  type        = string
  default     = null
}

variable "web_content" {
  description = "HTML content to deploy to /var/www/html/index.html"
  type        = string
  default     = <<-EOT
    <html>
      <head><title>OpenStack Web Server</title></head>
      <body>
        <h1>Hello from OpenStack</h1>
        <p>Provisioned with Terraform and configured with Ansible.</p>
      </body>
    </html>
  EOT
}
