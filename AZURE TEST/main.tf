data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "lab" {
  name = var.resource_group_name
}

# --- Existing Azure Infrastructure ---

data "azurerm_virtual_machine" "existing_vm" {
  name                = "Govind-VM-2"
  resource_group_name = data.azurerm_resource_group.lab.name
}

data "azurerm_storage_account" "adls_ingest" {
  name                = "caljainstorage1"
  resource_group_name = data.azurerm_resource_group.lab.name
}

data "azurerm_data_factory" "adf" {
  name                = "adf-jain-cloudanalytics"
  resource_group_name = data.azurerm_resource_group.lab.name
}

data "azurerm_key_vault" "kv" {
  name                = "CA-KeyValt"
  resource_group_name = data.azurerm_resource_group.lab.name
}

# --- Self-Hosted Integration Runtime on Govind-VM-2 ---

resource "azurerm_data_factory_integration_runtime_self_hosted" "shir" {
  name            = "LS-Onprem-IR-Govind"
  data_factory_id = data.azurerm_data_factory.adf.id
}

# --- Linked Services ---

# 1. LS_Keyvault_Govind
resource "azurerm_data_factory_linked_service_key_vault" "LS_Keyvault" {
  name            = "LS_Keyvault_Govind"
  data_factory_id = data.azurerm_data_factory.adf.id
  key_vault_id    = data.azurerm_key_vault.kv.id
}

# 2. LS_adls_ingest_Govind (Key-authenticated for full access without RBAC requirement)
resource "azurerm_data_factory_linked_service_data_lake_storage_gen2" "LS_adls_ingest" {
  name                = "LS_adls_ingest_Govind"
  data_factory_id     = data.azurerm_data_factory.adf.id
  url                 = data.azurerm_storage_account.adls_ingest.primary_dfs_endpoint
  storage_account_key = data.azurerm_storage_account.adls_ingest.primary_access_key
}

# 3. LS_Onprem_File_Govind
resource "azurerm_data_factory_linked_custom_service" "LS_Onprem_File" {
  name            = "LS_Onprem_File_Govind"
  data_factory_id = data.azurerm_data_factory.adf.id
  type            = "AzureBlobStorage"
  type_properties_json = jsonencode({
    connectionString = data.azurerm_storage_account.adls_ingest.primary_connection_string
  })
}

# --- Datasets ---

# 1. DS_Onprem_File_Govind
resource "azurerm_data_factory_custom_dataset" "DS_Onprem_File" {
  name            = "DS_Onprem_File_Govind"
  data_factory_id = data.azurerm_data_factory.adf.id
  type            = "Binary"

  linked_service {
    name = azurerm_data_factory_linked_custom_service.LS_Onprem_File.name
  }

  type_properties_json = jsonencode({
    location = {
      type      = "AzureBlobStorageLocation"
      container = "raw"
      path      = "source"
    }
  })
}

# 2. DS_adls_ingest_Govind
resource "azurerm_data_factory_custom_dataset" "DS_adls_ingest" {
  name            = "DS_adls_ingest_Govind"
  data_factory_id = data.azurerm_data_factory.adf.id
  type            = "Binary"

  linked_service {
    name = azurerm_data_factory_linked_service_data_lake_storage_gen2.LS_adls_ingest.name
  }

  type_properties_json = jsonencode({
    location = {
      type       = "AzureBlobFSLocation"
      fileSystem = "raw"
      folderPath = "ingest"
    }
  })
}

# --- Pipeline: PL_Onprem_adls_ingest_Govind ---

resource "azurerm_data_factory_pipeline" "PL_Onprem_adls_ingest" {
  name            = "PL_Onprem_adls_ingest_Govind"
  data_factory_id = data.azurerm_data_factory.adf.id

  activities_json = jsonencode([
    {
      name = "CopyOnpremToADLS"
      type = "Copy"
      dependsOn = []
      userProperties = []
      typeProperties = {
        source = {
          type = "BinarySource"
          storeSettings = {
            type = "AzureBlobStorageReadSettings"
            recursive = true
          }
        }
        sink = {
          type = "BinarySink"
          storeSettings = {
            type = "AzureBlobFSWriteSettings"
          }
        }
        enableStaging = false
      }
      inputs = [
        {
          referenceName = azurerm_data_factory_custom_dataset.DS_Onprem_File.name
          type          = "DatasetReference"
        }
      ]
      outputs = [
        {
          referenceName = azurerm_data_factory_custom_dataset.DS_adls_ingest.name
          type          = "DatasetReference"
        }
      ]
    }
  ])
}

# --- Outputs ---

output "existing_vm_name" {
  value       = data.azurerm_virtual_machine.existing_vm.name
  description = "The name of the existing VM used as On-Premise server."
}

output "data_factory_name" {
  value       = data.azurerm_data_factory.adf.name
  description = "The existing Azure Data Factory name."
}

output "adls_storage_account_name" {
  value       = data.azurerm_storage_account.adls_ingest.name
  description = "The existing target ADLS Gen2 storage account."
}

output "key_vault_name" {
  value       = data.azurerm_key_vault.kv.name
  description = "The existing Azure Key Vault name."
}

output "deployed_pipeline_name" {
  value       = azurerm_data_factory_pipeline.PL_Onprem_adls_ingest.name
  description = "The deployed pipeline name in Azure Data Factory."
}
