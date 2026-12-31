# SkillSwap – Experience Cloud Setup

## 1. Overview

SkillSwap Community is the external user portal for the SkillSwap – Skill Exchange & Mentorship Platform.

It allows external users to browse available skills, submit exchange requests, view their mentorship sessions, and submit feedback.

## 2. Experience Cloud Configuration

- Site Name: SkillSwap Community
- Template: Build Your Own (LWR)
- URL Suffix: skillswapcommunity
- Domain: orgfarm-460c8381b9-dev-ed.develop.my.site.com
- Site Status: Published

## 3. Portal Pages

The following pages are configured:

1. Home
2. Browse Skills
3. My Requests
4. My Sessions
5. Feedback

## 4. Lightning Web Components

The portal uses these SkillSwap components:

- skillBrowser
- exchangeRequestForm
- myExchangeRequests
- myMentorshipSessions
- feedbackForm

## 5. External User Access

- External user created using a Contact record.
- User License: Customer Community Plus Login
- Profile: Customer Community Plus Login User
- Permission Set: SkillSwap Community User Access
- External profile and permission set added to site membership.

## 6. Security Configuration

The external user receives only the required object permissions.

- Skill: Read
- Skill Offering: Read, Create, Edit
- Exchange Request: Read, Create, Edit
- Mentorship Session: Read
- Feedback: Read, Create

Delete, View All, and Modify All permissions are not granted.

Field-level security and Apex class access are configured according to portal requirements.

## 7. Testing

The published portal and external user access were tested.

Test areas:

- External user login
- Browse Skills page
- Skill search and category filtering
- Exchange Request submission
- My Requests page
- My Sessions page
- Feedback submission
- Access restrictions for private records

## 8. Result

SkillSwap Community has been published and is available for external user access.

Experience Cloud Foundation is completed as part of Level 3 – Professional & Enterprise Extensions.
