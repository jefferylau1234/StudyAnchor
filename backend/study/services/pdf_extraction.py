from pypdf import PdfReader
from django.db import transaction
from ..models import DocumentPage
MAX_PAGES = 300

def extract(document):
    try:
        with document.file.open('rb') as stream:
            reader = PdfReader(stream)
            if reader.is_encrypted:
                raise ValueError('Encrypted PDFs are not supported.')
            if len(reader.pages) > MAX_PAGES:
                raise ValueError('PDF exceeds 300 pages.')
            pages = [DocumentPage(document=document, page_number=i+1, text=p.extract_text() or '') for i,p in enumerate(reader.pages)]
        with transaction.atomic():
            document.pages.all().delete()
            DocumentPage.objects.bulk_create(pages)
            document.page_count = len(pages)
            document.status = 'ready' if any(p.text.strip() for p in pages) else 'needs_ocr'
            document.error_message = '' if document.status == 'ready' else 'No extractable text; OCR is not implemented.'
            document.save()
    except Exception:
        document.status = 'failed'
        document.error_message = 'Extraction failed: invalid, encrypted, oversized or unsupported PDF.'
        document.save()
