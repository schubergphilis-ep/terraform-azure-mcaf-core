# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [2.0.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v1.0.0...v2.0.0) (2026-12-02)


### ⚠ BREAKING CHANGES

* `container_registry.enable_trust_policy` is removed and `container_registry.georeplications[*].regional_endpoint_enabled` is renamed to `global_endpoint_routing_enabled`. Terraform does not error on the old names, so check your configuration for them.

### 🚀 Features

* support azurerm v5 and bump all child module calls ([#11](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/11)) ([93999c9](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/93999c91e6e35f1bb4c8c145e2cf800ad62d0b48))

## [1.0.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.7.2...v1.0.0) (2026-08-04)


### ⚠ BREAKING CHANGES

* update storage account module module to 1.0.0 ([#8](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/8))
* update keyvault module module to 1.1.1 ([#7](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/7))
* update container_registry module to 0.2.2 ([#6](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/6))

### 🚀 Features

* update container_registry module to 0.2.2 ([#6](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/6)) ([5b8bbb2](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/5b8bbb2610fc972732ed9b74465f5fbf43489aa3))
* update keyvault module module to 1.1.1 ([#7](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/7)) ([9cc820e](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/9cc820e2107f1b507ce810cae489b482637fbcc0))
* update storage account module module to 1.0.0 ([#8](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/8)) ([b566be5](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/b566be5afcd10d461b2683e658adcfea2027a700))


### 🐛 Fixes

* update to storage account v2.0.0 and fix bug of not being able to deploy core with boot diag SA ([#10](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/10)) ([742484a](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/742484a83bea1a0d7dc0251a167e1e3ec1e83616))

## [0.7.2](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.7.1...v0.7.2) (2026-07-09)


### 🐛 Fixes

* migrate MCAF module sources ([#3](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/issues/3)) ([c3acb6c](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/c3acb6cbfb1135276dafdb0dc3ec088a8f673630))

## [0.7.1](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.7.0...v0.7.1) (2026-05-06)


### 🐛 Fixes

* Fix key_vault.network_bypass not being used by module and change default to prevent behavior change ([#16](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/16)) ([905411d](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/905411da1e54404895a56e670fb362729d61e908))

## [0.7.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.6.0...v0.7.0) (2025-03-20)


### 🚀 Features

* Add missing parameters & fix non-cmk ([#14](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/14)) ([479849f](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/479849f4baefd19dcc6b8f3706095f6f15e64e8e))
* Add missing parameters & fix non-cmk ([#14](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/14)) ([479849f](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/479849f4baefd19dcc6b8f3706095f6f15e64e8e))

## [0.6.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.5.1...v0.6.0) (2025-03-17)


### 🚀 Features

* Add acr ([#13](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/13)) ([6dea421](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/6dea4214361a42c35e287031f2a02c9bcb611bc3))

## [0.5.1](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.5.0...v0.5.1) (2025-03-04)


### 🚀 Features

* add resource specific tags for sta and rsv ([#12](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/12)) ([0d49a35](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/0d49a3542b39ae559455a829e51798a19b49dc6b))

## [0.5.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.4.0...v0.5.0) (2025-03-03)


### 🚀 Features

* enhancement: Added Resource Group ID to outputs ([#11](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/11)) ([b019920](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/b01992073ecad4d3f23bb8cd9ea5123cf042f517))

## [0.4.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.3.0...v0.4.0) (2025-02-27)


### 🚀 Features

* update recovery services vault version to v0.3.0 ([#10](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/10)) ([3f79bef](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/3f79bef2ad22b72b62bbda65d68d0d6d214ebd08))

## [0.3.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.2.0...v0.3.0) (2025-02-13)


### 🚀 Features

* enhancement: adding recovery services vault and boot diagnostics ([#9](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/9)) ([7a8f797](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/7a8f797ba42a671eaafc69b8471456d9af353bd1))
* Add optional boot diag sta ([#7](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/7)) ([27a0afe](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/27a0afe2030228df9ea1db9a615eb164f2cadb59))
* Add azurerm recovery vault ([#6](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/6)) ([3f23462](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/3f234622f3d81fe8beda0ee3867322d894569e0d))

## [0.2.0](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.1.1...v0.2.0) (2024-12-12)


### 🚀 Features

* update keyvault version ([#4](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/4)) ([54bc30d](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/54bc30d97b622acc47d69bf704f39d337b03796c))

## [0.1.1](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/compare/v0.1.0...v0.1.1) (2024-11-15)


### 🐛 Fixes

* fix output ([#3](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/3)) ([6dd2787](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/6dd278719a80d2291c1b17bd7157076219e420ed))

## 0.1.0 (2024-11-15)


### 🚀 Features

* add initial core implementation ([#1](https://github.com/schubergphilis/terraform-azure-mcaf-core/pull/1)) ([a1a7bce](https://github.com/schubergphilis-ep/terraform-azure-mcaf-core/commit/a1a7bce52b1cf8ec4cd2f445adfe586a2008d3fe))
