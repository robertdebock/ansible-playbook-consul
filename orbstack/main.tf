# Test machines for this playbook on OrbStack (macOS).
# Used by the test harness: terraform apply writes ../inventory.yml.

terraform {
  required_version = ">= 1.6"
  required_providers {
    orbstack = {
      source  = "robertdebock/orbstack"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "image" {
  description = "OrbStack image for all nodes. HashiCorp publishes no packages for the newest Fedora yet."
  type        = string
  default     = "fedora:44"
}

variable "arch" {
  description = "Machine architecture, arm64 or amd64 (Rosetta)."
  type        = string
  default     = "arm64"
}

variable "servers" {
  description = "Number of Consul servers."
  type        = number
  default     = 3
}

variable "clients" {
  description = "Number of Consul clients."
  type        = number
  default     = 3
}

locals {
  prefix = "pb-consul-"
  nodes = merge(
    { for i in range(var.servers) : format("server-%02d", i + 1) => { groups = ["consulservers"] } },
    { for i in range(var.clients) : format("client-%02d", i + 1) => { groups = ["consulclients"] } },
  )
  groups = distinct(flatten([for n in values(local.nodes) : n.groups]))
}

resource "orbstack_machine" "node" {
  for_each   = local.nodes
  name       = "${local.prefix}${each.key}"
  image      = var.image
  arch       = var.arch
  username   = "ansible"
  memory_mib = 1024
  cloud_init = <<-EOT
    #cloud-config
    packages:
      - python3
  EOT
}

resource "local_file" "inventory" {
  filename        = "${path.module}/../inventory.yml"
  file_permission = "0644"
  content = yamlencode({
    all = {
      vars = {
        ansible_ssh_private_key_file = values(orbstack_machine.node)[0].ssh_private_key_file
        ansible_ssh_common_args      = "-F ${values(orbstack_machine.node)[0].ssh_config_file}"
      }
      hosts = {
        for k, m in orbstack_machine.node : k => {
          ansible_host = m.ssh_host
          ansible_user = m.ssh_user
        }
      }
      children = {
        for g in local.groups : g => {
          hosts = { for k, n in local.nodes : k => {} if contains(n.groups, g) }
        }
      }
    }
  })
}

output "ip_addresses" {
  description = "IPv4 address per node."
  value       = { for k, m in orbstack_machine.node : k => m.ip_address }
}
