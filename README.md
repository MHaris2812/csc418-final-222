# csc418-final-222

ShopCalc: a small Java calculator with a full CI/CD and monitoring setup.
CSC418 Final Lab, FA23-BSE-222 (N = 222).

| Parameter | Value |
|---|---|
| App port | 8222 |
| Score formula | `/score?x=` returns x * 8 + 1 |
| HighCPU threshold | 70% |
| Scrape interval | 10s |
| Image and container name | shopcalc-222 |

## What is where

| Path | Purpose |
|---|---|
| `src/` | App and JUnit tests |
| `Dockerfile` | Java 17 container image |
| `.github/workflows/ci.yml` | GitHub Actions: tests, then amd64 and arm64 build |
| `Jenkinsfile` | Jenkins: build, test, package, image, approval, deploy, smoke test |
| `ansible/` | Installs node_exporter and Prometheus with alert rules |
| `scripts/setup-instance.sh` | One-time setup of the EC2 instance |

## Commands

```bash
mvn test                                                          # run the tests
cd ansible && ansible-playbook -i inventory.ini playbook.yml      # install monitoring
curl "http://localhost:8222/score?x=5"                            # returns 41
```
