variable "aws_profile" {
  type    = string
  default = "scoutflo-sre-admin"
}

variable "region" {
  type    = string
  default = "ap-south-2"
}

variable "account_id" {
  type    = string
  default = "676897631997"
}

variable "s07_seed_volume" {
  type    = bool
  default = false
}
