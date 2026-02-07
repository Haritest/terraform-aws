
variable "instance_type" { type = string }
variable "instance_count" { type = number }
variable "name_prefix" { type = string }
variable "environment" { type = string }
variable "common_tags" { type = map(string) }
variable "private_key_path" { type = string }
variable "depends_on_resource" { type = any }
