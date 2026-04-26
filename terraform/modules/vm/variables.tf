variable "name" {
    type = string
}

variable "cpus" {
    type = number
    default = 1
}

variable "memory" {
    type = string
    default = "1G"
}

variable "disk" {
    type = string
    default = "5G"
}

variable "ssh_public_key" {
  type = string
}

variable "username" {
    type = string
    default = "ubuntu"
}