output "jenkins_public_ip" {
  value = aws_instance.jenkins.public_ip
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "ecr_urls" {
  value = { for k, r in aws_ecr_repository.app : k => r.repository_url }
}
