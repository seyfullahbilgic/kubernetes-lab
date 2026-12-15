#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
k=(kubectl --context kind-portfolio-advanced)
h=(helm --kube-context kind-portfolio-advanced)
retry() {
  for ((attempt=0; attempt<75; attempt++)); do
    if "$@"; then return; fi
    sleep 2
  done
  printf 'Timed out waiting for %s\n' "$*" >&2
  return 1
}
"${k[@]}" apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.31.4/manifests/calico.yaml
"${k[@]}" -n kube-system rollout status daemonset/calico-node --timeout=300s
"${k[@]}" wait node --all --for=condition=Ready --timeout=180s
"${k[@]}" -n kube-system rollout status deploy/coredns --timeout=180s
"${k[@]}" apply -f scenarios/access/resources.yaml
"${k[@]}" -n lab-access create deployment demo --image=nginx:1.28.0-alpine
"${k[@]}" -n lab-access expose deployment demo --port=80
"${k[@]}" -n lab-access rollout status deploy/demo --timeout=120s
for name in allowed denied; do
  "${k[@]}" -n lab-access run "$name" --labels="access=$name" --image=busybox:1.37.0 --command -- sleep 600
done
"${k[@]}" -n lab-access wait --for=condition=Ready pod/allowed pod/denied --timeout=120s
"${k[@]}" -n lab-access exec denied -- nslookup demo.lab-access.svc.cluster.local.
"${k[@]}" -n lab-access exec allowed -- wget -T 5 -qO /dev/null http://demo.lab-access.svc.cluster.local/
if "${k[@]}" -n lab-access exec denied -- wget -T 3 -qO /dev/null http://demo.lab-access.svc.cluster.local/; then
  echo 'NetworkPolicy unexpectedly allowed the unlabeled client' >&2; exit 1
fi
echo 'Calico NetworkPolicy allowed and denied the expected clients'
"${h[@]}" upgrade --install traefik traefik --repo https://traefik.github.io/charts --version 37.4.0 \
  -n lab-ingress --create-namespace --set service.type=ClusterIP --wait --timeout 180s
"${k[@]}" apply -f scenarios/workload/resources.yaml
"${k[@]}" apply -f scenarios/workload/extensions.yaml
"${k[@]}" -n lab-workload rollout status deployment/demo --timeout=180s
"${k[@]}" -n lab-access run ingress-client --image=curlimages/curl:8.18.0 --command -- sleep 600
"${k[@]}" -n lab-access wait --for=condition=Ready pod/ingress-client --timeout=120s
ingress_responds() {
  "${k[@]}" -n lab-access exec ingress-client -- curl -fsS --max-time 5 \
    -H 'Host: demo.example.test' http://traefik.lab-ingress.svc.cluster.local/ | grep -F 'Welcome to nginx'
}
retry ingress_responds
echo 'Ingress host route returned the nginx page'
"${h[@]}" upgrade --install metrics-server metrics-server --repo https://kubernetes-sigs.github.io/metrics-server/ \
  --version 3.13.0 -n kube-system --set 'args[0]=--kubelet-insecure-tls' --wait --timeout 180s
"${k[@]}" create namespace lab-hpa
"${k[@]}" -n lab-hpa create deployment demo --image=busybox:1.37.0 -- sh -c 'while :; do :; done'
"${k[@]}" -n lab-hpa set resources deployment/demo --requests=cpu=10m,memory=16Mi --limits=cpu=100m,memory=32Mi
"${k[@]}" -n lab-hpa rollout status deploy/demo --timeout=120s
retry "${k[@]}" -n lab-hpa top pods
"${k[@]}" apply -f scenarios/autoscaling/hpa.yaml
scaled() {
  local replicas
  replicas=$("${k[@]}" -n lab-hpa get hpa demo -o jsonpath='{.status.desiredReplicas}')
  [[ $replicas =~ ^[0-9]+$ ]] && (( replicas >= 2 ))
}
retry scaled
available() {
  local replicas
  replicas=$("${k[@]}" -n lab-hpa get deployment demo -o jsonpath='{.status.availableReplicas}')
  [[ $replicas =~ ^[0-9]+$ ]] && (( replicas >= 2 ))
}
retry available
echo 'Metrics Server supplied CPU data and HPA added available replicas'
"${k[@]}" create namespace lab-crash
"${k[@]}" -n lab-crash run failing --image=busybox:1.37.0 --command -- sh -c 'echo simulated-crash >&2; exit 42'
"${k[@]}" create namespace lab-image
"${k[@]}" -n lab-image run absent --image=nginx:this-tag-does-not-exist-lab
waiting_reason() {
  [[ $("${k[@]}" -n "$1" get pod "$2" -o jsonpath='{.status.containerStatuses[0].state.waiting.reason}') == "$3" ]]
}
last_exit_code() {
  local code
  code=$("${k[@]}" -n "$1" get pod "$2" \
    -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}') || return 1
  [[ $code == "$3" ]]
}
retry waiting_reason lab-crash failing CrashLoopBackOff
retry last_exit_code lab-crash failing 42
"${k[@]}" -n lab-crash logs failing --previous | grep -F simulated-crash
retry waiting_reason lab-image absent ImagePullBackOff
echo 'Observed CrashLoopBackOff and ImagePullBackOff'
