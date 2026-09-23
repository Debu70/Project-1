# Static Website Deployment on AWS EC2 using Docker & Nginx

A simple static website deployed on an **AWS EC2 instance** using **Docker** and **Nginx**.

The project contains HTML and CSS files. Docker packages the application into a container, while Nginx serves the website over HTTP.

---

## Project Structure

```text
static-website/
│
├── Dockerfile
├── index.html
├── post.html
├── style.css
├── nginx.conf
└── README.md
```

### File Description

| File | Description |
|---|---|
| `Dockerfile` | Builds the Docker image |
| `index.html` | Main website page |
| `post.html` | Additional webpage |
| `style.css` | Website styling |
| `nginx.conf` | Custom Nginx configuration |
| `README.md` | Project documentation |

---

## Architecture

```text
                    ┌──────────────────┐
                    │   User Browser   │
                    └────────┬─────────┘
                             │
                         HTTP :80
                             │
                             ▼
                    ┌──────────────────┐
                    │    AWS EC2       │
                    │  Security Group  │
                    └────────┬─────────┘
                             │
                         Port 80
                             │
                             ▼
                    ┌──────────────────┐
                    │ Docker Container │
                    │                  │
                    │      Nginx       │
                    └────────┬─────────┘
                             │
                             ▼
                    ┌──────────────────┐
                    │ /usr/share/      │
                    │ nginx/html/      │
                    │                  │
                    │ index.html       │
                    │ post.html        │
                    │ style.css        │
                    └──────────────────┘
```

---

# Technologies Used

- AWS EC2
- Docker
- Nginx
- HTML
- CSS
- Linux
- Git
- GitHub

---

# Dockerfile

```dockerfile
FROM nginx:1.27-alpine

# Remove default nginx website
RUN rm -rf /usr/share/nginx/html/*

# Copy website files
COPY index.html /usr/share/nginx/html/
COPY post.html /usr/share/nginx/html/
COPY style.css /usr/share/nginx/html/

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
```

---

# Nginx Configuration

Example `nginx.conf`:

```nginx
server {
    listen 80;
    server_name _;

    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

---

# Deployment on AWS EC2

## 1. Connect to EC2

From your local machine:

```console
PS C:\Users\Dell> ssh -i "your-key.pem" ec2-user@<EC2-PUBLIC-IP>

       __|  __|_  )
       _|  (     /   Amazon Linux
      ___|\___|___|

[ec2-user@ip-172-31-10-25 ~]$
```

---

## 2. Verify Docker

```console
[ec2-user@ip-172-31-10-25 ~]$ docker --version
Docker version 28.x.x, build xxxxxxx
```

Check Docker service:

```console
[ec2-user@ip-172-31-10-25 ~]$ sudo systemctl status docker
● docker.service - Docker Application Container Engine
     Loaded: loaded
     Active: active (running)
```

---

## 3. Clone the Repository

```console
[ec2-user@ip-172-31-10-25 ~]$ git clone <YOUR-GITHUB-REPOSITORY-URL>
Cloning into 'static-website'...
remote: Enumerating objects: 10, done.
remote: Counting objects: 100% (10/10), done.
Receiving objects: 100% (10/10), done.
```

Move into the project:

```console
[ec2-user@ip-172-31-10-25 ~]$ cd static-website

[ec2-user@ip-172-31-10-25 static-website]$
```

Check files:

```console
[ec2-user@ip-172-31-10-25 static-website]$ ls -la

total 32
drwxr-xr-x 2 ec2-user ec2-user  120 Sep 23 19:00 .
drwx------ 5 ec2-user ec2-user  180 Sep 23 18:59 ..
-rw-r--r-- 1 ec2-user ec2-user  520 Sep 23 19:00 Dockerfile
-rw-r--r-- 1 ec2-user ec2-user 2500 Sep 23 19:00 index.html
-rw-r--r-- 1 ec2-user ec2-user  350 Sep 23 19:00 nginx.conf
-rw-r--r-- 1 ec2-user ec2-user 1800 Sep 23 19:00 post.html
-rw-r--r-- 1 ec2-user ec2-user 1400 Sep 23 19:00 style.css
```

---

# Build Docker Image

Build the application image:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker build -t static-website .
[+] Building 8.4s (10/10) FINISHED
 => [internal] load build definition from Dockerfile
 => [internal] load metadata for nginx:1.27-alpine
 => [1/5] FROM nginx:1.27-alpine
 => [2/5] RUN rm -rf /usr/share/nginx/html/*
 => [3/5] COPY index.html /usr/share/nginx/html/
 => [4/5] COPY post.html /usr/share/nginx/html/
 => [5/5] COPY style.css /usr/share/nginx/html/
 => exporting to image
 => => naming to docker.io/library/static-website:latest
```

Verify the image:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker images

REPOSITORY        TAG       IMAGE ID       CREATED          SIZE
static-website    latest    a1b2c3d4e5f6   10 seconds ago   45MB
nginx             1.27-alpine ...
```

---

# Run the Container

Start the application:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker run -d \
>   --name static-website \
>   -p 80:80 \
>   static-website

7f8e9d0c1b2a3c4d5e6f7890
```

Check the container:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker ps

CONTAINER ID   IMAGE            COMMAND                  STATUS
7f8e9d0c1b2a   static-website  "/docker-entrypoint…"   Up 10 seconds
```

The important part is:

```text
0.0.0.0:80->80/tcp
```

For example:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker ps

CONTAINER ID   IMAGE            PORTS
7f8e9d0c1b2a   static-website   0.0.0.0:80->80/tcp
```

This means:

```text
EC2 Port 80
     │
     ▼
Docker Port 80
     │
     ▼
Nginx
```

---

# Test the Application

Test Nginx from inside EC2:

```console
[ec2-user@ip-172-31-10-25 static-website]$ curl http://localhost

<!DOCTYPE html>
<html>
<head>
    <title>My Website</title>
</head>
<body>
    <h1>Welcome to my website</h1>
</body>
</html>
```

You can also test:

```console
[ec2-user@ip-172-31-10-25 static-website]$ curl -I http://localhost

HTTP/1.1 200 OK
Server: nginx/1.27.0
Content-Type: text/html
```

---

# Access from Browser

Open:

```text
http://<EC2-PUBLIC-IP>
```

Example:

```text
http://13.234.xxx.xxx
```

The request travels through:

```text
Browser
   │
   ▼
AWS Security Group :80
   │
   ▼
EC2 :80
   │
   ▼
Docker :80
   │
   ▼
Nginx
   │
   ▼
index.html
```

---

# AWS Security Group

Allow inbound HTTP traffic:

| Type | Protocol | Port | Source |
|---|---|---:|---|
| SSH | TCP | 22 | Your IP |
| HTTP | TCP | 80 | `0.0.0.0/0` |

SSH should preferably be restricted to your trusted IP address.

---

# Docker Container Logs

Check application logs:

```console
[ec2-user@ip-172-31-10-25 ~]$ docker logs static-website

/docker-entrypoint.sh: Configuration complete; ready for start up
2026/09/23 19:05:10 [notice] 1#1: nginx/1.27.0
2026/09/23 19:05:10 [notice] 1#1: start worker processes
```

Follow logs in real time:

```console
[ec2-user@ip-172-31-10-25 ~]$ docker logs -f static-website
```

Press:

```text
CTRL + C
```

to stop following the logs.

---

# Check Container Health

The Dockerfile contains a health check:

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1
```

Check the health status:

```console
[ec2-user@ip-172-31-10-25 ~]$ docker inspect \
> --format='{{.State.Health.Status}}' static-website

healthy
```

---

# Useful Docker Commands

### List running containers

```console
[ec2-user@ip-172-31-10-25 ~]$ docker ps
```

### List all containers

```console
[ec2-user@ip-172-31-10-25 ~]$ docker ps -a
```

### Stop container

```console
[ec2-user@ip-172-31-10-25 ~]$ docker stop static-website
static-website
```

### Start container

```console
[ec2-user@ip-172-31-10-25 ~]$ docker start static-website
static-website
```

### Restart container

```console
[ec2-user@ip-172-31-10-25 ~]$ docker restart static-website
static-website
```

### Remove container

```console
[ec2-user@ip-172-31-10-25 ~]$ docker rm -f static-website
static-website
```

### List images

```console
[ec2-user@ip-172-31-10-25 ~]$ docker images
```

---

# Updating the Application

After modifying:

```text
index.html
post.html
style.css
```

pull the latest code:

```console
[ec2-user@ip-172-31-10-25 static-website]$ git pull origin main
Already up to date.
```

Rebuild the Docker image:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker build -t static-website .
```

Remove the old container:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker rm -f static-website
static-website
```

Run the updated container:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker run -d \
>   --name static-website \
>   -p 80:80 \
>   static-website

9a8b7c6d5e4f3a2b1c0d
```

Verify:

```console
[ec2-user@ip-172-31-10-25 static-website]$ docker ps

CONTAINER ID   IMAGE            PORTS
9a8b7c6d5e4f   static-website   0.0.0.0:80->80/tcp
```

---

# Troubleshooting

## Check Port 80

```console
[ec2-user@ip-172-31-10-25 ~]$ sudo ss -lntp | grep :80

LISTEN 0  4096  0.0.0.0:80  0.0.0.0:*
```

## Check Nginx Configuration

Enter the container:

```console
[ec2-user@ip-172-31-10-25 ~]$ docker exec -it static-website sh

/ #
```

Test Nginx configuration:

```console
/ # nginx -t

nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

Exit:

```console
/ # exit
[ec2-user@ip-172-31-10-25 ~]$
```

## Check Container Logs

```console
[ec2-user@ip-172-31-10-25 ~]$ docker logs static-website
```

## Test Website Locally

```console
[ec2-user@ip-172-31-10-25 ~]$ curl -I http://localhost

HTTP/1.1 200 OK
Server: nginx/1.27.0
Content-Type: text/html
```

If `curl localhost` works but the website cannot be opened from your browser, check the EC2 Security Group and port `80`.

---

# Deployment Flow

```text
Developer
    │
    ▼
GitHub Repository
    │
    ▼
AWS EC2
    │
    ▼
Docker Build
    │
    ▼
Docker Image
    │
    ▼
Docker Container
    │
    ▼
Nginx
    │
    ▼
Static Website
    │
    ▼
User Browser
```

---

# Key DevOps Concepts

This project demonstrates practical experience with:

- AWS EC2
- Linux
- Docker
- Dockerfile
- Docker images
- Docker containers
- Nginx
- Port mapping
- Health checks
- AWS Security Groups
- Git/GitHub
- Application deployment
- Container troubleshooting
- Application updates and redeployment

---

# Future Improvements

Possible improvements:

- Amazon ECR for Docker image storage
- GitHub Actions CI/CD
- Jenkins pipeline
- AWS Application Load Balancer
- HTTPS/SSL
- Route 53 domain
- CloudWatch monitoring
- Terraform infrastructure
- Automated deployment

---

# Author

**Priyabrata Biswal**

DevOps / Cloud Learning Project
