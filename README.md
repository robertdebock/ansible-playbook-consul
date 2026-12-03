# Ansible playbook for Consul

## Setup

Download the Ansible roles and collections:

```shell
ansible-galaxy install -r roles/requirements.yml
```

The state of the used roles:

|Role name|GitHub Action|GitLab CI|Version|
|---------|-------------|---------|-------|
|[bootstrap](https://galaxy.ansible.com/robertdebock/bootstrap)|[![github](https://github.com/robertdebock/ansible-role-bootstrap/workflows/Ansible%20Molecule/badge.svg)](https://github.com/robertdebock/ansible-role-bootstrap/actions)|[![gitlab](https://gitlab.com/robertdebock/ansible-role-bootstrap/badges/master/pipeline.svg)](https://gitlab.com/robertdebock/ansible-role-bootstrap)|[![version](https://img.shields.io/github/commits-since/robertdebock/ansible-role-bootstrap/latest.svg)](https://github.com/robertdebock/ansible-role-bootstrap/releases)|
|[update](https://galaxy.ansible.com/robertdebock/update)|[![github](https://github.com/robertdebock/ansible-role-update/workflows/Ansible%20Molecule/badge.svg)](https://github.com/robertdebock/ansible-role-update/actions)|[![gitlab](https://gitlab.com/robertdebock/ansible-role-update/badges/master/pipeline.svg)](https://gitlab.com/robertdebock/ansible-role-update)|[![version](https://img.shields.io/github/commits-since/robertdebock/ansible-role-update/latest.svg)](https://github.com/robertdebock/ansible-role-update/releases)|
|[core_dependencies](https://galaxy.ansible.com/robertdebock/core_dependencies)|[![github](https://github.com/robertdebock/ansible-role-core_dependencies/workflows/Ansible%20Molecule/badge.svg)](https://github.com/robertdebock/ansible-role-core_dependencies/actions)|[![gitlab](https://gitlab.com/robertdebock/ansible-role-core_dependencies/badges/master/pipeline.svg)](https://gitlab.com/robertdebock/ansible-role-core_dependencies)|[![version](https://img.shields.io/github/commits-since/robertdebock/ansible-role-core_dependencies/latest.svg)](https://github.com/robertdebock/ansible-role-core_dependencies/releases)|
|[hashicorp](https://galaxy.ansible.com/robertdebock/hashicorp)|[![github](https://github.com/robertdebock/ansible-role-hashicorp/workflows/Ansible%20Molecule/badge.svg)](https://github.com/robertdebock/ansible-role-hashicorp/actions)|[![gitlab](https://gitlab.com/robertdebock/ansible-role-hashicorp/badges/master/pipeline.svg)](https://gitlab.com/robertdebock/ansible-role-hashicorp)|[![version](https://img.shields.io/github/commits-since/robertdebock/ansible-role-hashicorp/latest.svg)](https://github.com/robertdebock/ansible-role-hashicorp/releases)|
|[consul](https://galaxy.ansible.com/robertdebock/consul)|[![github](https://github.com/robertdebock/ansible-role-consul/workflows/Ansible%20Molecule/badge.svg)](https://github.com/robertdebock/ansible-role-consul/actions)|[![gitlab](https://gitlab.com/robertdebock/ansible-role-consul/badges/master/pipeline.svg)](https://gitlab.com/robertdebock/ansible-role-consul)|[![version](https://img.shields.io/github/commits-since/robertdebock/ansible-role-consul/latest.svg)](https://github.com/robertdebock/ansible-role-consul/releases)|


## Testing

The test machines run on [OrbStack](https://orbstack.dev) (macOS), created with
the [robertdebock/orbstack](https://registry.terraform.io/providers/robertdebock/orbstack/latest)
Terraform provider: three Consul servers (`pb-consul-server-01..03`) and three
clients (`pb-consul-client-01..03`) on Fedora 44. `orbstack/` writes `inventory.yml`.

```shell
terraform -chdir=orbstack init
terraform -chdir=orbstack apply
ansible-playbook playbook.yml
ansible-playbook verify.yml
terraform -chdir=orbstack destroy
```

`verify.yml` checks that all six nodes are alive members, that the three servers
are raft voters with one leader, and that every node can write and read a key.

The UI is enabled on the servers: `http://<server ip>:8500/ui`
(`terraform -chdir=orbstack output ip_addresses`).
