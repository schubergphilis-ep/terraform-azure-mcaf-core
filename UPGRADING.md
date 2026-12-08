# Upgrading

## Upgrading to v3.0.0

v3.0.0 updates the storage account module behind `boot_diag_storage_account` to v4.0.0. It has two things to check:

1. [Removed inputs for the storage account identity](#removed-inputs-for-the-storage-account-identity): remove `system_assigned_identity_enabled` and `user_assigned_identities` from `boot_diag_storage_account`.
2. [Upgrade can fail with IncompatibleValuesForEncryptionProperties](#upgrade-can-fail-with-incompatiblevaluesforencryptionproperties): if `cmk_encryption_enabled = true`, check the key vault URI stored on the storage account before you apply.

If you are upgrading from v1.x, read [Upgrading to v2.0.0](#upgrading-to-v200) as well.

The module takes care of the Terraform state itself, so none of this needs `moved` blocks from you.
Read [What to expect in the plan](#what-to-expect-in-the-plan-v300) before you apply.

### Removed inputs for the storage account identity

The storage account now gets its own user-assigned identity. The module creates it, it has the same name as the
storage account and lives in the core resource group, and it is the only identity of the account. It replaces the
system-assigned identity and the `user_assigned_identities` input, so
`boot_diag_storage_account.system_assigned_identity_enabled` and
`boot_diag_storage_account.user_assigned_identities` are removed.

Terraform does not report attributes that an object input doesn't declare, it drops them silently. A
configuration that still sets one of them keeps planning without an error, and the setting has no effect.

**What you need to do:**

1. Remove `system_assigned_identity_enabled` and `user_assigned_identities` from `boot_diag_storage_account`.

   ```diff
    boot_diag_storage_account = {
      name                     = "mybootdiag"
   -  user_assigned_identities = [azurerm_user_assigned_identity.boot_diag.id]
    }
   ```

2. If you passed in a user-assigned identity, or used the system-assigned identity, grant the new identity whatever
   the old one had access to. Anything that referenced the system-assigned identity's principal has to use the new
   identity instead. The system-assigned identity is removed on upgrade.
3. Make sure the identity that runs Terraform can create managed identities in the core resource group.

The module also has a new input, `boot_diag_storage_account.allow_storage_data_scanner_private_link_access`. It
defaults to `true` and adds the private link access for the storage data scanner to the account's network rules, which
prevents state drift when Defender for Storage is enabled. If you don't have Defender for Storage enabled, set it to
`false`.

### Upgrade can fail with IncompatibleValuesForEncryptionProperties

This applies if `boot_diag_storage_account.cmk_encryption_enabled = true`. The upgrade changes the account's identity
and the CMK in one request, and that request can be rejected:

```text
updating Storage Account (...): performing Create: unexpected status 400 (400 Bad Request) with error:
IncompatibleValuesForEncryptionProperties: The properties 'encryption.identity, encryption.keyvaultproperties'
cannot be updated in a single operation.
```

The plan gives no warning. The only change inside `customer_managed_key` is `user_assigned_identity_id`.

**Am I affected?** You may be if the CMK was applied with azurerm v4, so with v1.x of this module or earlier, even if
you have moved to v2.x since. azurerm v4 stores the key vault URI on the account with a trailing slash
(`https://<vault>.vault.azure.net/`), and v2.x doesn't rewrite it. The upgrade sends the key vault URI without the
slash together with the new identity, and Azure rejects that. Terraform can't show the difference in the plan.

**What you need to do:** check the key vault URI stored on the storage account. If it ends in a slash, rewrite it
without the slash before you upgrade, in a change that leaves the identity as it is. You can do both in the Azure
portal or with the Azure CLI.

#### Via the Azure portal

**Am I affected?** Open the storage account's **Encryption** settings. A double slash in the key URI
(`https://<vault>.vault.azure.net//keys/<key-name>`) means the stored vault URI ends in a slash, so you are affected.
The portal's normal view doesn't show the trailing slash itself, only the JSON view does, as `keyvaulturi`.

**How to fix it:**

1. In the same **Encryption** settings, save the customer-managed key again with a single slash in the key URI
   (`https://<vault>.vault.azure.net/keys/<key-name>`). Keep the same identity.
2. Check that the key URI no longer has a double slash.
3. Run `terraform apply` for the upgrade. With the URI already normalised, only the identity changes and the apply
   succeeds.

#### Via the Azure CLI

**Am I affected?** Show the key vault properties stored on the storage account:

```bash
az storage account show -n <storage-account> -g <resource-group> --query encryption.keyVaultProperties
```

If `keyVaultUri` ends in `/`, you are affected:

```text
"keyVaultUri": "https://<vault>.vault.azure.net/"
```

**How to fix it:**

1. Set the key vault URI without the trailing slash. Use the `keyName` from the output above for `<key-name>`. The
   command only changes the URI: the identity and the key version stay as they are.

   ```bash
   az storage account update -n <storage-account> -g <resource-group> \
     --encryption-key-source Microsoft.Keyvault \
     --encryption-key-vault https://<vault>.vault.azure.net \
     --encryption-key-name <key-name>
   ```

2. Run the `az storage account show` command again and check that `keyVaultUri` no longer ends in `/`.
3. Run `terraform apply` for the upgrade. With the URI already normalised, only the identity changes and the apply
   succeeds.

The details are in the
[storage account module's upgrade notes](https://github.com/schubergphilis-ep/terraform-azure-mcaf-storage-account/blob/main/UPGRADING.md#known-issue-incompatiblevaluesforencryptionproperties-when-upgrading-an-account-that-has-a-cmk).

### Am I affected? (v3.0.0)

Run this in your configuration:

```bash
grep -rnE 'system_assigned_identity_enabled|user_assigned_identities' .
```

- **No output**: nothing to remove.
- **Output**: remove every hit that sets one of these inputs inside `boot_diag_storage_account`. Hits for other
  resources or modules, such as `recovery_services_vault`, are not affected.

The CMK check above is separate: it applies whenever `cmk_encryption_enabled = true`.

### What to expect in the plan (v3.0.0)

You don't need to act on any of these, but they show up in the plan. A removed resource is not destroyed.

| Resource | Who sees it | What the plan shows |
|---|---|---|
| `module.boot_diag_storage_account[0].azurerm_user_assigned_identity.this` | `boot_diag_storage_account` is set | Created: the storage account's identity, with the same name as the account. |
| `module.boot_diag_storage_account[0].azurerm_storage_account.this` | `boot_diag_storage_account` is set | In-place update: the identity becomes the module's `UserAssigned` identity, the network rules get the storage data scanner `private_link_access` (unless you set `allow_storage_data_scanner_private_link_access = false`), and with a CMK `customer_managed_key` is set on the account itself. If the plan wants to replace the account, stop. |
| `module.boot_diag_storage_account[0].azurerm_storage_account_customer_managed_key.this[0]` | `cmk_encryption_enabled = true` | Removed from state without being destroyed. The account keeps its CMK. |
| `module.boot_diag_storage_account[0].azurerm_role_assignment.cmk[0]` | `cmk_encryption_enabled = true` | Created for the new identity. If you used the system-assigned identity, its old assignment is destroyed. |
| `module.boot_diag_storage_account[0].time_sleep.cmk_role_propagation[0]` | `cmk_encryption_enabled = true` | Created: waits 60 seconds for the role assignment to take effect before the account is updated, so the apply takes that much longer. |

If the plan shows other replacements or destroys, first check that you have removed the inputs above.

## Upgrading to v2.0.0

v2.0.0 has three breaking changes. Check all three:

1. [Requires azurerm v5](#requires-azurerm-v5): update the provider constraint and run `terraform init -upgrade`.
2. [Removed input `soft_delete_enabled`](#removed-input-soft_delete_enabled): remove it from `recovery_services_vault`.
3. [Container registry inputs follow azurerm v5](#container-registry-inputs-follow-azurerm-v5): remove `enable_trust_policy` and rename `regional_endpoint_enabled`.

None of these need `moved` blocks from you; the child modules move or drop what they need in state themselves.
Read [What to expect in the plan](#what-to-expect-in-the-plan) before you apply.

Terraform does not report attributes that an object input doesn't declare, it drops them silently. A
configuration that still sets one of the removed or renamed inputs below therefore keeps planning without
an error, and the setting has no effect. Run the check under
[Am I affected?](#am-i-affected) after you upgrade.

### Requires azurerm v5

The module and the child modules it calls (key vault, recovery services vault, container registry and
their private endpoints) now require `hashicorp/azurerm` `>= 5` (it was `>= 4, < 5.0`). The module no
longer works with azurerm v4.

**What you need to do:**

1. Set the provider constraint in your root module to `>= 5`:

   ```hcl
   terraform {
     required_providers {
       azurerm = {
         source  = "hashicorp/azurerm"
         version = ">= 5"
       }
     }
   }
   ```

2. Run `terraform init -upgrade`. If you commit `.terraform.lock.hcl`, commit the updated file.
3. Read the [azurerm v5 upgrade guide](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/5.0-upgrade-guide).
   It changes other resources in your configuration too, and two of its provider-level changes apply to
   your `provider "azurerm"` block:
   - `resource_provider_registrations` now defaults to `none` instead of `legacy`. Set it to `legacy`
     to keep registering the same resource providers as before, or list the ones you need in
     `resource_providers_to_register`.
   - Enhanced validation of locations and resource providers is off by default and moved into
     `features { enhanced_validation { ... } }`. The `ARM_PROVIDER_ENHANCED_VALIDATION` environment
     variable is gone.

If you can't move to azurerm v5 yet, stay on v1.x: pin this module to `~> 1.0`.

### Removed input `soft_delete_enabled`

`recovery_services_vault.soft_delete_enabled` is removed. The attribute is gone from
`azurerm_recovery_services_vault` in azurerm v5, so the module can't set it any more.

**What you need to do:**

| Your configuration on v1.x | Action |
|---|---|
| `soft_delete_enabled` not set | Nothing. |
| `soft_delete_enabled = true` | Remove the argument from `recovery_services_vault`. |
| `soft_delete_enabled = false` | Remove the argument from `recovery_services_vault`. The module no longer sets soft delete on the vault, so check the vault's soft delete setting in Azure if you rely on it being off. |

### Container registry inputs follow azurerm v5

The container registry module this module calls adopted azurerm v5, which removes one `container_registry`
input and renames another.

#### `enable_trust_policy` is removed

Azure retired the Container Registry content trust feature, and azurerm v5 removed
`trust_policy_enabled`. There is no replacement.

**What you need to do:** remove `enable_trust_policy` from `container_registry`.

```diff
 container_registry = {
   name                = "myacr"
-  enable_trust_policy = true
 }
```

#### `georeplications[*].regional_endpoint_enabled` is now `global_endpoint_routing_enabled`

azurerm v5 replaces `regional_endpoint_enabled` with `global_endpoint_routing_enabled` in the
`georeplications` block.

**What you need to do:** rename the attribute in every entry of `container_registry.georeplications`.

```diff
 container_registry = {
   name = "myacr"
   georeplications = [
     {
       location                        = "northeurope"
-      regional_endpoint_enabled       = false
+      global_endpoint_routing_enabled = false
     }
   ]
 }
```

Do not leave the old name in place: it is dropped silently and `global_endpoint_routing_enabled` falls back
to its default, `true`, whatever you had set before.

### Am I affected?

Run this in your configuration:

```bash
grep -rnE 'soft_delete_enabled|enable_trust_policy|regional_endpoint_enabled' .
```

- **No output**: nothing to do for the removed and renamed inputs.
- **Output**: apply the changes above to every hit that sets one of these inputs on this module.

### What to expect in the plan

Besides the changes above, the child modules change a few resources. You don't need to act on any of
them, but they show up in the plan. A moved or removed resource is not destroyed.

| Resource | Who sees it | What the plan shows |
|---|---|---|
| `module.keyvault_with_cmk.azurerm_key_vault.this` | Everyone | In-place update: `enable_rbac_authorization` becomes `rbac_authorization_enabled` (the provider's rename). No vault or key is replaced. The input `key_vault.enable_rbac_authorization` keeps its name. |
| `module.keyvault_with_cmk.azurerm_role_assignment.this["deploy_admin"]` | Everyone | `has moved to` `azurerm_role_assignment.deployer`: the deploying identity's Key Vault Administrator assignment, not a replacement. |
| `module.keyvault_with_cmk.time_sleep.role_propagation[0]` | Everyone | Created. The key vault module waits 30 seconds for the deployer's role assignment to take effect before it creates keys, so the first apply takes that much longer. `hashicorp/time` becomes a required provider; `terraform init -upgrade` installs it. This module doesn't expose the delay. |
| `module.boot_diag_storage_account[0].azurerm_storage_account_network_rules.this` | `boot_diag_storage_account` is set | Removed from state without being destroyed. The storage account now carries the same network rules inline, so the firewall configuration is untouched. |
| `module.boot_diag_storage_account[0].azurerm_role_assignment.cmk[0]` | `cmk_encryption_enabled = true` and a system-assigned identity | Replaced. The role *Key Vault Crypto Service Encryption User* is now scoped to the CMK key instead of the whole key vault, and the scope of a role assignment can't change in place. |
| `module.boot_diag_storage_account[0].azurerm_storage_account_customer_managed_key.this[0]` | `cmk_encryption_enabled = true` | Its arguments change from `key_vault_id` and `key_name` to `key_vault_key_id` (azurerm v5 removed the old ones). Review this resource in the plan. |
| `module.container_registry[0].azurerm_container_registry.this` | `container_registry.public_network_access_enabled = false` (the default) | In-place update: `data_endpoint_enabled` changes from `false` to `true`. The module now enables the dedicated data endpoint on private registries, which pulls over the private endpoint need. The data endpoint has its own address, so check that your private DNS has a record for it next to the registry record. This module creates no DNS zone group, so that comes from your platform DNS. Public registries are unchanged. |
| `module.recovery_services_vault[0].azurerm_role_assignment.this[0]` | `cmk_encryption_enabled = true` and `system_assigned_identity_enabled = true` (the default) | Replaced if its scope differs. It is now scoped to the CMK key's resource ID. The key the vault encrypts with doesn't change: it was already the versionless key ID. |

If the plan shows other replacements or destroys, first check that you have removed or renamed the
inputs above.
