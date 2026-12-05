from django.urls import path
from . import views
urlpatterns = [
    path('health/', views.health), path('courses/', views.courses),
    path('courses/<int:course_id>/documents/', views.documents),
    path('courses/<int:course_id>/search/', views.course_search),
    path('courses/<int:course_id>/ask/', views.course_ask, name='course-ask'),
    path('documents/<int:document_id>/', views.document_detail),
    path('documents/<int:document_id>/file/', views.document_file),
]
