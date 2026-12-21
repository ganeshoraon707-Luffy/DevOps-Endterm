\# Deployment Configuration



\## 1. Overview



The DevOps Server Monitor application is deployed on Ubuntu Server 24.04.5 LTS using Gunicorn, systemd, and Nginx.



The deployment separates the application server from the public-facing web server. Gunicorn runs the Flask application locally, while Nginx accepts HTTP requests and forwards them to Gunicorn.



\## 2. Application Service — systemd



Configuration file:



`/etc/systemd/system/devops-app.service`



The service configuration is:



```ini

\\\[Unit]

Description=DevOps Flask Application

After=network.target



\\\[Service]

User=devops

Group=devops

WorkingDirectory=/opt/devops-app/app

Environment="PATH=/opt/devops-app/venv/bin"

Environment="APP\\\_NAME=DevOps Server Monitor"

ExecStart=/opt/devops-app/venv/bin/gunicorn --workers 1 --timeout 60 --bind 127.0.0.1:8000 app:app

Restart=always

RestartSec=5



\\\[Install]

WantedBy=multi-user.target

```



\### Explanation



\- `User` and `Group`: Run the application using the dedicated `devops` account.

\- `WorkingDirectory`: Sets the application's working directory.

\- `Environment`: Provides the virtual environment path and application name.

\- `ExecStart`: Starts Gunicorn with one worker, a 60-second timeout, and a local binding address.

\- `Restart=always`: Automatically restarts the service if it stops.

\- `WantedBy=multi-user.target`: Allows the service to start during normal system startup.



\### Useful commands



```bash

sudo systemctl status devops-app

sudo systemctl restart devops-app

sudo systemctl stop devops-app

sudo systemctl enable devops-app

sudo journalctl -u devops-app -n 30

```



\## 3. Nginx Reverse Proxy



Configuration file:



`/etc/nginx/sites-available/devops-app`



The configuration is:



```nginx

server {

\&#x20;   listen 80 default\\\_server;

\&#x20;   listen \\\[::]:80 default\\\_server;



\&#x20;   server\\\_name \\\_;



\&#x20;   location / {

\&#x20;       proxy\\\_pass http://127.0.0.1:8000;



\&#x20;       proxy\\\_set\\\_header Host $host;

\&#x20;       proxy\\\_set\\\_header X-Real-IP $remote\\\_addr;

\&#x20;       proxy\\\_set\\\_header X-Forwarded-For $proxy\\\_add\\\_x\\\_forwarded\\\_for;

\&#x20;       proxy\\\_set\\\_header X-Forwarded-Proto $scheme;

\&#x20;   }

}

```



\### Explanation



\- `listen 80`: Accepts incoming HTTP traffic on port 80.

\- `server\\\_name \\\_`: Acts as the default server for unmatched hostnames.

\- `proxy\\\_pass`: Forwards requests to Gunicorn.

\- `Host`: Passes the original host header.

\- `X-Real-IP`: Passes the client's IP address.

\- `X-Forwarded-For`: Preserves proxy forwarding information.

\- `X-Forwarded-Proto`: Identifies the original request protocol.



\## 4. Request Flow



```text

Client Browser

\&#x20;     |

\&#x20;     | HTTP Request

\&#x20;     v

Nginx (Port 80)

\&#x20;     |

\&#x20;     | Reverse Proxy

\&#x20;     v

Gunicorn (127.0.0.1:8000)

\&#x20;     |

\&#x20;     v

Flask Application

\&#x20;     |

\&#x20;     v

HTTP Response

```



Gunicorn listens only on the loopback interface. This prevents direct external access to the application server and makes Nginx the entry point for HTTP requests.



\## 5. Configuration Verification



The following commands were used to validate the deployment:



```bash

sudo nginx -t

sudo systemctl status nginx

sudo systemctl status devops-app

curl -I http://127.0.0.1/

curl http://127.0.0.1/health

```



The Nginx configuration test succeeded. The homepage returned HTTP 200, and the health endpoint returned an OK response during verification.



\## 6. Important Security Note



The application currently serves HTTP through Nginx on port 80. The firewall also allows port 443, but an HTTPS/TLS server configuration and certificate have not been configured as part of this deployment.



The Gunicorn application remains bound to `127.0.0.1:8000`, rather than listening on all network interfaces.
