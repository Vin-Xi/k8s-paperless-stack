# Paperless-ngx Multi-Node Kubernetes Cluster

[![Terraform](https://img.shields.io/badge/Infrastructure-Terraform-623CE4?logo=terraform)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Configuration-Ansible-EE0000?logo=ansible)](https://www.ansible.com/)
[![Kubernetes](https://img.shields.io/badge/Orchestration-Kubernetes-326CE5?logo=kubernetes)](https://kubernetes.io/)
[![Longhorn](https://img.shields.io/badge/Storage-Longhorn-FF6600?logo=longhorn)](https://longhorn.io/)

A production-grade, automated deployment of **Paperless-ngx** hosted on a multi-node Kubernetes cluster. This project leverages a full Infrastructure-as-Code (IaC) stack to provision virtualized infrastructure via Terraform, configure Kubernetes nodes via Ansible, and manage persistent storage and modern networking via Longhorn and the Kubernetes Gateway API.

## 🏗️ Architecture Overview

The deployment is tiered across four logical layers:

1.  **Virtualization Layer**: Multipass VMs running on Ubuntu, managed by Terraform.
2.  **Configuration Layer**: Ansible playbooks automate the installation of `containerd`, `kubeadm`, and cluster joining.
3.  **Networking & Storage**: Calico for CNI, Longhorn for distributed block storage, and Gateway API for ingress management.
4.  **Application Layer**: Paperless-ngx deployment with high-availability backends (PostgreSQL/Redis).

---

## 📂 Project Structure

```text
.
├── ansible                 # K8s Orchestration & Node Configuration
│   ├── roles/              # Specialized roles (containerd, master, worker, etc.)
│   ├── inventory.ini       # Cluster node definitions
│   └── site.yml            # Main playbook
├── paperless-ngx           # K8s Manifests & Application Logic
│   ├── 01-secrets-dp.yml   # Credential management
│   ├── 02-storage-classes.yml # Longhorn Storage Definitions
│   ├── 03-backends.yml     # Redis & PostgreSQL stateful sets
│   ├── 04-longhorn-gateway.yaml # Envoy Gateway & HTTPRoutes
│   └── 05-paperless-app.yml # Core application deployment
├── terraform               # Infrastructure Provisioning
│   ├── environments/       # Environment-specific overrides (Dev/Prod)
│   └── modules/            # Reusable VM and Network modules
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

*   **Host OS**: Windows (WSL2) or Linux.
*   **Multipass**: For VM management.
*   **Terraform**: >= 1.5.0.
*   **Ansible**: >= 2.14.0.
*   **Helm**: For package management.

### Configuration

Before deploying, update the following files with your actual credentials:

1. **S3 Credentials** (`paperless-ngx/01-secrets-dp.yml`):
   - Replace `YOUR_ACCESS_KEY_ID` with your Cloudflare R2 access key ID
   - Replace `YOUR_SECRET_ACCESS_KEY` with your Cloudflare R2 secret access key

2. **PostgreSQL Password** (`paperless-ngx/03-backends.yml`):
   - Replace `YOUR_POSTGRES_PASSWORD` with a secure password for the PostgreSQL database



### Step 1: Infrastructure Provisioning
Navigate to the Terraform development environment to spin up your Multipass VMs.

```bash
cd terraform/environments/dev
terraform init
terraform apply -auto-approve
```

### Step 2: Kubernetes Orchestration
Once the VMs are healthy, use Ansible to configure the OS, install dependencies, and initialize the cluster.

```bash
cd ../../../ansible
ansible-playbook -i inventory.ini site.yml
```

### Step 3: Cluster Networking (Calico)
Log into your **Master Node** via `multipass shell master` and install the Tigera operator:

```bash
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.0/manifests/tigera-operator.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.0/manifests/custom-resources.yaml
```

### Step 4: Storage & UI Access (Longhorn)
Install Longhorn via Helm and deploy the Gateway API resources to manage external access:

```bash
# Install Helm
bash paperless-ngx/get_helm.sh

# Install Longhorn
helm install longhorn longhorn/longhorn --namespace longhorn-system --create-namespace

# Deploy Gateway API & Paperless stack
kubectl apply -f paperless-ngx/
```

---

## 🌐 Accessing the UI

This project uses the **Kubernetes Gateway API** and **Envoy Gateway**. 

1.  **Map local DNS**: Add the following to your Windows `hosts` file:
    ```text
    127.0.0.1  longhorn.local
    127.0.0.1  paperless.local
    ```
2.  **Reverse Proxy**: Use the provided Nginx configuration in WSL to bridge your Windows browser to the Multipass NodePorts:
    ```bash
    sudo systemctl restart nginx
    ```
3.  **URLs**:
    *   **Paperless UI**: `http://paperless.local:8080`
    *   **Longhorn Dashboard**: `http://longhorn.local:8080`

---

## 🛠️ Maintenance & Scaling

### Scaling the Cluster
To add more worker nodes:
1. Update the `variables.tf` in the Terraform dev environment.
2. Run `terraform apply`.
3. Add the new IPs to `ansible/inventory.ini`.
4. Re-run the Ansible playbook.

### Backup & Restore
Longhorn provides automated snapshots for the Paperless-ngx PostgreSQL database. Ensure you configure a S3 or NFS backup target in the Longhorn UI to secure your documents.

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1.  **Fork** the project.
2.  Create your **Feature Branch** (`git checkout -b feature/AmazingFeature`).
3.  **Commit** your changes (`git commit -m 'Add some AmazingFeature'`).
4.  **Push** to the branch (`git push origin feature/AmazingFeature`).
5.  Open a **Pull Request**.

### Guidelines
*   Maintain the current directory structure.
*   Ensure Terraform modules are formatted (`terraform fmt`).
*   Document any new Kubernetes manifests in the `paperless-ngx` directory.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---
*Project maintained by Vin-Xi.*