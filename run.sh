(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg5" ]; then
  [ -d devops-pg5 ] || git clone https://github.com/Pranav-Hathwar/devops-pg5.git
  cd devops-pg5
fi
docker compose version >/dev/null 2>&1 || { sudo apt-get update; sudo apt-get install -y docker-compose-plugin; }
docker --version
docker compose version
docker compose up -d --build
docker compose ps
echo "Waiting for Jenkins to start"
n=0
until curl -fs http://localhost:8080/login >/dev/null 2>&1; do
  n=$((n+1))
  [ "$n" -lt 90 ] || { echo "Jenkins did not start"; docker compose logs --tail 20; exit 1; }
  sleep 2
done
echo "Jenkins is running at http://localhost:8080"
if docker exec jenkins-ci test -f /var/jenkins_home/secrets/initialAdminPassword; then
  echo "Initial admin password:"
  docker exec jenkins-ci cat /var/jenkins_home/secrets/initialAdminPassword
fi
docker images
echo "Stop it with: docker rm -f jenkins-ci"
)
