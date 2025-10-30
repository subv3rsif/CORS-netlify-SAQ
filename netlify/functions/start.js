// Netlify Function: Start Run
// Proxy vers n8n: /webhook/api/run/start

const N8N_BASE = process.env.N8N_BASE || 'https://n8n.stereogram.me/webhook';

exports.handler = async (event) => {
  // Headers CORS
  const headers = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Content-Type': 'application/json'
  };

  // Gestion de la requête OPTIONS (preflight CORS)
  if (event.httpMethod === 'OPTIONS') {
    return {
      statusCode: 200,
      headers,
      body: ''
    };
  }

  // Seulement POST est autorisé
  if (event.httpMethod !== 'POST') {
    return {
      statusCode: 405,
      headers,
      body: JSON.stringify({ error: 'Method Not Allowed' })
    };
  }

  try {
    // Parse le body
    const payload = JSON.parse(event.body || '{}');

    // Validation basique
    if (!payload.device_uuid || !payload.loop) {
      return {
        statusCode: 400,
        headers,
        body: JSON.stringify({ 
          error: 'Missing required fields: device_uuid, loop' 
        })
      };
    }

    // Appel vers n8n
    const response = await fetch(`${N8N_BASE}/api/run/start`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });

    const data = await response.text();

    return {
      statusCode: response.status,
      headers,
      body: data
    };

  } catch (error) {
    console.error('Error in start function:', error);
    return {
      statusCode: 500,
      headers,
      body: JSON.stringify({ 
        error: 'Internal Server Error',
        message: error.message 
      })
    };
  }
};
