set -e

src_path=""
tag=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --path)
      src_path="$2"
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

if [ ${#missing[@]} -ne 0 ]; then
  echo "Error: Missing required parameter(s): ${missing[*]}"
  exit 1
fi

echo "Packaging KCL code at path: ${src_path}"
cd ${src_path} || exit 1

yq -otoml -p toml -i ".package.version = .package.version + \"$tag\"" kcl.mod

echo
echo "Linting KCL src..."
kcl lint . || exit 1

kcl mod pkg --vendor --target "./"
