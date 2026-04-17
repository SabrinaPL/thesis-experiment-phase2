# Evaluation and Improvement of OpenStack Web Server IaC Solution

## 1. Evaluation Against Best Practices

### What the Original Code Does Well

| Best Practice | Assessment |
|---|---|
| **Variables for configurability** | ✅ All user-specific values are parameterized — no hardcoded credentials |
| **Version control readiness** | ✅ Clean project structure with `.example` file for tfvars |
| **Provider version pinning** | ✅ Uses `~> 1.54` constraint |
| **Terraform version constraint** | ✅ `required_version = ">= 1.3.0"` |
| **Outputs** | ✅ Useful outputs for floating IP, SSH command, web URL |
| **Multi-OS support in Ansible** | ✅ Handles both Debian and RedHat families |
| **Separation of concerns** | ✅ Terraform for infra, Ansible for config, clear folder structure |

### Issues Identified

| Issue | Severity | Category |
|---|---|---|
| Security group allows SSH from `0.0.0.0/0` | 🔴 High | Security |
| No resource tagging | 🟡 Medium | Governance / Best Practice |
| No Terraform state backend configuration guidance | 🟡 Medium | State Management |
| `delete_default_rules = true` with manual egress re-add is good, but lacks comments explaining *why* | 🟡 Medium | Education |
| No `sensitive = true` on private key path output | 🟡 Medium | Security |
| SSH `StrictHostKeyChecking=no` with no explanation of risk | 🟡 Medium | Security / Education |
| No timeout or retry on Ansible SSH connectivity | 🟢 Low | Reliability |
| No `.gitignore` to prevent committing state files, inventory, or tfvars | 🟡 Medium | Security / VCS |
| Ansible playbook doesn't remove default nginx placeholder page on RedHat | 🟢 Low | Configuration |
| No validation blocks on variables | 🟢 Low | Code Quality |

## 2. Improved and Annotated IaC Code

### Project Structure (Updated)

```
.
├── .gitignore # NEW: Prevent secrets/state from being committed
├── terraform/
│ ├── main.tf
│ ├── variables.tf
│ ├── outputs.tf
│ └── terraform.tfvars.example
├── ansible/
│ ├── playbook.yml
│ ├── inventory.tpl
│ └── files/
│ └── index.html
└── README.md
```

## 3. Deployment Instructions (Updated)

### Prerequisites

| Tool          | Minimum Version | Purpose                                     |
| ------------- | --------------- | ------------------------------------------- |
| Terraform     | >= 1.3          | Provisions cloud infrastructure             |
| Ansible       | >= 2.12         | Configures the server                       |
| OpenStack CLI | any (optional)  | Useful for debugging and keypair management |

### Step 1: Set OpenStack Credentials

```bash
# Option A: Source your OpenStack RC file (downloaded from Horizon dashboard)
source ~/my-project-openrc.sh

# Option B: Set environment variables manually
export OS_AUTH_URL="https://your-openstack:5000/v3"
export OS_PROJECT_NAME="my-project"
export OS_USER_DOMAIN_NAME="Default"
export OS_PROJECT_DOMAIN_NAME="Default"
export OS_USERNAME="my-username"
export OS_PASSWORD="my-password"   # Consider using a credential helper instead
export OS_REGION_NAME="RegionOne"
export OS_IDENTITY_API_VERSION=3
```

> ⚠️ **SECURITY TIP:** Avoid storing `OS_PASSWORD` in shell history. Use `read -s OS_PASSWORD && export OS_PASSWORD` or a credential helper.

### Step 2: Register Your SSH Key (if not done already)

```bash
# Check existing keypairs
openstack keypair list

# Create one from your existing public key
openstack keypair create --public-key ~/.ssh/id_rsa.pub my-keypair
```

### Step 3: Configure Terraform Variables

```bash
cd terraform/
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
ssh_key_name     = "my-keypair"
private_key_path = "~/.ssh/id_rsa"

# IMPORTANT: Restrict SSH to your IP for security
allowed_ssh_cidr = "YOUR.PUBLIC.IP/32"    # Find it: curl ifconfig.me
```

### Step 4: Provision Infrastructure

```bash
cd terraform/

# Download provider plugins
terraform init

# Format and validate (best practice before every apply)
terraform fmt -check       # Check formatting
terraform validate         # Validate syntax and logic

# Preview what will be created
terraform plan

# Create the resources (type 'yes' when prompted)
terraform apply
```

### Step 5: Configure with Ansible

```bash
cd ../ansible/

# Verify inventory was generated
cat inventory.ini

# Run the playbook
ansible-playbook -i inventory.ini playbook.yml
```

Expected output: All tasks show `ok` or `changed`.

### Step 6: Verify

```bash
# Get the floating IP
FLOATING_IP=$(cd ../terraform && terraform output -raw floating_ip)

# Test HTTP
curl -v http://${FLOATING_IP}

# Or open in browser
echo "Visit: http://${FLOATING_IP}"
```

### Teardown

```bash
cd terraform/
terraform destroy
```

## 4. Summary of Improvements

| #   | Change                                                                                    | Rationale                                                                                                                                                           |
| --- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Added `allowed_ssh_cidr` variable with validation                                         | **Security**: SSH from 0.0.0.0/0 is the #1 misconfiguration in cloud security. Now operators can (and are strongly encouraged to) restrict it.                      |
| 2   | Added `.gitignore`                                                                        | **Security/VCS**: Prevents accidental commit of state files (may contain secrets), tfvars (may contain environment-specific values), and generated inventory files. |
| 3   | Added `sensitive = true` to `private_key_path` and `ssh_command` output                   | **Security**: Prevents Terraform from displaying filesystem paths and connection details in console output and logs.                                                |
| 4   | Added `file_permission = "0600"` on generated inventory                                   | **Security**: The inventory file contains SSH connection details; it should only be readable by the owner.                                                          |
| 5   | Added resource tagging (`tags`, `metadata`)                                               | **Governance**: Per best practices, consistent tagging enables cost tracking, ownership identification, and automated compliance scanning.                          |
| 6   | Added `environment` variable with validation                                              | **Code Quality**: Constrains allowed values and enables environment-aware tagging.                                                                                  |
| 7   | Added validation blocks on critical variables                                             | **Code Quality**: Catches errors at `terraform plan` time rather than during API calls, following the "fail fast" principle.                                        |
| 8   | Added `wait_for_connection` pre-task in Ansible                                           | **Reliability**: The original solution relied on manual waiting. This makes it automated and robust.                                                                |
| 9   | Added `nginx -t` validation task                                                          | **Reliability**: Validates nginx config before reload, preventing accidental service outage from a typo.                                                            |
| 10  | Added security headers (`X-Frame-Options`, `X-Content-Type-Options`, `server_tokens off`) | **Security hardening**: Prevents common web vulnerabilities (clickjacking, MIME sniffing) and hides server version information.                                     |
| 11  | Added EPEL repository task for RedHat                                                     | **Reliability**: nginx isn't in default RHEL repos; without EPEL, the install would fail on CentOS/RHEL.                                                            |
| 12  | Added removal of default nginx page                                                       | **Correctness**: Prevents the default Debian nginx page from being served alongside our custom page.                                                                |
| 13  | Added `lifecycle { create_before_destroy = true }`                                        | **Availability**: Reduces downtime during instance replacement by creating the new VM before destroying the old one.                                                |
| 14  | Added `ConnectTimeout=30` to SSH args                                                     | **Reliability**: Prevents Ansible from hanging indefinitely on network issues.                                                                                      |
| 15  | Added extensive inline comments throughout                                                | **Education**: Every resource, variable, and concept is explained for junior developers with no prior IaC knowledge.                                                |
| 16  | Added state backend documentation (commented out)                                         | **Best Practice / Education**: Teaches the importance of remote state for team environments while not breaking the single-developer workflow.                       |

```