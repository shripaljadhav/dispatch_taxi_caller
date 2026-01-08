#!/usr/bin/env node

/**
 * UnitedCab WebSocket Server
 * 
 * Bridges Redis pub/sub to WebSocket clients
 * Allows mobile apps to receive real-time updates from Laravel backend
 */

const WebSocket = require('ws');
const redis = require('redis');
const path = require('path');

// Load .env from current directory OR parent Laravel directory
const envPath = require('fs').existsSync(path.join(__dirname, '.env')) 
  ? path.join(__dirname, '.env')
  : path.join(__dirname, '../.env');
  
require('dotenv').config({ path: envPath });
console.log(`📄 Loading config from: ${envPath}`);

// Configuration
const WS_PORT = process.env.WEBSOCKET_PORT || 6001;
const REDIS_HOST = process.env.REDIS_HOST || '127.0.0.1';
const REDIS_PORT = process.env.REDIS_PORT || 6379;
const REDIS_PASSWORD = process.env.REDIS_PASSWORD || null;
const REDIS_TLS = process.env.REDIS_TLS === 'true';

console.log('╔══════════════════════════════════════════════════════════════════════════════╗');
console.log('║                                                                              ║');
console.log('║                  🚀 UnitedCab WebSocket Server                              ║');
console.log('║                                                                              ║');
console.log('╚══════════════════════════════════════════════════════════════════════════════╝\n');

// Create WebSocket server
const wss = new WebSocket.Server({ 
  port: WS_PORT,
  perMessageDeflate: false
});

console.log(`✅ WebSocket server listening on ws://0.0.0.0:${WS_PORT}`);

// Create Redis subscriber client
const redisConfig = {
  socket: {
    host: REDIS_HOST,
    port: REDIS_PORT
  },
  password: REDIS_PASSWORD || undefined
};

// Enable TLS if required (for Upstash or other cloud Redis)
if (REDIS_TLS) {
  redisConfig.socket.tls = true;
  redisConfig.socket.rejectUnauthorized = false; // Allow self-signed certs
  console.log(`🔐 TLS enabled for Redis connection`);
}

const subscriber = redis.createClient(redisConfig);

subscriber.on('error', (err) => {
  console.error('❌ Redis subscriber error:', err);
});

subscriber.on('connect', () => {
  console.log(`✅ Redis subscriber connected to ${REDIS_HOST}:${REDIS_PORT}`);
});

// Store client subscriptions
const clientSubscriptions = new Map();

// Connect to Redis
subscriber.connect().then(() => {
  console.log('✅ Redis subscriber ready');
  console.log('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('📡 Waiting for WebSocket connections...');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
}).catch((err) => {
  console.error('❌ Redis connection failed:', err);
  process.exit(1);
});

// Handle WebSocket connections
wss.on('connection', (ws, req) => {
  const clientIp = req.socket.remoteAddress;
  const clientId = Math.random().toString(36).substring(7);
  
  console.log(`[${new Date().toISOString()}] 🔌 Client connected: ${clientId} from ${clientIp}`);
  
  // Store client subscriptions
  clientSubscriptions.set(ws, {
    id: clientId,
    channels: new Set(),
    psubscriptions: new Map()
  });

  // Send welcome message
  ws.send(JSON.stringify({
    event: 'connected',
    data: {
      message: 'Connected to UnitedCab WebSocket server',
      client_id: clientId,
      timestamp: new Date().toISOString()
    }
  }));

  // Handle incoming messages from client
  ws.on('message', async (message) => {
    try {
      const data = JSON.parse(message);
      const clientInfo = clientSubscriptions.get(ws);
      
      console.log(`[${clientId}] 📨 Received:`, data);

      switch (data.action) {
        case 'subscribe':
          await handleSubscribe(ws, data.channel, clientInfo);
          break;
          
        case 'unsubscribe':
          await handleUnsubscribe(ws, data.channel, clientInfo);
          break;
          
        case 'psubscribe':
          await handlePatternSubscribe(ws, data.pattern, clientInfo);
          break;
          
        case 'ping':
          ws.send(JSON.stringify({ event: 'pong', timestamp: new Date().toISOString() }));
          break;
          
        default:
          ws.send(JSON.stringify({
            event: 'error',
            data: { message: `Unknown action: ${data.action}` }
          }));
      }
    } catch (err) {
      console.error(`[${clientId}] ⚠️  Error processing message:`, err);
      ws.send(JSON.stringify({
        event: 'error',
        data: { message: err.message }
      }));
    }
  });

  // Handle client disconnect
  ws.on('close', () => {
    const clientInfo = clientSubscriptions.get(ws);
    console.log(`[${new Date().toISOString()}] 🔌 Client disconnected: ${clientId}`);
    
    // Clean up subscriptions
    if (clientInfo) {
      clientInfo.channels.forEach(channel => {
        subscriber.unsubscribe(channel);
      });
      clientInfo.psubscriptions.forEach((_, pattern) => {
        subscriber.pUnsubscribe(pattern);
      });
    }
    
    clientSubscriptions.delete(ws);
  });

  ws.on('error', (err) => {
    console.error(`[${clientId}] ❌ WebSocket error:`, err);
  });
});

// Handle channel subscription
async function handleSubscribe(ws, channel, clientInfo) {
  if (!channel) {
    ws.send(JSON.stringify({
      event: 'error',
      data: { message: 'Channel name required' }
    }));
    return;
  }

  try {
    // Add to client's subscriptions
    clientInfo.channels.add(channel);
    
    // Subscribe to Redis channel
    await subscriber.subscribe(channel, (message) => {
      // Broadcast to this client
      if (ws.readyState === WebSocket.OPEN) {
        try {
          const data = JSON.parse(message);
          ws.send(JSON.stringify({
            event: 'message',
            channel: channel,
            data: data
          }));
          console.log(`[${clientInfo.id}] 📤 Sent to client from ${channel}`);
        } catch (e) {
          ws.send(JSON.stringify({
            event: 'message',
            channel: channel,
            data: message
          }));
        }
      }
    });

    ws.send(JSON.stringify({
      event: 'subscribed',
      channel: channel,
      timestamp: new Date().toISOString()
    }));
    
    console.log(`[${clientInfo.id}] ✅ Subscribed to: ${channel}`);
  } catch (err) {
    console.error(`[${clientInfo.id}] ❌ Subscribe error:`, err);
    ws.send(JSON.stringify({
      event: 'error',
      data: { message: `Failed to subscribe: ${err.message}` }
    }));
  }
}

// Handle channel unsubscription
async function handleUnsubscribe(ws, channel, clientInfo) {
  try {
    await subscriber.unsubscribe(channel);
    clientInfo.channels.delete(channel);
    
    ws.send(JSON.stringify({
      event: 'unsubscribed',
      channel: channel,
      timestamp: new Date().toISOString()
    }));
    
    console.log(`[${clientInfo.id}] ✅ Unsubscribed from: ${channel}`);
  } catch (err) {
    console.error(`[${clientInfo.id}] ❌ Unsubscribe error:`, err);
  }
}

// Handle pattern subscription
async function handlePatternSubscribe(ws, pattern, clientInfo) {
  if (!pattern) {
    ws.send(JSON.stringify({
      event: 'error',
      data: { message: 'Pattern required' }
    }));
    return;
  }

  try {
    await subscriber.pSubscribe(pattern, (message, channel) => {
      if (ws.readyState === WebSocket.OPEN) {
        try {
          const data = JSON.parse(message);
          ws.send(JSON.stringify({
            event: 'message',
            channel: channel,
            pattern: pattern,
            data: data
          }));
          console.log(`[${clientInfo.id}] 📤 Sent to client from ${channel} (pattern: ${pattern})`);
        } catch (e) {
          ws.send(JSON.stringify({
            event: 'message',
            channel: channel,
            pattern: pattern,
            data: message
          }));
        }
      }
    });

    clientInfo.psubscriptions.set(pattern, true);
    
    ws.send(JSON.stringify({
      event: 'psubscribed',
      pattern: pattern,
      timestamp: new Date().toISOString()
    }));
    
    console.log(`[${clientInfo.id}] ✅ Pattern subscribed: ${pattern}`);
  } catch (err) {
    console.error(`[${clientInfo.id}] ❌ Pattern subscribe error:`, err);
    ws.send(JSON.stringify({
      event: 'error',
      data: { message: `Failed to pattern subscribe: ${err.message}` }
    }));
  }
}

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\n\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('🛑 Shutting down WebSocket server...');
  
  wss.clients.forEach((ws) => {
    ws.close();
  });
  
  subscriber.quit().then(() => {
    console.log('✅ Redis connection closed');
    console.log('✅ Server shut down gracefully');
    process.exit(0);
  });
});

// Log server stats every 60 seconds
setInterval(() => {
  console.log(`\n📊 Server Stats: ${wss.clients.size} connected clients, ${clientSubscriptions.size} active subscriptions`);
}, 60000);

