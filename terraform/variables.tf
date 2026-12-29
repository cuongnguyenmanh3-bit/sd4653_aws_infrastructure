variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "staff_code" {
  type        = string
  description = "Your staff code in lowercase"
}

variable "services" {
  type    = list(string)
  default = ["frontend", "backend"]
}

variable "jenkins_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}
