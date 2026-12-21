# CrashLoopBackOff

An intentionally failing process exits immediately. After the container restarts, use previous logs and the Pod description to distinguish application termination from image pull failures.

```sh
kubectl create namespace lab-crash
kubectl -n lab-crash run failing --image=busybox:1.37.0 --command -- sh -c 'echo simulated-crash >&2; exit 42'
kubectl -n lab-crash get pods
kubectl -n lab-crash describe pod failing
kubectl -n lab-crash logs failing --previous
kubectl -n lab-crash get pod failing \
  -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'
```

Expect `simulated-crash` in the previous logs and exit code `42`. If the previous logs or exit code aren't available yet, wait for the first restart and retry. Together, they confirm that the container started and its process exited. By contrast, for an image pull failure look for `ErrImagePull` or `ImagePullBackOff` in the Pod status or events; a failed pull does not produce application logs or an exit code for that attempt.

```sh
kubectl delete namespace lab-crash
```
