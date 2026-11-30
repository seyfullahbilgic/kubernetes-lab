# Horizontal Pod Autoscaling

Use a disposable cluster with Metrics Server. Run the stateless nginx workload separately from the storage exercise.

```sh
kubectl create namespace lab-hpa
kubectl -n lab-hpa create deployment demo --image=nginx:1.28.0-alpine
kubectl -n lab-hpa set resources deployment/demo --requests=cpu=10m,memory=32Mi --limits=cpu=200m,memory=128Mi
kubectl -n lab-hpa expose deployment demo --port=80
kubectl -n lab-hpa rollout status deployment/demo --timeout=90s
kubectl apply -f scenarios/autoscaling/hpa.yaml
kubectl -n lab-hpa run load --image=busybox:1.37.0 --restart=Never --command -- sh -c 'while wget -qO /dev/null http://demo; do :; done'
kubectl -n lab-hpa get hpa,deploy --watch
```

After metrics arrive, compare observed CPU to the 60% target and watch the replica count. Press Ctrl+C to stop watching. If metrics show as unknown, inspect the HPA and Metrics Server.

```sh
kubectl delete namespace lab-hpa
```
