terraform {
  # Pin Terraform to a known-compatible major/minor range.
  # Version pinning improves reproducibility across team members and CI runners.
  required_version = ">= 1.5.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}