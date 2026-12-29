# AWS DevOps Assignment - Implementation Evidence

This document summarizes the implementation of the AWS DevOps workflow, from source control and infrastructure provisioning through CI/CD, GitOps deployment, and monitoring. The screenshots are retained as evidence for each stage.

## 1. Source Code Management

The application source code and infrastructure configuration are maintained in separate GitHub repositories. This separation makes it easier to manage application changes independently from AWS infrastructure and Kubernetes deployment definitions.

- **Application repository:** [sd4653_msa](https://github.com/cuongnguyenmanh3-bit/sd4653_msa)
- **Infrastructure repository:** [sd4653_aws_infrastructure](https://github.com/cuongnguyenmanh3-bit/sd4653_aws_infrastructure)

## 2. Provision AWS Resources

Provision the AWS infrastructure required to run the CI/CD pipeline and Kubernetes workloads. The setup uses an EC2 instance for Jenkins and an Amazon EKS cluster as the deployment target. Verify that the EKS cluster and its worker nodes are available before deploying applications.

**Evidence:** AWS resource configuration and provisioning screenshots.

![AWS provisioning evidence 1](image-1.png)

![AWS provisioning evidence 2](image.png)

![AWS provisioning evidence 3](image-28.png)

![AWS provisioning evidence 4](image-29.png)

![AWS provisioning evidence 5](image-30.png)

## 3. Install Docker and Jenkins

Install Docker to support container image builds and Jenkins to automate the build and deployment workflow. Jenkins runs on the EC2 instance and executes pipeline stages such as source checkout, application build, container image creation, and publishing. Confirm that the Jenkins service is running and that its web interface is accessible.

**Evidence:** Docker and Jenkins installation screenshot.

![Docker and Jenkins installation](image-2.png)

## 4. Set Up the Jenkins CI/CD Pipeline

Configure a Jenkins pipeline connected to the application repository. The pipeline automates the steps required to build and package the application, produce a Docker image, and publish it to the configured container registry. The deployment workflow can then update the Kubernetes manifests in Git so that Argo CD detects the desired application version.

Review the Jenkins console output and stage results to confirm that each configured stage completes successfully. The screenshots below document the pipeline configuration and execution.

![Jenkins pipeline evidence 1](image-3.png)

![Jenkins pipeline evidence 2](image-4.png)

![Jenkins pipeline evidence 3](image-5.png)

![Jenkins pipeline evidence 4](image-8.png)

![Jenkins pipeline evidence 5](image-9.png)

![Jenkins pipeline evidence 6](image-6.png)

![Jenkins pipeline evidence 7](image-7.png)

## 5. GitOps Deployment with Argo CD

Install Argo CD inside the Amazon EKS cluster to manage Kubernetes deployments using GitOps. Although `kubectl` commands may be executed from EC2, Argo CD itself runs as Kubernetes workloads on EKS worker nodes.

Configure an Argo CD Application to reference the repository path containing the Kubernetes manifests. Argo CD compares the desired state stored in Git with the live state in EKS and synchronizes changes according to the application's sync policy. Verify that the application reaches **Synced** and **Healthy** status and that its pods are running.

**Evidence:** Argo CD installation, application configuration, synchronization, and deployment screenshots.

![Argo CD evidence 1](image-11.png)

![Argo CD evidence 2](image-12.png)

![Argo CD evidence 3](image-18.png)

![Argo CD evidence 4](image-17.png)

![Argo CD evidence 5](image-16.png)

![Argo CD evidence 6](image-20.png)

![Argo CD evidence 7](image-19.png)

## 6. Set Up Prometheus and Grafana to Monitor EKS Resources

Deploy Prometheus and Grafana for observability of the EKS environment. Prometheus collects metrics from Kubernetes components and configured exporters, while Grafana provides dashboards for exploring resource usage and workload health.

Use the dashboards to inspect relevant metrics such as CPU usage, memory consumption, and pod or node status. Verify that Prometheus targets are healthy and that Grafana can query the configured Prometheus data source.

**Evidence:** Monitoring installation, configuration, and dashboard screenshots.

![Monitoring evidence 1](image-25.png)

![Monitoring evidence 2](image-26.png)

![Monitoring evidence 3](image-22.png)

![Monitoring evidence 4](image-23.png)

![Monitoring evidence 5](image-27.png)

![Monitoring evidence 6](image-24.png)
