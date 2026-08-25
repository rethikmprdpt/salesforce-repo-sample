# Data Loader Field Mappings

Mappings for the CSVs in `data/sample-csv/`. Load in this order — each file's lookups resolve
against records already loaded by the prior file.

## 1. accounts.csv → Account

| CSV Column | Salesforce Field | Notes |
|---|---|---|
| External_Account_Id | `External_Account_Id__c` | External ID — also the join key `subscriptions.csv` and `sample_cases.csv` use. |
| Name | `Name` | |
| Record_Type | `RecordTypeId` | Data Loader "Use External ID" mapping against the RecordType's `DeveloperName` (`Household` or `Business`). |
| Billing_City | `BillingCity` | |
| Billing_State | `BillingState` | |
| Industry | `Industry` | Only populated for a couple of Business rows — drives `AccountTriggerHandler`'s Household/Business record-type default heuristic if `Record_Type` were left blank (it isn't, in this sample, but the column is included so the heuristic can be demoed separately). |

## 2. service_plans.csv → Service_Plan__c

| CSV Column | Salesforce Field | Notes |
|---|---|---|
| External_Plan_Id | *(not stored — Service_Plan__c has no external ID field)* | Used only as the join key from `subscriptions.csv`; map it to `Name` via a Data Loader "related record by Name" lookup, or add a temporary external ID field if a repeatable automated load is needed. |
| Name | `Name` | |
| Plan_Type | `Plan_Type__c` | |
| Monthly_Price | `Monthly_Price__c` | |
| Data_Allowance_GB | `Data_Allowance_GB__c` | Blank for Broadband/TV/Bundle rows (data allowance only applies to Mobile plans in this sample). |
| Is_Active | `Is_Active__c` | |

## 3. subscriptions.csv → Subscription__c

| CSV Column | Salesforce Field | Notes |
|---|---|---|
| External_Subscription_Id | `External_Subscription_Id__c` | External ID. |
| Account_External_Id | `Account__c` | Lookup resolved via `External_Account_Id__c` (Data Loader "related record by external ID"). |
| Plan_External_Id | `Service_Plan__c` | Resolved by `Name` lookup against the plan loaded in step 2 (see note above about no external ID field on Service_Plan__c). |
| Status | `Status__c` | |
| Start_Date | `Start_Date__c` | |
| Monthly_Price | `Monthly_Price__c` | Snapshot price at signup — intentionally can differ slightly from the plan's current `Monthly_Price__c` (see rows for ACCT-0011, signed up before a price change). |

## 4. sample_cases.csv → Case

| CSV Column | Salesforce Field | Notes |
|---|---|---|
| Account_External_Id | `AccountId` | Lookup resolved via `External_Account_Id__c`. |
| Subject | `Subject` | |
| Status | `Status` | |
| Priority | `Priority` | |
| Description | `Description` | Several rows intentionally mention "Riverside District" to demonstrate `CaseTriggerHandler`'s outage-correlation heuristic once a matching `Service_Outage__c` record exists. |
