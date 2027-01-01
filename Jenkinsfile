pipeline {
    agent any
    triggers { githubPush() }

    environment {
        AWS_REGION   = 'ap-south-1'
        CLUSTER_NAME = 'cluster1'
        ACCOUNT_ID   = sh(returnStdout: true, script: 'aws sts get-caller-identity --query Account --output text').trim()
        REGISTRY     = "${ACCOUNT_ID}.dkr.ecr.ap-south-1.amazonaws.com"
        IMAGE        = "${REGISTRY}/website:${BUILD_NUMBER}"
    }

    stages {
        stage('Clone Code') {
            steps { checkout scm }
        }
        stage('SonarQube Check') {
            steps {
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                    docker run --rm --user "$(id -u):$(id -g)" \
                      -e SONAR_TOKEN -e SONAR_HOST_URL=https://sonarcloud.io \
                      -e SONAR_USER_HOME=/usr/src/.sonar \
                      -v "$WORKSPACE:/usr/src" sonarsource/sonar-scanner-cli \
                      -Dsonar.organization=surajpawar3074-tech \
                      -Dsonar.projectKey=surajpawar3074-tech_End-to-End-Devops-Pipeline \
                      -Dsonar.working.directory=/usr/src/.scannerwork \
                      -Dsonar.sources=. \
                      -Dsonar.exclusions="**/*.min.js,**/*.min.css,.sonar/**,.scannerwork/**" \
                      -Dsonar.qualitygate.wait=true
                    '''
                }
            }
        }
        stage('Build Docker Image') {
            steps { sh 'docker build --pull -t $IMAGE .' }
        }
        stage('Trivy Scan') {
            steps { sh 'trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 $IMAGE' }
        }
        stage('Push to ECR') {
            steps {
                sh '''
                aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $REGISTRY
                docker push $IMAGE
                '''
            }
        }
        stage('Deploy to EKS') {
            steps {
                sh '''
                aws eks update-kubeconfig --region $AWS_REGION --name $CLUSTER_NAME
                sed -i "s|IMAGE_PLACEHOLDER|$IMAGE|" k8s/deployment.yml
                kubectl apply -f k8s/
                kubectl rollout status deployment/website --timeout=180s
                git checkout k8s/deployment.yml
                '''
            }
        }
    }

    post {
        success {
            mail to: "${env.ALERT_EMAIL}",
                 subject: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "Deployment successful.\n${env.BUILD_URL}"
        }
        failure {
            mail to: "${env.ALERT_EMAIL}",
                 subject: "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "Pipeline failed. Check the log:\n${env.BUILD_URL}console"
        }
    }
}
