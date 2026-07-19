# SCOPE.md — terraform-aci-vsan-pool

## Design intent

This module manages a single Cisco ACI **VSAN pool** (`aci_vsan_pool`, class `fvnsVsanInstP`, DN
`uni/infra/vsanns-[{name}]-{alloc_mode}`) as one coherent, secure-by-default unit. A VSAN pool is a
fabric-scoped access-policy object — a named allocation space for Fibre Channel VSAN encapsulation that
Fibre Channel / FCoE domains draw from when FC interfaces are deployed to leaf ports. It sits directly under
`uni/infra` and takes no parent DN. Domains that consume this pool for VSAN encapsulation are owned by their
own modules and reference this pool by DN.

## In scope

- `aci_vsan_pool.this` — the VSAN pool (single keystone): `name`, `alloc_mode`, and the metadata tail
  (`annotation`, `name_alias`, `description`).

## Out of scope / consumed by DN

- Fibre Channel / FCoE domains that draw encapsulation from this pool (e.g. `terraform-aci-fc-domain`) are
  owned by their own modules and consume this pool's `id` (DN) as their VSAN-pool relation.
- The fabric access-policy tree above `uni/infra` (attachable access entity profiles, interface/switch
  profiles) is owned by its own modules; this module does not reach upward into it.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `vsan_pool` | `object({ name, alloc_mode, annotation, name_alias, description })` | caller |

The VSAN pool is a fabric/access-policy-scoped object — it takes **no** parent DN, and it never takes
credentials or the APIC URL (those are provider/caller configuration).

## 🔑 Required APIC Roles & Privileges

- Role `access-admin` (or a custom role with **fabric access-policy** write privilege) scoped to the `all`
  (or infra-scoped) security domain, to create/modify the VSAN pool. Access-policy objects under `uni/infra`
  are fabric-wide, not tenant-scoped, so this is typically an infrastructure-team role rather than a
  tenant-admin one.
- **Read** on any Fibre Channel / FCoE domain that will reference this pool.

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the
  provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the
  provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required — the pool is created directly under the fabric's `uni/infra` container.
- Sufficient unused VSAN IDs in the fabric's namespace before binding this pool to an FC domain — the APIC,
  not this module, arbitrates encapsulation conflicts.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | VSAN pool DN (`uni/infra/vsanns-[{name}]-{alloc_mode}`) | Fibre Channel / FCoE domain modules — any module that binds a domain to VSAN encapsulation |
| `name` | VSAN pool name | composition / audit |
| `alloc_mode` | VSAN pool allocation mode (dynamic/static) | composition / audit |

## Provider gotchas

- Both `name` and `alloc_mode` are immutable (force-new) — each is encoded in the pool's DN
  (`uni/infra/vsanns-[{name}]-{alloc_mode}`), so changing either replaces the pool.
- `aci_vsan_pool` is a classic (SDKv2) resource in this provider line — `alloc_mode` surfaces as a flat
  string argument validated by the provider itself (`expected alloc_mode to be one of ["dynamic" "static"],
  got ...`), confirmed live against the provider's own validator. The resource exposes no `annotations` /
  `tags` lists and no `relation_to_*` attributes — only the singular `annotation` field.
- The resource carries no `parent_dn` (or any other parent-reference) attribute at all — it is created
  directly under `uni/infra`, so there is no deprecated attribute to avoid here.
- The live schema exposes no child range/block resource alongside `aci_vsan_pool` in this provider line;
  VSAN encapsulation blocks (if the fabric needs them) are managed by whatever child resource the live
  provider schema exposes for that purpose, outside this module's scope.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is `aci_vsan_pool.this` and
  the pool `id` (its DN) is emitted first for cross-module wiring.
- Per this suite's scope convention, the VSAN pool takes no parent DN — it is a fabric/access-policy object
  directly under `uni/infra`, not a tenant-scoped child.
- Per this suite's secure-by-default convention, the minimal call (`name` + `alloc_mode`) preserves the
  `orchestrator:terraform` annotation — nothing permissive by omission.
- Per this suite's type-is-the-contract convention, `alloc_mode` is validated against its live-schema enum
  set at plan time, and `name` is length/character validated.
- Per this suite's identity convention, the pool `id` (its DN) is emitted first, followed by `name` and
  `alloc_mode`, for downstream wiring.
