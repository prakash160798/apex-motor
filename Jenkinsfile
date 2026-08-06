// =========================================================
// Apex Motors — Jenkins Declarative Pipeline
// GitHub -> Docker Build -> Docker Hub -> Terraform -> EC2
// =========================================================

pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '15'))
    }

    environment {
        DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials')      // Jenkins credential ID (username/password)
        DOCKER_IMAGE_NAME      = 'yourdockerhubuser/apex-motors'
        IMAGE_TAG              = "${env.BUILD_NUMBER}"
        EC2_SSH_CREDENTIALS    = credentials('ec2-ssh-key')                // Jenkins SSH private key credential ID
        EC2_HOST               = credentials('ec2-public-ip')              // Jenkins secret text credential ID
        TF_WORKDIR             = 'infra'
    }

    stages {

        stage('Checkout Source Code') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh """
                    docker build -t ${DOCKER_IMAGE_NAME}:${IMAGE_TAG} -t ${DOCKER_IMAGE_NAME}:latest .
                """
            }
        }

        stage('Login to Docker Hub') {
            steps {
                sh """
                    echo "${DOCKERHUB_CREDENTIALS_PSW}" | docker login -u "${DOCKERHUB_CREDENTIALS_USR}" --password-stdin
                """
            }
        }

        stage('Push Docker Image') {
            steps {
                sh """
                    docker push ${DOCKER_IMAGE_NAME}:${IMAGE_TAG}
                    docker push ${DOCKER_IMAGE_NAME}:latest
                """
            }
        }

        stage('Terraform Init') {
            steps {
                dir("${TF_WORKDIR}") {
                    sh 'terraform init -input=false'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir("${TF_WORKDIR}") {
                    sh 'terraform validate'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                dir("${TF_WORKDIR}") {
                    sh 'terraform plan -input=false -out=tfplan'
                }
            }
        }

        stage('Terraform Apply') {
            steps {
                dir("${TF_WORKDIR}") {
                    sh 'terraform apply -input=false -auto-approve tfplan'
                }
            }
        }

        stage('Connect to EC2 & Deploy Container') {
            steps {
                sshagent(credentials: ['ec2-ssh-key']) {
                    sh """
                        ssh -o StrictHostKeyChecking=no ubuntu@${EC2_HOST} '
                            docker pull ${DOCKER_IMAGE_NAME}:${IMAGE_TAG} &&
                            docker stop apex-motors || true &&
                            docker rm apex-motors || true &&
                            docker run -d --name apex-motors --restart unless-stopped -p 80:80 ${DOCKER_IMAGE_NAME}:${IMAGE_TAG}
                        '
                    """
                }
            }
        }

        stage('Health Check') {
            steps {
                script {
                    sh """
                        for i in \$(seq 1 10); do
                            if curl -sf http://${EC2_HOST}/healthz; then
                                echo "Health check passed"
                                exit 0
                            fi
                            echo "Waiting for site to come up... (\$i/10)"
                            sleep 6
                        done
                        echo "Health check FAILED"
                        exit 1
                    """
                }
            }
        }

        stage('Deployment Success Notification') {
            steps {
                echo "✅ Apex Motors deployed successfully: http://${EC2_HOST}"
                // Optional: Slack / email notification step goes here.
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }
        failure {
            echo '❌ Pipeline failed — check the stage logs above.'
        }
    }
}
