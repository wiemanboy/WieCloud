import lib.utils
import schemas.kubernetes

external_secret: (str, str, kubernetes.StoreRef, [str]) -> {str:any} = lambda name: str, xr_name: str, store_ref: kubernetes.StoreRef, secrets: [str] {
    dashed_name = utils.dash_name(name)
    {
        apiVersion: "external-secrets.io/v1"
        kind: "ExternalSecret"
        metadata: metadata(dashed_name, xr_name, "externalsecret", {})
        spec: {
            secretStoreRef: {
                kind: store_ref.kind
                name: store_ref.name
            }
            target: {
                name: dashed_name
            }
            data: [{
                secretKey: secret
                remoteRef: {
                    key: name
                    property: secret
                }
            } for secret in secrets]
        }
    }
}

password_generator: (str, str) -> {str:any} = lambda name: str, xr_name: str {
    {
        apiVersion: "generators.external-secrets.io/v1alpha1"
        kind: "Password"
        metadata: metadata(name, xr_name, "password", {})
        spec: {
            length: 42
            symbolCharacters: ""
            symbols: 0
        }
    }
}

secret_store: (str, str, str) -> {str:any} = lambda name: str, xr_name: str, namespace: str {
    {
        apiVersion: "external-secrets.io/v1"
        kind: "SecretStore"
        metadata: metadata(name, xr_name, "secretstore", {})
        spec: {
            provider: {
                kubernetes: {
                    remoteNamespace: namespace
                    server: {
                        url: "https://kubernetes.default.svc"
                        caProvider: {
                            type: "ConfigMap"
                            name: "kube-root-ca.crt"
                            key: "ca.crt"
                        }
                    }
                    auth: {
                        serviceAccount: {
                            name: name
                            namespace: namespace
                        }
                    }
                }
            }
        }
    }
}

secret_store_rbac: (str, str, str, str) -> [{str:any}] = lambda name: str, xr_name: str, namespace: str, secret_name: str {
    [
        {
            apiVersion: "v1"
            kind: "ServiceAccount"
            metadata: metadata(name, xr_name, "serviceaccount", {})
        }
        {
            apiVersion: "rbac.authorization.k8s.io/v1"
            kind: "Role"
            metadata: metadata(name, xr_name, "role", {})
            rules: [{
                apiGroups: [""]
                resources: ["secrets"]
                resourceNames: [secret_name]
                verbs: ["get", "list", "watch"]
            }]
        }
        {
            apiVersion: "rbac.authorization.k8s.io/v1"
            kind: "RoleBinding"
            metadata: metadata(name, xr_name, "rolebinding", {})
            subjects: [{
                kind: "ServiceAccount"
                name: name
                namespace: namespace
            }]
            roleRef: {
                apiGroup: "rbac.authorization.k8s.io"
                kind: "Role"
                name: name
            }
        }
    ]
}
