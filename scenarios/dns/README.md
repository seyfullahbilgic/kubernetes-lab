# DNS and Network Troubleshooting

Inspect the Service and EndpointSlices before testing DNS and HTTP inside the cluster.

```sh
kubectl create namespace lab-dns
kubectl -n lab-dns create deployment demo --image=nginx:1.28.0-alpine
kubectl -n lab-dns expose deployment demo --port=80
kubectl -n lab-dns rollout status deployment/demo --timeout=90s
kubectl -n lab-dns get service demo
kubectl -n lab-dns get endpointslices -l kubernetes.io/service-name=demo
kubectl -n lab-dns run client --image=busybox:1.37.0 --restart=Never --command -- sh -c 'nslookup demo && wget -T 5 -qO- http://demo'
kubectl -n lab-dns logs client
kubectl delete namespace lab-dns
```

If DNS resolves but HTTP fails, inspect endpoints, readiness, target ports and NetworkPolicies. If DNS fails, examine the client resolver and cluster DNS.
