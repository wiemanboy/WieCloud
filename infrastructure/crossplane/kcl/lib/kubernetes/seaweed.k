import json
import schemas.kubernetes

seaweedfs: (str, str, kubernetes.Master, kubernetes.Volume, kubernetes.Filer, str) -> {str:any} = lambda {
    xr_name: str,
    image: str,
    master: kubernetes.Master,
    volume: kubernetes.Volume,
    filer: kubernetes.Filer,
    secret_name: str,
} -> any {
    {
        apiVersion: "seaweed.seaweedfs.com/v1"
        kind: "Seaweed"
        metadata: metadata(xr_name, xr_name, "seaweed", {})
        spec: {
            image: image
            master: {
                replicas: master.replicas
                volumeSizeLimitMB: 1024
                **master.resources
            }
            volume: {
                replicas: volume.replicas
                kind: "StatefulSet"
                limits: volume?.resources?.limits
                requests: {
                    storage: volume.storage
                    cpu: volume?.resources?.requests?.cpu
                    memory: volume?.resources?.requests?.memory
                }
            }
            filer: {
                replicas: volume.replicas
                persistence: {
                    enabled: True
                    resources.requests.storage: filer.storage
                }
                s3: {
                    enabled: True
                    configSecret: {
                        name: secret_name
                        key: "seaweedfs_s3_config.json"
                    }
                }
                config: """
        [leveldb2]
        enabled = true
        dir = "/data/filerldb2"
        """
                **filer.resources
            }
        }
    }
}

replicator: (str, str, str, kubernetes.Resources) -> {str:any} = lambda {
    replicator_name: str,
    xr_name: str,
    image: str,
    resources: kubernetes.Resources,
} -> any {
    {
        apiVersion: "apps/v1"
        kind: "Deployment"
        metadata: metadata(replicator_name, xr_name, "deployment", {})
        spec: {
            replicas: 1
            selector.matchLabels = {"wieman.cloud/s3.replicator" = replicator_name}
            template: {
                metadata.labels: {"wieman.cloud/s3.replicator" = replicator_name}
                spec: {
                    containers: [{
                        name: "seaweedfs-replicator"
                        image: image
                        command: ["weed", "filer.backup", "-filer=${xr_name}-filer:8888"]
                        volumeMounts: [
                            {
                                name: "backup"
                                mountPath: "/backup"
                            }
                            {
                                name: "config"
                                mountPath: "/etc/seaweedfs"
                            }
                        ]
                        resources: resources
                    }]
                    volumes: [
                        {
                            name: "backup"
                            persistentVolumeClaim.claimName: replicator_name
                        }
                        {
                            name: "config"
                            configMap.name: "${replicator_name}-config"
                        }
                    ]
                }
            }
        }
    }
}

replicator_config: (str, str) -> {str:any} = lambda replicator_name: str, xr_name: str {
    {
        apiVersion: "v1"
        kind: "ConfigMap"
        metadata: metadata("${replicator_name}-config", xr_name, "configmap", {})
        data: {
            "replication.toml": """
        [sink.local]
        enabled = true
        directory = "/backup"
        is_incremental = false
        """
        }
    }
}

replicator_pvc: (str, str, str) -> {str:any} = lambda replicator_name: str, xr_name: str, storage: str {
    {
        apiVersion: "v1"
        kind: "PersistentVolumeClaim"
        metadata: metadata(replicator_name, xr_name, "persistentvolumeclaim", {
            "k8up.io/backup" = "true"
        })
        spec: {
            accessModes: ["ReadWriteOnce"]
            resources: {
                requests: {
                    storage: storage
                }
            }
        }
    }
}

s3_credentials_external_Secret: (str, str, str) -> {str:any} = lambda name: str, xr_name: str, generator_name: str {
    {
        apiVersion: "external-secrets.io/v1"
        kind: "ExternalSecret"
        metadata: metadata(name, xr_name, "externalsecret", {})
        spec: {
            refreshInterval: "0s"
            target: {
                name: name
            }
            dataFrom: [{
                sourceRef: {
                    generatorRef: {
                        apiVersion: "generators.external-secrets.io/v1alpha1"
                        kind: "Password"
                        name: generator_name
                    }
                }
                rewrite: [{
                    regexp: {
                        source: "(.*)"
                        target: key
                    }
                }]
            } for key in ["accessKey", "secretKey"]]
        }
    }
}

s3_config_external_secret: (str, str, str, str) -> {str:any} = lambda name: str, xr_name: str, store_name: str, secret_name: str {
    {
        apiVersion: "external-secrets.io/v1"
        kind: "ExternalSecret"
        metadata: metadata(name, xr_name, "externalsecret", {})
        spec: {
            secretStoreRef = {
                kind = "SecretStore"
                name = store_name
            }
            target: {
                name: name
                template: {
                    engineVersion: "v2"
                    data: {
                        "seaweedfs_s3_config.json": json.encode({
                            identities: [{
                                name: "admin"
                                actions: ["Admin"]
                                credentials: [{
                                    accessKey: "{{ .accessKey }}"
                                    secretKey: "{{ .secretKey }}"
                                }]
                            }]
                        })
                    }
                }
            }
            data: [{
                secretKey: target
                remoteRef: {
                    key: secret_name
                    property: target
                }
            } for target in ["accessKey", "secretKey"]]
        }
    }
}
