# WieCloud

## Structure

### Repository

- `helper/`: Helper scripts for local use
- `infrastructure/`: Helm charts for infrastructure, used to keep applications running
- `applications/`: Helm charts for applications, used by end users
- `pipelines/`: CI/CD pipeline scripts
- `products/`: Helm charts and images to be reused by different components
- `wiecloud/`: Deployment chart looked at by ArgoCD to deploy the whole stack

### Charts

Charts are structured as default Helm charts:

```txt
.
chart
    ├── Chart.yaml
    ├── templates
    └── values.yaml
```

the path must be `<project>/<chart_name>/chart/`

### Images

Images are usually placed next to the chart it is used for, structured as follows:

```txt
.
├── chart
└── <image_name>
    └── image
        ├── Dockerfile
        └── Image.yaml
```

`Image.yaml` is used to define metadata about the image structured the same as a Chart.yaml, and must contain at least the following:

```yaml
name: <image_name>
version: 0.0.0
```

### KCL packages

KCL packages are usually placed next to the chart it is used for, structured as follows:

```txt
.
└── kcl
    ├── kcl.mod
    ├── kcl.mod.lock
    └── main.k
```

## Pull Requests

Pull requests should be created for merging code, by default a dev version will be build until the `Status/Ready for master` label is added, this will create a master version`

## Pipelines

There is one main pipeline and it works as follows:

1. Check for changes and create a tag
2. Use a matrix based on the changes found in the previous step to build / package and push Helm charts, Docker images and KCL packages for all the changed components
3. After all the builds have completed edit the `wiecloud/chart/versions.yaml` with the correct version and also updates the `renovate.json`

An additional pipeline is included to sync changes to GitHub. This is done via a pull based pipeline instead of a push mirror so no secrets have to be saved on the Forgejo instance

## Helper scripts

The projects includes some helper scripts to be run locally:

- `./helper/version/bump_versions.sh`: Bumps the versions of all charts and images by one patch version, useful when pipelines are edited

- `./helper/setup/setup.sh`: Sets up a minimal configuration of the cluster
