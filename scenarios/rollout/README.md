# Rollout and Rollback

Use a dedicated namespace. The environment change creates a new revision without replacing the image.

```sh
kubectl create namespace lab-rollout
kubectl -n lab-rollout create deployment demo --image=nginx:1.28.0-alpine
kubectl -n lab-rollout rollout status deploy/demo --timeout=90s
kubectl -n lab-rollout set env deploy/demo REVISION=second
kubectl -n lab-rollout rollout status deploy/demo --timeout=90s
kubectl -n lab-rollout rollout history deploy/demo
kubectl -n lab-rollout rollout undo deploy/demo
kubectl -n lab-rollout rollout status deploy/demo --timeout=90s
kubectl -n lab-rollout set env deploy/demo --list
kubectl delete namespace lab-rollout
```

After rollback the `REVISION` environment entry should be absent.
