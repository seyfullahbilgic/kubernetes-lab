#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
context=kind-portfolio-ci
kubectl --context "$context" apply -f scenarios/workload/resources.yaml
kubectl --context "$context" apply -f scenarios/workload/secret-template.yaml
kubectl --context "$context" apply -f scenarios/workload/extensions.yaml
kubectl --context "$context" -n lab-workload rollout status deploy/demo --timeout=180s
test "$(kubectl --context "$context" -n lab-workload get pvc demo-data -o jsonpath='{.status.phase}')" = Bound
kubectl --context "$context" -n lab-workload exec deploy/demo -- wget -qO /dev/null http://demo
kubectl --context "$context" -n lab-workload set env deploy/demo REVISION=second
kubectl --context "$context" -n lab-workload rollout status deploy/demo --timeout=120s
kubectl --context "$context" -n lab-workload rollout undo deploy/demo
kubectl --context "$context" -n lab-workload rollout status deploy/demo --timeout=120s
test -z "$(kubectl --context "$context" -n lab-workload get deploy/demo -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="REVISION")].value}')"
kubectl --context "$context" apply -f scenarios/access/resources.yaml
kubectl --context "$context" auth can-i list pods -n lab-access --as=system:serviceaccount:lab-access:pod-reader
if kubectl --context "$context" auth can-i get secrets -n lab-access --as=system:serviceaccount:lab-access:pod-reader; then
  printf 'Pod reader unexpectedly has access to secrets\n' >&2
  exit 1
fi
# A namespace-scoped RoleBinding must not grant access to another namespace.
cross_namespace_status=0
cross_namespace_answer=$(kubectl --context "$context" auth can-i list pods \
  -n lab-workload --as=system:serviceaccount:lab-access:pod-reader) || cross_namespace_status=$?
if [[ "$cross_namespace_status" -ne 1 || "$cross_namespace_answer" != no ]]; then
  printf 'Expected RBAC denial in lab-workload (got status=%s, answer=%s)\n' \
    "$cross_namespace_status" "$cross_namespace_answer" >&2
  exit 1
fi
echo 'Pod reader is limited to its own namespace'
helm --kube-context "$context" upgrade --install demo scenarios/helm/chart --namespace lab-helm --create-namespace --wait --timeout 2m
helm --kube-context "$context" uninstall demo -n lab-helm
