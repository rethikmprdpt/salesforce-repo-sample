import { createElement } from 'lwc';
import CareAgentCockpit from 'c/careAgentCockpit';
import getCaseContext from '@salesforce/apex/CaseCockpitController.getCaseContext';

jest.mock(
    '@salesforce/apex/CaseCockpitController.getCaseContext',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

const MOCK_CONTEXT = {
    caseRecord: { CaseNumber: '00001234', Subject: 'No signal', Status: 'New' },
    subscriptions: [{ Id: 'a00000000000001', Service_Plan__r: { Name: 'Broadband Pro' }, Status__c: 'Active' }],
    milestones: [
        { Id: '00m000000000001', MilestoneType: { Name: 'First Response' }, TargetDate: '2026-08-26', IsCompleted: false }
    ]
};

describe('c-care-agent-cockpit', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renders case details and subscriptions from the wired context', async () => {
        const element = createElement('c-care-agent-cockpit', { is: CareAgentCockpit });
        element.recordId = '500000000000001';
        document.body.appendChild(element);

        getCaseContext.emit(MOCK_CONTEXT);
        await Promise.resolve();

        const paragraphs = element.shadowRoot.querySelectorAll('p');
        expect(paragraphs.length).toBeGreaterThan(0);
        expect(element.shadowRoot.textContent).toContain('Broadband Pro');
    });

    it('shows a fallback message when there are no active subscriptions', async () => {
        const element = createElement('c-care-agent-cockpit', { is: CareAgentCockpit });
        element.recordId = '500000000000001';
        document.body.appendChild(element);

        getCaseContext.emit({ ...MOCK_CONTEXT, subscriptions: [] });
        await Promise.resolve();

        expect(element.shadowRoot.textContent).toContain('No active subscriptions');
    });
});
