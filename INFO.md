## Below is a compact Terraform + Ansible solution that:

* provisions webserver1 and webserver2
* creates a security group allowing inbound 22/tcp and 80/tcp
* allocates floating IPs
* generates an Ansible inventory from Terraform
* installs nginx and serves distinct content per host

I used Neutron security groups on the ports, because the OpenStack provider docs note that when instances are attached via ports, security groups should be placed on the port rather than directly on the instance. I also used Terraform’s local_file resource to generate the inventory file that Ansible can consume.

## Suggested repo layout

```
.
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── versions.tf
└── ansible/
    ├── playbook.yml
    └── ansible.cfg
```