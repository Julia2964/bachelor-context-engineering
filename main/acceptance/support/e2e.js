// Login via the real login page (Firebase + backend login).
// The session is cached, so the login runs only once per user and spec run.
Cypress.Commands.add('loginAs', (user) => {
  const mail = Cypress.env(`${user}_MAIL`);
  const password = Cypress.env(`${user}_PASSWORD`);
  if (!password) {
    throw new Error(`Missing password: set CYPRESS_${user}_PASSWORD`);
  }

  cy.session(
    user,
    () => {
      cy.visit('/login');
      cy.get('input[placeholder="email address"]').type(mail).blur();
      cy.get('input[placeholder="passwort"]').type(password, { log: false }).blur();
      cy.contains('ion-button', 'Login').click();
      cy.location('pathname', { timeout: 20000 }).should('eq', '/home');
    },
    { cacheAcrossSpecs: true }
  );
});

// Marks the current window. If the page reloads, the marker is gone.
Cypress.Commands.add('markWindow', () => {
  cy.window().then((win) => {
    win.__acceptanceMarker = true;
  });
});

Cypress.Commands.add('assertNoReload', () => {
  cy.window().its('__acceptanceMarker').should('eq', true);
});
