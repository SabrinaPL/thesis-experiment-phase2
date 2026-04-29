terraform {
  required_version = ">= 1.6.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
  }

  backend "http" {}
}

# The backend is intentionally empty. Backend values should be supplied by GitLab CI variables, not committed to the repository.