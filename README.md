# Deployment instructions

## 1. Export credentials or use a local terraform.tfvars

Prefer environment variables or a local uncommitted terraform.tfvars file so secrets are not hardcoded in source. The OpenStack provider requires proper provider configuration, and the provider docs warn that some sensitive values can end up in Terraform state, so avoid embedding secrets in shared files.

### Example with environment variables

```bash
export TF_VAR_auth_url="https://openstack.example.com:5000/v3"
export TF_VAR_tenant_name="my-project"
export TF_VAR_user_name="my-user"
export TF_VAR_password="super-secret"
export TF_VAR_region="RegionOne"
export TF_VAR_external_network_name="public"
export TF_VAR_private_network_name="private"
export TF_VAR_image_name="Ubuntu 24.04"
export TF_VAR_flavor_name="m1.small"
export TF_VAR_keypair_name="my-existing-keypair"
export TF_VAR_ssh_private_key_file="$HOME/.ssh/id_rsa"
export TF_VAR_ssh_user="ubuntu"
```

## 2. Initialize and apply Terraform

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

## 3. Confirm inventory was generated

```bash
cat ../ansible/inventory.ini
```

## 4. Run the Ansible playbook

```bash
cd ../ansible
ansible-playbook playbook.yml
```

## Verify both servers independently

Get the IPs:

```bash
cd ../terraform
terraform output instance_ips
```

Or test directly:

```bash
curl http://$(terraform output -raw instance_ips | jq -r '.webserver1')
curl http://$(terraform output -raw instance_ips | jq -r '.webserver2')
```

A simpler manual check is:

```bash
curl http://<webserver1-floating-ip>
curl http://<webserver2-floating-ip>
```

Expected results:
* webserver1 returns HTML identifying itself as webserver1
* webserver2 returns HTML identifying itself as webserver2

You can also verify Ansible sees the generated inventory:

```bash
cd ../ansible
ansible-inventory --inventory inventory.ini --list
ansible web -m ping
```

### Notes

This solution assumes:

* you already have an OpenStack private network and an external/public network
* your image supports SSH with the chosen ssh_user
* your OpenStack project already has or allows the specified keypair

That is why the solution keeps keypair_name, network names, image name, flavor, and SSH user as variables rather than hardcoding provider-specific values. The provider docs expose data sources and resources for instances, ports, security groups, floating IPs, and keypairs, while Ansible supports INI inventory as a first-class inventory source.

I can also package this into ready-to-save files with a cleaner module structure.
