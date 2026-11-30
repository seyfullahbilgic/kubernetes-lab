# CrashLoopBackOff

An intentionally failing process exits immediately. After the container restarts, use previous logs and the Pod description to distinguish application termination from image pull failures.

```sh
kubectl create namespace lab-crash
kubectl -n lab-crash run failing --image=busybox:1.37.0 --command -- sh -c 'echo simulated-crash >&2; exit 42'
kubectl -n lab-crash get pods
kubectl -n lab-crash describe pod failing
kubectl -n lab-crash logs failing --previous
kubectl delete namespace lab-crash
```
