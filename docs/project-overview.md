# Project Overview

Status: proposed scope and initial definition, 31 October 2026.

## Motivation
StudyAnchor investigates a course-organised mobile workflow for finding and understanding information distributed across student-provided lecture slides and notes. It is not premised on general-purpose AI products being unable to accept documents. Instead, the project focuses on course isolation, traceable sources, and convenient mobile access.

## Target users
University students studying or revisiting their own course materials on an iPhone. An iPad-adaptive layout is secondary to a stable iPhone prototype.

## Research question
Can a course-scoped, citation-grounded mobile retrieval-augmented generation workflow improve the accuracy, traceability, and usability of answers about student-provided materials compared with keyword-only search and an LLM without access to those materials?

This is a question to investigate, not an established result. Keyword search and generated answers require different evaluation measures.

## Proposed objectives
1. Organise materials into separate course workspaces.
2. Import and process multiple text-based PDFs.
3. Preserve document and page provenance during extraction and chunking.
4. Retrieve passages only from the selected, authorised course.
5. Generate answers using retrieved evidence.
6. Link references to the corresponding source pages.
7. Investigate OCR for clear slide photographs as an extension.
8. Record reproducible evaluation outputs and limitations.

## Minimum first-semester direction
Prioritise course management, page-linked PDF processing, keyword retrieval, and source viewing. Add LLM generation only after the evidence pipeline is working. Actual deliverables will be reported against tested functionality.

## Outside the initial scope
- Training or fine-tuning a new LLM.
- General web search.
- Image-classification model training.
- Guaranteed interpretation of handwriting, equations, or complex diagrams.
- Fully offline LLM inference.
- App Store publication.
- A fully polished iPad application.

## Intended evaluation
An initial target is 30–50 manually annotated questions across at least two course folders; no such dataset is claimed to exist yet. Evaluation will examine retrieval, answer correctness, citation support, course isolation, abstention, latency, and estimated usage cost. Usability claims require separate evidence.
