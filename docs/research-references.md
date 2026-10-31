# Research and Implementation References

Status: sources identified for investigation, 31 October 2026.

The summaries below explain intended relevance. They do not certify that the student has completed a detailed review, run the repositories, or integrated their code.

## 1. Retrieval-Augmented Generation
Patrick Lewis et al. (2020). *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks*. NeurIPS.

- Paper: https://arxiv.org/abs/2005.11401
- PDF: https://arxiv.org/pdf/2005.11401
- Relevance: conceptual foundation for combining retrieval with generation.
- Planned use: inform the separation between evidence retrieval and LLM answering.
- Difference: StudyAnchor proposes an existing LLM API and a course-material retrieval service, not reproduction of the original training pipeline.
- Review status: identified; detailed review pending.

## 2. Citation quality and ALCE
Tianyu Gao, Howard Yen, Jiatong Yu, and Danqi Chen (2023). *Enabling Large Language Models to Generate Text with Citations*. EMNLP.

- Paper: https://aclanthology.org/2023.emnlp-main.398/
- PDF: https://aclanthology.org/2023.emnlp-main.398.pdf
- Official research repository: https://github.com/princeton-nlp/ALCE
- Relevance: evaluating generated answers separately from citation quality.
- Planned use: inform checks for valid references, claim support, and citation coverage.
- Review status: identified; detailed review and code reproduction pending.

StudyAnchor's proposed measures are project-level operational definitions, not a claim of reproducing the official ALCE benchmark.

## 3. Additional third-party engineering references
These are candidate engineering examples, not official implementations of the papers above. Code execution, maintenance status, security, dependencies, and licences have not been verified in this project.

### Small Python document-QA example
- Repository: https://github.com/awaiscom02/rag-pdf-assistant
- Intended investigation: document-loading, retrieval, and generation boundaries.
- Reuse status: not reproduced or integrated.

### More extensive PDF-RAG example
- Repository: https://github.com/param20h/PDF-Assistant-RAG
- Intended investigation: document ingestion and retrieval architecture.
- Reuse status: not reproduced or integrated.

These examples may use a different web framework. StudyAnchor's selected backend direction remains Django with Django REST framework. There is no commitment to adopt the examples' complete stacks.

## 4. Framework learning references
- Django overview: https://www.djangoproject.com/start/overview/
- Django REST framework quickstart: https://www.django-rest-framework.org/tutorial/quickstart/

Use documentation matching the installed versions when implementation begins.

## 5. Review record to maintain
For each actual review, record the date, sections/files inspected, relevant findings, adopted or rejected ideas, and any command/results from reproduction. Update the status only when the work has been done. Check licences before copying code and preserve required attribution.
