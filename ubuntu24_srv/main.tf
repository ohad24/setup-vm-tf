terraform {
  required_version = ">= 1.5.0"

  required_providers {
    hyperv = {
      source  = "taliesins/hyperv"
      version = ">= 1.0.3"
    }
  }
}

provider "hyperv" {}

locals {
  vm_directory = "${trimsuffix(var.vm_root_path, "\\")}\\${var.vm_name}"
  vhd_path     = "${local.vm_directory}\\${var.vm_name}.vhdx"
}

resource "terraform_data" "vm_directory" {
  input = local.vm_directory

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command     = "New-Item -ItemType Directory -Force -Path '${self.input}' | Out-Null"
  }
}

resource "hyperv_vhd" "os_disk" {
  depends_on = [terraform_data.vm_directory]

  path = local.vhd_path
  size = var.disk_size_gb * 1024 * 1024 * 1024
}

resource "hyperv_machine_instance" "vm" {
  name                                    = var.vm_name
  generation                              = 2
  automatic_critical_error_action         = "Pause"
  automatic_critical_error_action_timeout = 30
  automatic_start_action                  = "StartIfRunning"
  automatic_start_delay                   = 0
  automatic_stop_action                   = "Save"
  checkpoint_type                         = "Production"
  guest_controlled_cache_types            = false
  high_memory_mapped_io_space             = 536870912
  lock_on_disconnect                      = "Off"
  low_memory_mapped_io_space              = 134217728
  memory_maximum_bytes                    = var.memory_maximum_gb * 1024 * 1024 * 1024
  memory_minimum_bytes                    = var.memory_minimum_gb * 1024 * 1024 * 1024
  memory_startup_bytes                    = var.memory_startup_gb * 1024 * 1024 * 1024
  dynamic_memory                          = var.dynamic_memory_enabled
  processor_count                         = var.processor_count
  smart_paging_file_path                  = local.vm_directory
  snapshot_file_location                  = local.vm_directory
  state                                   = var.vm_state

  vm_firmware {
    enable_secure_boot              = "Off"
    preferred_network_boot_protocol = "IPv4"
    console_mode                    = "None"
    pause_after_boot_failure        = "Off"

    boot_order {
      boot_type           = "DvdDrive"
      controller_number   = "0"
      controller_location = "1"
    }

    boot_order {
      boot_type           = "HardDiskDrive"
      controller_number   = "0"
      controller_location = "0"
    }
  }

  vm_processor {
    compatibility_for_migration_enabled               = false
    compatibility_for_older_operating_systems_enabled = false
    hw_thread_count_per_core                          = 0
    maximum                                           = 100
    reserve                                           = 0
    relative_weight                                   = 100
    maximum_count_per_numa_node                       = 0
    maximum_count_per_numa_socket                     = 0
    enable_host_resource_protection                   = false
    expose_virtualization_extensions                  = true
  }

  integration_services = {
    "Guest Service Interface" = false
    "Heartbeat"               = true
    "Key-Value Pair Exchange" = true
    "Shutdown"                = true
    "Time Synchronization"    = true
    "VSS"                     = true
  }

  network_adaptors {
    name                                       = "Network Adapter"
    switch_name                                = var.switch_name
    management_os                              = false
    is_legacy                                  = false
    dynamic_mac_address                        = true
    static_mac_address                         = ""
    mac_address_spoofing                       = "Off"
    dhcp_guard                                 = "Off"
    router_guard                               = "Off"
    port_mirroring                             = "None"
    ieee_priority_tag                          = "Off"
    vmq_weight                                 = 100
    iov_queue_pairs_requested                  = 1
    iov_interrupt_moderation                   = "Default"
    iov_weight                                 = 0
    ipsec_offload_maximum_security_association = 512
    maximum_bandwidth                          = 0
    minimum_bandwidth_absolute                 = 0
    minimum_bandwidth_weight                   = 0
    mandatory_feature_id                       = []
    resource_pool_name                         = ""
    test_replica_pool_name                     = ""
    test_replica_switch_name                   = ""
    virtual_subnet_id                          = 0
    allow_teaming                              = "Off"
    not_monitored_in_cluster                   = false
    storm_limit                                = 0
    dynamic_ip_address_limit                   = 0
    device_naming                              = "Off"
    fix_speed_10g                              = "Off"
    packet_direct_num_procs                    = 0
    packet_direct_moderation_count             = 64
    packet_direct_moderation_interval          = 1000000
    vrss_enabled                               = true
    vmmq_enabled                               = false
    vmmq_queue_pairs                           = 16
  }

  dvd_drives {
    controller_number   = "0"
    controller_location = "1"
    path                = var.iso_path
    resource_pool_name  = ""
  }

  hard_disk_drives {
    controller_type                 = "Scsi"
    controller_number               = "0"
    controller_location             = "0"
    path                            = hyperv_vhd.os_disk.path
    disk_number                     = 4294967295
    resource_pool_name              = "Primordial"
    support_persistent_reservations = false
    maximum_iops                    = 0
    minimum_iops                    = 0
    qos_policy_id                   = "00000000-0000-0000-0000-000000000000"
    override_cache_attributes       = "Default"
  }
}
