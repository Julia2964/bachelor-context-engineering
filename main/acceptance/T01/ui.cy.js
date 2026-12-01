// T01 FE-S: Highlight overdue to-dos (criteria 1–4, UI)
// User A: 7 open to-dos (seed-data/seed.sql + T01/setup.sql)
//
// overdue:     "Bibliotheksbuch zurückgeben" (-3 d), "Wäsche waschen" (-1 d)
// not overdue: "Pflanzen gießen" (today 00:00, setup.sql), "Friseurtermin ausmachen" (+1 d),
//              "Data Mining lernen" (+2 d), "Joggen gehen" (+3 d), "Staubsaugen" (+5 d)
//
// Assumptions (see notes.md):
// - the list keeps the class "todo-list" and each to-do is rendered in an ion-item (as in baseline)
// - "marked" = the class "overdue" is set on the ion-item of the to-do or on an element inside it
// - the browser runs in time zone Europe/Berlin (same as setup.sql)

const ORDER = [
    'Bibliotheksbuch zurückgeben',
    'Wäsche waschen',
    'Pflanzen gießen',
    'Friseurtermin ausmachen',
    'Data Mining lernen',
    'Joggen gehen',
    'Staubsaugen',
];
const OVERDUE = ORDER.slice(0, 2);
const NOT_OVERDUE = ORDER.slice(2);
const LABEL = /Overdue/g;

// ion-item of the to-do with the given title
const item = (title) => cy.contains('.todo-list ion-item', title);

const hasOverdueClass = ($item) =>
    $item.hasClass('overdue') || $item.find('.overdue').length > 0;

const countLabels = (text) => (text.match(LABEL) || []).length;

describe('T01 acceptance', () => {
    beforeEach(() => {
        cy.viewport(1280, 800);
        cy.loginAs('USER_A');
        cy.visit('/home');
        cy.contains('.todo-list', 'Staubsaugen').should('be.visible'); // data loaded
    });

    it('C1 list is sorted ascending by due date', () => {
        cy.get('.todo-list').invoke('text').then((text) => {
            const positions = ORDER.map((title) => text.indexOf(title));
            expect(positions, 'all 7 to-dos are shown').not.to.include(-1);
            expect(positions, 'order of the to-dos').to.deep.eq([...positions].sort((a, b) => a - b));
        });
    });

    it('C2 overdue to-dos are marked (class "overdue")', () => {
        OVERDUE.forEach((title) => {
            item(title).should(($item) => {
                expect(hasOverdueClass($item), `${title} marked`).to.eq(true);
            });
        });
    });

    it('C3 non-overdue to-dos are not marked (incl. to-do due today)', () => {
        NOT_OVERDUE.forEach((title) => {
            item(title).should(($item) => {
                expect(hasOverdueClass($item), `${title} marked`).to.eq(false);
                expect(countLabels($item.text()), `${title} label`).to.eq(0);
            });
        });
    });

    it('C4 label "Overdue" is shown exactly on the 2 overdue to-dos', () => {
        cy.get('.todo-list').invoke('text').then((text) => {
            expect(countLabels(text), 'number of "Overdue" labels').to.eq(OVERDUE.length);
        });
        OVERDUE.forEach((title) => {
            item(title).should(($item) => {
                expect(countLabels($item.text()), `${title} label`).to.eq(1);
            });
        });
    });
});
