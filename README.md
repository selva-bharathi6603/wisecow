# Wisecow on Kubernetes

Based on https://github.com/nyrahul/wisecow

## Architecture
- CI/CD: GitHub push -> Actions build -> GHCR -> self-hosted runner -> minikube
- Traffic: client -> HTTPS -> nginx sidecar (TLS) -> wisecow:4499

## Layout
- `Dockerfile`: application image
- `k8s/`: Deployment, Service, nginx ConfigMap
- `.github/workflows/ci-cd.yml`: build, push and deploy
- `scripts/system_health.sh`: system health monitor
- `scripts/app_health_checker.py`: application health checker

## Run
1. `minikube start`
2. `openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout tls.key -out tls.crt -subj /CN=localhost -addext subjectAltName=DNS:localhost -addext keyUsage=digitalSignature,keyEncipherment,keyCertSign`, then `kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key`
3. `kubectl apply -f k8s/`
4. `kubectl port-forward service/wisecow-service 8443:443`
5. `curl --cacert tls.crt https://localhost:8443`

## Notes
- The certificate is self-signed for local use.
- The Service also exposes plain HTTP on port 80.
- Deployment needs the self-hosted runner to be online.

## Screenshots
![Pipeline](docs/screenshots/actions.png)
![Pods](docs/screenshots/pods.png)
![TLS](docs/screenshots/tls.png)
![System health](docs/screenshots/health.png)
![App checker](docs/screenshots/checker.png)
