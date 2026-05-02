# Hyper-V VM Terraform Configs

Terraform configurations for creating local Hyper-V virtual machines.

Each VM type lives in its own subdirectory and is managed as a separate Terraform workspace/configuration. Run Terraform commands from inside the VM type directory, not from the repository root.

## VM Types

- [`ubuntu24_srv`](ubuntu24_srv): Ubuntu Server 24 VM with 6 CPUs, 4-16 GB dynamic memory, a 100 GB disk, and an attached installer ISO.

## Basic Workflow

```powershell
Set-Location .\ubuntu24_srv
Copy-Item .\terraform.tfvars.example .\terraform.tfvars
terraform init
terraform plan
terraform apply
```

Edit `terraform.tfvars` before applying, especially `vm_name` and `iso_path`.

## Adding More VM Types

Create a new subdirectory per VM type, for example `windows_srv` or `ubuntu24_desktop`, and keep that VM type's Terraform files, README, and example variables inside that directory.
