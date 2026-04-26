output "vm_ip" {
    description = "ipv4 address of the instance"
    value = multipass_instance.vm.ipv4
}

output "name" {
    description = "name of the instance created"
    value = multipass_instance.vm.name
}