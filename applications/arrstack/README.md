# Arrstack

the media volume should look like with 1000:1000 file permissions:

```txt
.
├── downloads
│   ├── complete
│   └── incomplete
├── movies
└── tv
```

## SABnzbd

```ini
[misc]
host_whitelist = sabnzbd.wieman.cloud,
[servers]
[[news.eweka.nl]]
name = news.eweka.nl
displayname = news.eweka.nl
host = news.eweka.nl
port = 563
timeout = 60
username = <eweka_username>
password = <eweka_password>
connections = 16
ssl = 1
ssl_verify = 3
ssl_ciphers = ""
enable = 1
required = 0
optional = 0
pipelining_requests = 2
retention = 0
expire_date = ""
quota = ""
usage_at_start = 0
priority = 0
notes = ""
[categories]
[[*]]
name = *
order = 0
pp = 3
script = None
dir = ""
newzbin = ""
priority = 0
[[prowlarr]]
name = prowlarr
order = 5
pp = ""
script = Default
dir = ""
newzbin = ""
priority = -100
[[tv]]
name = tv
order = 6
pp = ""
script = Default
dir = ""
newzbin = ""
priority = -100
[[movies]]
name = movies
order = 7
pp = ""
script = Default
dir = ""
newzbin = ""
priority = -100
```

## Prowlarr

1. `Indexers > Add Indexer > NZBGeek > fill in API key`
2. `Settings > Download clients > +`
  Host: `sabnzbd.arrstack.svc.cluster.local`
  Api key: In SABnzbd app `config > General > Security > API key`
3. `Settings > Apps > +`
  Prowlarr Server: <http://prowlarr.arrstack.svc.cluster.local:9696>
  Radarr Server: <http://radarr.arrstack.svc.cluster.local:7878>
  Sonarr Server: <http://sonarr.arrstack.svc.cluster.local:8989>
  Radarr / Sonarr Api key: In Radarr / Sonarr ``

## Sonarr

1. `Settings > Download clients > +`
  Host: `sabnzbd.arrstack.svc.cluster.local`
  Api key: In SABnzbd app `config > General > Security > API key`
2. Add Root Folder `/media/tv` under `Settings > Media Management > Root Folders`

## Radarr

1. `Settings > Download clients > +`
  Host: `sabnzbd.arrstack.svc.cluster.local`
  Api key: In SABnzbd app `config > General > Security > API key`
2. Add Root Folder `/media/movies` under `Settings > Media Management > Root Folders`

## Jellyfin

1. Configure libraries
2. Follow install instructions for oidc: <https://github.com/aussierk/jellyfin-plugin-oidc#installation>
3. Change `Role Claim path` to `groups` under `OIDC RBAC Configuration > Providers > Claim mapping`
4. Add Role Mapping for `/app/arrstack/admin` and `/app/arrstack/user` under `OIDC RBAC Configuration > Role Mappings`
5. Hide local login under `OIDC RBAC Configuration > General > Login page > Hide the Username/Password Form on the Login Page`

## Seerr

1. Login with Jellyfin admin
2. Configure Jellyfin on startup
3. Configure Sonarr / Radarr under `Settings > Services` with the same values as in Prowlarr
4. For oidc overwrite the below json in `/app/config/settings.json`
5. Login as OIDC user
6. With Jellyfin admin give OIDC user admin permissions `Users > Edit > Permissions`
7. Disable Jellyfin logins `Settings > Users > Login Methods > Enable Jellyfin Sign-In`

```json
{
"main": {
  "oidcLogin": true,
},
"oidc": {
  "providers": [
  {
    "slug": "keycloak",
    "name": "Keycloak",
    "issuerUrl": "https://keycloak.wieman.cloud/realms/wiecloud",
    "clientId": "seerr",
    "clientSecret": "<client secret>",
    "logo": "https://keycloak.wieman.cloud/resources/vkm3c/login/keycloak.v2/img/favicon.ico",
    "newUserLogin": true
  }
  ]
},
}
  ```
