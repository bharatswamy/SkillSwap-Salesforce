# SkillSwap – Skill Exchange & Mentorship Platform

A Salesforce-based platform where users can share their skills, request mentorship, manage learning sessions, and provide feedback.

## Project Overview

SkillSwap is a Salesforce portfolio project built to demonstrate practical Salesforce Administration and Development skills.

The platform enables users to:
- Browse available skills and skill offerings.
- Create skill exchange requests.
- Automatically assign providers.
- Accept requests and generate mentorship sessions.
- Track mentorship session progress.
- Submit feedback after completed sessions.
- Monitor application activity through reports and dashboards.

## Technology Stack

- Salesforce Lightning Experience
- Salesforce DX
- Apex
- SOQL and SOSL
- Apex Triggers
- Lightning Web Components (LWC)
- Record-Triggered Flows
- Salesforce Security Model
- Salesforce Reports and Dashboards
- Salesforce CLI
- Git and GitHub

## Application Architecture

### Custom Objects

| Object | API Name | Purpose |
|---|---|---|
| Skill | `Skill__c` | Stores available skills |
| Skill Offering | `Skill_Offering__c` | Stores skills offered by users |
| Exchange Request | `Exchange_Request__c` | Manages mentorship requests |
| Mentorship Session | `Mentorship_Session__c` | Tracks mentorship sessions |
| Feedback | `Feedback__c` | Stores session feedback |

### Key Relationships

- Skill Offering → Skill
- Exchange Request → Skill Offering
- Mentorship Session → Exchange Request
- Feedback → Mentorship Session
- Exchange Request → Requester and Provider (User lookups)
- Feedback → Reviewer and Reviewee (User lookups)

## Key Features

### 1. Skill Browser
- Browse active skill offerings.
- Search skills.
- Filter by category.
- Display loading, error, and empty states.

### 2. Exchange Request Management
- Submit requests for skill offerings.
- Automatically populate Provider from Skill Offering.
- Track request statuses.
- Prevent requester and provider from being the same user.

### 3. Mentorship Session Management
- Automatically create a session when an Exchange Request is accepted.
- Automatically update session status based on scheduled start and end times.
- Calculate session duration using a formula field.

### 4. Feedback Management
- Submit feedback for completed sessions.
- Validate ratings between 1 and 5.
- Prevent reviewer and reviewee from being the same user.

## Lightning Web Components

Five custom LWC components were developed:

| Component | Description |
|---|---|
| `skillBrowser` | Browse, search and filter skill offerings |
| `exchangeRequestForm` | Submit skill exchange requests |
| `myExchangeRequests` | View current user's exchange requests |
| `myMentorshipSessions` | View relevant mentorship sessions |
| `feedbackForm` | Submit mentorship feedback |

## Apex Development

The project includes:

- `SkillSwapService` – Business data retrieval using SOQL and SOSL.
- `ExchangeRequestTrigger` – Handles Exchange Request events.
- `ExchangeRequestTriggerHandler` – Handles request sharing and automatic session creation.
- `MentorshipSessionTrigger` – Handles mentorship session sharing.
- `FeedbackTrigger` – Handles feedback sharing.
- `SkillSwapSharingService` – Manages participant record sharing.

Apex uses sharing-aware design and user-mode queries where appropriate.

## Automation – Salesforce Flows

Three record-triggered Flows:

1. **Populate Provider from Skill Offering**
   - Automatically populates Provider when an Exchange Request is created.

2. **Exchange Request Status Automation**
   - Updates related sessions when an Exchange Request is cancelled or completed.

3. **Mentorship Session Automation**
   - Updates session status based on scheduled start and end times.

## Security Implementation

- Private organization-wide defaults for Exchange Requests, Mentorship Sessions and Feedback.
- Public Read Only internal access for Skills and Skill Offerings.
- Custom Permission Set: `SkillSwap User Access`.
- Object-level permissions and field-level security.
- Apex sharing service for participant access.
- Profile-level restrictions verified with a non-administrator user.

## Reports and Dashboard

Four reports were created:

1. SkillSwap - Skill Offering Overview
2. SkillSwap - Exchange Request Status
3. SkillSwap - Mentorship Session Overview
4. SkillSwap - Feedback & Rating Overview

Dashboard: **SkillSwap Admin Dashboard**

## Testing Results

Latest full local test run:

- Tests executed: 15
- Passed: 15
- Failed: 0
- Org-wide Apex code coverage: 96%

Core Apex classes and triggers have been tested.

The application was also tested using a non-administrator user and through the end-to-end business workflow.

## End-to-End Workflow

1. User browses available skills.
2. User submits an Exchange Request.
3. Provider is populated automatically.
4. Provider accepts the request.
5. Mentorship Session is automatically created.
6. Session status changes to In Progress and then Completed.
7. User submits feedback.
8. Reports and dashboard display application data.

## Project Structure

```text
SkillSwap/
├── force-app/
│   └── main/
│       └── default/
│           ├── applications/
│           ├── classes/
│           ├── flexipages/
│           ├── flows/
│           ├── layouts/
│           ├── lwc/
│           ├── objects/
│           ├── permissionsets/
│           ├── tabs/
│           └── triggers/
├── manifest/
│   └── package.xml
├── .gitignore
├── sfdx-project.json
└── README.md
```

## Setup and Development

### Prerequisites
- Salesforce CLI
- VS Code
- Salesforce Extension Pack
- Salesforce Developer Edition org
- Git

### Authorize Salesforce Org

```bash
sf org login web
```

### Check Authorized Orgs

```bash
sf org list
```

### Deploy Source

```bash
sf project deploy start --source-dir force-app/main/default --target-org YOUR_ORG_ALIAS
```

### Run Apex Tests

```bash
sf apex run test --test-level RunLocalTests --code-coverage --target-org YOUR_ORG_ALIAS --wait 30
```

### Validate Deployment Without Deploying

```bash
sf project deploy start --source-dir force