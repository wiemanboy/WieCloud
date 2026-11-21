set -e

app_chart="./wiecloud/chart"
src_path=""
name=""
tag=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --path)
      src_path="$2"
      shift 2
      ;;
    --name)
      name="$2"
      shift 2
      ;;
    --tag)
      tag="$2"
      shift 2
      ;;
    *)
      echo "Unknown parameter: $1"
      exit 1
      ;;
  esac
done

if [[ -n "$tag" ]]; then
  tag="-$tag"
fi

missing=()
[[ -z "$src_path" ]] && missing+=("--path")
[[ -z "$name" ]] && missing+=("--name")


if [ ${#missing[@]} -ne 0 ]; then
  echo "Error: Missing required parameter(s): ${missing[*]}"
  exit 1
fi

[ "$tag" = "-" ] && tag=""

version=$( yq -otoml -p toml .package.version $src_path/kcl.mod )

echo "Setting image version ${version}${tag} for ${name}"

yq -i ".kcl.${name}.package.version = \"${version}${tag}\"" $app_chart/versions.yaml
