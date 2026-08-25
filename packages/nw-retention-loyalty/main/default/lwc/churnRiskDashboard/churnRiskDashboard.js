import { LightningElement, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getAtRiskSubscriptions from '@salesforce/apex/RetentionOfferService.getAtRiskSubscriptions';
import createOffer from '@salesforce/apex/RetentionOfferService.createOffer';

const DEFAULT_MIN_SCORE = 50;

const COLUMNS = [
    { label: 'Account', fieldName: 'accountName' },
    { label: 'Plan', fieldName: 'planName' },
    { label: 'Score', fieldName: 'score', type: 'number' },
    { label: 'Risk Factors', fieldName: 'riskFactors', wrapText: true },
    { type: 'button', typeAttributes: { label: 'Create Offer', name: 'create_offer', variant: 'brand' } }
];

export default class ChurnRiskDashboard extends LightningElement {
    columns = COLUMNS;
    rows = [];
    error;

    @wire(getAtRiskSubscriptions, { minScore: DEFAULT_MIN_SCORE })
    wiredScores({ data, error }) {
        if (data) {
            this.rows = data.map((score) => ({
                id: score.Id,
                subscriptionId: score.Subscription__c,
                accountName: score.Subscription__r?.Account__r?.Name,
                planName: score.Subscription__r?.Service_Plan__r?.Name,
                score: score.Score__c,
                riskFactors: score.Risk_Factors__c
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.rows = [];
        }
    }

    async handleRowAction(event) {
        if (event.detail.action.name !== 'create_offer') {
            return;
        }
        const row = event.detail.row;
        try {
            await createOffer({
                subscriptionId: row.subscriptionId,
                discountPercent: 10,
                justification: `Auto-suggested retention offer for churn score ${row.score}.`
            });
            this.dispatchEvent(
                new ShowToastEvent({ title: 'Retention offer created', message: `Offer created for ${row.accountName}.`, variant: 'success' })
            );
        } catch (createError) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Could not create offer',
                    message: createError?.body?.message ?? createError.message,
                    variant: 'error'
                })
            );
        }
    }
}
