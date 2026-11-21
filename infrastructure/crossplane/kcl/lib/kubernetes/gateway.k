import schemas.kubernetes

httproute: (str, str, [str], kubernetes.ParentRef, kubernetes.BackendRef) -> {str:any} = lambda {
    name: str,
    xr_name: str,
    hostnames: [str],
    parent_ref: kubernetes.ParentRef,
    backend_ref: kubernetes.BackendRef,
} -> any {
    {
        apiVersion: "gateway.networking.k8s.io/v1"
        kind: "HTTPRoute"
        metadata: metadata(name, xr_name, "httproute", {})
        spec: {
            parentRefs: [parent_ref]
            hostnames: hostnames
            rules: [{
                matches: [{
                    path: {
                        type: "PathPrefix"
                        value: "/"
                    }
                }]
                backendRefs: [backend_ref]
            }]
        }
    }
}
