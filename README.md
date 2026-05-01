# Final Improved IaC

---

## Repository structure

```text
.
├── terraform
│   ├── versions.tf
│   ├── backend.tf
│   ├── provider.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── ansible_inventory.tpl
│   └── cloud-init
│       └── bootstrap.yaml
├── ansible
│   ├── site.yml
│   ├── group_vars
│   │   └── all.yml
│   ├── nfs.yml
│   ├── web.yml
│   └── lb.yml
└── .gitlab-ci.yml
```

## Explanation

### 1. Storage architecture: volume + NFS

This design uses two layers for persistence and sharing:

* OpenStack block storage volume
* NFS service running on a dedicated VM

### How it works

1. Terraform provisions an OpenStack block volume.
2. Terraform attaches that volume to the NFS server.
3. Ansible:
   - formats the volume
   - mounts it on the NFS server
   - exports a shared directory
4. Both web servers mount that exported directory.
5. nginx on each web server serves content directly from the mounted NFS share.

### Why this design is useful

* The volume is persistent, so data survives if the NFS VM is replaced.
* The NFS server provides shared access so both web servers see the same files.
* The load balancer distributes requests to the two web servers using nginx’s default round-robin behavior.

### Request flow

Client → Load Balancer on 8082 → Web Server 1 or Web Server 2 on 80 → Shared files on NFS-backed storage

### CI/CD workflow

The GitLab pipeline has two stages:

#### Validate
Runs:

terraform fmt -check -recursive
terraform init
terraform validate
Purpose:

checks style/formatting
initializes providers and backend
catches configuration errors early

#### Apply
Runs:

terraform init
terraform apply -auto-approve
Purpose:

creates or updates infrastructure from the default branch
Why this follows IaC best practices
The retrieved guidance emphasized:

version-controlled IaC
formatting and validation on every change
automation in CI/CD
remote state management
secrets outside the repository
This pipeline supports those practices.

#### 3. Terraform state management approach

This solution uses:

```
terraform {
  backend "http" {}
}
```

##### Why remote state matters
Local state is risky in CI because:

* CI runners are ephemeral
* local files can be lost
* collaboration becomes difficult
* concurrent applies can corrupt state

##### Why HTTP backend works here
GitLab-compatible HTTP backends allow:

* centralized state storage
* locking support
* credentials supplied through CI variables

##### How backend config is secured
The actual values are not in code. They are passed in CI via:

* TF_HTTP_ADDRESS
* TF_HTTP_LOCK_ADDRESS
* TF_HTTP_UNLOCK_ADDRESS
* TF_HTTP_USERNAME
* TF_HTTP_PASSWORD

That keeps sensitive backend details out of the repository.

#### Improvements Made and Why

##### Improvement 1: Fixed CI YAML command formatting

Problem
The original pipeline had invalid YAML shell command formatting.

Fix
Used folded scalars with > for long Terraform commands.

Benefit
* prevents CI syntax failures
* makes commands readable
* keeps pipeline maintainable

##### Improvement 2: Added terraform fmt -check -recursive

Problem
Original pipeline validated but did not enforce formatting.

Fix
Added formatting check to the validate stage.

Benefit
* aligns with IaC best practices
* improves readability and consistency
* catches formatting drift early

##### Improvement 3: Removed provider secrets from Terraform code

Problem
The original provider expected credentials through Terraform variables.

Fix
Configured provider to rely on standard OpenStack environment variables for auth, with only region left as explicit Terraform input.

Benefit
* reduces secret exposure
* aligns better with CI/CD secret handling
* avoids embedding credentials in Terraform plans and variable passing patterns

##### Improvement 4: Hardened NFS export settings

Problem
Original export used:

* *
* no_root_squash

This is too permissive.

Fix
Changed to:

* network-restricted export
* root_squash

Benefit
* reduces privilege escalation risk
* limits unauthorized mount access
* follows safer NFS practices

##### Improvement 5: Clarified public exposure tradeoff

Problem
Web and NFS nodes had floating IPs without much warning.

Fix
Kept the design for manageability, but documented that in production they should usually remain private.

Benefit
* helps juniors understand lab vs production tradeoffs
* encourages better architecture decisions later

##### Improvement 6: Added beginner-focused comments

Problem
The original code was mostly correct, but not very educational for a new learner.

Fix
Added inline explanations about:

* security groups
* ports
* floating IPs
* remote state
* NFS architecture
* Ansible inventory generation
* IaC reproducibility

Benefit
* improves teachability
* helps juniors connect syntax to architecture concepts
* makes the repository self-documenting

#### Important Notes for Production Use

A few things are still simplified for this exercise:

Web/NFS floating IPs

* Better production design: private-only instances plus bastion host, VPN, or GitLab runner inside the internal network.
NFS export restriction

* Best practice would be to export only to the exact web server IPs rather than a subnet pattern.
No Terraform plan stage

A stronger pipeline would include:
* terraform plan
* manual approval
* terraform apply
No Ansible stage in CI

The task only required Terraform in CI.
In a fuller solution, add an ansible stage after apply.

If you want, I can next provide a fully production-hardened version with:

* exact-IP NFS export generation
* private-only web/NFS nodes
* bastion host
* terraform plan + manual approval
* GitLab job to run ansible-playbook
* tagging conventions across all OpenStack resources