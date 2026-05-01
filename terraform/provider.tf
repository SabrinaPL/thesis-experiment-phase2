provider "openstack" {
  # We only set region explicitly here.
  #
  # Best practice:
  # Let OpenStack credentials come from environment variables in CI/CD
  # (for example OS_AUTH_URL, OS_USERNAME, OS_PASSWORD, OS_PROJECT_NAME, etc.)
  #
  # This reduces the chance of secrets being stored in Terraform code,
  # plan files, or shell history.
  region = var.region
}