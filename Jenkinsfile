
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
                    helm lint ./person-registration
                '''
            }
        }

        stage('Docker Access Check') {
            steps {
                sh '''
                    echo "Checking Docker access..."
                    whoami
                    docker version
                    docker ps
                '''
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
    }
}
