# Helm

Install Helm and use a disposable cluster context. Lint and render before installation.

```sh
helm lint scenarios/helm/chart
helm template demo scenarios/helm/chart
helm upgrade --install demo scenarios/helm/chart --namespace lab-helm --create-namespace --wait --timeout 2m
kubectl -n lab-helm get deploy,svc,pods
helm uninstall demo -n lab-helm
kubectl delete namespace lab-helm
```
