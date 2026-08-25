import { createElement } from 'lwc';
import WorkOrderTruckRollCard from 'c/workOrderTruckRollCard';
import { getRecord } from 'lightning/uiRecordApi';

jest.mock('lightning/uiRecordApi', () => {
    const actual = jest.requireActual('lightning/uiRecordApi');
    return {
        ...actual,
        getRecord: jest.fn()
    };
});

describe('c-work-order-truck-roll-card', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('shows a loading state before the record wire resolves', () => {
        const element = createElement('c-work-order-truck-roll-card', { is: WorkOrderTruckRollCard });
        element.recordId = '0WO000000000001';
        document.body.appendChild(element);

        expect(element.shadowRoot.textContent).toContain('Loading truck roll details');
    });
});
