# Frontend Website to RabbitMQ — Visual Integration Guide

This guide explains how to connect the standalone website in `D:\services\website` to the RabbitMQ stack in `D:\rabbitmq`.

> The current website is a frontend prototype. Its forms display success messages in the browser but do not yet send their data to RabbitMQ.

## 1. Use a backend between the browser and RabbitMQ

The browser must never connect directly to RabbitMQ. A direct connection would expose the RabbitMQ hostname, username, and password to every website visitor.

```mermaid
flowchart LR
    U[Customer] -->|uses| F[Frontend website<br/>HTML, CSS, JavaScript]
    F -->|HTTPS POST /api/events/:service| B[Backend API<br/>validation + authentication]
    B -->|AMQP publish| X{{services.events<br/>direct exchange}}
    X -->|routing key| Q1[order-service.queue]
    X -->|routing key| Q2[payment-services.queue]
    X -->|routing key| Q3[...20 more queues]
    Q1 --> C1[Order consumer]
    Q2 --> C2[Payment consumer]
    Q3 --> C3[Service consumers]
    C1 --> D[(Application database)]
    C2 --> D
    C3 --> D
    R[RabbitMQ Management API] --> Z[Zabbix]
    Q1 -.metrics.-> R
    Q2 -.metrics.-> R
    Q3 -.metrics.-> R
```

The backend returns `202 Accepted` after RabbitMQ confirms that the event was accepted. A service consumer processes the event later and acknowledges it.

## 2. Service routing map

The existing `services.events` direct exchange uses these routing keys:

| Website service | Routing key | RabbitMQ queue |
|---|---|---|
| Order Service | `order-service` | `order-service.queue` |
| Payment Services | `payment-services` | `payment-services.queue` |
| Contact Services | `contact-services` | `contact-services.queue` |
| Customer Support | `customer-support` | `customer-support.queue` |
| Delivery/Shipping Services | `delivery-shipping-services` | `delivery-shipping-services.queue` |
| Booking/Appointment Services | `booking-appointment-services` | `booking-appointment-services.queue` |
| Product Catalog | `product-catalog` | `product-catalog.queue` |
| User Registration & Login | `user-registration-login` | `user-registration-login.queue` |
| Order Tracking | `order-tracking` | `order-tracking.queue` |
| Returns & Refunds | `returns-refunds` | `returns-refunds.queue` |
| Subscription Services | `subscription-services` | `subscription-services.queue` |
| Reviews & Ratings | `reviews-ratings` | `reviews-ratings.queue` |
| Live Chat | `live-chat` | `live-chat.queue` |
| Notifications (Email/SMS) | `notifications-email-sms` | `notifications-email-sms.queue` |
| Invoice & Billing | `invoice-billing` | `invoice-billing.queue` |
| Wishlist | `wishlist` | `wishlist.queue` |
| Search Service | `search-service` | `search-service.queue` |
| FAQ & Help Center | `faq-help-center` | `faq-help-center.queue` |
| Profile Management | `profile-management` | `profile-management.queue` |
| Loyalty & Rewards | `loyalty-rewards` | `loyalty-rewards.queue` |
| Coupon & Discount Management | `coupon-discount-management` | `coupon-discount-management.queue` |
| Inventory/Stock Management | `inventory-stock-management` | `inventory-stock-management.queue` |

## 3. Request sequence

The following example shows an order submitted from the website.

```mermaid
sequenceDiagram
    actor Customer
    participant UI as NexaHub website
    participant API as Website backend API
    participant RMQ as RabbitMQ
    participant Queue as order-service.queue
    participant Worker as Order consumer
    participant DB as Application database

    Customer->>UI: Complete Order Service form
    UI->>API: POST /api/events/order-service
    API->>API: Authenticate and validate input
    API->>RMQ: Publish persistent order-service event
    RMQ->>Queue: Route through services.events
    RMQ-->>API: Publisher confirmation
    API-->>UI: 202 Accepted + event ID
    UI-->>Customer: Request received
    Queue->>Worker: Deliver event
    Worker->>DB: Create order
    Worker->>Queue: ACK
```

## 4. Create a backend API

Create a new directory separate from the browser files:

```text
D:\services
├── website
│   ├── index.html
│   ├── app.js
│   └── styles.css
└── backend
    ├── package.json
    ├── server.js
    └── .env                 # server only; never commit
```

Install a small Node.js API:

```powershell
cd D:\services
mkdir backend
cd backend
npm init -y
npm install express amqplib dotenv
```

Create `D:\services\backend\.env`:

```dotenv
PORT=8085
AMQP_URL=amqp://website_publisher:REPLACE_WITH_SECRET@localhost:5672
RABBITMQ_EXCHANGE=services.events
```

Do not put this file or its password in frontend JavaScript.

## 5. Backend publisher example

Create `D:\services\backend\server.js`:

```javascript
const crypto = require('crypto');
const express = require('express');
const amqp = require('amqplib');
require('dotenv').config();

const app = express();
app.use(express.json({ limit: '100kb' }));
app.use(express.static('../website'));

const allowedServices = new Set([
  'order-service', 'payment-services', 'contact-services',
  'customer-support', 'delivery-shipping-services',
  'booking-appointment-services', 'product-catalog',
  'user-registration-login', 'order-tracking', 'returns-refunds',
  'subscription-services', 'reviews-ratings', 'live-chat',
  'notifications-email-sms', 'invoice-billing', 'wishlist',
  'search-service', 'faq-help-center', 'profile-management',
  'loyalty-rewards', 'coupon-discount-management',
  'inventory-stock-management'
]);

let channel;

async function connectRabbitMQ() {
  const connection = await amqp.connect(process.env.AMQP_URL);
  channel = await connection.createConfirmChannel();
  await channel.assertExchange(
    process.env.RABBITMQ_EXCHANGE,
    'direct',
    { durable: true }
  );
}

app.post('/api/events/:service', async (request, response) => {
  const service = request.params.service;
  if (!allowedServices.has(service)) {
    return response.status(404).json({ error: 'Unknown service' });
  }
  if (!request.body || typeof request.body !== 'object') {
    return response.status(400).json({ error: 'JSON body is required' });
  }

  const event = {
    event_id: crypto.randomUUID(),
    event_type: `${service}.submitted`,
    service,
    created_at: new Date().toISOString(),
    source: 'nexahub-website',
    data: request.body
  };

  try {
    channel.publish(
      process.env.RABBITMQ_EXCHANGE,
      service,
      Buffer.from(JSON.stringify(event)),
      { persistent: true, contentType: 'application/json' }
    );
    await channel.waitForConfirms();
    response.status(202).json({ accepted: true, event_id: event.event_id });
  } catch (error) {
    console.error(error);
    response.status(503).json({ error: 'Message broker unavailable' });
  }
});

connectRabbitMQ()
  .then(() => app.listen(process.env.PORT, () => {
    console.log(`Website and API: http://localhost:${process.env.PORT}`);
  }))
  .catch(error => {
    console.error('RabbitMQ connection failed:', error);
    process.exit(1);
  });
```

For production, add automatic RabbitMQ reconnection, request authentication, schema validation, rate limiting, HTTPS, structured logs, and idempotency handling.

## 6. Send a website form to the backend

In the frontend form handler, replace the browser-only success behavior with a request to the backend:

```javascript
async function submitService(service, formData) {
  const response = await fetch(`/api/events/${service}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(formData)
  });

  const result = await response.json();
  if (!response.ok) throw new Error(result.error || 'Request failed');
  return result;
}

// Order Service example
const result = await submitService('order-service', {
  product: 'Wireless headphones',
  quantity: 2,
  delivery_address: 'New Delhi, India'
});

console.log('RabbitMQ event accepted:', result.event_id);
```

The service ID used by the frontend must match the routing key in the mapping table.

## 7. Create a restricted publisher account

Do not use the RabbitMQ `admin` account from the backend. Create a publisher with permission to write only to `services.events`:

```powershell
docker exec rabbitmq-monitoring-rabbitmq-1 `
  rabbitmqctl add_user website_publisher REPLACE_WITH_A_LONG_SECRET

docker exec rabbitmq-monitoring-rabbitmq-1 `
  rabbitmqctl set_permissions -p / website_publisher `
  "^$" "^services\.events$" "^$"
```

Store the password in the backend `.env` or a production secret manager.

```mermaid
flowchart TD
    A[Website publisher account] --> B{Allowed operation?}
    B -->|Write services.events| C[Allowed]
    B -->|Read queues| D[Denied]
    B -->|Configure resources| D
    B -->|RabbitMQ administration| D
```

## 8. Start the integrated website

Start RabbitMQ first:

```powershell
cd D:\rabbitmq
docker compose up -d
```

Start the backend, which also serves the frontend:

```powershell
cd D:\services\backend
node server.js
```

Open:

```text
http://localhost:8085
```

Do not also run `python -m http.server 8085`; the Node backend now owns that port and serves both the website and `/api`.

## 9. Verify the complete path

1. Open `http://localhost:8085`.
2. Open **Order Service**.
3. Complete and submit the form.
4. Open RabbitMQ Management at `http://localhost:15672`.
5. Select **Queues and Streams**.
6. Confirm that `order-service.queue` increased by one message.
7. Open the queue and use **Get messages** with `Ack message requeue true` to inspect the JSON without removing it.
8. Open Zabbix at `http://localhost:8082`.
9. Open **RabbitMQ Service Monitoring** and wait for its next collection cycle.

```mermaid
flowchart LR
    A[Submit website form] --> B{API response}
    B -->|202| C[Check queue count +1]
    B -->|400/404| D[Fix form data or service ID]
    B -->|503| E[Check RabbitMQ and backend logs]
    C --> F[Check JSON payload]
    F --> G[Check Zabbix dashboard]
```

## 10. Consumer responsibilities

A backend publisher only places messages in queues. Each queue also needs a service consumer that processes and acknowledges its messages.

```mermaid
stateDiagram-v2
    [*] --> Ready: publisher sends event
    Ready --> Unacked: consumer receives event
    Unacked --> Completed: consumer ACKs success
    Unacked --> Ready: consumer NACKs and requeues
    Unacked --> Failed: retry policy exhausted
    Completed --> [*]
    Failed --> [*]
```

Use the existing demo AMQP consumer only for monitoring demonstrations:

```powershell
node D:\rabbitmq\scripts\amqp-consumer\consumer.js --ack-delay-ms=5000
```

Real consumers must implement the business operation for their queue—for example, creating the order, authorizing a payment, or sending a notification—before acknowledging the message.

## Security checklist

- Keep all RabbitMQ credentials on the backend.
- Never include `AMQP_URL` in `website/app.js` or browser storage.
- Authenticate users before accepting sensitive service requests.
- Validate every request against a schema.
- Use TLS (`https` and `amqps`) outside local development.
- Use restricted RabbitMQ users for publishers and consumers.
- Use publisher confirmations and persistent messages.
- Add dead-letter queues and bounded retry policies.
- Do not publish card numbers, passwords, OTPs, or unnecessary personal data.
- Correlate events using `event_id`, but do not expose internal credentials in logs.
