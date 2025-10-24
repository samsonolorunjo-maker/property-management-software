# Property Management Software

Develop a landlord platform with rent collection, maintenance requests, lease management, and financial reporting for property management software companies.

**Core Capabilities**
- Create and manage lease agreements with tenant principals and rent amounts
- Record rent payments by period with automatic timestamping
- Submit and track maintenance requests with priority levels and status updates
- Generate financial summaries showing collections, outstanding balances, and costs

Tenants can submit payments and maintenance requests tied to their leases. Landlords have permission to create leases, update request statuses, and manage financial reporting. The contract validates authorization at each step, ensuring only the right parties can perform specific actions.

Used Clarity's merge function to update maintenance request status while preserving other fields, and conditional logic to set resolution timestamps only when requests are marked complete.
