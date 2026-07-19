# 💙 Cisco ACI **VSAN Pool** Terraform Module

> Manage a Cisco ACI **VSAN pool** (class `fvnsVsanInstP`, DN `uni/infra/vsanns-[{name}]-{alloc_mode}`) as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI VSAN pool and its metadata tail as one coherent, secure-by-default unit:

- 🎛️ **The VSAN pool** (`aci_vsan_pool.this`) — a named, fabric-scoped allocation space for Fibre Channel VSAN encapsulation, addressed by the Distinguished Name `uni/infra/vsanns-[{name}]-{alloc_mode}` directly under `uni/infra`.
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed objects are identifiable in APIC), `name_alias`, and `description`.
- 🔑 **Scope, not credentials** — the VSAN pool is a fabric/access-policy object with no parent DN; authentication and the APIC URL are the caller's provider concern and are never module variables.

> 💡 **Why it matters:** the VSAN pool is the Fibre Channel encapsulation namespace that FC and FCoE domains draw from when FC interfaces are deployed on leaf ports. A deliberately scoped pool — `static` for predictable physical wiring, `dynamic` for APIC-assigned VSAN IDs — keeps storage-network encapsulation allocation intentional rather than incidental.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  vp["terraform-aci-vsan-pool (this module)"]:::this
  fvns["aci_vsan_pool - class fvnsVsanInstP - DN uni/infra/vsanns-[{name}]-{alloc_mode}"]:::keystone
  fcd["terraform-aci-fc-domain"]:::sib
  aaep["terraform-aci-attachable-access-entity-profile"]:::sib

  apic -->|"provider configured by caller"| vp
  vp -->|"manages"| fvns
  vp -->|"vsan_pool_dn (VSAN-pool relation)"| fcd
  fcd -->|"fc_domain_dn"| aaep

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The VSAN pool is a fabric/access-policy root object. It takes no parent DN and emits an `id` (its DN,
`uni/infra/vsanns-[{name}]-{alloc_mode}`) that Fibre Channel / FCoE domain modules consume as their
VSAN-pool relation when they need encapsulation to hand out to FC interfaces.

## 🧬 What this module builds

```mermaid
graph TD
  n["vsan_pool.name + alloc_mode (required, immutable)"]:::in
  meta["annotation / name_alias / description"]:::in
  this["aci_vsan_pool.this (keystone, fvnsVsanInstP)"]:::this
  oid["output: id (DN uni/infra/vsanns-[{name}]-{alloc_mode})"]:::out
  onm["output: name / alloc_mode"]:::out

  n --> this
  meta --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_vsan_pool` | `this` | 1 (keystone) | The VSAN pool / Fibre Channel encapsulation namespace (`fvnsVsanInstP`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the VSAN pool is a fabric/access-policy object directly under `uni/infra` (no parent DN). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **Both `vsan_pool.name` and `vsan_pool.alloc_mode` are immutable.** Each is encoded in the pool's DN (`uni/infra/vsanns-[{name}]-{alloc_mode}`) — changing either forces replacement of the pool.
- ℹ️ **`aci_vsan_pool` is a classic (SDKv2) resource** in this provider line. `alloc_mode` is a flat string argument validated by the provider's own validator (`expected alloc_mode to be one of ["dynamic" "static"], got ...`) — there are no typed `relation_to_*` attributes and no `annotations`/`tags` lists, only the singular `annotation` field.
- ⚠️ **No `parent_dn` attribute exists on this resource at all.** The VSAN pool is created directly under `uni/infra`; there is no deprecated parent-reference attribute to avoid here, and no parent DN variable is exposed by this module.
- ℹ️ **`id` is the DN** (`uni/infra/vsanns-[{name}]-{alloc_mode}`), computed by APIC at create. It is the value downstream Fibre Channel / FCoE domain modules consume as their VSAN-pool relation.

## 🔑 Required APIC Roles & Privileges

- **Create / delete a VSAN pool:** the `access-admin` role (or a custom role with **fabric access-policy** write privilege), scoped to the security domain governing fabric access policies — typically infrastructure-wide (`all`) rather than a single tenant, since `uni/infra` objects are shared across tenants.
- **Referenced by domains:** any Fibre Channel or FCoE domain that binds to this pool needs **read** on the pool.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required — the pool is created directly under the fabric's `uni/infra` container, so there is no tenant, application profile, or other parent to stand up first.
- Sufficient unused VSAN IDs in the fabric's encapsulation namespace before binding this pool to an FC/FCoE domain — the APIC arbitrates encapsulation conflicts, not this module.

## 📁 Module Structure

```
terraform-aci-vsan-pool/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # vsan_pool object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_vsan_pool.this (keystone)
├── outputs.tf       # id (the DN) first, then name / alloc_mode
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name       = "fc-vsans"
    alloc_mode = "static"
  }
}

output "vsan_pool_dn" {
  value = module.vsan_pool.id # pass this as the VSAN-pool relation to FC/FCoE domain modules
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `vsan_pool` | `object({...})` | caller (pool name + allocation mode + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | VSAN pool DN (`uni/infra/vsanns-[{name}]-{alloc_mode}`) — primary reference | Fibre Channel / FCoE domain modules — any module binding a domain to VSAN encapsulation |
| `name` | VSAN pool name | composition / audit |
| `alloc_mode` | VSAN pool allocation mode (dynamic/static) | composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a static VSAN pool with secure defaults</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name       = "fc-vsans"
    alloc_mode = "static"
  }
}
```

> 💡 The minimal call creates only the pool. `annotation` is preserved as `orchestrator:terraform`, so the object is identifiable as Terraform-managed in APIC.
</details>

<details><summary><strong>2 · A dynamic pool for APIC-assigned VSAN IDs</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name       = "fc-dynamic-vsans"
    alloc_mode = "dynamic"
  }
}
```

> ℹ️ `dynamic` lets the APIC assign VSAN IDs from the pool automatically, rather than requiring the operator to specify them explicitly.
</details>

<details><summary><strong>3 · Description and GUI alias</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name        = "fc-vsans"
    alloc_mode  = "static"
    name_alias  = "FC-Storage-VSANs"
    description = "Static VSAN pool for Fibre Channel storage access"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` (with `alloc_mode`) remains the immutable identity encoded in the DN.
</details>

<details><summary><strong>4 · A custom annotation marker</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name       = "fc-vsans"
    alloc_mode = "static"
    annotation = "orchestrator:terraform:storage-team"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that marker.
</details>

<details><summary><strong>5 · A pool dedicated to a single fabric pod's FC uplinks</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name        = "pod1-fc-vsans"
    alloc_mode  = "static"
    description = "VSAN pool reserved for Pod 1 Fibre Channel uplinks"
  }
}
```

> 💡 Naming pools by pod or fault domain keeps VSAN encapsulation allocation legible as the fabric grows.
</details>

<details><summary><strong>6 · A pool for a lab/non-production FC domain</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name        = "lab-fc-vsans"
    alloc_mode  = "dynamic"
    name_alias  = "Lab-FC"
    description = "Non-production VSAN pool for lab Fibre Channel testing"
  }
}
```

</details>

<details><summary><strong>7 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy
# management only — not a fabric-wide admin.
provider "aci" {
  # username    = "svc-access-admin"    # an access-admin role, write-scoped
  #                                      # to fabric access policies
  # private_key = var.apic_private_key  # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "vsan_pool" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  vsan_pool = { name = "fc-vsans", alloc_mode = "static" }
}
```

> 🔒 VSAN pools are fabric-wide access-policy objects; scope the operating login to `access-admin` rather than a tenant-admin or full fabric admin. Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>8 · Many pools from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  vsan_pools = {
    "fc-vsans"        = { name = "fc-vsans", alloc_mode = "static" }
    "fc-dynamic-vsans" = { name = "fc-dynamic-vsans", alloc_mode = "dynamic" }
    "lab-fc-vsans"     = { name = "lab-fc-vsans", alloc_mode = "dynamic" }
  }
}

module "vsan_pools" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  for_each = local.vsan_pools

  vsan_pool = each.value
}

output "vsan_pool_dns" {
  value = { for k, m in module.vsan_pools : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a fleet of pools — one per fault domain or environment — from a single, auditable map.
</details>

<details><summary><strong>9 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "vsan_pool" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  vsan_pool = { name = "fc-vsans", alloc_mode = "static" }
}

output "vsan_pool_dn"         { value = module.vsan_pool.id }         # uni/infra/vsanns-[fc-vsans]-static
output "vsan_pool_alloc_mode" { value = module.vsan_pool.alloc_mode }
```

</details>

<details><summary><strong>10 · Wiring the pool DN into a Fibre Channel domain</strong></summary>

```hcl
module "vsan_pool" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  vsan_pool = { name = "fc-vsans", alloc_mode = "static" }
}

module "fc_domain" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-fc-domain.git?ref=v1.0.0"
  fc_domain = {
    name = "fc-dom-1"
    relation_to_vsan_pool = {
      vsan_pool_name = module.vsan_pool.name
    }
  }
}
```

> ℹ️ The FC domain binds to the pool by name within the pool's DN; the exact relation shape is confirmed against the FC-domain module's own schema.
</details>

<details><summary><strong>11 · Rotating an over-provisioned pool (documentation variant)</strong></summary>

```hcl
# Standing up a replacement pool alongside the existing one, rather than
# changing alloc_mode in place (which would force-replace the original pool
# and every domain relation pointing at it).
module "vsan_pool_v2" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  vsan_pool = { name = "fc-vsans-v2", alloc_mode = "dynamic" }
}
```

> ⚠️ `alloc_mode` is encoded in the DN and is immutable. To move from `static` to `dynamic` (or vice versa) without an unplanned destroy/recreate of every dependent domain, create a new pool under a new name and re-point consumers deliberately.
</details>

<details><summary><strong>12 · A pool paired with description-based change tracking</strong></summary>

```hcl
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name        = "fc-vsans"
    alloc_mode  = "static"
    description = "Managed by network-platform team; ticket NET-4821; reviewed 2026-07"
  }
}
```

> ℹ️ `description` carries no security posture — use it as free-form change-tracking context reviewed alongside the Terraform diff.
</details>

<details><summary><strong>13 · Environment-scoped naming convention</strong></summary>

```hcl
module "vsan_pool_prod" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  vsan_pool = { name = "prod-fc-vsans", alloc_mode = "static" }
}

module "vsan_pool_nonprod" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"
  vsan_pool = { name = "nonprod-fc-vsans", alloc_mode = "dynamic" }
}
```

> 💡 Separate pools per environment prevent a nonprod encapsulation change from ever touching a production FC domain's VSAN namespace.
</details>

<details><summary><strong>14 · 🏗️ End-to-end composition — VSAN pool → Fibre Channel domain → attachable access entity profile</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The keystone VSAN pool — the Fibre Channel encapsulation namespace.
module "vsan_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-vsan-pool.git?ref=v1.0.0"

  vsan_pool = {
    name        = "fc-vsans"
    alloc_mode  = "static"
    description = "Static VSAN pool for Fibre Channel storage access"
  }
}

# 2) A Fibre Channel domain bound to the pool.
module "fc_domain" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fc-domain.git?ref=v1.0.0"

  fc_domain = {
    name = "fc-dom-1"
    relation_to_vsan_pool = {
      vsan_pool_name = module.vsan_pool.name
    }
  }
}

# 3) An attachable access entity profile bound to the FC domain.
module "aaep" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-attachable-access-entity-profile.git?ref=v1.0.0"

  attachable_access_entity_profile = {
    name = "aaep-fc"
    relation_to_fc_domains = [
      { fc_domain_name = module.fc_domain.name }
    ]
  }
}

output "vsan_pool_dn" { value = module.vsan_pool.id }
```

> 🏗️ One VSAN pool in; a fully-wired Fibre Channel access-policy chain out. The pool's encapsulation namespace flows into the FC domain, and the FC domain into the AAEP that ultimately binds to interface policy groups.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `vsan_pool` | `object({...})` | ✅ | — | The VSAN pool: `name` + `alloc_mode` (both required, immutable) plus the metadata tail. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "vsan_pool" {
  type = object({
    name        = string                                     # REQUIRED, immutable (force-new; part of the DN), 1-64 chars
    alloc_mode  = string                                      # REQUIRED, immutable (force-new; part of the DN). dynamic | static
    annotation  = optional(string, "orchestrator:terraform")  # ACI annotation marker (kept identifiable)
    name_alias  = optional(string, null)                      # GUI display alias
    description = optional(string, null)                      # free-form description
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$; alloc_mode in [dynamic, static]
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | VSAN pool Distinguished Name (`uni/infra/vsanns-[{name}]-{alloc_mode}`) | Primary cross-module reference — pass as the VSAN-pool relation to FC/FCoE domain modules. |
| `name` | VSAN pool name | For composition / audit. |
| `alloc_mode` | VSAN pool allocation mode (dynamic/static) | For composition / audit. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_vsan_pool.this` is the single resource. Objects that consume this pool (Fibre Channel / FCoE domains) are owned by their own modules and reference it by DN — keeping this module small and composable.
- **No parent DN.** The VSAN pool sits directly under `uni/infra` — there is no `tenant_dn` (or any other parent) input, and the keystone's `id` is the pool's own root-level DN.
- **Classic (SDKv2) shape.** `aci_vsan_pool` exposes no typed `relation_to_*` attributes and no `annotations`/`tags` lists; it carries only the singular `annotation` field. There is no migrated-vs-classic ambiguity to reconcile here.
- **Doubly-immutable identity.** `vsan_pool.name` and `vsan_pool.alloc_mode` are both force-new because both are encoded in the DN. The module's `validation` blocks reject bad names/modes at plan time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation — nothing beyond the pool itself is ever created by this module.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `vsan_pool.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `vsan_pool.alloc_mode` | No default — the caller must choose `dynamic` or `static` deliberately | n/a — this is a required, security-relevant choice with no safe implicit default. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the VSAN pool carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `vsan_pool` object type, runs every `name`/`alloc_mode` validation, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): APIC-side VSAN-encapsulation-conflict detection between pools, name-collision checks, and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
id         = "uni/infra/vsanns-[fc-vsans]-static"
name       = "fc-vsans"
alloc_mode = "static"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `vsan_pool.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `vsan_pool.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `vsan_pool.alloc_mode must be one of: dynamic, static` | Typo or unsupported allocation mode | Use exactly `dynamic` or `static`. |
| Changing `alloc_mode` wants to destroy/recreate the pool | `alloc_mode` is encoded in the DN and is immutable | Treat a mode change as a migration; stand up a new pool and re-point consumers rather than changing it in place. |
| Apply reports a VSAN encapsulation conflict | Two pools' VSAN allocations overlap and both are consumed by the same domain | Adjust the pools' allocations so they do not overlap, or scope pools to non-overlapping domains. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_vsan_pool`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/vsan_pool)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `fvnsVsanInstP` (VSAN pool).
- Sibling modules: `terraform-aci-fc-domain`, `terraform-aci-attachable-access-entity-profile`, `terraform-aci-vlan-pool`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
