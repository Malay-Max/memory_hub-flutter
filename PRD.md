# MemoryHub — Product Requirements Document

**Version:** 1.0 | **Status:** Draft | **Date:** February 24, 2026
**Platform:** Android (Flutter) | **Backend:** Supabase (Auth + DB)

---

## 1. Executive Summary

MemoryHub is a personal memory management Android application built with Flutter. It serves as a unified hub that empowers users to instantly capture fleeting thoughts, manage one-time scheduled events, and maintain recurring tasks — all within a single, intuitive experience. The app eliminates the cognitive overhead of juggling multiple tools by consolidating memories, reminders, and task management into one coherent platform.

The product addresses a universal pain point: the constant fear of forgetting important information, appointments, and responsibilities. MemoryHub ensures that no thought, event, or task slips through the cracks, regardless of how trivial or critical it may be.

---

## 2. Problem Statement

### 2.1 The Memory Gap

Modern users manage an overwhelming volume of daily information across disconnected tools — notes apps, calendar apps, to-do managers, reminders — creating fragmentation, context-switching overhead, and ultimately, important things being forgotten.

### 2.2 Core Pain Points

- Fleeting thoughts are lost before they can be recorded in a meaningful context
- One-time events (appointments, deadlines) require a separate calendar tool
- Recurring tasks (weekly reviews, monthly bills) are managed in yet another app
- No single app bridges all three modes of personal memory management
- Cross-device sync is inconsistent or unavailable in lightweight solutions

---

## 3. Goals & Success Metrics

### 3.1 Product Goals

- Provide a frictionless capture mechanism for thoughts and memories
- Offer intuitive scheduling for one-time and recurring events/tasks
- Deliver reliable, real-time notifications for all scheduled items
- Ensure data security and privacy through Supabase-backed authentication
- Achieve a seamless cross-session experience with cloud-backed persistence

### 3.2 Key Success Metrics

| Metric | Target (3 Months) | Target (12 Months) |
|---|---|---|
| Daily Active Users | 500+ | 5,000+ |
| Day-7 Retention | >40% | >55% |
| Memory Captures / DAU | >3 items/day | >5 items/day |
| Notification Open Rate | >60% | >65% |
| Crash-free Sessions | >99% | >99.5% |
| App Store Rating | 4.2+ | 4.5+ |

---

## 4. Target Audience

### Persona A — The Busy Professional
Age 25–45, knowledge worker, constantly context-switching between meetings. Needs quick thought capture, meeting-linked reminders, and recurring check-ins. Primary pain point: brilliant ideas vanish before they can be written down.

### Persona B — The Organized Student
Age 18–28, managing coursework, exams, side projects, and social life. Needs assignment deadlines, study reminders, and recurring review sessions. Primary pain point: forgetting exam dates or weekly recurring tasks.

### Persona C — The Life Optimizer
Age 30–50, health-conscious, habit-driven, maintains personal development routines. Needs daily habit tracking, health appointment reminders, and journal-style memory capture. Primary pain point: inconsistency in maintaining routines across multiple apps.

---

## 5. Scope

### 5.1 In Scope (V1.0)

- User registration, login, and session management via Supabase Auth
- Memory capture (quick notes, thoughts, voice-to-text placeholder)
- One-time event scheduling with date, time, and notification
- Recurring task management (daily, weekly, monthly, custom intervals)
- Push notifications for events and tasks
- Search and filter across all memory types
- Soft delete with trash/recovery mechanism
- Settings: notifications, theme (light/dark), account management

### 5.2 Out of Scope (Future Releases)

- Collaboration or shared memory spaces
- AI-powered memory suggestions or smart grouping
- iOS platform support
- Calendar integration (Google Calendar, Outlook)
- Widget support for home screen
- Offline-first with full conflict resolution

---

## 6. Technical Architecture

### 6.1 Technology Stack

| Layer | Technology | Purpose |
|---|---|---|
| Mobile Frontend | Flutter (Dart) | Cross-platform UI framework |
| State Management | Riverpod / Bloc | Scalable state architecture |
| Authentication | Supabase Auth | Email/password, OAuth (Google) |
| Database | Supabase (PostgreSQL) | Cloud-hosted relational DB |
| Realtime Sync | Supabase Realtime | Live data subscriptions |
| Local Storage | Hive / SharedPreferences | Offline cache & settings |
| Notifications | flutter_local_notifications | Push & scheduled alerts |
| Navigation | go_router | Declarative routing |
| HTTP Client | Supabase Dart SDK | API communication |

### 6.2 Supabase Database Schema

**Table: users** *(managed by Supabase Auth)*

| Column | Type | Constraint | Description |
|---|---|---|---|
| id | UUID | PK, auto | Supabase Auth user ID |
| email | TEXT | UNIQUE, NOT NULL | User email address |
| display_name | TEXT | NULLABLE | User's display name |
| avatar_url | TEXT | NULLABLE | Profile picture URL |
| created_at | TIMESTAMPTZ | DEFAULT now() | Account creation timestamp |

**Table: memories**

| Column | Type | Constraint | Description |
|---|---|---|---|
| id | UUID | PK, gen_random_uuid() | Unique memory ID |
| user_id | UUID | FK -> users.id | Owner reference |
| content | TEXT | NOT NULL | The memory/thought text |
| tags | TEXT[] | NULLABLE | Array of tag strings |
| is_pinned | BOOLEAN | DEFAULT false | Pinned to top of list |
| is_deleted | BOOLEAN | DEFAULT false | Soft delete flag |
| created_at | TIMESTAMPTZ | DEFAULT now() | Creation timestamp |
| updated_at | TIMESTAMPTZ | DEFAULT now() | Last update timestamp |

**Table: events**

| Column | Type | Constraint | Description |
|---|---|---|---|
| id | UUID | PK | Unique event ID |
| user_id | UUID | FK -> users.id | Owner reference |
| title | TEXT | NOT NULL | Event title |
| description | TEXT | NULLABLE | Event details |
| event_date | TIMESTAMPTZ | NOT NULL | Date and time of event |
| notify_before_min | INT | DEFAULT 30 | Minutes before to notify |
| is_completed | BOOLEAN | DEFAULT false | Completion status |
| is_deleted | BOOLEAN | DEFAULT false | Soft delete flag |
| created_at | TIMESTAMPTZ | DEFAULT now() | Creation timestamp |

**Table: tasks** *(Recurring)*

| Column | Type | Constraint | Description |
|---|---|---|---|
| id | UUID | PK | Unique task ID |
| user_id | UUID | FK -> users.id | Owner reference |
| title | TEXT | NOT NULL | Task title |
| description | TEXT | NULLABLE | Task details |
| recurrence_type | ENUM | NOT NULL | daily \| weekly \| monthly \| custom |
| recurrence_interval | INT | DEFAULT 1 | Interval multiplier |
| recurrence_days | INT[] | NULLABLE | Days of week (0=Sun…6=Sat) |
| start_date | DATE | NOT NULL | Task start date |
| time_of_day | TIME | NULLABLE | Time for notification |
| notify_before_min | INT | DEFAULT 0 | Early notification offset |
| is_active | BOOLEAN | DEFAULT true | Active/paused flag |
| is_deleted | BOOLEAN | DEFAULT false | Soft delete flag |
| created_at | TIMESTAMPTZ | DEFAULT now() | Creation timestamp |

**Table: task_completions**

| Column | Type | Constraint | Description |
|---|---|---|---|
| id | UUID | PK | Unique record ID |
| task_id | UUID | FK -> tasks.id | Parent task reference |
| user_id | UUID | FK -> users.id | Owner reference |
| completed_date | DATE | NOT NULL | Date instance completed |
| completed_at | TIMESTAMPTZ | DEFAULT now() | Exact completion time |
| notes | TEXT | NULLABLE | Optional completion note |

---

## 7. Functional Requirements

### 7.1 User Authentication

Authentication is powered entirely by Supabase Auth with JWT-based session management.

| Req ID | Requirement | Priority |
|---|---|---|
| AUTH-01 | Users can register with email and password | Must Have |
| AUTH-02 | Users can sign in via Google OAuth through Supabase | Should Have |
| AUTH-03 | Users can reset password via email link | Must Have |
| AUTH-04 | JWT sessions auto-refresh; users remain logged in across app restarts | Must Have |
| AUTH-05 | Users can update display name and avatar within the app | Should Have |
| AUTH-06 | Users can sign out, clearing local session tokens | Must Have |
| AUTH-07 | Row-Level Security (RLS) policies enforce data isolation per user | Must Have |

### 7.2 Memory Capture

The memory capture module is the app's core differentiator — it must be reachable within 2 taps from any screen.

- **MEM-01:** Floating action button (FAB) available on all main screens to open quick capture
- **MEM-02:** Rich text memory capture with optional title, tags, and timestamp
- **MEM-03:** Memories displayed in reverse-chronological order on the Home feed
- **MEM-04:** Users can pin memories to the top of the feed
- **MEM-05:** Users can edit any existing memory inline
- **MEM-06:** Soft delete with 30-day recovery from a Trash screen
- **MEM-07:** Tag-based organization with filter by one or multiple tags
- **MEM-08:** Full-text search across all memories (client-side and Supabase FTS)
- **MEM-09:** Share memory content via native Android share sheet

### 7.3 Event Scheduling (One-Time)

- **EVT-01:** Create events with title, optional description, and date/time picker
- **EVT-02:** Set notification lead time: at time, 5 min, 15 min, 30 min, 1 hr, 1 day before
- **EVT-03:** Events appear on a dedicated Calendar/Events tab with day and list views
- **EVT-04:** Mark events as completed; completed events move to a separate section
- **EVT-05:** Edit and delete events with confirmation dialog
- **EVT-06:** Overdue events highlighted with a visual indicator on the list
- **EVT-07:** Events sorted chronologically; past events accessible via scroll

### 7.4 Recurring Task Management

- **TSK-01:** Create tasks with title, description, and recurrence pattern (daily, weekly, monthly, custom)
- **TSK-02:** Weekly tasks allow selection of specific days of the week
- **TSK-03:** Monthly tasks allow selection of specific day of month (e.g., 1st, 15th, last)
- **TSK-04:** Custom tasks allow setting an N-day interval
- **TSK-05:** Each task instance can be marked complete for that specific occurrence
- **TSK-06:** Streak counter tracks consecutive completions for habit motivation
- **TSK-07:** Tasks can be paused/resumed without losing configuration
- **TSK-08:** Completion history is viewable per task (calendar heat map or log)
- **TSK-09:** Scheduled push notifications fire at the configured time of day

### 7.5 Notifications

- **NOT-01:** App requests notification permission on first launch (Android 13+ POST_NOTIFICATIONS)
- **NOT-02:** Local notifications scheduled using flutter_local_notifications
- **NOT-03:** Notification tap deep-links directly to the relevant event or task
- **NOT-04:** Users can manage per-item notification preferences
- **NOT-05:** Global notification quiet hours configurable in Settings
- **NOT-06:** Missed task notifications surfaced as a badge count on the app icon

### 7.6 Search & Discovery

- **SRC-01:** Global search bar accessible from Home and Events tabs
- **SRC-02:** Search queries across memories (content, tags), events (title), and tasks (title)
- **SRC-03:** Results grouped by type (Memories, Events, Tasks) with section headers
- **SRC-04:** Recent searches persisted locally (last 10 terms)
- **SRC-05:** Filter panel supports type filter, date range filter, and tag filter

---

## 8. UX & Screen Specifications

### 8.1 Navigation Architecture

The app uses a bottom navigation bar with 4 primary tabs:

| Tab | Icon | Description |
|---|---|---|
| Home | brain / lightbulb | Memory feed with quick capture FAB |
| Events | calendar | One-time events calendar and list view |
| Tasks | repeat / checklist | Recurring task list with streak view |
| Profile | person | Account settings, notifications, theme, trash |

### 8.2 Key Screens

**Onboarding & Auth**
Splash screen with logo and brand animation → Welcome screen with Sign In / Sign Up CTAs → Registration form (email, password, confirm password, display name) → Login form (email, password, forgot password link) → Google OAuth button → Password reset via email with confirmation screen.

**Home Screen (Memory Feed)**
Pinned memories section at top as horizontally scrollable cards. Chronological feed of all memories with relative timestamps. Memory cards show content preview, tags, and pinned indicator. Swipe left to delete, swipe right to pin/unpin (with undo snackbar). FAB (+) opens full-screen quick capture bottom sheet. Search icon in app bar triggers search overlay.

**Events Screen**
Segmented control toggling between Calendar View and List View. Calendar view shows a month grid with event dots; tap a day to see that day's events. List view groups events by Upcoming / Today / Overdue / Completed. Create event FAB opens an event creation form with date/time picker. Event detail sheet shows title, description, date, notification settings, and complete/delete actions.

**Tasks Screen**
Active task list with today's due tasks highlighted at the top. Each task card shows title, recurrence label, streak count, and a completion checkbox for today. Task detail view provides full configuration, completion history log, and pause/resume toggle. Create task FAB opens a multi-step creation wizard (title → recurrence → time → notifications). Streaks summary banner displayed at the top of the screen.

**Profile & Settings**
User avatar, display name, and email with edit option. Notification settings: global on/off toggle and quiet hours time range. Appearance: Light / Dark / System theme. Data management: export memories (JSON), view trash, clear completed events. Account: change password, sign out, delete account.

---

## 9. Non-Functional Requirements

| Category | Requirement |
|---|---|
| Performance | Cold start time < 2s; screen transitions < 300ms; search results < 500ms |
| Availability | Supabase-backed 99.9% uptime SLA; graceful degradation when offline |
| Scalability | Database indexed on user_id and created_at; pagination for feeds (20 items/page) |
| Security | Supabase RLS on all tables; HTTPS-only; no plaintext credentials stored locally |
| Accessibility | WCAG AA contrast ratios; semantic labels for screen readers (TalkBack) |
| Compatibility | Android 8.0 (API 26) and above; tested on 4.7" to 6.7" screen sizes |
| Data Privacy | GDPR-compliant: data export, right to erasure, consent on sign-up |
| App Size | APK size < 30MB; app bundle < 20MB |
| Battery | Background processes minimized; notification scheduling uses AlarmManager |

---

## 10. Release Roadmap

| Phase | Timeline | Deliverables |
|---|---|---|
| Alpha | Weeks 1–4 | Project setup, Supabase config, Auth flows, Memory CRUD, local state |
| Beta | Weeks 5–8 | Events module, Tasks module, Notifications, Search, UI polish |
| RC 1.0 | Weeks 9–10 | Bug fixes, performance tuning, accessibility review, internal QA |
| V1.0 GA | Week 12 | Public release on Google Play Store, monitoring setup, crash reporting |
| V1.1 | Month 4+ | Voice capture, widget support, export features, iOS exploration |

---

## 11. Risks & Mitigations

| Risk | Severity | Mitigation |
|---|---|---|
| Supabase service outage | High | Cache last-known state locally with Hive; show offline banner with retry |
| Notification delivery unreliable on some OEMs (Xiaomi, OPPO, Huawei) | High | Use exact alarms; guide users to whitelist app in battery settings on first run |
| User churn due to complexity | Medium | Progressive disclosure in onboarding; empty states with clear calls to action |
| Android permissions denial (POST_NOTIFICATIONS) | Medium | Educate users with contextual rationale dialog before system prompt |
| Data migration complexity in future schema changes | Low | Use Supabase migrations from day 1; version migrations in CI pipeline |

---

## 12. Open Questions & Decisions

- Should the app support offline-first mode with full local-first writes and Supabase sync on reconnect? (Adds significant complexity; deferred to V1.1 unless offline usage is validated as a core use case.)
- What is the preferred state management solution: Riverpod (more modern) or Bloc (more structured, team familiarity)? Engineering decision needed before Sprint 1.
- Will voice-to-text memory capture be included in V1.0? Current proposal defers it to V1.1.
- Should task completion history be visualized as a GitHub-style heatmap or a simple log? UX research recommended.
- Will the app support multiple languages at launch? English-only proposed for V1.0.
- What is the data retention policy for deleted items in trash? Proposal: 30 days, then permanently purged.

---

## 13. Appendix

### 13.1 Glossary

- **Memory:** A free-form text entry capturing a thought, idea, or piece of information
- **Event:** A one-time, date-time-bound occurrence with an optional notification
- **Task:** A recurring action with a defined recurrence pattern and scheduled reminder
- **RLS:** Row-Level Security — PostgreSQL feature enforced by Supabase to isolate user data
- **FAB:** Floating Action Button — Material Design primary action button
- **JWT:** JSON Web Token — stateless auth token issued by Supabase Auth
- **Streak:** Consecutive days/occurrences a recurring task has been completed

### 13.2 References

- Supabase Documentation: https://supabase.com/docs
- Flutter Documentation: https://docs.flutter.dev
- Material Design 3 Guidelines: https://m3.material.io
- flutter_local_notifications: https://pub.dev/packages/flutter_local_notifications
- go_router: https://pub.dev/packages/go_router

---

*End of Document — MemoryHub PRD v1.0*