# Instructions

## Required GitLab CI variables

Store these in GitLab → Settings → CI/CD → Variables.

Mark sensitive values as masked and protected where appropriate.

```
OPENSTACK_AUTH_URL
OPENSTACK_REGION
OPENSTACK_USER_NAME
OPENSTACK_PASSWORD
OPENSTACK_TENANT_NAME
OPENSTACK_DOMAIN_NAME

OPENSTACK_EXTERNAL_NETWORK_ID
OPENSTACK_INTERNAL_NETWORK_ID
OPENSTACK_INTERNAL_SUBNET_CIDR

OPENSTACK_IMAGE_NAME
OPENSTACK_FLAVOR_NAME
OPENSTACK_KEY_PAIR_NAME

SSH_ALLOWED_CIDR
LB_HTTP_ALLOWED_CIDR

WEB_COUNT
NFS_VOLUME_SIZE_GB
INSTANCE_NAME_PREFIX

TF_STATE_ADDRESS
TF_STATE_LOCK_ADDRESS
TF_STATE_UNLOCK_ADDRESS
TF_STATE_USERNAME
TF_STATE_PASSWORD
```

Example GitLab-managed Terraform state values:

```
TF_STATE_ADDRESS=https://gitlab.example.com/api/v4/projects/<PROJECT_ID>/terraform/state/openstack-webapp
TF_STATE_LOCK_ADDRESS=https://gitlab.example.com/api/v4/projects/<PROJECT_ID>/terraform/state/openstack-webapp/lock
TF_STATE_UNLOCK_ADDRESS=https://gitlab.example.com/api/v4/projects/<PROJECT_ID>/terraform/state/openstack-webapp/lock
TF_STATE_USERNAME=gitlab-ci-token
TF_STATE_PASSWORD=$CI_JOB_TOKEN
```

Do not commit these values.

## Storage architecture explanation

The NFS storage layer uses an OpenStack block storage volume attached to a dedicated NFS server.

```
OpenStack Cinder Volume
        │
        ▼
NFS Server
        │ exports /srv/shared
        ▼
Web Server 1 mounts NFS share at /var/www/html
Web Server 2 mounts NFS share at /var/www/html
        │
        ▼
nginx serves the same shared content from both web servers
```

The persistent data lives on the attached OpenStack volume, not on the ephemeral root disk of the NFS instance. The NFS server mounts the volume at /srv/shared and exports it to the internal network. Both web servers mount that export at /var/www/html, so nginx on both servers serves the same content.

This design gives the application shared persistent storage while keeping the web servers stateless. If a web server is rebuilt, it can remount the NFS share and continue serving the same content.

## Load balancing behavior

The load balancer is a separate nginx instance listening on port 8082.

It forwards traffic to:

```
web-1:80
web-2:80
```

nginx uses round-robin balancing by default when multiple upstream servers are declared without additional weighting. External clients access:

```
http://<load_balancer_floating_ip>:8082
```

The web servers only allow HTTP from the internal subnet. External HTTP access is exposed only through the load balancer.

## CI/CD workflow explanation

The GitLab CI pipeline has two stages:

```
validate → apply
```

The validate stage runs:

```
terraform init
terraform validate
```

The apply stage runs:

```
terraform init
terraform apply -auto-approve
```

The apply job is restricted to the main branch and is marked as manual, which prevents every commit from automatically modifying infrastructure.

A typical workflow is:

```
Developer pushes Terraform changes
        │
        ▼
GitLab runs terraform init and validate
        │
        ▼
Reviewer approves merge to main
        │
        ▼
Operator manually triggers terraform apply
        │
        ▼
OpenStack infrastructure is provisioned or updated
```

## Terraform state management approach

Terraform state is stored remotely using the http backend.

The repository contains only this:

```
backend "http" {}
```

Actual backend details are injected at runtime using GitLab CI/CD variables:

```
terraform init \
  -backend-config="address=${TF_STATE_ADDRESS}" \
  -backend-config="lock_address=${TF_STATE_LOCK_ADDRESS}" \
  -backend-config="unlock_address=${TF_STATE_UNLOCK_ADDRESS}" \
  -backend-config="username=${TF_STATE_USERNAME}" \
  -backend-config="password=${TF_STATE_PASSWORD}"
```

This keeps state configuration flexible and avoids storing secrets or user-specific backend URLs in source control.

Remote state provides:

* Centralized Terraform state storage
* State locking
* Safer team collaboration
* No local .tfstate files committed to Git
* Better separation between code and sensitive infrastructure metadata

The .tfstate file may contain sensitive values, so it should always be treated as confidential and stored only in a secured backend.