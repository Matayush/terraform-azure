terraform {
  cloud {

    organization = "ceniuk-mateusz-org"

    workspaces {
      name = "learn-terraform-migrate"
    }
  }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=4.1.0"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  #subscription_id = var.subscription_id # Read from environment variable or directly from Terraform Cloud
  features {}
}

resource "azurerm_resource_group" "Terraform1_RG" {
  name     = "Terraform1_RG"
  location = "Poland Central"

  tags = {
    environment = "first-demo"
  }
}

resource "azurerm_virtual_network" "Terraform1_VNet" {
  name                = "Terraform1_VNet"
  location            = azurerm_resource_group.Terraform1_RG.location
  resource_group_name = azurerm_resource_group.Terraform1_RG.name
  address_space       = ["10.0.0.0/16"]

  tags = {
    environment = "first-demo"
  }

}

resource "azurerm_subnet" "Terraform1_Subnet" {
  name                 = "Terraform1_Subnet"
  resource_group_name  = azurerm_resource_group.Terraform1_RG.name
  virtual_network_name = azurerm_virtual_network.Terraform1_VNet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_security_group" "Terraform1_NSG" {
  name                = "Terraform1_NSG"
  location            = azurerm_resource_group.Terraform1_RG.location
  resource_group_name = azurerm_resource_group.Terraform1_RG.name

  tags = {
    environment = "first-demo"
  }
}

resource "azurerm_network_security_rule" "Allow_HTTP_Inbound" {
  name                        = "Allow_HTTP_Inbound-first-demo"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.Terraform1_RG.name
  network_security_group_name = azurerm_network_security_group.Terraform1_NSG.name
}

resource "azurerm_subnet_network_security_group_association" "Terraform1_Subnet_NSG_Association" {
  subnet_id                 = azurerm_subnet.Terraform1_Subnet.id
  network_security_group_id = azurerm_network_security_group.Terraform1_NSG.id
}

resource "azurerm_public_ip" "Terraform1_PublicIP" {
  name                = "Terraform1_PublicIP"
  location            = azurerm_resource_group.Terraform1_RG.location
  resource_group_name = azurerm_resource_group.Terraform1_RG.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags = {
    environment = "first-demo"
  }
}

resource "azurerm_network_interface" "Terraform1_NIC" {
  name                = "Terraform1_NIC"
  location            = azurerm_resource_group.Terraform1_RG.location
  resource_group_name = azurerm_resource_group.Terraform1_RG.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.Terraform1_Subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.Terraform1_PublicIP.id
  }

  tags = {
    environment = "first-demo"
  }
}

resource "azurerm_linux_virtual_machine" "Terraform1_VM" {
  name                = "Terraform1VM1"
  resource_group_name = azurerm_resource_group.Terraform1_RG.name
  location            = azurerm_resource_group.Terraform1_RG.location
  size                = "Standard_B1s"

  admin_username = "mateusz123"

  network_interface_ids = [
    azurerm_network_interface.Terraform1_NIC.id,
  ]

  custom_data = filebase64("${path.module}/customdata.tpl")

  admin_ssh_key {
    username   = "mateusz123"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    environment = "first-demo"
  }
}

# Retrieves details of an existing public IP resource in Azure.
data "azurerm_public_ip" "Terraform1_PublicIP_Data" {
  name                = azurerm_public_ip.Terraform1_PublicIP.name
  resource_group_name = azurerm_resource_group.Terraform1_RG.name
}

output "azure_public_ip" {
  value       = "${azurerm_linux_virtual_machine.Terraform1_VM.name}: ${data.azurerm_public_ip.Terraform1_PublicIP_Data.ip_address}"
  description = "The public IP address of the Linux VM"
}
