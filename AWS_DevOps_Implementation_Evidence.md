# AWS DevOps Assignment - Implementation Evidence

This document summarizes the implementation of the AWS DevOps workflow, from source control and infrastructure provisioning through CI/CD, GitOps deployment, and monitoring. The screenshots are retained as evidence for each stage.

## 1. Source Code Management

The application source code and infrastructure configuration are maintained in separate GitHub repositories. This separation makes it easier to manage application changes independently from AWS infrastructure and Kubernetes deployment definitions.

- **Application repository:** [sd4653_msa](https://github.com/cuongnguyenmanh3-bit/sd4653_msa)
- **Infrastructure repository:** [sd4653_aws_infrastructure](https://github.com/cuongnguyenmanh3-bit/sd4653_aws_infrastructure)

## 2. Provision AWS Resources

Provision the AWS infrastructure required to run the CI/CD pipeline and Kubernetes workloads. The setup uses an EC2 instance for Jenkins and an Amazon EKS cluster as the deployment target. Verify that the EKS cluster and its worker nodes are available before deploying applications.

**Evidence:** AWS resource configuration and provisioning screenshots.

<img width="1593" height="634" alt="image" src="https://github.com/user-attachments/assets/940256e4-14e4-42bf-bb6a-e6a760cf6715" />

<img width="1908" height="992" alt="image" src="https://github.com/user-attachments/assets/a8c86878-f092-4afe-87a3-dcf762419f7f" />

<img width="1901" height="554" alt="image" src="https://github.com/user-attachments/assets/ad08aa84-418b-40c8-ba4b-5cac33ea6273" />

<img width="1912" height="498" alt="image" src="https://github.com/user-attachments/assets/c9ed2be8-e373-4b53-956a-337b70b5304a" />

<img width="1916" height="449" alt="image" src="https://github.com/user-attachments/assets/cac0dbc7-db42-4f88-aac2-d88157036949" />

## 3. Install Docker and Jenkins

Install Docker to support container image builds and Jenkins to automate the build and deployment workflow. Jenkins runs on the EC2 instance and executes pipeline stages such as source checkout, application build, container image creation, and publishing. Confirm that the Jenkins service is running and that its web interface is accessible.

**Evidence:** Docker and Jenkins installation screenshot.

<img width="1286" height="437" alt="image" src="https://github.com/user-attachments/assets/079d0268-c818-41ee-b359-7520ef3cfa2d" />


## 4. Set Up the Jenkins CI/CD Pipeline

Configure a Jenkins pipeline connected to the application repository. The pipeline automates the steps required to build and package the application, produce a Docker image, and publish it to the configured container registry. The deployment workflow can then update the Kubernetes manifests in Git so that Argo CD detects the desired application version.

Review the Jenkins console output and stage results to confirm that each configured stage completes successfully. The screenshots below document the pipeline configuration and execution.

<img width="1286" height="437" alt="image" src="https://github.com/user-attachments/assets/0df72782-9e07-4270-b035-7aa51e12babb" />

<img width="1903" height="912" alt="image" src="https://github.com/user-attachments/assets/01b4db18-8499-427c-b2b6-afc46542c53f" />

<img width="1894" height="924" alt="image" src="https://github.com/user-attachments/assets/bb33226e-0de5-4f07-a4b5-8691d89b05f6" />

<img width="1775" height="888" alt="image" src="https://github.com/user-attachments/assets/cc263294-3329-4e8e-9918-73d925667746" />

<img width="1775" height="888" alt="image" src="https://github.com/user-attachments/assets/20fc32a5-ca05-4e5f-8920-89435c78c48b" />

<img width="1905" height="541" alt="image" src="https://github.com/user-attachments/assets/da036c79-c203-4b7a-bf20-c567913c618e" />

<img width="1905" height="541" alt="image" src="https://github.com/user-attachments/assets/24081293-f10e-4f02-bd52-9819155091a8" />

## 5. GitOps Deployment with Argo CD

Install Argo CD inside the Amazon EKS cluster to manage Kubernetes deployments using GitOps. Although `kubectl` commands may be executed from EC2, Argo CD itself runs as Kubernetes workloads on EKS worker nodes.

Configure an Argo CD Application to reference the repository path containing the Kubernetes manifests. Argo CD compares the desired state stored in Git with the live state in EKS and synchronizes changes according to the application's sync policy. Verify that the application reaches **Synced** and **Healthy** status and that its pods are running.

**Evidence:** Argo CD installation, application configuration, synchronization, and deployment screenshots.

<img width="996" height="244" alt="image" src="https://github.com/user-attachments/assets/ab7595e0-960d-4f55-951f-3777c6965a92" />

<img width="996" height="244" alt="image" src="https://github.com/user-attachments/assets/79242d1f-55f5-4ac0-ae9d-0c144ba6b5fa" />

<img width="914" height="98" alt="image" src="https://github.com/user-attachments/assets/abd1b1c3-47ab-4ddf-aedf-304215a2074b" />

<img width="1509" height="609" alt="image" src="https://github.com/user-attachments/assets/5352640c-30ff-477b-893b-c12fc12bbe0d" />

<img width="1509" height="609" alt="image" src="https://github.com/user-attachments/assets/57b98a38-daef-4821-b814-4b66a5fc1083" />

<img width="1332" height="180" alt="image" src="https://github.com/user-attachments/assets/4d945548-b2db-493c-a981-4dd89ffc647f" />

<img width="1913" height="688" alt="image" src="https://github.com/user-attachments/assets/096e745a-5453-45bb-b4b9-ffddc8d69831" />

## 6. Set Up Prometheus and Grafana to Monitor EKS Resources

Deploy Prometheus and Grafana for observability of the EKS environment. Prometheus collects metrics from Kubernetes components and configured exporters, while Grafana provides dashboards for exploring resource usage and workload health.

Use the dashboards to inspect relevant metrics such as CPU usage, memory consumption, and pod or node status. Verify that Prometheus targets are healthy and that Grafana can query the configured Prometheus data source.

**Evidence:** Monitoring installation, configuration, and dashboard screenshots.

<img width="985" height="257" alt="image" src="https://github.com/user-attachments/assets/8594b982-379a-4411-987b-2cda61328b86" />

<img width="1275" height="159" alt="image" src="https://github.com/user-attachments/assets/f1a32a34-0aef-40a9-9274-4f5dda78211f" />

<img width="1275" height="159" alt="image" src="https://github.com/user-attachments/assets/a24f04c4-57c4-40ab-b707-80ce16495568" />

<img width="1902" height="928" alt="image" src="https://github.com/user-attachments/assets/8373f9c1-93e0-4426-96c3-c19fb9b36a58" />

<img width="1534" height="164" alt="image" src="https://github.com/user-attachments/assets/6a029d38-a7cd-4f30-8c01-a630c25fd06d" />

<img width="1911" height="981" alt="image" src="https://github.com/user-attachments/assets/90b86228-30e9-454c-b22d-63e862e0ae50" />





