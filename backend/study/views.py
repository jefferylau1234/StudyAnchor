from django.shortcuts import get_object_or_404
from django.http import FileResponse
from rest_framework.decorators import api_view, permission_classes, parser_classes
from rest_framework.permissions import AllowAny
from rest_framework.parsers import MultiPartParser
from rest_framework.response import Response
from .models import Course, Document
from .serializers import CourseSerializer, DocumentSerializer
from .services.pdf_extraction import extract
from .services.retrieval import search

import logging
from rest_framework.permissions import IsAuthenticated
from .services.qa import QAError, answer_question

@api_view(['GET'])
@permission_classes([AllowAny])
def health(request):
    return Response({'status': 'ok'})

@api_view(['GET', 'POST'])
def courses(request):
    if request.method == 'GET':
        return Response(CourseSerializer(Course.objects.filter(owner=request.user).order_by('id'), many=True).data)
    serializer = CourseSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    serializer.save(owner=request.user)
    return Response(serializer.data, status=201)

@api_view(['GET', 'POST'])
@parser_classes([MultiPartParser])
def documents(request, course_id):
    course = get_object_or_404(Course, id=course_id, owner=request.user)
    if request.method == 'GET':
        return Response(DocumentSerializer(course.documents.order_by('id'), many=True).data)
    upload = request.FILES.get('file')
    if not upload or not upload.name.lower().endswith('.pdf'):
        return Response({'detail': 'Select a PDF file.'}, status=400)
    if upload.size > 20 * 1024 * 1024:
        return Response({'detail': 'Maximum upload size is 20 MB.'}, status=400)
    if upload.read(5) != b'%PDF-':
        return Response({'detail': 'Invalid PDF header.'}, status=400)
    upload.seek(0)
    doc = Document.objects.create(course=course, title=upload.name[:255], file=upload)
    extract(doc)
    return Response(DocumentSerializer(doc).data, status=201)

@api_view(['GET'])
def document_detail(request, document_id):
    doc = get_object_or_404(Document, id=document_id, course__owner=request.user)
    return Response(DocumentSerializer(doc).data)

@api_view(['GET'])
def document_file(request, document_id):
    doc = get_object_or_404(Document, id=document_id, course__owner=request.user)
    return FileResponse(doc.file.open('rb'), content_type='application/pdf')

@api_view(['GET'])
def course_search(request, course_id):
    course = get_object_or_404(Course, id=course_id, owner=request.user)
    q = request.query_params.get('q', '').strip()
    if not q or len(q) > 500:
        return Response({'detail': 'Query must contain 1–500 characters.'}, status=400)
    try:
        k = max(1, min(20, int(request.query_params.get('k', 5))))
    except ValueError:
        return Response({'detail': 'k must be an integer.'}, status=400)
    return Response({'query': q, 'course_id': course.id, 'results': search(course, q, k)})


@api_view(["POST"])
@permission_classes([IsAuthenticated])
def course_ask(request, course_id):
    course = get_object_or_404(Course, id=course_id, owner=request.user)

    data = request.data
    question = data.get("question") if isinstance(data, dict) else None
    if not isinstance(question, str) or not 1 <= len(question.strip()) <= 500:
        return Response(
            {"detail": "Question must contain 1–500 characters."},
            status=400,
        )

    try:
        result = answer_question(course, question.strip())
    except QAError as exc:
        logging.getLogger(__name__).warning("StudyAnchor QA failed: %s", exc)
        return Response(
            {"detail": "The answer service failed. Please try again."},
            status=502,
        )

    return Response(result)