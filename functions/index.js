const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');

const geminiApiKey = defineSecret('GEMINI_API_KEY');

const DEFAULT_MODELS = [
  'gemini-flash-lite-latest',
  'gemini-3.8-flash',
  'gemini-flash-latest',
];

exports.geminiProxy = onRequest(
  { secrets: [geminiApiKey], cors: true },
  async (req, res) => {
    if (req.method !== 'POST') {
      res.status(405).json({ error: 'Method not allowed' });
      return;
    }

    const { payload, models } = req.body || {};
    if (!payload) {
      res.status(400).json({ error: 'Missing payload' });
      return;
    }

    const modelList = Array.isArray(models) && models.length > 0
      ? models
      : DEFAULT_MODELS;

    const apiKey = geminiApiKey.value();
    let lastStatus = 500;
    let lastBody = '';

    for (const model of modelList) {
      try {
        const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;
        const upstream = await fetch(url, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(payload),
        });

        const text = await upstream.text();
        if (upstream.status === 200) {
          res.status(200).type('application/json').send(text);
          return;
        }

        lastStatus = upstream.status;
        lastBody = text;
        if (![404, 429, 503].includes(upstream.status)) {
          res.status(upstream.status).type('application/json').send(text);
          return;
        }
      } catch (err) {
        lastBody = String(err);
      }
    }

    res.status(lastStatus).send(lastBody);
  },
);
