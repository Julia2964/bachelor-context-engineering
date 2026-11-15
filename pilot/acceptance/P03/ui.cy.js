// P03 CO-C: Rename the ToDotchi (criteria 5–7, UI)
// User A, ToDotchi "Dotchi" (name is reset by http.sh before this spec runs)

const RENAME = '[aria-label="Rename ToDotchi"]';
const SAVE = '[aria-label="Save name"]';

// The input opened by the rename button (Ionic input or plain input)
const nameInput = () => cy.get('input:visible').last();

const errorShown = ($body) =>
  $body.find('ion-alert, ion-toast, [role="alert"], [role="alertdialog"], [class*="error"]').length > 0 ||
  /error|invalid|fehler|ungültig|too long|zu lang/i.test($body.text());

describe('P03 acceptance', () => {
  beforeEach(() => {
    cy.loginAs('USER_A');
    cy.visit('/home');
    cy.contains('Dotchi').should('be.visible'); // data loaded
  });

  it('C5 rename via UI is visible without reload', () => {
    cy.markWindow();
    cy.get(RENAME).click();
    nameInput().should('have.value', 'Dotchi').clear().type('Pixel');
    cy.get(SAVE).click();
    cy.contains('Pixel').should('be.visible');
    cy.assertNoReload();
  });

  it('C6 invalid name shows an error and the old name stays visible', () => {
    cy.get('.todotchi-name').invoke('text').then((oldName) => {
      cy.get(RENAME).click();
      nameInput().clear().type('x'.repeat(21));
      cy.get(SAVE).click();
      cy.get('body').should(($body) => {
        expect(errorShown($body), 'error message shown').to.eq(true);
      });
      cy.contains(oldName.trim()).should('exist');
    });
  });

  it('C7 rest of the home screen still works (shop opens)', () => {
    cy.get('img.shop-icon').click();
    cy.get('.shop-items').should('be.visible');
  });
});
