
import { LightningElement, wire } from 'lwc';
import { createRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/user/Id';

import getActiveSkillOfferings
    from '@salesforce/apex/SkillSwapService.getActiveSkillOfferings';

const FIELDS = {
    skillOffering: 'Skill_Offering__c',
    requester: 'Requester__c',
    message: 'Message__c',
    requestedDate: 'Requested_Date__c',
    status: 'Status__c'
};

export default class ExchangeRequestForm extends LightningElement {
    offeringOptions = [];
    selectedOffering = '';
    requestMessage = '';

    isLoading = true;
    isSubmitting = false;
    errorMessage;

    @wire(getActiveSkillOfferings)
    wiredOfferings({ data, error }) {
        this.isLoading = false;

        if (data) {
            this.offeringOptions = data.map(item => ({
                label: `${item.Skill__r?.Name || 'Skill'} - ${item.Proficiency_Level__c} - ${item.Owner?.Name || 'Provider'}`,
                value: item.Id
            }));

            this.errorMessage = undefined;
        } else if (error) {
            this.offeringOptions = [];
            this.errorMessage =
                error.body?.message || 'Unable to load skill offerings.';
        }
    }

    handleOfferingChange(event) {
        this.selectedOffering = event.detail.value;
    }

    handleMessageChange(event) {
        this.requestMessage = event.detail.value;
    }

    get hasOfferings() {
        return this.offeringOptions.length > 0;
    }

    get isSubmitDisabled() {
        return this.isSubmitting ||
            this.isLoading ||
            !this.hasOfferings;
    }

    async handleSubmit() {
        const inputs = [
            ...this.template.querySelectorAll(
                'lightning-combobox, lightning-textarea'
            )
        ];

        const isValid = inputs.reduce((valid, input) => {
            input.reportValidity();
            return valid && input.checkValidity();
        }, true);

        if (!isValid) {
            return;
        }

        this.isSubmitting = true;

        const fields = {
            [FIELDS.skillOffering]: this.selectedOffering,
            [FIELDS.requester]: USER_ID,
            [FIELDS.message]: this.requestMessage,
            [FIELDS.requestedDate]: new Date().toISOString(),
            [FIELDS.status]: 'Pending'
        };

        try {
            const result = await createRecord({
                apiName: 'Exchange_Request__c',
                fields
            });

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Request Submitted',
                    message: `Your Exchange Request ${result.id} has been created.`,
                    variant: 'success'
                })
            );

            this.selectedOffering = '';
            this.requestMessage = '';

        } catch (error) {
            const message =
                error.body?.output?.errors?.[0]?.message ||
                error.body?.message ||
                'Unable to submit your request.';

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Submission Failed',
                    message,
                    variant: 'error',
                    mode: 'sticky'
                })
            );
        } finally {
            this.isSubmitting = false;
        }
    }
}
