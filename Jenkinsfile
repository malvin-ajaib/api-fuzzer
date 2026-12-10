pipeline {
    agent {
        node {
            label 'builtin'
        }
    }

    stages {
        stage('Install Dependencies') {
            steps {
                sh './setup.sh'
            }
        }

        stage('Run Test') {
            steps {
                script {
                    if (params.blackbox) {
                        catchError(buildResult: 'SUCCESS', stageResult: 'FAILURE') {
                            sh "./run_collectionless.sh ${params.service}  --blackbox"
                        }
                    }
                    else {
                        catchError(buildResult: 'SUCCESS', stageResult: 'FAILURE') {
                            sh "./run_collectionless.sh ${params.service}"
                        }
                    }
                }
            }
        }

        stage('Publish Report') {
            steps {
                sh './report_upload.sh'
            }
        }
    }
    post {
        always {
            cleanWs()
        }
    }
}
