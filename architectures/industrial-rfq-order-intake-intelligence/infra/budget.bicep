targetScope = 'resourceGroup'

@description('Unique budget name within the resource group.')
param budgetName string = 'industrial-rfq-monthly'

@description('Monthly cost budget in the subscription billing currency. Set based on an approved forecast.')
@minValue(1)
param monthlyBudgetAmount int

@description('Budget period start date; use the first day of a month.')
param startDate string

@description('Budget period end date.')
param endDate string

@description('Notification recipients. Leave empty to create the budget without email alerts; supply approved addresses to enable 80/100/120 percent notifications.')
param contactEmails array = []

var notifications = length(contactEmails) > 0 ? {
  Actual_GreaterThan_80_Percent: {
    enabled: true
    operator: 'GreaterThan'
    threshold: 80
    thresholdType: 'Actual'
    contactEmails: contactEmails
    contactRoles: []
    contactGroups: []
    locale: 'en-gb'
  }
  Actual_GreaterThan_100_Percent: {
    enabled: true
    operator: 'GreaterThan'
    threshold: 100
    thresholdType: 'Actual'
    contactEmails: contactEmails
    contactRoles: []
    contactGroups: []
    locale: 'en-gb'
  }
  Forecasted_GreaterThan_120_Percent: {
    enabled: true
    operator: 'GreaterThan'
    threshold: 120
    thresholdType: 'Forecasted'
    contactEmails: contactEmails
    contactRoles: []
    contactGroups: []
    locale: 'en-gb'
  }
} : {}

resource budget 'Microsoft.Consumption/budgets@2023-05-01' = {
  name: budgetName
  properties: {
    amount: monthlyBudgetAmount
    category: 'Cost'
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: startDate
      endDate: endDate
    }
    filter: {
      dimensions: {
        name: 'ResourceGroupName'
        operator: 'In'
        values: [
          resourceGroup().name
        ]
      }
    }
    notifications: notifications
  }
}

output budgetId string = budget.id
