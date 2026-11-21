import lib.kubernetes
import lib.crossplane

compose = lambda params: any {
    ctx: any = params.ctx
    cnpg: any = ctx["apiextensions.crossplane.io/environment"]["cnpg"]

    observed_xr: any = params.oxr

    # S3 credentials secret
    _desired_secret = kubernetes.external_secret(cnpg.backup.s3.secret.name, observed_xr.metadata.name, cnpg.backup.s3.secret.storeRef, [
        cnpg.backup.s3.secret.accessKey
        cnpg.backup.s3.secret.secretKey
    ])

    # CNPG
    _desired_cluster = kubernetes.cnpg_cluster(observed_xr.metadata.name, observed_xr.spec.instances, observed_xr.spec.database, observed_xr.spec.storage.size, observed_xr.spec.backup.restore, observed_xr.spec?.resources?.cnpg)

    # Object store
    _desired_object_store = kubernetes.object_store(observed_xr.metadata.name, observed_xr.spec.backup.target.bucket, cnpg.backup.s3.endpoint, {
        secret: cnpg.backup.s3.secret.name
        accessKey: cnpg.backup.s3.secret.accessKey
        secretKey: cnpg.backup.s3.secret.secretKey
    }, cnpg.backup.retention, observed_xr.spec?.resources?.barman)

    # Scheduled backup
    _desired_scheduled_backup = kubernetes.scheduled_backup(observed_xr.metadata.name, cnpg.backup.schedule) if not observed_xr.spec.backup.restore else None

    # Check readiness
    observed_resources = [value.Resource for _, value in params.ocds]
    _desired_external_secrets = crossplane.check_readiness([_desired_secret], observed_resources, crossplane.readiness.generic)
    _desired_clusters = crossplane.check_readiness([_desired_cluster], observed_resources, crossplane.readiness.generic)
    _desired_object_stores = crossplane.check_readiness([_desired_object_store], observed_resources, crossplane.readiness.true)
    _desired_scheduled_backups = crossplane.check_readiness([_desired_scheduled_backup], observed_resources, crossplane.readiness.true)

    # Update Status
    _desired_xr: {str:any} = {
        **params.dxr
    }

    items: [{str:any}] = [_desired_xr, *_desired_external_secrets, *_desired_clusters, *_desired_object_stores, *_desired_scheduled_backups]
}
