variable "aws_region" {
  description = "AWS region of the state bucket"
  type        = string
  default     = "eu-central-1"
}

variable "alert_email" {
  description = "Address the budget mails"
  type        = string
  sensitive   = true
}
