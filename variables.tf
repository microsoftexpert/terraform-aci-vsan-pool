variable "vsan_pool" {
  description = <<-EOT
    The ACI VSAN pool to manage (resource aci_vsan_pool, class fvnsVsanInstP,
    DN uni/infra/vsanns-[{name}]-{alloc_mode}).

    A VSAN pool is a fabric-scoped access-policy object — a named allocation
    space for Fibre Channel VSAN encapsulation that Fibre Channel / FCoE
    domains draw from when FC interfaces are deployed. It sits directly
    under uni/infra and takes no parent DN. The minimal call (`name` +
    `alloc_mode`) produces the safe object: the Terraform orchestrator
    annotation is preserved so the pool is identifiable in APIC.

    object({
      name        = string                                     # REQUIRED, immutable (force-new; part of the DN). 1-64 chars.
      alloc_mode  = string                                      # REQUIRED, immutable (force-new; part of the DN). One of: dynamic, static.
      annotation  = optional(string, "orchestrator:terraform")  # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias  = optional(string, null)                      # Display alias shown in the APIC GUI.
      description = optional(string, null)                      # Free-form description.
    })
  EOT

  type = object({
    name        = string
    alloc_mode  = string
    annotation  = optional(string, "orchestrator:terraform")
    name_alias  = optional(string, null)
    description = optional(string, null)
  })

  validation {
    condition     = length(var.vsan_pool.name) >= 1 && length(var.vsan_pool.name) <= 64
    error_message = "vsan_pool.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.vsan_pool.name))
    error_message = "vsan_pool.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = contains(["dynamic", "static"], var.vsan_pool.alloc_mode)
    error_message = "vsan_pool.alloc_mode must be one of: dynamic, static."
  }
}
