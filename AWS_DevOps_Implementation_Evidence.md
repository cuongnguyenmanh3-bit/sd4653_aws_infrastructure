# AWS DevOps Assignment - Implementation Evidence

This document summarizes the implementation of the AWS DevOps workflow, from source control and infrastructure provisioning through CI/CD, GitOps deployment, and monitoring. The screenshots are retained as evidence for each stage.

## 1. Source Code Management

The application source code and infrastructure configuration are maintained in separate GitHub repositories. This separation makes it easier to manage application changes independently from AWS infrastructure and Kubernetes deployment definitions.

- **Application repository:** [sd4653_msa](https://github.com/cuongnguyenmanh3-bit/sd4653_msa)
- **Infrastructure repository:** [sd4653_aws_infrastructure](https://github.com/cuongnguyenmanh3-bit/sd4653_aws_infrastructure)

## 2. Provision AWS Resources

Provision the AWS infrastructure required to run the CI/CD pipeline and Kubernetes workloads. The setup uses an EC2 instance for Jenkins and an Amazon EKS cluster as the deployment target. Verify that the EKS cluster and its worker nodes are available before deploying applications.

**Evidence:**

> **1.** GitHub repository containing the Terraform files for the VPC, EC2, ECR, and EKS resources.

<img width="1593" height="634" alt="image" src="https://github.com/user-attachments/assets/940256e4-14e4-42bf-bb6a-e6a760cf6715" />

> **2.** Terraform apply completed with 68 resources added, showing the ECR URLs, EKS cluster name, and Jenkins public IP.

<img width="1908" height="992" alt="image" src="https://github.com/user-attachments/assets/a8c86878-f092-4afe-87a3-dcf762419f7f" />

> **3.** AWS console showing the `sd4653-eks` cluster in `Active` status.

<img width="1901" height="554" alt="image" src="https://github.com/user-attachments/assets/ad08aa84-418b-40c8-ba4b-5cac33ea6273" />

> **4.** EC2 instances running and passing status checks, including the `sd4653-jenkins` server.

<img width="1912" height="498" alt="image" src="https://github.com/user-attachments/assets/c9ed2be8-e373-4b53-956a-337b70b5304a" />

> **5.** Amazon ECR private repositories for `sd4653/backend` and `sd4653/frontend`.

<img width="1916" height="449" alt="image" src="https://github.com/user-attachments/assets/cac0dbc7-db42-4f88-aac2-d88157036949" />

## 3. Install Docker and Jenkins

Install Docker to support container image builds and Jenkins to automate the build and deployment workflow. Jenkins runs on the EC2 instance and executes pipeline stages such as source checkout, application build, container image creation, and publishing. Confirm that the Jenkins service is running and that its web interface is accessible.

**Evidence:**

> **1.** Jenkins server verification: Docker installed, Jenkins service active, AWS IAM role in use, and both EKS worker nodes `Ready`.

<img width="1286" height="437" alt="image" src="https://github.com/user-attachments/assets/079d0268-c818-41ee-b359-7520ef3cfa2d" />


## 4. Set Up the Jenkins CI/CD Pipeline

Configure a Jenkins pipeline connected to the application repository. The pipeline checks out the source code, builds the `backend` and `frontend` Docker images, logs in to Amazon ECR, and pushes the images tagged with the Jenkins build number.

Review the Jenkins console output and stage results to confirm that each configured stage completes successfully.

### Jenkins pipeline script

Source: [Jenkinsfile](https://github.com/cuongnguyenmanh3-bit/sd4653_msa/blob/main/Jenkinsfile)

```groovy
pipeline {
    agent any

    environment {
        AWS_REGION = 'ap-south-1'
        AWS_ACCOUNT_ID = '302906904224'
        ECR_REPOSITORY = 'sd4653'
        IMAGE_TAG = "${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Images') {
            steps {
                sh '''
                    docker build \
                      -t ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}/backend:${IMAGE_TAG} \
                      -f src/backend/Dockerfile \
                      src/backend

                    docker build \
                      -t ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}/frontend:${IMAGE_TAG} \
                      -f src/frontend/Dockerfile \
                      src/frontend
                '''
            }
        }

        stage('Login to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password \
                      --region ${AWS_REGION} \
                    | docker login \
                      --username AWS \
                      --password-stdin \
                      ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
                '''
            }
        }

        stage('Push to ECR') {
            steps {
                sh '''
                    docker push \
                      ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}/backend:${IMAGE_TAG}

                    docker push \
                      ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}/frontend:${IMAGE_TAG}
                '''
            }
        }
    }

    post {
        success {
            echo 'CI pipeline completed successfully!'
        }

        failure {
            echo 'CI pipeline failed. Please check the logs.'
        }
    }
}
```

**Evidence:**

> **1.** Jenkins `MSA-CI` job configured to load the pipeline script from the `main` branch of the application repository.

<img width="1903" height="912" alt="image" src="https://github.com/user-attachments/assets/01b4db18-8499-427c-b2b6-afc46542c53f" />

> **2.** `MSA-CI` build history showing build #7 succeeded after earlier failed attempts.

<img width="1894" height="924" alt="image" src="https://github.com/user-attachments/assets/bb33226e-0de5-4f07-a4b5-8691d89b05f6" />

> **3.** Build #7 console output showing the image build, successful ECR login, and backend image push.

<img width="1775" height="888" alt="image" src="https://github.com/user-attachments/assets/cc263294-3329-4e8e-9918-73d925667746" />

> **4.** Amazon ECR `sd4653/backend` repository containing the image tagged `7`.

<img width="1905" height="541" alt="image" src="https://github.com/user-attachments/assets/da036c79-c203-4b7a-bf20-c567913c618e" />

## 5. GitOps Deployment with Argo CD

Install Argo CD inside the Amazon EKS cluster to manage Kubernetes deployments using GitOps. Although `kubectl` commands may be executed from EC2, Argo CD itself runs as Kubernetes workloads on EKS worker nodes.

Configure an Argo CD Application to reference the repository path containing the Kubernetes manifests. Argo CD compares the desired state stored in Git with the live state in EKS and synchronizes changes according to the application's sync policy. Verify that the application reaches **Synced** and **Healthy** status and that its pods are running.

### Argo CD Application manifest

Source: [argocd/application.yaml](https://github.com/cuongnguyenmanh3-bit/sd4653_aws_infrastructure/blob/main/argocd/application.yaml)

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: msa
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/cuongnguyenmanh3-bit/sd4653_aws_infrastructure.git
    targetRevision: main
    path: manifests
  destination:
    server: https://kubernetes.default.svc
    namespace: msa
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

**Evidence:**

> **1.** Argo CD server rolled out successfully, with all pods in the `argocd` namespace running.

<img width="996" height="244" alt="image" src="https://github.com/user-attachments/assets/ab7595e0-960d-4f55-951f-3777c6965a92" />

> **2.** Argo CD `msa` application showing `Healthy` and `Synced` from the `manifests` path on `main`.

<img width="1509" height="609" alt="image" src="https://github.com/user-attachments/assets/5352640c-30ff-477b-893b-c12fc12bbe0d" />

> **3.** `backend`, `frontend`, and `mongo` pods running in the `msa` namespace.

<img width="914" height="98" alt="image" src="https://github.com/user-attachments/assets/abd1b1c3-47ab-4ddf-aedf-304215a2074b" />

> **4.** Kubernetes services, with `frontend` exposed through an AWS load balancer and `backend` and `mongo` internal.

<img width="1332" height="180" alt="image" src="https://github.com/user-attachments/assets/4d945548-b2db-493c-a981-4dd89ffc647f" />

> **5.** Deployed Todo web application opened through the load balancer DNS name.

<img width="1913" height="688" alt="image" src="https://github.com/user-attachments/assets/096e745a-5453-45bb-b4b9-ffddc8d69831" />

## 6. Set Up Prometheus and Grafana to Monitor EKS Resources

Deploy Prometheus and Grafana for observability of the EKS environment. Prometheus collects metrics from Kubernetes components and configured exporters, while Grafana provides dashboards for exploring resource usage and workload health.

Use the dashboards to inspect relevant metrics such as CPU usage, memory consumption, and pod or node status. Verify that Prometheus targets are healthy and that Grafana can query the configured Prometheus data source.

**Evidence:**

> **1.** Prometheus, Grafana, Alertmanager, and exporter pods running in the `monitoring` namespace.

<img width="985" height="257" alt="image" src="https://github.com/user-attachments/assets/8594b982-379a-4411-987b-2cda61328b86" />

> **2.** Grafana service port-forwarded locally on port `3000`.

<img width="1275" height="159" alt="image" src="https://github.com/user-attachments/assets/f1a32a34-0aef-40a9-9274-4f5dda78211f" />

> **3.** Grafana metric browser displaying metrics from the Prometheus data source.

<img width="1902" height="928" alt="image" src="https://github.com/user-attachments/assets/8373f9c1-93e0-4426-96c3-c19fb9b36a58" />

> **4.** Prometheus service port-forwarded locally on port `9090`.

<img width="1534" height="164" alt="image" src="https://github.com/user-attachments/assets/6a029d38-a7cd-4f30-8c01-a630c25fd06d" />

> **5.** Prometheus target health page showing Grafana, Alertmanager, and API server targets as `UP`.

<img width="1911" height="981" alt="image" src="https://github.com/user-attachments/assets/90b86228-30e9-454c-b22d-63e862e0ae50" />





