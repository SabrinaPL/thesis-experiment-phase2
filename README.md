# 7. Deployment instructions

## Step 1: Prepare credentials securely

Avoid hardcoding secrets in files if possible. Export environment variables or use a secure .tfvars file not committed to version control.

Example:

```bash
export TF_VAR_openstack_auth_url="https://openstack.example.com:5000/v3"
export TF_VAR_openstack_region="RegionOne"
export TF_VAR_openstack_tenant_name="myproject"
export TF_VAR_openstack_user_name="myuser"
export TF_VAR_openstack_password="mypassword"
export TF_VAR_keypair_name="my-keypair"
export TF_VAR_private_key_path="$HOME/.ssh/id_rsa"
export TF_VAR_image_name="Ubuntu-22.04"
export TF_VAR_flavor_name="m1.small"
export TF_VAR_network_name="private-net"
export TF_VAR_subnet_cidr="10.0.0.0/24"
export TF_VAR_external_network_name="public"
export TF_VAR_ssh_user="ubuntu"
```

## Step 2: Initialize and apply Terraform

```bash
cd terraform
terraform init
terraform apply
```

Terraform will:

* create security groups
* create webserver1, webserver2, loadbalancer
* assign a floating IP to loadbalancer
* generate ansible/inventory.ini

## Step 3: Review generated inventory

Example: 

```bash
cat ../ansible/inventory.ini
```

## Step 4: Run Ansible

```bash
cd ../ansible
ansible-playbook playbook.yml
```

This will:

* install nginx on all three hosts
* configure webserver1 and webserver2 to serve unique HTML on port 80
* configure loadbalancer to listen on port 8082 and proxy to the web servers using round-robin

## 8. Verification steps

### Verify security expectations

From outside the internal network:
* loadbalancer:8082 should be reachable
* loadbalancer:80 should not be exposed
* webserver1:80 and webserver2:80 should not be reachable externally

Test:
```bash
curl http://<LOADBALANCER_FLOATING_IP>:8082
```

Repeat several times:
```bash
for i in {1..6}; do curl -s http://<LOADBALANCER_FLOATING_IP>:8082 | grep "Hello from"; done
```

Expected output alternates between:

* Hello from webserver1
* Hello from webserver2

That demonstrates round-robin behavior.

### Verify load balancer is not exposing port 80

```bash
curl -I http://<LOADBALANCER_FLOATING_IP>:80
```

This should fail to connect.

### Verify web servers are internal-only

Since no floating IPs are attached to the web servers and their security group allows port 80 only from subnet_cidr, they are not directly accessible externally on port 80.

If you SSH to the load balancer, you can test internal access:

```bash
ssh -i ~/.ssh/id_rsa ubuntu@<LOADBALANCER_FLOATING_IP>
curl http://<WEB1_PRIVATE_IP>:80
curl http://<WEB2_PRIVATE_IP>:80
```

## 9. Notes on requirements mapping

* Three VMs provisioned: yes
* Web SG
  * SSH 22 from anywhere: yes
  * HTTP 80 only from internal network: yes, via subnet_cidr
* LB SG
  * SSH 22 from anywhere: yes
  * HTTP 8082 from external network: yes
* Web servers not directly externally accessible on 80:
  * no floating IPs
  * SG restricts access to internal CIDR only
* Load balancer must not expose port 80:
  * only port lb_port opened
  * nginx only listens on lb_port
* Ports defined once using variables:
  * Terraform: web_port, lb_port
  * passed into Ansible inventory and reused in templates/playbooks
* Round-robin:
  * default NGINX upstream behavior, no alternative method set
* No hardcoded credentials:
  * credentials are variables, ideally supplied via env vars or secure tfvars

If you want, I can also provide this as a single combined repository layout with all files rendered exactly as they would appear on disk.