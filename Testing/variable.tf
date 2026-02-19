variable "access_key" {
    description = "access key for Terraform IAM account"
    type = string 
    sensitive = true
}

variable "secret_key" {
    description = "secret key for Terraform IAM account"
    type = string 
    sensitive = true
}