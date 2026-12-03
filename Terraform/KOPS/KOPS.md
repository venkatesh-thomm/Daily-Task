# How to Create Kops Cluster, Labels & Selectors (part-1)

# ==========================================
# 1. INSTALL KOPS AND KUBECTL
# ==========================================

# Download the latest kOps binary
curl -Lo kops https://github.com/kubernetes/kops/releases/download/$(curl -s https://api.github.com/repos/kubernetes/kops/releases/latest | grep tag_name | cut -d '"' -f 4)/kops-linux-amd64

# Provide execute permission to kOps
chmod +x kops

# Move kOps to the system PATH
sudo mv kops /usr/local/bin/kops

# Download the latest stable kubectl binary
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# Provide execute permission to kubectl
chmod +x kubectl

# Move kubectl to the system PATH
sudo mv kubectl /usr/local/bin/

# Verify kOps version
kops version

# Verify kubectl version
kubectl version


# ==========================================
# 2. CONFIGURE AWS AND KOPS STATE STORE
# ==========================================

# List all S3 buckets
aws s3 ls

# Create an S3 bucket for kOps state storage
aws s3 mb s3://venkatesh_dem1


# List all S3 buckets
aws s3 ls

# Configure the kOps state store
export KOPS_STATE_STORE=s3://venkatesh-dem1


# ==========================================
# 3. CREATE KUBERNETES CLUSTER
# ==========================================

# Create a Kubernetes cluster configuration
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

# Apply the cluster configuration and provision AWS resources
kops update cluster --name venkatesh.k8s.local --yes --admin


# ==========================================
# 4. VERIFY KUBERNETES CLUSTER
# ==========================================

# List all Kubernetes nodes
kubectl get nodes

# List nodes using the short command
kubectl get no

# Display nodes with additional information
kubectl get no -o wide


# ==========================================
# 5. CREATE AND MANAGE PODS
# ==========================================

# Create a pod named pod-1 using the nginx image
kubectl run pod-1 --image=nginx

# List all pods
kubectl get po

# List pods with additional information
kubectl get po -o wide

# Open or create the pod YAML file
vim pod.yml

# Create Kubernetes resources from a YAML file
kubectl create -f pod.yml


# ==========================================
# 6. FILTER PODS USING LABELS
# ==========================================

# List pods with app=zomato label
kubectl get po -l app=zomato

# List pods with app=swiggy label
kubectl get po -l app=swiggy

# List pods matching both app=swiggy and env=dev
kubectl get po -l app=swiggy,env=dev

# Display all pods along with their labels
kubectl get po --show-labels


# ==========================================
# 7. ADD AND REMOVE LABELS
# ==========================================

# Add app=swiggy and env=dev labels to pod-1
kubectl label pod pod-1 app=swiggy env=dev

# Add loc=hyd label to mypod
kubectl label pod mypod loc=hyd

# Remove loc label from mypod
kubectl label pod mypod loc-

# Remove region and zone labels from mypod
kubectl label pod mypod topology.kubernetes.io/region- topology.kubernetes.io/zone-


# ==========================================
# 8. DELETE KUBERNETES CLUSTER
# ==========================================

# Delete the Kubernetes cluster and associated AWS resources
kops delete cluster --name venkatesh.k8s.local --yes


### user_script can be viewd in this path
sudo tail -100 /var/log/cloud-init-output.log