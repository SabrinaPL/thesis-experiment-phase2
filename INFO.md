# Output

Below is a complete example IaC solution using:

- Terraform to provision OpenStack infrastructure
- Ansible to configure the VMs
- NGINX as the web server and reverse-proxy load balancer

It satisfies:

- 3 VMs: `webserver1`, `webserver2`, `loadbalancer`
- web servers only allow HTTP/80 from internal network
- load balancer exposes only HTTP/8082 externally
- port values defined once and reused
- no hardcoded credentials

---

# 1. Terraform configuration

Suggested structure:

```text
.
├── terraform
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── terraform.tfvars.example
└── ansible
    ├── inventory.tpl
    ├── group_vars
    │   └── all.yml
    ├── playbook.yml
    ├── templates
    │   ├── nginx-lb.conf.j2
    │   └── web-index.html.j2
    └── ansible.cfg
```