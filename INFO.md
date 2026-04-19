I'll create a comprehensive IaC solution for this. Let me start by reading the relevant skill documentation.Check frontend design skill for any relevant patternsCheck frontend design skill for any relevant patterns

Now let me build out the complete project structure with all the required files.

Created 5 files, ran a command
Created 5 files, ran a command

Now let me create the Ansible components:
Created 11 files
Created 11 files
Now the comprehensive README:
Created 2 files
Created 2 files
Now let me copy everything to outputs and present it:
Continue4:15 PM
Ran 2 commands, read a file
Ran 2 commands, read a file
Ran 2 commands, read a file

The complete project is ready. Here's a quick summary of how the key requirements are met:
Ports defined once, reused everywhere: web_server_port (80) and lb_listen_port (8082) are declared in terraform/variables.tf, flow into security-group rules in main.tf, and Terraform auto-generates ansible/group_vars/all.yml so the same values reach every Jinja2 template — no duplication.
No hardcoded credentials: The OpenStack provider reads OS_* environment variables from your sourced openrc.sh. The .gitignore excludes terraform.tfvars, state files, and key material.
Network isolation: The webserver security group only allows port 80 from the internal CIDR (192.168.100.0/24). The load balancer security group opens only port 8082 externally — port 80 is never added.
To deploy: source openrc.sh → terraform apply → ansible-playbook site.yml. The README has full step-by-step instructions and verification commands to confirm round-robin behavior.