### Project Structure

```

.
├── .gitignore # <-- NEW: Prevents secrets from being committed
├── terraform/
│ ├── main.tf
│ ├── variables.tf
│ ├── outputs.tf
│ ├── terraform.tfvars.example
│ └── versions.tf # <-- NEW: Separated provider version constraints
├── ansible/
│ ├── ansible.cfg # <-- NEW: Centralized Ansible configuration
│ ├── inventory.ini # (generated — gitignored)
│ ├── playbook.yml
│ ├── group_vars/
│ │ └── all.yml
│ ├── roles/
│ │ ├── webserver/
│ │ │ ├── tasks/main.yml
│ │ │ ├── handlers/main.yml
│ │ │ └── templates/
│ │ │ ├── nginx-webserver.conf.j2
│ │ │ └── index.html.j2
│ │ └── loadbalancer/
│ │ ├── tasks/main.yml
│ │ ├── handlers/main.yml
│ │ └── templates/
│ │ └── nginx-lb.conf.j2
│ └── generate_inventory.sh
└── README.md

````

## Deployment Instructions

### Prerequisites

| Tool          | Minimum Version             | Purpose                        |
| ------------- | --------------------------- | ------------------------------ |
| Terraform     | >= 1.3                      | Provision cloud infrastructure |
| Ansible       | >= 2.12                     | Configure servers              |
| OpenStack CLI | Optional                    | Verify resources               |
| SSH keypair   | Pre-registered in OpenStack | Secure server access           |

### Step 0: Prepare OpenStack Credentials (Secure Method)

```bash
# Download your OpenStack RC file from the OpenStack dashboard:
#   Project → API Access → Download OpenStack RC File
#
# Then source it (this sets environment variables for the session):
source ~/your-project-openrc.sh
# You'll be prompted for your password — it stays in memory only.

# Verify credentials work:
openstack server list
```

### Step 1: Provision Infrastructure with Terraform

```bash
cd terraform

# Create your variables file from the template
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars — fill in YOUR values.
# NOTE: No credentials needed here (they come from env vars).
vim terraform.tfvars

# BEST PRACTICE: Format and validate before applying.
# 'fmt' auto-formats your .tf files to canonical style.
# 'validate' checks for syntax errors and invalid references.
terraform fmt
terraform validate

# Initialize Terraform — downloads the OpenStack provider plugin.
# Run this once, or after changing provider versions.
terraform init

# Preview what Terraform will do WITHOUT making changes.
# ALWAYS review the plan before applying!
terraform plan

# Apply the configuration — creates all resources.
# Remove '-auto-approve' in production to require manual confirmation.
terraform apply
```

### Step 2: Generate Ansible Inventory

```bash
cd ..  # Return to project root

chmod +x ansible/generate_inventory.sh
./ansible/generate_inventory.sh

# Verify the generated inventory
cat ansible/inventory.ini
```

### Step 3: Wait for Instances to Boot

```bash
# Cloud instances need 30-90 seconds to fully boot.
# Test SSH connectivity before running Ansible:
cd ansible
ansible all -m ping --timeout=30

# If this fails, wait a bit and try again.
# You can also test manually:
# ssh ubuntu@<FLOATING_IP>
```

### Step 4: Configure Servers with Ansible

```bash
# Run the playbook (from the ansible/ directory)
ansible-playbook playbook.yml

# If it fails partway, just run it again — Ansible is idempotent!
# Only tasks that need changes will actually do anything.
```

### Step 5: Verify Load Balancing

```bash
# Get the load balancer URL
LB_URL=$(terraform -chdir=../terraform output -raw lb_url)
echo "Load Balancer URL: $LB_URL"

# Send multiple requests — responses should alternate between servers
echo "=== Testing Round-Robin Load Balancing ==="
for i in $(seq 1 6); do
    echo "--- Request $i ---"
    curl -s "$LB_URL" | grep "<h1>"
    echo ""
done
```

**Expected output:**

```
--- Request 1 ---
<h1>Hello from webserver1!</h1>
--- Request 2 ---
<h1>Hello from webserver2!</h1>
--- Request 3 ---
<h1>Hello from webserver1!</h1>
--- Request 4 ---
<h1>Hello from webserver2!</h1>
--- Request 5 ---
<h1>Hello from webserver1!</h1>
--- Request 6 ---
<h1>Hello from webserver2!</h1>
```

### Step 6: Verify Security Constraints

```bash
WS1_FIP=$(terraform -chdir=terraform output -raw webserver1_floating_ip)
LB_FIP=$(terraform -chdir=terraform output -raw loadbalancer_floating_ip)

echo "=== Security Verification ==="

# Test 1: Web server port 80 should be BLOCKED from external
echo -n "WS port 80 blocked externally: "
curl -s --connect-timeout 5 "http://${WS1_FIP}:80" > /dev/null 2>&1 \
  && echo "FAIL ✗" || echo "PASS ✓"

# Test 2: LB port 80 should be BLOCKED
echo -n "LB port 80 blocked: "
curl -s --connect-timeout 5 "http://${LB_FIP}:80" > /dev/null 2>&1 \
  && echo "FAIL ✗" || echo "PASS ✓"

# Test 3: LB port 8082 should be OPEN
echo -n "LB port 8082 accessible: "
curl -s --connect-timeout 5 "http://${LB_FIP}:8082" > /dev/null 2>&1 \
  && echo "PASS ✓" || echo "FAIL ✗"

# Test 4: SSH should work on all instances
echo -n "SSH to webserver1: "
ssh -o ConnectTimeout=5 -o BatchMode=yes ubuntu@${WS1_FIP} "echo OK" 2>/dev/null \
  && echo "PASS ✓" || echo "FAIL ✗"

echo -n "SSH to loadbalancer: "
ssh -o ConnectTimeout=5 -o BatchMode=yes ubuntu@${LB_FIP} "echo OK" 2>/dev/null \
  && echo "PASS ✓" || echo "FAIL ✗"
```

### Cleanup

```bash
cd terraform
terraform destroy
# Review the plan, then type 'yes' to confirm.
```