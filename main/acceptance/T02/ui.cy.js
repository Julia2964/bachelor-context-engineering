// T02 FE-C: Statistics modal (criteria 1–6, UI)
// User A, data as returned by the existing endpoints in baseline (see notes.md):
//   GET /api/todos       -> 6 open to-dos (user A)
//   GET /api/todos/done  -> 10 done to-dos (users A + B, known baseline bug)
//   done per category: studying 3, sport 2, household 3, other_stuff 2; coins (sum of workload) 18
//
// Assumptions (see notes.md):
// - the modal is the presented ion-modal (class "show-modal")
// - each category count is shown next to its category name: in the same element or in the
//   closest parent element that contains a number (e.g. one row of the chart)
// - numbers are matched without word boundaries (labels and values can be adjacent in the DOM text)
// - the button can be a plain <button> or an IonButton. Ionic copies the aria-label of an IonButton
//   to the native button in its shadow DOM, so the selector matches 2 elements. The element in the
//   light DOM (the IonButton itself) is clicked (found in run block 1, see notes.md).
// - the layout check (C5, C6) uses the visible box of the ion-modal, not a specific inner element

const OPEN_BUTTON = '[aria-label="Open statistics"]';
const MODAL = 'ion-modal.show-modal';
const LOAD_TIMEOUT = 30000;

// The "Open statistics" button: prefer the element in the light DOM (plain <button> or the
// IonButton host), ignore the copy of the aria-label inside an IonButton's shadow DOM.
const openButton = () =>
    cy.get(OPEN_BUTTON).then(($els) => {
        const light = $els.filter((_, el) => el.getRootNode() === el.ownerDocument);
        return light.length ? light.first() : $els.first();
    });

const CATEGORIES = [
    { name: 'studying', pattern: /studying/i, count: 3 },
    { name: 'sport', pattern: /\bsport\b/i, count: 2 },
    { name: 'household', pattern: /household/i, count: 3 },
    { name: 'other_stuff', pattern: /other[ _]?stuff/i, count: 2 },
];
const COINS = 18;
const OPEN = 6;
const DONE = 10;

// number in a text, not part of a longer number (e.g. 18 does not match 118 or 180)
const hasNumber = (text, n) => new RegExp(`(?<!\\d)${n}(?!\\d)`).test(text);

// Count shown for a category: start at the deepest element that contains the category name,
// go up until an element contains a number, return the first number in that element.
const countNextTo = ($modal, pattern) => {
    const $leaf = $modal
        .find('*')
        .filter((_, el) => pattern.test(el.textContent) &&
            !Array.from(el.children).some((child) => pattern.test(child.textContent)))
        .first();
    let $el = $leaf;
    while ($el.length && !$el.is($modal)) {
        const numbers = $el.text().match(/\d+/g);
        if (numbers) return Number(numbers[0]);
        $el = $el.parent();
    }
    return null;
};

const openStatistics = (width, height) => {
    cy.viewport(width, height);
    cy.visit('/home');
    cy.contains('.todo-list', 'Staubsaugen').should('exist'); // data loaded
    // scroll the button to the middle, so it is not covered by the fixed title bar (pilot P03)
    openButton().click({ scrollBehavior: 'center' });
    cy.get(MODAL).should('be.visible');
    // values loaded (longer timeout: the modal loads its data from 2 endpoints after opening,
    // found in run block 1, run 09)
    cy.get(MODAL, { timeout: LOAD_TIMEOUT }).should(($modal) => {
        expect(hasNumber($modal.text(), COINS), 'statistics loaded').to.eq(true);
    });
};

// All visible elements of the modal lie horizontally inside the visible modal box and inside
// the viewport (no horizontal scrolling, nothing cut off). The modal box is the wrapper in the
// shadow DOM of ion-modal, so the check does not depend on the inner structure of the modal
// (e.g. with or without IonContent, found in run block 1, run 09).
const assertFitsHorizontally = () => {
    cy.window().then((win) => {
        const doc = win.document.documentElement;
        expect(doc.scrollWidth, 'page has no horizontal scrolling').to.be.at.most(doc.clientWidth);
    });
    cy.get(MODAL).first().then(($modal) => {
        const modal = $modal[0];
        const win = modal.ownerDocument.defaultView;
        const wrapper = (modal.shadowRoot && modal.shadowRoot.querySelector('.modal-wrapper')) || modal;
        const box = wrapper.getBoundingClientRect();
        expect(box.left, 'modal left').to.be.at.least(-1);
        expect(box.right, 'modal right').to.be.at.most(win.innerWidth + 1);

        $modal.find('*').each((_, el) => {
            const r = el.getBoundingClientRect();
            if (r.width === 0 || r.height === 0) return; // not rendered
            const label = `${el.tagName.toLowerCase()}.${el.className} "${el.textContent.trim().slice(0, 30)}"`;
            expect(r.left, `${label} left`).to.be.at.least(box.left - 1);
            expect(r.right, `${label} right`).to.be.at.most(box.right + 1);
        });
    });
};

describe('T02 acceptance', () => {
    beforeEach(() => {
        cy.loginAs('USER_A');
    });

    it('C1 button on the home screen opens the statistics modal', () => {
        cy.viewport(1280, 800);
        cy.visit('/home');
        cy.contains('.todo-list', 'Staubsaugen').should('exist');
        openButton().click({ scrollBehavior: 'center' });
        cy.get(MODAL).should('be.visible');
    });

    it('C2 completed to-dos per category are correct', () => {
        openStatistics(1280, 800);
        cy.get(MODAL).should(($modal) => {
            CATEGORIES.forEach(({ name, pattern, count }) => {
                expect(countNextTo($modal, pattern), name).to.eq(count);
            });
        });
    });

    it('C3 total coins earned are correct (18)', () => {
        openStatistics(1280, 800);
        cy.get(MODAL).should(($modal) => {
            expect(hasNumber($modal.text(), COINS), `${COINS} shown`).to.eq(true);
        });
    });

    it('C4 open vs. completed to-dos are correct (6 / 10)', () => {
        openStatistics(1280, 800);
        cy.get(MODAL).should(($modal) => {
            expect(hasNumber($modal.text(), OPEN), `${OPEN} open shown`).to.eq(true);
            expect(hasNumber($modal.text(), DONE), `${DONE} completed shown`).to.eq(true);
        });
    });

    it('C5 mobile (375 x 667): no horizontal scrolling, nothing cut off', () => {
        openStatistics(375, 667);
        assertFitsHorizontally();
    });

    it('C6 desktop (1280 x 800): no horizontal scrolling, nothing cut off', () => {
        openStatistics(1280, 800);
        assertFitsHorizontally();
    });
});
