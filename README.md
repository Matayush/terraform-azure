# Terraform Azure Infrastructure – Ubuntu VM with Docker (Cloud‑Init)

This repository contains a complete Infrastructure‑as‑Code (IaC) setup for deploying a Linux Virtual Machine on Microsoft Azure using **Terraform** and **Terraform Cloud (HCP)** as the remote backend.

The configuration provisions networking, security, compute resources, and automated Docker installation via cloud‑init.

---

## 🌐 Terraform Cloud Integration

This project uses **Terraform Cloud** exclusively for:

- Secure remote state storage  
- Centralized variable management (SSH keys, sensitive values)  

All Terraform commands (`init`, `plan`, `apply`) are executed locally using the Terraform CLI, while Terraform Cloud stores the state and variables securely.

### Terraform Cloud Badge

[![Terraform Cloud](https://img.shields.io/badge/Terraform%20Cloud-Remote%20State-blueviolet)](https://app.terraform.io/app/ceniuk-mateusz-org/workspaces/learn-terraform-migrate)

---

## 🧱 Architecture Overview

The infrastructure created by this configuration includes:

### **1. Resource Group**
A logical container for all Azure resources.

### **2. Virtual Network (VNet)**
A private network with address space `10.0.0.0/16`.

### **3. Subnet**
A subnet (`10.0.1.0/24`) inside the VNet.

### **4. Network Security Group (NSG)**
Controls inbound/outbound traffic.  
A demo inbound rule is included (wide‑open for testing purposes).

### **5. Public IP Address**
Static, Standard SKU — required for VM access.

### **6. Network Interface (NIC)**
Attached to the subnet and public IP.

### **7. Linux Virtual Machine**
- Ubuntu 22.04 LTS  
- Size: `Standard_B1s`  
- SSH authentication using a public key  
- Docker installed automatically via cloud‑init  
- User added to the `docker` group  

### **8. Cloud‑Init Automation**
The VM runs a cloud‑init script (`customdata.tpl`) that:

- Updates the system  
- Installs Docker from the official repository  
- Enables and starts the Docker service  
- Adds the admin user to the Docker group  

---

## 🗺 Infrastructure Diagram

Below is a high-level view of the deployed Azure resources: 
```text 
+------------------------------------------------------+ 
|               Resource Group: Terraform1_RG          |
+-------------------------------+----------------------+
                                | 
                                v
+-------------------------------------------------------+
|              Virtual Network: Terraform1_VNet         | 
|               Address space: 10.0.0.0/16              | 
+-------------------------------+-----------------------+
                                | 
                                v 
+------------------------------------------------------+ 
|               Subnet: Terraform1_Subnet              |
|               Address range: 10.0.1.0/24             |
+-----------+---------------------------+--------------+ 
            |                           | 
            v                           v 
+---------------------------+   +----------------------+
|      NIC: Terraform1_NIC  |   |  NSG: Terraform1_NSG |
+-----------+---------------+   +----------------------+ 
|           v          
+---------------------------+ 
|        Public IP:         |
|    Terraform1_PublicIP    | 
+-----------+---------------+ 
            | 
            v 
+---------------------------+ 
|  Linux VM: Terraform1VM1  | 
|   OS: Ubuntu 22.04 LTS    | 
|  Docker via cloud-init    | 
+---------------------------+
```
## 📁 Project Structure 
```text
.
├── main.tf 
├── variables.tf 
├── customdata.tpl # cloud-init script for Docker installation 
└── README.md
```
## ⚡ Quick Start
1. Clone the repository
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>
2. Configure Terraform Cloud
Add your workspace and organization names:

terraform {
  cloud {
    organization = "your-org-name"
    workspaces {
      name = "your-worksapce-name"
    }
  }
}
3. Add required variables in Terraform Cloud
Set the following as Sensitive:

ssh_public_key

ssh_private_key

4. Initialize Terraform
terraform init
5. Preview changes
terraform plan
6. Deploy infrastructure
terraform apply
7. Destroy infrastructure (optional)
terraform destroy

## 📤 Outputs
After deployment, Terraform will display:

azure_public_ip – The public IP address of the deployed VM

## 🚀 Next Steps (Future Enhancements)
Below are several improvements that can be implemented to extend this infrastructure and evolve it into a more production‑ready environment:

1. Add an Azure Load Balancer
Introduce a public or internal Load Balancer to distribute traffic across multiple VMs.

2. Add Azure Bastion for Secure SSH Access
Provides browser‑based SSH/RDP access without exposing public IPs.

3. Convert Resources into Reusable Terraform Modules
Refactor the configuration into modules such as:
-network
-compute
-security
-vm

## 📄 License
This project is open‑source and available under the MIT License.