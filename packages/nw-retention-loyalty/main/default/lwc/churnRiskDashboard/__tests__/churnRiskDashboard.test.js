import { createElement } from 'lwc';
import ChurnRiskDashboard from 'c/churnRiskDashboard';
import createOffer from '@salesforce/apex/RetentionOfferService.createOffer';

jest.mock(
    '@salesforce/apex/RetentionOfferService.getAtRiskSubscriptions',
    () => ({ default: jest.fn() }),
    { virtual: true }
);
jest.mock(
    '@salesforce/apex/RetentionOfferService.createOffer',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

describe('c-churn-risk-dashboard', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renders the wired at-risk subscriptions in the datatable', async () => {
        const element = createElement('c-churn-risk-dashboard', { is: ChurnRiskDashboard });
        document.body.appendChild(element);

        element.rows = [
            { id: 'a01000000000001', subscriptionId: 'a00000000000001', accountName: 'Rivera Family', planName: 'Broadband Pro', score: 75, riskFactors: '2 open cases' }
        ];
        await Promise.resolve();

        const datatable = element.shadowRoot.querySelector('lightning-datatable');
        expect(datatable.data).toHaveLength(1);
    });

    it('calls createOffer when the row action fires', async () => {
        createOffer.mockResolvedValue('a02000000000001');

        const element = createElement('c-churn-risk-dashboard', { is: ChurnRiskDashboard });
        document.body.appendChild(element);

        const datatable = element.shadowRoot.querySelector('lightning-datatable');
        datatable.dispatchEvent(
            new CustomEvent('rowaction', {
                detail: {
                    action: { name: 'create_offer' },
                    row: { subscriptionId: 'a00000000000001', accountName: 'Rivera Family', score: 75 }
                }
            })
        );
        await Promise.resolve();

        expect(createOffer).toHaveBeenCalledWith(
            expect.objectContaining({ subscriptionId: 'a00000000000001', discountPercent: 10 })
        );
    });
});
