pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        skipDefaultCheckout(true)
    }

    /*
     * Check GitHub every 2 minutes.
     * A build starts only when Jenkins detects a new commit.
     */
    triggers {
        pollSCM('H/2 * * * *')
    }

    parameters {
        string(
            name: 'DOCKERHUB_USERNAME',
            defaultValue: 'farhan014',
            description: 'Docker Hub username'
        )

        string(
            name: 'DOCKERHUB_REPOSITORY',
            defaultValue: 'portfolio-image',
            description: 'Docker Hub repository name'
        )
    }

    environment {
        LOCAL_IMAGE = "portfolio-local:${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Validate') {
            steps {
                sh '''
                    test -s index.html
                    test -s styles.css
                    test -s script.js
                    test -s Dockerfile
                '''
            }
        }

        stage('Build') {
            steps {
                sh 'docker build --pull --tag "$LOCAL_IMAGE" .'
            }
        }

        stage('Tag') {
            steps {
                script {
                    if (!params.DOCKERHUB_USERNAME?.trim()) {
                        error('DOCKERHUB_USERNAME is required.')
                    }

                    if (!params.DOCKERHUB_REPOSITORY?.trim()) {
                        error('DOCKERHUB_REPOSITORY is required.')
                    }

                    env.REMOTE_IMAGE =
                        "${params.DOCKERHUB_USERNAME.toLowerCase()}/${params.DOCKERHUB_REPOSITORY.toLowerCase()}"
                }

                sh '''
                    docker tag "$LOCAL_IMAGE" "$REMOTE_IMAGE:$BUILD_NUMBER"
                    docker tag "$LOCAL_IMAGE" "$REMOTE_IMAGE:latest"
                '''
            }
        }

        stage('Docker Hub Login') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" |
                        docker login \
                            --username "$DOCKERHUB_USER" \
                            --password-stdin
                    '''
                }
            }
        }

        stage('Push') {
            steps {
                sh '''
                    docker push "$REMOTE_IMAGE:$BUILD_NUMBER"
                    docker push "$REMOTE_IMAGE:latest"
                '''
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }

        success {
            echo 'CI completed: the Docker image was published to Docker Hub. Deployment remains manual.'
        }

        failure {
            echo 'CI failed. Check the Jenkins console output.'
        }
    }
}