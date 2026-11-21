import schemas.kubernetes

cnpg_cluster: (str, int, str, str, bool, kubernetes.Resources) -> {str:any} = lambda {
    xr_name: str,
    instances: int,
    database: str,
    storage_size: str,
    restore_enabled: bool,
    resources: kubernetes.Resources,
} -> any {
    {
        apiVersion: "postgresql.cnpg.io/v1"
        kind: "Cluster"
        metadata: metadata(xr_name, xr_name, "cluster", {})
        spec: {
            instances: instances
            bootstrap: {
                recovery: {
                    database: database
                    source: "source"
                }
            } if restore_enabled else {
                initdb: {
                    database: database
                    owner: database
                }
            }
            storage.size: storage_size
            plugins: [
                {
                    name: "barman-cloud.cloudnative-pg.io"
                    isWALArchiver: True
                    parameters.barmanObjectName: "cnpg-backup-s3"
                }
            ] if not restore_enabled else []
            externalClusters: [
                {
                    name: "source"
                    plugin: {
                        name: "barman-cloud.cloudnative-pg.io"
                        parameters: {
                            barmanObjectName: "cnpg-backup-s3"
                            serverName: xr_name
                        }
                    }
                }
            ] if restore_enabled else []
            resources: resources
        }
    }
}

object_store: (str, str, str, kubernetes.S3Credentials, str, kubernetes.Resources) -> {str:any} = lambda {
    xr_name: str,
    bucket: str,
    endpoint: str,
    s3_credentials: kubernetes.S3Credentials,
    retention: str,
    resources: kubernetes.Resources,
} -> any {
    {
        apiVersion: "barmancloud.cnpg.io/v1"
        kind: "ObjectStore"
        metadata: metadata("cnpg-backup-s3", xr_name, "objectstore", {})
        spec: {
            configuration: {
                destinationPath: "s3://${bucket}/"
                endpointURL: endpoint
                s3Credentials: {
                    accessKeyId: {
                        name: s3_credentials.secret
                        key: s3_credentials.accessKey
                    }
                    secretAccessKey: {
                        name: s3_credentials.secret
                        key: s3_credentials.secretKey
                    }
                }
                wal.compression: "gzip"
            }
            retentionPolicy: retention
            instanceSidecarConfiguration.resources: resources
        }
    }
}

scheduled_backup: (str, str) -> {str:any} = lambda xr_name: str, schedule: str {
    {
        apiVersion: "postgresql.cnpg.io/v1"
        kind: "ScheduledBackup"
        metadata: metadata("backup", xr_name, "scheduledbackup", {})
        spec: {
            immediate: True
            schedule: schedule
            backupOwnerReference: "self"
            cluster.name: xr_name
            method: "plugin"
            pluginConfiguration: {
                name: "barman-cloud.cloudnative-pg.io"
                parameters.barmanObjectName: "cnpg-backup-s3"
            }
        }
    }
}
