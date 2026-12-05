# Kubernetes Pod and Services

This example creates an nginx Pod and exposes it through three different Kubernetes Service types.

## Resource diagram

```mermaid
flowchart LR
    subgraph CLUSTER["Kubernetes Cluster"]
        POD["Pod: my-pod<br/>nginx:latest<br/>Container port: 80"]

        CI["Service: my-service<br/>Type: ClusterIP<br/>Port: 80 → TargetPort: 80"]
        NP["Service: my-service-nodeport<br/>Type: NodePort<br/>Port: 80 → TargetPort: 80<br/>NodePort: 30007"]
        LB["Service: my-service-loadbalancer<br/>Type: LoadBalancer<br/>Port: 80 → TargetPort: 80"]
    end

    INTERNAL["Cluster Client"]
    NODE["Node IP"]
    INTERNET["Internet / External Client"]
    CLOUDLB["Cloud Load Balancer"]

    INTERNAL --> CI
    NODE -->|30007| NP
    INTERNET --> CLOUDLB
    CLOUDLB --> LB

    CI -->|selector: app=my-app| POD
    NP -->|selector: app=my-app| POD
    LB -->|selector: app=my-app| POD
```

## Service traffic

| Service | Access | Port |
|---|---|---|
| `my-service` | Other resources inside the cluster | `80` |
| `my-service-nodeport` | A node IP on `30007` | `30007 → 80 → 80` |
| `my-service-loadbalancer` | Internet or external network, depending on the cloud provider | `80 → 80` |

All three Services select the Pod using:

```yaml
selector:
  app: my-app
```

The Pod matches that selector with:

```yaml
metadata:
  labels:
    app: my-app
```

## Apply the manifest

```bash
kubectl apply -f pod.yml
```

Check the created resources:

```bash
kubectl get pod,service
```
