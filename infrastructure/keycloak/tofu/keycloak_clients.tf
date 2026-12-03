resource "keycloak_openid_client_scope" "client_scope" {
  realm_id = keycloak_realm.wiecloud.id
  name     = "groups"
}

resource "keycloak_openid_group_membership_protocol_mapper" "group_membership_mapper" {
  realm_id        = keycloak_realm.wiecloud.id
  client_scope_id = keycloak_openid_client_scope.client_scope.id
  name            = "group-membership-mapper"

  claim_name = "groups"
}

// Infrastructure

module "argocd_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "argocd"
  namespace   = "argocd"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://argo.${var.hostname}"
    base     = "https://argo.${var.hostname}/applications"
    redirect = ["https://argo.${var.hostname}/auth/callback"]
  }
}

module "grafana_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "grafana"
  namespace   = "prometheus"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://grafana.${var.hostname}"
    redirect = ["https://grafana.${var.hostname}/login/generic_oauth"]
  }
}

module "kubeapi_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "kubeapi"
  access_type = "PUBLIC"

  urls = {
    root = "http://localhost:8000"
    redirect = [
      "http://localhost:8000",
      "http://127.0.0.1:8000"
    ]
  }
}

module "longhorn_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "longhorn"
  namespace   = "longhorn-system"
  secret_key  = "client-secret"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://longhorn.${var.hostname}"
    redirect = ["https://longhorn.${var.hostname}/oauth2/callback"]
  }
}

// Applications

module "forgejo_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "forgejo"
  namespace   = "forgejo"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://forgejo.${var.hostname}"
    redirect = ["https://forgejo.${var.hostname}/user/oauth2/Keycloak/callback"]
  }
}

module "harbor_client" {
	  source   = "./modules/keycloak/client"
	  realm_id = keycloak_realm.wiecloud.id

	  name        = "harbor"
	  namespace   = "harbor"
	  access_type = "CONFIDENTIAL"

	  urls = {
	    root     = "https://harbor.${var.hostname}"
	    redirect = ["https://harbor.${var.hostname}/c/oidc/callback"]
	  }
	}

module "nextcloud_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "nextcloud"
  namespace   = "nextcloud"
  access_type = "CONFIDENTIAL"

  urls = {
    root                 = "https://next.${var.hostname}"
    redirect             = ["https://next.${var.hostname}/apps/user_oidc/code"]
    post_logout_redirect = ["https://next.${var.hostname}/"]
  }
}

// Arrstack

module "jellyfin_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "jellyfin"
  namespace   = "arrstack"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://jellyfin.${var.hostname}"
    redirect = ["https://jellyfin.${var.hostname}/sso/OIDC/Callback/keycloak"]
  }
}

module "prowlarr_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "prowlarr"
  namespace   = "arrstack"
  secret_key  = "client-secret"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://prowlarr.${var.hostname}"
    redirect = ["https://prowlarr.${var.hostname}/oauth2/callback"]
  }
}

module "radarr_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "radarr"
  namespace   = "arrstack"
  secret_key  = "client-secret"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://radarr.${var.hostname}"
    redirect = ["https://radarr.${var.hostname}/oauth2/callback"]
  }
}

module "sabnzbd_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "sabnzbd"
  namespace   = "arrstack"
  secret_key  = "client-secret"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://sabnzbd.${var.hostname}"
    redirect = ["https://sabnzbd.${var.hostname}/oauth2/callback"]
  }
}

module "seerr_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "seerr"
  namespace   = "arrstack"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://seerr.${var.hostname}"
    redirect = ["https://seerr.${var.hostname}/login"]
  }
}

module "sonarr_client" {
  source   = "./modules/keycloak/client"
  realm_id = keycloak_realm.wiecloud.id

  name        = "sonarr"
  namespace   = "arrstack"
  secret_key  = "client-secret"
  access_type = "CONFIDENTIAL"

  urls = {
    root     = "https://sonarr.${var.hostname}"
    redirect = ["https://sonarr.${var.hostname}/oauth2/callback"]
  }
}
