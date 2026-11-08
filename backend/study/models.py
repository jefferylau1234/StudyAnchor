from django.conf import settings
from django.db import models
class Course(models.Model):
    owner = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    name = models.CharField(max_length=200)
    code = models.CharField(max_length=50, blank=True)
class Document(models.Model):
    course = models.ForeignKey(Course, on_delete=models.CASCADE, related_name='documents')
    title = models.CharField(max_length=255)
    file = models.FileField(upload_to='documents/%Y/%m/')
    status = models.CharField(max_length=30, default='processing')
    page_count = models.PositiveIntegerField(default=0)
    error_message = models.TextField(blank=True)
class DocumentPage(models.Model):
    document = models.ForeignKey(Document, on_delete=models.CASCADE, related_name='pages')
    page_number = models.PositiveIntegerField()
    text = models.TextField(blank=True)
    class Meta:
        constraints = [models.UniqueConstraint(fields=['document', 'page_number'], name='unique_document_page')]
