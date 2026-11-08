from django.contrib.auth import get_user_model
from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework.test import APITestCase
from .models import Course, Document, DocumentPage
class WorkflowTests(APITestCase):
    def setUp(self):
        self.a = get_user_model().objects.create_user('alice', password='test-password')
        self.b = get_user_model().objects.create_user('bob', password='test-password')
        self.client.force_authenticate(self.a)
        self.course = Course.objects.create(owner=self.a, name='Course A')
    def test_create_list(self):
        self.assertEqual(self.client.post('/api/courses/', {'name':'New'}).status_code,201)
        self.assertEqual(len(self.client.get('/api/courses/').data),2)
    def test_search_and_isolation(self):
        d = Document.objects.create(course=self.course,title='Notes',status='ready')
        DocumentPage.objects.create(document=d,page_number=2,text='Gradient descent updates parameters')
        own = Course.objects.create(owner=self.a,name='Other course')
        self.assertEqual(len(self.client.get(f'/api/courses/{own.id}/search/?q=gradient').data['results']),0)
        hits = self.client.get(f'/api/courses/{self.course.id}/search/?q=gradient').data['results']
        self.assertEqual(hits[0]['page_number'],2)
        self.client.force_authenticate(self.b)
        for url in [f'/api/courses/{self.course.id}/search/?q=gradient',f'/api/courses/{self.course.id}/documents/',f'/api/documents/{d.id}/file/']:
            self.assertEqual(self.client.get(url).status_code,404)
        self.assertEqual(self.client.get('/api/courses/').data,[])
    def test_invalid_upload(self):
        f = SimpleUploadedFile('bad.pdf', b'not a pdf')
        self.assertEqual(self.client.post(f'/api/courses/{self.course.id}/documents/', {'file':f},format='multipart').status_code,400)
    def test_query_validation(self):
        self.assertEqual(self.client.get(f'/api/courses/{self.course.id}/search/?q=x&k=no').status_code,400)
    def test_auth_required(self):
        self.client.force_authenticate(None)
        self.assertEqual(self.client.get('/api/courses/').status_code,401)
