import { LightningElement, api, wire } from 'lwc';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';

const CHANNEL_NAME = '/event/Provisioning_Event__e';

export default class ProvisioningStatusTracker extends LightningElement {
    @api recordId; // Order Id

    status = 'Not Started';
    subscription;
    errorMessage;

    connectedCallback() {
        this.registerErrorListener();
        this.subscribeToProvisioningEvents();
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription, () => {
                this.subscription = undefined;
            });
        }
    }

    subscribeToProvisioningEvents() {
        subscribe(CHANNEL_NAME, -1, (message) => {
            const payload = message?.data?.payload;
            if (payload && payload.Order_Id__c === this.recordId) {
                this.status = payload.New_Status__c;
            }
        }).then((response) => {
            this.subscription = response;
        });
    }

    registerErrorListener() {
        onError((error) => {
            this.errorMessage = 'Unable to subscribe to provisioning status updates.';
            // eslint-disable-next-line no-console
            console.error('empApi error', JSON.stringify(error));
        });
    }
}
