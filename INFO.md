I’ll produce a complete, variable-driven reference implementation organized by file, with placeholders for OpenStack-specific IDs and secrets so nothing sensitive is committed.

Below is a complete reference Infrastructure-as-Code solution for OpenStack using:

Terraform for infrastructure provisioning

Ansible for server configuration

GitLab CI/CD for Terraform execution

Remote Terraform state using an HTTP-compatible backend, suitable for GitLab-managed Terraform state or another secure remote state service