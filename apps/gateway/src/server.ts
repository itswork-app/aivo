import { Elysia } from 'elysia';
import { swagger } from '@elysiajs/swagger';
import { cors } from '@elysiajs/cors';
import sql from './db';
import { ArenaService } from '../../../packages/sdk/src/gen/schema_connect';

// Implementing the Aivo Gateway
// This API Hub bridges the B2C Terminal and the RZUNA Indexer
const app = new Elysia({ prefix: '/api/v1' })
  .use(cors())
  .use(swagger({
    documentation: {
      info: {
        title: 'Aivo.sh Gateway API',
        version: '1.0.0',
        description: 'Universal Gateway for Aivo Monad Platform'
      }
    }
  }))
  .get('/health', () => ({ status: 'ok', service: 'Aivo Gateway Engine' }))
  
  // Arena Service Endpoints (Mapped from Protobuf Schema)
  .group('/arena', (app) =>
    app
      .get('/tokens', async ({ query }) => {
        const limit = Number(query.limit) || 20;
        const offset = Number(query.offset) || 0;
        // In full implementation, we fetch from our Postgres 'tokens' table indexed by RZUNA
        return {
          tokens: [
            // Dummy data to ensure type alignment until Indexer fills DB
            {
              address: '0x0000000000000000000000000000000000000000',
              name: 'Aivo Demo Token',
              symbol: 'DEMO',
              price_mon: '0.0001',
              graduation_pct: 15.5,
              trust_score: 95
            }
          ]
        };
      })
      .get('/tokens/:address', async ({ params: { address } }) => {
        return {
          summary: {
            address: address,
            name: 'Aivo Demo Token',
            symbol: 'DEMO',
            price_mon: '0.0001',
            graduation_pct: 15.5,
            trust_score: 95
          },
          market_cap_mon: '100000',
          total_volume_mon: '50000',
          creator_address: '0xCreator',
          holder_count: 1500
        };
      })
  )
  
  // Leaderboard Service Endpoints
  .group('/leaderboard', (app) =>
    app
      .get('/:category', async ({ params: { category } }) => {
        // Categories: warriors, strategists, support, summoners
        return {
          entries: [
            {
              wallet_address: '0xWhale',
              username: 'AivoLegend',
              score: '50000',
              rank: 1
            }
          ]
        };
      })
  )

  .listen(3001);

console.log(
  `🚀 Aivo Gateway is running at ${app.server?.hostname}:${app.server?.port}`
);
