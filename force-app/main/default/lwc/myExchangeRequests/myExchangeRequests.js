
import { LightningElement, wire } from 'lwc';
import getMyExchangeRequests
    from '@salesforce/apex/SkillSwapService.getMyExchangeRequests';
import { refreshApex } from '@salesforce/apex';

export default class MyExchangeRequests extends LightningElement {

    requests = [];
    isLoading = true;
    errorMessage;

    wiredRequestsResult;

    @wire(getMyExchangeRequests)
    wiredRequests(result) {

        this.wiredRequestsResult = result;

        const { data, error } = result;

        if (data) {

            this.requests = data.map(item => {

                let statusClass = 'status-default';

                if (item.Status__c === 'Accepted') {
                    statusClass = 'status-accepted';
                } else if (item.Status__c === 'Pending') {
                    statusClass = 'status-pending';
                } else if (item.Status__c === 'Rejected') {
                    statusClass = 'status-rejected';
                } else if (item.Status__c === 'Completed') {
                    statusClass = 'status-completed';
                } else if (item.Status__c === 'Cancelled') {
                    statusClass = 'status-cancelled';
                }

                return {
                    id: item.Id,
                    requestNumber: item.Name,
                    skillName:
                        item.Skill_Offering__r?.Skill__r?.Name ||
                        item.Skill_Offering__r?.Name ||
                        'Skill',
                    providerName:
                        item.Provider__r?.Name || 'Not Available',
                    status: item.Status__c,
                    statusClass,
                    requestedDate: item.Requested_Date__c,
                    message: item.Message__c
                };
            });

            this.errorMessage = undefined;
            this.isLoading = false;

        } else if (error) {

            this.requests = [];
            this.errorMessage =
                error.body?.message ||
                'Unable to load your exchange requests.';

            this.isLoading = false;
        }
    }

    get hasRequests() {
        return this.requests.length > 0;
    }

    get showEmptyState() {
        return !this.isLoading &&
            !this.errorMessage &&
            this.requests.length === 0;
    }

    async handleRefresh() {

        if (!this.wiredRequestsResult) {
            return;
        }

        this.isLoading = true;

        try {
            await refreshApex(this.wiredRequestsResult);
        } catch (error) {
            this.errorMessage =
                error.body?.message ||
                'Unable to refresh requests.';
        } finally {
            this.isLoading = false;
        }
    }
}
