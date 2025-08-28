# SPEC-001-Expense-Tracker

## Background

Companies under the IYF umbrella need a lightweight, secure mobile-first expense tracker. Multiple projects exist under the IYF head (IYF itself is also a project). Every person in the organisation can log expenses for one or more assigned projects. IYF Head can create projects and view all projects; Admin manages system-level settings. Expenses immediately deduct from a project's corpus. Reimbursement is optional and tracked separately.

---

## Requirements

**Must Have (M)**

* RBAC with base "user" capability + elevated roles: account\_manager, project\_manager, iyf\_head, admin.
* Multi-project support; IYF is a project too; IYF Head can create new projects.
* Expense capture with fields: title, amount, category, tag, isReimbursable (default: false), reimbursementStatus (pending/reimbursed/rejected), details (optional), modeOfPayment, date, haveBill (bool), billImageUrl (Cloudinary).
* Corpus (budget) per project; each expense immediately deducts from corpus.
* Cloudinary integration for receipt images.
* Weekly & monthly analytics per project and global (for IYF Head).
* Low-corpus alerts (configurable threshold) via FCM.

**Should Have (S)**

* Export reports (CSV / PDF).
* Filters & search (date range, category, tag, amount, modeOf-payment).

**Could Have (C)**

* Offline support with sync and conflict resolution.
* Multi-currency with rates cache.

**Won't Have (W) — MVP**

* Bank account auto-sync or payroll integration.

---

## Method

### High-level architecture

```plantuml
@startuml
actor "All Users (base)" as U
actor "Account Manager" as AM
actor "Project Manager" as PM
actor "IYF Head" as H
actor "Admin" as A

rectangle "Flutter Mobile App (iOS/Android)" {
  U --> (Login via Firebase Auth)
  U --> (Create Expense)
  AM --> (Manage Reimbursements)
  PM --> (View Project Analytics)
  H --> (Create Project / View All)
  A --> (Manage Users & Roles)
}

rectangle "Firebase (Serverless)" {
  (Firebase Auth)
  (Cloud Firestore)
  (Cloud Functions)
  (Firebase Cloud Messaging)
  (Cloud Storage — optional)
}

rectangle "Cloudinary" as C {
  (Store Receipt Images)
}

U --> C : Upload bill image (direct from app or via signed upload)
C --> CloudFirestore : returns billImageUrl stored in expense doc

Cloud Functions --> Cloud Firestore : On expense.create -> deduct corpus, write analytics, emit alert if needed
Cloud Functions --> FCM : send notifications

@enduml
```

### Data model (Firestore)

**projects /{projectId}**

```json
{
  "name": "IYF Head",
  "corpus": 100000.00,
  "threshold": 10000.00,
  "createdBy": "user_001",
  "createdAt": "2025-08-11T...Z"
}
```

**users /{userId}**

```json
{
  "name": "Jane Doe",
  "email": "jane@iyf.org",
  "roles": ["user","project_manager"],
  "projectIds": ["proj_001","proj_002"],
  "createdAt": "..."
}
```

**expenses /{expenseId}**

```json
{
  "projectId":"proj_001",
  "userId":"user_001",
  "title":"Team Lunch",
  "amount":1200.50,
  "category":"Food",
  "tag":"Team Building",
  "isReimbursable":true,
  "reimbursementStatus":"pending", // only when reimbursable
  "details":"...",
  "modeOfPayment":"Credit Card",
  "date":"2025-08-11T12:30:00Z",
  "haveBill":true,
  "billImageUrl":"https://res.cloudinary.com/...",
  "createdAt":"..."
}
```

**analytics /{projectId}/summaries/{period}** (weekly/monthly) cached for dashboard performance.

---

## Workflows

1. **Add Expense (all users)**

   * App uploads bill image to Cloudinary (signed upload preferred) -> receives `billImageUrl`.
   * App writes `expenses` doc to Firestore.
   * Cloud Function `onExpenseCreate` triggers:

     * Atomically decrement `projects/{projectId}.corpus` using transaction.
     * Append a line to `projects/{projectId}/ledger` (history) for audit.
     * Recompute lightweight aggregates (daily/weekly/monthly) or enqueue background job for heavy aggregates.
     * If corpus < threshold, send FCM alert to project manager & IYF Head.

2. **Reimbursement (if isReimbursable = true)**

   * Account Manager views reimbursable expenses (filter by projectIds + role).
   * Account Manager marks `reimbursementStatus` → `reimbursed` or `rejected` (with comment).
   * Cloud Function `onReimbursementUpdate` can write to ledger and notify user.

3. **Project Creation (IYF Head)**

   * IYF Head uses app/admin panel -> creates `projects` doc with initial corpus & threshold.
   * Admin roles can assign project managers and account managers by updating `users` docs.

---

## Implementation

### Firebase services

* **Auth**: Email/SSO login (OIDC/GSuite). Store minimal custom claims if needed but prefer role in `users` collection + security rules.
* **Firestore**: Primary datastore (projects, users, expenses, analytics, ledger).
* **Cloud Functions**: Node.js functions for triggers (expense create, reimbursement update), scheduled aggregation (cron) for weekly/monthly analytics.
* **FCM**: Push alerts for low corpus and reimbursement actions.

### Cloudinary

* Use signed uploads from device for security. Store returned URL in expense doc. Keep public id & version for future deletions.

### Flutter packages (suggested)

* firebase\_core, firebase\_auth, cloud\_firestore, firebase\_messaging, firebase\_functions
* dio / http for Cloudinary signed upload (or use cloudinary\_flutter)
* provider / riverpod / bloc for state management
* flutter\_secure\_storage for tokens
* intl & charts\_flutter for analytics display

### Security rules (high level)

* All authenticated users can `create` expenses if `request.auth.uid == resource.data.userId` and `projectId` in their `users` doc projectIds.
* Read rules:

  * Users can read expenses for projects in their `projectIds`.
  * Project Managers can read all expenses for their `projectIds`.
  * IYF Head role (check users doc) can read all projects.
* Write rules for reimbursements restricted to account\_manager role.

### Transactions & Concurrency

* Use Firestore transactions to decrement corpus and write ledger atomically.
* Prevent negative corpus by validating `corpus >= amount` inside the transaction; allow negative depending on business rule but still alert.

---

## Milestones (MVP-oriented)

1. Auth + user management + role model (Admin panel simple web UI). (Week 1)
2. Expense create flow + Cloudinary upload + corpus deduction (Week 2)
3. Reimbursement workflow + account manager actions (Week 3)
4. Analytics aggregation (scheduled CF) + dashboards (Week 4)
5. Alerts, exports, polish + QA (Week 5)

---

## Gathering Results

* Validate: corpus correctness vs. ledger across a sample dataset (unit tests + integration tests).
* KPIs: time-to-add-expense, number of sync conflicts (if offline enabled), alert accuracy (false positives on threshold), and user adoption metrics.
* Post-launch: schedule 2-week and 6-week audits to check ledger integrity and analytics accuracy.

---

## Need Professional Help in Developing Your Architecture?

Please contact me at [https://sammuti.com](https://sammuti.com) :)
