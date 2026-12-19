import json
import logging
import urllib.error
import urllib.request

from django.conf import settings

logger = logging.getLogger(__name__)


def load_serverless_line():
    url = getattr(settings, 'SERVERLESS_FUNCTION_URL', '') or ''
    if not url:
        return ''
    request = urllib.request.Request(url, headers={'Accept': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=8) as response:
            payload = response.read().decode('utf-8')
    except (OSError, urllib.error.URLError, TimeoutError, ValueError):
        logger.warning('Cloud Function is unavailable', exc_info=True)
        return ''
    return _text_from_payload(payload)


def _text_from_payload(payload):
    try:
        data = json.loads(payload)
    except json.JSONDecodeError:
        return ''
    if isinstance(data, dict) and isinstance(data.get('body'), str):
        try:
            data = json.loads(data['body'])
        except json.JSONDecodeError:
            return ''
    if isinstance(data, dict):
        text = data.get('text', '')
        return text if isinstance(text, str) else ''
    return ''
