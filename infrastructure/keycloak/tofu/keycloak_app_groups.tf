module "app_group" {
  source   = "./modules/keycloak/group_set"
  realm_id = keycloak_realm.wiecloud.id
  name     = "app"
}

module "app_forgejo_group" {
  source    = "./modules/keycloak/group_set"
  realm_id  = keycloak_realm.wiecloud.id
  parent_id = module.app_group.id
  name      = "forgejo"
}

module "app_nextcloud_group" {
  source    = "./modules/keycloak/group_set"
  realm_id  = keycloak_realm.wiecloud.id
  parent_id = module.app_group.id
  name      = "nextcloud"
}

module "app_arrstack_group" {
  source    = "./modules/keycloak/group_set"
  realm_id  = keycloak_realm.wiecloud.id
  parent_id = module.app_group.id
  name      = "arrstack"
}
