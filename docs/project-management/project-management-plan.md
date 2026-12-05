# Masrouf — Project Management Plan

| | |
|---|---|
| **Project** | Masrouf (مصروف), a budgeting app for Tunisia |
| **Course** | Project Management, MUST University |
| **Team** | Yassine (project manager), Salma, Rafet, Nour |
| **Document version** | 1.0 (baseline) |
| **Status date** | 5 December 2026 |
| **Repository** | `Yasine8710/masrouf` (GitHub) |

> This plan applies the course method (chapters 1–7, 9 and 10) to our own project. Each section names the chapter it comes from, so the plan can be read next to the slides. Roles are a starting point, not a final decision: section 9.3 lists what each member **can** take over if the split changes.

---

## Contents

1. [Project overview](#1-project-overview)
2. [Pre-initiation: business case](#2-pre-initiation-business-case) (Ch. 3)
3. [Initiation: project charter, stakeholders, kick-off](#3-initiation-project-charter-stakeholders-kick-off) (Ch. 1, 3, 4)
4. [Life cycle, methodology and process groups](#4-life-cycle-methodology-and-process-groups) (Ch. 2, 3)
5. [Scope management](#5-scope-management) (Ch. 5)
6. [Schedule management](#6-schedule-management) (Ch. 6)
7. [Cost management](#7-cost-management) (Ch. 7)
8. [Quality management](#8-quality-management) (Ch. 1)
9. [Resource management: team, roles, RACI](#9-resource-management-team-roles-raci) (Ch. 9)
10. [Communication management](#10-communication-management) (Ch. 1, 4)
11. [Risk management](#11-risk-management) (Ch. 1, 10)
12. [Procurement management](#12-procurement-management) (Ch. 1)
13. [Executing, monitoring and controlling](#13-executing-monitoring-and-controlling) (Ch. 1, 3, 4, 7)
14. [Closing](#14-closing) (Ch. 1, 3, 4)
15. [The same project run with Scrum](#15-the-same-project-run-with-scrum) (Ch. 2, 3)
16. [Templates](#16-templates)
17. [Course mapping](#17-course-mapping)

---

## 1. Project overview

**What we build.** Masrouf is a mobile app (Android and iOS, built with Flutter) that helps students and young adults in Tunisia manage their money. Users log what they spend in seconds (by hand, from a bank SMS, from a receipt photo or by voice in Darija, Arabic or French), and the app answers one question every day: *how much can I safely spend today?*

**Why from scratch.** Our team already had a project with the same idea, and its result did not meet our standard. Rather than repair it, we restarted on 4 December 2026 with a new codebase, a new backlog and, with this document, a real project plan.

**Where we are on the status date (5 December 2026).**

| Indicator | Value |
|---|---|
| Backlog items (GitHub issues) | 32 created, 29 completed, 3 closed as "not planned" (need paid accounts or real data) |
| Pull requests merged | 35 |
| Automated tests | 108 app tests, 114 database checks, 12 server-function tests, all passing |
| App state | Runs on the Android emulator; first full UI redesign merged |
| Still to do | Final UI/UX design, full test campaign, release build, report, presentation, videos |

---

## 2. Pre-initiation: business case

*Course reference: Chapter 3, "Pre-initiation tasks" and "Business case important components".*

### 2.1 Pre-initiation tasks

| Task (Ch. 3) | Decision for Masrouf |
|---|---|
| Determine scope, time and cost constraints | Scope: one mobile app plus its backend. Time: finish before the course defense (planned for 28 January 2027, see 6.5). Cost: zero cash budget; free tiers only, labour is student time. |
| Identify the project sponsor | The course professor (evaluates and accepts the deliverables). |
| Select the project manager | Yassine. |
| Develop a business case | This section. |
| Review process and expectations with the PM | Done at the kick-off meeting (3.4). |
| Divide into smaller projects? | Yes, four sub-projects: the app, the UI/UX design, the test and report, the presentation and videos. |

### 2.2 Business case

**Background.** In Tunisia many people are paid in cash or through wallets (D17, Flouci), receive bank notifications by SMS and mix Darija, Arabic and French. Mainstream budgeting apps assume card payments and bank feeds, and they do not handle dinars with millimes (3 decimals).

**Business objective.** Help a student or young adult log most of their spending and end the month without running out of money.

**Problem / opportunity statement.** People stop budgeting because logging is slow and the numbers mean little day to day. An app that makes logging take seconds and turns it into one daily figure ("safe to spend today") solves the real problem.

**Critical assumptions and constraints.**

- The team works part time (about 8–12 hours a week each) around other courses and exams.
- No cash budget: only free tiers (GitHub, Supabase) and the members' own computers and phones.
- iOS publication needs a paid Apple account ($99/year), which we do not plan to buy; iOS stays "builds and compiles".
- AI features (chat, voice) depend on an external API with usage cost; they must stay optional.

**Analysis of options and recommendation.**

| Option | For | Against | Decision |
|---|---|---|---|
| 1. Repair the previous project | Some work reused | Weak base, unclear scope, every fix costs more than it saves | Rejected |
| 2. Rebuild from scratch with a plan | Clean base, clear scope, modern stack, testable | Restart effort | **Chosen** |
| 3. Use an existing app and only write the report | Least effort | Nothing of our own to show; does not fit Tunisian needs | Rejected |

**Preliminary requirements.** See the requirements list in 5.2 (logging, daily safe-to-spend, budgets, recurring bills, three languages with right-to-left Arabic, works offline).

**Budget estimate.** About 300 person-hours of work and less than 100 USD of optional services (detailed in section 7).

**Schedule estimate.** 4 December 2026 to 29 January 2027 (about 8 weeks, detailed in section 6).

**Potential risks.** Team availability during exams, dependence on one main developer, scope creep from attractive extra features, cost of AI services, and the GitHub Actions account lock (detailed in section 11).

---

## 3. Initiation: project charter, stakeholders, kick-off

*Course reference: Chapter 4, "Initiating projects: the project charter"; Chapter 1, "Stakeholders" and "Stakeholder engagement process".*

### 3.1 Project charter

| Charter item (Ch. 4) | Content |
|---|---|
| **Project title** | Masrouf: budgeting app for Tunisia |
| **Purpose and justification** | Give Tunisian students and young adults a fast way to log spending and a clear daily spending limit; restart a weak earlier project properly (see 2.2). |
| **Objectives (measurable)** | 1. A working Android app with all "must" requirements (5.2) by 21 January 2027. 2. 100 % of automated tests passing at release. 3. A usability test with at least 5 users, each able to log an expense in under 15 seconds. 4. Report, presentation and demo video delivered by 28 January 2027. |
| **High-level requirements** | Log income and spending (by hand, SMS, receipt, voice); "safe to spend today"; monthly budgets per category; recurring bills with reminders; cash envelopes; French, Arabic (right to left) and English; works offline and syncs later. |
| **Deliverables** | D1 the app (source on GitHub, Android build); D2 the UI/UX design (design system and prototype); D3 the test plan and test report; D4 the project report; D5 the presentation and demo video(s); D6 this project management plan. |
| **Stakeholders and roles** | See 3.2. |
| **Budget summary** | No cash budget. About 300 person-hours; optional services under 100 USD (section 7). |
| **Schedule summary** | Start 4 Dec 2026; UI design done 24 Dec; release build 21 Jan 2027; defense 28 Jan 2027; closure 29 Jan 2027 (section 6). |
| **Main risks and assumptions** | See 2.2 and section 11. |
| **Project manager and authority** | Yassine. Assigns work, keeps the plan and the backlog, approves changes that stay inside the baseline, and calls the team to decide on changes that do not (13.4). |
| **Sponsor** | The course professor. |
| **Approval** | Signed by all four team members at the kick-off meeting. |

### 3.2 Stakeholder register

*Ch. 1 lists typical stakeholders: sponsor, customer, end user, suppliers, maintenance team, community. Ours:*

| Stakeholder | Role | Interest | Influence | What they need from us |
|---|---|---|---|---|
| Course professor | Sponsor, evaluator | High | High | A clear plan, regular progress, deliverables on time |
| Yassine | Project manager, development lead | High | High | Accurate status, early warning of problems |
| Salma | UI/UX designer, backend developer | High | High | Clear design brief, user feedback, time to iterate |
| Rafet | Presentation and videos | High | Medium | A stable app build and screenshots in time |
| Nour | Tester, report writer | High | Medium | A test build, the requirements, the plan |
| Target users (students, young adults) | End users | Medium | Medium | An app that is fast, clear and in their language |
| Test users (classmates, friends, family) | Usability testers | Medium | Low | A short, clear test session |
| Classmates (other groups) | Peers at the defense | Low | Low | A clear presentation |
| Service providers (GitHub, Supabase, AI API, Google) | Suppliers | Low | Medium | Usage within their terms and free limits |

**Power / interest grid.**

```mermaid
quadrantChart
    title Stakeholders by power and interest
    x-axis Low interest --> High interest
    y-axis Low power --> High power
    quadrant-1 Manage closely
    quadrant-2 Keep satisfied
    quadrant-3 Monitor
    quadrant-4 Keep informed
    Professor: [0.85, 0.92]
    Yassine PM: [0.95, 0.80]
    Salma: [0.88, 0.70]
    Rafet: [0.80, 0.55]
    Nour: [0.82, 0.58]
    Service providers: [0.20, 0.62]
    Target users: [0.60, 0.40]
    Test users: [0.55, 0.22]
    Classmates: [0.25, 0.15]
```

### 3.3 Stakeholder engagement plan

*Ch. 1, engagement process: identify → assess needs → define actions → communication channels → gather feedback → monitor and review.*

| Stakeholder | Action | Channel | Frequency | Owner |
|---|---|---|---|---|
| Professor | Show the plan, report progress, ask for feedback on the plan before execution | Class sessions, e-mail | At milestones (M1–M6) | Yassine |
| Team | Weekly meeting, task board | Team chat, GitHub | Weekly + daily chat | Yassine |
| Target users | Short survey on money habits, usability test of the prototype | Online form, in person | Once in design, once in testing | Salma (survey), Nour (test) |
| Test users | Invite, run the session, thank and share the result | In person | Testing phase | Nour |
| Service providers | Watch usage against free limits | Provider dashboards | Weekly | Yassine |

### 3.4 Kick-off meeting

**When:** Monday 7 December 2026, 1 hour, whole team.
**Agenda:**

1. Why we restart and what success looks like (business case, objectives).
2. Walk through the charter and sign it.
3. Roles, backups and the task pool (section 9).
4. How we work: GitHub issues and pull requests, weekly meeting, team chat, change requests (sections 10 and 13).
5. Top risks and their owners (section 11).
6. Next two weeks: who starts what.

**Outputs:** signed charter, confirmed roles, first sprint tasks assigned.

---

## 4. Life cycle, methodology and process groups

*Course reference: Chapter 2, "Project and product life cycles" (predictive, adaptive, hybrid); Chapter 3, "Process groups" and "Developing an IT project management methodology".*

### 4.1 Chosen approach: hybrid

The course shows that predictive and adaptive approaches are not mutually exclusive, and that many organisations use a predictive frame to coordinate adaptive work. Masrouf follows that **hybrid** model:

- **Predictive frame** for the course deliverables: fixed phases, milestones and a baseline schedule (the report, presentation and defense dates do not move).
- **Adaptive work (Scrum-style)** inside the development and design phases: a prioritised product backlog (GitHub issues), one-week sprints, a working build at the end of each sprint and frequent user feedback, because the app's requirements change as we learn from users.

### 4.2 Phases and milestones

| Phase | Content | Milestone | Date |
|---|---|---|---|
| 1. Initiation | Business case, charter, kick-off | **M1** Charter signed | 7 Dec 2026 |
| 2. Planning | Requirements, backlog, this plan, team charter | **M2** Plan baselined | 11 Dec 2026 |
| 3. Execution: product | Sprints 1–2 (done), UI/UX design, UI integration, testing, fixes, release | **M3** UI design approved | 24 Dec 2026 |
| | | **M4** Release build ready | 21 Jan 2027 |
| 4. Execution: communication | Report, slides, demo video | **M5** Report and video ready | 26 Jan 2027 |
| 5. Closing | Defense, lessons learned, archive | **M6** Defense done, project closed | 28–29 Jan 2027 |

### 4.3 Process groups applied to Masrouf

*Ch. 3: initiating, planning, executing, monitoring and controlling, closing. They overlap; executing takes the most effort, then planning.*

| Process group | What we do | Main outputs |
|---|---|---|
| Initiating | Business case, sponsor and PM identified, charter, stakeholder register, kick-off | Charter, stakeholder register |
| Planning | Requirements, scope statement, WBS, schedule, cost estimate, RACI, risk register, communication and quality plans | This plan (baselines for scope, schedule and cost) |
| Executing | Build features, design the UI, test, write the report, prepare slides and videos | Working app, design, test report, report, slides, videos |
| Monitoring and controlling | Weekly status against the baseline, earned value, risk review, change control, test results | Status reports, updated risk register, approved changes |
| Closing | Formal acceptance at the defense, lessons learned, archive | Acceptance, lessons learned, archived repository |

---

## 5. Scope management

*Course reference: Chapter 5 (plan scope, collect requirements, scope statement, WBS, validate scope, control scope, agile scope).*

### 5.1 Scope management plan

- **Requirements are collected** through: our own experience as the target users, a short survey of 15–20 students on how they track money (Salma), and interviews during the usability test (Nour).
- **Requirements live** as GitHub issues, each with acceptance criteria. Each issue links to its pull request and tests (traceability, 5.3).
- **The WBS** (5.5) is the baseline of the work; each work package has one owner.
- **Validation:** a deliverable counts as done only when its acceptance criteria are checked (5.7).
- **Control:** any new feature or change goes through the change-request process (13.4). Scope creep, small additions that add up without a decision (Ch. 5), is our main scope risk.

### 5.2 Requirements (summary)

Priority uses MoSCoW: **M**ust, **S**hould, **C**ould, **W**on't (this time).

| ID | Requirement | Priority | Issue(s) |
|---|---|---|---|
| R1 | Sign up, log in, log out | M | #4 |
| R2 | Add, edit, delete income and spending in TND with millimes | M | #7 |
| R3 | Default and custom categories | M | #8 |
| R4 | "Safe to spend today" on the home screen | M | #10 |
| R5 | Monthly budget per category with near-limit and over-budget warnings | M | #9 |
| R6 | French, Arabic (right to left) and English | M | #5 |
| R7 | Works offline, syncs later | M | #19, #45 |
| R8 | Recurring income and bills with reminders | S | #14, #20 |
| R9 | Log from a bank or wallet SMS (Android) | S | #18 |
| R10 | Log from a receipt photo | S | #17 |
| R11 | Onboarding | S | #15 |
| R12 | "Can I afford it?" | S | #21 |
| R13 | Cash envelopes | S | #22 |
| R14 | Voice entry in Darija, Arabic, French | C | #11, #12 |
| R15 | AI assistant on the user's own data | C | #13 |
| R16 | Shared budgets and bill splitting | C | #23 |
| R17 | Seasonal plans (Ramadan, Eid, back to school, summer) | C | #26 |
| R18 | Student mode, pet companion, monthly recap | C | #27, #24, #25 |
| R19 | Security and privacy check | M | #16 |
| R20 | iOS install on a real iPhone (TestFlight) | W | #43 (needs a paid Apple account) |
| R21 | Bank and wallet integrations through APIs | W | Out of scope |

### 5.3 Requirements traceability (extract)

*Ch. 5: the traceability matrix ties each requirement to the project objectives and to its proof.*

| Requirement | Objective | Built in | Verified by |
|---|---|---|---|
| R2 Transactions | Fast logging | Issue #7 → merged pull request | `transactions_test.dart`, test case TC-02 |
| R4 Safe to spend | Daily answer | Issue #10 | `safe_to_spend_test.dart`, TC-04 |
| R6 Three languages | Fit Tunisian users | Issue #5 | `widget_test.dart` (Arabic right to left), TC-06 |
| R7 Offline | Reliable logging | Issues #19, #45 | `offline_test.dart`, TC-07 |

Nour completes the matrix for every requirement during the test phase.

### 5.4 Scope statement

| Item (Ch. 5) | Content |
|---|---|
| **Scope description** | A Flutter app for Android (and iOS builds) with a Supabase backend that covers requirements R1–R19, plus the course deliverables: plan, UI/UX design, test report, project report, presentation and demo videos. |
| **Deliverables** | D1 app source and Android build; D2 design system and prototype; D3 test plan and report; D4 project report; D5 slides and demo video(s); D6 this plan. |
| **Acceptance criteria** | All "must" requirements work on a real Android phone. All automated tests pass and code analysis shows no issues. Usability: 5 testers each log an expense in under 15 seconds without help. Arabic screens mirror correctly. Documents follow the course structure and are submitted on time. |
| **Constraints** | Part-time team; no cash budget; fixed defense date; free-tier limits; no paid Apple account. |
| **Assumptions** | Every member has a computer and an Android phone or emulator; the free tiers stay available; the professor accepts a hybrid approach. |
| **Out of scope** | Publishing on the App Store and Google Play, bank API integrations, a web version, payments inside the app. |

### 5.5 Work breakdown structure (WBS)

*Ch. 1 and 5: hierarchy from deliverables to work packages; each work package can be costed, scheduled and assigned to one owner. Built top-down from the deliverables.*

```mermaid
graph TD
    P["Masrouf project"]
    P --> W1["1 Project management"]
    P --> W2["2 Product: the app"]
    P --> W3["3 UI/UX design"]
    P --> W4["4 Quality: testing"]
    P --> W5["5 Communication deliverables"]
    P --> W6["6 Closing"]
    W1 --> W11["1.1 Business case<br/>and charter"] ~~~ W12["1.2 Project<br/>management plan"] ~~~ W13["1.3 Team charter,<br/>communication plan"] ~~~ W14["1.4 Monitoring<br/>and control"]
    W2 --> W21["2.1 Sprint 1:<br/>core app"] ~~~ W22["2.2 Sprint 2:<br/>smart features"] ~~~ W23["2.3 UI integration"] ~~~ W24["2.4 Bug fixing"] ~~~ W25["2.5 Release build"]
    W3 --> W31["3.1 User research"] ~~~ W32["3.2 Design system"] ~~~ W33["3.3 Prototype"] ~~~ W34["3.4 Usability test<br/>of the design"]
    W4 --> W41["4.1 Test plan<br/>and cases"] ~~~ W42["4.2 Test execution,<br/>bug reports"]
    W5 --> W51["5.1 Project report"] ~~~ W52["5.2 Slides"] ~~~ W53["5.3 Demo video(s)"] ~~~ W54["5.4 Rehearsal"]
    W6 --> W61["6.1 Defense"] ~~~ W62["6.2 Lessons learned,<br/>archive"]
```

**WBS dictionary**

| WBS | Work package | Owner | Effort (h) | Done when |
|---|---|---|---|---|
| 1.1 | Business case and charter | Yassine | 8 | Charter signed by all four |
| 1.2 | Project management plan | Yassine | 16 | Plan reviewed by the team and pushed to GitHub |
| 1.3 | Team charter and communication plan | Whole team | 4 | Agreed at the kick-off |
| 1.4 | Monitoring and control | Yassine | (in weekly meetings) | Weekly status sent; risk register current |
| 2.1 | Sprint 1: core app | Development | 24 (done) | Issues #1–#10 closed with tests |
| 2.2 | Sprint 2: smart features | Development | 24 (done) | Issues #11–#27, #45 closed with tests |
| 2.3 | UI integration | Development | 30 | All screens match the approved design; tests pass |
| 2.4 | Bug fixing | Development | 20 | No open "critical" or "major" bug |
| 2.5 | Release build | Development | 6 | Signed Android build installed on 3 phones |
| 3.1–3.4 | UI/UX design | Salma | 50 | Prototype approved after a test with 5 users |
| 4.1 | Test plan and cases | Nour | 8 | One test case per requirement |
| 4.2 | Test execution | Nour | 30 | All cases run; results and bugs logged |
| 5.1 | Project report | Nour | 33 | Final version with test results submitted |
| 5.2 | Presentation slides | Rafet | 15 | Slides reviewed by the team |
| 5.3 | Demo video(s) | Rafet | 15 | Video of the main flows, 2–3 minutes |
| 5.4 | Rehearsal | Whole team | 8 | Full run under the time limit |
| 6.1 | Defense | Whole team | 8 | Presented |
| 6.2 | Lessons learned and archive | Yassine | 4 | Lessons file written; repository tagged |

### 5.6 Product backlog (agile scope)

*Ch. 5, scope in agile environments: product backlog, user stories, highest value first.*

The backlog is the list of GitHub issues, ordered by priority. Each item is written as a user story with acceptance criteria, for example:

> **As a** student paid in cash, **I want to** add a spending in three taps, **so that** I keep logging even when I'm busy.
> *Acceptance:* amount typed on a keypad, one category tap, save; the item appears under "Today"; works without internet.

### 5.7 Validating and controlling scope

- **Validate scope (Ch. 5):** inspection and review. Each pull request is reviewed against its issue's acceptance criteria; at each milestone the team demonstrates the deliverable and the PM records acceptance. Final acceptance is the professor's evaluation at the defense.
- **Control scope:** inputs are this plan, the backlog, work performance data (closed issues, test results) and the change log. Changes are documented, approved and communicated (13.4).

---

## 6. Schedule management

*Course reference: Chapter 6 (plan the schedule, define and sequence activities, estimate durations, CPM and PERT, Gantt, agile scheduling, control).*

### 6.1 Schedule management plan

- **Unit:** working days (Monday to Friday; 1 January is excluded).
- **Estimates:** three-point estimates (optimistic O, most likely M, pessimistic P), combined with PERT: *te = (O + 4M + P) / 6*, rounded up to whole days.
- **Tools:** GitHub issues and milestones for tasks; this document for the baseline; the Gantt and network diagrams below.
- **Baseline:** the dates in 6.4. Progress is measured against them every week (13.2).
- **Status date of this version:** 5 December 2026. Work done on 4–5 December (business case, backlog, sprints 1 and 2) is recorded as complete; the network below plans the remaining work from Monday 7 December 2026.

### 6.2 Activity list, estimates and dependencies

| ID | Activity | Owner | O | M | P | te | Days | Predecessors |
|---|---|---|---|---|---|---|---|---|
| A2 | Charter sign-off and kick-off | Yassine | 1 | 1 | 1 | 1.00 | 1 | – |
| B2 | Project management plan | Yassine | 2 | 3 | 5 | 3.17 | 4 | A2 |
| B3 | Team charter and communication plan | Whole team | 1 | 1 | 2 | 1.17 | 2 | A2 |
| C3 | UI/UX design (research, design system, prototype, usability test) | Salma | 5 | 8 | 12 | 8.17 | 9 | B2 |
| C4 | Integrate the final UI into the app | Development | 3 | 5 | 8 | 5.17 | 6 | C3 |
| C5 | Test plan and test cases | Nour | 1 | 2 | 3 | 2.00 | 2 | B2 |
| C6 | Test execution and bug reports | Nour | 4 | 6 | 9 | 6.17 | 7 | C4, C5 |
| C7 | Bug fixing and stabilisation | Development | 2 | 4 | 6 | 4.00 | 4 | C6 |
| C8 | Release build | Development | 1 | 2 | 3 | 2.00 | 2 | C7 |
| D1 | Report: draft | Nour | 3 | 5 | 7 | 5.00 | 5 | B2 |
| D2 | Report: final version | Nour | 1 | 2 | 3 | 2.00 | 2 | D1, C8 |
| D3 | Presentation slides | Rafet | 2 | 3 | 5 | 3.17 | 4 | C4 |
| D4 | Demo video(s) | Rafet | 2 | 3 | 4 | 3.00 | 3 | C8 |
| D5 | Rehearsal | Whole team | 1 | 1 | 1 | 1.00 | 1 | D2, D3, D4 |
| E1 | Final presentation and defense | Whole team | 1 | 1 | 1 | 1.00 | 1 | D5 |
| E2 | Lessons learned and archive | Yassine | 1 | 1 | 1 | 1.00 | 1 | E1 |

Completed before the baseline: A1 business case (4 Dec), B1 requirements and backlog (4 Dec), C1 sprint 1 core app (4 Dec), C2 sprint 2 smart features (4–5 Dec).

### 6.3 Network diagram and critical path

*Ch. 6: precedence diagram (activity on node), finish-to-start dependencies. Each box shows the activity, its duration and its early start / early finish (working day numbers from 7 Dec). Red = critical path (zero float).*

```mermaid
graph TD
    A2["A2 Kick-off<br/>1d · 0–1"] --> B2["B2 PM plan<br/>4d · 1–5"]
    A2 --> B3["B3 Team charter<br/>2d · 1–3"]
    B2 --> C3["C3 UI/UX design<br/>9d · 5–14"]
    B2 --> C5["C5 Test plan<br/>2d · 5–7"]
    B2 --> D1["D1 Report draft<br/>5d · 5–10"]
    C3 --> C4["C4 UI integration<br/>6d · 14–20"]
    C4 --> C6["C6 Test execution<br/>7d · 20–27"]
    C5 --> C6
    C4 --> D3["D3 Slides<br/>4d · 20–24"]
    C6 --> C7["C7 Bug fixing<br/>4d · 27–31"]
    C7 --> C8["C8 Release build<br/>2d · 31–33"]
    C8 --> D2["D2 Report final<br/>2d · 33–35"]
    D1 --> D2
    C8 --> D4["D4 Demo video<br/>3d · 33–36"]
    D2 --> D5["D5 Rehearsal<br/>1d · 36–37"]
    D3 --> D5
    D4 --> D5
    D5 --> E1["E1 Defense<br/>1d · 37–38"]
    E1 --> E2["E2 Close<br/>1d · 38–39"]
    classDef crit fill:#fde2ec,stroke:#c21d78,stroke-width:2px,color:#17121a
    class A2,B2,C3,C4,C6,C7,C8,D4,D5,E1,E2 crit
```

**Forward and backward pass (CPM)**

| Activity | Days | ES | EF | LS | LF | Float | Critical |
|---|---|---|---|---|---|---|---|
| A2 | 1 | 0 | 1 | 0 | 1 | 0 | Yes |
| B2 | 4 | 1 | 5 | 1 | 5 | 0 | Yes |
| B3 | 2 | 1 | 3 | 37 | 39 | 36 | |
| C3 | 9 | 5 | 14 | 5 | 14 | 0 | Yes |
| C4 | 6 | 14 | 20 | 14 | 20 | 0 | Yes |
| C5 | 2 | 5 | 7 | 18 | 20 | 13 | |
| C6 | 7 | 20 | 27 | 20 | 27 | 0 | Yes |
| C7 | 4 | 27 | 31 | 27 | 31 | 0 | Yes |
| C8 | 2 | 31 | 33 | 31 | 33 | 0 | Yes |
| D1 | 5 | 5 | 10 | 29 | 34 | 24 | |
| D2 | 2 | 33 | 35 | 34 | 36 | 1 | |
| D3 | 4 | 20 | 24 | 32 | 36 | 12 | |
| D4 | 3 | 33 | 36 | 33 | 36 | 0 | Yes |
| D5 | 1 | 36 | 37 | 36 | 37 | 0 | Yes |
| E1 | 1 | 37 | 38 | 37 | 38 | 0 | Yes |
| E2 | 1 | 38 | 39 | 38 | 39 | 0 | Yes |

**Critical path:** A2 → B2 → C3 → C4 → C6 → C7 → C8 → D4 → D5 → E1 → E2, **39 working days** (7 Dec 2026 → 29 Jan 2027).

**What this tells us.** The UI/UX design (C3) and its integration (C4) drive the whole project: a day late there is a day late at the defense. The report draft (24 days of float), the slides (12) and the test plan (13) can slip without delaying the end, so they are where we take time when someone is overloaded (see the levelling in 9.5).

**PERT probability.** The expected length of the critical path is 35.7 days with a standard deviation of 1.9 days. The baseline of 39 days (whole-day rounding) gives a probability of about 96 % of finishing on time (z ≈ 1.74), if the estimates hold.

### 6.4 Gantt chart (baseline)

```mermaid
gantt
    title Masrouf baseline schedule
    dateFormat YYYY-MM-DD
    axisFormat %d %b
    excludes weekends, 2027-01-01
    todayMarker off
    section Done before baseline
    Business case and backlog      :done, a1, 2026-12-04, 1d
    Sprints 1-2                    :done, c1, 2026-12-04, 2d
    section Initiation and planning
    Charter sign-off and kick-off  :crit, a2, 2026-12-07, 1d
    Project management plan        :crit, b2, after a2, 4d
    Team charter                   :b3, after a2, 2d
    section UI/UX (Salma)
    UI/UX design                   :crit, c3, after b2, 9d
    section Development
    UI integration                 :crit, c4, after c3, 6d
    Bug fixing                     :crit, c7, after c6, 4d
    Release build                  :crit, c8, after c7, 2d
    section Testing and report (Nour)
    Test plan                      :c5, after b2, 2d
    Report draft                   :d1, after b2, 5d
    Test execution                 :crit, c6, after c4, 7d
    Report final                   :d2, after c8, 2d
    section Presentation and videos (Rafet)
    Slides                         :d3, after c4, 4d
    Demo video                     :crit, d4, after c8, 3d
    section Closing
    Rehearsal                      :crit, d5, after d4, 1d
    Defense                        :milestone, crit, e1, 2027-01-28, 0d
    Lessons learned and archive    :e2, 2027-01-29, 1d
```

### 6.5 Assumptions behind the dates

- The defense date is **assumed** to be the week of 25 January 2027. When the professor confirms the real date, the PM moves the milestones and keeps the critical path logic the same.
- If the date is earlier, we compress the schedule (Ch. 6): **fast-tracking** (start testing on the current build while the UI is integrated; record the video in parallel with bug fixing) and **crashing** (Salma or Nour help with UI integration, since both have built app features).

### 6.6 Schedule control

- Every week the PM compares finished activities with the baseline and reports the schedule variance (13.2).
- A change in dates is a change request (13.4): it is analysed against the critical path before approval.
- Reality check (Ch. 6): before each milestone, the owner confirms the remaining estimate, not just "almost done".

---

## 7. Cost management

*Course reference: Chapter 7 (plan cost management, estimate, budget, control, earned value).*

### 7.1 Cost management plan

- **Unit:** person-hours for labour; US dollars for external services; both converted to Tunisian dinars (TND) for one total.
- **Labour rate (assumption, for the estimating exercise only):** 15 TND per hour, a junior-developer level rate. No one is paid; the rate gives the work a value so cost can be tracked with earned value.
- **Exchange rate (assumption):** 1 USD ≈ 3.1 TND. To be updated with the current rate when the report is written.
- **Estimating method (Ch. 7):** bottom-up. Effort per work package (WBS dictionary, 5.5), aggregated to the total.
- **Control thresholds:** the PM reports to the team when the cost or schedule performance index (CPI, SPI) drops below 0.9.

### 7.2 Cost estimate

**Labour**

| WBS | Work package | Hours | Cost (TND) |
|---|---|---|---|
| 1 | Project management (charter, plan, team charter, kick-off) | 28 | 420 |
| 2.1–2.2 | Sprints 1–2 (done) | 48 | 720 |
| 2.3–2.5 | UI integration, bug fixing, release | 56 | 840 |
| 3 | UI/UX design | 50 | 750 |
| 4 | Testing | 38 | 570 |
| 5.1 | Report | 33 | 495 |
| 5.2–5.4 | Slides, video, rehearsal | 38 | 570 |
| 6 | Defense and closing | 12 | 180 |
| | **Total labour** | **303** | **4,545** |

**External services and tools**

| Item | Need | Cost | Decision |
|---|---|---|---|
| GitHub (repository, issues, Actions) | Code, backlog, CI | Free tier | Used. The Actions account lock must be fixed in billing (risk R2). |
| Supabase | Database, sign-in, server functions | Free tier | Used |
| AI API (chat and voice understanding) | Optional features R14, R15 | Pay per use, budget cap 30 USD | Used only in demos and tests |
| Google Play Console | Store publication | 25 USD one-time | Not needed for the course (out of scope); optional later |
| Apple Developer Program | iPhone installs (TestFlight) | 99 USD per year | Not bought (requirement R20 is "won't") |
| Figma (design) | UI/UX prototype | Free plan | Used by Salma |
| Video editing | Demo video | Free tools | Used by Rafet |

### 7.3 Budget (cost baseline)

| Line | TND |
|---|---|
| Labour (7.2) | 4,545 |
| AI API cap (30 USD × 3.1) | 93 |
| **Cost baseline** | **4,638** |
| Contingency reserve, for identified risks (10 % of labour) | 455 |
| **Project budget** | **5,093** |
| Management reserve, for unknown risks, held by the PM (5 % of the project budget) | 255 |
| **Total funding requirement (notional)** | **5,348** |

Cash actually needed: only the optional AI usage (up to about 93 TND).

**Time-phased budget (planned value per week, labour)**

| Week starting | 7 Dec | 14 Dec | 21 Dec | 28 Dec | 4 Jan | 11 Jan | 18 Jan | 25 Jan |
|---|---|---|---|---|---|---|---|---|
| Planned hours | 24 | 61 | 27 | 20 | 37 | 23 | 25 | 34 |
| Cumulative PV (TND) | 360 | 1,275 | 1,680 | 1,980 | 2,535 | 2,880 | 3,255 | 3,765 |

(The 720 TND of sprints 1–2 and the business-case work were spent before the baseline and are reported as actual cost.)

### 7.4 Earned value: how we measure

*Ch. 7: PV = budgeted value of work scheduled; EV = budgeted value of work completed; AC = actual cost of work performed. CV = EV − AC; SV = EV − PV; CPI = EV / AC; SPI = EV / PV.*

- **EV rule:** a work package earns 0 % until started, 50 % when started, 100 % when its "done when" criterion is met (the 0/50/100 rule keeps it honest for a student team).
- **AC:** each member logs hours per work package in a shared sheet every week.

**Worked example (illustrative, at the end of week 2, 18 Dec 2026):**

| | Value (TND) |
|---|---|
| PV (planned to date) | 1,275 |
| EV (A2, B2, B3, C5 done = 32 h → 480; C3 and D1 started, 50 % = 25 h + 12.5 h → 563) | 1,043 |
| AC (75 hours logged × 15) | 1,125 |
| CV = EV − AC | −82 (over cost) |
| SV = EV − PV | −232 (behind schedule) |
| CPI = EV / AC | 0.93 |
| SPI = EV / PV | 0.82 → below 0.9: the PM looks for the cause and agrees a corrective action |

As the course notes, EVM is a snapshot: we investigate the cause (for example, the design survey took longer) before reacting to the number.

---

## 8. Quality management

*Course reference: Chapter 1 (quality management in the knowledge areas and in the master project plan).*

### 8.1 Quality objectives and metrics

| Objective | Metric | Target |
|---|---|---|
| The app works | Automated tests passing | 100 % at every merge and at release |
| Clean code | Static analysis (`flutter analyze`) | 0 issues |
| No serious bugs | Open bugs by severity at release | 0 critical, 0 major |
| Fast logging | Time for a new user to log an expense | Under 15 seconds for 5 of 5 testers |
| Readable for everyone | Text contrast; Arabic right-to-left layout | WCAG AA contrast; every screen mirrors correctly |
| Data is safe | Security review (issue #16) | Done before release; no secret in the repository |

### 8.2 Quality assurance (how we build quality in)

- **Definition of done** for a backlog item: acceptance criteria met, tests added or updated, analysis clean, reviewed in a pull request by another member, merged to `main`.
- **Code review:** every change goes through a pull request; `main` requires one approving review.
- **Automated checks:** app tests, database tests and server-function tests run locally before merge, and in GitHub Actions once the account lock is lifted.
- **Design review:** Salma reviews screens against the design system before UI integration is accepted.

### 8.3 Quality control (how we check the result)

- **Test plan (Nour):** one test case per requirement, with steps, expected result and status; functional, usability, language and right-to-left, offline, and device tests (at least 3 Android phones of different sizes).
- **Bug report format:** title, steps to reproduce, expected and actual result, severity (critical / major / minor), screenshot, device. Logged as a GitHub issue with the `bug` label.
- **Usability test:** 5 users, 4 tasks (log an expense, read "safe to spend", set a budget, switch to Arabic), time and errors recorded.

---

## 9. Resource management: team, roles, RACI

*Course reference: Chapter 9 (resource plan, RACI, resource histogram, levelling, estimation, team development, leadership).*

### 9.1 Organisation

```mermaid
graph TD
    S["Sponsor: course professor"] --> PM["Project manager: Yassine"]
    PM --> UX["UI/UX: Salma"]
    PM --> DEV["Development: Yassine (lead), Salma and Nour as backups"]
    PM --> QA["Testing and report: Nour"]
    PM --> COM["Presentation and videos: Rafet"]
```

### 9.2 Roles and responsibilities (current split)

| Member | Main role | Responsibilities |
|---|---|---|
| **Yassine** | Project manager and development lead | Plan and baselines, backlog, weekly status, risks and changes, app development, UI integration, release build, GitHub repository |
| **Salma** | UI/UX designer | User research, design system, prototype, usability test of the design, design review of the built screens |
| **Rafet** | Presentation and videos | Presentation slides, demo video(s), screenshots and visuals, rehearsal organisation |
| **Nour** | Tester and report writer | Test plan and cases, test execution, bug reports, usability test with users, project report |

### 9.3 Who can do what (task pool)

Roles may change during the project. This table is the reference when we re-split the work: **P** = primary owner today, **B** = named backup, **✓** = can take it on.

| Task | Yassine | Salma | Rafet | Nour |
|---|---|---|---|---|
| Project management (plan, status, risks, changes) | P | ✓ | ✓ | B |
| App development: features, fixes | P | B | | ✓ |
| Backend: database, sign-in, server functions | ✓ | B | | |
| UI integration (turning designs into screens) | P | B | | ✓ |
| Release build | P | ✓ | | |
| User research and survey | | P | ✓ | B |
| Design system and prototype | | P | B | |
| Usability test sessions | | B | ✓ | P |
| Test plan, test execution, bug reports | B | | ✓ | P |
| Project report (writing and layout) | ✓ | ✓ | B | P |
| Presentation slides | ✓ | B | P | ✓ |
| Demo video (script, recording, editing) | | ✓ | P | B |
| Screenshots and visuals for report and slides | ✓ | B | P | ✓ |
| Meeting minutes and change log | B | | ✓ | P |
| Scrum master (if we run Scrum, section 15) | | | P | B |

Rules when the split changes: the PM updates 9.2, 9.3 and the RACI below, announces it in the team chat, and logs it as a change (13.4).

### 9.4 Responsibility assignment matrix (RACI)

*Ch. 9: R = does the work, A = answerable (only one per task), C = consulted before decisions, I = informed.*

| Deliverable / task | Yassine | Salma | Rafet | Nour | Professor |
|---|---|---|---|---|---|
| Business case and charter | A/R | C | C | C | I |
| Project management plan | A/R | C | C | C | I |
| Requirements and backlog | A/R | C | I | C | – |
| App development | A/R | C | I | C | – |
| UI/UX design | C | A/R | C | C | – |
| UI integration | A/R | C | I | I | – |
| Test plan and execution | C | I | I | A/R | – |
| Bug fixing | A/R | C | I | C | – |
| Release build | A/R | I | I | C | – |
| Project report | C | C | C | A/R | I |
| Presentation slides | C | C | A/R | C | – |
| Demo video | C | C | A/R | C | – |
| Defense | A | R | R | R | I |
| Approve deliverables (final acceptance) | R | I | I | I | A |

### 9.5 Resource histogram and levelling

*Ch. 9: a histogram shows workload over time; levelling moves work with float to remove over-allocation.*

Planned hours per person per week (baseline, before levelling), at a capacity of about 12 hours a week each:

| Week starting | Yassine | Salma | Rafet | Nour |
|---|---|---|---|---|
| 7 Dec | 21 | 1 | 1 | 1 |
| 14 Dec | 0 | 28 | 0 | **33** |
| 21 Dec | 5 | 22 | 0 | 0 |
| 28 Dec | 20 | 0 | 0 | 0 |
| 4 Jan | 5 | 0 | 15 | 17 |
| 11 Jan | 10 | 0 | 0 | 13 |
| 18 Jan | 16 | 0 | 5 | 4 |
| 25 Jan | 8 | 4 | 14 | 8 |

```mermaid
xychart-beta
    title "Nour: planned hours per week, before levelling"
    x-axis ["7 Dec", "14 Dec", "21 Dec", "28 Dec", "4 Jan", "11 Jan", "18 Jan", "25 Jan"]
    y-axis "Hours" 0 --> 35
    bar [1, 33, 0, 0, 17, 13, 4, 8]
    line [12, 12, 12, 12, 12, 12, 12, 12]
```

**Over-allocations and decisions:**

1. **Nour, week of 14 Dec (33 h).** The test plan (C5) and the report draft (D1) start together. D1 has 24 days of float, so we spread it over three weeks (14 Dec – 1 Jan). Result: about 16 h, then 8 h, then 8 h. No change to the end date.
2. **Salma, weeks of 14 and 21 Dec (28 h, then 22 h).** The UI/UX design is on the critical path, so it cannot move. Instead we **reduce the load**: Rafet helps with the user survey and with collecting reference screens (task pool 9.3), about 8 h.
3. **Yassine, weeks of 7 Dec (21 h) and 28 Dec (20 h).** Planning and UI integration are critical. Salma reviews the integrated screens and Nour can take simple screens, as listed in the task pool.
4. **Rafet** is lightly loaded until January: he takes the survey help (above), the meeting minutes, and starts the slide skeleton early.

### 9.6 Estimation check

*Ch. 9 example: required people = effort ÷ (days × productive hours per day).*

UI integration: 30 h of effort in 6 working days, at about 3 productive hours a day per student = 18 h per person → 30 ÷ 18 = 1.7 → **2 people** are needed to hold the date. This is why Salma (or Nour) is the named backup on C4.

### 9.7 Team development

- **Team charter** (agreed at kick-off): we answer the team chat within a day; we say early when we are late; we decide by consensus, and the PM decides if there is no consensus after one discussion; disagreements are discussed in the meeting, not in the chat; everyone reviews someone else's work every week.
- **Tuckman stages (Ch. 9):** forming (kick-off: give clarity), storming (role or quality disagreements: the PM facilitates), norming (shared habits: reviews, weekly meeting), performing (delegate), adjourning (defense: celebrate, lessons learned).
- **Leadership style:** transformational: shared goal, team decisions, room to propose ideas; directive only near hard deadlines.
- **Recognition:** each member's work is credited by name in the report and the presentation.

---

## 10. Communication management

*Course reference: Chapter 1 (communication channels in stakeholder engagement); Chapter 4 (collaboration tools, project management information system).*

| What | Who to whom | Channel | When |
|---|---|---|---|
| Daily coordination, quick questions | Team | Team group chat | Any day |
| Weekly meeting (30 min): done, next, blockers, risks | Team, led by Yassine | In person or call | Once a week |
| Weekly status report (16.1) | Yassine → team (and the professor at milestones) | Chat, GitHub | End of each week |
| Tasks, bugs, change requests | Everyone | GitHub issues and project board | Continuous |
| Code changes and reviews | Developers | GitHub pull requests | Continuous |
| Design files and feedback | Salma ↔ team | Figma links, comments | During design |
| Milestone review | Team → professor | Class session or e-mail | M1, M2, M3, M4, M6 |
| Meeting minutes and decisions | Note-taker → team | Shared document | After each meeting |

**Project management information system (Ch. 4):** the GitHub repository is our single source of truth: the backlog (issues), the work (pull requests), the documents (`docs/`, including this plan) and the history.

---

## 11. Risk management

*Course reference: Chapter 1 (risk definition, risk process); Chapter 10 (risk plan, identification, register, qualitative analysis, probability/impact matrix, responses, monitoring, risk in agile).*

### 11.1 Risk management plan

| Component (Ch. 10) | For Masrouf |
|---|---|
| **Methodology** | Identify (brainstorming, checklist of risk types, lessons from our previous project) → score probability × impact → rank → plan responses → monitor weekly. |
| **Roles** | The PM owns the register; each risk has one owner who watches it and runs the response. |
| **Budget** | Contingency reserve of 455 TND (10 % of labour), about 30 hours, for the responses below. |
| **Timing** | Reviewed at every weekly meeting and before each milestone. |
| **Categories** | Technology, people, schedule, cost/financial, scope, external (from the course's risk types). |
| **Scales** | Probability and impact from 1 (very low) to 5 (very high). Risk factor RF = P × I. RF ≥ 12 is high (red), 6–11 medium (amber), ≤ 5 low (green). |

### 11.2 Risk breakdown structure

```mermaid
graph TD
    R["Masrouf risks"] --> T["Technology"]
    R --> P["People"]
    R --> S["Schedule"]
    R --> C["Cost / financial"]
    R --> Sc["Scope"]
    R --> E["External"]
    T --> T1["CI blocked<br/>(Actions lock)"] ~~~ T2["AI and voice<br/>quality in Darija"] ~~~ T3["Bugs on<br/>real phones"]
    P --> P1["Availability<br/>during exams"] ~~~ P2["One main<br/>developer"]
    S --> S1["UI design late<br/>(critical path)"] ~~~ S2["Defense date<br/>earlier than assumed"]
    C --> C1["AI API<br/>cost overrun"]
    Sc --> Sc1["Scope creep from<br/>extra features"]
    E --> E1["Free-tier limits<br/>or terms change"] ~~~ E2["Financial data<br/>and privacy"]
```

### 11.3 Risk register

| ID | Risk (cause → event → effect) | Category | P | I | RF | Response | Strategy | Owner | Trigger |
|---|---|---|---|---|---|---|---|---|---|
| R1 | Exams and other courses → members unavailable for a week or more → critical tasks slip | People | 4 | 4 | **16** | Plan around the exam calendar; finish critical work before exam weeks; use backups (9.3) | Mitigate | Yassine | A member reports less than half their usual hours |
| R2 | GitHub Actions account locked by billing → no automatic checks on pull requests → broken code can reach `main` | Technology | 5 | 3 | **15** | Run all tests locally before every merge (already the rule); owner fixes billing | Mitigate | Yassine | A check shows "job not started" |
| R3 | UI/UX design takes longer than 9 days → integration and testing start late → end date slips | Schedule | 3 | 5 | **15** | Weekly design check-ins; approve screens in batches so integration can start early; Rafet supports research | Mitigate | Salma | Prototype not ready by 22 Dec |
| R4 | Most code written by one person → that person unavailable → development stops | People | 3 | 5 | **15** | Code reviews by Salma and Nour; documented setup in README; backups named | Mitigate | Yassine | Any developer unavailable more than 3 days |
| R5 | Attractive extra features → work added without decision → less time for testing and report | Scope | 4 | 3 | **12** | Change requests only (13.4); "won't" list in 5.2; feature freeze on 15 Jan | Avoid | Yassine | New work starts without an issue |
| R6 | Bugs appear only on real phones (sizes, Android versions) → bad demo | Technology | 3 | 4 | **12** | Test on at least 3 real phones; fix critical bugs first | Mitigate | Nour | Crash or layout break in testing |
| R7 | Defense date earlier than assumed → plan compressed | Schedule | 2 | 5 | 10 | Ask the professor early; fast-track and crash (6.5) | Mitigate | Yassine | Date announced |
| R8 | AI chat or voice used heavily in tests → API bill above the cap | Cost | 2 | 3 | 6 | Spending cap on the provider; AI features off by default; demo with prepared data | Avoid | Yassine | Usage over 50 % of the cap |
| R9 | Voice understanding of Darija is weak → feature looks bad in the demo | Technology | 3 | 2 | 6 | Keep voice optional ("could"); demo typed and SMS entry first | Accept (active) | Salma | Recognition fails often in tests |
| R10 | Real financial data in tests or screenshots → privacy problem | External | 2 | 4 | 8 | Use made-up data in tests, screenshots and videos; security review (#16) | Avoid | Nour | Real names or amounts in a screenshot |
| R11 | Free tier limits reached or terms change → backend stops | External | 1 | 4 | 4 | Watch usage weekly; app works offline anyway | Accept | Yassine | Usage warning e-mail |
| O1 | **Opportunity:** the professor or classmates find the app useful → real early users and stronger defense | People | 3 | 3 | 9 | Collect their feedback; invite them to the usability test | Exploit | Nour | Positive feedback at a milestone review |

### 11.4 Probability / impact matrix

| Probability \ Impact | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| **5** | | | R2 | | |
| **4** | | | R5 | R1 | |
| **3** | | R9 | O1 | R6 | R3, R4 |
| **2** | | | R8 | R10 | R7 |
| **1** | | | | R11 | |

**Top risks** (Ch. 1: focus on the significant few): R1, R2, R3, R4, then R5 and R6. These six are reviewed at every meeting.

### 11.5 Responses and monitoring

- **Negative risks (Ch. 10):** avoid (R5, R8, R10), mitigate (R1, R2, R3, R4, R6, R7), transfer (none: no insurance or contractor in a student project), accept (R9 with a plan B, R11 with monitoring).
- **Positive risk:** exploit (O1).
- **Monitoring:** each week the owner reports any change in probability or impact, whether the response works and any new risk. The register is updated in the same meeting.
- **Agile practice (Ch. 10):** risky items go to the top of the backlog (that is why the voice "spike", issue #11, was done first), and risks are discussed in sprint planning and retrospectives.

---

## 12. Procurement management

*Course reference: Chapter 1 (procurement management among the knowledge areas; procurement strategy in the master project plan).*

| Item | Make or buy | Choice | Contract / terms |
|---|---|---|---|
| Backend (database, sign-in, functions) | Buy (service) | Supabase, free tier | Provider terms of service |
| Source hosting and CI | Buy (service) | GitHub, free tier | Provider terms |
| Speech-to-text and AI understanding | Buy (service) | External AI API, pay per use with a cap | Provider terms, spending cap |
| Receipt reading | Make (on the phone) | Google ML Kit text recognition on the device | Free library licence |
| Fonts | Buy (free licence) | Archivo and Tajawal, SIL Open Font License | OFL: keep the licence file |
| App code | Make | Our team | Repository licence |
| Design tool | Buy (service) | Figma, free plan | Provider terms |

No paid contract is needed. Before any paid service (Play Console, Apple account), the PM raises a change request.

---

## 13. Executing, monitoring and controlling

*Course reference: Chapter 1 ("Project monitoring", "Project control"); Chapter 3 (executing and monitoring process groups); Chapter 4 (integrated change control, KPIs, dashboards); Chapter 7 (EVM).*

### 13.1 Executing

- Work is pulled from the backlog in priority order; each task is a GitHub issue with an owner.
- Each change is a pull request linked to its issue, reviewed and tested before merge.
- Each sprint ends with a working build shown to the team.
- Knowledge management (Ch. 4): decisions, setup steps and lessons go in `docs/` and the README so no knowledge is lost if a member leaves.

### 13.2 Monitoring (observe and measure)

*Ch. 1: monitoring tracks progress against the plan; control takes corrective action.*

| Monitoring activity | How | When |
|---|---|---|
| Progress against the schedule baseline | Closed work packages vs the Gantt | Weekly |
| Cost and schedule performance | EV, PV, AC, CPI, SPI (7.4) | Weekly |
| Workload | Hours logged per person vs the histogram (9.5) | Weekly |
| Quality | Tests passing, open bugs by severity | Each merge, weekly summary |
| Risks | Register review | Weekly |
| Progress report | Status report (16.1) | Weekly; at milestones to the professor |

**Key performance indicators**

| KPI | Target |
|---|---|
| SPI and CPI | ≥ 0.9 |
| Milestones on time | 6 of 6 |
| Automated tests passing | 100 % |
| Open critical bugs at release | 0 |
| Backlog "must" items done at release | 100 % |

### 13.3 Controlling (correct)

*Ch. 1, typical control activities, adapted:*

- Responsibilities are assigned at work-package level (WBS dictionary).
- Work is authorised in stages: a phase starts only when the previous milestone is accepted.
- When a work package goes off track (SPI or CPI under 0.9, or a missed "done when"), the owner writes a short corrective-action note: cause, action, new date.
- The PM keeps the management reserve and releases it only for unforeseen problems.

### 13.4 Integrated change control

*Ch. 4: evaluate change requests, assess impact on scope, time, cost and quality, approve or reject formally. Ch. 5: document, approve, communicate.*

```mermaid
graph TD
    A["Change request<br/>(GitHub issue, label change-request)"] --> B["PM analyses impact:<br/>scope, schedule, cost, quality, risk"]
    B --> C{"Inside the baseline<br/>and float?"}
    C -- Yes --> D["PM approves"]
    C -- No --> E["Team decides at the weekly meeting"]
    E -- Approved --> F["Update plan, backlog, baselines"]
    E -- Rejected --> G["Close the request with the reason"]
    D --> F
    F --> H["Announce in the team chat; add to the change log"]
```

The change log (16.2) records every request, the decision and its impact.

---

## 14. Closing

*Course reference: Chapter 1 ("Confirm project completion", "Project success criteria"); Chapter 3 (closing processes); Chapter 4 (closing the project).*

| Closing activity | Owner | Output |
|---|---|---|
| Formal acceptance of the deliverables | Professor (A), team | Evaluation at the defense |
| Deliverables handed over | Yassine | Final app build, source tag on GitHub, documents in `docs/` |
| Final performance report | Yassine | Last status report: final EV, SPI, CPI, milestones met |
| User guide | Nour | Short user guide in the report appendix |
| Lessons learned (including what went wrong in the previous project and what we changed) | Whole team, led by Yassine | `docs/project-management/lessons-learned.md` |
| Archive | Yassine | Repository tagged `v1.0`, issues closed, board archived |
| Post-project review | Whole team | 30-minute retrospective after the defense |

**Project success criteria (Ch. 1)**

1. Scope, time and cost goals met: every "must" requirement delivered, milestones on time, within the notional budget.
2. The sponsor (professor) and the users are satisfied: positive evaluation; usability targets met.
3. The result is useful: users log their spending faster and see a clear daily limit.

---

## 15. The same project run with Scrum

*Course reference: Chapter 2 (Scrum: product owner, Scrum master, product backlog, sprints, burndown charts); Chapter 3, class project 4 ("main approach changes using Scrum"); Chapters 5, 6, 7 and 10 (agile scope, scheduling, cost and risk).*

If the team switches the execution phase to full Scrum, this is what changes:

| Area | Predictive part of our plan | With Scrum |
|---|---|---|
| Roles | Project manager and owners per work package | **Product owner:** Yassine (orders the backlog, accepts work). **Scrum master:** Rafet (runs the events, removes blockers; backup Nour). **Development team:** Salma, Nour, Yassine (cross-functional, self-organising). |
| Scope | Scope statement and WBS baseline | Product backlog of user stories, re-ordered every sprint; scope is flexible, time is fixed |
| Schedule | Gantt and critical path | Fixed one-week sprints (time-boxing); velocity in story points; release plan by sprint |
| Cost | Bottom-up estimate, EVM | Cost per sprint = team hours × rate; burn rate; budget released sprint by sprint |
| Progress | Status report, EV | Sprint burndown chart, sprint review demo |
| Change | Change requests and change log | New items go into the backlog; the product owner re-orders them; nothing changes inside a running sprint |
| Risk | Register reviewed weekly | Risks raised in daily stand-ups and retrospectives; risky stories first |
| Quality | Test phase after integration | Testing inside every sprint (definition of done includes tests) |

**Events:** sprint planning (Monday, 45 min), daily stand-up (10 min in the team chat or a call), sprint review with a demo (Friday, 30 min), retrospective (Friday, 15 min).

**Sprint plan (one-week sprints from the current status)**

| Sprint | Dates | Sprint goal |
|---|---|---|
| 1–2 | 4–5 Dec (done) | Core app and smart features |
| 3 | 7–11 Dec | Plan, team charter, design research started |
| 4 | 14–18 Dec | Design system and first screens; test plan |
| 5 | 21–25 Dec | Prototype approved; usability test of the design |
| 6 | 28 Dec – 1 Jan | Integrate the main screens |
| 7 | 4–8 Jan | Finish integration; testing starts; slide skeleton |
| 8 | 11–15 Jan | Test campaign, bug fixing; feature freeze 15 Jan |
| 9 | 18–22 Jan | Stabilise, release build, report final, video |
| 10 | 25–29 Jan | Rehearsal, defense, retrospective, archive |

---

## 16. Templates

### 16.1 Weekly status report

```
Week of: ____________        Prepared by: ____________

1. Summary (green / amber / red):
2. Done this week (work packages, issues):
3. Planned next week:
4. Milestones: next one and its date, on track? (yes / no)
5. Earned value: PV ____  EV ____  AC ____  SPI ____  CPI ____
6. Top risks and changes in them:
7. Change requests raised or decided:
8. Blockers and help needed:
```

### 16.2 Change log

| # | Date | Requested by | Change | Impact (scope / time / cost / quality) | Decision | Decided by |
|---|---|---|---|---|---|---|
| 1 | | | | | | |

### 16.3 Meeting minutes

```
Date: ________   Attendees: ________   Note-taker: ________
Decisions:
Actions (who, what, by when):
Risks raised:
```

### 16.4 Lessons learned

| What happened | Effect | What we do next time |
|---|---|---|
| | | |

---

## 17. Course mapping

| Course chapter | Topic | Where in this plan |
|---|---|---|
| Ch. 1 | Projects, stakeholders, knowledge areas, master project plan, WBS, risk, monitoring and control, completion, success criteria | 1, 3.2–3.3, 5.5, 11, 13, 14 |
| Ch. 2 | Organisations, project and product life cycles, predictive / adaptive / hybrid, Scrum | 4.1, 15 |
| Ch. 3 | Process groups, methodologies, pre-initiation, business case, initiation, class projects | 2, 3, 4.3, 15 |
| Ch. 4 | Integration: charter, project management plan, executing, knowledge management, change control, closing | 3.1, 4, 13, 14 |
| Ch. 5 | Scope: plan, requirements, scope statement, WBS, validate, control, agile scope | 5 |
| Ch. 6 | Schedule: activities, sequencing, estimating, CPM, PERT, Gantt, agile scheduling, control | 6 |
| Ch. 7 | Cost: plan, estimate, budget, control, EVM, agile cost | 7, 13.2 |
| Ch. 9 | Resources: HR plan, RACI, histogram, levelling, estimation, team development, leadership | 9 |
| Ch. 10 | Risk: plan, identification, RBS, register, qualitative analysis, matrix, responses, monitoring, agile | 11 |
