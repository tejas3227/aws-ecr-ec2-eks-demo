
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

        // Stage 1: Checkout source code from GitHub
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

        // Stage 2: Validate Python syntax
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

        // Stage 3: Validate Helm chart
        stage('Helm Lint') {
            steps {
                sh '''
                    set -eu

                    echo "Validating Helm chart..."
                    helm lint ./person-registration
                '''
            }
        }

        // Stage 4: Verify Docker access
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

        // Stage 5: Build Docker image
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

        // Stage 6: Authenticate with ECR and push image
        stage('ECR Login and Push') {
            steps {
                sh '''
                    set -eu

                    AWS_REGION="ap-south-1"

                    AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
                        --query Account --output text)

                    ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
                    ECR_REPOSITORY="person-registration-app"

                    IMAGE_URI=$(cat image-uri.txt)
                    IMAGE_TAG="${IMAGE_URI##*:}"

                    echo "Authenticating with AWS ECR..."

                    aws ecr get-login-password --region "$AWS_REGION" \
                        | docker login \
                            --username AWS \
                            --password-stdin "$ECR_REGISTRY"

                    echo "Pushing Docker image to ECR..."

                    docker push "$IMAGE_URI"

                    echo "Verifying image in ECR..."

                    aws ecr describe-images \
                        --region "$AWS_REGION" \
                        --repository-name "$ECR_REPOSITORY" \
                        --image-ids imageTag="$IMAGE_TAG" \
                        --query 'imageDetails[0].{ImageTag:imageTags[0],Digest:imageDigest,UploadedAt:imagePushedAt}' \
                        --output table

                    echo "Image successfully pushed to ECR"
                '''
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check the Console Output for errors.'
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
