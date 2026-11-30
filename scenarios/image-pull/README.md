# ImagePullBackOff

Use a deliberately absent image tag. Watch for ErrImagePull followed by ImagePullBackOff. Read events to identify the registry response.

```sh
kubectl create namespace lab-image
kubectl -n lab-image run absent --image=nginx:this-tag-does-not-exist-lab
kubectl -n lab-image get pod absent
kubectl -n lab-image describe pod absent
kubectl -n lab-image get events --sort-by=.metadata.creationTimestamp
kubectl delete namespace lab-image
```
