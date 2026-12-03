# How to Create a kOps Cluster, Labels & Selectors (Part 1)

This guide explains how to install kOps and kubectl, configure AWS and the kOps state store, create a Kubernetes cluster, work with Pods and labels, and delete the cluster.

> **Replace example names and AWS values** with names that are appropriate for your account. S3 bucket names must be globally unique, and AMI IDs are region-specific.

## Prerequisites

- An AWS account and an AWS IAM user or role with permissions to create EC2, S3, and networking resources.
- AWS CLI configured on the workstation or instance.
- A Linux environment with `curl`, `sudo`, and a text editor.
- An SSH key pair if you need SSH access to the cluster nodes.

Before continuing, confirm that AWS CLI credentials are available:

```bash
aws sts get-caller-identity
```

## 1. Install kOps and kubectl

### Download and install kOps

Download the latest kOps binary, provide execute permission, and move it to the system PATH:

```bash
curl -Lo kops "https://github.com/kubernetes/kops/releases/download/$(curl -s https://api.github.com/repos/kubernetes/kops/releases/latest | grep tag_name | cut -d '"' -f 4)/kops-linux-amd64"
chmod +x kops
sudo mv kops /usr/local/bin/kops
```

### Download and install kubectl

Download the latest stable kubectl binary, provide execute permission, and move it to the system PATH:

```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

### Verify the installations

```bash
kops version
kubectl version
```

## 2. Configure AWS and the kOps state store

List existing S3 buckets:

```bash
aws s3 ls
```

Create an S3 bucket for kOps state storage:

```bash
aws s3 mb s3://venkatesh_dem1
```

List all S3 buckets again:

```bash
aws s3 ls
```

Configure the kOps state store:

```bash
export KOPS_STATE_STORE=s3://venkatesh-dem1
```

> **Important:** The two example bucket names above use different characters: `venkatesh_dem1` contains an underscore, while `venkatesh-dem1` contains a hyphen. S3 bucket names can contain lowercase letters, numbers, hyphens, and periods, but not underscores. For a working setup, create the bucket and set the state store to the exact same valid bucket name. For example:

```bash
aws s3 mb s3://venkatesh-dem1
export KOPS_STATE_STORE=s3://venkatesh-dem1
```

The original example bucket creation command is retained below for reference:

```bash
aws s3 mb s3://venkatesh_dem1
```

You can make the state store variable persistent for future shell sessions by adding it to `~/.bashrc`:

```bash
echo 'export KOPS_STATE_STORE=s3://venkatesh-dem1' >> ~/.bashrc
source ~/.bashrc
```

## 3. Create the Kubernetes cluster

Create the cluster configuration for `venkatesh.k8s.local`:

```bash
kops create cluster venkatesh.k8s.local \
  --zones us-east-1a,us-east-1b \
  --control-plane-count=1 \
  --control-plane-size=c7i-flex.large \
  --control-plane-volume-size=30 \
  --node-count=2 \
  --node-size=t3.micro \
  --node-volume-size=20 \
  --image=ami-02fffd5f990bcc920 \
  --yes
```

Apply the cluster configuration and provision the AWS resources:

```bash
kops update cluster --name venkatesh.k8s.local --yes --admin
```

Wait for the cluster to become ready:

```bash
kops validate cluster --name venkatesh.k8s.local --wait 10m
```

### Cluster creation options

- `--zones`: AWS Availability Zones in which cluster resources will be created.
- `--control-plane-count`: Number of Kubernetes control-plane instances.
- `--control-plane-size`: EC2 instance type for the control plane.
- `--control-plane-volume-size`: Control-plane root volume size in GB.
- `--node-count`: Number of worker nodes.
- `--node-size`: EC2 instance type for worker nodes.
- `--node-volume-size`: Worker-node root volume size in GB.
- `--image`: AMI used to create cluster nodes. This is an example AMI and must be valid in the selected AWS region.
- `--yes`: Applies the requested change without an additional confirmation prompt.

## 4. Verify the Kubernetes cluster

List all Kubernetes nodes:

```bash
kubectl get nodes
```

List nodes using the short command:

```bash
kubectl get no
```

Display nodes with additional information:

```bash
kubectl get no -o wide
```

If kubectl cannot reach the cluster, export the cluster configuration:

```bash
kops export kubeconfig --name venkatesh.k8s.local --admin
```

## 5. Create and manage Pods

### Create a Pod directly from the command line

Create a Pod named `pod-1` using the `nginx` image:

```bash
kubectl run pod-1 --image=nginx
```

List all Pods:

```bash
kubectl get po
```

List Pods with additional information:

```bash
kubectl get po -o wide
```

### Create a Pod from a YAML file

Open or create `pod.yml`:

```bash
vim pod.yml
```

The original documentation creates resources from the YAML file with:

```bash
kubectl create -f pod.yml
```

A basic Pod manifest can contain:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: mypod
  labels:
    app: swiggy
    env: dev
spec:
  containers:
    - name: nginx
      image: nginx
      ports:
        - containerPort: 80
```

Create Kubernetes resources from the YAML file:

```bash
kubectl create -f pod.yml
```

You can also display or edit resources after creation:

```bash
kubectl get pod pod-1 -o yaml
kubectl describe pod pod-1
kubectl delete pod pod-1
```

## 6. Filter Pods using labels

List Pods with the `app=zomato` label:

```bash
kubectl get po -l app=zomato
```

List Pods with the `app=swiggy` label:

```bash
kubectl get po -l app=swiggy
```

List Pods matching both `app=swiggy` and `env=dev`:

```bash
kubectl get po -l app=swiggy,env=dev
```

Display all Pods along with their labels:

```bash
kubectl get po --show-labels
```

### Label selector behavior

- `=` or `==` selects resources with an exact key/value match.
- A comma-separated selector uses AND behavior. For example, `app=swiggy,env=dev` selects Pods that have both labels.

## 7. Add and remove labels

### Add labels to a Pod

Add `app=swiggy` and `env=dev` labels to `pod-1`:

```bash
kubectl label pod pod-1 app=swiggy env=dev
```

Add `loc=hyd` to `mypod`:

```bash
kubectl label pod mypod loc=hyd
```

### Remove labels from a Pod

Add the minus sign (`-`) after a label key to remove that label.

Remove `loc` from `mypod`:

```bash
kubectl label pod mypod loc-
```

Remove the region and zone labels from `mypod`:

```bash
kubectl label pod mypod topology.kubernetes.io/region- topology.kubernetes.io/zone-
```

## 8. Delete the Kubernetes cluster

Delete the Kubernetes cluster and all associated AWS resources:

```bash
kops delete cluster --name venkatesh.k8s.local --yes
```

> **Warning:** Cluster deletion permanently removes resources associated with the cluster. Confirm that you no longer need the cluster before running this command.

Optionally, remove the kOps state bucket after confirming that no clusters rely on it:

```bash
aws s3 rb s3://venkatesh-dem1 --force
```

## View the user script and cloud-init output

The user script and cloud-init output can be viewed with:

```bash
sudo tail -100 /var/log/cloud-init-output.log
```

## Troubleshooting

### kOps reports that the state store is missing

Ensure the environment variable is set in the current shell:

```bash
export KOPS_STATE_STORE=s3://venkatesh-dem1
aws s3 ls "$KOPS_STATE_STORE"
```

### kubectl cannot connect to the cluster

Re-export the kubeconfig:

```bash
kops export kubeconfig --name venkatesh.k8s.local --admin
kubectl config get-contexts
kubectl get nodes
```

### Cluster nodes are not ready

Inspect node status and events:

```bash
kubectl get nodes -o wide
kubectl get pods --all-namespaces
kubectl describe node <node-name>
```

### Pod changes are not visible

Confirm the Pod name and namespace, and use label selectors for filtering:

```bash
kubectl get pods --all-namespaces --show-labels
kubectl get pods -n <namespace> -l app=swiggy
```
