output "controls_on" {
  description = "Fixes currently switched on."
  value       = [for name, enabled in var.controls : name if enabled]
}
