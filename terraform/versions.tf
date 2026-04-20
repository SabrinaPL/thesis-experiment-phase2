# =============================================================
# versions.tf — Provider and Terraform Version Constraints
# =============================================================
# WHY a separate file? Separating version constraints from resource
# definitions keeps things organized. As your project grows, you
# may have dozens of resources in main.tf — having version info
# at the top of that file gets lost. This is a widely-adopted
# Terraform convention.
#
# WHAT does this block do? It tells Terraform:
#   1. Which version of Terraform itself is required (required_version)
#   2. Which providers (plugins) to download and what versions to use
# =============================================================

terraform {
  # Require Terraform CLI version 1.3.0 or newer.
  # The ">=" operator means "this version or any newer version."
  # Pinning prevents teammates from using an incompatible CLI version.
  required_version = ">= 1.3.0"

  required_providers {
    # The OpenStack provider lets Terraform manage OpenStack resources
    # (VMs, networks, security groups, etc.) via the OpenStack API.
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      # The "~>" operator means "allow only patch version updates."
      # ~> 1.54 allows 1.54.0, 1.54.1, etc. but NOT 1.55.0.
      # This protects you from breaking changes in minor releases.
      version = "~> 1.54"
    }
  }

  # ---------------------------------------------------------------
  # BEST PRACTICE: Remote Backend
  # ---------------------------------------------------------------
  # In a real project, you should configure a remote backend to store
  # Terraform state. Local state files are:
  #   - Easy to lose (if your laptop dies, state is gone)
  #   - Not shareable (teammates can't collaborate)
  #   - Insecure (state contains sensitive data in plaintext)
  #
  # Example with an S3-compatible backend (many OpenStack deployments
  # offer Swift or S3-compatible object storage):
  #
  # backend "s3" {
  #   bucket         = "terraform-state"
  #   key            = "lb-webapp/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-locks"  # Prevents concurrent writes
  # }
  # ---------------------------------------------------------------
}