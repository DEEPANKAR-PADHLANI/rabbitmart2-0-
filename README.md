# RabbitMart

RabbitMart is a RabbitMQ-backed service marketplace demo. It includes a browser-based storefront, an Express backend, AMQP consumers, and PowerShell utilities for provisioning and monitoring service queues.

## Repository structure

- `website/` — static storefront assets
- `backend/` — Express API and RabbitMQ publisher
- `amqp-consumer/` — service queue consumer
- `amqp-consumer-dynamic/` — queue-discovering consumer
- `*.ps1` — RabbitMQ setup, publishing, consumption, and monitoring utilities

## Local setup

Requirements:

- Node.js 18 or later
- RabbitMQ with the management plugin enabled

Configure and start the backend:

```powershell
Copy-Item backend/.env.example backend/.env
# Edit backend/.env and set your RabbitMQ credentials.
Set-Location backend
npm ci
npm start
```

The application listens on `http://localhost:8085` by default. Never commit `backend/.env` or real credentials; only the placeholder `.env.example` is tracked.

## RabbitMQ consumers

Each consumer has its own `package.json`. Install its dependencies in that directory and provide credentials through environment variables or supported command-line arguments before starting it.

## Security

- Keep secrets in local environment files or a secret manager.
- Use a dedicated RabbitMQ user with only the permissions required by the application.
- Rotate any credential that has previously been committed or shared publicly.

