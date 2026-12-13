output "master_public_ip" {
  description = "IP público do nó Master"
  value       = aws_instance.k8s_master.public_ip
}

output "workers_public_ips" {
  description = "IPs públicos dos nós Workers"
  value       = aws_instance.k8s_workers[*].public_ip
}
