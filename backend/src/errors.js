class HttpError extends Error {
  constructor(status, message, details) {
    super(message);
    this.status = status;
    this.details = details;
  }
}

function notFound(_req, res) {
  res.status(404).json({ message: 'Endpoint not found. See GET /api for the list of endpoints.' });
}

// eslint-disable-next-line no-unused-vars
function errorHandler(err, _req, res, _next) {
  if (err instanceof HttpError) {
    return res.status(err.status).json({ message: err.message, details: err.details });
  }
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ message: 'Invalid JSON body.' });
  }
  console.error(err);
  res.status(500).json({ message: 'Internal server error.' });
}

module.exports = { HttpError, notFound, errorHandler };
