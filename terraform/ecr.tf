resource "aws_ecr_repository" "app" {
  for_each     = toset(var.services)
  name         = "${var.staff_code}/${each.value}"
  force_delete = true # lets "terraform destroy" remove repos that contain images
}
