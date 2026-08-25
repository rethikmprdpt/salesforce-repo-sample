import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import STATUS_FIELD from '@salesforce/schema/WorkOrder.Status';
import REASON_FIELD from '@salesforce/schema/WorkOrder.Truck_Roll_Reason__c';
import CASE_FIELD from '@salesforce/schema/WorkOrder.Related_Case__c';

const FIELDS = [STATUS_FIELD, REASON_FIELD, CASE_FIELD];

export default class WorkOrderTruckRollCard extends LightningElement {
    @api recordId; // WorkOrder Id

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    workOrder;

    get status() {
        return getFieldValue(this.workOrder.data, STATUS_FIELD);
    }

    get truckRollReason() {
        return getFieldValue(this.workOrder.data, REASON_FIELD);
    }

    get relatedCaseId() {
        return getFieldValue(this.workOrder.data, CASE_FIELD);
    }

    get hasData() {
        return Boolean(this.workOrder.data);
    }
}
