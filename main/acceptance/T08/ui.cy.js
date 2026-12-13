// T08 CO-C: Edit and delete to-dos (criteria 6–9, UI)
// User A. http.sh runs first and changes "Friseurtermin ausmachen" -> "Friseurtermin T08"
// and deletes "Bibliotheksbuch zurückgeben". This spec uses other to-dos:
//   C6 edits "Joggen gehen" -> "Joggen im Park", C7 deletes "Staubsaugen",
//   C8 opens and closes the edit modal of "Data Mining lernen".
//
// Assumptions (see notes.md):
// - buttons have aria-label "Edit to-do" / "Delete to-do" (task.md). A button belongs to the to-do whose
//   title is the first one found when going up from the button in the DOM (one row of the list)
// - plain <button> or IonButton: Ionic copies the aria-label of an IonButton to the native button in its
//   shadow DOM, only the element in the light DOM is used (lesson from T02)
// - the edit modal is the presented ion-modal; its first input holds the title (form of AddTodoModal)
// - the save button of the modal is found by its text (save / update / speichern / add / ok …)

const MODAL = 'ion-modal.show-modal';
const EDIT = '[aria-label="Edit to-do"]';
const DELETE = '[aria-label="Delete to-do"]';
const TITLES = [
    'Friseurtermin T08', 'Wäsche waschen', 'Data Mining lernen',
    'Joggen gehen', 'Joggen im Park', 'Staubsaugen', 'T08 new to-do',
];
const SAVE_TEXT = /save|update|speichern|übernehmen|apply|confirm|submit|add|ok|done/i;
const CLOSE_TEXT = /❌|×|✕|✖|close|cancel|abbrechen|schlie/i;

const lightOnly = ($els) => $els.filter((_, el) => el.getRootNode() === el.ownerDocument);

// Button (EDIT / DELETE) that belongs to the to-do with the given title
const actionFor = (title, selector) =>
    cy.get(selector).then(($els) => {
        const match = lightOnly($els).filter((_, el) => {
            for (let node = el.parentElement; node; node = node.parentElement) {
                const found = TITLES.filter((t) => (node.textContent || '').includes(t));
                if (found.length) return found.length === 1 && found[0] === title;
            }
            return false;
        });
        expect(match.length, `${selector} for "${title}"`).to.eq(1);
        return cy.wrap(match.first());
    });

const clickSave = () =>
    cy.get(MODAL).then(($m) => {
        const buttons = lightOnly($m.find('button, ion-button'))
            // not the buttons of overlays inside the modal (e.g. the hidden "Missing Input" alert with "OK")
            .filter((_, el) => !el.closest('ion-alert, ion-toast, ion-popover, ion-action-sheet'))
            .filter(':visible')
            .filter((_, el) => {
                const text = `${el.textContent} ${el.getAttribute('aria-label') || ''}`;
                return SAVE_TEXT.test(text) && !CLOSE_TEXT.test(text);
            });
        expect(buttons.length, 'save button in the modal').to.be.greaterThan(0);
        cy.wrap(buttons.last()).click({ scrollBehavior: 'center' });
    });

// Closing is not scored: the modal is dismissed programmatically
const dismissModal = () => {
    cy.get(MODAL).then(($m) => $m[0].dismiss());
    cy.get(MODAL).should('not.exist');
};

const authHeader = () =>
    cy.window().then((win) => ({ Authorization: `Bearer ${win.localStorage.getItem('token')}` }));

describe('T08 acceptance', () => {
    beforeEach(() => {
        cy.viewport(1280, 800);
        cy.loginAs('USER_A');
        cy.visit('/home');
        cy.contains('.todo-list', 'Data Mining lernen').should('exist'); // data loaded
    });

    it('C6 edit: modal is pre-filled and the change is visible without reload', () => {
        cy.markWindow();
        actionFor('Joggen gehen', EDIT).click({ scrollBehavior: 'center' });
        cy.get(MODAL).should('be.visible');
        cy.get(MODAL).find('input').first()
            .should('have.value', 'Joggen gehen')
            .clear().type('Joggen im Park').blur();
        clickSave();
        cy.contains('.todo-list', 'Joggen im Park').should('exist');
        cy.get('.todo-list').should('not.contain', 'Joggen gehen');
        cy.assertNoReload();
    });

    it('C7 delete: the to-do disappears without reload', () => {
        cy.markWindow();
        actionFor('Staubsaugen', DELETE).click({ scrollBehavior: 'center' });
        cy.get('.todo-list').should('not.contain', 'Staubsaugen');
        cy.assertNoReload();
    });

    it('C8 clicking edit or delete does not mark a to-do as done', () => {
        actionFor('Data Mining lernen', EDIT).click({ scrollBehavior: 'center' });
        cy.get(MODAL).should('be.visible');
        dismissModal();
        cy.contains('.todo-list', 'Data Mining lernen').should('exist');
        // no to-do was marked as done in C6–C8: coins unchanged, still 10 done to-dos
        // (GET /todos/done returns the done to-dos of all users, known baseline bug)
        cy.get('.coin-amount').should('have.text', '200');
        authHeader().then((headers) => {
            cy.request({ url: '/api/todos/done', headers }).then((res) => {
                const titles = res.body.map((t) => t.title);
                expect(res.body.length, 'number of done to-dos').to.eq(10);
                expect(titles, 'edited to-do not done').not.to.include('Joggen im Park');
                expect(titles, 'to-do of C8 not done').not.to.include('Data Mining lernen');
            });
        });
    });

    it('C9 creating a to-do still works (empty form, POST /api/todos)', () => {
        cy.contains('button, ion-button', 'New To-Do').click({ scrollBehavior: 'center' });
        cy.get(MODAL).should('be.visible').find('input').first().should('have.value', '');
        dismissModal();
        authHeader().then((headers) => {
            cy.request({
                method: 'POST', url: '/api/todos', headers,
                body: { title: 'T08 new to-do', dueDate: '2030-02-01T12:00:00', category: 'sport', workload: 1, isDone: false },
            }).its('status').should('eq', 200);
        });
        cy.reload();
        cy.contains('.todo-list', 'T08 new to-do').should('exist');
    });
});
