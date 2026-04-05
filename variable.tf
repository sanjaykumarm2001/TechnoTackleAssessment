variable "ami" {
  type = string
  description = "ami for ec2 instance"
}
variable "key_name"{}
variable "db_user" {
  type = string
  description = "db username"
}
variable "db_password" {
  type = string
  sensitive = "true"
}
variable "instance_type" {
  type = string
  description = "instance type for ec2"
}
variable "instance_class"{
  type = string
  description = "database instance class"
}
variable "db_name"{
  type = string
  description = "db name"
}
variable "region"{
  type = string
  description = "region of aws"
}