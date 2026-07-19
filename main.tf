# ── Keystone: the VSAN pool ──────────────────────────────────────────────────
# The VSAN pool (fvnsVsanInstP) is a fabric-scoped access-policy object; its id
# is the Distinguished Name uni/infra/vsanns-[{name}]-{alloc_mode}. It sits
# directly under uni/infra and takes no parent DN. Both `name` and `alloc_mode`
# are immutable — either one is encoded in the DN, so changing either forces a
# new pool.
resource "aci_vsan_pool" "this" {
  name       = var.vsan_pool.name
  alloc_mode = var.vsan_pool.alloc_mode

  annotation  = var.vsan_pool.annotation
  name_alias  = var.vsan_pool.name_alias
  description = var.vsan_pool.description
}
