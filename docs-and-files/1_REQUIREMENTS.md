# Requirements and Installation

This simple guide describes the software required to work with the project.

An active internet connection is required to download Docker images and OpenSSL packages.

## Required Software

### Git

Used for version control and collaboration

Download: https://git-scm.com/downloads

Verify installation:

```powershell
git --version
```

---

### Visual Studio Code

Used for editing project files.

Download: https://code.visualstudio.com/

Recommended extensions:

- Docker
- GitHub Pull Requests and Issues
- YAML

---

### Docker Desktop

Used to run the Certificate Authority and other project services.

Download: https://www.docker.com/products/docker-desktop/

After installation, start Docker Desktop and wait until the Docker Engine is running.

Verify installation:

```powershell
docker --version
docker compose version
```

---

### Smallstep CLI

Used to communicate with the Certificate Authority.

Install using Winget:

```powershell
winget install Smallstep.step
```

Open a new terminal and verify:

```powershell
step version
```

## Verify Everything

Run:

```powershell
git --version
docker --version
docker compose version
step version
```

Expected result:

All commands should return a version number without errors.

---

## Clone the Repository

```powershell
git clone https://github.com/NikitaSoo/IoT_Project.git
cd IoT_Project
```

Run the following guides from this project directory unless instructed otherwise.

---

## Next Step

After all requirements are installed, continue with:

[2_CA-SETUP.md](2_CA-SETUP.md)
to start the Certificate Authority and create the first test certificate.
