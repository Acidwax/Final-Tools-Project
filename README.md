
# Terraform + Docker CI/CD Pipeline

This project uses GitHub Actions, Terraform, and Docker to automate the process of building, deploying, and testing a small web environment. Whenever changes are pushed to `main`, GitHub Actions runs a workflow that builds a custom Nginx image, deploys the containers using Terraform, and checks that everything is working.

This project builds on my earlier Terraform assignment (Option 4: Automated Infrastructure Validation) by adding a CI/CD pipeline.

## What gets deployed

The project creates three main resources:

- **`web`**: An Nginx container built from my own Dockerfile. It serves a simple webpage using `index.html`.
- **`test-client`**: A lightweight Alpine container that sends requests to the web server to make sure it responds correctly.
- **`app-network`**: A custom Docker network that allows the two containers to communicate.

The test client connects to the web server using its container name (`http://web`) instead of needing to know its IP address.

## How the pipeline works

The GitHub Actions workflow is located in `.github/workflows/deploy.yml`. It runs whenever code is pushed, a pull request is opened, or the workflow is manually started.

The workflow goes through these steps:

1. Checks out the repository.
2. Builds the custom Nginx Docker image.
3. Installs and configures Terraform.
4. Runs `terraform init`, `terraform fmt -check`, and `terraform validate` to check the configuration.
5. Runs `terraform apply -auto-approve` to create the Docker resources.
6. Uses `docker ps` and `docker network inspect` to verify that the containers and network were created.
7. Runs `test.sh` to send a request to the web server and check that the expected content is returned.

The workflow runs on a GitHub-hosted Ubuntu runner, which already has Docker installed. Terraform uses the Docker daemon on that runner to create the containers, so there is no need to configure separate credentials or connect to an external server.

## Running it locally

To run the project on your own machine, you'll need Docker and Terraform installed.

First, build the Docker image:

```bash
docker build -t custom-nginx:latest .
```

Then initialize Terraform and deploy the containers:

```bash
terraform init
terraform apply
```

Once everything is deployed, run the test script:

```bash
chmod +x test.sh
./test.sh; echo "exit code: $?"
```

If everything is working correctly, the script should print `PASS` and return an exit code of `0`.

## Cleaning up

When you're finished, you can remove the containers and network created by Terraform with:

```bash
terraform destroy
```

## Project files

| File | Purpose |
|---|---|
| `main.tf` | Defines the Docker network and both containers |
| `Dockerfile` | Contains the instructions for building the custom Nginx image |
| `html/index.html` | The webpage served by Nginx |
| `test.sh` | Sends a request to the web server and checks the response |
| `.github/workflows/deploy.yml` | Defines the GitHub Actions workflow |

## Real-world application

This project is a small example of how CI/CD is used in real development environments. Instead of manually building an image, deploying infrastructure, and checking whether an application works, the pipeline handles those steps automatically.

The same general process is used in larger projects: developers push changes, a pipeline builds and deploys the application, and automated tests check that the deployment was successful.

