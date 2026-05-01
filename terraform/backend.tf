terraform {
  # We intentionally leave backend settings empty here.
  # They are injected at runtime by GitLab CI using backend-config flags.
  # This prevents hardcoding backend URLs and credentials in the repository.
  backend "http" {}
}