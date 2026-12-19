import json


def handler(event, context):
    body = json.dumps(
        {'text': 'Сайт известных женщин: актрисы, певицы и спортсменки.'},
        ensure_ascii=False,
    )
    return {
        'statusCode': 200,
        'headers': {'Content-Type': 'application/json; charset=utf-8'},
        'body': body,
    }
