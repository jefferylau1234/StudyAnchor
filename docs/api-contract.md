# API contract

Except GET /api/health/ and POST /api/auth/token/, all routes require `Authorization: Token TOKEN`.

- POST /api/auth/token/ — JSON username/password; returns token.
- GET, POST /api/courses/ — array of courses / create using name and optional code.
- GET, POST /api/courses/{id}/documents/ — array / multipart field `file`.
- GET /api/documents/{id}/ — metadata with status ready, needs_ocr or failed.
- GET /api/documents/{id}/file/ — protected PDF stream.
- GET /api/courses/{id}/search/?q=gradient&k=5 — query, course_id, results.

Result fields: course_id, document_id, document_title, page_number, excerpt, score, file_path. Score is term-frequency count, not probability. Upload returns HTTP 201 for a stored document even if extraction status is failed; check status. Other owners' resources return 404. Invalid input returns 400; unauthenticated requests return 401.
