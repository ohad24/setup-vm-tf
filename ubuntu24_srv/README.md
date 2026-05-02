# Hyper-V Ubuntu VM Terraform

Terraform config for creating a new Ubuntu Server VM on local Hyper-V.

## What It Creates

- Generation 2 Hyper-V VM
- 6 virtual CPUs
- Dynamic memory from 4 GB to 16 GB, with 16 GB startup memory
- 100 GB VHDX OS disk
- Network adapter connected to `switch1`
- DVD drive attached to an Ubuntu installer ISO
- Secure Boot disabled for broad Ubuntu ISO compatibility

The CPU count, disk size, dynamic memory setting, and memory limits are configurable in `terraform.tfvars`.

## Prerequisites

- Terraform installed
- Hyper-V enabled
- PowerShell/Cursor running with Hyper-V administrator permissions
- Existing Hyper-V virtual switch, default: `switch1`
- Ubuntu Server ISO downloaded locally

## Usage

Create a local variables file:

```powershell
Copy-Item .\terraform.tfvars.example .\terraform.tfvars
```

Edit `terraform.tfvars` and set at least:

```hcl
vm_name  = "ubuntu24_srv_tf"
iso_path = "D:\\ISO\\ubuntu-24.04-live-server-amd64.iso"
```

Common sizing variables:

```hcl
processor_count        = 6
disk_size_gb           = 100
dynamic_memory_enabled = true
memory_startup_gb      = 16
memory_minimum_gb      = 4
memory_maximum_gb      = 16
```

Then run:

```powershell
terraform init
terraform plan
terraform apply
```

After apply, open Hyper-V Manager, connect to the VM, and install Ubuntu from the attached ISO.

## Notes

The VM starts in the state set by `vm_state`. The default is `Off`, so change it to `Running` if you want Terraform to start the VM after creation.

This config creates a fresh blank disk. It does not clone or reuse the existing `ubuntu24_srv` checkpoint/differencing disk.
