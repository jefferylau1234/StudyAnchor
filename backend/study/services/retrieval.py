import re
from ..models import DocumentPage

def search(course, query, k=5):
    terms = list(dict.fromkeys(re.findall(r'\w+', query.casefold())))[:30]
    if not terms:
        return []
    hits = []
    for page in DocumentPage.objects.filter(document__course=course, document__status='ready').select_related('document').order_by('id'):
        lowered = page.text.casefold()
        score = sum(lowered.count(t) for t in terms)
        if score:
            pos = min(lowered.find(t) for t in terms if t in lowered)
            start = max(0, pos-100)
            hits.append({'course_id': course.id, 'document_id': page.document_id, 'document_title': page.document.title, 'page_number': page.page_number, 'excerpt': page.text[start:start+500], 'score': score, 'file_path': f'/api/documents/{page.document_id}/file/'})
    return sorted(hits, key=lambda x: (-x['score'], x['document_id'], x['page_number']))[:k]
