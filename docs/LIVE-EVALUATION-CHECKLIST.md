# Live Evaluation Checklist

## URLs

- GitHub: `https://github.com/farhan065/devops-portfolio-ci`
- Docker Hub: `https://hub.docker.com/r/<dockerhub-username>/portfolio-image`
- Jenkins: `http://localhost:8081`
- Portfolio: `http://localhost:8080`

## Before the evaluator arrives

- [ ] Run `vagrant up` and confirm the VM is running.
- [ ] Confirm Jenkins opens and Build History contains a successful run.
- [ ] Confirm Docker Hub contains `latest` and a numbered tag.
- [ ] Stop and remove any old demo container: `docker rm -f portfolio`.
- [ ] Keep the GitHub repository, Jenkins job, Docker Hub Tags page, and terminal ready in separate tabs.

## Demonstration order

1. Show the GitHub source, Dockerfile, and Jenkinsfile.
2. Show the successful Jenkins stages and build history.
3. Show the two Docker Hub image tags.
4. Enter the VM with `vagrant ssh`.
5. Run `docker pull <username>/portfolio-image:latest`.
6. Run `docker run -d --name portfolio -p 8080:80 <username>/portfolio-image:latest`.
7. Run `docker ps` and `curl -I http://localhost:8080`.
8. Open `http://localhost:8080` in the browser.
9. Explain: Jenkins completed CI and publishing; deployment was performed manually.

## Do not show

- Docker Hub token
- Jenkins passwords
- Initial Jenkins unlock password
- Any credential value or unmasked secret
