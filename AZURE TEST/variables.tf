variable "resource_group_name" {
  type        = string
  description = "The name of the existing resource group."
  default     = "RG-CA-core"
}

variable "location" {
  type        = string
  description = "The Azure region to deploy resources into."
  default     = "southindia"
}

variable "vm_admin_username" {
  type        = string
  description = "The username for the Windows VM local administrator."
  default     = "azureadmin"
}

variable "vm_admin_password" {
  type        = string
  description = "The password for the Windows VM local administrator."
  sensitive   = true
  default     = "P@ssw0rd123!Lab"
}

variable "synapse_sql_admin_username" {
  type        = string
  description = "The SQL administrator username for Synapse workspace."
  default     = "sqladmin"
}

variable "synapse_sql_admin_password" {
  type        = string
  description = "The SQL administrator password for Synapse workspace."
  sensitive   = true
  default     = "P@ssw0rd123!Sql"
}

variable "postgres_password" {
  type        = string
  description = "The password for the PostgreSQL superuser (postgres) on the VM."
  sensitive   = true
  default     = "P@ssw0rd123!Pg"
}

variable "postgres_port" {
  type        = number
  description = "The port PostgreSQL will listen on."
  default     = 5432
}
