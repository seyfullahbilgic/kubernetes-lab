# kubernetes-lab

[![Main CI](https://github.com/seyfullahbilgic/kubernetes-lab/actions/workflows/scenarios.yml/badge.svg?branch=main)](https://github.com/seyfullahbilgic/kubernetes-lab/actions/workflows/scenarios.yml?query=branch%3Amain)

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

CI parses YAML, renders the Helm chart, and exercises the core workload, rollout, RBAC and Helm in a disposable kind cluster. The advanced CI job tests Traefik ingress, Metrics Server and HPA, Calico NetworkPolicy and both failure conditions. The metrics-server TLS relaxation is scoped to the disposable test cluster.

## License

This repository is licensed under [Apache License 2.0](LICENSE).
