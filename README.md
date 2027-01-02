# End-to-End DevOps Pipeline on AWS EKS

**By Surajsinh Pawar**

A `git push` to GitHub checks the code, builds a Docker image, scans it and deploys a website to Amazon EKS. The website runs on **https://surajsinhpawar.in**, scales automatically, is monitored with Prometheus and Grafana, and sends email alerts.

> The live setup may be switched off to avoid AWS cost. The screenshots below were taken while it was running.

## Architecture

```mermaid
flowchart TD
    A[Developer: git push] --> B[GitHub webhook]
    B --> C[Jenkins on EC2]
    C --> D[SonarQube Cloud quality gate]
    D --> E[Docker build, non-root image]
    E --> F[Trivy image scan]
    F --> G[Amazon ECR]
    G --> H[Amazon EKS: Deployment + HPA]
    H --> I[Ingress / AWS Load Balancer]
    I --> J[Route 53 + ACM: HTTPS website]
    H --> K[Prometheus + Grafana]
    K --> L[Email alerts]
```

## Tools

| Area | Tool |
|---|---|
| Source code | Git, GitHub |
| CI/CD | Jenkins (declarative pipeline) |
| Code quality | SonarQube Cloud |
| Security scan | Trivy |
| Container | Docker, nginx-unprivileged |
| Registry | Amazon ECR |
| Orchestration | Amazon EKS, HPA, Ingress |
| DNS and HTTPS | Route 53, AWS Certificate Manager |
| Monitoring | Prometheus, Grafana, Alertmanager, Node Exporter |

## Key points

- **No AWS access keys stored in Jenkins.** The EC2 server uses an IAM role.
- **The pipeline stops on a failed check.** A failed quality gate or a HIGH/CRITICAL vulnerability with a fix available blocks the deployment.
- **The container runs as a non-root user** on port 8080.
- **Auto scaling:** 2 to 5 pods, based on 50% CPU.
- **Alerts:** server down, website pods down, and HPA at maximum.

## Repository structure

```
.
├── Dockerfile
├── .dockerignore
├── Jenkinsfile
├── k8s/
│   ├── deployment.yml
│   ├── service.yml
│   ├── hpa.yml
│   └── ingress.yml
├── screenshots/
└── README.md
```

## Pipeline stages

`Clone Code → SonarQube Check → Build Docker Image → Trivy Scan → Push to ECR → Deploy to EKS → Email`

# Project proof

## 1. CI/CD pipeline

**All pipeline stages successful**

![All pipeline stages successful](screenshots/06-pipeline-success.png)

**SonarQube Cloud quality gate passed**

![SonarQube Cloud quality gate passed](screenshots/02-sonarqube-passed.png)

**Trivy scan with 0 HIGH/CRITICAL findings**

![Trivy scan with 0 HIGH/CRITICAL findings](screenshots/07-trivy-clean.png)

**Image pushed to Amazon ECR**

![Image pushed to Amazon ECR](screenshots/09-ecr-image.png)

**Email after a successful deployment**

![Email after a successful deployment](screenshots/08-email-build-success.png)

## 2. AWS infrastructure

**Jenkins server and worker nodes, with IAM role attached**

![Jenkins server and worker nodes, with IAM role attached](screenshots/10-ec2-instances-iam-role.png)

**EKS managed node group**

![EKS managed node group](screenshots/11-eks-node-group.png)

**Pods, HPA and Ingress**

![Pods, HPA and Ingress](screenshots/01-pods-hpa-ingress.png)

## 3. Domain and HTTPS

**ACM certificate issued**

![ACM certificate issued](screenshots/12-acm-certificate.png)

**Route 53 records**

![Route 53 records](screenshots/13-route53-records.png)

**Website live over HTTPS**

![Website live over HTTPS](screenshots/14-website-https.png)

## 4. Auto scaling

**Under load: pods scale from 2 to 5**

![Under load: pods scale from 2 to 5](screenshots/15-hpa-scale-up.png)

**After load: pods return to 2**

![After load: pods return to 2](screenshots/16-hpa-scale-down.png)

## 5. Monitoring

**Grafana server status: all UP**

![Grafana server status: all UP](screenshots/19-grafana-servers-up.png)

**Server status during a DOWN test**

![Server status during a DOWN test](screenshots/20-grafana-server-down.png)

**Cluster resource dashboard**

![Cluster resource dashboard](screenshots/23-grafana-cluster.png)

**Website pod dashboard**

![Website pod dashboard](screenshots/24-grafana-pods.png)

**Node Exporter: Jenkins server**

![Node Exporter: Jenkins server](screenshots/25-node-exporter-jenkins.png)

**Node Exporter: worker node**

![Node Exporter: worker node](screenshots/26-node-exporter-worker.png)

## 6. Email alerts

**ServerDown alert**

![ServerDown alert](screenshots/21-alert-server-down.png)

**ServerDown resolved**

![ServerDown resolved](screenshots/22-alert-server-resolved.png)

**WebsitePodsDown alert**

![WebsitePodsDown alert](screenshots/17-alert-pods-down.png)

**WebsitePodsDown resolved**

![WebsitePodsDown resolved](screenshots/18-alert-pods-resolved.png)

## 7. Problems I solved

### Trivy blocked a vulnerable image

The nginx base image (1.30.6) had 4 CRITICAL and 2 HIGH vulnerabilities, so the pipeline stopped before the push to ECR. I updated the base image to 1.30.7 and ran the pipeline again.

**Trivy found 6 vulnerabilities**

![Trivy found 6 vulnerabilities](screenshots/03-trivy-found-vulnerabilities.png)

### Dockerfile parse error

The `FROM` line in the Dockerfile was broken. I fixed the line and pushed again.

**Docker build failed on the FROM line**

![Docker build failed on the FROM line](screenshots/04-dockerfile-error.png)

**Email after the failed build**

![Email after the failed build](screenshots/05-email-build-failed.png)

### Other fixes

- **Jenkins could not use Docker:** added the `jenkins` user to the `docker` group and restarted Jenkins.
- **Load balancer URL showed 404:** this is expected, because the Ingress accepts only the host `surajsinhpawar.in`.

## Author

**Surajsinh Pawar**, aspiring Cloud and DevOps Engineer  
GitHub: [surajpawar3074-tech](https://github.com/surajpawar3074-tech)
