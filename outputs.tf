output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the VSAN pool — uni/infra/vsanns-[{name}]-{alloc_mode}.
    This is the primary cross-module reference: pass it as the VSAN-pool
    relation to Fibre Channel / FCoE domain modules that draw encapsulation
    from this pool.
  EOT
  value       = aci_vsan_pool.this.id
}

output "name" {
  description = "The VSAN pool name (fvnsVsanInstP.name)."
  value       = aci_vsan_pool.this.name
}

output "alloc_mode" {
  description = "The VSAN pool allocation mode (fvnsVsanInstP.allocMode) — dynamic or static."
  value       = aci_vsan_pool.this.alloc_mode
}
