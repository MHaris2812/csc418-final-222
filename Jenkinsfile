pipeline {
    agent any

    options {
        timestamps()                                   // time on every log line
        disableConcurrentBuilds()                      // one deployment at a time
        buildDiscarder(logRotator(numToKeepStr: '10')) // save disk space
    }

    triggers {
        pollSCM('H/2 * * * *')                         // check GitHub every 2 minutes
    }

    environment {
        APP      = 'shopcalc-222'                      // image and container name
        APP_PORT = '8222'                              // 8000 + 222
        REG_NO   = 'FA23-BSE-222'
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'        // tests already passed above
                archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
            }
        }

        stage('Docker Image') {
            steps {
                sh 'docker build -t $APP:$BUILD_NUMBER .'
            }
        }

        stage('Approval') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {   // no answer = build aborted
                    input message: "Deploy build ${env.BUILD_NUMBER}?", ok: 'Deploy'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f $APP || true
                    docker run -d --name $APP \
                        --restart unless-stopped \
                        -e REG_NO=$REG_NO \
                        -p $APP_PORT:8080 \
                        $APP:$BUILD_NUMBER
                '''
            }
        }

        stage('Smoke Test') {
            steps {
                sh '''
                    check() {
                        actual=$(curl -fsS --retry 10 --retry-delay 2 --retry-all-errors \
                            "http://localhost:$APP_PORT/score?x=$1")
                        echo "score($1) = $actual, expected $2"
                        [ "$actual" = "$2" ]
                    }
                    check 5 41
                    check 10 81
                '''
            }
        }
    }

    post {
        success {
            echo "Build ${env.BUILD_NUMBER} is live on port ${env.APP_PORT}"
        }
        failure {
            echo 'Pipeline FAILED. Open the red stage to see why.'
        }
        aborted {
            echo 'Not approved in time or rejected. Nothing was deployed.'
        }
        always {
            // Image cleanup: delete every shopcalc-222 image except the one in use
            sh '''
                in_use=$(docker inspect -f '{{.Config.Image}}' $APP 2>/dev/null || true)
                echo "Keeping image: ${in_use:-none}"
                for image in $(docker images $APP --format '{{.Repository}}:{{.Tag}}'); do
                    if [ "$image" != "$in_use" ]; then
                        docker rmi "$image" || true
                    fi
                done
                docker image prune -f
            '''
        }
    }
}
