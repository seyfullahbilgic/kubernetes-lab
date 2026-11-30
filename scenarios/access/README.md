# RBAC and NetworkPolicy

Use a CNI that implements NetworkPolicy and a cluster account allowed to impersonate the lab ServiceAccount. Allowed clients carry the `access=allowed` label.

```sh
kubectl apply -f scenarios/access/resources.yaml
kubectl auth can-i list pods -n lab-access --as=system:serviceaccount:lab-access:pod-reader
kubectl auth can-i get secrets -n lab-access --as=system:serviceaccount:lab-access:pod-reader
kubectl -n lab-access run demo --image=nginx:1.28.0-alpine --labels=app=demo
kubectl -n lab-access expose pod demo --port=80
kubectl -n lab-access wait --for=condition=Ready pod/demo --timeout=90s
kubectl -n lab-access run allowed --labels=access=allowed --image=busybox:1.37.0 --restart=Never --command -- wget -T 5 -qO- http://demo
kubectl -n lab-access run denied --image=busybox:1.37.0 --restart=Never --command -- wget -T 5 -qO- http://demo
kubectl -n lab-access get pods
kubectl -n lab-access logs allowed
kubectl -n lab-access logs denied
kubectl delete namespace lab-access
```

Expect `yes` for pods, `no` for secrets, a successful allowed client and a timed-out denied client.
