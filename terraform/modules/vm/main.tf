terraform {
  required_providers {
    multipass = {
        source = "larstobi/multipass"
        version = ">=1.4.2"
    }
  }
}

resource "local_file" "rendered_cloud_init" {
  content = templatefile("${path.module}/cloud-init.yaml", {
    # Ensure the SSH key is a single line
    ssh_key  = replace(trimspace(var.ssh_public_key), "\n", "")
    username = var.username
  })
  
  # Write the file to a standard directory in WSL (NOT /mnt/c/)
  filename = "${pathexpand("~")}/multipass-init-${var.name}.yaml"
  
  # Permissions are vital for Snaps
  file_permission = "0644"
}

resource "multipass_instance" "vm" {
    name = var.name
    image = "lts"
    cpus = var.cpus
    memory = var.memory
    disk = var.disk

 # The larstobi provider uses 'cloudinit_content'
    cloudinit_file = local_file.rendered_cloud_init.filename

    depends_on = [local_file.rendered_cloud_init]
}


