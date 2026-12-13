set -o pipefail

echo "Starting longhorn health check"

while true; do
  if ! unhealthy=$(kubectl get volumes.longhorn.io -A -o yaml \
    | yq '.items[]
          | select(.status.state == "attached" and .status.robustness != "healthy")
          | [.metadata.namespace, .metadata.name, .status.robustness]
          | @tsv'); then
    echo "kubectl/yq failed, retrying..."
    sleep 60
    continue
  fi

  if [ -z "$unhealthy" ]; then
    echo "All attached volumes are healthy"
    break
  fi

  echo "Still waiting on:"
  echo "$unhealthy" | while IFS="$(printf '\t')" read -r ns name robustness; do
    echo "$ns/$name is $robustness"
  done

  sleep 60
done
