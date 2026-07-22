'use strict';

const fs = require('fs');
const path = require('path');
const amqp = require('amqplib');

const queues = [
  'order-service.queue', 'payment-services.queue', 'contact-services.queue',
  'customer-support.queue', 'delivery-shipping-services.queue',
  'booking-appointment-services.queue', 'product-catalog.queue',
  'user-registration-login.queue', 'order-tracking.queue', 'returns-refunds.queue',
  'subscription-services.queue', 'reviews-ratings.queue', 'live-chat.queue',
  'notifications-email-sms.queue', 'invoice-billing.queue', 'wishlist.queue',
  'search-service.queue', 'faq-help-center.queue', 'profile-management.queue',
  'loyalty-rewards.queue', 'coupon-discount-management.queue',
  'inventory-stock-management.queue'
];

function argument(name, fallback) {
  const prefix = `--${name}=`;
  const value = process.argv.find(value => value.startsWith(prefix));
  return value ? value.slice(prefix.length) : fallback;
}

function loadProjectEnv() {
  const envPath = path.resolve(__dirname, '..', '..', '.env');
  if (!fs.existsSync(envPath)) return;
  for (const line of fs.readFileSync(envPath, 'utf8').split(/\r?\n/)) {
    const match = line.match(/^([^#=]+)=(.*)$/);
    if (match && process.env[match[1]] === undefined) process.env[match[1]] = match[2];
  }
}

loadProjectEnv();
const host = argument('host', process.env.RABBITMQ_HOST || 'localhost');
const port = Number(argument('port', process.env.RABBITMQ_PORT || '5672'));
const user = argument('user', process.env.RABBITMQ_DEFAULT_USER || 'admin');
const password = argument('password', process.env.RABBITMQ_DEFAULT_PASS);
const ackDelayMs = Math.max(0, Number(argument('ack-delay-ms', '50')));
const durationSeconds = Math.max(0, Number(argument('duration-seconds', '0')));
if (!password) throw new Error('RabbitMQ password was not supplied and was not found in .env.');

let connection;
let stopping = false;
let acknowledged = 0;
const perQueue = new Map(queues.map(queue => [queue, 0]));

async function stop(reason) {
  if (stopping) return;
  stopping = true;
  console.log(`\nStopping (${reason}). Total acknowledged: ${acknowledged}`);
  try { if (connection) await connection.close(); } catch (_) {}
  process.exit(0);
}

async function main() {
  const url = `amqp://${encodeURIComponent(user)}:${encodeURIComponent(password)}@${host}:${port}`;
  connection = await amqp.connect(url);
  connection.on('error', error => console.error('AMQP connection error:', error.message));
  connection.on('close', () => { if (!stopping) process.exitCode = 1; });

  for (const queue of queues) {
    const channel = await connection.createChannel();
    await channel.assertQueue(queue, { durable: true });
    await channel.prefetch(1);
    await channel.consume(queue, message => {
      if (!message) return;
      setTimeout(() => {
        if (stopping) return;
        channel.ack(message);
        acknowledged += 1;
        perQueue.set(queue, perQueue.get(queue) + 1);
      }, ackDelayMs);
    }, { noAck: false });
  }

  console.log(`Connected to ${host}:${port}`);
  console.log(`Consuming and acknowledging ${queues.length} queues with ${ackDelayMs}ms delay.`);
  console.log('Press Ctrl+C to stop.');
  setInterval(() => {
    const active = [...perQueue.values()].filter(count => count > 0).length;
    console.log(`${new Date().toISOString()} acknowledged=${acknowledged} active_queues=${active}/${queues.length}`);
  }, 5000).unref();
  if (durationSeconds > 0) setTimeout(() => stop('duration reached'), durationSeconds * 1000);
}

process.on('SIGINT', () => stop('Ctrl+C'));
process.on('SIGTERM', () => stop('termination requested'));
main().catch(error => { console.error(error); process.exit(1); });
