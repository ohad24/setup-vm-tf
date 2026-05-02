variable "vm_name" {
  description = "Name of the Hyper-V virtual machine."
  type        = string

  validation {
    condition     = length(trimspace(var.vm_name)) > 0
    error_message = "vm_name must not be empty."
  }
}

variable "vm_root_path" {
  description = "Root folder where the VM folder and VHDX will be created."
  type        = string
  default     = "D:\\Hyper-V\\Virtual Machines"

  validation {
    condition     = length(trimspace(var.vm_root_path)) > 0
    error_message = "vm_root_path must not be empty."
  }
}

variable "iso_path" {
  description = "Absolute path to the Ubuntu installer ISO to attach to the VM DVD drive."
  type        = string

  validation {
    condition     = length(trimspace(var.iso_path)) > 0
    error_message = "iso_path must not be empty."
  }
}

variable "switch_name" {
  description = "Existing Hyper-V virtual switch to connect the VM network adapter to."
  type        = string
  default     = "switch1"
}

variable "processor_count" {
  description = "Number of virtual processors."
  type        = number
  default     = 6

  validation {
    condition     = var.processor_count > 0
    error_message = "processor_count must be greater than zero."
  }
}

variable "memory_startup_gb" {
  description = "Startup memory in GB."
  type        = number
  default     = 16

  validation {
    condition     = var.memory_startup_gb > 0
    error_message = "memory_startup_gb must be greater than zero."
  }
}

variable "memory_minimum_gb" {
  description = "Minimum dynamic memory in GB."
  type        = number
  default     = 4

  validation {
    condition     = var.memory_minimum_gb > 0
    error_message = "memory_minimum_gb must be greater than zero."
  }
}

variable "memory_maximum_gb" {
  description = "Maximum dynamic memory in GB."
  type        = number
  default     = 16

  validation {
    condition     = var.memory_maximum_gb > 0
    error_message = "memory_maximum_gb must be greater than zero."
  }
}

variable "dynamic_memory_enabled" {
  description = "Whether Hyper-V dynamic memory is enabled for the VM."
  type        = bool
  default     = true
}

variable "disk_size_gb" {
  description = "Virtual hard disk size in GB."
  type        = number
  default     = 100

  validation {
    condition     = var.disk_size_gb > 0
    error_message = "disk_size_gb must be greater than zero."
  }
}

variable "vm_state" {
  description = "Desired VM state after apply."
  type        = string
  default     = "Off"

  validation {
    condition     = contains(["Off", "Running"], var.vm_state)
    error_message = "vm_state must be either Off or Running."
  }
}
