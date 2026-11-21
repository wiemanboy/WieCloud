set -e

src_path=""
registry=""
repository=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --path)
      src_path="$2"
      shift 2
      ;;
    --registry)
      registry="$2"
      shift 2
      ;;
    --repository)
      repository="$2"
      shift 2
      ;;
    *)
      echo "Unknown parameter: $1"
      exit 1
      ;;
  esac
done

missing=()
[[ -z "$src_path" ]] && missing+=("--path")
[[ -z "$registry" ]] && missing+=("--registry")
[[ -z "$repository" ]] && missing+=("--repository")

if [ ${#missing[@]} -ne 0 ]; then
  echo "Error: Missing required parameter(s): ${missing[*]}"
  exit 1
fi

echo "Packaging KCL code at path: ${src_path}"
cd ${src_path} || exit 1

name=$(yq -otoml -p toml ".package.name" kcl.mod)
version=$(yq -otoml -p toml ".package.version" kcl.mod)

echo "Pushing KCL src to: oci://${registry}/${repository}/${name}?tag=${version}"
kcl mod push --vendor "oci://${registry}/${repository}/${name}?tag=${version}"``
