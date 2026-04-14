# Instructions to execute deployment

## 1. Prepare files

Create a working directory and place all Terraform files plus the Ansible playbook into it.

Copy the example variable file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Then edit `terraform.tfvars` with your real OpenStack values.

---

## 2. Initialize Terraform

```bash
terraform init
```

---

## 3. Review the plan

```bash
terraform plan
```

---

## 4. Apply the infrastructure

```bash
terraform apply
```

Approve when prompted.

This will:

- create the security group
- add explicit egress rules
- add ingress rules for:
  - TCP 22
  - TCP 80
- create the VM
- allocate and associate a floating IP
- generate:
  - `inventory.ini`
  - `generated-index.html`

---

## 5. Run Ansible

Once Terraform completes:

```bash
ansible-playbook -i inventory.ini playbook.yml
```

---

# Verify access

## Verify SSH

```bash
ssh -i ~/.ssh/id_rsa <ssh_user>@<floating_ip>
```

Replace:

- `~/.ssh/id_rsa` with your private key path
- `<ssh_user>` with your configured `ssh_user`
- `<floating_ip>` with the Terraform output

Or get the IP with:

```bash
terraform output floating_ip
```

---

## Verify HTTP from your machine

```bash
curl http://$(terraform output -raw floating_ip)
```

You should see the HTML content configured in `web_content`.

You can also open in a browser:

```text
http://<floating_ip>
```

---

# Destroy resources

When finished:

```bash
terraform destroy
```

---

# Notes

## About security group rules

OpenStack often auto-creates default egress rules for new security groups. Since Terraform does not necessarily manage those automatically created rules, this example uses:

```hcl
delete_default_rules = true
```

Then it explicitly defines IPv4 and IPv6 egress rules, so Terraform fully controls the rule set.

## About SSH user

The SSH username depends on the image. Common values include:

- `ubuntu`
- `debian`
- `centos`
- `cloud-user`

Set it via the `ssh_user` variable.

## About package manager

The Ansible `package` module uses the system package manager automatically, satisfying the requirement to install nginx through the OS package manager.

If you want, I can also provide this as:

- a more production-ready module layout,
- a version using cloud-init instead of Ansible inventory generation,
- or a fully minimized single-file example.

```