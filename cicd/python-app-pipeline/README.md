# Python app pipeline

An Azure DevOps YAML pipeline that builds, tests, scans, packages and publishes
a small Python app. SonarQube is a blocking quality gate, Trivy scans the
container image, and JFrog Artifactory stores what gets released.

The app (`slowtests`) is deliberately tiny: it lists the slowest test cases in
a JUnit XML report. The pipeline is the point.

## How it fits together

```
GitHub (this repo) ──► Azure DevOps: pipelines, variable groups
                                  │ runs jobs on
                                  ▼
  Lab VM: self-hosted agent ──► SonarQube (Docker, same VM)
                                  │ push image and wheel
                                  ▼
                        JFrog Artifactory
```

Two pipelines share the same stage templates:

| Stage | What happens | ci.yml | release.yml |
|---|---|---|---|
| Build | work out the version from Git tags, build the wheel once | yes | yes |
| Test | pytest, with JUnit and coverage reports on the run | yes | yes |
| Scan | SonarQube analysis; a failed quality gate fails the run | main only | yes |
| Package | Docker image from that wheel, version check, Trivy scan | | yes |
| Publish | image and wheel to Artifactory, plus build info | | yes |

- `ci.yml` runs on pushes to any branch and on PRs into `main`.
- `release.yml` runs on tags `vX.Y.Z`.

## Key ideas

- **Build once, promote the same bits.** The wheel is built in the first
  stage. Later stages download it as an artifact instead of rebuilding, and
  the image installs that exact wheel.
- **Version from Git tags.** `scripts/version-from-git.sh` turns the nearest
  `vX.Y.Z` tag into the version: `0.2.0` on the tag, `0.2.1-dev.3` three
  commits later. Nobody edits a version file to release.
- **Gates that block.** The SonarQube quality gate and the Trivy scan both
  fail the run. If either fails, nothing is published.
- **Templates, not copies.** Each stage lives once in `pipelines/templates/`.
  Both pipelines call the templates with parameters.
- **No secrets in the repo.** Tokens live in Azure DevOps variable groups,
  each linked only to the job that needs it, and reach scripts through `env:`.
- **Self-hosted agent.** The agent runs on the same VM as SonarQube, so the
  scan can reach it. Fork PRs are not built on it.

## Layout

```
pipelines/ci.yml                     CI: build, test, scan on main
pipelines/release.yml                release: all five stages
pipelines/templates/                 build-test, sonar-scan, publish stages
scripts/version-from-git.sh          SemVer from the nearest release tag
sonar-project.properties             what SonarQube analyses
infra/docker-compose.yml             SonarQube Community Build
src/slowtests/  tests/               the app and its tests
Dockerfile                           installs the built wheel, no rebuild
```

## Quick guide

**You need:** a Linux VM (Ubuntu 24.04 or Rocky 9, 6 GB RAM or more) with
Docker, Python 3.12, SonarScanner CLI, JFrog CLI and Trivy; an Azure DevOps
organization; and a JFrog Artifactory instance.

1. **SonarQube.** Elasticsearch inside it refuses to start while the host's
   `vm.max_map_count` is below 524288. Ubuntu 24.04 already ships 1048576;
   Rocky 9 keeps the kernel default of 65530. Raise it only when it is lower,
   so a higher default isn't cut down (the file persists across reboots):

   ```bash
   [ "$(sysctl -n vm.max_map_count)" -ge 524288 ] || {
     echo 'vm.max_map_count=524288' | sudo tee /etc/sysctl.d/99-sonarqube.conf
     sudo sysctl --system
   }
   docker compose -f infra/docker-compose.yml up -d
   ```

   Create the project `slowtests` and a token for it. Create a quality gate
   with one condition, Coverage is less than 80% on **Overall Code**, and
   assign it to `slowtests` (the default gate only checks new code).
2. **Artifactory.** A Docker and a PyPI local repository (PyPI needs a paid
   plan or the trial; the free Container Registry has none), plus an access
   token and your username.
3. **Azure DevOps.**
   - A self-hosted agent pool `lab`, with the agent on the VM. Its user must
     be in the `docker` group.
   - Two variable groups in Pipelines → Library (mark tokens secret):

     | Group | Variables |
     |---|---|
     | `sonarqube-lab` | `SONAR_HOST_URL` = `http://localhost:9000`, `SONAR_TOKEN` |
     | `jfrog-lab` | `JFROG_URL`, `JFROG_USER`, `JFROG_TOKEN`, `JFROG_DOCKER_REPO`, `JFROG_PYPI_REPO` |

   - Two pipelines from existing YAML:
     `/cicd/python-app-pipeline/pipelines/ci.yml` and `.../release.yml`.
   - Disable builds of PRs from forks: the agent is your own VM, so fork
     code would run on it.
4. **Run CI.** Push a branch or open a PR into `main`.
5. **Release.** Tag a commit on `main` and push the tag:

   ```bash
   git tag -a v0.1.0 -m "slowtests 0.1.0"
   git push origin v0.1.0
   ```

   The release pipeline runs all five stages and publishes `0.1.0` to
   Artifactory.

To try the app and tests without the pipeline:

```bash
python3.12 -m venv .venv
.venv/bin/pip install -e ".[test]"
.venv/bin/pytest

# then the scan and quality gate, against SonarQube on this machine
read -rsp 'SonarQube token: ' SONAR_TOKEN && export SONAR_TOKEN
SONAR_HOST_URL=http://localhost:9000 sonar-scanner -Dsonar.qualitygate.wait=true
```

`read -rsp` keeps the token out of your shell history.

## Pipeline runs

Screenshots from the lab: Ubuntu 24.04 VM on Azure, self-hosted agent,
Azure DevOps Services, SonarQube Community Build, JFrog Artifactory (cloud).

**CI on main: build, test, scan**

![Green CI run](screenshots/ci-green-run.png)

**Coverage drops below 80%: the quality gate stops the run**

![Quality gate failing](screenshots/sonarqube-quality-gate-blocking.png)

**Release from tag v0.1.0: all five stages**

![Green release run](screenshots/release-green-run.png)

**Trivy scan in Package: no fixable HIGH or CRITICAL findings**

![Trivy scan](screenshots/trivy-security-scan-logs.png)

**Published to Artifactory: the image and the wheel, version 0.1.0**

![Image in Artifactory](screenshots/image-publish-jfrog.png)

![Wheel in Artifactory](screenshots/artifactory-pypi-publish.png)

![Both packages in Artifactory](screenshots/artifactory-packages.png)
