data "talos_image_factory_extensions_versions" "talos_extensions" {
  talos_version = var.talos_version
  filters = {
    names = [
      "siderolabs/iscsi-tools",
      "siderolabs/util-linux-tools",
      "siderolabs/qemu-guest-agent",
    ]
  }
}

resource "talos_image_factory_schematic" "talos_image" {
  schematic = yamlencode(
    {
      customization = {
        systemExtensions = {
          officialExtensions = data.talos_image_factory_extensions_versions.talos_extensions.extensions_info.*.name
        }
      }
    }
  )
}
