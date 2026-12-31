# RBAC and NetworkPolicy

Use a CNI that implements NetworkPolicy and a cluster account allowed to impersonate the lab ServiceAccount. Allowed clients carry the `access=allowed` label.

```sh
kubectl apply -f scenarios/access/resources.yaml
kubectl auth can-i list pods -n lab-access --as=system:serviceaccount:lab-access:pod-reader
kubectl auth can-i get secrets -n lab-access --as=system:serviceaccount:lab-access:pod-reader
kubectl -n lab-access run demo --image=nginx:1.28.0-alpine --labels=app=demo
kubectl -n lab-access expose pod demo --port=80
kubectl -n lab-access wait --for=condition=Ready pod/demo --timeout=90s
kubectl -n lab-access run allowed --labels=access=allowed --image=busybox:1.37.0 --command -- sleep 600
kubectl -n lab-access run denied --labels=access=denied --image=busybox:1.37.0 --command -- sleep 600
kubectl -n lab-access wait --for=condition=Ready pod/allowed pod/denied --timeout=120s
```

Expect `yes` for pods and `no` for secrets.

## Verify namespace-scoped permissions

The `pod-reader` Role and RoleBinding grant `get`, `list` and `watch` on Pods in `lab-access` only. They do not grant Secret access or Pod access in another namespace.

With the lab resources applied, repeat the authorization check against an existing namespace outside `lab-access`. Use `default` for this standalone exercise, or `lab-workload` if you have already deployed the workload scenario.

```sh
target_namespace=default
status=0
answer=$(kubectl auth can-i list pods -n "$target_namespace" \
  --as=system:serviceaccount:lab-access:pod-reader) || status=$?
printf 'answer=%s exit=%s\n' "$answer" "$status"
```

Expect `answer=no exit=1`. A nonzero exit code on its own is not proof of RBAC denial: an unreachable API server or a failed impersonation request can also fail. If the answer is `yes`, inspect other RoleBindings in the target namespace and ClusterRoleBindings that could grant access. If the answer is missing or the command returns an error, check the cluster context, API connectivity and impersonation permissions before drawing a conclusion.

The smoke test (`tests/cluster-smoke.sh`) performs this check against `lab-workload` and requires both the explicit `no` response and exit status 1.

## Distinguish DNS resolution from HTTP access

Run these checks while both client Pods are ready. Replace `cluster.local` if your cluster uses a different DNS suffix.

```sh
kubectl -n lab-access get svc demo
kubectl -n lab-access exec denied -- nslookup demo.lab-access.svc.cluster.local.
kubectl -n lab-access exec allowed -- wget -T 5 -qO- http://demo.lab-access.svc.cluster.local/
kubectl -n lab-access exec denied -- wget -T 3 -qO- http://demo.lab-access.svc.cluster.local/
```

Expect the DNS lookup from the denied client to return the Service ClusterIP. HTTP from the allowed client returns the nginx page, but HTTP from the denied client should time out or fail with a nonzero exit status. The policies restrict ingress to the workload; they do not block outbound DNS queries. Successful DNS resolution alone does not prove the application is reachable.

If both HTTP requests fail, first check the Service EndpointSlices and workload readiness. If DNS resolves and only the denied client fails, inspect the source labels and the NetworkPolicy selectors and ports before treating the failure as a DNS problem. If both requests succeed, confirm that your CNI enforces NetworkPolicy.

```sh
kubectl -n lab-access get endpointslices -l kubernetes.io/service-name=demo
kubectl -n lab-access get pods --show-labels
kubectl -n lab-access describe networkpolicy
```

## Clean up

```sh
kubectl delete namespace lab-access
```

The advanced CI job (`tests/advanced-cluster.sh`) verifies the same DNS/HTTP distinction in a disposable kind cluster with Calico.
