import lib.kubernetes
import lib.crossplane

compose = lambda params: any {
    ctx: any = params.ctx
    seaweedfs: any = ctx["apiextensions.crossplane.io/environment"]["seaweedfs"]
    network: any = ctx["apiextensions.crossplane.io/environment"]["network"]

    observed_xr: any = params.oxr

    # Password generator
    _desired_password_generator = kubernetes.password_generator("${observed_xr.spec.secret.name}-generator", observed_xr.metadata.name)

    # S3 credentials external secrets
    _desired_s3_credentials = kubernetes.s3_credentials_external_Secret(observed_xr.spec.secret.name, observed_xr.metadata.name, "${observed_xr.spec.secret.name}-generator")

    # S3 credentials secret store
    _desired_secret_store = kubernetes.secret_store(observed_xr.spec.secret.store.name, observed_xr.metadata.name, observed_xr.metadata.namespace)

    _desired_secret_store_rbac = kubernetes.secret_store_rbac(observed_xr.spec.secret.store.name, observed_xr.metadata.name, observed_xr.metadata.namespace, observed_xr.spec.secret.name)

    # S3 credentials config
    _desired_s3_credentials_config = kubernetes.s3_config_external_secret("${observed_xr.spec.secret.name}-config", observed_xr.metadata.name, observed_xr.spec.secret.store.name, observed_xr.spec.secret.name)

    # Seaweedfs
    _desired_seaweed = kubernetes.seaweedfs(observed_xr.metadata.name, seaweedfs.image, observed_xr.spec.master, observed_xr.spec.volume, observed_xr.spec.filer, "${observed_xr.spec.secret.name}-config")

    # HTTPRoute
    _desired_httproute = kubernetes.httproute(observed_xr.metadata.name, observed_xr.metadata.name, [observed_xr.spec.endpoint], {
        name: network.gateway.name
        sectionName: network.gateway.sectionName
        namespace: network.gateway.namespace
    }, {
        name: "${observed_xr.metadata.name}-filer"
        namespace: observed_xr.metadata.namespace
        port: 8333
    })

    # Replicator
    _desired_replicator = kubernetes.replicator("${observed_xr.metadata.name}-replicator", observed_xr.metadata.name, seaweedfs.image, observed_xr.spec.replicator.resources) if observed_xr.spec.replicator.enabled else Undefined

    _desired_replicator_config = kubernetes.replicator_config("${observed_xr.metadata.name}-replicator", observed_xr.metadata.name) if observed_xr.spec.replicator.enabled else Undefined

    _desired_replicator_pvc = kubernetes.replicator_pvc("${observed_xr.metadata.name}-replicator", observed_xr.metadata.name, observed_xr.spec.replicator.storage) if observed_xr.spec.replicator.enabled else Undefined

    # Check readiness
    observed_resources = [value.Resource for _, value in params.ocds]
    _desired_ready_resources = crossplane.check_readiness([_desired_password_generator, _desired_replicator_config, *_desired_secret_store_rbac], observed_resources, crossplane.readiness.true)
    _desired_generic_resources = crossplane.check_readiness([_desired_s3_credentials, _desired_s3_credentials_config, _desired_secret_store, _desired_seaweed], observed_resources, crossplane.readiness.generic)

    _desired_pvcs = crossplane.check_readiness([_desired_replicator_pvc], observed_resources, crossplane.readiness.pvc)
    _desired_deployments = crossplane.check_readiness([_desired_replicator], observed_resources, crossplane.readiness.deployment)
    _desired_httproutes = crossplane.check_readiness([_desired_httproute], observed_resources, crossplane.readiness.httproute)

    # Update Status
    _desired_xr: {str:any} = {
        **params.dxr
    }

    items: [{str:any}] = [_desired_xr, *_desired_ready_resources, *_desired_generic_resources, *_desired_pvcs, *_desired_deployments, *_desired_httproutes]
}
