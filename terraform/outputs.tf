# Fulfills assignment: "Output the public IPs after applying"

output "controller_public_ip" {
  description = "Public IP address of the Controller instance"
  value       = aws_instance.controller.public_ip
}

output "swarm_manager_public_ip" {
  description = "Public IP address of the Swarm Manager instance"
  value       = aws_eip.manager_eip.public_ip
}

output "swarm_worker_a_public_ip" {
  description = "Public IP address of the Swarm Worker A instance"
  value       = aws_eip.worker_a_eip.public_ip
}

output "swarm_worker_b_public_ip" {
  description = "Public IP address of the Swarm Worker B instance"
  value       = aws_eip.worker_b_eip.public_ip
}

output "ssh_private_key_filename" {
  description = "Name of the saved private key file"
  value       = local_file.ssh_private_key_pem.filename
}