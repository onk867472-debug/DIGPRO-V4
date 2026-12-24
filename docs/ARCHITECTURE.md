# Architecture

Browser/PWA -> Supabase Auth -> Edge Function `attendance-validate` -> server-side profile/location/policy lookup -> Haversine + fix-age + accuracy/geofence classification -> attendance event + audit log.

RLS scopes ordinary authenticated reads to the user's agency and restricts role-specific views. Attendance event inserts are intentionally not granted to browser clients; the Edge Function uses server-side credentials. Service-role keys must never leave the server.

SI-SENSI is an isolated adapter stub and remains disabled pending official authorization/API contract.
