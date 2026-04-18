## Deployment Instructions

### Prerequisites

1. **Terraform** >= 1.3 installed
2. **Ansible** >= 2.12 installed
3. An OpenStack cloud with:
   - A valid image (e.g., Ubuntu 22.04)
   - A network accessible by the instances
   - An SSH keypair registered in OpenStack (private key available locally)
   - A floating IP pool for external access

### Step 1 — Configure Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your real values
```

> **Important:** Never commit `terraform.tfvars` to version control. Add it to `.gitignore`.

### Step 2 — Provision Infrastructure

```bash
cd terraform

terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

After a successful apply you will see output similar to:

```
webserver_ips = {
  "webserver1" = "203.0.113.10"
  "webserver2" = "203.0.113.11"
}
inventory_file = "../ansible/inventory.ini"
```

The dynamic inventory file is automatically written to `ansible/inventory.ini`.

### Step 3 — Verify Generated Inventory

```bash
cat ../ansible/inventory.ini
```

Expected content:

```ini
[webservers]
webserver1 ansible_host=203.0.113.10 ansible_user=ubuntu server_name=webserver1
webserver2 ansible_host=203.0.113.11 ansible_user=ubuntu server_name=webserver2

[webservers:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

### Step 4 — Configure Servers with Ansible

```bash
cd ../ansible

# Verify connectivity first
ansible -i inventory.ini webservers -m ping --private-key=~/.ssh/your_private_key

# Run the playbook
ansible-playbook -i inventory.ini playbook.yml --private-key=~/.ssh/your_private_key
```

### Step 5 — Verify Each Server Independently

```bash
# Get IPs from Terraform output
cd ../terraform
WS1_IP=$(terraform output -json webserver_ips | jq -r '.webserver1')
WS2_IP=$(terraform output -json webserver_ips | jq -r '.webserver2')

# Test webserver1
curl http://$WS1_IP
# Expected: "Hello from webserver1!"

# Test webserver2
curl http://$WS2_IP
# Expected: "Hello from webserver2!"

# Verify SSH access
ssh -i ~/.ssh/your_private_key ubuntu@$WS1_IP "hostname"
ssh -i ~/.ssh/your_private_key ubuntu@$WS2_IP "hostname"
```

### Step 6 — Tear Down

```bash
cd terraform
terraform destroy
```

---

## Design Decisions & Notes

| Decision                                    | Rationale                                                                     |
| ------------------------------------------- | ----------------------------------------------------------------------------- |
| `for_each` on `var.webservers` map          | Eliminates duplication; adding a third server requires only a map entry       |
| `delete_default_rules = true`               | Gives Terraform full control over all security group rules                    |
| Ingress rules via `local.ingress_rules` map | DRY approach — new ports require only a map entry                             |
| `local_file` for inventory                  | Inventory is regenerated on every `apply`, always in sync with infrastructure |
| `server_name` host variable in inventory    | Passed directly to the Jinja2 template so each server renders unique content  |
| Credentials only in `terraform.tfvars`      | Never hardcoded; the file is excluded from VCS                                |
| OS-family conditional in Ansible            | Playbook works on both Debian/Ubuntu and RedHat/CentOS images                 |

```
