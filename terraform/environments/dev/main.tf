module "master" {
    source = "../../modules/vm"

    name = "master"
    cpus = 2
    memory = "2G"
    disk = "15G"
    ssh_public_key = file("~/.ssh/id_multipass.pub")
}

module "node1" {
    source = "../../modules/vm"

    name = "node1"
    cpus = 1
    memory = "2G"
    disk = "15G"
    depends_on = [ module.master ]
    ssh_public_key = file("~/.ssh/id_multipass.pub")
}

module "node2" {
    source = "../../modules/vm"

    name = "node2"
    cpus = 1
    memory = "2G"
    disk = "15G"
    depends_on = [ module.node1 ]
    ssh_public_key = file("~/.ssh/id_multipass.pub")
}