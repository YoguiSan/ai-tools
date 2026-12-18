# CV review and job search flow

A reusable package for running an honest, agent-assisted job search with
Muse (or a similar personal AI agent): revise a CV from verified
experience only, keep profiles consistent across platforms, shortlist
roles by real eligibility, and submit applications only inside a clear,
bounded delegation.

This package was distilled from a real job search. The rules in it exist
because each one prevented a concrete mistake: invented metrics, a wrong
"current employer" prefilled by a form, intrusive ID requests at first
screening, duplicate applications, and skills forgotten simply because
they felt too obvious to list.

## What is in here

- `skill/` — the agent skill: the operating rules for CV revision,
  eligibility checks, and when an application may be submitted versus
  only prepared.
- `templates/` — blank templates to fill with your own data:
  - `application-profile.md` — the common answers reused across forms.
  - `skills-inventory.md` — employer-by-employer recall of tools and
    practices, so obvious skills stop being forgotten.
  - `application-funnel.md` — what was sent, prepared, discarded, and why.
  - `cover-letter.md` — a base letter built from verifiable scope.
- `starter-prompt.md` — paste this into a first conversation to set up
  the flow with your agent.
- `platforms.md` — practical notes per platform (Himalayas, Wellfound,
  LinkedIn, Revelo, Lemon.io, Work at a Startup, direct ATS boards).

## How to use

1. Give your agent the skill in `skill/` (or paste `skill/SKILL.md` into
   the conversation and ask it to save it as a reusable skill).
2. Paste `starter-prompt.md`, attach your current CV, and answer the
   setup questions. Fill the templates with the agent's help; keep the
   filled versions private, they contain your salary expectations and
   personal answers.
3. Agree on the delegation before anything is sent: which roles count as
   a confident match, daily ceilings per platform, and what always stops
   a process. The agent submits only inside those bounds and reports
   sent / prepared / discarded with reasons.

## Ground rules (do not skip)

- Nothing on the CV that you cannot defend in an interview. Personal
  projects are labelled personal. No invented percentages.
- Logins, technical tests, and communication tests are yours. The agent
  never does them for you and never asks for your passwords in chat.
- Government or company registration IDs do not belong in first
  screening. If a form demands one early, stop and decide consciously.
- A timeout is not a submission. Verify before clicking submit again, or
  you will duplicate applications.
