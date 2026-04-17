# ============================================================
# main.tf — Core Infrastructure for an OpenStack Web Server
# ============================================================
# WHAT THIS FILE DOES:
# 1. Creates a SECURITY GROUP with firewall rules (SSH + HTTP)
# 2. Allocates a FLOATING IP so the server is reachable from
#    the internet
# 3. Provisions a COMPUTE INSTANCE (virtual machine)
# 4. Associates the floating IP with the instance
# 5. Generates an ANSIBLE INVENTORY file so Ansible knows
#    how to connect to the new server
#
# KEY CONCEPT — DECLARATIVE vs IMPERATIVE:
# Terraform is DECLARATIVE: you describe the DESIRED STATE
# ("I want a VM with these properties") and Terraform figures
# out what API calls to make. This is different from imperative
# scripts ("step 1: create network, step 2: create VM...").
# ============================================================

# ------------------------------------------------------------
# Terraform Settings Block
# ------------------------------------------------------------
# This block pins the Terraform CLI version and declares which
# "providers" (plugins that talk to cloud APIs) we need.
# BEST PRACTICE: Always pin versions to avoid breaking changes
# when a new provider version is released.
# ------------------------------------------------------------
terraform {
  required_version = ">= 1.3.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
      # The "~>" operator means "any version >= 1.54.0 and < 2.0.0".
      # This allows patch/minor updates but prevents major breaking changes.
    }
  }

  # ---------------------------------------------------------------
  # STATE BACKEND (commented out — uncomment for team/production use)
  # ---------------------------------------------------------------
  # WHAT IS STATE?
  # Terraform stores a "state file" that maps your .tf configuration
  # to real cloud resources. By default this is a local file called
  # terraform.tfstate. This is fine for learning, but in a team
  # environment you MUST use a remote backend so everyone shares
  # the same state and can lock it to prevent concurrent changes.
  #
  # Example using an S3-compatible backend (like OpenStack Swift):
  # backend "s3" {
  #   bucket         = "terraform-state"
  #   key            = "web-server/terraform.tfstate"
  #   region         = "RegionOne"
  #   encrypt        = true          # Encrypt state at rest
  #   dynamodb_table = "tf-lock"     # Enables state locking
  # }
  # ---------------------------------------------------------------
}

# ------------------------------------------------------------
# Provider Configuration
# ------------------------------------------------------------
# HOW AUTHENTICATION WORKS:
# We intentionally do NOT put credentials here. Instead, the
# OpenStack provider reads them from environment variables:
#   OS_AUTH_URL, OS_PROJECT_NAME, OS_USERNAME, OS_PASSWORD, etc.
#
# BEST PRACTICE: Never hardcode credentials in Terraform files.
# Use environment variables, a secrets manager, or your CI/CD
# system's secret injection mechanism.
#
# To set these, source your OpenStack RC file:
#   source ~/my-project-openrc.sh
# ------------------------------------------------------------
provider "openstack" {
  region = var.region
}

# ============================================================
# SECURITY GROUP
# ============================================================
# WHAT IS A SECURITY GROUP?
# A security group is a virtual firewall that controls inbound
# and outbound network traffic to your instance. Think of it
# as a bouncer at a club — it decides who gets in and who
# gets out based on rules you define.
#
# PRINCIPLE OF LEAST PRIVILEGE:
# Only open the ports you actually need. Every open port is a
# potential attack surface.
# ============================================================

resource "openstack_networking_secgroup_v2" "web_sg" {
  name        = var.security_group_name
  description = "Security group for web server: allows SSH and HTTP inbound"

  # delete_default_rules = true removes OpenStack's default "allow all
  # egress" rules so we can explicitly define every rule ourselves.
  # This follows the security principle of "deny by default, allow
  # by exception" — nothing is allowed unless we explicitly say so.
  delete_default_rules = true

  # TAGGING: We merge our standard tags with resource-specific ones.
  # Tags don't affect functionality but are crucial for operations:
  # - Finding resources in a large environment
  # - Tracking costs by project/team
  # - Automated compliance scanning
  tags = merge(var.tags, {
    Name        = var.security_group_name
    environment = var.environment
  })
}

# --- Egress (outbound) rules ---
# We allow all outbound traffic so the instance can:
# - Download packages (apt/yum)
# - Reach external APIs
# - Perform DNS lookups
# In high-security environments, you'd restrict this too.

resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "egress_ipv6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# --- Ingress (inbound) rules ---

# SSH ACCESS (Port 22)
# SECURITY NOTE: We use var.allowed_ssh_cidr instead of hardcoding
# "0.0.0.0/0". In production, restrict this to your office IP,
# VPN range, or bastion host CIDR. Leaving SSH open to the entire
# internet is one of the most common security mistakes in cloud
# infrastructure.
resource "openstack_networking_secgroup_rule_v2" "ingress_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.allowed_ssh_cidr # <-- RESTRICTED, not 0.0.0.0/0
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# HTTP ACCESS (Port 80)
# This is intentionally open to the world (0.0.0.0/0) because
# this is a PUBLIC web server — anyone should be able to view it.
resource "openstack_networking_secgroup_rule_v2" "ingress_http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# ============================================================
# FLOATING IP
# ============================================================
# WHAT IS A FLOATING IP?
# In OpenStack, instances on a "private" network get a private
# IP (like 192.168.x.x) that's not reachable from the internet.
# A floating IP is a public IP address that you "attach" to an
# instance so it becomes externally accessible — similar to an
# Elastic IP in AWS.
# ============================================================

resource "openstack_networking_floatingip_v2" "web_fip" {
  pool = var.floating_ip_pool

  tags = merge(var.tags, {
    Name        = "${var.instance_name}-fip"
    environment = var.environment
  })
}

# ============================================================
# COMPUTE INSTANCE (Virtual Machine)
# ============================================================
# This is the actual server that will run nginx. Terraform
# creates it by calling the OpenStack Nova API.
#
# IMPORTANT CONCEPT — IMMUTABLE vs MUTABLE INFRASTRUCTURE:
# Terraform provisions the VM (immutable step — create/destroy).
# Ansible then configures it (mutable step — install software,
# copy files). This separation of concerns is a common pattern.
# ============================================================

resource "openstack_compute_instance_v2" "web_server" {
  name              = var.instance_name
  image_name        = var.image_name
  flavor_name       = var.flavor_name
  key_pair          = var.ssh_key_name
  availability_zone = var.availability_zone

  # Attach the security group we created above.
  # We use .name (not .id) because the OpenStack compute API
  # expects the security group name for this particular resource.
  security_groups = [
    openstack_networking_secgroup_v2.web_sg.name
  ]

  network {
    name = var.network_name
  }

  # METADATA: OpenStack's equivalent of tags for compute instances.
  # These key-value pairs are stored with the instance and can be
  # queried via the API or from inside the instance via the
  # metadata service (http://169.254.169.254).
  metadata = merge(var.tags, {
    Name        = var.instance_name
    environment = var.environment
    role        = "web-server"
  })

  # LIFECYCLE: Terraform meta-argument that controls behavior.
  # create_before_destroy ensures that if this instance needs to
  # be replaced (e.g., you change the image), Terraform creates
  # the new one BEFORE destroying the old one, reducing downtime.
  lifecycle {
    create_before_destroy = true
  }
}

# ============================================================
# ASSOCIATE FLOATING IP WITH INSTANCE
# ============================================================
# This is a separate resource because in OpenStack, a floating
# IP and an instance are independent objects that get linked.
# This separation lets you, for example, move a floating IP
# from one instance to another without deallocating it.
# ============================================================

resource "openstack_compute_floatingip_associate_v2" "web_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.web_fip.address
  instance_id = openstack_compute_instance_v2.web_server.id
}

# ============================================================
# GENERATE ANSIBLE INVENTORY
# ============================================================
# WHY AUTO-GENERATE?
# Terraform knows the IP address of the newly created server.
# By generating the Ansible inventory file automatically, we
# create a seamless handoff between Terraform (infrastructure)
# and Ansible (configuration). No manual copy-pasting of IPs!
#
# The templatefile() function reads a template and substitutes
# variables, similar to Jinja2 templates in Python.
# ============================================================

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/../ansible/inventory.tpl", {
    server_ip        = openstack_networking_floatingip_v2.web_fip.address
    ssh_user         = var.ssh_user
    private_key_path = var.private_key_path
  })
  filename = "${path.module}/../ansible/inventory.ini"

  # File permissions: readable/writable by owner only (600).
  # This is important because the file contains SSH connection
  # details that shouldn't be world-readable.
  file_permission = "0600"

  # depends_on tells Terraform the order of operations:
  # "Don't create the inventory until the floating IP is associated."
  # Without this, the inventory could be generated before the IP
  # is actually usable.
  depends_on = [openstack_compute_floatingip_associate_v2.web_fip_assoc]
}
