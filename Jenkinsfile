
pipeline {
    agent {
        label 'linux-agent'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                sh '''
                    echo "Repository checkout successful"
                    echo "Current commit:"
                    git rev-parse --short HEAD
                '''
            }
        }

        stage('Python Syntax Validation') {
            steps {
                sh '''
                    set -eu

                    python3 - <<'PY'
import ast
from pathlib import Path

source = Path("app.py").read_text()
ast.parse(source)

print("Python syntax validation passed")
PY
                '''
            }
        }

        stage('Helm Lint') {
            steps {
                sh '''
                    set -eu

                    echo "Validating Helm chart..."
                    helm lint ./person-registration
                '''
            }
        }

        stage('Docker Access Check') {
            steps {
                sh '''
                    set -eu

                    echo "Checking Docker access..."
                    whoami
                    docker version
                    docker ps
                '''
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                    set -eu

                    AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
                        --query Account --output text)

                    AWS_REGION="ap-south-1"
                    ECR_REPOSITORY="person-registration-app"

                    IMAGE_TAG=$(git rev-parse --short=12 HEAD)

                    IMAGE_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}"

                    echo "Building Docker image: ${IMAGE_URI}"

                    docker build --pull -t "$IMAGE_URI" .

                    echo "Docker image built successfully"

                    docker image inspect "$IMAGE_URI" \
                        --format 'Image ID: {{.Id}}'

                    echo "$IMAGE_URI" > image-uri.txt
                '''

                archiveArtifacts artifacts: 'image-uri.txt',
                                 fingerprint: true
            }
        }
    }

    post {
        success {
            echo 'CI Pipeline completed successfully!'
        }

        failure {
            echo 'CI Pipeline failed. Check the stage logs.'
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
