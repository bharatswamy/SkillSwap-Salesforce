
import { LightningElement, wire } from 'lwc';

import USER_ID from '@salesforce/user/Id';

import getCompletedSessionsForFeedback
    from '@salesforce/apex/SkillSwapService.getCompletedSessionsForFeedback';

import { createRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';

import FEEDBACK_OBJECT from '@salesforce/schema/Feedback__c';
import SESSION_FIELD from '@salesforce/schema/Feedback__c.Mentorship_Session__c';
import REVIEWER_FIELD from '@salesforce/schema/Feedback__c.Reviewer__c';
import REVIEWEE_FIELD from '@salesforce/schema/Feedback__c.Reviewee__c';
import RATING_FIELD from '@salesforce/schema/Feedback__c.Rating__c';
import COMMENTS_FIELD from '@salesforce/schema/Feedback__c.Comments__c';

export default class FeedbackForm extends LightningElement {

    sessions = [];
    sessionOptions = [];

    selectedSessionId = '';
    rating = '';
    comments = '';

    isLoading = true;
    isSubmitting = false;

    errorMessage;
    successMessage;

    wiredSessionsResult;

    ratingOptions = [
        { label: '1 - Poor', value: '1' },
        { label: '2 - Fair', value: '2' },
        { label: '3 - Good', value: '3' },
        { label: '4 - Very Good', value: '4' },
        { label: '5 - Excellent', value: '5' }
    ];

    @wire(getCompletedSessionsForFeedback)
    wiredSessions(result) {

        this.wiredSessionsResult = result;

        const { data, error } = result;

        if (data) {

            this.sessions = data;

            this.sessionOptions = data.map(session => {

                const skillName =
                    session.Exchange_Request__r
                        ?.Skill_Offering__r
                        ?.Skill__r
                        ?.Name || 'Skill';

                return {
                    label: `${session.Name} - ${skillName}`,
                    value: session.Id
                };
            });

            this.errorMessage = undefined;
            this.isLoading = false;

        } else if (error) {

            this.sessions = [];
            this.sessionOptions = [];

            this.errorMessage =
                error.body?.message ||
                'Unable to load completed sessions.';

            this.isLoading = false;
        }
    }

    get hasSessions() {
        return this.sessions.length > 0;
    }

    handleSessionChange(event) {
        this.selectedSessionId = event.detail.value;
    }

    handleRatingChange(event) {
        this.rating = event.detail.value;
    }

    handleCommentsChange(event) {
        this.comments = event.detail.value;
    }

    async handleSubmit() {

        this.successMessage = undefined;
        this.errorMessage = undefined;

        if (
            !this.selectedSessionId ||
            !this.rating ||
            !this.comments.trim()
        ) {
            this.errorMessage =
                'Please select a session, rating and enter comments.';
            return;
        }

        const selectedSession = this.sessions.find(
            session => session.Id === this.selectedSessionId
        );

        if (!selectedSession) {
            this.errorMessage = 'Selected session is unavailable.';
            return;
        }

        const requesterId =
            selectedSession.Exchange_Request__r.Requester__c;

        const providerId =
            selectedSession.Exchange_Request__r.Provider__c;

        const revieweeId =
            requesterId === USER_ID ? providerId : requesterId;

        if (!revieweeId || revieweeId === USER_ID) {
            this.errorMessage =
                'Unable to identify the other participant.';
            return;
        }

        this.isSubmitting = true;

        const fields = {};

        fields[SESSION_FIELD.fieldApiName] =
            this.selectedSessionId;

        fields[REVIEWER_FIELD.fieldApiName] = USER_ID;

        fields[REVIEWEE_FIELD.fieldApiName] = revieweeId;

        fields[RATING_FIELD.fieldApiName] =
            Number(this.rating);

        fields[COMMENTS_FIELD.fieldApiName] =
            this.comments.trim();

        const recordInput = {
            apiName: FEEDBACK_OBJECT.objectApiName,
            fields
        };

        try {

            await createRecord(recordInput);

            this.successMessage =
                'Feedback submitted successfully!';

            this.selectedSessionId = '';
            this.rating = '';
            this.comments = '';

            await refreshApex(this.wiredSessionsResult);

        } catch (error) {

            this.errorMessage =
                error.body?.message ||
                'Unable to submit feedback.';

        } finally {

            this.isSubmitting = false;
        }
    }
}
