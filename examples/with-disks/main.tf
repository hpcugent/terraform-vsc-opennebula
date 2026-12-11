# Router definition
module "router" {
  source  = "hpcugent/opennebula/vsc//modules/router"
  version = "1.0.1"
  # VM Which we can ssh to by default
  access_vm = module.ExampleWithDisks.router_access
}
module "ExampleWithDisks" {
  source        = "hpcugent/opennebula/vsc"
  version       = "1.0.1"
  vm_name       = "ExampleWithDisks"
  image_name    = "Rocky Linux 9"
  cpu           = 4
  memory        = 8 #Gib
  rootdisk_size = 30
  disks = {
    "DataDisk" = {
      size = 30
    }
    "ImageDisk" = {
      image_id = 10
    }
  }
}
output "services" {
  value = module.router.services_list # Output the port-forwardings of the router
}
