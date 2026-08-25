import { LightningElement, api, wire } from 'lwc';
import getSubscriptionTimeline from '@salesforce/apex/SubscriptionSelector.getSubscriptionTimeline';

export default class SubscriptionTimeline extends LightningElement {
    @api recordId; // Account Id

    subscriptions = [];
    error;

    @wire(getSubscriptionTimeline, { accountId: '$recordId' })
    wiredTimeline({ data, error }) {
        if (data) {
            this.subscriptions = data.map((sub) => ({
                id: sub.Id,
                planName: sub.Service_Plan__r?.Name,
                status: sub.Status__c,
                startDate: sub.Start_Date__c,
                endDate: sub.End_Date__c,
                monthlyPrice: sub.Monthly_Price__c
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.subscriptions = [];
        }
    }

    get hasSubscriptions() {
        return this.subscriptions.length > 0;
    }
}
