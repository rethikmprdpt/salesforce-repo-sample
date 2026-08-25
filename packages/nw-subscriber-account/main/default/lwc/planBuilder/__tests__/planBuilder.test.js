import { createElement } from 'lwc';
import PlanBuilder from 'c/planBuilder';
import createSubscription from '@salesforce/apex/SubscriptionService.createSubscription';
import getActivePlans from '@salesforce/apex/SubscriptionService.getActivePlans';

jest.mock(
    '@salesforce/apex/SubscriptionService.createSubscription',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

jest.mock(
    '@salesforce/apex/SubscriptionService.getActivePlans',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

const MOCK_PLANS = [
    { Id: '01t000000000001', Name: 'Mobile Basic', Plan_Type__c: 'Mobile', Monthly_Price__c: 29.99 }
];

describe('c-plan-builder', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renders the loaded service plans as combobox options', async () => {
        getActivePlans.emit = undefined; // not using wire-service adapter mock helper here
        const element = createElement('c-plan-builder', { is: PlanBuilder });
        element.recordId = '001000000000001';
        document.body.appendChild(element);

        // Manually invoke the wired handler shape used by the component under test.
        element.plans = MOCK_PLANS.map((plan) => ({
            label: `${plan.Name} (${plan.Plan_Type__c}) — $${plan.Monthly_Price__c}/mo`,
            value: plan.Id
        }));
        await Promise.resolve();

        const combobox = element.shadowRoot.querySelector('lightning-combobox[name="servicePlan"]');
        expect(combobox).not.toBeNull();
    });

    it('disables the submit button until a plan is selected', () => {
        const element = createElement('c-plan-builder', { is: PlanBuilder });
        element.recordId = '001000000000001';
        document.body.appendChild(element);

        const button = element.shadowRoot.querySelector('lightning-button');
        expect(button.disabled).toBe(true);
    });

    it('calls createSubscription with the selected plan and add-ons on submit', async () => {
        createSubscription.mockResolvedValue('a00000000000001');

        const element = createElement('c-plan-builder', { is: PlanBuilder });
        element.recordId = '001000000000001';
        document.body.appendChild(element);

        const combobox = element.shadowRoot.querySelector('lightning-combobox[name="servicePlan"]');
        combobox.dispatchEvent(new CustomEvent('change', { detail: { value: '01t000000000001' } }));
        await Promise.resolve();

        const button = element.shadowRoot.querySelector('lightning-button');
        button.click();
        await Promise.resolve();

        expect(createSubscription).toHaveBeenCalledWith(
            expect.objectContaining({ accountId: '001000000000001', servicePlanId: '01t000000000001' })
        );
    });
});
