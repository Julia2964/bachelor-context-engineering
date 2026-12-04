
# aider chat started at 2026-12-04 21:41:37

> Can't initialize prompt toolkit: Found xterm-256color, while expecting a Windows console. Maybe try to run this program using "winpty" or run it in cmd.exe instead. Or otherwise, in case of Cygwin, use the Python executable that is compiled for Cygwin.  
> C:\Users\julia\.local\bin\aider --config ../config/.aider.conf.yml --env-file ../.env --model openai/glm-5.3-flash --weak-model openai/glm-5.3-flash --file to-dotchi-frontend/src/components/TodoList.tsx --file to-dotchi-frontend/src/components/stylesheets/TodoList.css --read to-dotchi-frontend/src/models/types.ts --read ../shared-context/project-structure.md --message-file ../main/tasks/T01-frontend-simple/task.md --chat-history-file C:/Users/julia/@JULIA/HdM/Bachelorarbeit/Repos/bachelor-abgabe-repo/main/results/raw/01_T01_K2_glm-5.3-flash_r1/chat.md --input-history-file C:/Users/julia/@JULIA/HdM/Bachelorarbeit/Repos/bachelor-abgabe-repo/main/results/raw/01_T01_K2_glm-5.3-flash_r1/input-history.txt --llm-history-file C:/Users/julia/@JULIA/HdM/Bachelorarbeit/Repos/bachelor-abgabe-repo/main/results/raw/01_T01_K2_glm-5.3-flash_r1/llm-history.txt --analytics-log C:/Users/julia/@JULIA/HdM/Bachelorarbeit/Repos/bachelor-abgabe-repo/main/results/raw/01_T01_K2_glm-5.3-flash_r1/analytics.jsonl  
> Aider v0.86.2  
> Model: openai/glm-5.3-flash with diff edit format  
> Git repo: ..\.git\modules\to-dotchi-bachelor with 147 files  
> Repo-map: disabled  
> Added to-dotchi-frontend\src\components\TodoList.tsx to the chat.  
> Added to-dotchi-frontend\src\components\stylesheets\TodoList.css to the chat.  
> Added ..\shared-context\project-structure.md to the chat (read-only).  
> Added to-dotchi-frontend\src\models\types.ts to the chat (read-only).  

#### # T01 FE-S: Highlight overdue To-Dos  
####   
#### ### Goal  
####   
#### Users should immediately see which to-dos are overdue and which are due next.  
####   
#### ### Current situation  
####   
#### The to-do list is not sorted by due date, and overdue to-dos look the same as all other to-dos.  
####   
#### ### Requirements  
####   
#### 1. The to-do list is sorted by due date in ascending order (earliest first).  
#### 2. A to-do is overdue if its due date is before today. To-dos due today are not overdue.  
#### 3. Overdue to-dos are visually highlighted in red and have the CSS class 'overdue'.  
#### 4. Overdue to-dos show the label “Overdue”.  
#### 5. All other to-dos are displayed as before.  
####   
#### ### Constraints  
####   
#### - Only change what is necessary for this task. No unrelated refactoring.  
#### - Do not add new dependencies unless the task explicitly allows it.  
#### - Existing API paths and request/response formats stay unchanged unless the task requires otherwise.  
#### - Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.  
#### - Do not make any changes to the backend.  
####   
#### ### Done when  
####   
#### - `npm run build` runs without errors and `npm run lint` reports no errors.  
#### - The list is sorted by due date and only to-dos with a due date before today are marked as overdue.  

To implement this I will change `TodoList.tsx` and `TodoList.css`:

1. Add helpers to parse the due date as a local date and check whether a to-do is overdue (due date before today).
2. Sort a copy of the todos by due date ascending (to-dos without a due date go last).
3. Add the `overdue` CSS class to overdue items and render an "Overdue" label next to the due date.
4. Add CSS to highlight overdue items in red.

Here are the *SEARCH/REPLACE* blocks:

to-dotchi-frontend\src\components\TodoList.tsx
<source>tsx
<<<<<<< SEARCH
import { Todo } from '../models/types';

interface TodoListProps {
=======
import { Todo } from '../models/types';

/**
 * Parses a due date string ("YYYY-MM-DD" or ISO date-time) into a local Date.
 */
const parseDueDate = (dueDate: string): Date => {
    const [year, month, day] = dueDate.substring(0, 10).split('-').map(Number);
    return new Date(year, month - 1, day);
};

/**
 * A to-do is overdue if its due date is before today (due today is not overdue).
 */
const isOverdue = (dueDate?: string): boolean => {
    if (!dueDate) {
        return false;
    }
    const today = new Date();
    const startOfToday = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    return parseDueDate(dueDate) < startOfToday;
};

interface TodoListProps {
>>>>>>> REPLACE
</source>

to-dotchi-frontend\src\components\TodoList.tsx
<source>tsx
<<<<<<< SEARCH
const TodoList: React.FC<TodoListProps> = ({ todos, handleDone, onAddClick}) => {
    return (
=======
const TodoList: React.FC<TodoListProps> = ({ todos, handleDone, onAddClick}) => {
    const sortedTodos = [...todos].sort((a, b) => {
        if (!a.dueDate) {
            return 1;
        }
        if (!b.dueDate) {
            return -1;
        }
        return parseDueDate(a.dueDate).getTime() - parseDueDate(b.dueDate).getTime();
    });

    return (
>>>>>>> REPLACE
</source>

to-dotchi-frontend\src\components\TodoList.tsx
<source>tsx
<<<<<<< SEARCH
            {todos.map((todo) => (
                <IonItem key={todo.id}>
=======
            {sortedTodos.map((todo) => (
                <IonItem key={todo.id} className={isOverdue(todo.dueDate) ? 'overdue' : undefined}>
>>>>>>> REPLACE
</source>

to-dotchi-frontend\src\components\TodoList.tsx
<source>tsx
<<<<<<< SEARCH
                            {todo.dueDate && (
                                <small>
                                    Due: {new Date(todo.dueDate).toLocaleDateString()}
                                </small>
                            )}<br/>
=======
                            {todo.dueDate && (
                                <small>
                                    Due: {new Date(todo.dueDate).toLocaleDateString()}
                                    {isOverdue(todo.dueDate) && (
                                        <span className="overdue-label">Overdue</span>
                                    )}
                                </small>
                            )}<br/>
>>>>>>> REPLACE
</source>

to-dotchi-frontend\src\components\stylesheets\TodoList.css
<source>css
<<<<<<< SEARCH
/* TO-DO LIST END*/
=======
/* Overdue To-Dos */
.todo-list ion-item.overdue {
    border-color: #d32f2f;
    background-color: #ffebee;
}

.overdue-label {
    margin-left: 8px;
    padding: 2px 6px;
    border-radius: 6px;
    background-color: #d32f2f;
    color: white;
    font-weight: bold;
}

/* TO-DO LIST END*/
>>>>>>> REPLACE
</source>

Assumptions made:
- To-dos without a due date are sorted last and are never marked as overdue.
- Due dates are interpreted as local calendar dates (only the date part of the string is used), so a to-do due today is not overdue regardless of time or timezone.

> Tokens: 6.7k sent, 896 received.  
> Applied edit to to-dotchi-frontend\src\components\stylesheets\TodoList.css  
> Applied edit to to-dotchi-frontend\src\components\TodoList.tsx  
> Commit 0c34bb7 feat: highlight overdue to-dos and sort list by due date  
