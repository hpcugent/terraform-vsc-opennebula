locals {
  # Actual size (MiB) of each attached extra disk, matched on image ID rather than list index
  actual_disk_sizes = {
    for name, d in var.disks : name => one([
      for vd in opennebula_virtual_machine.main.disk : vd.computed_size
      if tostring(vd.image_id) == tostring(module.disks[name].disk_id)
    ])
  }

  wrong_disk_sizes = concat(
    # Root disk
    opennebula_virtual_machine.main.disk[0].computed_size == var.rootdisk_size * 1024 ? [] : [
      "- root: ${opennebula_virtual_machine.main.disk[0].computed_size} MiB, expected ${var.rootdisk_size * 1024} MiB"
    ],
    # Extra disks (only those with an explicit size)
    [
      for name, d in var.disks :
      "- ${name}: ${coalesce(local.actual_disk_sizes[name], "not attached")} MiB, expected ${d.size * 1024} MiB"
      if d.size == null ? false : local.actual_disk_sizes[name] != d.size * 1024
    ]
  )
}

check "disk_resize" {
  assert {
    condition     = length(local.wrong_disk_sizes) == 0
    error_message = "Wrong disk size(s):\n${join("\n", local.wrong_disk_sizes)}\nRun `tofu apply` again to resize."
  }
}
