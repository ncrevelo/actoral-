PDF extraction function (Node.js)

This is a small serverless/HTTP function that downloads a PDF from a signed URL and extracts text using pdf-parse.

Files
- index.js: Express app that accepts POST { signedUrl } and returns { text }
- package.json: deps (express, pdf-parse, node-fetch)

Deploy options

1) Vercel (recommended quick deploy)
- Install Vercel CLI: `npm i -g vercel`
- From this folder run:
  vercel --prod
- Vercel detects Node and deploys. The deployed function URL will be e.g. `https://<your-project>.vercel.app/api/extract-pdf`.
- If using Vercel's serverless routes, you can place `index.js` inside `api/extract-pdf.js` and deploy the project root.

2) Cloud Run (Docker)
- Create Dockerfile (example below), build and push image, deploy to Cloud Run.

3) Heroku / any Node host
- `npm install` then `npm start`.

HTTP contract
- POST /
  Body: { "signedUrl": "https://..." }
  Response: 200 { "text": "...extracted text..." }
  Errors: 4xx/5xx with { error }

Security
- The function expects the signedUrl to be a Supabase signed URL; do not pass public URLs you don't trust.
- You can protect the function with an API key header and set the key in `AppConstants.pdfExtractionEndpoint` as a query param or via environment variables.

Testing locally
- npm install
- node index.js
- curl -X POST -H "Content-Type: application/json" -d '{"signedUrl":"<SIGNED_URL>"}' http://localhost:3000/

Notes
- For long PDFs, consider chunked extraction or streaming.
- If you need OCR for scanned PDFs, add Tesseract or an OCR provider to the pipeline.
