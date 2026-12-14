# Upgrade notes (v33, built on the uploaded V26 source)

## Audit findings
- Already present: phone card layout for task tables, sign-in and department permissions, automatic recording of who updates a task, activity history, PDF page numbers and repeated headers.
- Fixed: PDF crash on empty columns or very long text; formula text running in Excel/CSV; export files rebuilt on every refresh; service start blocked by a second copy on the same port.
- Still open: Management Overview redesign; POMEC/Engineering/IT chart upgrades; full wording and form review; database query optimisation; advanced report filters (area, technician).

## Changes
- Phones: full-width Update Status button on each task card, larger touch targets, no iPhone zoom on inputs.
- Task cards show who made the last update. Department task pages have an Overdue status filter.
- Status window: larger "Work completed" and "Additional Notes" boxes.
- IT, Engineering and Housekeeping pages; recommendations; week/month summaries; export date ranges; Excel, PDF, CSV and print view.

## Phase 2 (v34)
- New Management Overview under Main Dashboard, built on the central records (date created; linked requests once).
  Outstanding = not Completed or Cancelled. Other figures use the existing central KPI rules.
- The old Operations Overview and its definitions are unchanged.

## Dashboards (v35)
- IT Dashboard and new Engineering Performance page: status, priority, staff, rooms and request history.

## Reports (v36)
- Task Reports: Priority filter, listed under applied filters.
- Excel: filter arrows on the largest table, column widths fit content, ISO dates stored as real dates.

## Wording and forms (v37)
- "Additional Notes" and "Work Completed" used on entry fields; clearer empty and validation messages.
- Required fields marked * on the New Request form. Database field names and report columns unchanged.

## Performance and security review (v38)
- Faster search (column-wise text join).
- Confirmed in code: Argon2/scrypt password hashing, lockout after failed sign-ins, idle sign-out, hidden error details, XSRF protection, per-user cache keys.
- This was a targeted code review, not a penetration test.

## Wording sweep (v39)
- "Concern / Issue", "Additional Notes", "Work Completed", "Update Status" and "No records found" on screen.
- Some table exports now use the "Concern / Issue" column heading. Import files still use their original headings.

## Phone layout (v41)
- Task Management: only Status and Overdue filters show until "More filter options" is on.
- New Task stays at the bottom of the screen.

- v42: Board columns stack and the Calendar month fits the screen on phones.

## Brand and sign-in (v43)
- Picasso navy and champagne gold; new two-panel sign-in page. Optional photo: assets/login_bg.jpg.
- "Remember Me" not added: the existing sign-in has no saved-session support.

## Staff quick guide (phone)
1. Open the system address in the browser and sign in with your own account.
2. Open Task Management or your department's task page.
3. Find the task by room number, Task ID or concern.
4. Tap Update Status, choose the new status, enter the work completed, then confirm.
5. To report a new concern, tap New Task, fill in the fields marked *, then Save request.

## Acceptance checklist (to be done on real devices)
- [ ] Sign in and out on phone and PC
- [ ] Each role sees only its own modules
- [ ] Create and update a task on a phone; your name shows in history
- [ ] PDF, Excel and CSV match the selected filters
- [ ] No cut-off text or sideways scrolling at 1920, 1366, 1280, 768, 390 and 360 px wide

## Testing
- Automated tests: see the delivery message.
- NOT done: real-browser, phone, tablet or responsive viewport testing; Windows script execution.
  Check at 1920x1080, 1366x768, 1280x720, 768x1024, 390x844 and 360x800.

## Install (over the existing installation)
1. Run Stop_Hotel_Task_System.bat and copy the whole folder as a backup.
2. Extract the source zip over the folder. It holds no database, .env, certificates or programs (.exe), so yours stay.
3. Run Start_Hotel_Task_System.bat.
This package is not a fresh install: it relies on the files already on your server.

## Security
The zip first uploaded contained .env, the live database and private keys. If it was shared, change passwords and regenerate certificates.
