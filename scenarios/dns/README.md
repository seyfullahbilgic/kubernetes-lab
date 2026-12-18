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
```

## Test from a different namespace

Keep the `demo` Service running in `lab-dns`. Run the client in `lab-dns-client`. The short name `demo` is resolved in the client's namespace; `demo.lab-dns` explicitly names the Service's namespace. The `nslookup` command uses the full name because BusyBox may not expand dotted short names. Replace `cluster.local` if your cluster uses a different DNS suffix.

```sh
kubectl create namespace lab-dns-client
kubectl -n lab-dns-client run client --image=busybox:1.37.0 --restart=Never \
  --command -- sh -ec 'nslookup demo.lab-dns.svc.cluster.local. && wget -T 5 -qO- http://demo.lab-dns/'
kubectl -n lab-dns-client wait --for=jsonpath='{.status.phase}'=Succeeded pod/client --timeout=90s
kubectl -n lab-dns-client logs client
```

Expect the DNS answer to include the Service's ClusterIP and HTTP to return the default nginx page. If the wait times out, inspect the client Pod's logs and events before cleanup.

## Clean up

```sh
kubectl delete namespace lab-dns-client lab-dns
```

If DNS resolves but HTTP fails, inspect endpoints, readiness, target ports and NetworkPolicies. If DNS fails, examine the client resolver and cluster DNS.
