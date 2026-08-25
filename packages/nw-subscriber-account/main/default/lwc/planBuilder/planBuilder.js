import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getActivePlans from '@salesforce/apex/SubscriptionService.getActivePlans';
import createSubscription from '@salesforce/apex/SubscriptionService.createSubscription';

const AVAILABLE_ADD_ONS = ['Extra Data', 'Device Protection', 'Streaming Bundle'];

export default class PlanBuilder extends LightningElement {
    @api recordId; // Account Id this plan builder is placed on

    plans = [];
    error;
    selectedPlanId;
    selectedAddOns = [];
    isSubmitting = false;

    addOnOptions = AVAILABLE_ADD_ONS.map((name) => ({ label: name, value: name }));

    @wire(getActivePlans)
    wiredPlans({ data, error }) {
        if (data) {
            this.plans = data.map((plan) => ({
                label: `${plan.Name} (${plan.Plan_Type__c}) — $${plan.Monthly_Price__c}/mo`,
                value: plan.Id
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.plans = [];
        }
    }

    get isSubmitDisabled() {
        return this.isSubmitting || !this.selectedPlanId;
    }

    handlePlanChange(event) {
        this.selectedPlanId = event.detail.value;
    }

    handleAddOnChange(event) {
        this.selectedAddOns = event.detail.value;
    }

    async handleSubmit() {
        this.isSubmitting = true;
        try {
            const subscriptionId = await createSubscription({
                accountId: this.recordId,
                servicePlanId: this.selectedPlanId,
                addOnNames: this.selectedAddOns
            });
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Subscription created',
                    message: `New subscription ${subscriptionId} is pending activation.`,
                    variant: 'success'
                })
            );
            this.selectedPlanId = undefined;
            this.selectedAddOns = [];
        } catch (submitError) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Could not create subscription',
                    message: submitError?.body?.message ?? submitError.message,
                    variant: 'error'
                })
            );
        } finally {
            this.isSubmitting = false;
        }
    }
}
