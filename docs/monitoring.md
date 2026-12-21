\# Server Monitoring and Automation



\## 1. Overview



The project includes a Bash monitoring script that checks the health and resource usage of the Ubuntu server.



Script location: `/opt/devops-app/scripts/monitor.sh`



\## 2. Monitoring Checks



The script monitors:



\- Disk usage of the application filesystem (warning threshold: 80%).

\- Memory usage (warning threshold: 80%).

\- CPU usage (warning threshold: 85%).

\- Flask application health through the `/health` endpoint.



\## 3. Logging



Monitoring results are recorded with timestamps in:



`/opt/devops-app/logs/monitor.log`



The log records resource readings, warnings, application health, and the overall monitoring result.



\## 4. Automated Execution



A systemd oneshot service executes the monitoring script. A systemd timer schedules it to run every minute.



Service: `devops-monitor.service`



Timer: `devops-monitor.timer`



\## 5. Useful Commands



```bash

sudo systemctl status devops-monitor.timer

sudo systemctl start devops-monitor.service

sudo systemctl list-timers

sudo tail -n 30 /opt/devops-app/logs/monitor.log
