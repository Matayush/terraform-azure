variable "host_os" {
  type = string
  #default     = "linux"
  description = "The operating system of the host machine. Default is 'windows', but can be changed to other values such as 'linux' or 'macos' based on the environment."
}
variable "subscription_id" {
  type        = string
  description = "The Azure Subscription ID where resources will be created."
}

variable "ssh_public_key" {
  description = "The public SSH key for the VM"
  type        = string
}

variable "ssh_private_key" {
  description = "The private SSH key for the VM"
  type        = string
}
