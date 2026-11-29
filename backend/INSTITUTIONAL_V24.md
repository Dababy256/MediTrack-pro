# V24 institutional foundation

Applied to the dedicated MediTrack fictional demo project. The existing personal workspace is unchanged. Institutional tables are not yet connected to the frontend.

Provision institutions and memberships via trusted database administration only. Clients may read their own memberships and associated institutions; departmental data is constrained by RLS. Anonymous users have no table grants. Authenticated clients cannot modify memberships or delete departmental records. Department and institution identifiers cannot be updated by clients.

This is a prototype schema, not a production health-record system. Payloads are generic JSON and must contain fictional data only. Before real shared workflows, introduce typed records, cross-department request/result permissions, version checking, immutable audit trails, data retention, validation and full integration tests. Do not copy the personal workspace wholesale into a shared table.

Validation: transactional fixtures tested laboratory role read/write and denied unauthorized department and institution access, membership escalation and department reassignment; transaction rolled back. Security advisor flagged leaked-password protection disabled. Review plan availability before enabling paid features.
