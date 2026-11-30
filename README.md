# kubernetes-lab

Hands-on exercises for a disposable Kubernetes cluster. Use an isolated context with permission to create namespaces. Each guide includes verification and cleanup commands. Examples use synthetic data.

- [Workload resources](scenarios/workload/README.md)
- [RBAC and NetworkPolicy](scenarios/access/README.md)
- [Horizontal pod autoscaling](scenarios/autoscaling/README.md)
- [Helm](scenarios/helm/README.md)
- [Rollout and rollback](scenarios/rollout/README.md)
- [CrashLoopBackOff](scenarios/crashloop/README.md)
- [ImagePullBackOff](scenarios/image-pull/README.md)
- [DNS and network troubleshooting](scenarios/dns/README.md)

[Maintainer website](https://seyfullahbilgic.com)

CI parses YAML, renders the Helm chart, and exercises the core workload, rollout, RBAC and Helm in a disposable kind cluster. Live cluster exercises require the prerequisites in each guide.
