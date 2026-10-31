# Proposed System Architecture

Status: preliminary design, not implemented or validated.

![Proposed StudyAnchor system architecture](assets/system-architecture.png)

## 1. Mobile application
The SwiftUI application is intended to provide a course library, materials interface, PDF import, course-specific search/chat, and source viewing. PDFKit is the proposed PDF viewer. Camera capture and Apple Vision OCR are later extensions.

## 2. Backend
Django with Django REST framework is the intended API backend. It will coordinate access checks, course/document records, document processing, retrieval, external LLM calls, and response construction.

The September plan proposed FastAPI. Django is the revised choice; neither an implemented Django service nor a completed migration is claimed.

## 3. Data and external services
- Document storage: original PDFs and, later, saved slide images.
- Metadata database and retrieval index: course/document ownership, processing state, passages, and source identifiers. Exact products remain undecided.
- External LLM API: receives selected evidence and a question. It is not the system's document database.

## 4. Proposed ingestion workflow
1. Check access to the target course.
2. Associate an uploaded PDF with a document record.
3. Extract text page by page.
4. Divide text into passages while retaining source metadata.
5. Store passages and update processing status.

Proposed passage fields: `course_id`, `document_id`, `passage_id`, `page_index`, `text`, and `source_type`. Store a consistent physical page index and distinguish it from printed slide/page labels.

## 5. Proposed question-answering workflow
1. Authorise the requested course.
2. Retrieve passages within that course.
3. Assign stable evidence identifiers.
4. Construct the LLM request using the question and retrieved evidence.
5. Validate that returned citation identifiers reference supplied evidence.
6. Return an answer and source metadata for mobile navigation.

Identifier checks establish reference validity, not semantic support. Citation support requires separate evaluation. An insufficient-evidence response must be distinguished from a processing or network error.

## 6. Proposed API surface
These endpoints are design examples, not available services:

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/health/` | Check server availability |
| GET / POST | `/api/courses/` | List accessible courses / create a course |
| POST | `/api/courses/{course_id}/documents/` | Upload course material |
| GET | `/api/documents/{document_id}/status/` | Inspect processing status |
| POST | `/api/courses/{course_id}/search/` | Retrieve passages |
| POST | `/api/courses/{course_id}/questions/` | Request an evidence-grounded answer |

## 7. Security and implementation constraints
Keep external-service credentials on the backend. Enforce user and course permissions in backend queries; a client-provided course ID is not proof of authorisation. Treat document content as untrusted evidence, not instructions. Do not log private document text by default. Background processing, deployment, and authentication details require further design.
