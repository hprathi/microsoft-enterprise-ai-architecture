# Microsoft Learn reference library

These are starting points for architecture validation. Product features, APIs, licensing, regional availability and supported integration patterns must be checked against the target tenant and current documentation before implementation.

- [Microsoft Foundry documentation](https://learn.microsoft.com/azure/ai-foundry/)
- [Microsoft Copilot Studio documentation](https://learn.microsoft.com/microsoft-copilot-studio/)
- [Azure AI Search documentation](https://learn.microsoft.com/azure/search/)
- [Azure AI Search vector search](https://learn.microsoft.com/azure/search/vector-search-overview)
- [Azure AI Search SharePoint indexer](https://learn.microsoft.com/azure/search/search-how-to-index-sharepoint-online)
- [Azure AI Document Intelligence](https://learn.microsoft.com/azure/ai-services/document-intelligence/)
- [Azure AI Content Understanding](https://learn.microsoft.com/azure/ai-services/content-understanding/)
- [Azure Service Bus documentation](https://learn.microsoft.com/azure/service-bus-messaging/)
- [Azure API Management documentation](https://learn.microsoft.com/azure/api-management/)
- [Microsoft Graph documentation](https://learn.microsoft.com/graph/)
- [Dynamics 365 Customer Service documentation](https://learn.microsoft.com/dynamics365/customer-service/)
- [Microsoft Entra documentation](https://learn.microsoft.com/entra/)
- [Microsoft Purview documentation](https://learn.microsoft.com/purview/)

## Validation notes
- Confirm whether the selected SharePoint indexing/permission integration supports the required site topology and ACL semantics.
- Do not assume a SharePoint connector/indexer automatically satisfies every document-level authorization requirement.
- Confirm document format, OCR, language and extraction limits for the chosen document processing service.
- Confirm Foundry agent/orchestration capabilities and Copilot Studio integration options at the time of design.
- Confirm Dynamics 365 record model and ERP system-of-record boundaries with business owners.
