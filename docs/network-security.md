# Network Security and Verification

## 1. Firewall Configuration

UFW is enabled on the Ubuntu server.

- Default incoming traffic: Denied
- Default outgoing traffic: Allowed
- SSH: TCP port 22 allowed
- HTTP: TCP port 80 allowed
- HTTPS: TCP port 443 allowed

Port 443 is allowed by the firewall, but TLS/SSL has not yet been configured.

## 2. Network Services

| Service | Address | Purpose |
|---|---|---|
| SSH | 0.0.0.0:22 | Remote administration |
| Nginx | 0.0.0.0:80 | HTTP reverse proxy |
| Gunicorn | 127.0.0.1:8000 | Flask application server |

Gunicorn listens only on localhost, preventing direct external access to the application server.

## 3. Application Request Flow

1. A client sends an HTTP request to the server.
2. Nginx receives the request on port 80.
3. Nginx forwards the request to Gunicorn on 127.0.0.1:8000.
4. Gunicorn runs the Flask application.
5. The application returns a response through Nginx to the client.

## 4. Verification Commands

- `sudo ufw status verbose`
- `sudo ss -tulpn`
- `curl http://127.0.0.1/health`
- `getent hosts github.com`

## 5. Verification Results

- Firewall was active with default incoming deny.
- SSH, HTTP and HTTPS firewall rules were present.
- Nginx was listening on port 80.
- Gunicorn was listening on localhost port 8000.
- Application health endpoint returned status: ok.
- DNS lookup for github.com succeeded.

## 6. Security Notes

The application server is not directly exposed to the network.
Nginx acts as the public-facing reverse proxy.
SSH key-based authentication and disabling password authentication remain pending configuration.
