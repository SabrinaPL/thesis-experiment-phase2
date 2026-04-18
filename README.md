# Instructions to deploy and verify both servers independently

## 1. Export OpenStack credentials securely

Prefer environment variables instead of storing secrets in Terraform files:

```bash
export OS_AUTH_URL="https://openstack.example.com:5000/v3"
export OS_USERNAME="your-user"
export OS_PASSWORD="your-password"
export OS_PROJECT_NAME="your-project"
export OS_USER_DOMAIN_NAME="Default"
export OS_PROJECT_DOMAIN_NAME="Default"
export OS_REGION_NAME="RegionOne"
```

If your cloud uses slightly different OpenStack variable names, use those required by your provider/auth setup.

## 2. Prepare Terraform variables

cd terraform
cp terraform.tfvars.example terraform.tfvars

Edit terraform.tfvars and set:

* image_name
* flavor_name
* network_name
* keypair_name
* ssh_private_key_file
* ansible_user

## 3. Initialize Terraform

```bash
terraform init
```

Optional but recommended:

```bash
terraform fmt
terraform validate
```

## 4. Review the plan

```bash
terraform plan -out=tfplan
```

Check that Terraform will create:

* 1 security group
* SSH rule
* HTTP rule
* 2 instances:
  * webserver1
  * webserver2
* generated file:
    * ansible/inventory.ini

## 5. Apply the infrastructure

```bash
terraform apply tfplan
```

## 6. Check outputs
```bash
terraform output
terraform output server_ips
terraform output inventory_file
```

## 7. Review the generated inventory

```bash
cat ../ansible/inventory.ini
```

Make sure the IPs are reachable from the machine where you will run Ansible.

Important: if these are private IPs and your workstation cannot reach them, you will need:

* a VPN / bastion host, or
* floating IPs attached to the instances.

## 8. Run the Ansible playbook

```bash
cd ../ansible
ansible-playbook -i inventory.ini site.yml
```

Optional connectivity test first:

```bash
ansible -i inventory.ini all -m ping
```

## 9. Verify each server independently

Get the IPs from Terraform:

```bash
cd ../terraform
terraform output server_ips
```

Example expected output:

```
server_ips = {
  "webserver1" = "10.0.0.11"
  "webserver2" = "10.0.0.12"
}
```

Now verify each server separately:

```bash
curl http://10.0.0.11
curl http://10.0.0.12
```

Expected result for webserver1:

```html
<html>
  <body>
    <h1>webserver1</h1>
  </body>
</html>
```

Expected result for webserver2:

```html
<html>
  <body>
    <h1>webserver2</h1>
  </body>
</html>
```

You can also test by hostname through Ansible inventory names:

```bash
ansible -i ../ansible/inventory.ini webserver1 -m command -a "curl -s http://localhost"
ansible -i ../ansible/inventory.ini webserver2 -m command -a "curl -s http://localhost"
```