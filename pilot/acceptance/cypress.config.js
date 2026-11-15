const { defineConfig } = require('cypress');

// Acceptance tests run against the app built with docker compose (frontend served by the backend).
module.exports = defineConfig({
  e2e: {
    baseUrl: process.env.APP_BASE_URL || 'http://localhost:8080',
    specPattern: 'P0*/**/*.cy.js',
    supportFile: 'support/e2e.js',
    includeShadowDom: true,
    defaultCommandTimeout: 10000,
    video: false,
    retries: 0,
  },
  env: {
    // Passwords come from CYPRESS_USER_A_PASSWORD / CYPRESS_USER_B_PASSWORD
    USER_A_MAIL: 'testuser@example.com',
    USER_B_MAIL: 'testuser2@example.com',
  },
});
