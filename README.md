\# DevOps End-Term Project



\## DevOps Server Monitor



A Flask-based web application deployed on Ubuntu Server 24.04.5 LTS inside Oracle VirtualBox. This project demonstrates Linux server administration, application deployment, reverse proxy configuration, monitoring automation, and Git version control.



\## 1. Project Architecture



```text

Windows Host

&#x20;   |

&#x20;   | SSH tunnel / browser

&#x20;   v

VirtualBox Ubuntu Server (10.0.2.15)

&#x20;   |

&#x20;   v

Nginx Reverse Proxy (HTTP Port 80)

&#x20;   |

&#x20;   v

Gunicorn Application Server (127.0.0.1:8000)

&#x20;   |

&#x20;   v

Flask Application

&#x20;   |

&#x20;   +---- /          Homepage

&#x20;   |

&#x20;   +---- /health    Health-check endpoint

```



\## 2. Technology Stack



\- Operating System: Ubuntu Server 24.04.5 LTS

\- Virtualization: Oracle VirtualBox

\- Application: Python and Flask

\- WSGI Server: Gunicorn

\- Reverse Proxy: Nginx

\- Process Management: systemd

\- Monitoring: Bash, Linux system utilities and curl

\- Version Control: Git and GitHub



\## 3. Project Structure



```text

/opt/devops-app/

├── app/

│   └── app.py

├── scripts/

│   └── monitor.sh

├── logs/

│   └── monitor.log

├── requirements.txt

└── .gitignore

```



Runtime files, virtual environments, cache files, and logs are excluded from Git where appropriate.



\## 4. Application Deployment



The application is served by Gunicorn on the loopback interface at `127.0.0.1:8000`. Nginx listens on HTTP port 80 and forwards incoming requests to Gunicorn.



The systemd service is named `devops-app.service`.



Useful commands:



```bash

sudo systemctl status devops-app

sudo systemctl restart devops-app

sudo systemctl status nginx

sudo nginx -t

```



\## 5. Application Endpoints



| Endpoint | Purpose |

|---|---|

| `/` | Displays the application homepage |

| `/health` | Returns application health status |



Test the health endpoint on the server:



```bash

curl http://127.0.0.1/health

```



Expected response:



```json

{"application":"DevOps Server Monitor","status":"ok"}

```



\## 6. Monitoring and Automation



The monitoring script is located at:



`/opt/devops-app/scripts/monitor.sh`



It checks:



\- Disk usage

\- Memory usage

\- CPU usage

\- Application health through the `/health` endpoint



The script records timestamped results in:



`/opt/devops-app/logs/monitor.log`



A systemd oneshot service and timer automate monitoring at one-minute intervals.



Useful commands:



```bash

sudo systemctl status devops-monitor.timer

sudo systemctl list-timers

sudo systemctl start devops-monitor.service

sudo tail -n 30 /opt/devops-app/logs/monitor.log

```



\## 7. Network and Security



The server uses VirtualBox NAT networking with SSH port forwarding from the Windows host to the Ubuntu guest.



UFW is configured with incoming traffic denied by default and explicit allowances for SSH, HTTP, and HTTPS ports. An HTTPS firewall allowance does not by itself configure TLS; the current application is served through HTTP.



The application server binds to `127.0.0.1:8000`, so external clients access it through Nginx rather than connecting directly to Gunicorn.



Check listening ports:



```bash

sudo ss -tulnp

```



Check firewall status:



```bash

sudo ufw status verbose

```



\## 8. Git Version Control



The project is maintained in Git and hosted on GitHub.



Repository: https://github.com/ganeshoraon707-Luffy/DevOps-Endterm



The repository uses a `.gitignore` file to exclude virtual environments, cache files, logs, and local environment files.



\## 9. Verification



The deployment was verified using:



```bash

curl -I http://127.0.0.1/

curl http://127.0.0.1/health

sudo systemctl status devops-app

sudo systemctl status nginx

sudo nginx -t

```



The homepage returned HTTP 200, the health endpoint returned an OK response, and the application and Nginx services were active during verification.



\---



DevOps End-Term Project
