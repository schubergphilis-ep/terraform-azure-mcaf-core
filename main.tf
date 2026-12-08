data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags = merge(
    try(var.tags),
    tomap({
      "Resource Type" = "Resource Group"
    })
  )
}

module "keyvault_with_cmk" {
  #checkov:skip=CKV_AZURE_109:The network ACL default action is Deny, and only becomes Allow when the caller explicitly sets key_vault.public_network_access_enabled = true. Checkov cannot resolve that conditional.
  source  = "schubergphilis-ep/mcaf-key-vault/azure"
  version = "2.0.0"

  name                            = var.key_vault.name
  tenant_id                       = data.azurerm_client_config.current.tenant_id
  resource_group_name             = azurerm_resource_group.this.name
  location                        = var.location
  enabled_for_disk_encryption     = var.key_vault.enabled_for_disk_encryption
  enabled_for_deployment          = var.key_vault.enabled_for_deployment
  enabled_for_template_deployment = var.key_vault.enabled_for_template_deployment
  enable_rbac_authorization       = var.key_vault.enable_rbac_authorization
  purge_protection                = true
  soft_delete_retention_days      = 30
  public_network_access_enabled   = var.key_vault.public_network_access_enabled
  default_network_action          = var.key_vault.public_network_access_enabled ? "Allow" : "Deny"
  sku                             = var.key_vault.sku
  ip_rules                        = var.key_vault.ip_rules
  subnet_ids                      = var.key_vault.subnet_ids
  network_bypass                  = var.key_vault.network_bypass

  private_endpoint = {
    subnet_id = var.key_vault.subnet_id
    tags      = var.key_vault.tags != null ? var.key_vault.tags : var.tags
  }

  customer_managed_key = var.key_vault.cmk_keys_create ? {
    rsa_key_name    = var.key_vault.cmkrsa_key_name
    rotation_period = var.key_vault.cmk_rotation_period
    expiry_period   = var.key_vault.cmk_expiry_period
    notify_period   = var.key_vault.cmk_notify_period
    expiration_date = var.key_vault.cmk_expiration_date
  } : null

  keys = var.key_vault_key
  tags = var.key_vault.tags != null ? var.key_vault.tags : var.tags
}

moved {
  from = module.keyvault_with_cmk.azurerm_role_assignment.this
  to   = module.keyvault_with_cmk.azurerm_role_assignment.this["deploy_admin"]
}

module "recovery_services_vault" {
  count   = var.recovery_services_vault != null ? 1 : 0
  source  = "schubergphilis-ep/mcaf-recoveryservicesvault/azure"
  version = "1.0.0"

  name                             = var.recovery_services_vault.name
  resource_group_name              = azurerm_resource_group.this.name
  public_network_access_enabled    = var.recovery_services_vault.public_network_access_enabled
  sku                              = var.recovery_services_vault.sku
  storage_mode_type                = var.recovery_services_vault.storage_mode_type
  cross_region_restore_enabled     = var.recovery_services_vault.cross_region_restore_enabled
  system_assigned_identity_enabled = var.recovery_services_vault.system_assigned_identity_enabled
  user_assigned_identities         = var.recovery_services_vault.user_assigned_identities
  cmk_identity_id                  = var.recovery_services_vault.cmk_encryption_enabled ? var.recovery_services_vault.cmk_identity_id : null
  immutability                     = var.recovery_services_vault.immutability
  location                         = var.location
  vm_backup_policy                 = var.vm_backup_policy
  file_share_backup_policy         = var.file_share_backup_policy
  tags                             = merge(var.recovery_services_vault.tags, var.tags)

  cmk_key = var.recovery_services_vault.cmk_encryption_enabled ? {
    resource_versionless_id = module.keyvault_with_cmk.cmkrsa_resource_versionless_id
    versionless_id          = module.keyvault_with_cmk.cmkrsa_versionless_id
  } : null

}

# module "backup_vault" {
#   source                     = "github.com/schubergphilis/terraform-azure-mcaf-backupvault.git?ref=v0.1.1"
#   count                      = var.backup_vault != null ? 1 : 0
#   resource_group_name        = azurerm_resource_group.this.name
#   # location                   = var.location
#   backup_vault               = var.backup_vault
#   blob_storage_backup_policy = var.blob_storage_backup_policy
#   tags                       = var.tags
# }


module "boot_diag_storage_account" {
  count   = var.boot_diag_storage_account != null ? 1 : 0
  source  = "schubergphilis-ep/mcaf-storage-account/azure"
  version = "4.0.0"

  name                              = var.boot_diag_storage_account.name
  location                          = var.location
  resource_group_name               = azurerm_resource_group.this.name
  account_tier                      = var.boot_diag_storage_account.account_tier
  account_replication_type          = var.boot_diag_storage_account.account_replication_type
  account_kind                      = "StorageV2"
  access_tier                       = var.boot_diag_storage_account.access_tier
  infrastructure_encryption_enabled = var.boot_diag_storage_account.infrastructure_encryption_enabled
  immutability_policy               = var.boot_diag_storage_account.immutability_policy
  storage_management_policy         = var.boot_diag_storage_account.storage_management_policy
  tags                              = merge(var.boot_diag_storage_account.tags, var.tags)

  cmk_key = var.boot_diag_storage_account.cmk_encryption_enabled ? {
    resource_versionless_id = module.keyvault_with_cmk.cmkrsa_resource_versionless_id
    versionless_id          = module.keyvault_with_cmk.cmkrsa_versionless_id
  } : null

  allow_storage_data_scanner_private_link_access = var.boot_diag_storage_account.allow_storage_data_scanner_private_link_access

  network_configuration = {
    https_traffic_only_enabled      = true
    allow_nested_items_to_be_public = true
    public_network_access_enabled   = true
    default_action                  = var.boot_diag_storage_account.ip_rules != null ? "Deny" : "Allow"
    ip_rules                        = var.boot_diag_storage_account.ip_rules
    bypass                          = ["AzureServices"]
  }
}

module "container_registry" {
  count   = var.container_registry != null ? 1 : 0
  source  = "schubergphilis-ep/mcaf-container-registry/azure"
  version = "1.0.0"

  acr = {
    name                          = var.container_registry.name
    resource_group_name           = azurerm_resource_group.this.name
    location                      = var.location
    sku                           = var.container_registry.sku
    anonymous_pull_enabled        = var.container_registry.anonymous_pull_enabled
    quarantine_policy_enabled     = var.container_registry.quarantine_policy_enabled
    admin_enabled                 = var.container_registry.admin_enabled
    public_network_access_enabled = var.container_registry.public_network_access_enabled
    data_endpoint_enabled         = !var.container_registry.public_network_access_enabled
    pe_subnet                     = var.container_registry.pe_subnet
    network_rule_bypass_option    = var.container_registry.network_rule_bypass_option
    export_policy_enabled         = var.container_registry.export_policy_enabled
    retention_policy_in_days      = var.container_registry.retention_policy_in_days

    managed_identities = {
      system_assigned            = var.container_registry.system_assigned_identity_enabled
      user_assigned_resource_ids = var.container_registry.user_assigned_identities
    }
    georeplications         = var.container_registry.georeplications
    zone_redundancy_enabled = var.container_registry.zone_redundancy_enabled
    role_assignments        = var.container_registry.role_assignments
    tags                    = merge(var.container_registry.tags, var.tags)
  }
  customer_managed_key = var.container_registry.cmk_encryption_enabled ? {
    key_vault_resource_id = module.keyvault_with_cmk.key_vault_id
    key_name              = module.keyvault_with_cmk.cmkrsa_key_name
    user_assigned_identity = {
      resource_id = var.container_registry.cmk_identity_id
    }
  } : null
}
