# Production runtime files

This folder contains the host-level deployment pieces for a production-like
setup on this machine.

## Backend service

Install the service:

```bash
sudo cp deployment/systemd/saleor-backend.service /etc/systemd/system/saleor-backend.service
sudo systemctl daemon-reload
sudo systemctl enable --now saleor-backend
```

## Environment

Copy `deployment/systemd/saleor-backend.env.example` to `.env.prod` and edit the
values for your real hostnames and secrets.

## Health check

The backend exposes `/health/`. A simple check is:

```bash
curl -f http://127.0.0.1:8000/health/
```
