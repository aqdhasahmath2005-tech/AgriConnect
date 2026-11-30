# Verification checklist (not executed)
Record actual result, date, tester and screenshot/log for each test. Never mark a test passed before execution.

| Test | Expected result |
|---|---|
| Build-Check.cmd | All six projects compile |
| Start-AgriConnect.cmd | All four APIs and MVC start |
| Existing DB migration | Existing rows retained; new district fields available |
| Fresh DB migration | Four databases and eight business tables created |
| Smoke-Test.ps1 | Full order lifecycle, regional filtering, assignment, guest privacy |
| Register supplier in Colombo | Only Colombo pending/approved requests visible |
| Change district in admin | New regional inbox after refresh |
| Reassign pending request | Only active officer in district selectable; wrong district rejected |
| Unassigned request | Eligible officer can review and claim; other region denied |
| Approve without quotation | API rejects |
| Confirm before approval | API rejects |
| Repeat same confirmation | Stock not deducted twice |
| Two simultaneous confirmations | No negative stock; concurrency conflicts handled |
| Stop API or SQL | Failure visible; health returns non-success when SQL unavailable |
| Public marketplace search | Guest sees crops and published contact, not account email |
| Remove crop | Owner only; removed listing disappears |
| Export CSV | Admin only; confirmed orders, numeric total, escaped cells |
| Deactivated user | Login/cookie access denied |
| Layout | Desktop, tablet and mobile navigation/forms fit |
| Recovery after partial reservation | Retry same quote; do not assume rollback |
