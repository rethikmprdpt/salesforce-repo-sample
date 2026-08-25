import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import OUTAGE_STATUS_FIELD from '@salesforce/schema/Case.Related_Outage__r.Status__c';
import OUTAGE_AREA_FIELD from '@salesforce/schema/Case.Related_Outage__r.Affected_Area__c';

const FIELDS = [OUTAGE_STATUS_FIELD, OUTAGE_AREA_FIELD];

export default class ServiceOutageBanner extends LightningElement {
    @api recordId; // Case Id

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    caseRecord;

    get outageStatus() {
        return getFieldValue(this.caseRecord.data, OUTAGE_STATUS_FIELD);
    }

    get outageArea() {
        return getFieldValue(this.caseRecord.data, OUTAGE_AREA_FIELD);
    }

    get showBanner() {
        return Boolean(this.outageStatus) && this.outageStatus !== 'Resolved';
    }
}
