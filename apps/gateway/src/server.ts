import { Elysia, t } from 'elysia';
import { swagger } from '@elysiajs/swagger';
import { cors } from '@elysiajs/cors';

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
      .get('/tokens', async () => {
        // ... omitted for brevity ...
        return { tokens: [] };
      })
      .post('/prepare-metadata', async ({ body }) => {
        const { name, description, image } = body;
        
        try {
          // 1. Upload image to IPFS
          const { uploadToIPFS, uploadMetadataToIPFS } = await import('./pinata');
          const imageCID = await uploadToIPFS(image, name);
          
          // 2. Upload metadata JSON to IPFS
          const metadataCID = await uploadMetadataToIPFS(name, description, imageCID);
          
          return {
            success: true,
            metadataCID: metadataCID,
            imageCID: imageCID,
            ipfs_url: `ipfs://${metadataCID}`
          };
        } catch (error: any) {
          return {
            success: false,
            error: error.message
          };
        }
      }, {
        body: t.Object({
          name: t.String(),
          description: t.String(),
          image: t.File()
        }),
        type: 'multipart/form-data'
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
          category: category,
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
