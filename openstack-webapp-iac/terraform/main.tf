provider "openstack" {
  auth_url            = var.openstack_auth_url
  region              = var.openstack_region
  user_name           = var.openstack_user_name
  password            = var.openstack_password
  tenant_name         = var.openstack_project_name
  user_domain_name    = var.openstack_domain_name
  domain_name         = var.openstack_domain_name
}