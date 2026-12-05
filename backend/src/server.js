const { createApp } = require('./app');
const { port, jwtSecret } = require('./config');

if (jwtSecret === 'dev-only-secret-change-me') {
  console.warn('[warning] JWT_SECRET is not set, using the built-in development secret.');
}

// Listen on 0.0.0.0 so the Android emulator / phones on the same network can reach it
createApp().listen(port, '0.0.0.0', () => {
  console.log(`Honkai Star Retail API running at http://localhost:${port}/api`);
});
