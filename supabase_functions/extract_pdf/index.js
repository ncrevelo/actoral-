import express from 'express';
import fetch from 'node-fetch';
import pdf from 'pdf-parse';

const app = express();
app.use(express.json({ limit: '25mb' }));

// POST { signedUrl: 'https://...' }
app.post('/', async (req, res) => {
  try {
    const { signedUrl } = req.body || {};
    if (!signedUrl) return res.status(400).json({ error: 'signedUrl is required' });

    // Download the PDF from the signed URL
    const resp = await fetch(signedUrl);
    if (!resp.ok) {
      return res.status(502).json({ error: `Failed to download PDF: ${resp.status}` });
    }

    const buffer = await resp.arrayBuffer();
    const data = Buffer.from(buffer);

    // Use pdf-parse to extract text
    const parsed = await pdf(data);
    const text = parsed.text || '';

    // Return the extracted text as JSON
    return res.status(200).json({ text });
  } catch (err) {
    console.error('extract-pdf error', err);
    return res.status(500).json({ error: err?.message || String(err) });
  }
});

// health check
app.get('/', (_req, res) => res.send('OK'));

const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`extract-pdf listening on ${port}`));
