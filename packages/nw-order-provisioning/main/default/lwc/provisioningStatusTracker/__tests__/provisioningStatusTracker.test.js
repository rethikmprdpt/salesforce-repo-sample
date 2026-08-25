import { createElement } from 'lwc';
import ProvisioningStatusTracker from 'c/provisioningStatusTracker';
import { subscribe, unsubscribe } from 'lightning/empApi';

jest.mock(
    'lightning/empApi',
    () => ({
        subscribe: jest.fn(() => Promise.resolve({ channel: '/event/Provisioning_Event__e', id: 1 })),
        unsubscribe: jest.fn((sub, callback) => callback && callback()),
        onError: jest.fn()
    }),
    { virtual: true }
);

describe('c-provisioning-status-tracker', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('subscribes to the Provisioning_Event__e channel on connect', () => {
        const element = createElement('c-provisioning-status-tracker', { is: ProvisioningStatusTracker });
        element.recordId = '801000000000001';
        document.body.appendChild(element);

        expect(subscribe).toHaveBeenCalledWith('/event/Provisioning_Event__e', -1, expect.any(Function));
    });

    it('updates the displayed status when a matching event arrives', async () => {
        let capturedCallback;
        subscribe.mockImplementation((channel, replayId, callback) => {
            capturedCallback = callback;
            return Promise.resolve({ channel, id: 1 });
        });

        const element = createElement('c-provisioning-status-tracker', { is: ProvisioningStatusTracker });
        element.recordId = '801000000000001';
        document.body.appendChild(element);
        await Promise.resolve();

        capturedCallback({ data: { payload: { Order_Id__c: '801000000000001', New_Status__c: 'Provisioned' } } });
        await Promise.resolve();

        const badge = element.shadowRoot.querySelector('lightning-badge');
        expect(badge.label).toBe('Provisioned');
    });

    it('unsubscribes on disconnect', async () => {
        const element = createElement('c-provisioning-status-tracker', { is: ProvisioningStatusTracker });
        element.recordId = '801000000000001';
        document.body.appendChild(element);
        await Promise.resolve();

        document.body.removeChild(element);
        expect(unsubscribe).toHaveBeenCalled();
    });
});
