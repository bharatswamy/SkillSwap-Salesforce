
import { LightningElement, wire } from 'lwc';

import getMyMentorshipSessions
    from '@salesforce/apex/SkillSwapService.getMyMentorshipSessions';

import { refreshApex } from '@salesforce/apex';

export default class MyMentorshipSessions extends LightningElement {

    sessions = [];
    isLoading = true;
    errorMessage;

    wiredSessionsResult;

    @wire(getMyMentorshipSessions)
    wiredSessions(result) {

        this.wiredSessionsResult = result;

        const { data, error } = result;

        if (data) {

            this.sessions = data.map(item => {

                let statusClass = 'status-default';

                if (item.Status__c === 'Scheduled') {
                    statusClass = 'status-scheduled';
                } else if (item.Status__c === 'In Progress') {
                    statusClass = 'status-progress';
                } else if (item.Status__c === 'Completed') {
                    statusClass = 'status-completed';
                } else if (item.Status__c === 'Cancelled') {
                    statusClass = 'status-cancelled';
                } else if (item.Status__c === 'No Show') {
                    statusClass = 'status-no-show';
                }

                return {
                    id: item.Id,
                    sessionNumber: item.Name,

                    requestNumber:
                        item.Exchange_Request__r?.Name ||
                        'Not Available',

                    skillName:
                        item.Exchange_Request__r
                            ?.Skill_Offering__r
                            ?.Skill__r
                            ?.Name ||
                        'Skill',

                    requesterName:
                        item.Exchange_Request__r
                            ?.Requester__r
                            ?.Name ||
                        'Not Available',

                    providerName:
                        item.Exchange_Request__r
                            ?.Provider__r
                            ?.Name ||
                        'Not Available',

                    startDate: item.Start_Date_Time__c,
                    endDate: item.End_Date_Time__c,

                    duration:
                        item.Session_Duration_Hours__c ?? 0,

                    status: item.Status__c,
                    statusClass
                };
            });

            this.errorMessage = undefined;
            this.isLoading = false;

        } else if (error) {

            this.sessions = [];

            this.errorMessage =
                error.body?.message ||
                'Unable to load mentorship sessions.';

            this.isLoading = false;
        }
    }

    get hasSessions() {
        return this.sessions.length > 0;
    }

    async handleRefresh() {

        if (!this.wiredSessionsResult) {
            return;
        }

        this.isLoading = true;

        try {

            await refreshApex(this.wiredSessionsResult);

        } catch (error) {

            this.errorMessage =
                error.body?.message ||
                'Unable to refresh mentorship sessions.';

        } finally {

            this.isLoading = false;
        }
    }
}
