import { createElement } from 'lwc';
import RetentionOfferApprovalPanel from 'c/retentionOfferApprovalPanel';
import createOffer from '@salesforce/apex/RetentionOfferService.createOffer';
import getOfferApprovalStatus from '@salesforce/apex/RetentionOfferService.getOfferApprovalStatus';

jest.mock(
    '@salesforce/apex/RetentionOfferService.createOffer',
    () => ({ default: jest.fn() }),
    { virtual: true }
);
jest.mock(
    '@salesforce/apex/RetentionOfferService.getOfferApprovalStatus',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

describe('c-retention-offer-approval-panel', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('disables submit until a subscription id is present', () => {
        const element = createElement('c-retention-offer-approval-panel', { is: RetentionOfferApprovalPanel });
        document.body.appendChild(element);

        const button = element.shadowRoot.querySelector('lightning-button');
        expect(button.disabled).toBe(true);
    });

    it('submits the offer and displays the resulting status', async () => {
        createOffer.mockResolvedValue('a02000000000001');
        getOfferApprovalStatus.mockResolvedValue({ Status__c: 'Pending Approval' });

        const element = createElement('c-retention-offer-approval-panel', { is: RetentionOfferApprovalPanel });
        element.subscriptionId = 'a00000000000001';
        document.body.appendChild(element);

        const button = element.shadowRoot.querySelector('lightning-button');
        button.click();
        await Promise.resolve();
        await Promise.resolve();

        expect(createOffer).toHaveBeenCalledWith(
            expect.objectContaining({ subscriptionId: 'a00000000000001', discountPercent: 10 })
        );
        expect(element.shadowRoot.textContent).toContain('Pending Approval');
    });
});
