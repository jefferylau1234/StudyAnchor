# StudyAnchor
## A Course-Specific Citation-Grounded Mobile Study Assistant

CSCI4998 Final Year Project I · Mid-term checkpoint: 31 October 2026

## Project overview
StudyAnchor is a proposed iOS study assistant for university students' own course materials. Students will organise documents into course folders, ask questions within a selected course, and inspect supporting passages and source pages.

The intended workflow is:

`Select course → import materials → retrieve course evidence → generate answer → inspect sources`

The project uses an existing LLM; training a new language model is outside the initial scope.

## Current status
The project is at the preparation and preliminary system-design stage. This repository documents the objectives, proposed architecture, identified research references, and development plan. It does not currently provide a runnable iOS application, Django backend, or evaluated RAG pipeline.

Creating these documents does not establish that the referenced software components have been implemented. There are no measured performance results at this checkpoint.

## Proposed technology stack
| Component | Proposed technology |
|---|---|
| Mobile application | Swift and SwiftUI |
| PDF viewing | PDFKit |
| Slide-photo OCR extension | Apple Vision |
| Backend | Python, Django, Django REST framework |
| Answer generation | Existing external LLM API; provider undecided |
| Database and document storage | To be selected |
| Initial retrieval | Course-filtered keyword retrieval |
| Optional later retrieval | Semantic or hybrid retrieval |

The backend proposal has changed from FastAPI in the September plan to Django with Django REST framework. This is a design decision, not a completed migration.

## Documentation
- [Project overview](docs/project-overview.md)
- [Proposed architecture](docs/architecture.md)
- [Research and implementation references](docs/research-references.md)
- [Implementation status](docs/implementation-status.md)
- [Development plan](docs/development-plan.md)

## Running the project
There are no application setup or run commands yet. They will be added after the iOS and backend projects are initialised and verified. Do not interpret the architecture diagram as a deployed system.

## Immediate next milestone
Establish runnable SwiftUI and Django projects, then implement and test basic course creation and listing before proceeding to document ingestion.

## Data and credentials
Do not commit real API keys, private lecture materials, personal data, or local database contents. Use synthetic or appropriately licensed sample documents when adding reproducible tests.

## Academic context
This project is planned across CSCI4998 and CSCI4999. Internal development targets are distinguished from official course deadlines in the development plan. This documentation is a project record, not an official assessment rubric.

## Licensing
No software licence is declared at this checkpoint. Any future third-party reuse must respect the relevant licences and attribution requirements.
