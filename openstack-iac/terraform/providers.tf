##############################################################################
# providers.tf — OpenStack provider; credentials come from environment or
# clouds.yaml — NEVER hardcoded.
##############################################################################

terraform {
  required_version = ">= 1.3"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
  }
}

# Reads OS_AUTH_URL, OS_USERNAME, OS_PASSWORD, OS_PROJECT_NAME, etc.
# from the environment (source your openrc file) or from clouds.yaml.
provider "openstack" {}
