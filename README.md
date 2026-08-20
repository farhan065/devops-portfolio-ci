# Portfolio Website CI with Jenkins, Docker, and Docker Hub

This repository is a complete implementation of the supplied DevOps lab assignment. It contains:

- A responsive one-page portfolio built with plain HTML, CSS, and JavaScript
- A Dockerfile that serves the portfolio with Nginx
- A Jenkins declarative pipeline with the required CI stages
- A Vagrantfile that creates an Ubuntu VM in Oracle VirtualBox
- A provisioning script that installs Docker Engine, Java, and Jenkins
- A live-evaluation checklist and troubleshooting guide

The pipeline performs **continuous integration only**. It checks out the code, validates it, builds the image, tags it, signs in to Docker Hub using a protected Jenkins credential, and pushes the image. It does **not** deploy a container. Pulling and running the published image is a separate manual step, exactly as required by the assignment.

## 1. Understand the finished architecture

```mermaid
flowchart LR
    A[GitHub repository] --> B[Jenkins CI]
    B --> C[Build and tag image]
    C --> D[Docker Hub]
    D --> E[Manual pull and run]
    E --> F[Browser verification]
```

The VM runs two services on different ports:

| Service | VM port | Windows host URL | Purpose |
|---|---:|---|---|
| Jenkins | 8081 | `http://localhost:8081` | CI dashboard |
| Portfolio container | 8080 | `http://localhost:8080` | Manual deployment verification |

The VM also has the private IP `192.168.56.10`, so the same pages are normally available at `http://192.168.56.10:8081` and `http://192.168.56.10:8080`.

## 2. Before you begin

You need:

- Windows 10 or 11, 64-bit
- At least 8 GB RAM; 16 GB is more comfortable
- At least 25 GB free disk space
- Internet access while the VM and packages are downloaded
- Your existing GitHub and Docker Hub accounts
- Oracle VirtualBox and Vagrant installers
- Git for Windows

You do **not** need Docker Desktop on Windows for this design. Docker Engine will run inside the Ubuntu VM.

### 2.1 Confirm hardware virtualization

1. Press `Ctrl + Shift + Esc` to open Task Manager.
2. Select **Performance**.
3. Select **CPU**.
4. Find **Virtualization** near the lower-right side.
5. It should say **Enabled**.

If it says **Disabled**, restart the computer and enter BIOS/UEFI settings. Enable Intel VT-x/Intel Virtualization Technology or AMD-V/SVM Mode. The exact menu differs by laptop or motherboard vendor.

Do not disable Hyper-V pre-emptively. Current VirtualBox versions can work with Windows virtualization features, although performance may be slower. Only investigate Hyper-V if VirtualBox reports a specific virtualization error.

## 3. Install and verify Oracle VirtualBox

Official reference: [Oracle VirtualBox User Guide](https://www.virtualbox.org/manual/)

1. Close other programs that use network adapters or virtual machines.
2. Right-click the VirtualBox Windows installer and select **Run as administrator**.
3. Select **Next** on the welcome screen.
4. Keep the default installation location and default features.
5. Python support is not required for this lab. If the installer warns about missing Python dependencies, you may continue because Vagrant uses the VirtualBox command-line interface, not the optional Python API.
6. Accept the warning that network connections may be reset temporarily.
7. Select **Install**.
8. Approve Oracle network, USB, and virtualization driver prompts.
9. Select **Finish**.
10. Restart Windows if the installer requests it.

Do not create a VM manually in the VirtualBox interface. Vagrant will create and configure the VM from the supplied `Vagrantfile`.

Open a new PowerShell window and run:

```powershell
VBoxManage --version
```

If PowerShell cannot find `VBoxManage`, close and reopen PowerShell. If it still fails, confirm that `C:\Program Files\Oracle\VirtualBox` exists and is included in the Windows `Path` environment variable.

The VirtualBox Extension Pack is not required for this assignment.

## 4. Install and verify Vagrant

Official reference: [Install Vagrant](https://developer.hashicorp.com/vagrant/install)

1. Run the Vagrant Windows AMD64 installer as administrator.
2. Select **Next**.
3. Accept the license agreement.
4. Keep the default installation location.
5. Select **Install** and approve the administrator prompt.
6. Select **Finish**.
7. Restart Windows, or at minimum sign out and sign back in, so the updated `Path` is loaded everywhere.

Open a new PowerShell window and run:

```powershell
vagrant --version
```

Both `VBoxManage --version` and `vagrant --version` must work before continuing.

## 5. Install and configure Git for Windows

Download Git from [git-scm.com](https://git-scm.com/download/win).

1. Run the installer.
2. Keep the default components.
3. When asked how Git should be used from the command line, keep the recommended option that makes Git available from the command line and third-party software.
4. Keep the remaining default selections and finish installation.
5. Open **Git Bash**.
6. Verify Git:

```bash
git --version
```

Set your identity once, using your own email:

```bash
git config --global user.name "Shahriar Farhan Karim"
git config --global user.email "sfkr014@gmail.com"
```

## 6. Put this project in a simple folder

1. Download and extract this project ZIP.
2. Move the extracted `devops-lab-project` folder to a path without unusual characters. A good example is:

```text
C:\devops-lab\devops-lab-project
```

3. Open PowerShell.
4. Move into the folder:

```powershell
cd C:\devops-lab\devops-lab-project
```

5. Confirm that the important files exist:

```powershell
dir
```

You should see `index.html`, `styles.css`, `script.js`, `Dockerfile`, `Jenkinsfile`, `Vagrantfile`, `nginx.conf`, and the `provision` folder.

## 7. Create the Ubuntu VM with Vagrant

From PowerShell inside the project folder, run:

```powershell
vagrant up
```

The first run downloads the Ubuntu box, creates the VirtualBox VM, and installs Docker, Java 21, Git, and Jenkins. It can take several minutes. Do not close the terminal.

When it finishes, check the VM:

```powershell
vagrant status
```

Expected state: `running (virtualbox)`.

Connect to the VM:

```powershell
vagrant ssh
```

Inside Ubuntu, run:

```bash
docker --version
java -version
git --version
sudo systemctl is-active docker
sudo systemctl is-active jenkins
```

Both service commands should print `active`. Leave the VM shell:

```bash
exit
```

Useful Vagrant commands:

| Command | Meaning |
|---|---|
| `vagrant status` | Show VM state |
| `vagrant ssh` | Open a shell inside the VM |
| `vagrant halt` | Shut down the VM safely |
| `vagrant up` | Start an existing VM or create it if missing |
| `vagrant reload` | Restart the VM and apply Vagrant networking changes |
| `vagrant provision` | Run the provisioning script again |
| `vagrant destroy` | Permanently delete this lab VM; use only when you intend to rebuild it |

## 8. Complete the first Jenkins setup

Official reference: [Installing Jenkins on Linux](https://www.jenkins.io/doc/book/installing/linux/)

Jenkins is intentionally configured on port `8081` because the assignment requires the portfolio container on port `8080`.

Get the one-time unlock password from PowerShell in the project directory:

```powershell
vagrant ssh -c "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
```

Copy the printed password. Do not add it to GitHub or any project file.

1. Open `http://localhost:8081` in your Windows browser.
2. If that URL does not open, try `http://192.168.56.10:8081`.
3. Paste the unlock password.
4. Select **Install suggested plugins**.
5. Wait for the installation to complete.
6. Create your first Jenkins administrator account and store its password safely.
7. Keep the suggested Jenkins URL unless you have a reason to change it.
8. Select **Save and Finish**, then **Start using Jenkins**.

### 8.1 Confirm the required plugins

Go to **Manage Jenkins → Plugins → Installed plugins** and confirm these are present:

- Pipeline
- Git
- Credentials Binding

If one is absent, use **Available plugins**, install it, and restart Jenkins when offered. This Jenkinsfile uses the Docker command-line client directly, so the Docker Pipeline plugin is optional.

## 9. Create the Docker Hub repository and access token

Official references: [Create a Docker Hub repository](https://docs.docker.com/docker-hub/repos/create/) and [Docker personal access tokens](https://docs.docker.com/security/access-tokens/).

### 9.1 Create the repository

1. Sign in to Docker Hub.
2. Select **My Hub → Repositories**.
3. Select **Create repository**.
4. Select your personal namespace.
5. Repository name: `portfolio-image`
6. Description: `Portfolio website image built by Jenkins CI`
7. Choose **Public** for the easiest live evaluation.
8. Select **Create**.

Docker Hub repository names must be lowercase. Do not create an automated Docker Hub build; Jenkins is responsible for building and pushing in this assignment.

### 9.2 Create a token for Jenkins

1. Select your avatar in Docker Hub.
2. Open **Account settings**.
3. Select **Personal access tokens**.
4. Select **Generate new token**.
5. Description: `jenkins-portfolio-ci`
6. Set a reasonable expiration date.
7. Give the token **Read & Write** permission. Delete permission is unnecessary.
8. Select **Generate**.
9. Copy the token immediately and store it temporarily in a password manager. Docker Hub will not show it again.

Use this token in Jenkins instead of your Docker Hub account password. Never put it in the Jenkinsfile, GitHub repository, screenshots, or chat messages.

## 10. Save the Docker Hub token securely in Jenkins

Official reference: [Using credentials in Jenkins](https://www.jenkins.io/doc/book/using/using-credentials/)

1. From Jenkins Dashboard, select **Manage Jenkins**.
2. Select **Credentials**.
3. Under **Stores scoped to Jenkins**, select **System**.
4. Select **Global credentials (unrestricted)**.
5. Select **Add Credentials**.
6. Kind: **Username with password**.
7. Scope: **Global**.
8. Username: your Docker Hub username.
9. Password: paste the Docker Hub personal access token, not your normal password.
10. ID: `dockerhub-credentials`
11. Description: `Docker Hub credentials for portfolio CI`
12. Select **Create**.

The credential ID must be exactly `dockerhub-credentials` because the Jenkinsfile refers to that ID. Jenkins stores the secret separately and injects it only during the login stage.

## 11. Create the GitHub repository and push the project

Official reference: [Adding locally hosted code to GitHub](https://docs.github.com/en/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github)

### 11.1 Create an empty GitHub repository

1. Sign in to GitHub.
2. Select the **+** menu in the top-right.
3. Select **New repository**.
4. Owner: `farhan065`.
5. Repository name: `devops-portfolio-ci`.
6. Add a short description.
7. Choose **Public** so Jenkins can clone it without a GitHub credential and the evaluator can inspect it.
8. Do **not** add a README, `.gitignore`, or license because this local project already contains the needed files.
9. Select **Create repository**.

### 11.2 Initialize and push from Git Bash

Open Git Bash and move into the extracted project folder:

```bash
cd /c/devops-lab/devops-lab-project
```

Run:

```bash
git init
git add .
git commit -m "Add portfolio website and Jenkins Docker CI pipeline"
git branch -M main
git remote add origin https://github.com/farhan065/devops-portfolio-ci.git
git push -u origin main
```

GitHub may open a browser for authentication. Complete the prompt. GitHub account passwords are not accepted for Git operations over HTTPS; use the browser flow, Git Credential Manager, GitHub CLI, or an appropriate GitHub token.

Refresh the repository page and confirm all project files are visible. In particular, confirm `Jenkinsfile`, `Dockerfile`, and `README.md` are at the repository root.

## 12. Create the Jenkins Pipeline job

1. Open Jenkins at `http://localhost:8081`.
2. Select **New Item**.
3. Item name: `portfolio-ci`.
4. Select **Pipeline**.
5. Select **OK**.
6. Optionally add the description `Build and publish the portfolio Docker image`.
7. Scroll to the **Pipeline** section.
8. Definition: **Pipeline script from SCM**.
9. SCM: **Git**.
10. Repository URL: `https://github.com/farhan065/devops-portfolio-ci.git`
11. Credentials: leave as **none** because the recommended repository is public.
12. Branch Specifier: `*/main`
13. Script Path: `Jenkinsfile`
14. Select **Save**.

The first page may show **Build Now**. After Jenkins reads the parameters, later runs show **Build with Parameters**.

## 13. Run and inspect the CI pipeline

1. Open the `portfolio-ci` job.
2. Select **Build with Parameters**. If only **Build Now** appears, run it once; the build will stop at the required empty username check, then select **Build with Parameters**.
3. Enter your Docker Hub username in `DOCKERHUB_USERNAME`.
4. Keep `DOCKERHUB_REPOSITORY` as `portfolio-image`.
5. Select **Build**.
6. Open the build number in **Build History**.
7. Select **Console Output**.

Required stages and results:

| Stage | What it does | Expected result |
|---|---|---|
| Checkout | Pulls the latest source from GitHub | Files appear in the Jenkins workspace |
| Validate | Confirms core files are not missing | Fast failure for an incomplete repository |
| Build | Runs `docker build` | Local image `portfolio-local:<build-number>` exists |
| Tag | Creates Docker Hub tags | `<username>/portfolio-image:<build-number>` and `latest` |
| Docker Hub Login | Uses the protected Jenkins credential | Authentication succeeds without exposing the token |
| Push | Pushes both tags | Both tags appear on Docker Hub |

The job should end with **SUCCESS**. It intentionally stops after Push. There is no deployment stage.

Open Docker Hub, go to your `portfolio-image` repository, and select **Tags**. Confirm both tags exist:

- `latest`
- The Jenkins build number, such as `1`

## 14. Manually deploy the published image

This is intentionally separate from Jenkins. Perform it only after the pipeline succeeds.

From PowerShell in the project directory:

```powershell
vagrant ssh
```

Inside the Ubuntu VM, replace `<dockerhub-username>` with your actual lowercase Docker Hub username:

```bash
docker pull <dockerhub-username>/portfolio-image:latest
docker rm -f portfolio 2>/dev/null || true
docker run -d \
  --name portfolio \
  --restart unless-stopped \
  -p 8080:80 \
  <dockerhub-username>/portfolio-image:latest
```

Check that it is running and healthy:

```bash
docker ps
docker inspect --format='{{.State.Health.Status}}' portfolio
curl -I http://localhost:8080
```

Expected results:

- `docker ps` shows a running container named `portfolio`.
- Health changes to `healthy` after a short wait.
- `curl` returns an HTTP `200 OK` response.

Open the website in the Windows browser:

```text
http://localhost:8080
```

If needed, use:

```text
http://192.168.56.10:8080
```

This proves the image was independently pulled from Docker Hub and manually started.

## 15. Normal update workflow

After editing `index.html`, `styles.css`, or `script.js`:

```bash
git add .
git commit -m "Improve portfolio content"
git push origin main
```

Then:

1. Run **Build with Parameters** in Jenkins again.
2. Confirm the new numbered tag and updated `latest` tag in Docker Hub.
3. Manually update the running container inside the VM:

```bash
docker pull <dockerhub-username>/portfolio-image:latest
docker rm -f portfolio
docker run -d --name portfolio --restart unless-stopped -p 8080:80 <dockerhub-username>/portfolio-image:latest
```

The manual replacement remains outside Jenkins, preserving the assignment's CI-versus-deployment distinction.

## 16. Live evaluation checklist

Prepare these before the evaluation:

- [ ] GitHub repository is public and all source files are visible.
- [ ] Dockerfile builds the portfolio successfully.
- [ ] Jenkinsfile is included at the repository root.
- [ ] Jenkins Build History shows at least one successful run.
- [ ] The successful run visibly contains Checkout, Build, Tag, Docker Hub Login, and Push stages.
- [ ] Docker Hub repository shows `latest` and a numbered build tag.
- [ ] No Docker Hub token or password appears in source code or screenshots.
- [ ] You can run `docker pull <username>/portfolio-image:latest` during the demonstration.
- [ ] You can manually run the container with `-p 8080:80`.
- [ ] The browser opens the portfolio at `http://localhost:8080` or `http://192.168.56.10:8080`.

Submission links:

```text
GitHub:    https://github.com/farhan065/devops-portfolio-ci
DockerHub: https://hub.docker.com/r/<dockerhub-username>/portfolio-image
```

Recommended screenshots:

1. GitHub repository file list
2. Jenkins successful stage view or console output
3. Jenkins Build History
4. Docker Hub Tags page
5. `docker pull`, `docker run`, and `docker ps` in the VM terminal
6. Portfolio open in the browser with the URL visible

Hide or crop all secrets before submission.

## 17. Troubleshooting

### `vagrant` or `VBoxManage` is not recognized

Close and reopen PowerShell. If that fails, restart Windows. Confirm Vagrant and VirtualBox are installed in their default locations and included in `Path`.

### Vagrant reports VT-x/AMD-V is disabled

Enable virtualization in BIOS/UEFI. Confirm Task Manager shows **Virtualization: Enabled**. Also close other hypervisors or emulators temporarily if the error names them.

### The VM has insufficient memory

Open `Vagrantfile` and change:

```ruby
vb.memory = 4096
```

to:

```ruby
vb.memory = 3072
```

Then run `vagrant reload`. Jenkins and Docker may be slower with less memory.

### Port 8080 or 8081 is already in use

Vagrant may automatically choose a different Windows forwarded port and print it during `vagrant up`. The private IP URLs usually remain unchanged. To find the conflicting Windows process:

```powershell
netstat -ano | findstr :8080
netstat -ano | findstr :8081
```

Stop only the application you recognize, or continue using the VM private IP.

### Jenkins does not open

Run:

```powershell
vagrant ssh -c "sudo systemctl status jenkins --no-pager"
```

For recent logs:

```powershell
vagrant ssh -c "sudo journalctl -u jenkins -n 80 --no-pager"
```

### Jenkins says permission denied on `/var/run/docker.sock`

The provisioning script adds Jenkins to the Docker group. Reapply it and restart Jenkins:

```powershell
vagrant provision
vagrant ssh -c "sudo systemctl restart jenkins"
```

Docker group membership effectively grants root-level control of the VM. This is acceptable for an isolated learning VM but should be reviewed carefully in production.

### Jenkins cannot find `docker`

Inside the VM, verify Docker:

```bash
which docker
sudo systemctl status docker --no-pager
```

If provisioning was interrupted, run `vagrant provision` again.

### Docker Hub login fails

Check all of the following:

- Credential kind is **Username with password**.
- Username is your Docker Hub username, not your email address.
- Password field contains the Docker Hub personal access token.
- Credential ID is exactly `dockerhub-credentials`.
- The token is active, not expired, and has Read & Write permission.

### Push says `requested access to the resource is denied`

Confirm that:

- `DOCKERHUB_USERNAME` matches the namespace that owns the repository.
- The repository exists and is named `portfolio-image`.
- Both names are lowercase.
- The token's account has write access to the repository.

### GitHub checkout fails

Open the repository URL in a private browser window. If it is private, either make it public for evaluation or add an appropriate GitHub credential in Jenkins and select it in the job's SCM configuration.

### Portfolio container exits immediately

Inspect it:

```bash
docker ps -a --filter name=portfolio
docker logs portfolio
```

If port 8080 is already occupied inside the VM:

```bash
sudo ss -ltnp | grep ':8080'
```

Stop or reconfigure only the conflicting service you recognize.

## 18. Requirement-to-file mapping

| Assignment requirement | Implementation |
|---|---|
| Simple portfolio in GitHub | `index.html`, `styles.css`, `script.js` |
| Runnable Docker image | `Dockerfile`, `nginx.conf`, `.dockerignore` |
| Jenkins pulls GitHub | `Checkout` stage in `Jenkinsfile` |
| Build image | `Build` stage |
| Apply repository and tags | `Tag` stage; numbered tag plus `latest` |
| Secure Docker Hub login | Jenkins credential `dockerhub-credentials` and `--password-stdin` |
| Push image | `Push` stage |
| No automated deployment | Pipeline ends after Push |
| Manual pull and run | Section 14 commands |
| Browser verification | `http://localhost:8080` or VM private IP |
| Reproducible VM | `Vagrantfile` and `provision/install.sh` |

## 19. Security and maintenance notes

- Never commit access tokens, passwords, private keys, or Jenkins home data.
- Use a dedicated Docker Hub token with only Read & Write permission and an expiration date.
- Rotate the token if it appears in logs or screenshots.
- Keep the GitHub repository public only if all content is safe to publish.
- Pin and periodically update the base image after testing. The lab currently uses `nginx:1.30.4-alpine` for reproducibility.
- Keep Jenkins plugins to the minimum needed and apply security updates.
- Treat Docker daemon access as privileged access.
- Use numbered image tags for traceability; `latest` is convenient but not immutable.

The repository is intentionally simple enough for a beginner to explain during a live evaluation while still following practical source-control, secret-management, image-tagging, reproducibility, and separation-of-concerns practices.
