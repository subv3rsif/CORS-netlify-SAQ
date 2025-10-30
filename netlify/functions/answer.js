// Netlify Function: Answer
// Proxy vers n8n: /webhook/api/answer/v2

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
    if (!payload.run_id || !payload.artwork_id || !payload.enigma_id || !payload.answer) {
      return {
        statusCode: 400,
        headers,
        body: JSON.stringify({ 
          error: 'Missing required fields: run_id, artwork_id, enigma_id, answer' 
        })
      };
    }

    // Appel vers n8n (version V2)
    const response = await fetch(`${N8N_BASE}/api/answer/v2`, {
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
    console.error('Error in answer function:', error);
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
