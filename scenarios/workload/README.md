# Workload Resources

The core workload requires a default dynamic StorageClass. Ingress needs a Traefik ingress controller with class `traefik`.

```sh
kubectl apply -f scenarios/workload/resources.yaml
kubectl apply -f scenarios/workload/secret-template.yaml
kubectl apply -f scenarios/workload/extensions.yaml
kubectl -n lab-workload rollout status deployment/demo --timeout=120s
kubectl -n lab-workload get pods,svc,ingress,pvc
kubectl -n lab-workload port-forward svc/demo 8080:80
```

Run `curl -fsS http://localhost:8080/` in another terminal. Stop port forwarding before cleanup. Supply any real Secret values outside Git. Cleanup removes the namespace and its claim. Storage deletion depends on the reclaim policy.

```sh
kubectl delete namespace lab-workload
```
