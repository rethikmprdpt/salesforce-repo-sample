import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createOffer from '@salesforce/apex/RetentionOfferService.createOffer';
import getOfferApprovalStatus from '@salesforce/apex/RetentionOfferService.getOfferApprovalStatus';

export default class RetentionOfferApprovalPanel extends LightningElement {
    @api subscriptionId;

    offerId;
    status;
    discountPercent = 10;
    justification = '';
    isSubmitting = false;

    handleDiscountChange(event) {
        this.discountPercent = Number(event.detail.value);
    }

    handleJustificationChange(event) {
        this.justification = event.detail.value;
    }

    get isSubmitDisabled() {
        return this.isSubmitting || !this.subscriptionId || !this.discountPercent;
    }

    async handleSubmit() {
        this.isSubmitting = true;
        try {
            this.offerId = await createOffer({
                subscriptionId: this.subscriptionId,
                discountPercent: this.discountPercent,
                justification: this.justification
            });
            await this.refreshStatus();
        } catch (submitError) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Could not create offer',
                    message: submitError?.body?.message ?? submitError.message,
                    variant: 'error'
                })
            );
        } finally {
            this.isSubmitting = false;
        }
    }

    async refreshStatus() {
        if (!this.offerId) {
            return;
        }
        const offer = await getOfferApprovalStatus({ offerId: this.offerId });
        this.status = offer.Status__c;
    }
}
