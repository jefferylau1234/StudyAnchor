from django.conf import settings
from django.db import migrations, models
import django.db.models.deletion
class Migration(migrations.Migration):
    initial = True
    dependencies = [migrations.swappable_dependency(settings.AUTH_USER_MODEL)]
    operations = [
        migrations.CreateModel(name='Course', fields=[('id',models.BigAutoField(auto_created=True,primary_key=True,serialize=False,verbose_name='ID')),('name',models.CharField(max_length=200)),('code',models.CharField(blank=True,max_length=50)),('owner',models.ForeignKey(on_delete=django.db.models.deletion.CASCADE,to=settings.AUTH_USER_MODEL))]),
        migrations.CreateModel(name='Document', fields=[('id',models.BigAutoField(auto_created=True,primary_key=True,serialize=False,verbose_name='ID')),('title',models.CharField(max_length=255)),('file',models.FileField(upload_to='documents/%Y/%m/')),('status',models.CharField(default='processing',max_length=30)),('page_count',models.PositiveIntegerField(default=0)),('error_message',models.TextField(blank=True)),('course',models.ForeignKey(on_delete=django.db.models.deletion.CASCADE,related_name='documents',to='study.course'))]),
        migrations.CreateModel(name='DocumentPage', fields=[('id',models.BigAutoField(auto_created=True,primary_key=True,serialize=False,verbose_name='ID')),('page_number',models.PositiveIntegerField()),('text',models.TextField(blank=True)),('document',models.ForeignKey(on_delete=django.db.models.deletion.CASCADE,related_name='pages',to='study.document'))], options={'constraints':[models.UniqueConstraint(fields=('document','page_number'),name='unique_document_page')]}),
    ]
