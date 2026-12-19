"""
WSGI config for sitewomen project.

It exposes the WSGI callable as a module-level variable named ``application``.

For more information on this file, see
https://docs.djangoproject.com/en/4.2/howto/deployment/wsgi/
"""

import os

from django.core.wsgi import get_wsgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'sitewomen.settings')

_application = get_wsgi_application()


def application(environ, start_response):
    # На виртуальной машине порт приложения открыт только балансировщику.
    # TRUST_PROXY_HOST=1 разрешает адрес, с которого балансировщик открыл сайт.
    from django.conf import settings

    if getattr(settings, 'TRUST_PROXY_HOST', False):
        host = environ.get('HTTP_HOST', '').split(':')[0].strip()
        if host and '*' not in settings.ALLOWED_HOSTS and host not in settings.ALLOWED_HOSTS:
            settings.ALLOWED_HOSTS.append(host)
        origin = environ.get('HTTP_ORIGIN', '').strip()
        if origin and origin not in settings.CSRF_TRUSTED_ORIGINS:
            settings.CSRF_TRUSTED_ORIGINS.append(origin)
    return _application(environ, start_response)
