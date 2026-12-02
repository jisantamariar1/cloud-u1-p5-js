output "ids_instancias" {
  description = "IDs de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].id
}

output "cantidad_instancias" {
  description = "Cantidad de instancias creadas"
  value       = length(aws_instance.mi_instancia_efs)
}

output "ip_publica_instancias" {
  description = "IPs públicas de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].public_ip
}

output "zonas_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias creadas"
  value       = aws_instance.mi_instancia_efs[*].availability_zone
}

output "efs_id" {
  description = "ID del sistema de archivos EFS"
  value       = aws_efs_file_system.mi_efs.id
}

output "efs_dns_name" {
  description = "Nombre DNS para montar el EFS"
  value       = aws_efs_file_system.mi_efs.dns_name
}