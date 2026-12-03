resource "random_password" "jarno_wieman_password" {
  length = 20
}

resource "keycloak_user" "jarno_wieman" {
  realm_id       = keycloak_realm.wiecloud.id
  username       = "jarno_wieman"
  first_name     = "Jarno"
  last_name      = "Wieman"
  email          = "jarno.wieman@wieman.cloud"
  email_verified = true
  enabled        = true

  initial_password {
    value     = random_password.jarno_wieman_password.result
    temporary = true
  }

  required_actions = [
    "UPDATE_PASSWORD",
    "CONFIGURE_TOTP",
  ]

  lifecycle {
    ignore_changes = [
      required_actions
    ]
  }
}

resource "random_password" "jarno_vienna_shared_password" {
  length = 20
}

resource "keycloak_user" "jarno_vienna_shared" {
  realm_id       = keycloak_realm.wiecloud.id
  username       = "jarno_vienna_shared"
  first_name     = "Jarno_Vienna"
  last_name      = "Shared"
  email          = "jarno_vienna.shared@wieman.cloud"
  email_verified = true
  enabled        = true

  initial_password {
    value     = random_password.jarno_vienna_shared_password.result
    temporary = true
  }

  required_actions = [
    "UPDATE_PASSWORD",
    "CONFIGURE_TOTP",
  ]

  lifecycle {
    ignore_changes = [
      required_actions
    ]
  }
}

resource "random_password" "vienna_babetti_password" {
  length = 20
}

resource "keycloak_user" "vienna_babetti" {
  realm_id       = keycloak_realm.wiecloud.id
  username       = "vienna_babetti"
  first_name     = "Vienna"
  last_name      = "Babetti"
  email          = "vienna.babetti@wieman.cloud"
  email_verified = true
  enabled        = true

  initial_password {
    value     = random_password.vienna_babetti_password.result
    temporary = true
  }

  required_actions = [
    "UPDATE_PASSWORD",
    "CONFIGURE_TOTP",
  ]

  lifecycle {
    ignore_changes = [
      required_actions
    ]
  }
}

module "super_admin_memberships" {
  source = "./modules/keycloak/groups_memberships"

  realm_id = keycloak_realm.wiecloud.id
  groups = [
    module.app_group.child_groups.admin.id,
    module.app_arrstack_group.child_groups.admin.id,
    module.app_forgejo_group.child_groups.admin.id,
    module.app_nextcloud_group.child_groups.admin.id,

    module.infra_group.child_groups.admin.id,
    module.infra_argocd_group.child_groups.admin.id,
    module.infra_grafana_group.child_groups.admin.id,
    module.infra_harbor_group.child_groups.admin.id,
    module.infra_keycloak_group.child_groups.admin.id,
    module.infra_longhorn_group.child_groups.admin.id,
    module.infra_kubernetes_group.child_groups.admin.id,
  ]

  members = [keycloak_user.jarno_wieman.id]
}

module "super_user_memberships" {
  source = "./modules/keycloak/groups_memberships"

  realm_id = keycloak_realm.wiecloud.id
  groups = [
    module.app_group.child_groups.user.id,
    module.app_forgejo_group.child_groups.user.id,
    module.app_nextcloud_group.child_groups.user.id,

    module.infra_group.child_groups.user.id,
    module.infra_argocd_group.child_groups.user.id,
    module.infra_grafana_group.child_groups.user.id,
    module.infra_harbor_group.child_groups.user.id,
    module.infra_keycloak_group.child_groups.user.id,
    module.infra_longhorn_group.child_groups.user.id,
    module.infra_kubernetes_group.child_groups.user.id,
  ]

  members = [keycloak_user.jarno_wieman.id]
}

module "media_user_memberships" {
  source = "./modules/keycloak/groups_memberships"

  realm_id = keycloak_realm.wiecloud.id
  groups = [
    module.app_arrstack_group.child_groups.user.id,
    module.app_nextcloud_group.child_groups.user.id,
  ]

  members = [
    keycloak_user.jarno_vienna_shared.id,
    keycloak_user.vienna_babetti.id,
  ]
}
