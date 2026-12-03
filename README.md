# CodeMaxxer

CodeMaxxer turns a programming goal into an interactive study roadmap with topic lessons, quizzes, and progress you can track as you practice.

**RaptorHacks winner · UI/UX and Generative AI tracks**

[Demo](#demo) · [Application tour](#application-tour) · [Architecture](#architecture) · [Run locally](#run-locally)

## Demo

### Homepage

[![The CodeMaxxer homepage scrolls from the headline to the feature list](docs/media/front_page.gif)](docs/media/front_page.gif)

### Create a skill tree and open a lesson

[![A Python study plan generates an interactive skill tree, then opens a lesson on inheritance](docs/media/creating_skill_tree.gif)](docs/media/creating_skill_tree.gif)

### Start a quiz from the skill tree

[![Selecting the Inheritance Basics node and starting its quiz opens the first question](docs/media/creating_quiz.gif)](docs/media/creating_quiz.gif)

## Application tour

### Build and explore a roadmap

Choose a topic, your experience level, a goal, and a pace. CodeMaxxer saves the generated plan and opens a D3 skill tree. You can revisit saved plans, choose the active one, and drag or zoom the graph to explore individual topics.

| Plan builder | Interactive skill tree |
| :---: | :---: |
| [![Plan builder with a Python topic, beginner skill level, and a steady pace](docs/media/plan.png)](docs/media/plan.png) | [![Python skill tree with clickable topic nodes and XP counters](docs/media/skill-tree.png)](docs/media/skill-tree.png) |

### Learn, take a quiz, and earn XP

Open **Learn** on an individual topic for an explanation and examples. Start a quiz from the same node or generate one from a language and topic in **Quizzes**. Standalone quizzes offer hints, explanations, a timer, and hard mode. Coding questions check program output through Piston. A submitted quiz records XP and feeds the dashboard. Node quizzes can also unlock new topics when the node reaches its XP threshold.

[![A submitted node quiz showing its score, XP earned, and total node XP](docs/media/quiz-results.png)](docs/media/quiz-results.png)

<details>
<summary>Lesson and quiz screens</summary>

[![Generated Python lesson displayed over the skill tree](docs/media/lesson.png)](docs/media/lesson.png)

[![Node-linked quiz with a question, answer choices, and progress tracker](docs/media/quiz.png)](docs/media/quiz.png)

</details>

### Practice typing

The typing trainer shows live words per minute and errors per minute. You can review a performance chart and replay the keystrokes from a completed run.

<details>
<summary>Typing trainer screenshot</summary>

[![Typing trainer with highlighted keystrokes and live speed metrics](docs/media/typing.png)](docs/media/typing.png)

</details>

## Architecture

```mermaid
flowchart LR
    Browser["React · Vite · D3"] <-->|"Sign-in and sessions"| Auth["Supabase Auth"]
    Browser -->|"Bearer token and requests"| API["FastAPI"]
    API -->|"JWT signature verification"| Auth
    API <-->|"Plans, lessons, quizzes, XP"| DB["Supabase Postgres"]
    API -->|"Generate study content"| Groq["Groq"]
    API -->|"Execute quiz answers"| Piston["Piston"]
```

- **Stable topic IDs** tie a roadmap node to its lesson, quiz, and XP. The API validates generated output before it stores a roadmap or quiz.
- **Cached lessons** are keyed by learner, tree, node, and lesson version. Learners can reopen a lesson or explicitly regenerate it.
- **Server-side grading** keeps the answer key in storage. FastAPI checks choices against that key and compares coding answers against expected stdout using Piston.

## Run locally

Use **Node.js 24**, **Python 3.14**, a **Groq API key**, and a **Supabase project**. Piston credentials enable coding-answer checks. The [local setup guide](docs/local-development.md) covers Docker-based Supabase, a hosted Supabase option for machines without Docker, and all environment variables.

Once configured, open two PowerShell terminals from the repository root.

**Backend**

```powershell
cd backend
py -3.14 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn src.main:app --host 127.0.0.1 --port 8000 --reload
```

**Frontend**

```powershell
cd frontend/CodeMaxxer
npm.cmd ci
npm.cmd run dev -- --host 127.0.0.1 --port 5173 --strictPort
```

Open [CodeMaxxer](http://127.0.0.1:5173) and sign in. Check [API health](http://127.0.0.1:8000/) and try **Plan → Skill Tree → Learn → Start Quiz**.

## Checks

| Working directory | Command |
| --- | --- |
| `backend/` | `.\.venv\Scripts\python.exe -m pytest -q` |
| `frontend/CodeMaxxer/` | `npm.cmd run lint` and `npm.cmd run build` |

The router tests use test credentials and replace provider calls. The standalone **Coding** page is a placeholder. See the [roadmap](docs/README.md) for open work and the [backend notes](backend/README.md) for API routes.
