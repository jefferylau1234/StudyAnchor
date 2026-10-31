# Development Plan

Prepared for the 31 October 2026 mid-term checkpoint.

## Scheduling basis
The dates below are internal targets, not guarantees of completion. The supplied course notice gives 2 December 2026 as the term-end report deadline. The previously shared presentation date is 7 December 2026. CSCI4999-specific deadlines remain to be confirmed.

## Immediate priorities
1. Establish and verify the local Django and SwiftUI environments.
2. Add dependency and setup instructions using the versions actually tested.
3. Implement course creation/listing and test persistence.
4. Connect one course workflow from SwiftUI to the API.
5. Test page-linked PDF extraction before adding generation.

## Proposed schedule
| Period | Focus | Target evidence |
|---|---|---|
| 1–8 November | Runnable projects and basic course APIs | App launch, backend response, course create/list test |
| 9–15 November | Course-associated documents and PDF extraction | Stored sample document and page-linked text |
| 16–22 November | Course-scoped keyword retrieval and source viewing | Query results with course/document/page identifiers |
| 23–29 November | Minimal LLM/citation integration if retrieval is stable; preliminary testing | Real outputs, negative tests, and failure analysis |
| 30 November–2 December | Term-end report | Verified progress, available results, limitations, continuation plan |
| 3–7 December | Presentation preparation | Repeatable demo and backup recording |
| CSCI4999, Term 2 | OCR/photo retrieval, optional retrieval comparison, fuller evaluation | Final system and reproducibility materials; dates pending |

## Acceptance checkpoints
- Foundation: both projects run using documented steps.
- Course management: a course can be created and listed; access rules are tested before real private data is used.
- PDF processing: extraction preserves the correct source document and physical page.
- Retrieval: a query returns passages from the selected authorised course, with negative cross-course tests.
- Answering: returned citation IDs map to supplied evidence; unsupported answers are investigated separately.
- Reporting: claims match tested functionality; unfinished work is explicit.

## Evaluation plan
Target an initial 30–50 manually annotated questions across at least two courses, subject to progress. Separate tuning and held-out items. Compare retrieval with retrieval and generated answers with generated answers; do not assign answer correctness to keyword search results.

Planned measures include relevant-page Recall@k, answer correctness, citation validity/support/coverage, course-isolation violations, abstention behaviour, latency, and estimated API cost. Preserve configurations and outputs. No numerical results exist at this stage.

## Scope controls
If progress is slower than targeted, prioritise a reliable PDF workflow over OCR, semantic search, iPad polish, streaming, or additional infrastructure. If generation remains incomplete, demonstrate the retrieval and source-viewing stages honestly rather than inventing end-to-end results.

## Main risks
- Learning Django and SwiftUI concurrently: implement one small vertical workflow first.
- Extraction/layout errors: inspect representative PDFs and preserve page provenance.
- Missing or wrong evidence: evaluate retrieval independently of generation.
- Unsupported citations: distinguish valid identifiers from semantic support.
- Private data exposure: use synthetic/licensed fixtures and enforce backend permissions.
- External API failures: plan clear timeout and failure states.
