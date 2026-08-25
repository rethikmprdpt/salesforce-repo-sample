import { LightningElement, api, wire } from 'lwc';
import getCaseContext from '@salesforce/apex/CaseCockpitController.getCaseContext';

export default class CareAgentCockpit extends LightningElement {
    @api recordId; // Case Id

    caseRecord;
    subscriptions = [];
    milestones = [];
    error;

    @wire(getCaseContext, { caseId: '$recordId' })
    wiredContext({ data, error }) {
        if (data) {
            this.caseRecord = data.caseRecord;
            this.subscriptions = data.subscriptions || [];
            this.milestones = data.milestones || [];
            this.error = undefined;
        } else if (error) {
            this.error = error;
        }
    }

    get hasSubscriptions() {
        return this.subscriptions.length > 0;
    }

    get hasMilestones() {
        return this.milestones.length > 0;
    }
}
