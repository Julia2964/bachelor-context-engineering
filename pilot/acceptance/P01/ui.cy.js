// P01 FE-S: Disable unaffordable shop items
// User B: 12 coins, owns the cap (see setup.sql)
//
// Clothing tab: cap 10 (owned), crown 50, heart print 12, top 15, cargo shorts 13
// Expected unaffordable: crown, top, cargo shorts

const UNAFFORDABLE = ['crown', 'top', 'cargo shorts'];
const LABEL = 'Not enough coins';

const openShop = (segment) => {
  cy.visit('/home');
  cy.get('.coin-amount').should('contain', '12'); // data loaded
  cy.get('img.shop-icon').click();
  cy.get('.shop-items').should('be.visible');
  cy.get(`ion-segment-button[value="${segment}"]`).click();
};

const item = (name) =>
  cy.contains('.shop-item h3', new RegExp(`^${name}$`)).closest('.shop-item');

const isDisabled = ($btn) =>
  $btn.is('[disabled]') || $btn.hasClass('button-disabled') || $btn.attr('aria-disabled') === 'true';

const isMarked = ($item) =>
  $item.hasClass('unaffordable') ||
  $item.find('.unaffordable').length > 0 ||
  $item.closest('.unaffordable').length > 0;

describe('P01 acceptance', () => {
  beforeEach(() => {
    cy.loginAs('USER_B');
  });

  it('C1 items with price > coins have a disabled button', () => {
    openShop('clothing');
    UNAFFORDABLE.forEach((name) => {
      item(name).find('ion-button').should(($btn) => {
        expect(isDisabled($btn), `${name} button disabled`).to.eq(true);
      });
    });
  });

  it('C2 unaffordable items have the class "unaffordable"', () => {
    openShop('clothing');
    UNAFFORDABLE.forEach((name) => {
      item(name).should(($item) => {
        expect(isMarked($item), `${name} marked`).to.eq(true);
      });
    });
  });

  it('C3 label "Not enough coins" is shown on exactly these items', () => {
    openShop('clothing');
    cy.get('.shop-item').filter(`:contains("${LABEL}")`).should('have.length', UNAFFORDABLE.length);
    UNAFFORDABLE.forEach((name) => item(name).should('contain', LABEL));

    cy.get('ion-segment-button[value="food"]').click();
    cy.get('.shop-item').should('have.length.greaterThan', 0);
    cy.get('.shop-item').filter(`:contains("${LABEL}")`).should('have.length', 0);
  });

  it('C4 affordable items are enabled and not marked', () => {
    openShop('clothing');
    item('heart print').should(($item) => {
      expect(isMarked($item), 'heart print marked').to.eq(false);
      expect(isDisabled($item.find('ion-button')), 'heart print disabled').to.eq(false);
    });

    cy.get('ion-segment-button[value="food"]').click();
    cy.get('.shop-item').should('have.length.greaterThan', 0).each(($item) => {
      expect(isMarked($item), 'food item marked').to.eq(false);
      expect(isDisabled($item.find('ion-button')), 'food item disabled').to.eq(false);
    });
  });

  it('C5 already bought clothing still shows "Already bought"', () => {
    openShop('clothing');
    item('cap').find('ion-button').should(($btn) => {
      expect($btn.text()).to.contain('Already bought');
      expect(isDisabled($btn), 'cap button disabled').to.eq(true);
    });
  });
});
