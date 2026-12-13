# Projeto Final - Pipeline Contínuo em Cluster Kubernetes Próprio na AWS

Provisionamento de cluster Kubernetes (MicroK8s) sobre instâncias EC2 na AWS via **Terraform**, configuração automatizada via **Ansible** com inventário dinâmico e **CI/CD** via **GitHub Actions**.

## Estrutura do Projeto

- `terraform/`: Infraestrutura como Código (3x EC2 `t3.medium` Ubuntu 24.04, Security Group, Key Pair e Outputs).
- `ansible/`: Inventário dinâmico (`aws_ec2.yml`) e Playbook (`playbook.yml`) de instalação do MicroK8s, join dos workers e deploy.
- `kubernetes/`: Manifestos Kubernetes (PVC, ConfigMap, Secret, PostgreSQL, Migration Job e TodoList NodePort `30001`).
- `todolist/app/`: Código-fonte Flask + PostgreSQL e `Dockerfile`.
- `.github/workflows/deploy.yml`: Pipeline automatizado de Build & Push (Docker Hub) + Rolling Restart via SSH.

## Execução Rápida

1. **Terraform:**
   ```bash
   cd terraform/
   terraform init && terraform apply -auto-approve
   terraform output
   ```
2. **Ansible:**
   ```bash
   cd ../ansible/
   ansible-galaxy collection install amazon.aws community.general
   export ANSIBLE_HOST_KEY_CHECKING=False
   ansible-playbook -i aws_ec2.yml playbook.yml
   ```
3. **Acesso:** `http://<IP_PUBLICO_WORKER>:30001`
4. **Limpeza (Obrigatório após entrega):**
   ```bash
   cd ../terraform/
   terraform destroy -auto-approve
   ```
